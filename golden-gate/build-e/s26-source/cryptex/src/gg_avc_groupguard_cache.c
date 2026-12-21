/* MBP91 - GG-HAO-AVC-GROUPGUARD r4 (varianta pentru cache) - /usr/lib/hao/libGGAVCGuard.dylib, DOAR in cache-ul Cryptex S5. GG-ISS-034.
 *
 * Regula, limitele si mesajele sunt cele din r3 (S25/gap/src/gg_avc_groupguard.c): daca negocierea nativa esueaza pentru un grup VIDEO
 * pe care codul Apple l-a golit de configuratii (avea > 0, a ramas 0) si blobul mai are alte grupuri, grupul se scoate din blobul
 * temporar si negocierea nativa se reia. Orice alt caz ramane nativ. Nu goleste niciodata blobul.
 *
 * Ce difera de r3 este numai pornirea. O imagine din cache la care se ajunge fara ca dyld s-o incarce nu are constructor rulat si
 * nici __thread (GG-ISS-051, regula GG-ADAPTER-NO-TLV). De aceea:
 *   - tabelul de metode al VCMediaNegotiatorV2 din cache duce, prin doua salturi puse in AVConference, la functiile de mai jos;
 *     saltul da si adresa functiei Apple originale, ca ultim argument (setup: rcx, neg: r8). Nu se citeste si nu se scrie nicio stare
 *     ca sa fie gasita, deci originalul se poate chema oricand, inclusiv la REFUSED;
 *   - pregatirea si verificarile r3 se fac o data, la prima negociere, cu pthread_once;
 *   - starea pe fir sta intr-o cheie pthread a bibliotecii INCARCATE (live_libsystem.h, neschimbat fata de S4);
 *   - CoreFoundation se gaseste in proces, nu se leaga: fara dependente in afara de libobjc si libSystem. */
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <os/log.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "live_libsystem.h"
#define PUBLIC __attribute__((visibility("default")))
#ifdef GG_AVC_TEST
#define TESTED PUBLIC
#else
#define TESTED static
#endif
#define MSG(T, o, s, ...) (((T(*)(id, SEL, ...))objc_msgSend)((o), (s), ##__VA_ARGS__))
static os_log_t lg;
#define LOG(fmt, ...) os_log(lg, "GG_AVC_GUARD " fmt, ##__VA_ARGS__)
#define PUB "%{public}s"

typedef signed char gg_bool;
typedef gg_bool (*setup_fn)(id, SEL, id);
typedef gg_bool (*neg_fn)(id, SEL, id, id);
#define FCC(a, b, c, d) ((uint32_t)(a) << 24 | (uint32_t)(b) << 16 | (uint32_t)(c) << 8 | (uint32_t)(d))
#define MT_VIDEO FCC('v', 'i', 'd', 'e')
#define NOT_FOUND ((unsigned long)-1)

static pthread_once_t once = PTHREAD_ONCE_INIT;
static int state;                                   /* 0 nepregatit, 1 activ, -1 refuzat, -2 alt proces decat avconferenced */
static unsigned long omitted_total;
static SEL s_streamGroups, s_setStreamGroups, s_streamGroup, s_groupID, s_mediaType, s_streamConfigs, s_count,
           s_objectAtIndex, s_mutableCopy, s_removeObjectAtIndex, s_release, s_idFromGroup;
static Class c_group;

/* Starea unei negocieri, pe fir. Sta in heap, nu pe stiva: daca metoda Apple iese prin exceptie, nu ramane o adresa moarta. */
struct neg_state { int active, have; uint32_t gid, mt; unsigned long n0, n1; };
static pthread_key_t key;
static struct neg_state *thread_state(int make) {
    struct neg_state *t = pthread_getspecific(key);
    if (t || !make) return t;
    t = calloc(1, sizeof *t);
    if (t && pthread_setspecific(key, t)) { free(t); t = NULL; }
    return t;
}

