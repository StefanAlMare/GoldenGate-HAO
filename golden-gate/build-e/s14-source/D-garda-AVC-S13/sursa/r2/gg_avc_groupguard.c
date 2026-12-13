/* GG-HAO-AVC-GROUPGUARD r2 — /usr/lib/hao/libGGAVCGuard.dylib (x86_64, nativ), încărcat în avconferenced.
 *
 * r2 (13.12.2026) înlocuiește r1 (lib 3ca93b44, instalată în S13). Defectul r1, văzut în apelul real de la 04:53:35:
 *   grupul din blob se căuta comparând -[VCMediaNegotiationBlobV2StreamGroup streamGroup] (valoarea din protobuf) direct
 *   cu identificatorul FourCC al configurației („cam2”). Apple le transformă una în alta cu
 *   +[VCMediaNegotiationBlobV2StreamGroup streamGroupIDFromStreamGroup:] (folosită chiar în setupStreamGroups…), deci
 *   r1 nu găsea grupul, scria KEEP și lăsa rezultatul nativ. r2 trece fiecare grup prin aceeași funcție Apple; dacă ea
 *   lipsește sau are alt tip, garda nu se instalează (REFUSED). Testul r1 construia blobul cu aceeași codificare greșită,
 *   de aceea nu a prins defectul; testul r2 construiește grupurile prin funcțiile Apple de conversie.
 *
 * GG-ISS-034 (dovedit în cod de GG-S12-Sonda16 r1b, 13.12 03:46; AVConference x86_64 UUID 5A49C29B…):
 *   -[VCMediaNegotiatorV2 setupStreamGroupsWithRemoteMediaBlob:] parcurge grupurile din blobul celuilalt aparat și
 *   le negociază pe rând cu -negotiateStreamGroupConfig:remoteInviteBlob:. Aceasta elimină configurațiile de flux al
 *   căror codec nu se decodează pe acest Mac și întoarce NU dacă grupul rămâne gol. La primul NU, metoda nativă golește
 *   lista grupurilor negociate și întoarce NU, iar participantul e respins cu totul, inclusiv sunetul.
 *
 * Regula sistemică, „grupul nedecodabil se omite”: dacă negocierea eșuează pentru un grup VIDEO pe care negociatorul
 *   nativ l-a golit de configurații (avea > 0, a rămas 0) și blobul mai are alte grupuri, grupul se scoate din blobul
 *   temporar (creat de processRemoteNegotiationData: și eliberat la final) și negocierea nativă se reia de la capăt.
 *   Verdictul aparține codului Apple; garda nu conține niciun codec. În orice alt caz rezultatul nativ e neschimbat.
 *   Nu golește niciodată blobul. Fără privilegii noi; lucrează numai în procesul în care e încărcată.
 *
 * Comutator: GG_AVC_GUARD_DISABLE=1 în mediu sau cheia booleană GGAVCGroupGuardOff = YES în domeniul com.apple.conference
 *   (citibil de avconferenced), de exemplu: defaults write com.apple.conference GGAVCGroupGuardOff -bool YES.
 *   Se verifică la fiecare negociere, deci se aplică fără repornire.
 * Jurnal: subsistem ro.goldengate.hao, categoria avc-groupguard, mesaje „GG_AVC_GUARD …”.
 * Instalare: la încărcarea imaginii care definește VCMediaNegotiatorV2 (notificarea dyld add-image), numai dacă cele două
 *   metode și accesorii folosiți există cu exact tipurile dovedite; altfel REFUSED și nimic nu se schimbă. */
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef __APPLE__
#include <CoreFoundation/CoreFoundation.h>
#include <mach-o/dyld.h>
#include <os/log.h>
#define MSG(T, o, s, ...) (((T(*)(id, SEL, ...))objc_msgSend)((o), (s), ##__VA_ARGS__))
static os_log_t lg;
#define LOG(fmt, ...) os_log(lg, "GG_AVC_GUARD " fmt, ##__VA_ARGS__)
#define PUB "%{public}s"
#else /* simulare pe Linux cu runtime-ul GNU Objective-C (doar pentru testul logicii) */
#define MSG(T, o, s, ...) (((T(*)(id, SEL, ...))(void (*)(void))objc_msg_lookup((o), (s)))((o), (s), ##__VA_ARGS__))
#define LOG(fmt, ...) fprintf(stderr, "GG_AVC_GUARD " fmt "\n", ##__VA_ARGS__)
#define PUB "%s"
#endif

