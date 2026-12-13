/* gg_avc_guard_test — calificarea GG-HAO-AVC-GROUPGUARD r1 fără a atinge avconferenced.
 *   gg_avc_guard_test sim  <libGGAVCGuard>   clase false cu numele reale și semantica nativă dovedită (Sonda16):
 *                                             10 scenarii; nu încarcă AVConference.
 *   gg_avc_guard_test real <libGGAVCGuard>   (doar macOS) încarcă AVConference, apoi garda: verifică instalarea pe
 *                                             clasele reale și omiterea unui grup dintr-un VCMediaNegotiationBlobV2 real.
 * Ieșire: linii „PASS …” / „FAIL …”, apoi „REZULTAT PASS=n FAIL=m”; cod 0 doar dacă FAIL=0. */
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef __APPLE__
#define MSG(T, o, s, ...) (((T(*)(id, SEL, ...))objc_msgSend)((o), (s), ##__VA_ARGS__))
#else
#define MSG(T, o, s, ...) (((T(*)(id, SEL, ...))(void (*)(void))objc_msg_lookup((o), (s)))((o), (s), ##__VA_ARGS__))
#endif
typedef signed char gg_bool;
#define FCC(a, b, c, d) ((uint32_t)(a) << 24 | (uint32_t)(b) << 16 | (uint32_t)(c) << 8 | (uint32_t)(d))
#define VIDE FCC('v', 'i', 'd', 'e')
#define SOUN FCC('s', 'o', 'u', 'n')
#define MICR FCC('m', 'i', 'c', 'r')
#define CAME FCC('c', 'a', 'm', 'e')
#define CAM2 FCC('c', 'a', 'm', '2')
#define CAMW FCC('c', 'a', 'm', 'w')
static int npass, nfail;
#define CHECK(c, ...) do { if (c) { npass++; printf("PASS  "); } else { nfail++; printf("FAIL  "); } printf(__VA_ARGS__); printf("\n"); } while (0)
static SEL S(const char *n) { return sel_registerName(n); }
static void fcc(uint32_t v, char *o) { for (int i = 0; i < 4; i++) o[i] = (char)(v >> (24 - 8 * i)); o[4] = 0; }

/* ---------- tablou: NSMutableArray pe macOS, GGArr (cu numărare de referințe) în simularea Linux ---------- */
#ifdef __APPLE__
static id arr_new(void) { return MSG(id, MSG(id, (id)objc_lookUpClass("NSMutableArray"), S("alloc")), S("init")); }
static void arr_add(id a, id o) { MSG(void, a, S("addObject:"), o); }
static void arr_clear(id a) { MSG(void, a, S("removeAllObjects")); }
static void retain_(id o) { MSG(id, o, S("retain")); }
static void release_(id o) { MSG(void, o, S("release")); }
#else
typedef struct { Class isa; id *it; unsigned long n, cap; long rc; } GGArr;
static Class ArrC;
static unsigned long a_count(id s, SEL c) { (void)c; return ((GGArr *)s)->n; }
static id a_at(id s, SEL c, unsigned long i) { (void)c; GGArr *a = (GGArr *)s; if (i >= a->n) { printf("FAIL  index %lu ≥ %lu\n", i, a->n); nfail++; return nil; } return a->it[i]; }
static void a_add(id s, SEL c, id o) { (void)c; GGArr *a = (GGArr *)s; if (a->n == a->cap) { a->cap = a->cap ? 2 * a->cap : 8; a->it = realloc(a->it, a->cap * sizeof(id)); } a->it[a->n++] = o; }
static void a_clear(id s, SEL c) { (void)c; ((GGArr *)s)->n = 0; }
static void a_rm(id s, SEL c, unsigned long i) { (void)c; GGArr *a = (GGArr *)s; memmove(a->it + i, a->it + i + 1, (a->n - i - 1) * sizeof(id)); a->n--; }
static id a_retain(id s, SEL c) { (void)c; ((GGArr *)s)->rc++; return s; }
static void a_release(id s, SEL c) { (void)c; GGArr *a = (GGArr *)s; if (--a->rc == 0) { a->n = 0xdead; a->it = NULL; } }
static id arr_new(void) { GGArr *a = (GGArr *)class_createInstance(ArrC, sizeof(GGArr) - sizeof(Class)); a->rc = 1; return (id)a; }
static id a_copy(id s, SEL c) { (void)c; GGArr *a = (GGArr *)s; id m = arr_new(); for (unsigned long i = 0; i < a->n; i++) a_add(m, NULL, a->it[i]); return m; }
static void arr_add(id a, id o) { a_add(a, NULL, o); }
static void arr_clear(id a) { a_clear(a, NULL); }
static void retain_(id o) { a_retain(o, NULL); }
static void release_(id o) { a_release(o, NULL); }
#endif
static unsigned long arr_count(id a) { return MSG(unsigned long, a, S("count")); }
static id arr_at(id a, unsigned long i) { return MSG(id, a, S("objectAtIndex:"), i); }

