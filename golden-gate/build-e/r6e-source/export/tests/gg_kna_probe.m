// GG-R6C — proba nativă a admiterii Kepler din adaptor (GG-KEPLER-NATIVE-ADMIT r1). Proces x86_64 nativ, fără HAO,
// fără sudo; nimic instalat. Adaptorul candidat intră prin DYLD_INSERT_LIBRARIES (copie privată, lângă copiile
// private K1f + lowerer), deci MTLCopyAllDevices trece prin poarta lui (__interpose), ca în procesele native din cache.
// Folosire: gg_kna_probe ORACLE.metallib    (un braț = un proces; brațul îl dă mediul: GG_KEPLER_DISABLE, numele binarului)
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "K1Oracle.h"

static const char *image_path(const char *base) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *n = _dyld_get_image_name(i), *b = n ? strrchr(n, '/') : NULL;
        if (b && !strcmp(b + 1, base)) return n;
    }
    return NULL;
}
static void uuid_of(const char *base, char out[40]) {
    strcpy(out, "?");
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *n = _dyld_get_image_name(i), *b = n ? strrchr(n, '/') : NULL;
        if (!b || strcmp(b + 1, base)) continue;
        const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(i);
        const struct load_command *lc = (const struct load_command *)(h + 1);
        for (uint32_t k = 0; k < h->ncmds; k++, lc = (const void *)((const char *)lc + lc->cmdsize))
            if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
                snprintf(out, 40, "%02X%02X%02X%02X", u[0], u[1], u[2], u[3]); return; }
    }
}
static void kepler(const char *when) {
    const char *kp = image_path("libGGKeplerFramebuffer.dylib");
    void *kh = kp ? dlopen(kp, RTLD_NOLOAD | RTLD_LAZY) : NULL;
    int (*st)(void) = kh ? (int (*)(void))dlsym(kh, "gg_hao_kepler_state") : NULL;
    int (*rd)(void) = kh ? (int (*)(void))dlsym(kh, "gg_hao_kepler_ready") : NULL;
    unsigned (*pp)(void) = kh ? (unsigned (*)(void))dlsym(kh, "gg_hao_kepler_pipelines") : NULL;
    printf("GG_KNA_KEPLER when=%s loaded=%d path=%s state=%d ready=%d pipelines=%u\n", when, kh != NULL, kp ? kp : "-",
           st ? st() : 0, rd ? rd() : 0, pp ? pp() : 0);
}
int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc != 2) { printf("GG_KNA_INCOMPLETE reason=usage\n"); return 2; }
    @autoreleasepool {
        char u[40]; uuid_of("libGGMetalABI.dylib", u);
        const char *ap = image_path("libGGMetalABI.dylib");
        printf("GG_KNA_ARM prog=%s disable=%d adapter=%s uuid=%s\n", getprogname(), getenv("GG_KEPLER_DISABLE") != NULL, ap ? ap : "-", u);
        kepler("before");
        NSArray<id<MTLDevice>> *devs = MTLCopyAllDevices();
        kepler("after_first_request");
        for (id<MTLDevice> d in devs) {
            int good = gg_k1_oracle(argv[1], d);
            printf("GG_KNA_ORACLE device=%s lowpower=%d good=%d/4\n", d.name.UTF8String, (int)d.isLowPower, good);
        }
        id<MTLDevice> d2 = MTLCreateSystemDefaultDevice();
        NSArray<id<MTLDevice>> *devs2 = MTLCopyAllDevices();
        printf("GG_KNA_REPEAT default=%d all=%lu\n", d2 != nil, (unsigned long)devs2.count);
        kepler("end");
    }
    printf("GG_KNA_END\n");
    return 0;
}