typedef const void *(*cf_copy_fn)(const void *, const void *);
typedef const void *(*cf_str_fn)(const void *, const char *, uint32_t);
static cf_copy_fn cf_copy;
static unsigned long (*cf_type)(const void *), (*cf_bool_type)(void);
static unsigned char (*cf_bool)(const void *);
static void (*cf_release)(const void *);
static const void *k_off, *k_domain;
static int cf_prepare(void) {
    void *h = dlopen("/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation", RTLD_LAZY | RTLD_NOLOAD);
    if (!h) return 0;
    cf_copy = (cf_copy_fn)dlsym(h, "CFPreferencesCopyAppValue");
    cf_type = (unsigned long (*)(const void *))dlsym(h, "CFGetTypeID");
    cf_bool_type = (unsigned long (*)(void))dlsym(h, "CFBooleanGetTypeID");
    cf_bool = (unsigned char (*)(const void *))dlsym(h, "CFBooleanGetValue");
    cf_release = (void (*)(const void *))dlsym(h, "CFRelease");
    cf_str_fn str = (cf_str_fn)dlsym(h, "CFStringCreateWithCString");
    if (!cf_copy || !cf_type || !cf_bool_type || !cf_bool || !cf_release || !str) return 0;
    k_off = str(NULL, "GGAVCGroupGuardOff", 0x08000100); k_domain = str(NULL, "com.apple.conference", 0x08000100);
    return k_off && k_domain;
}

static int guard_off(void) {
    const char *e = getenv("GG_AVC_GUARD_DISABLE");
    if (e && *e && strcmp(e, "0")) return 1;
    int off = 0;
    const void *v = cf_copy(k_off, k_domain);
    if (v) { off = cf_type(v) == cf_bool_type() && cf_bool(v); cf_release(v); }
    return off;
}

static void fcc(uint32_t v, char out[5]) {
    for (int i = 0; i < 4; i++) { char c = (char)(v >> (24 - 8 * i)); out[i] = (c >= 32 && c < 127) ? c : '?'; }
    out[4] = 0;
}
static unsigned long count_of(id o) { return o ? MSG(unsigned long, o, s_count) : 0; }

/* Identificatorul FourCC al unui grup din blob, prin functia Apple de conversie (lectia r1/r2). */
static uint32_t group_id(id grp) {
    uint32_t v = MSG(uint32_t, grp, s_streamGroup);
    return MSG(uint32_t, (id)c_group, s_idFromGroup, v);
}
static void group_list(id blob, char *out, size_t cap) {
    id groups = blob ? MSG(id, blob, s_streamGroups) : nil;
    unsigned long n = count_of(groups);
    size_t len = 0;
    out[0] = 0;
    for (unsigned long i = 0; i < n && len + 7 < cap; i++) {
        char f[5];
        fcc(group_id(MSG(id, groups, s_objectAtIndex, i)), f);
        len += (size_t)snprintf(out + len, cap - len, "%s%s", i ? "," : "", f);
    }
}

/* Scoate din blob primul grup cu identificatorul gid. Intoarce 1 daca l-a scos. */
TESTED int gg_avc_guard_omit_group(id blob, uint32_t gid) {
    if (!blob || !c_group) return 0;
    id groups = MSG(id, blob, s_streamGroups);
    unsigned long n = count_of(groups), idx = NOT_FOUND;
    if (n < 2) return 0;                            /* nu goleste niciodata blobul */
    for (unsigned long i = 0; i < n && idx == NOT_FOUND; i++)
        if (group_id(MSG(id, groups, s_objectAtIndex, i)) == gid) idx = i;
    if (idx == NOT_FOUND) return 0;
    id m = MSG(id, groups, s_mutableCopy);          /* +1; setterul blobului il retine */
    if (!m) return 0;
    MSG(void, m, s_removeObjectAtIndex, idx);
    MSG(void, blob, s_setStreamGroups, m);
    MSG(void, m, s_release);
    return count_of(MSG(id, blob, s_streamGroups)) == n - 1;
}

