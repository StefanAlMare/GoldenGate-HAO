#!/bin/bash
# GG-VREME-K1e — construiește K1e = K1d (fundalul VFX, P8 PASS) + emularea ASTC 8×8 a hărții mici, OFFLINE pe iMac,
#   apoi îl probează PRIVAT pe MacBook (P11). Nimic instalat, nimic modificat în sistem, nicio parolă.
# K1e = K1c (5010f742, instalat) + WeatherRamp.m + WeatherASTC.m + 2 rânduri în KeplerHAO.m. Un singur fișier HAO: libGGKeplerFramebuffer.dylib.
#   Poartă: doar executabilul Vremii; doar driverele GeForce 8eca20a6… și Intel d5ce0008… (UUID exact).
#   Decodorul ASTC (/usr/lib/libate.dylib, AppleTextureEncoder, dovedit în P10) se deschide doar la prima textură ASTC: dependențele rămân ale K1c.
#   pas 0 (≤30 s) verificări: MacBook liber, Xcode + antetul AppleTextureEncoder, sursele K1c neschimbate
#   pas 1 (≤120 s, pe iMac) construire: K1c refăcut (5010f742), K1e, programul de probă
#   pas 2 (≤60 s, pe MacBook) P11: K1e într-un program de test — textura ASTC 212 ca WeatherMaps (fără aserție), dala ASTC prin
#     replaceRegion și prin blit, vedere 212, citite în shader exact ca decodarea de referință; RGBA8 obișnuit neatins; rampa K1d încă merge
# Rezultat păstrat pentru snapshotul comun: ~/Desktop/Golden/GG-VREME-R1/K1e/ (bibliotecă, surse, SHA256). ZERO LEFTOVERS pe MacBook și în /tmp.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D"
C="$HOME/Desktop/Golden/GG-METAL-KEPLER-R1-Candidat"; K="$D/K1e"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-K1e-$STAMP.txt"; EV="$D/Dovezi-VREME-K1e-$STAMP.tgz"
CP="/tmp/gg-vp11-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-k1e.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
cat > "$L/WeatherRamp.m" <<'K1DEND'
// GG-VREME K1d — fundalul animat al Vremii (VFX ColorRamps) pe E, în biblioteca HAO libGGKeplerFramebuffer.dylib.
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
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_WEATHER_EXEC "/System/Applications/Weather.app/Contents/MacOS/Weather"
static const uint8_t kGeForce[16] = {0x8e,0xca,0x20,0xa6,0xe8,0xbc,0x35,0x89,0xa3,0x28,0xdc,0x87,0xb4,0x62,0xf4,0xbc};
static const uint8_t kIntel[16]   = {0xd5,0xce,0x00,0x08,0xca,0xe6,0x34,0xe9,0x90,0xe3,0x7f,0x28,0xf9,0x89,0xa2,0xcb};
static const char *kTypes = "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64";

typedef id (*GGView4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
typedef id (*GGView5)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange, MTLTextureSwizzleChannels);
static SEL s4, s5, sSwizzle;
static _Atomic unsigned ggAdded, ggWrapped, ggUsed, ggRefused;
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
static id refuse(id src, MTLPixelFormat f, MTLTextureType t) {
    if (atomic_fetch_add(&ggRefused, 1) < 3)
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP refused class=%s format=%lu type=%lu\n", object_getClassName(src), (unsigned long)f, (unsigned long)t);
    return nil;
}
static id rampView(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    if (ggDepth) return nil;
    ggDepth++;
    id v = ((GGView4)objc_msgSend)(src, s4, f, t, l, s);   // +1 (familia „new”)
    ggDepth--;
    if (atomic_fetch_add(&ggUsed, 1) < 3)
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP view class=%s slice=%lu ok=%d\n", object_getClassName(src), (unsigned long)s.location, v != nil);
    return v;
}
// GeForce: metoda adăugată.
static id ggAdded5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    return rampRequest(self, f, t, l, s, c) ? rampView(self, f, t, l, s) : refuse(self, f, t);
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
    if (v || !rampRequest(self, f, t, l, s, c)) return v;
    return rampView(self, f, t, l, s);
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
    if (access(path, R_OK) != 0 || !dlopen(path, RTLD_NOW | RTLD_GLOBAL)) { gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP driver_missing %s\n", nv ? "GeForce" : "Intel"); return 0; }
    // Imaginea driverului se află prin clasa lui de textură (dovedită în P5), cu dladdr: pentru adrese native, răspunsul lui dyld.
    Class anchor = objc_getClass(nv ? "NVMTLTexture" : "MTLIGAccelTexture");
    Dl_info di = {0};
    const char *tail = strrchr(path, '/');
    if (!anchor || !dladdr((const void *)anchor, &di) || !di.dli_fname || !di.dli_fbase || !tail ||
        strlen(di.dli_fname) < strlen(tail) || strcmp(di.dli_fname + strlen(di.dli_fname) - strlen(tail), tail) != 0 ||
        !uuidIs((const struct mach_header *)di.dli_fbase, want)) {
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP driver_uuid_differs %s (nimic schimbat)\n", nv ? "GeForce" : "Intel"); return 0;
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
                gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP added class=%s driver=GeForce\n", names[i]);
            }
        } else {
            Method m = class_getInstanceMethod(k, s5); Class sup = class_getSuperclass(k);
            unsigned j = atomic_load(&ggOrigN);
            if (m && !(sup && class_getInstanceMethod(sup, s5)) && method_getImplementation(m) != (IMP)ggWrapped5 && j < 8) {
                ggOrig[j].cls = k; ggOrig[j].imp = method_getImplementation(m); atomic_store(&ggOrigN, j + 1);
                method_setImplementation(m, (IMP)ggWrapped5);
                atomic_fetch_add(&ggWrapped, 1); changed++;
                gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP wrapped class=%s driver=Intel\n", names[i]);
            }
        }
    }
    free(names);
    return changed;
}