/* ---------- clasele false: numele reale, semantica dovedită în dezasamblarea Sonda16 ---------- */
typedef struct { Class isa; id groups; } Blob;
typedef struct { Class isa; uint32_t gid, mt, n, ndec, nosup; } Grp;
typedef struct { Class isa; uint32_t gid, mt, nosup, pad; id configs; } Cfg;
typedef struct { Class isa; id negotiated; long setup_calls; } Neg;
static Class BlobC, GrpC, CfgC, NegC;
static id b_groups(id s, SEL c) { (void)c; return ((Blob *)s)->groups; }
static void b_set(id s, SEL c, id g) { (void)c; Blob *b = (Blob *)s; if (g) retain_(g); if (b->groups) release_(b->groups); b->groups = g; }
static uint32_t g_id(id s, SEL c) { (void)c; return ((Grp *)s)->gid; }
static uint32_t c_gid(id s, SEL c) { (void)c; return ((Cfg *)s)->gid; }
static uint32_t c_mt(id s, SEL c) { (void)c; return ((Cfg *)s)->mt; }
static id c_cfgs(id s, SEL c) { (void)c; return ((Cfg *)s)->configs; }
static id new_obj(Class k, size_t sz) { return class_createInstance(k, sz - sizeof(Class)); }

static gg_bool n_negotiate(id s, SEL c, id cfg, id blob) {          /* -negotiateStreamGroupConfig:remoteInviteBlob: */
    (void)c; (void)blob; Cfg *k = (Cfg *)cfg; Neg *n = (Neg *)s;
    if (k->mt != VIDE && k->mt != SOUN && k->mt != FCC('m', 'e', 't', 'a')) return 0;   /* afc24: tip necunoscut */
    if (k->nosup) return 0;                                            /* afc0a: fără plăți video locale, fără tăiere */
    uint32_t keep = k->pad;                                            /* câte configurații au codec decodabil */
    while (arr_count(k->configs) > keep) MSG(void, k->configs, S("removeObjectAtIndex:"), arr_count(k->configs) - 1);
    if (arr_count(k->configs)) arr_add(n->negotiated, cfg);            /* af91a: addObject în lista negociată */
    return arr_count(k->configs) != 0;
}
static gg_bool n_setup(id s, SEL c, id blob) {                       /* -setupStreamGroupsWithRemoteMediaBlob: */
    (void)c; Neg *n = (Neg *)s; n->setup_calls++;
    id groups = MSG(id, blob, S("streamGroups"));
    for (unsigned long i = 0; i < arr_count(groups); i++) {
        Grp *g = (Grp *)arr_at(groups, i);
        Cfg *k = (Cfg *)new_obj(CfgC, sizeof(Cfg));                    /* getStreamGroupConfig: — configurație nouă */
        k->gid = g->gid; k->mt = g->mt; k->nosup = g->nosup; k->pad = g->ndec; k->configs = arr_new();
        for (uint32_t j = 0; j < g->n; j++) arr_add(k->configs, (id)g);
        if (!MSG(gg_bool, s, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (id)k, blob)) {
            arr_clear(n->negotiated);                                  /* 0a17: removeAllObjects, întoarce NU */
            return 0;
        }
    }
    return 1;
}