/* Metoda exista, e chiar a clasei (nu mostenita) si are exact tipul dovedit. */
static int own(Class c, const char *sel, const char *ty, const char **why) {
    SEL s = sel_registerName(sel);
    Method m = class_getInstanceMethod(c, s);
    if (!m) { *why = "metodă absentă"; return 0; }
    Class sup = class_getSuperclass(c);
    if (sup && class_getInstanceMethod(sup, s) == m) { *why = "metoda e moștenită, nu a clasei"; return 0; }
    const char *t = method_getTypeEncoding(m);
    if (!t || strcmp(t, ty)) { *why = "tip diferit"; return 0; }
    return 1;
}
static int has(const char *cls, SEL s) { Class c = objc_lookUpClass(cls); return c && class_getInstanceMethod(c, s); }

static const char *verify(void) {                   /* NULL = totul se potriveste */
    const char *why = NULL;
    Class c = objc_lookUpClass("VCMediaNegotiatorV2");
    if (!c) return "clasă absentă";
    if (!own(c, "setupStreamGroupsWithRemoteMediaBlob:", "c24@0:8@16", &why) ||
        !own(c, "negotiateStreamGroupConfig:remoteInviteBlob:", "c32@0:8@16@24", &why)) return why;
    if (!(has("VCMediaNegotiationBlobV2", s_streamGroups) && has("VCMediaNegotiationBlobV2", s_setStreamGroups)
          && has("VCMediaNegotiationBlobV2StreamGroup", s_streamGroup)
          && has("VCMediaNegotiatorStreamGroupConfiguration", s_groupID)
          && has("VCMediaNegotiatorStreamGroupConfiguration", s_mediaType)
          && has("VCMediaNegotiatorStreamGroupConfiguration", s_streamConfigs))) return "accesori absenți";
    Class g = objc_lookUpClass("VCMediaNegotiationBlobV2StreamGroup");
    Method m = g ? class_getClassMethod(g, s_idFromGroup) : NULL;
    const char *t = m ? method_getTypeEncoding(m) : NULL;
    if (!t || strcmp(t, "I20@0:8I16")) return "conversia +streamGroupIDFromStreamGroup: absentă sau cu alt tip";
    if (!cf_prepare()) return "CoreFoundation indisponibil (comutatorul nu s-ar putea citi)";
    if (pthread_key_create(&key, free)) return "fără cheie pe fir";
    c_group = g;
    return NULL;
}

static void prepare(void) {
    const char *pn = getprogname();                 /* AVConference e folosit si de partajarea ecranului: acolo, nativ */
    if (!pn || strcmp(pn, "avconferenced")) { __atomic_store_n(&state, -2, __ATOMIC_RELEASE); return; }
    lg = os_log_create("ro.goldengate.hao", "avc-groupguard");
    s_streamGroups = sel_registerName("streamGroups"); s_setStreamGroups = sel_registerName("setStreamGroups:");
    s_streamGroup = sel_registerName("streamGroup"); s_groupID = sel_registerName("groupID");
    s_mediaType = sel_registerName("mediaType"); s_streamConfigs = sel_registerName("streamConfigs");
    s_count = sel_registerName("count"); s_objectAtIndex = sel_registerName("objectAtIndex:");
    s_mutableCopy = sel_registerName("mutableCopy"); s_removeObjectAtIndex = sel_registerName("removeObjectAtIndex:");
    s_release = sel_registerName("release"); s_idFromGroup = sel_registerName("streamGroupIDFromStreamGroup:");
    const char *why = verify();
    if (why) LOG("REFUSED " PUB "; comportament nativ neschimbat", why);
    else LOG("ACTIVE r4 (cache): negociere + martor; chei pe fir %c/%c/%c", gg_live_state(GG_LIVE_KEY_CREATE),
             gg_live_state(GG_LIVE_GETSPEC), gg_live_state(GG_LIVE_SETSPEC));
    __atomic_store_n(&state, why ? -1 : 1, __ATOMIC_RELEASE);
}
static int ready(void) {
    int s = __atomic_load_n(&state, __ATOMIC_ACQUIRE);
    if (!s && !pthread_once(&once, prepare)) s = __atomic_load_n(&state, __ATOMIC_ACQUIRE);
    return s == 1;
}