static _Atomic int ggRampState;   // 0 neînarmat, 1 în lucru, 2 înarmat
// force=0: doar procesul Vremii (răspunde 3 altfel și rămâne neînarmat). force=1: numai pentru proba privată.
GG_PUBLIC int gg_hao_weather_ramp_install(int force) {
    if (!force) {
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
    gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP armed force=%d geforce=%u intel=%u\n", force, nv, ig);
    atomic_store(&ggRampState, 2);
    return 2;
}
GG_PUBLIC void gg_hao_weather_ramp_stats(unsigned *added, unsigned *wrapped, unsigned *used, unsigned *refused) {
    if (added) *added = atomic_load(&ggAdded);
    if (wrapped) *wrapped = atomic_load(&ggWrapped);
    if (used) *used = atomic_load(&ggUsed);
    if (refused) *refused = atomic_load(&ggRefused);
}
K1DEND
cat > "$L/WeatherASTC.m" <<'K1DEND'
// GG-VREME K1e — harta mică a Vremii pe E: emularea texturilor ASTC 8×8 (pixelFormat 212 / sRGB 194), în libGGKeplerFramebuffer.dylib.
// Dovedit pe E: P9 (06.12 21:58) — WeatherMaps cere -[MTLIGAccelDevice newTextureWithDescriptor:] cu pixelFormat 212 → aserție Metal
//   „invalid pixelFormat (212)” → crash (HD4000 și GT650M n-au ASTC). P10 (22:02) — decodorul de sistem /usr/lib/libate.dylib
//   (AppleTextureEncoder) decodează o dală 512×512 în ~1 ms, iar textura RGBA8 cu pixelii decodați e citită exact pe ambele GPU-uri.
// Ce face, doar în procesul Vremii și doar pe driverele cu UUID-ul verificat de WeatherRamp.m:
//   newTextureWithDescriptor: cu ASTC 8×8 → aceeași textură în RGBA8Unorm (sRGB → RGBA8Unorm_sRGB), marcată;
//   încărcările în ea (replaceRegion cu/ fără felie, blit din buffer) → blocurile ASTC se decodează pe CPU în RGBA8, apoi se încarcă;
//   vederile cerute în formatul ASTC al unei texturi marcate → vedere RGBA8. Orice altă textură trece neatinsă.
// Biblioteca de decodare se deschide doar la prima textură ASTC (dlopen), deci K1e are aceleași dependențe ca K1c.
// Compilat FĂRĂ ARC (familia „new” întoarce +1, exact ca driverul).
#include <mach-o/loader.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <AppleTextureEncoder.h>
#include "gg_at.h"
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_ASTC8_LDR  212
#define GG_ASTC8_SRGB 194
static char kMark, kStaging;
static _Atomic unsigned gTex, gUp, gBlit, gView, gFail, gLog;
static __thread int gInside;   // încărcările făcute de noi (sau de driver în interiorul lor) trec neatinse

// ---- decodorul de sistem, deschis la prima nevoie
static __typeof__(&at_encoder_create) pCreate;
static __typeof__(&at_encoder_decompress_texels) pDecomp;
static at_encoder_t gEnc;
static pthread_once_t gOnce = PTHREAD_ONCE_INIT;
static pthread_mutex_t gDecLock = PTHREAD_MUTEX_INITIALIZER;
static void loadDecoder(void) {
    void *h = dlopen("/usr/lib/libate.dylib", RTLD_NOW | RTLD_LOCAL);
    if (h) { pCreate = dlsym(h, "at_encoder_create"); pDecomp = dlsym(h, "at_encoder_decompress_texels"); }
    if (pCreate && pDecomp) gEnc = pCreate(GG_AT_TEXEL, GG_AT_ALPHA, GG_AT_BLOCK, GG_AT_ALPHA, NULL);
    gg_kepler_fprintf(stderr, "GG_WEATHER_ASTC decoder=%s\n", gEnc ? "libate" : "LIPSA");
}
static BOOL decoderReady(void) { pthread_once(&gOnce, loadDecoder); return gEnc != NULL; }
// w×h texeli din blocuri ASTC 8×8 (rând de blocuri = blockRowBytes) → RGBA8 nou (rând = w*4); NULL la eșec
static uint8_t *decode(const void *blocks, NSUInteger blockRowBytes, NSUInteger w, NSUInteger h) {
    if (!blocks || !w || !h || !decoderReady()) return NULL;
    uint8_t *out = malloc(w * h * 4); if (!out) return NULL;
    at_block_buffer_t src = { .blocks = (void *)blocks, .rowBytes = blockRowBytes, .sliceBytes = blockRowBytes * ((h + 7) / 8) };
    at_texel_region_t dst = { .texels = out, .validSize = { (uint32_t)w, (uint32_t)h, 1 }, .rowBytes = w * 4, .sliceBytes = w * h * 4 };
    pthread_mutex_lock(&gDecLock); long r = (long)pDecomp(gEnc, &src, &dst, (at_flags_t)0); pthread_mutex_unlock(&gDecLock);
    if (r < 0) { free(out); atomic_fetch_add(&gFail, 1); return NULL; }
    return out;
}
static BOOL isASTC8(NSUInteger f) { return f == GG_ASTC8_LDR || f == GG_ASTC8_SRGB; }
static MTLPixelFormat rgbaFor(NSUInteger f) { return f == GG_ASTC8_SRGB ? MTLPixelFormatRGBA8Unorm_sRGB : MTLPixelFormatRGBA8Unorm; }
static NSUInteger markOf(id t) { NSNumber *n = t ? objc_getAssociatedObject(t, &kMark) : nil; return n ? n.unsignedIntegerValue : 0; }
static void mark(id t, NSUInteger f) { objc_setAssociatedObject(t, &kMark, [NSNumber numberWithUnsignedInteger:f], OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
static void say(const char *what, id obj, NSUInteger a, NSUInteger b) {
    if (atomic_fetch_add(&gLog, 1) < 12) gg_kepler_fprintf(stderr, "GG_WEATHER_ASTC %s class=%s %lux%lu\n", what, obj ? object_getClassName(obj) : "-", (unsigned long)a, (unsigned long)b);
}

// ---- tabela IMP-urilor originale, pe (clasă, selector)
typedef struct { Class cls; SEL sel; IMP imp; } GGHook;
static GGHook gHooks[48];
static _Atomic unsigned gHookN;
static pthread_mutex_t gHookLock = PTHREAD_MUTEX_INITIALIZER;
static IMP origOf(id self, SEL sel) {
    unsigned n = atomic_load(&gHookN);
    for (Class k = object_getClass(self); k; k = class_getSuperclass(k))
        for (unsigned i = 0; i < n; i++) if (gHooks[i].cls == k && gHooks[i].sel == sel) return gHooks[i].imp;
    return NULL;
}
static BOOL hookClass(Class k, SEL sel, IMP repl) {
    Method m = k ? class_getInstanceMethod(k, sel) : NULL;
    if (!m) return NO;
    BOOL ok = YES;
    pthread_mutex_lock(&gHookLock);
    unsigned n = atomic_load(&gHookN);
    for (unsigned i = 0; i < n; i++) if (gHooks[i].cls == k && gHooks[i].sel == sel) { pthread_mutex_unlock(&gHookLock); return YES; }
    IMP cur = method_getImplementation(m);
    if (cur != repl) {
        if (n >= sizeof gHooks / sizeof *gHooks) ok = NO;
        else {
            Class sup = class_getSuperclass(k);
            BOOL own = !(sup && class_getInstanceMethod(sup, sel) == m);
            gHooks[n].cls = k; gHooks[n].sel = sel; gHooks[n].imp = cur; atomic_store(&gHookN, n + 1);
            if (own) method_setImplementation(m, repl); else ok = class_addMethod(k, sel, repl, method_getTypeEncoding(m));
        }
    }
    pthread_mutex_unlock(&gHookLock);
    return ok;
}

// ---- blit din buffer (clasa encoderului se află la prima textură ASTC a fiecărui dispozitiv)
typedef void (*Blit9)(id, SEL, id, NSUInteger, NSUInteger, NSUInteger, MTLSize, id, NSUInteger, NSUInteger, MTLOrigin);
typedef void (*Blit10)(id, SEL, id, NSUInteger, NSUInteger, NSUInteger, MTLSize, id, NSUInteger, NSUInteger, MTLOrigin, NSUInteger);
static id staging(id buf, id tex, NSUInteger off, NSUInteger bpr, MTLSize sz) {
    const uint8_t *c = [(id<MTLBuffer>)buf contents];
    if (!c) { atomic_fetch_add(&gFail, 1); say("blit_without_cpu_contents", buf, sz.width, sz.height); return nil; }
    uint8_t *rgba = decode(c + off, bpr, sz.width, sz.height);
    if (!rgba) { say("blit_decode_failed", tex, sz.width, sz.height); return nil; }
    id nb = [[(id<MTLBuffer>)buf device] newBufferWithBytes:rgba length:sz.width * sz.height * 4 options:MTLResourceStorageModeShared];
    free(rgba);
    if (!nb) return nil;
    NSMutableArray *keep = objc_getAssociatedObject(tex, &kStaging);   // ține bufferele cât timp blitul poate fi în zbor
    if (!keep) { keep = [NSMutableArray array]; objc_setAssociatedObject(tex, &kStaging, keep, OBJC_ASSOCIATION_RETAIN); }
    @synchronized (keep) { [keep addObject:nb]; if (keep.count > 32) [keep removeObjectAtIndex:0]; }
    [nb release];
    return nb;
}
static void wBlit9(id self, SEL _cmd, id buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize sz, id tex, NSUInteger sl, NSUInteger lv, MTLOrigin o) {
    Blit9 f = (Blit9)origOf(self, _cmd);
    if (gInside || !markOf(tex)) { f(self, _cmd, buf, off, bpr, bpi, sz, tex, sl, lv, o); return; }
    id nb = staging(buf, tex, off, bpr, sz); if (!nb) return;   // fără date CPU: dala rămâne goală, fără crash
    gInside++; f(self, _cmd, nb, 0, sz.width * 4, sz.width * 4 * sz.height, sz, tex, sl, lv, o); gInside--;
    if (atomic_fetch_add(&gBlit, 1) < 2) say("blit", tex, sz.width, sz.height);
}
static void wBlit10(id self, SEL _cmd, id buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize sz, id tex, NSUInteger sl, NSUInteger lv, MTLOrigin o, NSUInteger opt) {
    Blit10 f = (Blit10)origOf(self, _cmd);
    if (gInside || !markOf(tex)) { f(self, _cmd, buf, off, bpr, bpi, sz, tex, sl, lv, o, opt); return; }
    id nb = staging(buf, tex, off, bpr, sz); if (!nb) return;
    gInside++; f(self, _cmd, nb, 0, sz.width * 4, sz.width * 4 * sz.height, sz, tex, sl, lv, o, opt); gInside--;
    if (atomic_fetch_add(&gBlit, 1) < 2) say("blit", tex, sz.width, sz.height);
}
static NSMutableSet *gBlitDone;
static void ensureBlitHooks(id<MTLDevice> dev) {
    Class dk = object_getClass(dev);
    @synchronized ([NSObject class]) {
        if (!gBlitDone) gBlitDone = [[NSMutableSet alloc] init];
        if ([gBlitDone containsObject:(id)dk]) return;
        [gBlitDone addObject:(id)dk];
    }
    id<MTLCommandQueue> q = [dev newCommandQueue];
    id<MTLBlitCommandEncoder> e = [[q commandBuffer] blitCommandEncoder];
    Class ek = object_getClass(e);
    [e endEncoding];
    BOOL a = hookClass(ek, @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:), (IMP)wBlit9);
    BOOL b = hookClass(ek, @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:options:), (IMP)wBlit10);
    [q release];
    gg_kepler_fprintf(stderr, "GG_WEATHER_ASTC blit_hooks class=%s plain=%d options=%d\n", class_getName(ek), a, b);
}

// ---- dispozitiv: crearea texturii
typedef id (*NewTex)(id, SEL, id);
static id wNewTex(id self, SEL _cmd, MTLTextureDescriptor *d) {
    NewTex f = (NewTex)origOf(self, _cmd);
    NSUInteger fmt = d.pixelFormat;
    if (!isASTC8(fmt) || !decoderReady()) return f(self, _cmd, d);
    MTLTextureDescriptor *c = [d copy];
    c.pixelFormat = rgbaFor(fmt);
    id t = f(self, _cmd, c);
    if (t) {
        mark(t, fmt); ensureBlitHooks(self);
        if (atomic_fetch_add(&gTex, 1) < 4)
            gg_kepler_fprintf(stderr, "GG_WEATHER_ASTC texture fmt=%lu → %lu %lux%lu type=%lu storage=%lu usage=0x%lx mips=%lu\n", (unsigned long)fmt,
                              (unsigned long)c.pixelFormat, (unsigned long)c.width, (unsigned long)c.height, (unsigned long)c.textureType,
                              (unsigned long)c.storageMode, (unsigned long)c.usage, (unsigned long)c.mipmapLevelCount);
    }
    [c release];
    return t;
}

// ---- textură: încărcări CPU și vederi
typedef void (*Rep4)(id, SEL, MTLRegion, NSUInteger, const void *, NSUInteger);
typedef void (*Rep6)(id, SEL, MTLRegion, NSUInteger, NSUInteger, const void *, NSUInteger, NSUInteger);
static void wRep4(id self, SEL _cmd, MTLRegion r, NSUInteger lv, const void *b, NSUInteger bpr) {
    Rep4 f = (Rep4)origOf(self, _cmd);
    if (gInside || !markOf(self)) { f(self, _cmd, r, lv, b, bpr); return; }
    uint8_t *rgba = decode(b, bpr, r.size.width, r.size.height);
    if (!rgba) { say("upload_decode_failed", self, r.size.width, r.size.height); return; }
    gInside++; f(self, _cmd, r, lv, rgba, r.size.width * 4); gInside--;
    free(rgba);
    if (atomic_fetch_add(&gUp, 1) < 2) say("upload", self, r.size.width, r.size.height);
}
static void wRep6(id self, SEL _cmd, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
    Rep6 f = (Rep6)origOf(self, _cmd);
    if (gInside || !markOf(self)) { f(self, _cmd, r, lv, sl, b, bpr, bpi); return; }
    uint8_t *rgba = decode(b, bpr, r.size.width, r.size.height);
    if (!rgba) { say("upload_decode_failed", self, r.size.width, r.size.height); return; }
    gInside++; f(self, _cmd, r, lv, sl, rgba, r.size.width * 4, r.size.width * 4 * r.size.height); gInside--;
    free(rgba);
    if (atomic_fetch_add(&gUp, 1) < 2) say("upload", self, r.size.width, r.size.height);
}
typedef id (*View1)(id, SEL, MTLPixelFormat);
typedef id (*View4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
static id wView1(id self, SEL _cmd, MTLPixelFormat f) {
    View1 o = (View1)origOf(self, _cmd);
    NSUInteger m = markOf(self);
    if (!m || !isASTC8(f)) return o(self, _cmd, f);
    id v = o(self, _cmd, rgbaFor(f)); if (v) { mark(v, f); atomic_fetch_add(&gView, 1); }
    return v;
}
static id wView4(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    View4 o = (View4)origOf(self, _cmd);
    NSUInteger m = markOf(self);
    if (!m || !isASTC8(f)) return o(self, _cmd, f, t, l, s);
    id v = o(self, _cmd, rgbaFor(f), t, l, s); if (v) { mark(v, f); atomic_fetch_add(&gView, 1); }
    return v;
}

// Chemată de gg_hao_weather_ramp_install (aceeași poartă: doar Vremea), după ce driverul a trecut verificarea UUID.
unsigned gg_weather_astc_install(const char *deviceClass, const char *textureClass) {
    Class dk = objc_getClass(deviceClass), tk = objc_getClass(textureClass);
    unsigned n = 0;
    n += hookClass(dk, @selector(newTextureWithDescriptor:), (IMP)wNewTex);
    n += hookClass(tk, @selector(replaceRegion:mipmapLevel:withBytes:bytesPerRow:), (IMP)wRep4);
    n += hookClass(tk, @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:), (IMP)wRep6);
    n += hookClass(tk, @selector(newTextureViewWithPixelFormat:), (IMP)wView1);
    n += hookClass(tk, @selector(newTextureViewWithPixelFormat:textureType:levels:slices:), (IMP)wView4);
    gg_kepler_fprintf(stderr, "GG_WEATHER_ASTC armed device=%s texture=%s hooks=%u/5\n", deviceClass, textureClass, n);
    return n;
}
GG_PUBLIC void gg_hao_weather_astc_stats(unsigned *textures, unsigned *uploads, unsigned *blits, unsigned *views, unsigned *failures) {
    if (textures) *textures = atomic_load(&gTex);
    if (uploads) *uploads = atomic_load(&gUp);
    if (blits) *blits = atomic_load(&gBlit);
    if (views) *views = atomic_load(&gView);
    if (failures) *failures = atomic_load(&gFail);
}
K1DEND
cat > "$L/KeplerHAO.m" <<'K1DEND'
// GG-METAL-KEPLER-R1 — HAO-owned ingress of libGGKeplerFramebuffer.dylib.
// The encoder half (Encoder.m) is the validated R12/E source, byte for byte; it is compiled with the same
// flags as in the E A/B probe of 04.12 (FBFramebuffer* -> GGFramebuffer*). This file only replaces the
// probe's private resolver (ProbeInputs.m): the lowerer is the same D binary (sha256 50d01dad…), opened from
// the directory of this library, and its two exports are accepted only if they come from that exact file.
// Nothing runs at load time. gg_hao_kepler_arm() is called once per process by the identity's graphics
// boundary, before the first device enumeration.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <limits.h>
#include <os/log.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define GG_PUBLIC __attribute__((visibility("default")))

typedef id<MTLFunction> (*GGFragmentFn)(id<MTLFunction>,NSUInteger,NSError **);
typedef id<MTLFunction> (*GGVertexFn)(id<MTLFunction>,NSError **);
static GGFragmentFn fragmentFn;
static GGVertexFn vertexFn;

// Same contract as ProbeInputs.m of the validated probe. The encoder is never registered without both.
id<MTLFunction> GGFramebufferFunction(id<MTLFunction> f,NSUInteger n,NSError **e) { return fragmentFn(f,n,e); }
id<MTLFunction> GGFramebufferVertexFunction(id<MTLFunction> f,NSError **e) { return vertexFn(f,e); }

extern int gg_register_lifecycle(void);
extern int gg_kepler_ready(void);
extern int gg_hao_weather_ramp_install(int force); // K1d (GG-VREME): WeatherRamp.m
extern unsigned gg_probe_bindings(void);
extern unsigned gg_probe_pipelines(void);

// Diagnostics of the encoder (its fprintf(stderr,…) lines, see kepler_log.h) keep going to stderr, as in
// the probe; the first 24 lines of a process are also written to the unified log, public, so that a
// physical run can be read with `log show`. No file, no allocation beyond the line buffer.
static _Atomic unsigned ggKeplerLogLines;
GG_PUBLIC int gg_kepler_fprintf(FILE *stream,const char *fmt,...) {
    char line[256];
    va_list ap; va_start(ap,fmt); int n=vsnprintf(line,sizeof line,fmt,ap); va_end(ap);
    if (stream) fputs(line,stream);
    if (atomic_fetch_add_explicit(&ggKeplerLogLines,1,memory_order_relaxed)<24) {
        size_t len=strlen(line); if (len && line[len-1]=='\n') line[len-1]=0;
        os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"GG_E_KEPLER %{public}s",line);
    }
    return n;
}

