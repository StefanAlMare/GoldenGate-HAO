// GG-USDZ-R9 martor OpenUSD minimal r1 (09.12.2026, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §6).
// Fără Preview, fără interfață, fără Metal. Același cod, două felii: arm64 (cod oaspete sub hao-r, OpenUSD din
// cache-ul arm64e) și x86_64 (nativ, oracolul: libusd_ms nativ). Un test pe rulare (argv[1]):
//   tlv-packed  CoreUSDEdit (descriptori TLV „packed”): OfExpression::Binding::set_enabled/is_enabled, pe firul
//               principal și pe un fir nou (valoarea inițială din șablon = 1). Doar oaspete (CoreUSDEdit e doar arm64e).
//   tlv-classic libusd_ms (descriptori clasici): TfScopeDescription pe firul principal și pe un fir nou, stiva
//               fiecărui fir citită cu TfGetThisThreadScopeDescriptionStack; firul iese (destructorii thread_local).
//   init        contractul Apple: usd_initialize(USDInitializeConfiguration) de 2 ori, apoi TfType::FindByName
//               pentru „UsdGeomMesh” și pentru un nume inexistent; GG_MARTOR_HOLD=<s> ține procesul viu la final.
// Fiecare linie de rezultat începe cu „GG_M ”; ultima: „GG_M END <test> <PASS|FAIL>”.
// Nu se eliberează nimic alocat de bibliotecă (vectorul întors rămâne alocat: alocatorul e al bibliotecii).
#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string>
#include <unistd.h>

#define NS "_ZN32pxrInternal__aapl__pxrReserved__"
static const char *USD = "/usr/lib/usd/libusd_ms.dylib";
static const char *CUE = "/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit";

struct CallCtx { const char *file, *function; size_t line; const char *pretty; bool hidden; };   // TfCallContext, 0x28 B
struct Vec { std::string *b, *e, *c; };   // std::vector<std::string> întors (indirect: x8 / rdi)

typedef void (*scope_ctor_t)(void *self, const char *desc, const CallCtx *ctx);
typedef void (*scope_dtor_t)(void *self);
typedef Vec (*scstack_fn)(void);
typedef void (*cfg_t)(void *self);
typedef void (*usd_init_t)(const void *cfg);
typedef void *(*find_t)(const std::string *name);
typedef void *(*root_t)(void);
typedef const std::string *(*tname_t)(void *const *self);
typedef void (*set_en_t)(bool);
typedef bool (*is_en_t)(void);

static void *H;
static void *sym(void *h, const char *n)
{
    void *p = dlsym(h, n);
    printf("GG_M sym %s %s %p\n", p ? "ok" : "LIPSA", n, p);
    if (!p) { printf("GG_M dlerror %s\n", dlerror()); fflush(stdout); }
    return p;
}

/* ---- tlv-packed */
static set_en_t set_en; static is_en_t is_en;
static void *fir_packed(void *r)
{
    int *o = (int *)r;
    o[0] = is_en();           /* fir nou: valoarea din șablon */
    set_en(false);
    o[1] = is_en();
    return NULL;
}
static int t_packed(void)
{
    void *h = dlopen(CUE, RTLD_NOW);
    printf("GG_M dlopen CoreUSDEdit %p\n", h);
    if (!h) { printf("GG_M NA CoreUSDEdit nu există aici (%s)\n", dlerror()); return 2; }
    set_en = (set_en_t)sym(h, "_ZN12OfExpression7Binding11set_enabledEb");
    is_en = (is_en_t)sym(h, "_ZN12OfExpression7Binding10is_enabledEv");
    if (!set_en || !is_en) return 1;
    int a0 = is_en();
    set_en(false);
    int a1 = is_en();
    int o[2] = {-1, -1};
    pthread_t t;
    pthread_create(&t, NULL, fir_packed, o);
    pthread_join(t, NULL);
    int a2 = is_en();
    set_en(true);
    int a3 = is_en();
    printf("GG_M packed principal: inițial=%d după set(false)=%d | fir nou: inițial=%d după set(false)=%d | principal după fir=%d după set(true)=%d\n",
           a0, a1, o[0], o[1], a2, a3);
    /* firul nou trebuie să vadă valoarea din șablon (1), nu pe a firului principal; firul principal nu vede
     * scrierea firului nou. a0 doar se afișează: inițializatorii CoreUSDEdit pot fi scris deja pe firul principal. */
    return !(a1 == 0 && o[0] == 1 && o[1] == 0 && a2 == 0 && a3 == 1);
}

