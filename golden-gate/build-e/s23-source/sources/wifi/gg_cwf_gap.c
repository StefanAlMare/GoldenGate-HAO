/* MBP91 — GG-CWF-GAP r1 — /usr/lib/hao/libGGCWFGap.dylib (x86_64)
 * GG-ISS-062: SymptomEvaluator x86_64 trimite isConnectivityAssistEnabled lui CWFNetworkProfile, dar CoreWiFi x86_64
 * nu are metoda. Derivat din gg_x86_objc_gap.c (0ec27319), doar randul CWFNetworkProfile, fara CoreSpotlight.
 * Adauga metoda DOAR daca lipseste: intoarce ivarul _isConnectivityAssistEnabled daca exista, altfel NO.
 * Fara mutex: jurnalul sau o incarcare in timpul instalarii nu pot bloca procesul (notificarea add-image e reentranta). */
#include <mach-o/dyld.h>
#include <objc/runtime.h>
#include <os/log.h>
#include <stdatomic.h>

#define CLS "CWFNetworkProfile"
#define SEL_NAME "isConnectivityAssistEnabled"
#define IVAR "_isConnectivityAssistEnabled"
static atomic_bool done;

static BOOL imp_ivar_bool(id self, SEL cmd) {
    (void)cmd;
    Ivar v = class_getInstanceVariable(object_getClass(self), IVAR);
    const char *t = v ? ivar_getTypeEncoding(v) : 0;
    if (t && (t[0] == 'B' || t[0] == 'c') && !t[1]) return *(const BOOL *)((const char *)(void *)self + ivar_getOffset(v));
    return NO;
}

static void try_install(void) {
    if (atomic_load(&done)) return;
    Class c = objc_lookUpClass(CLS);
    if (!c || atomic_exchange(&done, true)) return;      /* clasa neincarcata inca, sau deja tratata */
    SEL s = sel_registerName(SEL_NAME);
    os_log_t lg = os_log_create("ro.goldengate.hao", "x86-objc-gap");
    if (class_getInstanceMethod(c, s)) { os_log(lg, "GG_X86_OBJC_GAP NATIVE %{public}s %{public}s (nimic de făcut)", CLS, SEL_NAME); return; }
    BOOL ok = class_addMethod(c, s, (IMP)imp_ivar_bool, "B16@0:8");
    os_log(lg, "GG_X86_OBJC_GAP %{public}s -[%{public}s %{public}s] (%{public}s)", ok ? "ADDED" : "FAILED", CLS, SEL_NAME, "GG-ISS-062");
}

static void on_add_image(const struct mach_header *mh, intptr_t slide) { (void)mh; (void)slide; try_install(); }

__attribute__((constructor)) static void gg_cwf_gap_init(void) {
    try_install();
    _dyld_register_func_for_add_image(on_add_image);
}