static void make_classes(void) {
#ifndef __APPLE__
    Class root = objc_lookUpClass("Object");
    ArrC = objc_allocateClassPair(root, "GGArr", 0);
    class_addIvar(ArrC, "it", sizeof(id *), 3, "^@"); class_addIvar(ArrC, "n", 8, 3, "Q"); class_addIvar(ArrC, "cap", 8, 3, "Q"); class_addIvar(ArrC, "rc", 8, 3, "q");
    class_addMethod(ArrC, S("count"), (IMP)a_count, "Q16@0:8"); class_addMethod(ArrC, S("objectAtIndex:"), (IMP)a_at, "@24@0:8Q16");
    class_addMethod(ArrC, S("addObject:"), (IMP)a_add, "v24@0:8@16"); class_addMethod(ArrC, S("removeAllObjects"), (IMP)a_clear, "v16@0:8");
    class_addMethod(ArrC, S("removeObjectAtIndex:"), (IMP)a_rm, "v24@0:8Q16"); class_addMethod(ArrC, S("mutableCopy"), (IMP)a_copy, "@16@0:8");
    class_addMethod(ArrC, S("retain"), (IMP)a_retain, "@16@0:8"); class_addMethod(ArrC, S("release"), (IMP)a_release, "v16@0:8");
    objc_registerClassPair(ArrC);
#else
    Class root = objc_lookUpClass("NSObject");
#endif
    BlobC = objc_allocateClassPair(root, "VCMediaNegotiationBlobV2", 0);
    class_addIvar(BlobC, "groups", sizeof(id), 3, "@");
    class_addMethod(BlobC, S("streamGroups"), (IMP)b_groups, "@16@0:8"); class_addMethod(BlobC, S("setStreamGroups:"), (IMP)b_set, "v24@0:8@16");
    objc_registerClassPair(BlobC);
    GrpC = objc_allocateClassPair(root, "VCMediaNegotiationBlobV2StreamGroup", 0);
    class_addIvar(GrpC, "gid", 4, 2, "I"); class_addIvar(GrpC, "mt", 4, 2, "I"); class_addIvar(GrpC, "n", 4, 2, "I"); class_addIvar(GrpC, "ndec", 4, 2, "I"); class_addIvar(GrpC, "nosup", 4, 2, "I");
    class_addMethod(GrpC, S("streamGroup"), (IMP)g_id, "I16@0:8");
    objc_registerClassPair(GrpC);
    CfgC = objc_allocateClassPair(root, "VCMediaNegotiatorStreamGroupConfiguration", 0);
    class_addIvar(CfgC, "gid", 4, 2, "I"); class_addIvar(CfgC, "mt", 4, 2, "I"); class_addIvar(CfgC, "nosup", 4, 2, "I"); class_addIvar(CfgC, "pad", 4, 2, "I"); class_addIvar(CfgC, "configs", sizeof(id), 3, "@");
    class_addMethod(CfgC, S("groupID"), (IMP)c_gid, "I16@0:8"); class_addMethod(CfgC, S("mediaType"), (IMP)c_mt, "I16@0:8"); class_addMethod(CfgC, S("streamConfigs"), (IMP)c_cfgs, "@16@0:8");
    objc_registerClassPair(CfgC);
    NegC = objc_allocateClassPair(root, "VCMediaNegotiatorV2", 0);
    class_addIvar(NegC, "negotiated", sizeof(id), 3, "@"); class_addIvar(NegC, "calls", 8, 3, "q");
    class_addMethod(NegC, S("setupStreamGroupsWithRemoteMediaBlob:"), (IMP)n_setup, "c24@0:8@16");
    class_addMethod(NegC, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (IMP)n_negotiate, "c32@0:8@16@24");
    objc_registerClassPair(NegC);
}

typedef struct { uint32_t gid, mt, n, ndec, nosup; } spec;
static id mk_blob(const spec *sp, int k) {
    Blob *b = (Blob *)new_obj(BlobC, sizeof(Blob)); id a = arr_new();
    for (int i = 0; i < k; i++) {
        Grp *g = (Grp *)new_obj(GrpC, sizeof(Grp));
        g->gid = sp[i].gid; g->mt = sp[i].mt; g->n = sp[i].n; g->ndec = sp[i].ndec; g->nosup = sp[i].nosup; arr_add(a, (id)g);
    }
    b_set((id)b, NULL, a); release_(a); return (id)b;
}
static void ids(id a, char *out) {
    out[0] = 0;
    for (unsigned long i = 0; i < arr_count(a); i++) {
        id o = arr_at(a, i); uint32_t v = object_getClass(o) == CfgC ? ((Cfg *)o)->gid : MSG(uint32_t, o, S("streamGroup"));
        char f[5]; fcc(v, f); if (i) strcat(out, ","); strcat(out, f);
    }
}
static int (*st_fn)(unsigned long *);
static void scen(const char *name, const spec *sp, int k, int want_ok, const char *want_neg, const char *want_blob, long want_calls, unsigned long want_omit) {
    id blob = mk_blob(sp, k); Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new();
    unsigned long o0 = 0, o1 = 0; st_fn(&o0);
    gg_bool r = MSG(gg_bool, (id)n, S("setupStreamGroupsWithRemoteMediaBlob:"), blob);
    st_fn(&o1);
    char gn[64], gb[64]; ids(n->negotiated, gn); ids(MSG(id, blob, S("streamGroups")), gb);
    int ok = (!!r == want_ok) && !strcmp(gn, want_neg) && !strcmp(gb, want_blob) && n->setup_calls == want_calls && o1 - o0 == want_omit;
    CHECK(ok, "%s: rezultat %s, negociate [%s], blob [%s], apeluri native %ld, omise %lu (așteptat %s, [%s], [%s], %ld, %lu)",
          name, r ? "DA" : "NU", gn, gb, n->setup_calls, o1 - o0, want_ok ? "DA" : "NU", want_neg, want_blob, want_calls, want_omit);
}

