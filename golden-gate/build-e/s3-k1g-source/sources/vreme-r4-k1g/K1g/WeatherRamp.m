// GG-VREME K1d — fundalul animat al Vremii (VFX ColorRamps) pe E, în biblioteca HAO libGGKeplerFramebuffer.dylib.
// K1g (GG-VREME-R4, 10.12): GG-LEGACY-METAL-TEXVIEW r1 — metoda cu 5 argumente (…slices:swizzle:) pentru TOATE formatele și tipurile,
//   în TOATE procesele armate (gg_hao_weather_ramp_install(2) din gg_hao_kepler_arm), nu doar ColorRamps în Vremea:
//   swizzle identitate (cerut și al sursei) → vederea nativă cu 4 argumente (echivalent exact); swizzle neidentitate → nil, ca înainte,
//   restrâns până la dovadă, dar jurnalizat complet (format, tip, niveluri, felii, swizzle, sursa) ca să știm ce cer straturile VFX.
//   ColorRamps rămâne pe drumul K1d neschimbat. Activarea rămâne doar pe UUID-urile exacte ale driverelor. Jurnalul K1g are bugetul lui
//   (gg_k1g_log, WeatherASTC.m), ca să nu consume cele 24 de linii ale gg_kepler_fprintf.
// K1e: după verificarea UUID a fiecărui driver, armează și emularea ASTC 8×8 a hărții mici (WeatherASTC.m), aceeași poartă.
// Portat din C (patches/metalold-selectors, „Weather color ramp v1”), dovedit pe E de GG-VREME-P5/P6/P7 (06.12):
//   GeForce (NVMTLTexture, GeForceMTLDriver 8eca20a6…) nu are newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:
//   → VFX cade cu „unrecognized selector”. Intel (MTLIGAccelTexture, d5ce0008…) are metoda, dar întoarce nil.
// Ce face: doar în procesul Vremii (calea executabilului), doar pe aceste două drivere (UUID exact):
//   GeForce: adaugă metoda clasei de textură care nu o are; Intel: păstrează metoda driverului și, numai când ea întoarce nil,
//   face vederea cu 4 argumente. Amândouă acceptă DOAR cererea ColorRamps (swizzle identitate, RGBA16Float, vedere 1D dintr-un
//   1DArray cu același format, nivel 0, o felie validă); orice altă cerere: nil, ca înainte (fără excepție).
// Nimic nu rulează la încărcare: gg_hao_kepler_arm() (KeplerHAO.m) cheamă gg_hao_weather_ramp_install(0) o dată pe proces, la final
// (după preîncărcarea Intel și lowererul K1c, neschimbate). Driverele se încarcă aici ca în K1c (dlopen pe calea lor, aceeași imagine
// pe care Metal o încarcă la enumerarea dispozitivelor) și se modifică direct, fără callback-uri de încărcare.
// Compilat FĂRĂ ARC: selectorul e din familia „new”, deci fiecare drum întoarce +1, exact ca metoda driverului.
#include <mach-o/loader.h>
#include <mach-o/dyld.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <limits.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
unsigned gg_weather_astc_install(const char *deviceClass, const char *textureClass);   // K1e
void gg_k1g_log(const char *fmt, ...) __attribute__((format(printf,1,2)));             // K1g: WeatherASTC.m
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_WEATHER_EXEC "/System/Applications/Weather.app/Contents/MacOS/Weather"
static const uint8_t kGeForce[16] = {0x8e,0xca,0x20,0xa6,0xe8,0xbc,0x35,0x89,0xa3,0x28,0xdc,0x87,0xb4,0x62,0xf4,0xbc};
static const uint8_t kIntel[16]   = {0xd5,0xce,0x00,0x08,0xca,0xe6,0x34,0xe9,0x90,0xe3,0x7f,0x28,0xf9,0x89,0xa2,0xcb};
static const char *kTypes = "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64";

typedef id (*GGView4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
typedef id (*GGView5)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange, MTLTextureSwizzleChannels);
static SEL s4, s5, sSwizzle;
static _Atomic unsigned ggAdded, ggWrapped, ggUsed, ggRefused, ggGeneric, ggGenericNil, ggSwzRefused;
static __thread int ggDepth;

