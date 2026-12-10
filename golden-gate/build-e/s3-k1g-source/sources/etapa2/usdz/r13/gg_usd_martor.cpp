// GG-USDZ-R13 martor OpenUSD minimal r5 (09.12.2026, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §6, §18).
// r5: + testele dlsym (patch 18): sub dyld, dlsym pe un handle dlopen fără RTLD_FIRST caută în imagine și în dependențele
// ei (în adâncime, fără upward); cu RTLD_FIRST doar în imagine. În R12, Preview a cerut handle-ului lui _USDKit_RealityKit
// simbolul USDLib_PostPluginLoadCallback, exportat doar de dependența lui USDKit: sub HAO NULL, pluginul de randare
// rămâne neînregistrat și CoreUSDEdit cade la 0x10.
//   dlsym-dep   (argv[2] = directorul bibliotecilor de test libgga → libggb, libggc → libgga): dlsym(libgga, gg_dep_fn)
//               = dlsym(libggb, gg_dep_fn) și se apelează (0x4242); gradul 2 prin libggc; o dată din libggb (gg_dep_var);
//               RTLD_FIRST: gg_dep_fn NULL, gg_a_fn găsit; un nume absent: NULL și dlerror.
//   dlsym-real  dlopen(_USDKit_RealityKit.framework/_USDKit_RealityKit) ca PlugPlugin::_Load, dlsym USDLib_PostPluginLoadCallback
//               = dlsym(USDKit, același nume); funcția NU se apelează. În nativ, fără imagine: NA.
// GG-USDZ-R12 martor OpenUSD minimal r4 (09.12.2026, GG-ISS-032/055, mandatul GG-USDZ-INITIALIZATION-R8 §6, §18).
// r4: + testul alias (patch 16 r2): o imagine din cache deschisă printr-o cale scrisă altfel (forma scurtă a framework-ului,
// Versions/Current) trebuie să dea ACEEAȘI copie ca deschiderea prin numele de instalare (în R11, SpatialPreviewServices a
// deschis RealityKit așa, iar 16 r1 a trimis calea la dyld nativ: 17 copii native ale unor imagini deja oaspete).
// r3: + testul dlopen (patch 16): dlopen-ul codului oaspete trebuie să dea aceeași copie OpenUSD ca legarea directă și
// să deschidă modulele CoreUSDEdit (doar în cache-ul arm64e), cum face OfClassFactory::add_module în Preview.
// r2: OpenUSD se leagă prin comenzile de încărcare, ca în Preview (r1 folosea dlopen/dlsym: sub HAO, dlopen-ul unui
// cod oaspete a dat copia NATIVĂ x86_64 a libusd_ms, iar CoreUSDEdit „no such file”, deci R9 nu a atins OpenUSD oaspete).
// Fără Preview, fără interfață, fără Metal. Același cod, două felii: arm64 (cod oaspete sub hao-r, OpenUSD din
// cache-ul arm64e) și x86_64 (nativ, oracolul: libusd_ms nativ). Un test pe rulare (argv[1]):
//   tlv-packed  CoreUSDEdit (descriptori TLV optimizați de cache): OfExpression::Binding::set_enabled/is_enabled,
//               pe firul principal și pe un fir nou (valoarea inițială din șablon = 1). Doar oaspete (CoreUSDEdit
//               e doar arm64e; legat slab: în felia nativă simbolurile sunt NULL, rezultat NA).
//   tlv-classic libusd_ms (descriptori clasici): TfScopeDescription pe firul principal și pe un fir nou, stiva
//               fiecărui fir citită cu TfGetThisThreadScopeDescriptionStack; firul iese (destructorii thread_local).
//   init        contractul Apple: usd_initialize(USDInitializeConfiguration) de 2 ori, apoi TfType::FindByName
//               pentru „UsdGeomMesh” și pentru un nume inexistent; GG_MARTOR_HOLD=<s> ține procesul viu la final.
//   alias       ModelIO, SceneKit (membri ai închiderii USD, rezidenți ca oaspete; în nativ există) și CoreUSDEdit (doar
//               arm64e): dlopen(Versions/A/X) apoi dlopen(X.framework/X) și dlopen(X.framework/Versions/Current/X); dlsym pe
//               un simbol al imaginii trebuie să dea aceeași adresă pe toate trei căile (CoreUSDEdit: și = legarea directă).
//   dlopen      dlopen(/usr/lib/usd/libusd_ms.dylib) + dlsym(usd_initialize) = adresa legată direct (o singură copie);
//               dlopen(CoreUSDEdit.framework/Versions/A/module/light_physical.dylib) + dlsym(on_register_module),
//               ca OfClassFactory::add_module → DsoFile → dso_open → dlopen (modulul doar în nativ lipsește: NA).
// Fiecare linie de rezultat începe cu „GG_M ”; ultima: „GG_M END <test> <PASS|FAIL|NA>”.
// Nu se eliberează nimic alocat de bibliotecă (vectorul întors rămâne alocat: alocatorul e al bibliotecii).
// Același fișier dă și bibliotecile-ciot pentru legare (doar numele de instalare contează; la rulare nu se încarcă):
//   -DGG_CIOT_USD  ciotul /usr/lib/usd/libusd_ms.dylib    -DGG_CIOT_CUE  ciotul CoreUSDEdit
#include <stddef.h>