static int run_sim(const char *lib) {
    make_classes();
    void *h = dlopen(lib, RTLD_NOW);
    CHECK(h != NULL, "garda încărcată: %s", h ? lib : dlerror());
    if (!h) return 1;
    st_fn = (int (*)(unsigned long *))dlsym(h, "gg_avc_guard_state");
    CHECK(st_fn && st_fn(NULL) == 1, "garda instalată pe clasele cu tipurile dovedite (stare %d)", st_fn ? st_fn(NULL) : -9);
    if (!st_fn || st_fn(NULL) != 1) return 1;
    const spec s1[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 2, 0}, {CAM2, VIDE, 2, 0, 0}, {CAMW, VIDE, 2, 2, 0}};
    scen("S1 apelul observat (cam2 doar HEVC)", s1, 4, 1, "micr,came,camw", "micr,came,camw", 2, 1);
    const spec s2[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 3, 0}};
    scen("S2 totul decodabil", s2, 2, 1, "micr,came", "micr,came", 1, 0);
    const spec s3[] = {{MICR, SOUN, 1, 0, 0}, {CAME, VIDE, 3, 3, 0}};
    scen("S3 grup audio eșuat (nu e video)", s3, 2, 0, "", "micr,came", 1, 0);
    const spec s4[] = {{CAM2, VIDE, 2, 0, 0}};
    scen("S4 singurul grup (nu se golește blobul)", s4, 1, 0, "", "cam2", 1, 0);
    const spec s5[] = {{CAME, VIDE, 2, 0, 0}, {CAM2, VIDE, 2, 0, 0}, {MICR, SOUN, 1, 1, 0}};
    scen("S5 două grupuri video nedecodabile (rămâne sunetul)", s5, 3, 1, "micr", "micr", 3, 2);
    setenv("GG_AVC_GUARD_DISABLE", "1", 1);
    scen("S6 comutatorul pornit (rezultat nativ)", s1, 4, 0, "", "micr,came,cam2,camw", 1, 0);
    unsetenv("GG_AVC_GUARD_DISABLE");
    const spec s7[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 3, 1}};
    scen("S7 eșec fără tăiere (fără plăți video locale)", s7, 2, 0, "", "micr,came", 1, 0);
    const spec s8[] = {{MICR, SOUN, 1, 1, 0}, {CAM2, VIDE, 0, 0, 0}};
    scen("S8 grup video fără configurații de la început", s8, 2, 0, "", "micr,cam2", 1, 0);
    const spec s10[] = {{MICR, SOUN, 1, 1, 0}, {FCC('x', 'x', 'x', 'x'), FCC('x', 'x', 'x', 'x'), 2, 0, 0}};
    scen("S10 tip media necunoscut", s10, 2, 0, "", "micr,xxxx", 1, 0);
    /* S9: martorul nu acționează în afara negocierii învelite, iar starea nu rămâne agățată */
    { Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new();
      Cfg *k = (Cfg *)new_obj(CfgC, sizeof(Cfg)); k->gid = CAM2; k->mt = VIDE; k->configs = arr_new(); arr_add(k->configs, (id)k); arr_add(k->configs, (id)k);
      gg_bool r = MSG(gg_bool, (id)n, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (id)k, nil);
      CHECK(!r && arr_count(k->configs) == 0, "S9a negociere directă (în afara gărzii): NU, nativ");
      scen("S9b negocierea următoare nu moștenește eșecul", s2, 2, 1, "micr,came", "micr,came", 1, 0); }
    return 0;
}