static bool fileOK(const char *path,struct stat *out) {
    struct stat st;
    if (lstat(path,&st)!=0 || !S_ISREG(st.st_mode) || (st.st_mode & 022)!=0 ||
        !(st.st_uid==0 || st.st_uid==geteuid()) || st.st_size<=0 || st.st_size>8*1024*1024) return false;
    if (out) *out=st;
    return true;
}
static bool fromFile(const void *sym,const struct stat *expected) {
    Dl_info info={0}; struct stat actual;
    return sym && dladdr(sym,&info) && info.dli_fname && stat(info.dli_fname,&actual)==0 &&
           actual.st_dev==expected->st_dev && actual.st_ino==expected->st_ino;
}

// K1c (GG-ICON-PERSISTENCE-R1). History: K1 refused to arm when MTLIGAccelDevice was already loaded (result 6);
// K1b armed but put back every MTLIGAccelDevice method the D lowerer replaced. Physical evidence (Proba-K1b
// 03:25, Diagnostic-Icoane 04:04): the Intel oracle is 0/4 in every arm, g2 included, with no compiler error —
// HD 4000 compiles framebuffer-fetch pipelines and draws them wrong — and after a restart iconservicesagent
// arms with intel_present=0 and then builds its pipelines on AppleIntelHD4000GraphicsMTLDriver. The D lowerer's
// load-time initializer (_install, disassembled) is the Intel half of the validated design: under objc_sync on
// MTLIGAccelDevice and an associated-object guard it hooks the pipeline-creation methods (which chain its encoder,
// command and buffer hooks); NSClassFromString is its only lookup, so when Intel is not loaded yet it installs
// nothing, ever. K1c therefore (a) loads the HD 4000 Metal driver image first when its class is not yet present
// — the same image Metal loads at device enumeration, the order the probe reproduces with GG_K1_PRELOAD_INTEL —
// and (b) leaves the lowerer's Intel hooks in place. Encoder.m keeps NVMTLDevice only. Methods are only counted
// (intel_hooked / intel_added), never changed by this file. GG_KEPLER_NO_INTEL_PRELOAD=1 (probe only) skips (a).
#define GG_INTEL_DRIVER "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"
typedef struct { SEL sel; IMP imp; } GGSaved;
typedef struct { Class cls; GGSaved *m; unsigned n; } GGSnapshot;
static void ggSnap(Class c,GGSnapshot *s) {
    s->cls=c; s->m=NULL; s->n=0; if (!c) return;
    unsigned n=0; Method *l=class_copyMethodList(c,&n);
    if (n) { s->m=calloc(n,sizeof(GGSaved)); if (s->m) { for (unsigned i=0;i<n;i++) { s->m[i].sel=method_getName(l[i]); s->m[i].imp=method_getImplementation(l[i]); } s->n=n; } }
    free(l);
}
// Counts what the lowerer changed (hooked) or added since the snapshot. Read only.
static void ggCount(const GGSnapshot *s,unsigned *hooked,unsigned *added) {
    if (!s->cls) return;
    unsigned n=0; Method *l=class_copyMethodList(s->cls,&n);
    for (unsigned i=0;i<n;i++) {
        SEL sel=method_getName(l[i]); bool found=false;
        for (unsigned j=0;j<s->n;j++) if (s->m[j].sel==sel) { found=true; if (s->m[j].imp!=method_getImplementation(l[i])) (*hooked)++; break; }
        if (!found) (*added)++;
    }
    free(l);
}