#define PXR "__ZN32pxrInternal__aapl__pxrReserved__"
#define S_SC_CTOR  PXR "18TfScopeDescriptionC1EPKcRKNS_13TfCallContextE"
#define S_SC_DTOR  PXR "18TfScopeDescriptionD1Ev"
#define S_ST_THIS  PXR "36TfGetThisThreadScopeDescriptionStackEv"
#define S_CFG_CTOR PXR "26USDInitializeConfigurationC1Ev"
#define S_CFG_DTOR PXR "26USDInitializeConfigurationD1Ev"
#define S_USD_INIT PXR "14usd_initializeERKNS_26USDInitializeConfigurationE"
#define S_FIND     PXR "6TfType10FindByNameERKNSt3__112basic_stringIcNS1_11char_traitsIcEENS1_9allocatorIcEEEE"
#define S_TNAME    "__ZNK32pxrInternal__aapl__pxrReserved__6TfType11GetTypeNameEv"
#define S_ROOT     PXR "6TfType7GetRootEv"
#define S_SET_EN   "__ZN12OfExpression7Binding11set_enabledEb"
#define S_IS_EN    "__ZN12OfExpression7Binding10is_enabledEv"

#if defined(GG_CIOT_USD) || defined(GG_CIOT_CUE)
#define CIOT(id, s) extern "C" void id(void) __asm__(s); extern "C" void id(void) {}
#ifdef GG_CIOT_USD
CIOT(c0, S_SC_CTOR) CIOT(c1, S_SC_DTOR) CIOT(c2, S_ST_THIS) CIOT(c3, S_CFG_CTOR) CIOT(c4, S_CFG_DTOR)
CIOT(c5, S_USD_INIT) CIOT(c6, S_FIND) CIOT(c7, S_TNAME) CIOT(c8, S_ROOT)
#else
CIOT(c9, S_SET_EN) CIOT(c10, S_IS_EN)
#endif
#else
#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string>
#include <unistd.h>

struct CallCtx { const char *file, *function; size_t line; const char *pretty; bool hidden; };   // TfCallContext, 0x28 B
struct Vec { std::string *b, *e, *c; };   // std::vector<std::string> întors (indirect: x8 / rdi)

// aceleași tipuri ca în r1 (verificate de oracolul nativ în R9: N-tlv-classic și N-init PASS)
extern "C" {
void gg_sc_ctor(void *self, const char *desc, const CallCtx *ctx) __asm__(S_SC_CTOR);
void gg_sc_dtor(void *self) __asm__(S_SC_DTOR);
Vec gg_st_this(void) __asm__(S_ST_THIS);
void gg_cfg_ctor(void *self) __asm__(S_CFG_CTOR);
void gg_cfg_dtor(void *self) __asm__(S_CFG_DTOR);
void gg_usd_init(const void *cfg) __asm__(S_USD_INIT);
void *gg_find(const std::string *name) __asm__(S_FIND);
const std::string *gg_tname(void *const *self) __asm__(S_TNAME);
void *gg_root(void) __asm__(S_ROOT);
void gg_set_en(bool) __asm__(S_SET_EN) __attribute__((weak_import));
bool gg_is_en(void) __asm__(S_IS_EN) __attribute__((weak_import));
}