static BOOL identity(MTLTextureSwizzleChannels c) {
    return c.red == MTLTextureSwizzleRed && c.green == MTLTextureSwizzleGreen && c.blue == MTLTextureSwizzleBlue && c.alpha == MTLTextureSwizzleAlpha;
}
static BOOL rampRequest(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    if (!identity(c) || f != MTLPixelFormatRGBA16Float || t != MTLTextureType1D || l.location != 0 || l.length != 1 || s.length != 1) return NO;
    id<MTLTexture> x = src;
    if (x.textureType != MTLTextureType1DArray || x.pixelFormat != f || s.location >= x.arrayLength) return NO;
    if ([src respondsToSelector:sSwizzle] && !identity(((MTLTextureSwizzleChannels (*)(id, SEL))objc_msgSend)(src, sSwizzle))) return NO;
    return YES;
}
static id refuse(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    atomic_fetch_add(&ggSwzRefused, 1);
    if (atomic_fetch_add(&ggRefused, 1) < 6) {
        id<MTLTexture> x = src;
        gg_k1g_log("GG_TEXVIEW refused class=%s format=%lu type=%lu levels=%lu+%lu slices=%lu+%lu swizzle=%u%u%u%u src_format=%lu src_type=%lu",
                   object_getClassName(src), (unsigned long)f, (unsigned long)t, (unsigned long)l.location, (unsigned long)l.length,
                   (unsigned long)s.location, (unsigned long)s.length, (unsigned)c.red, (unsigned)c.green, (unsigned)c.blue, (unsigned)c.alpha,
                   (unsigned long)x.pixelFormat, (unsigned long)x.textureType);
    }
    return nil;
}
// K1g-a: orice altă cerere cu swizzle identitate (și sursa fără swizzle propriu) = vederea cu 4 argumente, echivalent exact.
static BOOL identityRequest(id src, MTLTextureSwizzleChannels c) {
    if (!identity(c)) return NO;
    if ([src respondsToSelector:sSwizzle] && !identity(((MTLTextureSwizzleChannels (*)(id, SEL))objc_msgSend)(src, sSwizzle))) return NO;
    return YES;
}
static id genericView(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    if (ggDepth) return nil;
    ggDepth++;
    id v = ((GGView4)objc_msgSend)(src, s4, f, t, l, s);   // +1 (familia „new”)
    ggDepth--;
    if (v) atomic_fetch_add(&ggGeneric, 1); else atomic_fetch_add(&ggGenericNil, 1);
    unsigned n = atomic_load(&ggGeneric) + atomic_load(&ggGenericNil);
    if (n <= 6) {
        id<MTLTexture> x = src;
        gg_k1g_log("GG_TEXVIEW view class=%s format=%lu type=%lu src_format=%lu src_type=%lu slices=%lu+%lu ok=%d",
                   object_getClassName(src), (unsigned long)f, (unsigned long)t, (unsigned long)x.pixelFormat, (unsigned long)x.textureType,
                   (unsigned long)s.location, (unsigned long)s.length, v != nil);
    }
    return v;
}
static id rampView(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    if (ggDepth) return nil;
    ggDepth++;
    id v = ((GGView4)objc_msgSend)(src, s4, f, t, l, s);   // +1 (familia „new”)
    ggDepth--;
    if (atomic_fetch_add(&ggUsed, 1) < 3)
        gg_k1g_log("GG_WEATHER_RAMP view class=%s slice=%lu ok=%d", object_getClassName(src), (unsigned long)s.location, v != nil);
    return v;
}
// GeForce: metoda adăugată.
static id ggAdded5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    if (rampRequest(self, f, t, l, s, c)) return rampView(self, f, t, l, s);
    if (identityRequest(self, c)) return genericView(self, f, t, l, s);   // K1g-a
    return refuse(self, f, t, l, s, c);
}
// Intel: metoda driverului, apoi rezerva doar pentru ColorRamps.
typedef struct { Class cls; IMP imp; } GGOrig;
static GGOrig ggOrig[8];
static _Atomic unsigned ggOrigN;
static IMP origFor(id self) {
    unsigned n = atomic_load(&ggOrigN);
    for (Class k = object_getClass(self); k; k = class_getSuperclass(k))
        for (unsigned i = 0; i < n; i++) if (ggOrig[i].cls == k) return ggOrig[i].imp;
    return NULL;
}
static id ggWrapped5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    IMP o = origFor(self);
    id v = o ? ((GGView5)o)(self, _cmd, f, t, l, s, c) : nil;
    if (v) return v;
    if (rampRequest(self, f, t, l, s, c)) return rampView(self, f, t, l, s);
    if (identityRequest(self, c)) return genericView(self, f, t, l, s);   // K1g-a: driverul Intel a întors nil
    return nil;
}