static _Atomic int ggArmState; // 0 none, 1 busy, 2 armed, <0 refused
GG_PUBLIC int gg_hao_kepler_arm(const char *dir) {
    int expected=0;
    if (!atomic_compare_exchange_strong(&ggArmState,&expected,1)) return atomic_load(&ggArmState)==2 ? 0 : 1;
    int result=0; unsigned hooked=0,added=0; int intel=0,preloaded=0;
    @autoreleasepool {
        char path[PATH_MAX]; struct stat st;
        if (!dir || snprintf(path,sizeof path,"%s/libmetal-framebuffer.dylib",dir)>=(int)sizeof path || !fileOK(path,&st)) {
            result=2;
        } else {
            Class ic=objc_lookUpClass("MTLIGAccelDevice");
            if (!ic && !getenv("GG_KEPLER_NO_INTEL_PRELOAD") && access(GG_INTEL_DRIVER,R_OK)==0) {
                preloaded=dlopen(GG_INTEL_DRIVER,RTLD_NOW|RTLD_GLOBAL)!=NULL;
                ic=objc_lookUpClass("MTLIGAccelDevice");
            }
            intel=ic!=Nil;
            GGSnapshot si={0},sc={0}; ggSnap(ic,&si); ggSnap(ic ? object_getClass((id)ic) : Nil,&sc);
            void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
            ggCount(&si,&hooked,&added); ggCount(&sc,&hooked,&added);
            free(si.m); free(sc.m);
            void *frag=h ? dlsym(h,"FBFramebufferFunction") : NULL, *vert=h ? dlsym(h,"FBFramebufferVertexFunction") : NULL;
            if (!h) { gg_kepler_fprintf(stderr,"GG_KEPLER_LOWERER_OPEN_FAILED %s\n",dlerror()); result=3; }
            else if (!fromFile(frag,&st) || !fromFile(vert,&st)) result=4;
            else {
                fragmentFn=(GGFragmentFn)frag; vertexFn=(GGVertexFn)vert;
                if (!gg_register_lifecycle()) result=5;
            }
        }
    }
    gg_kepler_fprintf(stderr,"GG_KEPLER_ARM result=%d lowerer=%d lifecycle=%d ready=%d intel_present=%d intel_preloaded=%d intel_hooked=%u intel_added=%u\n",
                      result,fragmentFn!=NULL,result==0,gg_kepler_ready(),intel,preloaded,hooked,added);
    gg_hao_weather_ramp_install(0); // K1d: doar în procesul Vremii, după secvența K1c neschimbată
    atomic_store(&ggArmState,result==0 ? 2 : -result);
    return result;
}
GG_PUBLIC int gg_hao_kepler_state(void) { return atomic_load(&ggArmState); }
GG_PUBLIC unsigned gg_hao_kepler_pipelines(void) { return gg_probe_pipelines(); }
GG_PUBLIC unsigned gg_hao_kepler_bindings(void) { return gg_probe_bindings(); }
GG_PUBLIC int gg_hao_kepler_ready(void) { return gg_kepler_ready(); }
K1DEND
cat > "$L/k1etest.m" <<'K1DEND'
// GG-VREME-P11: proba privată a bibliotecii K1e construite (K1d + emularea ASTC 8×8), încărcată în acest program de test.
// Pe fiecare GPU: textura ASTC 8×8 (212) cerută ca WeatherMaps nu mai oprește procesul; dala ASTC încărcată prin replaceRegion
// (Managed) și prin blit din buffer (Private) și o vedere 212 sunt citite în shader și comparate exact cu decodarea de referință;
// o textură RGBA8 obișnuită rămâne neatinsă; rampa VFX (K1d) merge în continuare. Compilat fără ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <AppleTextureEncoder.h>
#include "gg_at.h"
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 512
static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "kernel void rd(texture2d<float, access::read> t [[texture(0)]], device uchar4 *o [[buffer(0)]], uint2 g [[thread_position_in_grid]]) {\n"
  "  o[g.y * 512 + g.x] = uchar4(round(t.read(g) * 255.0f)); }\n";