static void legat(const char *n, const void *p) { printf("GG_M legat %s %p\n", n, p); }

/* ---- tlv-packed */
static void *fir_packed(void *r)
{
    int *o = (int *)r;
    o[0] = gg_is_en();           /* fir nou: valoarea din șablon */
    gg_set_en(false);
    o[1] = gg_is_en();
    return NULL;
}
static int t_packed(void)
{
    legat("OfExpression::Binding::set_enabled", (const void *)&gg_set_en);
    legat("OfExpression::Binding::is_enabled", (const void *)&gg_is_en);
    if (!&gg_set_en || !&gg_is_en) { printf("GG_M NA CoreUSDEdit nu există aici (simbolurile legate slab sunt NULL)\n"); return 2; }
    int a0 = gg_is_en();
    gg_set_en(false);
    int a1 = gg_is_en();
    int o[2] = {-1, -1};
    pthread_t t;
    pthread_create(&t, NULL, fir_packed, o);
    pthread_join(t, NULL);
    int a2 = gg_is_en();
    gg_set_en(true);
    int a3 = gg_is_en();
    printf("GG_M packed principal: inițial=%d după set(false)=%d | fir nou: inițial=%d după set(false)=%d | principal după fir=%d după set(true)=%d\n",
           a0, a1, o[0], o[1], a2, a3);
    /* firul nou trebuie să vadă valoarea din șablon (1), nu pe a firului principal; firul principal nu vede
     * scrierea firului nou. a0 doar se afișează: inițializatorii CoreUSDEdit pot fi scris deja pe firul principal. */
    return !(a1 == 0 && o[0] == 1 && o[1] == 0 && a2 == 0 && a3 == 1);
}

/* ---- tlv-classic */
static const CallCtx CTX = {"gg_usd_martor.cpp", "martor", 1, "martor()", false};
static int last_is(const Vec &v, const char *want)
{
    size_t n = (size_t)(v.e - v.b);
    return n && !strcmp(v.b[n - 1].c_str(), want);
}
static void *fir_classic(void *r)
{
    long *o = (long *)r;
    Vec v0 = gg_st_this();
    o[0] = (long)(v0.e - v0.b);
    alignas(16) unsigned char obj[256];
    memset(obj, 0, sizeof obj);
    gg_sc_ctor(obj, "gg-martor-fir", &CTX);
    Vec v1 = gg_st_this();
    o[1] = (long)(v1.e - v1.b);
    o[2] = last_is(v1, "gg-martor-fir");
    gg_sc_dtor(obj);
    Vec v2 = gg_st_this();
    o[3] = (long)(v2.e - v2.b);
    return NULL;   /* iese firul: blocul TLV și destructorii thread_local */
}
static int t_classic(void)
{
    legat("TfScopeDescription::TfScopeDescription", (const void *)&gg_sc_ctor);
    legat("TfGetThisThreadScopeDescriptionStack", (const void *)&gg_st_this);
    Vec m0 = gg_st_this();
    long n0 = (long)(m0.e - m0.b);
    alignas(16) unsigned char obj[256];
    memset(obj, 0, sizeof obj);
    gg_sc_ctor(obj, "gg-martor-principal", &CTX);
    Vec m1 = gg_st_this();
    long n1 = (long)(m1.e - m1.b);
    int l1 = last_is(m1, "gg-martor-principal");
    long o[4] = {-1, -1, -1, -1};
    pthread_t t;
    pthread_create(&t, NULL, fir_classic, o);
    pthread_join(t, NULL);
    printf("GG_M classic fir: înainte=%ld cu descriere=%ld ultima-corectă=%ld după=%ld (firul a ieșit)\n", o[0], o[1], o[2], o[3]);
    Vec m2 = gg_st_this();
    long n2 = (long)(m2.e - m2.b);
    int l2 = last_is(m2, "gg-martor-principal");
    gg_sc_dtor(obj);
    Vec m3 = gg_st_this();
    long n3 = (long)(m3.e - m3.b);
    printf("GG_M classic principal: înainte=%ld cu descriere=%ld ultima-corectă=%d după fir=%ld ultima-corectă=%d după distrugere=%ld\n",
           n0, n1, l1, n2, l2, n3);
    return !(n1 == n0 + 1 && l1 && o[0] == 0 && o[1] == 1 && o[2] == 1 && o[3] == 0 && n2 == n1 && l2 && n3 == n0);
}