/* ---- tlv-classic */
static scope_ctor_t sc_ctor; static scope_dtor_t sc_dtor; static scstack_fn st_this;
static const CallCtx CTX = {"gg_usd_martor.cpp", "martor", 1, "martor()", false};
static int last_is(const Vec &v, const char *want)
{
    size_t n = (size_t)(v.e - v.b);
    return n && !strcmp(v.b[n - 1].c_str(), want);
}
static void *fir_classic(void *r)
{
    long *o = (long *)r;
    Vec v0 = st_this();
    o[0] = (long)(v0.e - v0.b);
    alignas(16) unsigned char obj[256];
    memset(obj, 0, sizeof obj);
    sc_ctor(obj, "gg-martor-fir", &CTX);
    Vec v1 = st_this();
    o[1] = (long)(v1.e - v1.b);
    o[2] = last_is(v1, "gg-martor-fir");
    sc_dtor(obj);
    Vec v2 = st_this();
    o[3] = (long)(v2.e - v2.b);
    return NULL;   /* iese firul: blocul TLV și destructorii thread_local */
}
static int t_classic(void)
{
    sc_ctor = (scope_ctor_t)sym(H, NS "18TfScopeDescriptionC1EPKcRKNS_13TfCallContextE");
    sc_dtor = (scope_dtor_t)sym(H, NS "18TfScopeDescriptionD1Ev");
    st_this = (scstack_fn)sym(H, NS "36TfGetThisThreadScopeDescriptionStackEv");
    if (!sc_ctor || !sc_dtor || !st_this) return 1;
    Vec m0 = st_this();
    long n0 = (long)(m0.e - m0.b);
    alignas(16) unsigned char obj[256];
    memset(obj, 0, sizeof obj);
    sc_ctor(obj, "gg-martor-principal", &CTX);
    Vec m1 = st_this();
    long n1 = (long)(m1.e - m1.b);
    int l1 = last_is(m1, "gg-martor-principal");
    long o[4] = {-1, -1, -1, -1};
    pthread_t t;
    pthread_create(&t, NULL, fir_classic, o);
    pthread_join(t, NULL);
    printf("GG_M classic fir: înainte=%ld cu descriere=%ld ultima-corectă=%ld după=%ld (firul a ieșit)\n", o[0], o[1], o[2], o[3]);
    Vec m2 = st_this();
    long n2 = (long)(m2.e - m2.b);
    int l2 = last_is(m2, "gg-martor-principal");
    sc_dtor(obj);
    Vec m3 = st_this();
    long n3 = (long)(m3.e - m3.b);
    printf("GG_M classic principal: înainte=%ld cu descriere=%ld ultima-corectă=%d după fir=%ld ultima-corectă=%d după distrugere=%ld\n",
           n0, n1, l1, n2, l2, n3);
    return !(n1 == n0 + 1 && l1 && o[0] == 0 && o[1] == 1 && o[2] == 1 && o[3] == 0 && n2 == n1 && l2 && n3 == n0);
}

/* ---- init */
static int t_init(void)
{
    cfg_t cfg_ctor = (cfg_t)sym(H, NS "26USDInitializeConfigurationC1Ev");
    cfg_t cfg_dtor = (cfg_t)sym(H, NS "26USDInitializeConfigurationD1Ev");
    usd_init_t init = (usd_init_t)sym(H, NS "14usd_initializeERKNS_26USDInitializeConfigurationE");
    find_t find = (find_t)sym(H, NS "6TfType10FindByNameERKNSt3__112basic_stringIcNS1_11char_traitsIcEENS1_9allocatorIcEEEE");
    tname_t tname = (tname_t)sym(H, "_ZNK32pxrInternal__aapl__pxrReserved__6TfType11GetTypeNameEv");
    root_t root = (root_t)sym(H, NS "6TfType7GetRootEv");
    if (!cfg_ctor || !cfg_dtor || !init || !find || !tname || !root) return 1;
    alignas(16) unsigned char cfg[256];
    memset(cfg, 0, sizeof cfg);
    cfg_ctor(cfg);
    printf("GG_M init usd_initialize 1 ...\n"); fflush(stdout);
    init(cfg);
    printf("GG_M init usd_initialize 1 întors\n"); fflush(stdout);
    init(cfg);
    printf("GG_M init usd_initialize 2 întors\n"); fflush(stdout);
    cfg_dtor(cfg);
    std::string a("UsdGeomMesh"), b("GgNuExista");   /* scurte: fără alocare (SSO) */
    void *ta = find(&a), *tb = find(&b);
    const std::string *na = tname(&ta), *nb = tname(&tb);
    void *tr = root();
    const std::string *nr = tname(&tr);
    printf("GG_M init FindByName UsdGeomMesh -> %p „%s” | GgNuExista -> %p „%s” | rădăcina „%s” | același tip: %s\n",
           ta, na->c_str(), tb, nb->c_str(), nr->c_str(), ta == tb ? "da" : "nu");
    int ok = 1;   /* întoarcerea e criteriul aici; semantica = egalitatea liniei cu oracolul nativ (comanda) */
    const char *hold = getenv("GG_MARTOR_HOLD");
    if (hold && atoi(hold) > 0) { printf("GG_M HOLD pid %d %s s\n", getpid(), hold); fflush(stdout); sleep((unsigned)atoi(hold)); }
    return !ok;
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
    else {
        H = dlopen(USD, RTLD_NOW);
        printf("GG_M dlopen libusd_ms %p\n", H);
        if (!H) { printf("GG_M dlerror %s\n", dlerror()); printf("GG_M END %s FAIL\n", t); return 1; }
        if (!strcmp(t, "tlv-classic")) r = t_classic();
        else if (!strcmp(t, "init")) r = t_init();
        else printf("GG_M test necunoscut %s\n", t);
    }
    printf("GG_M END %s %s\n", t, r == 0 ? "PASS" : r == 2 ? "NA" : "FAIL");
    return r == 0 ? 0 : r == 2 ? 2 : 1;
}
