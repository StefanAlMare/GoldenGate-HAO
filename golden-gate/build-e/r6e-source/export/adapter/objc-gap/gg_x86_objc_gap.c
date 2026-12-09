/* GG-HAO-X86-OBJC-GAP r0 — /usr/lib/hao/libGGX86ObjCGap.dylib (x86_64, nativ).
 * Familia: felia x86_64 a framework-urilor Apple 27.x (26B131) rămâne în urma feliei arm64e; cod x86_64 nativ
 * trimite selectori pe care clasa x86_64 nu îi implementează → unrecognized selector (GG-ISS-046 A: corespotlightd).
 * Regula sistemică: pentru fiecare rând din tabelă, DOAR dacă metoda lipsește din clasă, se adaugă o implementare
 * conservatoare, echivalentă cu arm64e: getter din ivarul omonim (_<selector>) sau nil/0 (= comportamentul implicit).
 * Instalare la încărcarea imaginii care definește clasa (notificarea dyld add-image), deci acoperă și dlopen târziu.
 * Fără swizzle, fără înlocuirea metodelor existente; dacă Apple adaugă metoda, biblioteca nu face nimic. */
#include <mach-o/dyld.h>
#include <objc/runtime.h>
#include <os/log.h>
#include <pthread.h>
#include <string.h>

typedef enum { GAP_IVAR_GETTER, GAP_NIL, GAP_ZERO } gap_kind;
typedef struct { const char *cls, *sel, *ivar; gap_kind kind; const char *issue; } gap_row;

/* Tabela (extensibilă; un rând = o metodă arm64e absentă pe x86_64, dovedită pe țintă). */
static const gap_row ROWS[] = {
    /* GG-ISS-046 A, dovedit SPOT-R1 18:03: SpotlightDaemon x86_64 +0xc0f0d trimite selectorul; arm64e: compilează
       rankingFactsConfiguration dacă există, altfel ivarul. x86_64 nu are -compile → rezultat = ivarul (nil = ranking implicit). */
    {"CSSearchQueryContext", "compiledRankingFactsConfiguration", "_compiledRankingFactsConfiguration", GAP_IVAR_GETTER, "GG-ISS-046"},
};
#define NROWS (sizeof ROWS / sizeof ROWS[0])
static unsigned char done[NROWS];
static pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER;
static os_log_t lg;

static id imp_nil(id self, SEL cmd) { (void)self; (void)cmd; return nil; }
static long imp_zero(id self, SEL cmd) { (void)self; (void)cmd; return 0; }
static id imp_ivar(id self, SEL cmd) {
    for (unsigned i = 0; i < NROWS; i++)
        if (ROWS[i].kind == GAP_IVAR_GETTER && !strcmp(sel_getName(cmd), ROWS[i].sel)) {
            Ivar v = class_getInstanceVariable(object_getClass(self), ROWS[i].ivar);
            return v ? object_getIvar(self, v) : nil;
        }
    return nil;
}

static void try_install(void) {
    pthread_mutex_lock(&mu);
    for (unsigned i = 0; i < NROWS; i++) {
        if (done[i]) continue;
        Class c = objc_lookUpClass(ROWS[i].cls);
        if (!c) continue;                       /* imaginea clasei încă neîncărcată */
        done[i] = 1;
        SEL s = sel_registerName(ROWS[i].sel);
        if (class_getInstanceMethod(c, s)) { os_log(lg, "GG_X86_OBJC_GAP NATIVE %{public}s %{public}s (nimic de făcut)", ROWS[i].cls, ROWS[i].sel); continue; }
        if (ROWS[i].kind == GAP_IVAR_GETTER && !class_getInstanceVariable(c, ROWS[i].ivar)) {
            os_log_error(lg, "GG_X86_OBJC_GAP REFUSED %{public}s %{public}s: ivar %{public}s absent", ROWS[i].cls, ROWS[i].sel, ROWS[i].ivar); continue;
        }
        IMP imp = ROWS[i].kind == GAP_IVAR_GETTER ? (IMP)imp_ivar : ROWS[i].kind == GAP_NIL ? (IMP)imp_nil : (IMP)imp_zero;
        const char *ty = ROWS[i].kind == GAP_ZERO ? "q16@0:8" : "@16@0:8";
        BOOL ok = class_addMethod(c, s, imp, ty);
        os_log(lg, "GG_X86_OBJC_GAP %{public}s -[%{public}s %{public}s] (%{public}s)", ok ? "ADDED" : "FAILED", ROWS[i].cls, ROWS[i].sel, ROWS[i].issue);
    }
    pthread_mutex_unlock(&mu);
}

static void on_add_image(const struct mach_header *mh, intptr_t slide) { (void)mh; (void)slide; try_install(); }

__attribute__((constructor)) static void gg_x86_objc_gap_init(void) {
    lg = os_log_create("ro.goldengate.hao", "x86-objc-gap");
    try_install();                                      /* clasele imaginilor legate (CoreSpotlight) sunt deja mapate */
    _dyld_register_func_for_add_image(on_add_image);   /* încărcări ulterioare (dlopen) */
}
