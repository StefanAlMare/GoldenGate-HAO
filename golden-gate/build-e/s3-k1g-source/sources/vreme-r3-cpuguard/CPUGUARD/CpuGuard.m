// GG-VREME-R3 CPUGUARD r1 — garda accesului CPU la texturi pentru GPU-urile Mac fără memorie unificată (HD4000, GT650M, orice driver
// Metal din /System/Library/Extensions). Parte din libGGKeplerFramebuffer.dylib (K1f-ds4), lângă TEXGUARD, BUFCOH și DSGUARD.
// Dovedit (Weather-2026-12-08-154200.ips, R5 faza 1, K1f-ds3 UUID 4170ad4d): la a doua închidere a hărții mari, pe firul
//   com.apple.MapKit.MKTileOverlay.Operation, WeatherMaps → -[MTLIGAccelTexture replaceRegion:mipmapLevel:withBytes:bytesPerRow:]
//   → (wRep6 din K1e, care doar TRECE apelul neschimbat: întoarcerea la wRep6+537 = 0x8ee9 e ramura fără decodare, verificat prin
//   dezasamblare) → replaceRegion:…slice:… → CpuSwizzleBlt scrie la adresa 0 (EXC_BAD_ACCESS, „no mapping for user data write”,
//   rdi = 0). Deci driverul nu are o mapare CPU pentru textura în care aplicația copiază dala. Pe GPU-urile Apple (memorie unificată)
//   orice textură are memorie accesibilă CPU-ului, deci codul gândit pentru ele nu cade; pe Mac-urile clasice o textură fără mapare
//   CPU este: (a) Private (sau memoryless), (b) purgeable golită de sistem (Empty), (c) Volatile golită între timp.
// Ce face: pe toate clasele de textură din drivere (descoperite ca la DSGUARD, plus clasele încărcate ulterior), cele 4 căi CPU
//   (replaceRegion 4/6 argumente, getBytes 4/6 argumente) aleg ruta ÎNAINTE de driver:
//   - Private → aceeași copie făcută de GPU: buffer Shared temporar + blit (copyFromBuffer…/copyFromTexture…), sincron, ca replaceRegion
//     și getBytes (care sunt sincrone); datele aplicației identice; rândurile nealiniate se re-aliniază. Memoryless → sărit (nu are memorie).
//   - purgeable Empty → sărit (conținutul e oricum aruncat; Metal cere NonVolatile înainte de folosire); numărat și semnalat.
//   - purgeable Volatile → NonVolatile pe durata copiei, apoi înapoi Volatile; dacă între timp a fost golită → Empty la loc și sărit.
//   - orice altceva (cazul normal: Shared/Managed NonVolatile) → apelul original, neschimbat, fără nicio altă operație.
//   Vederile, texturile din buffer și din IOSurface nu au stare purgeable proprie: pentru ele contează doar regula Private;
//   la texturile din heap contează starea heap-ului (Empty → sărit).
//   Apelul intern al driverului (4 → 6 argumente) trece neatins (contor pe fir).
// Date ASTC 8×8 către o textură emulată de K1e (RGBA8 la driver, rândul aplicației mai scurt decât 4×lățimea): pe ruta Private
//   blitul trece prin cârligul de blit al K1e, care le decodează; se citesc din memoria aplicației exact rândurile de blocuri.
// Nimic nu rulează la încărcare: gg_hao_cpuguard_install() e chemată o dată pe proces. GG_CPUGUARD_DISABLE=1 o oprește (doar probe).
// Compilat FĂRĂ ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <objc/runtime.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define CG_EXT "/System/Library/Extensions/"

static _Atomic unsigned cgUp, cgDown, cgBracket, cgEmpty, cgFail, cgTexClasses, cgLog;
static __thread int cgInside;

