// GG-C2 K1u (CORE2) · GGLegacyTexture.m — selectorii de vedere ai texturilor pe driverul Metal Kepler (GG-C2-ISS-079).
//
// Problema (dovedită, Weather-2026-12-13-202023.ips): VFX (iOSSupport, x86_64) trimite
//   -newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:
// texturii GeForce (NVMTLTexture din GeForceMTLDriver), care are doar varianta cu 4 argumente ⇒ „unrecognized selector”, abort.
//
// Reparația, sistemică: în orice proces armat de gg_hao_kepler_arm (granița grafică a identității, o dată pe proces, înainte de
// prima enumerare a dispozitivelor), pentru FIECARE clasă de textură din imaginea GeForceMTLDriver care răspunde la vederea cu
// 4 argumente și nu răspunde la cea cu swizzle:
//   - adaugă vederea cu swizzle: swizzle identitate ⇒ exact vederea cu 4 argumente (în Metal, o vedere cu swizzle identitate este
//     vederea simplă); orice alt swizzle ⇒ nil, răspunsul unui GPU fără swizzle de textură, fără excepție;
//   - adaugă, unde lipsește, getterul -swizzle: identitate (pe această stivă nicio textură nu poate avea alt swizzle).
// O metodă existentă nu se înlocuiește niciodată (class_addMethod). Fără poartă de proces, aplicație sau format.
//
// Lecții folosite (fără binare): MBP91 K1d / GG-VREME §12–15 (NVMTLTexture nu are metoda cu 5 argumente; vederea cu 4 argumente dă
// pixelii corecți), limitată acolo la Vremea și la cererea ColorRamps; upstream lythka/hao metalold-selectors (clase donor,
// class_addMethod doar unde selectorul lipsește, „răspunsul unui dispozitiv fără caracteristică”).
//
// Compilat FĂRĂ ARC: selectorul e din familia „new”, deci întoarce +1, exact ca metoda driverului.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf, 2, 3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_GEFORCE_MTL "/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver"

typedef id (*GGView4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
static SEL s4, s5, sSw;
static const char *kView5Types = "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64";
static const char *kSwizzleTypes = "{?=CCCC}16@0:8";
static _Atomic unsigned ggClasses, ggViews, ggRefused;

static BOOL identity(MTLTextureSwizzleChannels c) {
    return c.red == MTLTextureSwizzleRed && c.green == MTLTextureSwizzleGreen && c.blue == MTLTextureSwizzleBlue &&
           c.alpha == MTLTextureSwizzleAlpha;
}

static id ggView5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange levels, NSRange slices, MTLTextureSwizzleChannels c) {
    (void)_cmd;
    if (!identity(c)) {
        if (atomic_fetch_add(&ggRefused, 1) < 3)
            gg_kepler_fprintf(stderr, "GG_C2_TEXVIEW refused class=%s swizzle=%u,%u,%u,%u (GPU fără swizzle)\n",
                              object_getClassName(self), c.red, c.green, c.blue, c.alpha);
        return nil;
    }
    atomic_fetch_add_explicit(&ggViews, 1, memory_order_relaxed);
    return ((GGView4)objc_msgSend)(self, s4, f, t, levels, slices);   // +1 (familia „new”)
}

static MTLTextureSwizzleChannels ggSwizzle(id self, SEL _cmd) {
    (void)self; (void)_cmd;
    MTLTextureSwizzleChannels c = {MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha};
    return c;
}

static _Atomic int ggTexState;   // 0 neinstalat, 1 în lucru, 2 instalat, 3 fără driver GeForce
// Întoarce numărul de clase completate (0 dacă nu era nevoie sau nu există driverul GeForce).
GG_PUBLIC int gg_legacy_texture_install(void) {
    int e = 0;
    if (!atomic_compare_exchange_strong(&ggTexState, &e, 1)) return (int)atomic_load(&ggClasses);
    s4 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:);
    s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
    sSw = @selector(swizzle);
    // Aceeași imagine pe care Metal o încarcă la enumerarea dispozitivelor; deja încărcată ⇒ RTLD_NOLOAD o găsește.
    void *h = dlopen(GG_GEFORCE_MTL, RTLD_NOW | RTLD_GLOBAL | RTLD_NOLOAD);
    if (!h) h = dlopen(GG_GEFORCE_MTL, RTLD_NOW | RTLD_GLOBAL);
    static const char kTail[] = "/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver";
    const char *image = NULL;
    for (uint32_t i = 0, n = h ? _dyld_image_count() : 0; i < n; i++) {
        const char *p = _dyld_get_image_name(i);
        size_t lp = p ? strlen(p) : 0, lt = sizeof kTail - 1;
        if (lp >= lt && strcmp(p + lp - lt, kTail) == 0) { image = p; break; }
    }
    if (!image) { atomic_store(&ggTexState, 3); return 0; }
    unsigned n = 0, done = 0;
    const char **names = objc_copyClassNamesForImage(image, &n);
    for (unsigned i = 0; names && i < n; i++) {
        Class k = objc_getClass(names[i]);
        if (!k || !class_getInstanceMethod(k, s4)) continue;          // doar clasele care fac vederi de textură
        BOOL changed = NO;
        if (!class_getInstanceMethod(k, s5) && class_addMethod(k, s5, (IMP)ggView5, kView5Types)) changed = YES;
        if (!class_getInstanceMethod(k, sSw) && class_addMethod(k, sSw, (IMP)ggSwizzle, kSwizzleTypes)) changed = YES;
        if (changed) {
            done++;
            gg_kepler_fprintf(stderr, "GG_C2_TEXVIEW added class=%s\n", names[i]);
        }
    }
    free(names);
    atomic_store(&ggClasses, done);
    atomic_store(&ggTexState, 2);
    return (int)done;
}
GG_PUBLIC unsigned gg_legacy_texture_stats(unsigned *views, unsigned *refused) {
    if (views) *views = atomic_load(&ggViews);
    if (refused) *refused = atomic_load(&ggRefused);
    return atomic_load(&ggClasses);
}
