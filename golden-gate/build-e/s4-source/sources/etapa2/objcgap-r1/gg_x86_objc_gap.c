/* GG-HAO-X86-OBJC-GAP r1 (S4, 10.12.2026: + CoreWiFi, GG-ISS-062; + tipul BOOL) — r0 — /usr/lib/hao/libGGX86ObjCGap.dylib (x86_64, nativ).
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

typedef enum { GAP_IVAR_GETTER, GAP_NIL, GAP_ZERO, GAP_BOOL_NO } gap_kind;
typedef struct { const char *cls, *sel, *ivar; gap_kind kind; const char *issue; } gap_row;

/* Tabela (extensibilă; un rând = o metodă arm64e absentă pe x86_64, dovedită pe țintă). */
static const gap_row ROWS[] = {
    /* GG-ISS-046 A, dovedit SPOT-R1 18:03: SpotlightDaemon x86_64 +0xc0f0d trimite selectorul; arm64e: compilează
       rankingFactsConfiguration dacă există, altfel ivarul. x86_64 nu are -compile → rezultat = ivarul (nil = ranking implicit). */
    {"CSSearchQueryContext", "compiledRankingFactsConfiguration", "_compiledRankingFactsConfiguration", GAP_IVAR_GETTER, "GG-ISS-046"},
    /* GG-ISS-062, dovedit GG-S4-Date r3 10.12 18:54 (gg_wifisel pe MacBook, 26B131): -[WiFiShim networkProfileAttributes]
       (SymptomEvaluator x86_64) încarcă selectorul la +572 și îl trimite profilului curent (currentKnownNetworkProfile,
       CWFNetworkProfile) la +585 = adresa de întoarcere din symptomsd .ips (doesNotRecognizeSelector). Printre clasele
       CW* / WiFi* x86_64 încărcate, doar WiFiShim îl are; CWFNetworkProfile nu. Valoarea lipsă = NO (asistența de
       conectivitate neactivată, comportamentul implicit; dicționarul de atribute primește @NO). */
    {"CWFNetworkProfile", "isConnectivityAssistEnabled", "_isConnectivityAssistEnabled", GAP_BOOL_NO, "GG-ISS-062"},
};
#define NROWS (sizeof ROWS / sizeof ROWS[0])
static unsigned char done[NROWS];
static pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER;
static os_log_t lg;

static id imp_nil(id self, SEL cmd) { (void)self; (void)cmd; return nil; }
static long imp_zero(id self, SEL cmd) { (void)self; (void)cmd; return 0; }
static BOOL imp_ivar_bool(id self, SEL cmd) {   /* GAP_BOOL_NO: the ivar of the same name when the class has one, else NO */
    for (unsigned i = 0; i < NROWS; i++)
        if (ROWS[i].kind == GAP_BOOL_NO && !strcmp(sel_getName(cmd), ROWS[i].sel)) {
            Ivar v = class_getInstanceVariable(object_getClass(self), ROWS[i].ivar);
            const char *t = v ? ivar_getTypeEncoding(v) : 0;
            if (t && (t[0] == 'B' || t[0] == 'c') && !t[1]) return *(const BOOL *)((const char *)(void *)self + ivar_getOffset(v));
            return NO;
        }
    return NO;
}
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
        IMP imp = ROWS[i].kind == GAP_IVAR_GETTER ? (IMP)imp_ivar : ROWS[i].kind == GAP_NIL ? (IMP)imp_nil :
                  ROWS[i].kind == GAP_BOOL_NO ? (IMP)imp_ivar_bool : (IMP)imp_zero;
        const char *ty = ROWS[i].kind == GAP_ZERO ? "q16@0:8" : ROWS[i].kind == GAP_BOOL_NO ? "B16@0:8" : "@16@0:8";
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