// ---- intervalele segmentelor driverelor Metal (aceeași metodă ca TEXGUARD/DSGUARD)
typedef struct { uintptr_t lo, hi; } CGRange;
static CGRange cgRanges[96];
static _Atomic unsigned cgImages, cgRangeN;
static pthread_mutex_t cgRangeLock = PTHREAD_MUTEX_INITIALIZER;
static void cgAddImage(const struct mach_header *mh, intptr_t slide) {
    Dl_info i = {0};
    if (!mh || mh->magic != MH_MAGIC_64 || !dladdr(mh, &i) || !i.dli_fname || strncmp(i.dli_fname, CG_EXT, sizeof CG_EXT - 1) != 0) return;
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    const struct load_command *lc = (const struct load_command *)(h + 1);
    pthread_mutex_lock(&cgRangeLock);
    for (uint32_t k = 0; k < h->ncmds; k++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize)) {
        if (lc->cmd != LC_SEGMENT_64) continue;
        const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
        if (!strcmp(sg->segname, "__PAGEZERO") || !strcmp(sg->segname, "__LINKEDIT") || !strcmp(sg->segname, "__TEXT") || !sg->vmsize) continue;
        unsigned n = atomic_load(&cgRangeN);
        if (n >= sizeof cgRanges / sizeof *cgRanges) break;
        cgRanges[n].lo = (uintptr_t)(sg->vmaddr + slide); cgRanges[n].hi = cgRanges[n].lo + (uintptr_t)sg->vmsize;
        atomic_store(&cgRangeN, n + 1);
    }
    atomic_fetch_add(&cgImages, 1);
    pthread_mutex_unlock(&cgRangeLock);
}
static BOOL cgInDriver(const void *p) {
    uintptr_t a = (uintptr_t)p; unsigned n = atomic_load(&cgRangeN);
    for (unsigned i = 0; i < n; i++) if (a >= cgRanges[i].lo && a < cgRanges[i].hi) return YES;
    return NO;
}

// ---- tabela cârligelor (per clasă, per selector; se înlănțuie cu K1e și cu orice alt cârlig: originalul = IMP-ul curent)
enum { CG_REP4 = 0, CG_REP6 = 1, CG_GET4 = 2, CG_GET6 = 3 };
typedef struct { Class cls; SEL sel; IMP imp; IMP repl; } CGHook;
static CGHook cgHooks[64];
static _Atomic unsigned cgHookN;
static pthread_mutex_t cgHookLock = PTHREAD_MUTEX_INITIALIZER;
static void cgRep4At(unsigned ix, id s, MTLRegion r, NSUInteger lv, const void *b, NSUInteger bpr);
static void cgRep6At(unsigned ix, id s, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi);
static void cgGet4At(unsigned ix, id s, void *b, NSUInteger bpr, MTLRegion r, NSUInteger lv);
static void cgGet6At(unsigned ix, id s, void *b, NSUInteger bpr, NSUInteger bpi, MTLRegion r, NSUInteger lv, NSUInteger sl);
static IMP cgMake(int kind, unsigned ix) {
    switch (kind) {
    case CG_REP4: return imp_implementationWithBlock((id)^(id s, MTLRegion r, NSUInteger lv, const void *b, NSUInteger bpr) { cgRep4At(ix, s, r, lv, b, bpr); });
    case CG_REP6: return imp_implementationWithBlock((id)^(id s, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) { cgRep6At(ix, s, r, lv, sl, b, bpr, bpi); });
    case CG_GET4: return imp_implementationWithBlock((id)^(id s, void *b, NSUInteger bpr, MTLRegion r, NSUInteger lv) { cgGet4At(ix, s, b, bpr, r, lv); });
    default: return imp_implementationWithBlock((id)^(id s, void *b, NSUInteger bpr, NSUInteger bpi, MTLRegion r, NSUInteger lv, NSUInteger sl) { cgGet6At(ix, s, b, bpr, bpi, r, lv, sl); });
    }
}
static int cgHookLocked(Class k, SEL sel, int kind) {
    Method m = class_getInstanceMethod(k, sel);
    if (!m) return 0;
    unsigned n = atomic_load(&cgHookN);
    IMP cur = method_getImplementation(m);
    for (unsigned i = 0; i < n; i++) if ((cgHooks[i].cls == k && cgHooks[i].sel == sel) || cgHooks[i].repl == cur) return 1;
    if (n >= sizeof cgHooks / sizeof *cgHooks) return 0;
    IMP repl = cgMake(kind, n);
    if (!repl) return 0;
    cgHooks[n].cls = k; cgHooks[n].sel = sel; cgHooks[n].imp = cur; cgHooks[n].repl = repl;
    atomic_store(&cgHookN, n + 1);
    Class sup = class_getSuperclass(k);
    if (!(sup && class_getInstanceMethod(sup, sel) == m)) { method_setImplementation(m, repl); return 2; }
    return class_addMethod(k, sel, repl, method_getTypeEncoding(m)) ? 2 : 0;
}
static int cgHook(Class k, SEL sel, int kind) {
    if (!k) return 0;
    pthread_mutex_lock(&cgHookLock);
    int r = cgHookLocked(k, sel, kind);
    pthread_mutex_unlock(&cgHookLock);
    return r;
}
static IMP cgOrigAt(unsigned ix) { return ix < atomic_load(&cgHookN) ? cgHooks[ix].imp : NULL; }

