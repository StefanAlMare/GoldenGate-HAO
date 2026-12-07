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