/* Martorul: noteaza primul esec din timpul negocierii invelite. Nu porneste pregatirea; in afara negocierii e transparent. */
PUBLIC gg_bool gg_avc_cache_neg(id self, SEL cmd, id cfg, id blob, neg_fn orig) {
    struct neg_state *t = __atomic_load_n(&state, __ATOMIC_ACQUIRE) == 1 ? thread_state(0) : NULL;
    if (!t || !t->active || !cfg) return orig(self, cmd, cfg, blob);
    unsigned long n0 = count_of(MSG(id, cfg, s_streamConfigs));
    uint32_t mt = MSG(uint32_t, cfg, s_mediaType), gid = MSG(uint32_t, cfg, s_groupID);
    gg_bool r = orig(self, cmd, cfg, blob);
    if (!r && !t->have) {
        t->have = 1; t->gid = gid; t->mt = mt; t->n0 = n0; t->n1 = count_of(MSG(id, cfg, s_streamConfigs));
    }
    return r;
}

PUBLIC gg_bool gg_avc_cache_setup(id self, SEL cmd, id blob, setup_fn orig) {
    struct neg_state *t;
    if (!blob || !ready() || guard_off() || !(t = thread_state(1))) return orig(self, cmd, blob);
    unsigned long limit = count_of(MSG(id, blob, s_streamGroups)), done = 0;
    for (;;) {
        t->active = 1; t->have = 0;
        gg_bool r = orig(self, cmd, blob);
        t->active = 0;
        char g[5], m[5];
        fcc(t->gid, g); fcc(t->mt, m);
        if (r) {
            if (t->have) LOG("NATIVE-PARTIAL grup " PUB " (" PUB ") a eșuat, dar metoda nativă a întors DA; neatins", g, m);
            if (done) LOG("RESULT OK după %lu grup(uri) omis(e)", done);
            return r;
        }
        if (!t->have) return r;                     /* esec din alt motiv: nativ */
        if (t->mt != MT_VIDEO || t->n0 == 0 || t->n1 != 0) {
            LOG("NATIVE grup " PUB " (" PUB ") a eșuat cu %lu→%lu configurații; nu e un grup video golit de codecuri, rezultat nativ",
                g, m, t->n0, t->n1);
            return r;
        }
        char gl[96];
        if (done >= limit || !gg_avc_guard_omit_group(blob, t->gid)) {
            group_list(blob, gl, sizeof gl);
            LOG("KEEP grupul " PUB " nu poate fi omis (grupurile blobului: [" PUB "]); rezultat nativ", g, gl);
            return r;
        }
        done++;
        __atomic_add_fetch(&omitted_total, 1, __ATOMIC_RELAXED);
        group_list(blob, gl, sizeof gl);
        LOG("OMIT grupul video " PUB ": negociatorul nativ i-a eliminat toate cele %lu configurații (codec nedecodabil local); "
            "reiau negocierea fără el (%lu), rămân [" PUB "]", g, t->n0, done, gl);
    }
}

#ifdef GG_AVC_TEST                                  /* numai in varianta de proba; varianta de cache exporta exact cele doua functii */
PUBLIC int gg_avc_guard_state(unsigned long *omitted) {
    if (omitted) *omitted = __atomic_load_n(&omitted_total, __ATOMIC_RELAXED);
    return __atomic_load_n(&state, __ATOMIC_ACQUIRE);
}
PUBLIC int gg_avc_test_ready(void) { return ready(); }
#endif