// ---- formate: octeți pe pixel (0 = necunoscut sau comprimat) și blocuri
static NSUInteger cgBpp(NSUInteger f) {
    if (f == 1 || (f >= 10 && f <= 14) || f == 253) return 1;
    if ((f >= 20 && f <= 25) || (f >= 30 && f <= 34) || (f >= 40 && f <= 43) || f == 250) return 2;
    if ((f >= 53 && f <= 55) || (f >= 60 && f <= 65) || (f >= 70 && f <= 74) || f == 80 || f == 81 || (f >= 90 && f <= 94) || f == 252) return 4;
    if ((f >= 103 && f <= 105) || (f >= 110 && f <= 115)) return 8;
    if (f >= 123 && f <= 125) return 16;
    return 0;
}
static NSUInteger cgBC(NSUInteger f) {   // BC1–BC7: octeți pe bloc 4×4 (0 = nu e BC)
    if (f == 130 || f == 131 || f == 140 || f == 141) return 8;
    if ((f >= 132 && f <= 135) || (f >= 142 && f <= 143) || (f >= 150 && f <= 153)) return 16;
    return 0;
}
typedef struct { NSUInteger rows, rowBytes, rowsBlit; BOOL astc; } CGShape;
static CGShape cgShape(NSUInteger fmt, MTLSize sz, NSUInteger bpr) {
    CGShape s; NSUInteger bpp = cgBpp(fmt), bc = cgBC(fmt);
    s.astc = NO;
    if (bc) { s.rows = (sz.height + 3) / 4; s.rowBytes = (sz.width + 3) / 4 * bc; }
    else if (bpp && bpr < bpp * sz.width) { s.astc = YES; s.rows = (sz.height + 7) / 8; s.rowBytes = (sz.width + 7) / 8 * 16; }   // K1e
    else if (bpp) { s.rows = sz.height; s.rowBytes = bpp * sz.width; }
    else { s.rows = sz.height; s.rowBytes = bpr; }
    if (s.rowBytes > bpr) s.rowBytes = bpr;
    s.rowsBlit = s.astc ? sz.height : s.rows;
    return s;
}

// ---- coada de blit a dispozitivului (una pe dispozitiv, ținută de dispozitiv)
static char cgQueueKey;
static pthread_mutex_t cgQueueLock = PTHREAD_MUTEX_INITIALIZER;
static id<MTLCommandQueue> cgQueue(id<MTLDevice> dev) {
    pthread_mutex_lock(&cgQueueLock);
    id<MTLCommandQueue> q = objc_getAssociatedObject(dev, &cgQueueKey);
    if (!q) { q = [dev newCommandQueue]; if (q) { q.label = @"gg-cpuguard"; objc_setAssociatedObject(dev, &cgQueueKey, q, OBJC_ASSOCIATION_RETAIN); [q release]; } }
    pthread_mutex_unlock(&cgQueueLock);
    return q;
}
static void cgSay(const char *what, id t, MTLSize sz, NSUInteger lv, NSUInteger bpr) {
    if (atomic_fetch_add(&cgLog, 1) < 16)
        gg_kepler_fprintf(stderr, "GG_CPUGUARD %s class=%s fmt=%lu storage=%lu %lux%lux%lu lv=%lu bpr=%lu\n", what, t ? object_getClassName(t) : "-",
                          (unsigned long)[(id<MTLTexture>)t pixelFormat], (unsigned long)[(id<MTLTexture>)t storageMode],
                          (unsigned long)sz.width, (unsigned long)sz.height, (unsigned long)sz.depth, (unsigned long)lv, (unsigned long)bpr);
}

