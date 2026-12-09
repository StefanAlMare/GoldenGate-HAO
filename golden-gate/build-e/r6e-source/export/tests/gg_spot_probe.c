/* GG-SPOTLIGHT-R1 probe (doar citire, proces propriu, x86_64 nativ, fără sudo).
 * 1) CoreSpotlight x86_64: are CSSearchQueryContext metoda -compiledRankingFactsConfiguration?
 * 2) SpotlightDaemon x86_64: ce selector trimite _makeSIQueryWithQueryString:queryContext: la offsetul din crash (0xc0f0d)?
 * 3) HybridSearchRuntime x86_64: textele (StaticString: mesaj, fișier) din jurul apelului _assertionFailure din crash.
 * Nu scrie nimic, nu trimite nimic, nu atinge serviciile. */
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <objc/runtime.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

static const uint8_t *img_base(const char *suffix) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *n = _dyld_get_image_name(i);
        size_t ln = strlen(n), ls = strlen(suffix);
        if (ln >= ls && !strcmp(n + ln - ls, suffix)) return (const uint8_t *)_dyld_get_image_header(i);
    }
    return NULL;
}

static int same_image(const void *p, const uint8_t *base) {
    Dl_info i; return p && dladdr(p, &i) && i.dli_fbase == base;
}

static int printable(const char *s) {
    int n = 0;
    while (n < 300 && s[n]) { if (!isprint((unsigned char)s[n]) && s[n] != '\n' && s[n] != '\t') return 0; n++; }
    return n >= 4;
}

static void sel_at(const uint8_t *base, uint32_t ret_off) {
    const uint8_t *ret = base + ret_off;
    printf("  bytes [-24..0): ");
    for (int k = 24; k > 0; k--) printf("%02x", ret[-k]);
    printf("\n");
    /* apel direct: e8 rel32 -> stub objc_msgSend$sel (mov rsi,[rip+selref]; jmp) sau objc_msgSend */
    if (ret[-5] == 0xe8) {
        int32_t d; memcpy(&d, ret - 4, 4);
        const uint8_t *t = ret + d;
        if (same_image(t, base)) {
            for (int k = 0; k < 16; k++)
                if (t[k] == 0x48 && t[k + 1] == 0x8b && t[k + 2] == 0x35) {
                    int32_t dd; memcpy(&dd, t + k + 3, 4);
                    SEL s = *(SEL *)(t + k + 7 + dd);
                    printf("  stub +0x%lx -> selector: %s\n", (unsigned long)(t - base), sel_getName(s));
                    return;
                }
            printf("  apel direct la +0x%lx (nu e stub de selector)\n", (unsigned long)(t - base));
        }
    }
    /* apel indirect: caută ultimul mov rsi,[rip+d] înainte de apel */
    for (int back = 7; back < 96; back++) {
        const uint8_t *p = ret - back;
        if (p[0] == 0x48 && p[1] == 0x8b && p[2] == 0x35) {
            int32_t d; memcpy(&d, p + 3, 4);
            const void *slot = p + 7 + d;
            if (same_image(slot, base)) { printf("  mov rsi,[selref] la -%d -> selector: %s\n", back, sel_getName(*(SEL *)slot)); return; }
        }
    }
    printf("  selector negăsit în fereastră\n");
}

static void strings_near(const uint8_t *base, uint32_t ret_off, int win) {
    const uint8_t *end = base + ret_off, *p = end - win;
    printf("  --- texte referite RIP-relativ în [0x%x-%d, 0x%x)\n", ret_off, win, ret_off);
    for (; p < end - 6; p++) {
        if ((p[0] == 0x48 || p[0] == 0x4c) && p[1] == 0x8d && (p[2] & 0xc7) == 0x05) {
            int32_t d; memcpy(&d, p + 3, 4);
            const char *s = (const char *)(p + 7 + d);
            if (same_image(s, base) && printable(s)) printf("    @0x%lx lea -> \"%.300s\"\n", (unsigned long)(p - base), s);
        }
    }
}

int main(void) {
    const char *CS = "/System/Library/Frameworks/CoreSpotlight.framework/Versions/A/CoreSpotlight";
    const char *SD = "/System/Library/PrivateFrameworks/SpotlightDaemon.framework/Versions/A/SpotlightDaemon";
    const char *HS = "/System/Library/PrivateFrameworks/HybridSearchRuntime.framework/Versions/A/HybridSearchRuntime";
    setvbuf(stdout, NULL, _IONBF, 0);
    printf("GG_SPOT_PROBE start\n");
    printf("== 1. CoreSpotlight x86_64\n");
    if (!dlopen(CS, RTLD_LAZY)) printf("  dlopen CoreSpotlight EȘUAT: %s\n", dlerror());
    Class c = objc_lookUpClass("CSSearchQueryContext");
    printf("  CSSearchQueryContext: %s\n", c ? "prezentă" : "ABSENTĂ");
    if (c) {
        printf("  -compiledRankingFactsConfiguration: %s\n",
               class_getInstanceMethod(c, sel_registerName("compiledRankingFactsConfiguration")) ? "PREZENTĂ" : "LIPSEȘTE");
        printf("  ivar _compiledRankingFactsConfiguration: %s\n",
               class_getInstanceVariable(c, "_compiledRankingFactsConfiguration") ? "prezent" : "absent");
        unsigned n = 0; Method *m = class_copyMethodList(c, &n);
        printf("  metode cu „anking” (%u metode în total):", n);
        for (unsigned i = 0; i < n; i++) { const char *s = sel_getName(method_getName(m[i])); if (strstr(s, "anking")) printf(" %s", s); }
        printf("\n");
    }
    Class rc = objc_lookUpClass("_CSRankingModelConfiguration");
    printf("  _CSRankingModelConfiguration: %s; -compile: %s\n", rc ? "prezentă" : "absentă",
           rc && class_getInstanceMethod(rc, sel_registerName("compile")) ? "prezentă" : "absentă");
    printf("== 2. SpotlightDaemon x86_64 @0xc0f0d (crash corespotlightd/managedcorespotlightd)\n");
    if (!dlopen(SD, RTLD_LAZY)) printf("  dlopen EȘUAT: %s\n", dlerror());
    const uint8_t *sd = img_base("/SpotlightDaemon");
    if (sd) {
        Dl_info i; if (dladdr(sd + 0xc0f0d, &i)) printf("  simbol: %s +0x%lx\n", i.dli_sname ? i.dli_sname : "?", (unsigned long)((const uint8_t *)(sd + 0xc0f0d) - (const uint8_t *)i.dli_saddr));
        sel_at(sd, 0xc0f0d);
    } else printf("  imagine negăsită\n");
    printf("== 3. HybridSearchRuntime x86_64 (crash hybridsearchd, _assertionFailure)\n");
    if (!dlopen(HS, RTLD_LAZY)) printf("  dlopen EȘUAT: %s\n", dlerror());
    const uint8_t *hs = img_base("/HybridSearchRuntime");
    if (hs) {
        uint32_t offs[] = {0xc6e39, 0xc9768, 0x1c6484, 0xca920};
        for (unsigned k = 0; k < 4; k++) {
            Dl_info i; const void *a = hs + offs[k];
            printf("  cadru +0x%x: %s\n", offs[k], dladdr(a, &i) && i.dli_sname ? i.dli_sname : "(fără simbol exportat)");
            strings_near(hs, offs[k], k == 0 ? 600 : 300);
        }
    } else printf("  imagine negăsită\n");
    printf("GG_SPOT_PROBE gata\n");
    return 0;
}