static BOOL uuidIs(const struct mach_header *mh, const uint8_t want[16]) {
    if (mh->magic != MH_MAGIC_64) return NO;
    const uint8_t *c = (const uint8_t *)((const struct mach_header_64 *)mh + 1);
    for (uint32_t k = 0; k < mh->ncmds; k++) {
        const struct load_command *lc = (const struct load_command *)c;
        if (lc->cmd == LC_UUID) return memcmp(((const struct uuid_command *)lc)->uuid, want, 16) == 0;
        if (!lc->cmdsize) break;
        c += lc->cmdsize;
    }
    return NO;
}
#define GG_GEFORCE_DRIVER "/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver"
#define GG_INTEL_DRIVER_R "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"
// Încarcă driverul (dacă nu e deja), verifică UUID-ul exact și modifică doar clasele lui de textură. Întoarce câte clase a schimbat.
static unsigned patchDriver(const char *path, const uint8_t want[16], BOOL nv) {
    if (access(path, R_OK) != 0 || !dlopen(path, RTLD_NOW | RTLD_GLOBAL)) { gg_k1g_log("GG_WEATHER_RAMP driver_missing %s", nv ? "GeForce" : "Intel"); return 0; }
    // Imaginea driverului se află prin clasa lui de textură (dovedită în P5), cu dladdr: pentru adrese native, răspunsul lui dyld.
    Class anchor = objc_getClass(nv ? "NVMTLTexture" : "MTLIGAccelTexture");
    Dl_info di = {0};
    const char *tail = strrchr(path, '/');
    if (!anchor || !dladdr((const void *)anchor, &di) || !di.dli_fname || !di.dli_fbase || !tail ||
        strlen(di.dli_fname) < strlen(tail) || strcmp(di.dli_fname + strlen(di.dli_fname) - strlen(tail), tail) != 0 ||
        !uuidIs((const struct mach_header *)di.dli_fbase, want)) {
        gg_k1g_log("GG_WEATHER_RAMP driver_uuid_differs %s (nimic schimbat)", nv ? "GeForce" : "Intel"); return 0;
    }
    const char *image = di.dli_fname;
    gg_weather_astc_install(nv ? "NVMTLDevice" : "MTLIGAccelDevice", nv ? "NVMTLTexture" : "MTLIGAccelTexture");   // K1e: harta mică (WeatherASTC.m)
    unsigned n = 0, changed = 0;
    const char **names = objc_copyClassNamesForImage(image, &n);
    for (unsigned i = 0; i < n; i++) {
        if (!strstr(names[i], "Texture")) continue;
        Class k = objc_getClass(names[i]);
        if (!k || !class_getInstanceMethod(k, s4)) continue;
        if (nv) {
            if (!class_getInstanceMethod(k, s5) && class_addMethod(k, s5, (IMP)ggAdded5, kTypes)) {
                atomic_fetch_add(&ggAdded, 1); changed++;
                gg_k1g_log("GG_WEATHER_RAMP added class=%s driver=GeForce", names[i]);
            }
        } else {
            Method m = class_getInstanceMethod(k, s5); Class sup = class_getSuperclass(k);
            unsigned j = atomic_load(&ggOrigN);
            if (m && !(sup && class_getInstanceMethod(sup, s5)) && method_getImplementation(m) != (IMP)ggWrapped5 && j < 8) {
                ggOrig[j].cls = k; ggOrig[j].imp = method_getImplementation(m); atomic_store(&ggOrigN, j + 1);
                method_setImplementation(m, (IMP)ggWrapped5);
                atomic_fetch_add(&ggWrapped, 1); changed++;
                gg_k1g_log("GG_WEATHER_RAMP wrapped class=%s driver=Intel", names[i]);
            }
        }
    }
    free(names);
    return changed;
}

static _Atomic int ggRampState;   // 0 neînarmat, 1 în lucru, 2 înarmat
// force=0: doar procesul Vremii (răspunde 3 altfel și rămâne neînarmat). force=1: numai pentru proba privată.
// force=2 (K1g): sistemic, orice proces armat de gg_hao_kepler_arm (vederile K1g-a și ASTC K1g-b pentru toate aplicațiile).
GG_PUBLIC int gg_hao_weather_ramp_install(int force) {
    if (force == 0) {
        char p[PATH_MAX], rp[PATH_MAX], rw[PATH_MAX]; uint32_t sz = sizeof p;
        if (_NSGetExecutablePath(p, &sz) != 0) return 3;
        const char *a = realpath(p, rp) ? rp : p, *b = realpath(GG_WEATHER_EXEC, rw) ? rw : GG_WEATHER_EXEC;
        if (strcmp(a, b) != 0) return 3;
    }
    int e = 0;
    if (!atomic_compare_exchange_strong(&ggRampState, &e, 1)) return 2;
    s4 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:);
    s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
    sSwizzle = @selector(swizzle);
    unsigned nv = patchDriver(GG_GEFORCE_DRIVER, kGeForce, YES), ig = patchDriver(GG_INTEL_DRIVER_R, kIntel, NO);
    gg_k1g_log("GG_WEATHER_RAMP armed force=%d geforce=%u intel=%u", force, nv, ig);
    atomic_store(&ggRampState, 2);
    return 2;
}
GG_PUBLIC void gg_hao_texview_stats(unsigned *generic, unsigned *genericNil, unsigned *refused) {   // K1g-a
    if (generic) *generic = atomic_load(&ggGeneric);
    if (genericNil) *genericNil = atomic_load(&ggGenericNil);
    if (refused) *refused = atomic_load(&ggSwzRefused);
}
GG_PUBLIC void gg_hao_weather_ramp_stats(unsigned *added, unsigned *wrapped, unsigned *used, unsigned *refused) {
    if (added) *added = atomic_load(&ggAdded);
    if (wrapped) *wrapped = atomic_load(&ggWrapped);
    if (used) *used = atomic_load(&ggUsed);
    if (refused) *refused = atomic_load(&ggRefused);
}