// ---- ruta: 0 = apelul original (cu stare de readus în *restore), 1 = prin GPU (Private), 2 = sărit
static int cgRoute(id<MTLTexture> t, MTLPurgeableState *restore) {
    *restore = MTLPurgeableStateKeepCurrent;
    MTLStorageMode m = t.storageMode;
    if (m == MTLStorageModePrivate) return 1;
    if (m == MTLStorageModeMemoryless) return 2;
    if (t.parentTexture || t.buffer || t.iosurface) return 0;            // starea purgeable aparține părintelui/bufferului/suprafeței
    if (t.heap) return [t.heap setPurgeableState:MTLPurgeableStateKeepCurrent] == MTLPurgeableStateEmpty ? 2 : 0;   // heap: starea e a heap-ului
    MTLPurgeableState s = [t setPurgeableState:MTLPurgeableStateKeepCurrent];
    if (s == MTLPurgeableStateEmpty) return 2;
    if (s == MTLPurgeableStateVolatile) {
        MTLPurgeableState was = [t setPurgeableState:MTLPurgeableStateNonVolatile];
        if (was == MTLPurgeableStateEmpty) { [t setPurgeableState:MTLPurgeableStateEmpty]; return 2; }
        *restore = MTLPurgeableStateVolatile; atomic_fetch_add(&cgBracket, 1);
    }
    return 0;
}
static void cgRestore(id<MTLTexture> t, MTLPurgeableState restore) {
    if (restore == MTLPurgeableStateVolatile) [t setPurgeableState:MTLPurgeableStateVolatile];
}