typedef signed char gg_bool;                       /* BOOL din ABI-ul x86_64 Apple ('c' în codificarea tipurilor) */
typedef gg_bool (*setup_fn)(id, SEL, id);
typedef gg_bool (*neg_fn)(id, SEL, id, id);

#define FCC(a, b, c, d) ((uint32_t)(a) << 24 | (uint32_t)(b) << 16 | (uint32_t)(c) << 8 | (uint32_t)(d))
#define MT_VIDEO FCC('v', 'i', 'd', 'e')
#define NOT_FOUND ((unsigned long)-1)

static const char *const SETUP_TY = "c24@0:8@16", *const NEG_TY = "c32@0:8@16@24";
static setup_fn orig_setup;
static neg_fn orig_neg;
static int state;                                   /* 0 neinstalat, 1 instalat, -1 refuzat */
static unsigned long omitted_total;
static pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER;
static SEL s_streamGroups, s_setStreamGroups, s_streamGroup, s_groupID, s_mediaType, s_streamConfigs, s_count,
           s_objectAtIndex, s_mutableCopy, s_removeObjectAtIndex, s_release, s_idFromGroup;
static const char *const IDCONV_TY = "I20@0:8I16";    /* +streamGroupIDFromStreamGroup: (unsigned int → unsigned int) */
static Class c_group;                                 /* VCMediaNegotiationBlobV2StreamGroup, după verificarea conversiei */

/* Starea unei negocieri, pe fir: martorul notează primul eșec din timpul apelului învelit. */
static __thread struct { int active, have; uint32_t gid, mt; unsigned long n0, n1; } T;

static void fcc(uint32_t v, char out[5]) {
    for (int i = 0; i < 4; i++) { char c = (char)(v >> (24 - 8 * i)); out[i] = (c >= 32 && c < 127) ? c : '?'; }
    out[4] = 0;
}

static int guard_off(void) {
    const char *e = getenv("GG_AVC_GUARD_DISABLE");
    if (e && *e && strcmp(e, "0")) return 1;
#ifdef __APPLE__
    int off = 0;
    CFPropertyListRef v = CFPreferencesCopyAppValue(CFSTR("GGAVCGroupGuardOff"), CFSTR("com.apple.conference"));
    if (v) { off = CFGetTypeID(v) == CFBooleanGetTypeID() && CFBooleanGetValue((CFBooleanRef)v); CFRelease(v); }
    return off;
#else
    return 0;
#endif
}

static unsigned long count_of(id o) { return o ? MSG(unsigned long, o, s_count) : 0; }

/* Conversia Apple valoare-protobuf → identificator FourCC; se verifică o dată (metodă de clasă, tipul exact). */
static Class conv_class(void) {
    Class c = __atomic_load_n(&c_group, __ATOMIC_ACQUIRE);
    if (c) return c;
    c = objc_lookUpClass("VCMediaNegotiationBlobV2StreamGroup");
    Method m = c ? class_getClassMethod(c, s_idFromGroup) : NULL;
    const char *t = m ? method_getTypeEncoding(m) : NULL;
    if (!t || strcmp(t, IDCONV_TY)) return Nil;
    __atomic_store_n(&c_group, c, __ATOMIC_RELEASE);
    return c;
}

/* Identificatorul FourCC al unui grup din blob, exact cum îl calculează AVConference. */
static uint32_t group_id(Class conv, id grp) {
    uint32_t v = MSG(uint32_t, grp, s_streamGroup);   /* macroul MSG nu se poate imbrica */
    return MSG(uint32_t, (id)conv, s_idFromGroup, v);
}

/* Lista identificatorilor din blob, pentru jurnal: „micr,came,cam2”. */
static void group_list(id blob, char *out, size_t cap) {
    Class conv = conv_class();
    id groups = blob ? MSG(id, blob, s_streamGroups) : nil;
    unsigned long n = count_of(groups);
    size_t len = 0;
    out[0] = 0;
    for (unsigned long i = 0; i < n && len + 7 < cap; i++) {
        char f[5];
        id g = MSG(id, groups, s_objectAtIndex, i);
        fcc(conv ? group_id(conv, g) : MSG(uint32_t, g, s_streamGroup), f);
        len += (size_t)snprintf(out + len, cap - len, "%s%s", i ? "," : "", f);
    }
}

