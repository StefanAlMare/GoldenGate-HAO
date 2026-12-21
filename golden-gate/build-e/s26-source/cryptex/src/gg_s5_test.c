/* MBP91 - testul gazdei pentru garda FaceTime r4 (cache). Reia clasele false si scenariile S1-S10 din testul r3 (fisier neschimbat).
 *   sim LIB PY SALT   garda r4 prin salturile reale generate de gg_s5_salt.py, apoi fire paralele
 *   refuz-X LIB PY SALT  X = conv | tip | accesoriu | proces: garda trebuie sa ramana nativa
 *   rand-r3 LIB / rand-r4 LIB PY SALT   aceleasi 20000 de negocieri pseudoaleatoare; iesirile se compara intre ele
 *   real LIB          AVConference-ul acestui Mac: verificarile gardei si omiterea pe bloburi reale */
#define main r3_main
#include "gg_avc_guard_test_r3.c"
#undef main
#include <pthread.h>
#include <sys/mman.h>
static void *LIB; static unsigned char *page;
static void *need(const char *n) { void *p = dlsym(LIB, n); if (!p) { printf("FAIL  lipseste %s\n", n); exit(1); } return p; }
static void jump_abs(unsigned char *p, void *to) { p[0] = 0x48; p[1] = 0xb8; memcpy(p + 2, &to, 8); p[10] = 0xff; p[11] = 0xe0; }
static int install(const char *lib, const char *py, const char *tool) {
    LIB = dlopen(lib, RTLD_NOW); CHECK(LIB != NULL, "biblioteca incarcata%s%s", LIB ? "" : ": ", LIB ? "" : dlerror()); if (!LIB) return 0;
    st_fn = (int (*)(unsigned long *))need("gg_avc_guard_state");
    page = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    Method ms = class_getInstanceMethod(NegC, S("setupStreamGroupsWithRemoteMediaBlob:")), mn = class_getInstanceMethod(NegC, S("negotiateStreamGroupConfig:remoteInviteBlob:"));
    jump_abs(page + 512, (void *)method_getImplementation(ms)); jump_abs(page + 544, (void *)method_getImplementation(mn));
    char cmd[2048]; snprintf(cmd, sizeof cmd, "'%s' -I -B '%s' %p %p %p %p %p", py, tool, (void *)page, need("gg_avc_cache_setup"), (void *)(page + 512), need("gg_avc_cache_neg"), (void *)(page + 544));
    FILE *f = popen(cmd, "r"); char row[2][128] = {"", ""}; int n = f ? fscanf(f, "%127s %127s", row[0], row[1]) : 0; if (f) pclose(f);
    CHECK(n == 2 && strlen(row[0]) == 60 && strlen(row[1]) == 60, "salturile generate de unealta de construire (30 + 30 de octeti)");
    for (int k = 0; k < 2; k++) for (int i = 0; i < 30; i++) { unsigned v; sscanf(row[k] + 2 * i, "%2x", &v); page[30 * k + i] = (unsigned char)v; }
    if (mprotect(page, 4096, PROT_READ | PROT_EXEC)) { CHECK(0, "pagina nu se poate executa"); return 0; }
    method_setImplementation(ms, (IMP)(void *)page); method_setImplementation(mn, (IMP)(void *)(page + 30));
    return 1;
}
static void scenarios(void) {
    const spec s1[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 2, 0}, {CAM2, VIDE, 2, 0, 0}, {CAMW, VIDE, 2, 2, 0}};
    scen("S1 apelul observat (cam2 doar HEVC)", s1, 4, 1, "micr,came,camw", "micr,came,camw", 2, 1);
    const spec s2[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 3, 0}}; scen("S2 totul decodabil", s2, 2, 1, "micr,came", "micr,came", 1, 0);
    const spec s3[] = {{MICR, SOUN, 1, 0, 0}, {CAME, VIDE, 3, 3, 0}}; scen("S3 grup audio esuat", s3, 2, 0, "", "micr,came", 1, 0);
    const spec s4[] = {{CAM2, VIDE, 2, 0, 0}}; scen("S4 singurul grup", s4, 1, 0, "", "cam2", 1, 0);
    const spec s5[] = {{CAME, VIDE, 2, 0, 0}, {CAM2, VIDE, 2, 0, 0}, {MICR, SOUN, 1, 1, 0}}; scen("S5 doua grupuri video nedecodabile", s5, 3, 1, "micr", "micr", 3, 2);
    setenv("GG_AVC_GUARD_DISABLE", "1", 1); scen("S6 comutatorul pornit", s1, 4, 0, "", "micr,came,cam2,camw", 1, 0); unsetenv("GG_AVC_GUARD_DISABLE");
    const spec s7[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 3, 1}}; scen("S7 esec fara taiere", s7, 2, 0, "", "micr,came", 1, 0);
    const spec s8[] = {{MICR, SOUN, 1, 1, 0}, {CAM2, VIDE, 0, 0, 0}}; scen("S8 grup video gol de la inceput", s8, 2, 0, "", "micr,cam2", 1, 0);
    const spec s10[] = {{MICR, SOUN, 1, 1, 0}, {FCC('x', 'x', 'x', 'x'), FCC('x', 'x', 'x', 'x'), 2, 0, 0}}; scen("S10 tip media necunoscut", s10, 2, 0, "", "micr,xxxx", 1, 0);
    Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new(); Cfg *k = (Cfg *)new_obj(CfgC, sizeof(Cfg)); k->gid = CAM2; k->mt = VIDE; k->configs = arr_new(); arr_add(k->configs, (id)k);
    gg_bool r = MSG(gg_bool, (id)n, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (id)k, nil);
    CHECK(!r && arr_count(k->configs) == 0, "S9a negociere directa, in afara negocierii invelite: nativ");
    scen("S9b urmatoarea nu mosteneste esecul", s2, 2, 1, "micr,came", "micr,came", 1, 0);
}
static void *worker(void *arg) {
    long bad = 0; unsigned seed = (unsigned)(uintptr_t)arg;
    for (int i = 0; i < 2000; i++) {
        int nd = (int)(rand_r(&seed) % 3);
        const spec sp[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 2, nd > 1 ? 0 : 2, 0}, {CAM2, VIDE, 2, nd > 0 ? 0 : 2, 0}};
        id b = mk_blob(sp, 3); Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new();
        gg_bool r = MSG(gg_bool, (id)n, S("setupStreamGroupsWithRemoteMediaBlob:"), b);
        if (!r || n->setup_calls != nd + 1 || arr_count(n->negotiated) != (unsigned long)(3 - nd) || arr_count(MSG(id, b, S("streamGroups"))) != (unsigned long)(3 - nd)) bad++;
    }
    return (void *)bad;
}
static int rnd(void) {
    static const uint32_t G[] = {MICR, CAME, CAM2, CAMW, FCC('x', 'x', 'x', 'x')}, M[] = {VIDE, VIDE, VIDE, SOUN, FCC('m', 'e', 't', 'a'), FCC('q', 'q', 'q', 'q')};
    unsigned seed = 20261220; unsigned long omis0 = 0, omis = 0; st_fn(&omis0);
    for (int i = 0; i < 20000; i++) {
        spec sp[6]; int k = (int)(rand_r(&seed) % 7);
        for (int j = 0; j < k; j++) { sp[j].gid = G[rand_r(&seed) % 5]; sp[j].mt = M[rand_r(&seed) % 6]; sp[j].n = rand_r(&seed) % 4; sp[j].ndec = rand_r(&seed) % 3; sp[j].nosup = rand_r(&seed) % 8 == 0; }
        int nil_blob = rand_r(&seed) % 50 == 0; id b = nil_blob ? nil : mk_blob(sp, k); Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new();
        gg_bool r = MSG(gg_bool, (id)n, S("setupStreamGroupsWithRemoteMediaBlob:"), b); char a[64], c[64] = "nil"; ids(n->negotiated, a); if (b) ids(MSG(id, b, S("streamGroups")), c);
        st_fn(&omis); printf("%d %d [%s] [%s] %ld %lu\n", i, r, a, c, n->setup_calls, omis - omis0);
    }
    return 0;
}
static gg_bool imp_b(id s, SEL c, id b) { (void)s; (void)c; (void)b; return 0; }
int main(int argc, char **argv) {
    const char *m = argv[1]; if (argc < 3) return 2;
    if (!strcmp(m, "rand-r3")) { make_classes(1); LIB = dlopen(argv[2], RTLD_NOW); if (!LIB) return 1; st_fn = need("gg_avc_guard_state"); if (st_fn(NULL) != 1) { fprintf(stderr, "r3 neinstalat\n"); return 1; } return rnd(); }
    if (!strcmp(m, "real")) {
        CHECK(dlopen(AVC_PATH, RTLD_NOW) != NULL, "AVConference incarcat"); LIB = dlopen(argv[2], RTLD_NOW); if (!LIB) return 1;
        int (*rdy)(void) = need("gg_avc_test_ready"); int (*omit)(id, uint32_t) = need("gg_avc_guard_omit_group");
        CHECK(rdy() == 1, "verificarile gardei trec pe clasele reale ale acestui Mac");
        Class gc = objc_lookUpClass("VCMediaNegotiationBlobV2StreamGroup"); /* cam2 nu exista in AVConference din 26.7 (acelasi rezultat ca la S25); aici se foloseste camw */ const uint32_t L[] = {MICR, CAME, CAMW}; id b = new_of("VCMediaNegotiationBlobV2");
        for (int i = 0; i < 3; i++) { id g = new_of("VCMediaNegotiationBlobV2StreamGroup"); MSG(void, g, S("setStreamGroup:"), conv(gc, "streamGroupFromStreamGroupID:", L[i])); MSG(void, b, S("addStreamGroups:"), g); }
        char x[64], y[64]; ids(MSG(id, b, S("streamGroups")), x); int r = omit(b, CAMW); ids(MSG(id, b, S("streamGroups")), y);
        CHECK(r == 1 && !strcmp(x, "micr,came,camw") && !strcmp(y, "micr,came"), "blob real: [%s] -> omite camw -> [%s]", x, y);
        CHECK(omit(b, CAMW) == 0 && omit(b, CAME) == 1 && omit(b, MICR) == 0, "blob real: grup absent neomis, ultimul grup neomis");
    } else if (argc < 5) return 2;
    else if (!strcmp(m, "rand-r4")) { make_classes(1); if (!install(argv[2], argv[3], argv[4]) || nfail) return 1; printf("--\n"); return rnd(); }
    else if (!strcmp(m, "sim")) {
        make_classes(1); if (!install(argv[2], argv[3], argv[4])) return 1;
        CHECK(st_fn(NULL) == 0, "inainte de prima negociere garda nu a facut nimic (stare 0, fara constructor)"); scenarios(); CHECK(st_fn(NULL) == 1, "garda activa dupa prima negociere");
        pthread_t t[8]; long bad = 0; for (long i = 0; i < 8; i++) pthread_create(&t[i], NULL, worker, (void *)(i + 1)); for (int i = 0; i < 8; i++) { void *v; pthread_join(t[i], &v); bad += (long)v; }
        CHECK(bad == 0, "8 fire x 2000 de negocieri simultane: %ld gresite", bad);
    } else if (!strncmp(m, "refuz-", 6)) {
        const char *x = m + 6; int proces = !strcmp(x, "proces"); make_classes(strcmp(x, "conv") != 0);
        if (!strcmp(x, "tip")) { NegC = objc_allocateClassPair(NegC, "GGSub", 0); objc_registerClassPair(NegC); class_replaceMethod(objc_lookUpClass("VCMediaNegotiatorV2"), S("setupStreamGroupsWithRemoteMediaBlob:"), (IMP)n_setup, "c24@0:8@16");
            Class z = objc_lookUpClass("VCMediaNegotiatorV2"); objc_disposeClassPair(NegC); NegC = objc_allocateClassPair(objc_lookUpClass("NSObject"), "GGNeg", 0); class_addIvar(NegC, "negotiated", 8, 3, "@"); class_addIvar(NegC, "calls", 8, 3, "q");
            class_addMethod(NegC, S("setupStreamGroupsWithRemoteMediaBlob:"), (IMP)n_setup, "B24@0:8@16"); class_addMethod(NegC, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (IMP)n_negotiate, "c32@0:8@16@24"); objc_registerClassPair(NegC);
            objc_disposeClassPair(z); z = objc_allocateClassPair(objc_lookUpClass("NSObject"), "VCMediaNegotiatorV2", 0); class_addMethod(z, S("setupStreamGroupsWithRemoteMediaBlob:"), (IMP)imp_b, "B24@0:8@16"); class_addMethod(z, S("negotiateStreamGroupConfig:remoteInviteBlob:"), (IMP)n_negotiate, "c32@0:8@16@24"); objc_registerClassPair(z); }
        if (!strcmp(x, "accesoriu")) { objc_disposeClassPair(CfgC); CfgC = objc_allocateClassPair(objc_lookUpClass("NSObject"), "VCMediaNegotiatorStreamGroupConfiguration", 0); class_addIvar(CfgC, "a", 16, 3, "{a=IIII}"); class_addIvar(CfgC, "configs", 8, 3, "@"); class_addMethod(CfgC, S("groupID"), (IMP)c_gid, "I16@0:8"); class_addMethod(CfgC, S("mediaType"), (IMP)c_mt, "I16@0:8"); objc_registerClassPair(CfgC); }
        if (proces) setprogname("screensharingd"); if (!install(argv[2], argv[3], argv[4])) return 1;
        const spec s1[] = {{MICR, SOUN, 1, 1, 0}, {CAME, VIDE, 3, 2, 0}, {CAM2, VIDE, 2, 0, 0}};
        id b = mk_blob(s1, 3); Neg *n = (Neg *)new_obj(NegC, sizeof(Neg)); n->negotiated = arr_new(); gg_bool r = MSG(gg_bool, (id)n, S("setupStreamGroupsWithRemoteMediaBlob:"), b);
        CHECK(!r && n->setup_calls == 1 && arr_count(MSG(id, b, S("streamGroups"))) == 3, "%s: rezultat nativ, o singura trecere, blobul neatins", m);
        CHECK(st_fn(NULL) == (proces ? -2 : -1), "%s: stare %d", m, st_fn(NULL));
    } else return 2;
    printf("REZULTAT PASS=%d FAIL=%d\n", npass, nfail); return nfail != 0;
}