// ---- încărcare prin GPU (Private): buffer Shared temporar + blit, sincron
static BOOL cgUpload(id<MTLTexture> t, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
    MTLSize sz = r.size;
    if (!b || !sz.width || !sz.height || !sz.depth) return YES;
    CGShape s = cgShape(t.pixelFormat, sz, bpr);
    NSUInteger bpp = cgBpp(t.pixelFormat), al = bpp > 4 ? bpp : 4;
    NSUInteger nbpr = bpr;
    if (!s.astc && bpp && bpr % al) nbpr = (s.rowBytes + al - 1) / al * al;      // re-aliniere a rândului
    BOOL three = t.textureType == MTLTextureType3D;
    NSUInteger img = three && bpi >= bpr * s.rows ? bpi : bpr * s.rows;          // pasul imaginii în memoria aplicației
    NSUInteger nimg = nbpr * s.rowsBlit, depth = three ? sz.depth : 1;
    NSUInteger len = nimg * depth + (s.astc ? bpp * sz.width : 0); if (!len) return YES;   // ASTC: rezervă dacă blitul nu e decodat de K1e
    id<MTLBuffer> buf = [t.device newBufferWithLength:len options:MTLResourceStorageModeShared];
    if (!buf) return NO;
    uint8_t *d = buf.contents; const uint8_t *src = b;
    memset(d, 0, len);
    for (NSUInteger z = 0; z < depth; z++)
        for (NSUInteger y = 0; y < s.rows; y++) memcpy(d + z * nimg + y * nbpr, src + z * img + y * bpr, s.rowBytes);
    id<MTLCommandQueue> q = cgQueue(t.device);
    BOOL ok = NO;
    if (q) @autoreleasepool {
        id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
        [e copyFromBuffer:buf sourceOffset:0 sourceBytesPerRow:nbpr sourceBytesPerImage:nimg sourceSize:sz
                toTexture:t destinationSlice:sl destinationLevel:lv destinationOrigin:r.origin];
        [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
        ok = cb.status == MTLCommandBufferStatusCompleted;
    }
    [buf release];
    return ok;
}
// ---- citire prin GPU (Private): blit în buffer Shared temporar, sincron, apoi în memoria aplicației
static BOOL cgDownload(id<MTLTexture> t, MTLRegion r, NSUInteger lv, NSUInteger sl, void *b, NSUInteger bpr, NSUInteger bpi) {
    MTLSize sz = r.size;
    if (!b || !sz.width || !sz.height || !sz.depth) return YES;
    CGShape s = cgShape(t.pixelFormat, sz, bpr);
    if (s.astc) return NO;                                                       // rând mai scurt decât pixelii: cerere invalidă
    NSUInteger bpp = cgBpp(t.pixelFormat), al = bpp > 4 ? bpp : 4;
    NSUInteger nbpr = bpp && bpr % al ? (s.rowBytes + al - 1) / al * al : bpr;
    BOOL three = t.textureType == MTLTextureType3D;
    NSUInteger img = three && bpi >= bpr * s.rows ? bpi : bpr * s.rows;
    NSUInteger nimg = nbpr * s.rows, depth = three ? sz.depth : 1, len = nimg * depth;
    if (!len) return YES;
    id<MTLBuffer> buf = [t.device newBufferWithLength:len options:MTLResourceStorageModeShared];
    if (!buf) return NO;
    id<MTLCommandQueue> q = cgQueue(t.device);
    BOOL ok = NO;
    if (q) @autoreleasepool {
        id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
        [e copyFromTexture:t sourceSlice:sl sourceLevel:lv sourceOrigin:r.origin sourceSize:sz
                  toBuffer:buf destinationOffset:0 destinationBytesPerRow:nbpr destinationBytesPerImage:nimg];
        [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
        ok = cb.status == MTLCommandBufferStatusCompleted;
    }
    if (ok) {
        const uint8_t *src = buf.contents; uint8_t *d = b;
        for (NSUInteger z = 0; z < depth; z++)
            for (NSUInteger y = 0; y < s.rows; y++) memcpy(d + z * img + y * bpr, src + z * nimg + y * nbpr, s.rowBytes);
    }
    [buf release];
    return ok;
}

// ---- cele 4 căi
typedef void (*Rep4)(id, SEL, MTLRegion, NSUInteger, const void *, NSUInteger);
typedef void (*Rep6)(id, SEL, MTLRegion, NSUInteger, NSUInteger, const void *, NSUInteger, NSUInteger);
typedef void (*Get4)(id, SEL, void *, NSUInteger, MTLRegion, NSUInteger);
typedef void (*Get6)(id, SEL, void *, NSUInteger, NSUInteger, MTLRegion, NSUInteger, NSUInteger);
static int cgDecide(id t, MTLRegion r, NSUInteger lv, NSUInteger bpr, BOOL up, MTLPurgeableState *restore) {
    int route = cgRoute(t, restore);
    if (route == 2) { atomic_fetch_add(&cgEmpty, 1); cgSay(up ? "skip_up_no_cpu_memory" : "skip_down_no_cpu_memory", t, r.size, lv, bpr); }
    return route;
}
static void cgRep4At(unsigned ix, id s, MTLRegion r, NSUInteger lv, const void *b, NSUInteger bpr) {
    Rep4 f = (Rep4)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, r, lv, b, bpr); return; }
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, YES, &rs);
    if (route == 0) { cgInside++; f(s, sel, r, lv, b, bpr); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgUpload(s, r, lv, 0, b, bpr, 0); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgUp, 1) < 4) cgSay("staged_up", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_up_failed", s, r.size, lv, bpr); } }
}
static void cgRep6At(unsigned ix, id s, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
    Rep6 f = (Rep6)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, r, lv, sl, b, bpr, bpi); return; }
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, YES, &rs);
    if (route == 0) { cgInside++; f(s, sel, r, lv, sl, b, bpr, bpi); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgUpload(s, r, lv, sl, b, bpr, bpi); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgUp, 1) < 4) cgSay("staged_up", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_up_failed", s, r.size, lv, bpr); } }
}
static void cgGet4At(unsigned ix, id s, void *b, NSUInteger bpr, MTLRegion r, NSUInteger lv) {
    Get4 f = (Get4)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, b, bpr, r, lv); return; }
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, NO, &rs);
    if (route == 0) { cgInside++; f(s, sel, b, bpr, r, lv); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgDownload(s, r, lv, 0, b, bpr, 0); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgDown, 1) < 4) cgSay("staged_down", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_down_failed", s, r.size, lv, bpr); } }
}
static void cgGet6At(unsigned ix, id s, void *b, NSUInteger bpr, NSUInteger bpi, MTLRegion r, NSUInteger lv, NSUInteger sl) {
    Get6 f = (Get6)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, b, bpr, bpi, r, lv, sl); return; }
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, NO, &rs);
    if (route == 0) { cgInside++; f(s, sel, b, bpr, bpi, r, lv, sl); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgDownload(s, r, lv, sl, b, bpr, bpi); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgDown, 1) < 4) cgSay("staged_down", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_down_failed", s, r.size, lv, bpr); } }
}