#ifdef __APPLE__
static int run_real(const char *lib) {
    const char *avc = "/System/Library/PrivateFrameworks/AVConference.framework/Versions/A/AVConference";
    void *a = dlopen(avc, RTLD_NOW);
    CHECK(a != NULL, "AVConference încărcat");
    if (!a) return 1;
    Class c = objc_lookUpClass("VCMediaNegotiatorV2");
    Method ms = c ? class_getInstanceMethod(c, S("setupStreamGroupsWithRemoteMediaBlob:")) : NULL;
    Method mn = c ? class_getInstanceMethod(c, S("negotiateStreamGroupConfig:remoteInviteBlob:")) : NULL;
    IMP is0 = ms ? method_getImplementation(ms) : NULL, in0 = mn ? method_getImplementation(mn) : NULL;
    CHECK(ms && !strcmp(method_getTypeEncoding(ms), "c24@0:8@16") && mn && !strcmp(method_getTypeEncoding(mn), "c32@0:8@16@24"),
          "metodele reale există cu tipurile dovedite");
    void *h = dlopen(lib, RTLD_NOW);
    CHECK(h != NULL, "garda încărcată după AVConference: %s", h ? lib : dlerror());
    if (!h) return 1;
    int (*st)(unsigned long *) = (int (*)(unsigned long *))dlsym(h, "gg_avc_guard_state");
    int (*omit)(id, uint32_t) = (int (*)(id, uint32_t))dlsym(h, "gg_avc_guard_omit_group");
    CHECK(st && st(NULL) == 1, "garda instalată pe clasa reală (stare %d)", st ? st(NULL) : -9);
    Dl_info d1, d2; IMP is1 = method_getImplementation(ms), in1 = method_getImplementation(mn);
    int in_guard = dladdr((void *)is1, &d1) && dladdr((void *)in1, &d2) && strstr(d1.dli_fname, "GGAVC") && strstr(d2.dli_fname, "GGAVC");
    CHECK(is1 != is0 && in1 != in0 && in_guard, "ambele metode trec acum prin gardă (%s)", in_guard ? d1.dli_fname : "?");
    Dl_info d0; CHECK(dladdr((void *)is0, &d0) && strstr(d0.dli_fname, "AVConference"), "originalul păstrat e cel din AVConference");
    /* omiterea pe un VCMediaNegotiationBlobV2 real (PBCodable), cu funcția folosită de gardă */
    id blob = MSG(id, MSG(id, (id)objc_lookUpClass("VCMediaNegotiationBlobV2"), S("alloc")), S("init"));
    uint32_t gl[] = {MICR, CAME, CAM2, CAMW};
    for (int i = 0; i < 4; i++) {
        id g = MSG(id, MSG(id, (id)objc_lookUpClass("VCMediaNegotiationBlobV2StreamGroup"), S("alloc")), S("init"));
        MSG(void, g, S("setStreamGroup:"), gl[i]); MSG(void, blob, S("addStreamGroups:"), g); MSG(void, g, S("release"));
    }
    char b0[64], b1[64]; ids(MSG(id, blob, S("streamGroups")), b0);
    int r1 = omit(blob, CAM2); ids(MSG(id, blob, S("streamGroups")), b1);
    CHECK(!strcmp(b0, "micr,came,cam2,camw") && r1 == 1 && !strcmp(b1, "micr,came,camw"), "blob real: [%s] → omit cam2 → [%s]", b0, b1);
    CHECK(omit(blob, FCC('n', 'o', 'p', 'e')) == 0, "blob real: un grup absent nu se omite");
    id one = MSG(id, MSG(id, (id)objc_lookUpClass("VCMediaNegotiationBlobV2"), S("alloc")), S("init"));
    id g = MSG(id, MSG(id, (id)objc_lookUpClass("VCMediaNegotiationBlobV2StreamGroup"), S("alloc")), S("init"));
    MSG(void, g, S("setStreamGroup:"), CAM2); MSG(void, one, S("addStreamGroups:"), g); MSG(void, g, S("release"));
    CHECK(omit(one, CAM2) == 0 && arr_count(MSG(id, one, S("streamGroups"))) == 1, "blob real: singurul grup nu se omite");
    MSG(void, blob, S("release")); MSG(void, one, S("release"));
    return 0;
}
#endif

int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "folosire: %s sim|real <libGGAVCGuard>\n", argv[0]); return 2; }
    int rc = 1;
    if (!strcmp(argv[1], "sim")) rc = run_sim(argv[2]);
#ifdef __APPLE__
    else if (!strcmp(argv[1], "real")) rc = run_real(argv[2]);
#endif
    printf("REZULTAT PASS=%d FAIL=%d\n", npass, nfail);
    return (rc || nfail) ? 1 : 0;
}