/* Scoate din blob primul grup cu identificatorul gid. Întoarce 1 dacă l-a scos. Exportată pentru calificare. */
__attribute__((visibility("default"))) int gg_avc_guard_omit_group(id blob, uint32_t gid) {
    Class conv = conv_class();
    if (!blob || !conv) return 0;
    id groups = MSG(id, blob, s_streamGroups);
    unsigned long n = count_of(groups), idx = NOT_FOUND;
    if (n < 2) return 0;                            /* nu golește niciodată blobul */
    for (unsigned long i = 0; i < n && idx == NOT_FOUND; i++)
        if (group_id(conv, MSG(id, groups, s_objectAtIndex, i)) == gid) idx = i;
    if (idx == NOT_FOUND) return 0;
    id m = MSG(id, groups, s_mutableCopy);          /* +1; setterul blobului îl reține */
    if (!m) return 0;
    MSG(void, m, s_removeObjectAtIndex, idx);
    MSG(void, blob, s_setStreamGroups, m);
    MSG(void, m, s_release);
    return count_of(MSG(id, blob, s_streamGroups)) == n - 1;
}

static gg_bool neg_hook(id self, SEL cmd, id cfg, id blob) {
    if (!T.active || !cfg) return orig_neg(self, cmd, cfg, blob);
    unsigned long n0 = count_of(MSG(id, cfg, s_streamConfigs));
    uint32_t mt = MSG(uint32_t, cfg, s_mediaType), gid = MSG(uint32_t, cfg, s_groupID);
    gg_bool r = orig_neg(self, cmd, cfg, blob);
    if (!r && !T.have) {
        T.have = 1; T.gid = gid; T.mt = mt; T.n0 = n0; T.n1 = count_of(MSG(id, cfg, s_streamConfigs));
    }
    return r;
}

static gg_bool setup_hook(id self, SEL cmd, id blob) {
    if (!blob || guard_off()) return orig_setup(self, cmd, blob);
    unsigned long limit = count_of(MSG(id, blob, s_streamGroups)), done = 0;
    for (;;) {
        T.active = 1; T.have = 0;
        gg_bool r = orig_setup(self, cmd, blob);
        T.active = 0;
        char g[5], m[5];
        fcc(T.gid, g); fcc(T.mt, m);
        if (r) {
            if (T.have) LOG("NATIVE-PARTIAL grup " PUB " (" PUB ") a eșuat, dar metoda nativă a întors DA; neatins", g, m);
            if (done) LOG("RESULT OK după %lu grup(uri) omis(e)", done);
            return r;
        }
        if (!T.have) return r;                      /* eșec din alt motiv: nativ */
        if (T.mt != MT_VIDEO || T.n0 == 0 || T.n1 != 0) {
            LOG("NATIVE grup " PUB " (" PUB ") a eșuat cu %lu→%lu configurații; nu e un grup video golit de codecuri, rezultat nativ",
                g, m, T.n0, T.n1);
            return r;
        }
        char gl[96];
        if (done >= limit || !gg_avc_guard_omit_group(blob, T.gid)) {
            group_list(blob, gl, sizeof gl);
            LOG("KEEP grupul " PUB " nu poate fi omis (grupurile blobului: [" PUB "]); rezultat nativ", g, gl);
            return r;
        }
        done++;
        pthread_mutex_lock(&mu); omitted_total++; pthread_mutex_unlock(&mu);
        group_list(blob, gl, sizeof gl);
        LOG("OMIT grupul video " PUB ": negociatorul nativ i-a eliminat toate cele %lu configurații (codec nedecodabil local); "
            "reiau negocierea fără el (%lu), rămân [" PUB "]", g, T.n0, done, gl);
    }
}

__attribute__((visibility("default"))) int gg_avc_guard_state(unsigned long *omitted) {
    if (omitted) { pthread_mutex_lock(&mu); *omitted = omitted_total; pthread_mutex_unlock(&mu); }
    return state;
}