/* ---- init */
static int t_init(void)
{
    legat("usd_initialize", (const void *)&gg_usd_init);
    legat("TfType::FindByName", (const void *)&gg_find);
    alignas(16) unsigned char cfg[256];
    memset(cfg, 0, sizeof cfg);
    gg_cfg_ctor(cfg);
    printf("GG_M init usd_initialize 1 ...\n"); fflush(stdout);
    gg_usd_init(cfg);
    printf("GG_M init usd_initialize 1 întors\n"); fflush(stdout);
    gg_usd_init(cfg);
    printf("GG_M init usd_initialize 2 întors\n"); fflush(stdout);
    gg_cfg_dtor(cfg);
    std::string a("UsdGeomMesh"), b("GgNuExista");   /* scurte: fără alocare (SSO) */
    void *ta = gg_find(&a), *tb = gg_find(&b);
    const std::string *na = gg_tname(&ta), *nb = gg_tname(&tb);
    void *tr = gg_root();
    const std::string *nr = gg_tname(&tr);
    printf("GG_M init FindByName UsdGeomMesh -> %p „%s” | GgNuExista -> %p „%s” | rădăcina „%s” | același tip: %s\n",
           ta, na->c_str(), tb, nb->c_str(), nr->c_str(), ta == tb ? "da" : "nu");
    int ok = 1;   /* întoarcerea e criteriul aici; semantica = egalitatea liniei cu oracolul nativ (comanda) */
    const char *hold = getenv("GG_MARTOR_HOLD");
    if (hold && atoi(hold) > 0) { printf("GG_M HOLD pid %d %s s\n", getpid(), hold); fflush(stdout); sleep((unsigned)atoi(hold)); }
    return !ok;
}

/* ---- dlopen (16) */
static int t_dlopen(void)
{
    static const char *LUSD = "/usr/lib/usd/libusd_ms.dylib";
    static const char *MOD = "/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/module/light_physical.dylib";
    void *hu = dlopen(LUSD, RTLD_NOW);
    printf("GG_M dlopen libusd_ms %s\n", hu ? "deschis" : "EȘUAT");
    if (!hu) { printf("GG_M dlerror %s\n", dlerror()); return 1; }
    void *pi = dlsym(hu, &S_USD_INIT[1]), *pf = dlsym(hu, &S_FIND[1]);   /* dlsym: fără „_” din față */
    int same = pi && pi == (void *)&gg_usd_init && pf == (void *)&gg_find;
    printf("GG_M dlopen copia OpenUSD: dlsym usd_initialize %p, legat direct %p | FindByName %p, legat direct %p | aceeași copie: %s\n",
           pi, (void *)&gg_usd_init, pf, (void *)&gg_find, same ? "da" : "NU");
    if (!&gg_is_en) { printf("GG_M dlopen modul: NA (CoreUSDEdit nu există aici)\n"); return same ? 0 : 1; }
    void *hm = dlopen(MOD, RTLD_NOW);
    const char *err = hm ? NULL : dlerror();
    void *reg = hm ? dlsym(hm, "on_register_module") : NULL;
    printf("GG_M dlopen modul light_physical: %s | on_register_module %s%s%s\n", hm ? "deschis" : "EȘUAT",
           reg ? "găsit" : "LIPSĂ", err ? " | dlerror " : "", err ? err : "");
    return same && hm && reg ? 0 : 1;
}

