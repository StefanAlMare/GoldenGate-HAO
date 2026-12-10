// gg_wifisel r2 — DOAR CITIRE: selectorii trimiși de -[WiFiShim networkProfileAttributes] (SymptomEvaluator, x86_64 nativ) și
// clasele CoreWiFi/WiFi încărcate care îi implementează. Fără lldb: decodează încărcările RIP-relative de selectori din codul metodei.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>
static int readable(const void *p) { Dl_info d; return p && dladdr(p, &d) && d.dli_fbase; }
int main(int argc, char **argv) {
    if (argc > 3) printf("dlopen %s: %s\n", argv[3], dlopen(argv[3], RTLD_LAZY) ? "ok" : dlerror());   /* symptomsd's own dependency */
    const char *fw[] = {"/System/Library/PrivateFrameworks/Symptoms.framework/Frameworks/SymptomEvaluator.framework/SymptomEvaluator",
                        "/System/Library/PrivateFrameworks/CoreWiFi.framework/CoreWiFi",
                        "/System/Library/Frameworks/CoreWLAN.framework/CoreWLAN", 0};
    for (int i = 0; fw[i]; i++) printf("dlopen %s: %s\n", fw[i], dlopen(fw[i], RTLD_LAZY) ? "ok" : dlerror());
    const char *cls = argc > 1 ? argv[1] : "WiFiShim", *meth = argc > 2 ? argv[2] : "networkProfileAttributes";
    Class c = objc_getClass(cls);
    Method m = c ? class_getInstanceMethod(c, sel_registerName(meth)) : 0;
    if (!m) { printf("GG_WIFISEL=FAIL nu găsesc -[%s %s]\n", cls, meth); return 1; }
    const unsigned char *code = (const unsigned char *)method_getImplementation(m);
    Dl_info di; dladdr(code, &di);
    printf("-[%s %s] la %p în %s, tipuri %s\n", cls, meth, code, di.dli_fname, method_getTypeEncoding(m));
    int nsel = 0; const char *sels[128];
    for (int o = 0; o < 1400; o++) {
        // mov reg, [rip+disp32]: REX.W (48/4C) 8B modrm(mod 00, rm 101)
        if ((code[o] == 0x48 || code[o] == 0x4C) && code[o + 1] == 0x8B && (code[o + 2] & 0xC7) == 0x05) {
            int32_t d; memcpy(&d, code + o + 3, 4);
            const void *const *slot = (const void *const *)(code + o + 7 + d);
            if (!readable(slot)) continue;
            const char *p = (const char *)*slot;
            if (!readable(p)) continue;
            SEL s = sel_registerName(p);
            if ((const char *)s != p) continue;   // not a selector reference
            printf("  +%4d  sel %s\n", o, p);
            int dup = 0; for (int k = 0; k < nsel; k++) dup |= !strcmp(sels[k], p);
            if (!dup && nsel < 128) sels[nsel++] = p;
        }
        if (code[o] == 0xC3 && o > 600) break;   // ret past the crash offset (+585)
    }
    unsigned n = 0; Class *all = objc_copyClassList(&n);
    for (int k = 0; k < nsel; k++) {
        SEL s = sel_registerName(sels[k]); int hits = 0;
        printf("selector %s implementat de:", sels[k]);
        for (unsigned i = 0; i < n; i++) {
            const char *nm = class_getName(all[i]);
            if (strncmp(nm, "CW", 2) && strncmp(nm, "WiFi", 4) && strncmp(nm, "NSDictionary", 12)) continue;
            Method im = class_getInstanceMethod(all[i], s);
            if (!im) continue;
            Class sup = class_getSuperclass(all[i]);
            if (sup && class_getInstanceMethod(sup, s) == im) continue;   // inherited: listed at the definer
            printf(" %s", nm); hits++;
        }
        printf("%s\n", hits ? "" : " NICIUNA (printre CW*/WiFi*)");
    }
    printf("GG_WIFISEL=GATA selectori=%d\n", nsel);
    return 0;
}