// ---- descoperirea claselor de textură din drivere
static BOOL cgConforms(Class c, Protocol *p) {
    for (Class k = c; k; k = class_getSuperclass(k)) if (class_conformsToProtocol(k, p)) return YES;
    return NO;
}
static void cgConsider(Class c) {
    if (!c || class_isMetaClass(c) || !cgInDriver((const void *)c) || !cgConforms(c, @protocol(MTLTexture))) return;
    int a = cgHook(c, @selector(replaceRegion:mipmapLevel:withBytes:bytesPerRow:), CG_REP4);
    int b = cgHook(c, @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:), CG_REP6);
    int x = cgHook(c, @selector(getBytes:bytesPerRow:fromRegion:mipmapLevel:), CG_GET4);
    int y = cgHook(c, @selector(getBytes:bytesPerRow:bytesPerImage:fromRegion:mipmapLevel:slice:), CG_GET6);
    if (a == 2 || b == 2 || x == 2 || y == 2) {
        atomic_fetch_add(&cgTexClasses, 1);
        gg_kepler_fprintf(stderr, "GG_CPUGUARD hooked texture=%s paths=%d%d%d%d\n", class_getName(c), a, b, x, y);
    }
}
static void cgWillInit(void *ctx, Class c) { (void)ctx; cgConsider(c); }

static _Atomic int cgState;   // 0 nimic, 1 în lucru, 2 armată, -1 oprită
GG_PUBLIC int gg_hao_cpuguard_install(void) {
    int expected = 0;
    if (!atomic_compare_exchange_strong(&cgState, &expected, 1)) return atomic_load(&cgState);
    if (getenv("GG_CPUGUARD_DISABLE")) { atomic_store(&cgState, -1); gg_kepler_fprintf(stderr, "GG_CPUGUARD disabled\n"); return -1; }
    _dyld_register_func_for_add_image(cgAddImage);
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    const char *known[] = { "MTLIGAccelTexture", "NVMTLTexture" };
    for (unsigned i = 0; i < sizeof known / sizeof *known; i++) cgConsider(objc_lookUpClass(known[i]));
    for (uint32_t i = 0, n = _dyld_image_count(); i < n; i++) {
        const char *img = _dyld_get_image_name(i);
        if (!img || strncmp(img, CG_EXT, sizeof CG_EXT - 1) != 0) continue;
        unsigned cn = 0; const char **names = objc_copyClassNamesForImage(img, &cn);
        for (unsigned j = 0; names && j < cn; j++) cgConsider(objc_lookUpClass(names[j]));
        free(names);
    }
    if (reg) reg(cgWillInit, NULL);
    atomic_store(&cgState, 2);
    gg_kepler_fprintf(stderr, "GG_CPUGUARD armed r1 lifecycle=%d drivers=%u segments=%u textures=%u\n", reg != NULL,
                      atomic_load(&cgImages), atomic_load(&cgRangeN), atomic_load(&cgTexClasses));
    return 2;
}
GG_PUBLIC int gg_hao_cpuguard_state(void) { return atomic_load(&cgState); }
GG_PUBLIC void gg_hao_cpuguard_stats(unsigned *up, unsigned *down, unsigned *bracket, unsigned *skipped, unsigned *failed, unsigned *classes) {
    if (up) *up = atomic_load(&cgUp);
    if (down) *down = atomic_load(&cgDown);
    if (bracket) *bracket = atomic_load(&cgBracket);
    if (skipped) *skipped = atomic_load(&cgEmpty);
    if (failed) *failed = atomic_load(&cgFail);
    if (classes) *classes = atomic_load(&cgTexClasses);
}
