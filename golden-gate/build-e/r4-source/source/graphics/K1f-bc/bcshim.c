// GG-R4 P13c: legătura dintre fixture-ul calificat P12 (p12.m, nv7.m, nv11.m, NESCHIMBATE) și biblioteca R4 construită.
// p12 cheamă gg_bufcoh_install/state/stats; aici ele încarcă biblioteca după cale (ca tgtest), NU modulul legat în test:
//   GG_BC_LIB = biblioteca probată (K1f-bc sau ingress-ul R4), deschisă RTLD_LOCAL;
//   GG_BC_PRE = opțional, o imagine încărcată ÎNAINTE, RTLD_GLOBAL (ca ingress-ul încărcat la pornirea WindowServer): proba
//               „o singură instalare pe proces” (K1f trebuie să delege imaginii dinainte și să rămână el însuși neinstalat).
// Simbolurile de aici sunt ascunse: dlsym(RTLD_DEFAULT, "gg_bufcoh_install") din modul nu le poate găsi în executabil.
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#define HID __attribute__((visibility("hidden")))
typedef int (*IFn)(void);
typedef void (*SFn)(unsigned *, unsigned *, unsigned *, unsigned *);
static void *hPre, *hLib;
static void *open1(const char *env, int mode) {
    const char *p = getenv(env); if (!p || !*p) return NULL;
    void *h = dlopen(p, RTLD_NOW | mode);
    if (!h) { printf("SHIM dlopen %s EȘUAT: %s\n", env, dlerror()); fflush(stdout); exit(3); }
    return h;
}
static void *statsImage(void) { return hPre ? hPre : hLib; }
HID int gg_bufcoh_install(void) {
    hPre = open1("GG_BC_PRE", RTLD_GLOBAL);
    hLib = open1("GG_BC_LIB", RTLD_LOCAL);
    if (!hLib) { printf("SHIM lipsește GG_BC_LIB\n"); exit(3); }
    IFn inst = (IFn)dlsym(hLib, "gg_bufcoh_install"), st = (IFn)dlsym(hLib, "gg_bufcoh_state");
    if (!inst || !st) { printf("SHIM biblioteca nu exportă gg_bufcoh_install/gg_bufcoh_state\n"); exit(3); }
    int before = st();                       // 0 = niciun constructor nu l-a instalat la încărcare (în afara WindowServer)
    int r = inst();
    IFn pst = hPre ? (IFn)dlsym(hPre, "gg_bufcoh_state") : NULL;
    printf("SHIM stare înainte=%d; install prin GG_BC_LIB=%d; stare proprie GG_BC_LIB=%d; stare GG_BC_PRE=%d (-9 = fără imagine dinainte)\n",
           before, r, st(), pst ? pst() : -9);
    if (getenv("GG_BC_TG")) {                // garda de texturi din aceeași bibliotecă (K1f-bc), armată în același proces
        IFn tg = (IFn)dlsym(hLib, "gg_hao_texguard_install");
        printf("SHIM garda de texturi: %s%d\n", tg ? "gg_hao_texguard_install()=" : "lipsește în bibliotecă ", tg ? tg() : -9);
    }
    fflush(stdout);
    return r;
}
HID int gg_bufcoh_state(void) { IFn f = (IFn)dlsym(statsImage(), "gg_bufcoh_state"); return f ? f() : -9; }
HID void gg_bufcoh_stats(unsigned *a, unsigned *b, unsigned *c, unsigned *d) {
    SFn f = (SFn)dlsym(statsImage(), "gg_bufcoh_stats"); if (f) f(a, b, c, d);
}