static Method own_method(Class c, SEL s, const char *ty, const char **why) {
    Method m = class_getInstanceMethod(c, s);
    if (!m) { *why = "metodă absentă"; return NULL; }
    Class sup = class_getSuperclass(c);
    if (sup && class_getInstanceMethod(sup, s) == m) { *why = "metoda e moștenită, nu a clasei"; return NULL; }
    const char *t = method_getTypeEncoding(m);
    if (!t || strcmp(t, ty)) { *why = "tip diferit"; return NULL; }
    return m;
}

static int has(const char *cls, SEL s) { Class c = objc_lookUpClass(cls); return c && class_getInstanceMethod(c, s); }

static void try_install(void) {
    pthread_mutex_lock(&mu);
    if (state) { pthread_mutex_unlock(&mu); return; }
    Class c = objc_lookUpClass("VCMediaNegotiatorV2");
    if (!c) { pthread_mutex_unlock(&mu); return; }   /* AVConference încă neîncărcat */
    const char *why = NULL;
    SEL ss = sel_registerName("setupStreamGroupsWithRemoteMediaBlob:");
    SEL sn = sel_registerName("negotiateStreamGroupConfig:remoteInviteBlob:");
    Method ms = own_method(c, ss, SETUP_TY, &why), mn = ms ? own_method(c, sn, NEG_TY, &why) : NULL;
    if (ms && mn && !(has("VCMediaNegotiationBlobV2", s_streamGroups) && has("VCMediaNegotiationBlobV2", s_setStreamGroups)
                      && has("VCMediaNegotiationBlobV2StreamGroup", s_streamGroup)
                      && has("VCMediaNegotiatorStreamGroupConfiguration", s_groupID)
                      && has("VCMediaNegotiatorStreamGroupConfiguration", s_mediaType)
                      && has("VCMediaNegotiatorStreamGroupConfiguration", s_streamConfigs))) {
        why = "accesori absenți"; ms = NULL;
    }
    if (ms && mn && !conv_class()) { why = "conversia +streamGroupIDFromStreamGroup: absentă sau cu alt tip"; ms = NULL; }
    if (!ms || !mn) {
        state = -1; pthread_mutex_unlock(&mu);
        LOG("REFUSED " PUB "; comportament nativ neschimbat", why ? why : "?");
        return;
    }
    orig_neg = (neg_fn)method_setImplementation(mn, (IMP)neg_hook);
    orig_setup = (setup_fn)method_setImplementation(ms, (IMP)setup_hook);
    state = 1; pthread_mutex_unlock(&mu);
    LOG("INSTALLED r2: -[VCMediaNegotiatorV2 setupStreamGroupsWithRemoteMediaBlob:] + martor negotiateStreamGroupConfig:remoteInviteBlob:"
        " + conversia +streamGroupIDFromStreamGroup:" PUB,
        guard_off() ? " (comutatorul e PORNIT: trecere directă)" : "");
}

#ifdef __APPLE__
static void on_add_image(const struct mach_header *mh, intptr_t slide) { (void)mh; (void)slide; if (!state) try_install(); }
#endif

__attribute__((constructor)) static void gg_avc_guard_init(void) {
#ifdef __APPLE__
    lg = os_log_create("ro.goldengate.hao", "avc-groupguard");
#endif
    s_streamGroups = sel_registerName("streamGroups"); s_setStreamGroups = sel_registerName("setStreamGroups:");
    s_streamGroup = sel_registerName("streamGroup"); s_groupID = sel_registerName("groupID");
    s_mediaType = sel_registerName("mediaType"); s_streamConfigs = sel_registerName("streamConfigs");
    s_count = sel_registerName("count"); s_objectAtIndex = sel_registerName("objectAtIndex:");
    s_mutableCopy = sel_registerName("mutableCopy"); s_removeObjectAtIndex = sel_registerName("removeObjectAtIndex:");
    s_release = sel_registerName("release"); s_idFromGroup = sel_registerName("streamGroupIDFromStreamGroup:");
    try_install();                                   /* avconferenced leagă AVConference direct: clasa e deja mapată */
#ifdef __APPLE__
    _dyld_register_func_for_add_image(on_add_image); /* încărcări ulterioare (dlopen) */
#endif
}