typedef id (*New5)(id,SEL,MTLPixelFormat,MTLTextureType,NSRange,NSRange,MTLTextureSwizzleChannels);

static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint8_t *want) {
  if (!t) return -1; if (!p) return -3;
  id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(N/16, N/16, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("K1E       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  int ok = memcmp(b.contents, want, N*N*4) == 0 ? 1 : 0;
  if (!ok) { const uint8_t *g = b.contents; printf("K1E       primul pixel: %02x%02x%02x%02x (așteptat %02x%02x%02x%02x)\n", g[0],g[1],g[2],g[3], want[0],want[1],want[2],want[3]); }
  [b release]; [q release];
  return ok;
}
static const char *v(int n) { return n == 1 ? "PASS" : "FAIL"; }

int main(int argc, char **argv) { @autoreleasepool {
  if (argc < 2) return 2;
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("K1E nu pot încărca biblioteca: %s\nK1E REZULTAT FAIL\n", dlerror()); return 1; }
  int (*inst)(int) = (int (*)(int))dlsym(h, "gg_hao_weather_ramp_install");
  void (*st)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_weather_astc_stats");
  if (!inst || !st) { printf("K1E lipsesc exporturile K1e\nK1E REZULTAT FAIL\n"); return 1; }
  int fails = 0;
  int g0 = inst(0); printf("K1E poarta în alt proces decât Vremea: %d (așteptat 3) %s\n", g0, g0 == 3 ? "PASS" : "FAIL"); fails += g0 != 3;
  int g1 = inst(1); printf("K1E armare forțată (doar proba): %d (așteptat 2) %s\n", g1, g1 == 2 ? "PASS" : "FAIL"); fails += g1 != 2;
  // dala de referință: RGBA cu transparență, codată ASTC 8×8 și decodată independent (aceeași bibliotecă de sistem)
  void *ate = dlopen("/usr/lib/libate.dylib", RTLD_NOW | RTLD_LOCAL);
  __typeof__(&at_encoder_create) pC = ate ? dlsym(ate, "at_encoder_create") : NULL;
  __typeof__(&at_encoder_compress_texels) pK = ate ? dlsym(ate, "at_encoder_compress_texels") : NULL;
  __typeof__(&at_encoder_decompress_texels) pD = ate ? dlsym(ate, "at_encoder_decompress_texels") : NULL;
  if (!pC || !pK || !pD) { printf("K1E libate lipsește\nK1E REZULTAT FAIL\n"); return 1; }
  uint8_t *rgba = malloc(N*N*4), *ref = malloc(N*N*4), *blocks = calloc(1, (N/8)*(N/8)*16);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) {
    uint8_t *p = rgba + (y*N + x)*4; int r2 = (x-256)*(x-256) + (y-256)*(y-256);
    p[0] = (uint8_t)(x/2); p[1] = (uint8_t)(r2 < 160*160 ? 200 : y/2); p[2] = (uint8_t)((x^y) & 0x3F ? 64 : 255); p[3] = (uint8_t)(r2 < 200*200 ? 255 : (x+y)/4); }
  at_encoder_t enc = pC(GG_AT_TEXEL, GG_AT_ALPHA, GG_AT_BLOCK, GG_AT_ALPHA, NULL);
  at_texel_region_t src = { .texels = rgba, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  at_block_buffer_t blk = { .blocks = blocks, .rowBytes = (N/8)*16, .sliceBytes = (N/8)*(N/8)*16 };
  at_texel_region_t dst = { .texels = ref, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  if (!enc || (double)pK(enc, &src, &blk, 0.01f, (at_flags_t)0) < 0 || (long)pD(enc, &blk, &dst, (at_flags_t)0) < 0) { printf("K1E dala de referință a eșuat\nK1E REZULTAT FAIL\n"); return 1; }
  double sum = 0; for (int i = 0; i < N*N*4; i++) sum += abs((int)ref[i] - (int)rgba[i]);
  printf("K1E dala de referință ASTC 8×8 512×512 cu transparență: eroare medie %.2f\n", sum / (N*N*4));
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) {
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLComputePipelineState> pr = lib ? [d newComputePipelineStateWithFunction:[[lib newFunctionWithName:@"rd"] autorelease] error:&err] : nil;
    IMP cur = class_getMethodImplementation(object_getClass(d), @selector(newTextureWithDescriptor:));
    Dl_info di = {0}; dladdr((const void *)cur, &di);
    BOOL armed = di.dli_fname && strstr(di.dli_fname, strrchr(argv[1], '/')) != NULL;
    printf("K1E %s: clasa %s; newTextureWithDescriptor: %s\n", d.name.UTF8String, object_getClassName(d), armed ? "emulat de K1e" : "NEEMULAT");
    if (!armed) { printf("K1E   STOP pe acest GPU: fără emulare, textura 212 ar opri procesul\n"); fails++; continue; }
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:(MTLPixelFormat)212 width:N height:N mipmapped:NO];
    td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    td.storageMode = MTLStorageModeManaged; id<MTLTexture> tm = [d newTextureWithDescriptor:td];
    [tm replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:blocks bytesPerRow:(N/8)*16];
    td.storageMode = MTLStorageModePrivate; id<MTLTexture> tp = [d newTextureWithDescriptor:td];
    id<MTLBuffer> up = [d newBufferWithBytes:blocks length:(N/8)*(N/8)*16 options:MTLResourceStorageModeShared];
    id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
    [be copyFromBuffer:up sourceOffset:0 sourceBytesPerRow:(N/8)*16 sourceBytesPerImage:(N/8)*(N/8)*16 sourceSize:MTLSizeMake(N, N, 1)
             toTexture:tp destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
    [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
    id<MTLTexture> vw = [tm newTextureViewWithPixelFormat:(MTLPixelFormat)212];
    printf("K1E   textura 212: %s (format real %lu, clasa %s)\n", tm ? "creată, fără aserție" : "nil", (unsigned long)tm.pixelFormat, tm ? object_getClassName(tm) : "-");
    int a = viaShader(d, pr, tm, ref), b = viaShader(d, pr, tp, ref), c = viaShader(d, pr, vw, ref);
    printf("K1E   ASTC prin replaceRegion (Managed): %s | prin blit din buffer (Private): %s | vedere 212: %s\n", v(a), v(b), v(c));
    fails += (a != 1) + (b != 1) + (c != 1);
    MTLTextureDescriptor *nd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:N height:N mipmapped:NO];
    nd.usage = MTLTextureUsageShaderRead; nd.storageMode = MTLStorageModeManaged;
    id<MTLTexture> tn = [d newTextureWithDescriptor:nd];
    [tn replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:rgba bytesPerRow:N*4];
    int n = viaShader(d, pr, tn, rgba);
    printf("K1E   textură RGBA8 obișnuită (trebuie neatinsă): %s\n", v(n)); fails += n != 1;
    MTLTextureDescriptor *rd = [MTLTextureDescriptor new]; rd.textureType = MTLTextureType1DArray; rd.pixelFormat = MTLPixelFormatRGBA16Float;
    rd.width = 256; rd.arrayLength = 2; rd.storageMode = MTLStorageModeManaged; rd.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> ramp = [d newTextureWithDescriptor:rd]; [rd release];
    id rv = ((New5)objc_msgSend)(ramp, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault);
    printf("K1E   rampa VFX (K1d) încă merge: %s\n", rv ? "PASS" : "FAIL"); fails += rv == nil;
    [rv release]; [ramp release]; [tn release]; [vw release]; [up release]; [q release]; [tp release]; [tm release]; [pr release]; [lib release];
  }
  unsigned t = 0, u = 0, bl = 0, vv = 0, fl = 0; st(&t, &u, &bl, &vv, &fl);
  printf("K1E statistici ASTC: texturi %u, încărcări %u, blituri %u, vederi %u, eșecuri %u\n", t, u, bl, vv, fl);
  if (fl) fails++;
  printf("K1E REZULTAT %s\n", fails ? "FAIL" : "PASS");
  return fails ? 1 : 0;
}}
K1DEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P11"
echo "VIATA_VP11 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP11_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f k1e.out k1e.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p11-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p11-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP11_REMOTE_END; exit 0; }
echo "=== pas 2: pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: libGGKeplerFramebuffer $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
echo "--- P11: K1e într-un program de test (≤60 s)"
[ -x k1etest ] && [ -f libGGKeplerFramebuffer.dylib ] || { echo "STOP: lipsesc fișierele probei"; fin; }
s=$(date +%s); t 60 ./k1etest "$W/libGGKeplerFramebuffer.dylib" > k1e.out 2> k1e.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^K1E' k1e.out | sed 's/^K1E /  /' | cut -c1-240
grep -a -E '^GG_WEATHER_(ASTC|RAMP)' k1e.err | head -14 | sed 's/^/  jurnal: /' | cut -c1-220
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1e.err | head -3 | cut -c1-220 | sed 's/^/  stderr: /'
echo "REZULTAT P11: $(grep '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
fin
EOF
{
echo "GG_VREME_K1E start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9]+)/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
ok=1
for w in "kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "kepler/KeplerHAO.m e2eb3a13515185662f6e35cc460747eb24e07bc337bc99352d76490674c9dd7c" \
         "kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" "kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f"; do
  set -- $w; [ -f "$C/$1" ] && [ "$(sha "$C/$1")" = "$2" ] && echo "sursa K1c neschimbată: $1" || { echo "STOP: $C/$1 lipsește sau diferă de K1c"; ok=0; }
done
[ $ok = 1 ] || exit 1
dk=$(diff "$C/kepler/KeplerHAO.m" "$L/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 2 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1d = K1c + 2 rânduri (apelul adaptorului), nimic șters" || { echo "STOP: KeplerHAO.m K1d nu e K1c + 2 rânduri"; exit 1; }
[ "$(sha "$L/WeatherRamp.m")" = a51040008a806b69df52b7187d218a835f7f674e135f2424553733865c74f251 ] && [ "$(sha "$L/WeatherASTC.m")" = d9f2ae0ff16378d1b9d1e41d1ccffd1e8a65bab866c015e4a9a3df24776a3ab2 ] || { echo "STOP: sursele K1e nu au hash-ul așteptat"; exit 1; }
H="$sdk/usr/include/AppleTextureEncoder.h"; [ -f "$H" ] || { echo "STOP: SDK-ul nu are AppleTextureEncoder.h"; exit 1; }
pick(){ for n in "$@"; do grep -q -w "$n" "$H" && { echo "$n"; return; }; done; }
TX=$(pick at_texel_format_rgba8_unorm); BL=$(pick at_block_format_astc_8x8_ldr); AL=$(pick at_alpha_not_premultiplied)
[ -n "$TX" ] && [ -n "$BL" ] && [ -n "$AL" ] || { echo "STOP: antetul AppleTextureEncoder diferă (texel=$TX bloc=$BL alfa=$AL)"; exit 1; }
printf '#define GG_AT_TEXEL %s\n#define GG_AT_BLOCK %s\n#define GG_AT_ALPHA %s\n' "$TX" "$BL" "$AL" > "$L/gg_at.h"; echo "antet AppleTextureEncoder: $TX, $BL, $AL"
echo "=== pas 1: construire pe iMac (≤120 s)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
mkdir -p "$L/k1c" "$L/k1d"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$C/kepler/KeplerHAO.m" -o "$L/kh-k1c.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1c.o" -framework Foundation -framework Metal -lobjc -o "$L/k1c/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1c nu se reconstruiește:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1c/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
k1c=$(sha "$L/k1c/libGGKeplerFramebuffer.dylib")
[ "$k1c" = 5010f7426be5405fd3adc54cd4b499c928ca990d4b9963b57db906a36e308248 ] && echo "[$(date +%T)] K1c refăcut = 5010f7426be5 (identic cu cel instalat): construirea e reproductibilă" || echo "[$(date +%T)] ATENȚIE: K1c refăcut = ${k1c:0:12}, nu 5010f7426be5 (toolchain diferit?); K1d se compară doar ca surse"
cb "${KF[@]}" -c "$L/KeplerHAO.m" -o "$L/kh-k1d.o" && cb "${KF[@]/-fobjc-arc/-fno-objc-arc}" -Wall -Wextra -Wno-unused-parameter -c "$L/WeatherRamp.m" -o "$L/wr.o" && \
cb "${KF[@]/-fobjc-arc/-fno-objc-arc}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$L" -c "$L/WeatherASTC.m" -o "$L/astc.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1d.o" "$L/wr.o" "$L/astc.o" -framework Foundation -framework Metal -lobjc -o "$L/k1d/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1e nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | tail -15 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/k1d/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/k1d/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1e"; exit 1; }
k1d=$(sha "$L/k1d/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1e construit: ${k1d:0:12} ($(stat -f %z "$L/k1d/libGGKeplerFramebuffer.dylib") octeți); avertismente: $(grep -c 'warning:' "$L/cc.log")"
ex=$("$nmx" -gU "$L/k1d/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_hao_' | tr '\n' ' ')
echo "exporturi K1e: $ex"
case "$ex" in *_gg_hao_weather_ramp_install*_gg_hao_weather_ramp_stats*) ;; *) echo "STOP: lipsește exportul adaptorului"; exit 1;; esac
case "$ex" in *_gg_hao_weather_astc_stats*) ;; *) echo "STOP: lipsește exportul emulării ASTC"; exit 1;; esac
ci=$(otool -l "$L/k1d/libGGKeplerFramebuffer.dylib" | grep -c 'sectname __mod_init_func\|sectname __init_offsets'); echo "constructori statici în K1e: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1e are constructori"; exit 1; }
d1=$(otool -L "$L/k1c/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); d2=$(otool -L "$L/k1d/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d1" = "$d2" ] && echo "dependențe K1e = K1c (libate nu e legat, se deschide la nevoie) (aceleași $(printf '%s\n' "$d2" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1e are alte dependențe decât K1c"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$L/k1etest.m" -I "$L" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: programul de probă nu se construiește:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1etest" >/dev/null 2>&1
mkdir -p "$K"; cp -f "$L/k1d/libGGKeplerFramebuffer.dylib" "$L/WeatherRamp.m" "$L/WeatherASTC.m" "$L/KeplerHAO.m" "$L/gg_at.h" "$K/"
( cd "$K" && shasum -a 256 libGGKeplerFramebuffer.dylib WeatherRamp.m WeatherASTC.m KeplerHAO.m gg_at.h > SHA256SUMS.txt; echo "rollback: /usr/lib/hao/libGGKeplerFramebuffer.dylib K1c 5010f7426be5405fd3adc54cd4b499c928ca990d4b9963b57db906a36e308248" >> SHA256SUMS.txt )
echo "[$(date +%T)] păstrat pentru snapshot: $K (bibliotecă, surse, SHA256SUMS.txt)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P11" /tmp/gg-vreme-p11.txt /tmp/gg-vreme-p11-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P11"' 2>&1
scp -q -o ControlPath="$CP" "$L/k1d/libGGKeplerFramebuffer.dylib" "$L/k1etest" "$TARGET:Developer/GG-VREME-P11/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P11"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P11/p11.sh"; nohup bash "$HOME/Developer/GG-VREME-P11/p11.sh" > /tmp/gg-vreme-p11.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP11" /tmp/gg-vreme-p11.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p11.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P11 /tmp/gg-vreme-p11.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_K1E_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p11.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP11_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p11.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP11_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p11.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p11-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p11.txt /tmp/gg-vreme-p11-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P11" /tmp/gg-vreme-p11.txt /tmp/gg-vreme-p11-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_K1E_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