/* ---- alias (16 r2) */
static int alias1(const char *dir, const char *x, const char *sym, const void *direct)
{
    char c[512], f1[512], f2[512];
    snprintf(c, sizeof c, "%s/%s.framework/Versions/A/%s", dir, x, x);
    snprintf(f1, sizeof f1, "%s/%s.framework/%s", dir, x, x);
    snprintf(f2, sizeof f2, "%s/%s.framework/Versions/Current/%s", dir, x, x);
    void *hc = dlopen(c, RTLD_NOW);
    if (!hc) {
        const char *e = dlerror();
        if (direct == NULL && !strcmp(x, "CoreUSDEdit")) { printf("GG_M alias %s: NA (nu există aici)\n", x); return 2; }
        printf("GG_M alias %s Versions/A: EȘUAT | dlerror %s\n", x, e ? e : "?");
        return 1;
    }
    void *pc = dlsym(hc, sym);
    if (direct && pc != direct) { printf("GG_M alias %s Versions/A: dlsym %p ≠ legat direct %p\n", x, pc, direct); return 1; }
    int bad = !pc;
    const char *forms[2] = {f1, f2}, *lab[2] = {"forma scurtă", "Versions/Current"};
    for (int k = 0; k < 2; k++) {
        void *h = dlopen(forms[k], RTLD_NOW);
        const char *e = h ? NULL : dlerror();
        void *p = h ? dlsym(h, sym) : NULL;
        int same = h && p && p == pc;
        bad |= !same;
        printf("GG_M alias %s %s: %s | %s %p, Versions/A %p | aceeași copie: %s%s%s\n", x, lab[k], h ? "deschis" : "EȘUAT",
               sym, p, pc, same ? "da" : "NU", e ? " | dlerror " : "", e ? e : "");
    }
    return bad;
}
static int t_alias(void)
{
    int a = alias1("/System/Library/Frameworks", "ModelIO", "OBJC_CLASS_$_MDLAsset", NULL);
    int b = alias1("/System/Library/Frameworks", "SceneKit", "OBJC_CLASS_$_SCNScene", NULL);
    int c = alias1("/System/Library/PrivateFrameworks", "CoreUSDEdit", &S_IS_EN[1], (const void *)&gg_is_en);
    printf("GG_M alias rezumat: ModelIO %s SceneKit %s CoreUSDEdit %s\n", a == 0 ? "PASS" : a == 2 ? "NA" : "FAIL",
           b == 0 ? "PASS" : b == 2 ? "NA" : "FAIL", c == 0 ? "PASS" : c == 2 ? "NA" : "FAIL");
    return (a == 1 || b == 1 || c == 1) ? 1 : 0;
}

/* ---- dlsym (18) */
static int dchk(const char *what, int ok, const char *detail)
{
    printf("GG_M dlsym %s: %s | %s\n", what, ok ? "da" : "NU", detail);
    return ok ? 0 : 1;
}
static int t_dlsym_dep(const char *dir)
{
    char pa[1024], pb[1024], pc[1024], d[512];
    snprintf(pa, sizeof pa, "%s/libgga.dylib", dir); snprintf(pb, sizeof pb, "%s/libggb.dylib", dir); snprintf(pc, sizeof pc, "%s/libggc.dylib", dir);
    void *ha = dlopen(pa, RTLD_NOW);
    const char *ea = ha ? NULL : dlerror();
    void *hb = dlopen(pb, RTLD_NOW), *hc = dlopen(pc, RTLD_NOW);
    printf("GG_M dlsym deschise: libgga %s libggb %s libggc %s%s%s\n", ha ? "da" : "NU", hb ? "da" : "NU", hc ? "da" : "NU", ea ? " | dlerror " : "", ea ? ea : "");
    if (!ha || !hb || !hc) return 1;
    int bad = 0;
    void *b = dlsym(hb, "gg_dep_fn"), *a = dlsym(ha, "gg_dep_fn"), *c = dlsym(hc, "gg_dep_fn");
    snprintf(d, sizeof d, "dlsym(libgga) %p, dlsym(libggb) %p", a, b);
    bad |= dchk("dependența directă (libgga → libggb)", b && a == b, d);
    if (b && a == b) { int v = ((int (*)(void))a)(); snprintf(d, sizeof d, "gg_dep_fn() = %#x", v); bad |= dchk("apelul prin adresa găsită", v == 0x4242, d); }
    snprintf(d, sizeof d, "dlsym(libggc) %p", c);
    bad |= dchk("gradul 2 (libggc → libgga → libggb)", b && c == b, d);
    void *v = dlsym(ha, "gg_dep_var"), *vb = dlsym(hb, "gg_dep_var");
    snprintf(d, sizeof d, "%p, în libggb %p", v, vb);
    bad |= dchk("o dată din dependență", vb && v == vb, d);
    void *hf = dlopen(pa, RTLD_NOW | RTLD_FIRST);
    void *f1 = hf ? dlsym(hf, "gg_dep_fn") : NULL, *f2 = hf ? dlsym(hf, "gg_a_fn") : NULL;
    snprintf(d, sizeof d, "handle %s, gg_dep_fn %p (trebuie NULL), gg_a_fn %p", hf ? "da" : "NU", f1, f2);
    bad |= dchk("RTLD_FIRST caută doar imaginea", hf && !f1 && f2, d);
    (void)dlerror();
    void *m = dlsym(ha, "gg_nu_exista_nicaieri");
    const char *e = dlerror();
    snprintf(d, sizeof d, "%p, dlerror %s", m, e ? "da" : "nu");
    bad |= dchk("un nume absent", !m && e, d);
    return bad;
}
static int t_dlsym_real(void)
{
    static const char *RK = "/System/Library/Frameworks/_USDKit_RealityKit.framework/_USDKit_RealityKit";
    static const char *UK = "/System/Library/Frameworks/USDKit.framework/Versions/A/USDKit";
    void *hr = dlopen(RK, RTLD_NOW);
    const char *er = hr ? NULL : dlerror();
    printf("GG_M dlsym real: dlopen _USDKit_RealityKit %s%s%s\n", hr ? "deschis" : "EȘUAT", er ? " | dlerror " : "", er ? er : "");
    if (!hr) return 2;
    void *hk = dlopen(UK, RTLD_NOW);
    void *s = dlsym(hr, "USDLib_PostPluginLoadCallback"), *k = hk ? dlsym(hk, "USDLib_PostPluginLoadCallback") : NULL;
    char d[256];
    snprintf(d, sizeof d, "dlsym(_USDKit_RealityKit) %p, dlsym(USDKit) %p (funcția nu se apelează)", s, k);
    return dchk("real USDLib_PostPluginLoadCallback prin dependența USDKit", k && s == k, d);
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IOLBF, 0);
    const char *t = argc > 1 ? argv[1] : "";
#if defined(__aarch64__)
    printf("GG_M felie arm64 (oaspete) test %s pid %d\n", t, getpid());
#else
    printf("GG_M felie x86_64 (nativ) test %s pid %d\n", t, getpid());
#endif
    int r = 1;
    if (!strcmp(t, "tlv-packed")) r = t_packed();
    else if (!strcmp(t, "tlv-classic")) r = t_classic();
    else if (!strcmp(t, "init")) r = t_init();
    else if (!strcmp(t, "dlopen")) r = t_dlopen();
    else if (!strcmp(t, "alias")) r = t_alias();
    else if (!strcmp(t, "dlsym-dep")) r = t_dlsym_dep(argc > 2 ? argv[2] : ".");
    else if (!strcmp(t, "dlsym-real")) r = t_dlsym_real();
    else printf("GG_M test necunoscut %s\n", t);
    printf("GG_M END %s %s\n", t, r == 0 ? "PASS" : r == 2 ? "NA" : "FAIL");
    return r == 0 ? 0 : r == 2 ? 2 : 1;
}
#endif
