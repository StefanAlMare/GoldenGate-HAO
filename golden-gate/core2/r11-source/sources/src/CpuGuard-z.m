// GG-C2 · CORE2 · K1z (15.12.2026, GG-C2-ISS-061): CPUGUARD r6 = CpuGuard-c2.m (r3-k1w, neschimbat) + MANAGED-SYNC
//   (r4 = K1k Shared, scos la C2N; r5 = K1l IOSGUARD, RESPINS; niciunul nu e în surse):
//   pe un GPU fără memorie unificată (hasUnifiedMemory = NO: GTX 780 Ti, orice NVIDIA/AMD discret), getBytes (4 și 6 argumente) pe o
//   textură cu MTLStorageModeManaged face întâi copia GPU → CPU (blit synchronizeTexture:slice:level:, sau synchronizeResource: pe
//   rădăcina unei vederi / pe bufferul unei texturi din buffer), pe coada gărzii, sincron, apoi apelul original.
// Dovedit (citirea R6, GG-C2-PROBA-213, 15.12 10:21): WeatherMaps desenează overlay-ul mini-hărții pe GPU (512x512, 33.267 px nenuli) →
//   MPS lanczos → blit în textura Managed 544x520 → getBytes pe CPU fără synchronizeResource: 0/282.880 px nenuli ⇒ CGImage gol ⇒
//   stratul lipsește. Codul presupune memorie unificată (Apple GPU; pe MacBook instantaneul e pe Intel HD4000 unificat). Semantica
//   Metal pe GPU discret: CPU-ul vede copia lui până la o sincronizare explicită (GG-C2-138: Managed direct = GOL, sync = CORECT).
//   Pe memorie unificată (HD4000, Apple) nu face nimic. Ruta Private (r1) și multisample (r2) neschimbate; contorul și timpul
//   sincronizărilor se jurnalizează la 1, 2, 4, 8 … (măsurat, fără prag). GG_CPUGUARD_MSYNC_DISABLE=1 o oprește (doar probe).
// GG-C2 · CORE2 · K1w (14.12.2026, GG-C2-ISS-093): copie a R6H/k1i/CpuGuard.m (CPUGUARD r3, K1i 4373b9e9, proba GG-C2-95 PASS pe GTX 780 Ti);
// în lista claselor deja încărcate rămâne doar NVMTLTexture (GK110), eticheta armării devine r3-k1w. Restul neschimbat (fără r4 Shared,
// încercarea K1k pentru harta mică, scoasă la C2N).
// GG-C2 K1i (CORE2, 11.12): CPUGUARD r3 = r2 + (a) versiunea scrierilor CPU pe măștile stencil MSAA (gg_cg_ms_version) și
//   (b) gg_cg_ms_stencil_sync: rescrie masca din umbra CPU în planul stencil al umbrei combinate DSGUARD (Depth32Float_Stencil8),
//   pe același command buffer, înaintea pass-ului aplicației. Motiv (GG-C2-94, GTX 780 Ti): tiparul Vremii (mască Stencil8 4× MSAA
//   scrisă din CPU + adâncime Depth32Float separată) iese greșit pe NVIDIA (131072/262144 pixeli), fiindcă DSGUARD mută pass-ul pe o
//   umbră combinată în care masca nu ajunge. Pe MacBook harta mică e desenată pe Intel (nativ, fără umbră), deci defectul apare doar
//   unde harta e pe NVIDIA (Core 2; orice NVIDIA). Calea pentru Stencil8 simplu (cgMsPipe cu Stencil8) rămâne identică.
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
// r2 (K1h, GG-VREME-R5, 11.12) — scrierile CPU în texturi MULTISAMPLE, scrise efectiv (masca radar a Vremii). Dovada (upstream
//   lythka/hao-patcher 76bab155/7ed67563, diag#0002; la noi: TEXGUARD face Private ținta 4× MSAA Stencil8 512×512 cerută Managed, iar
//   ruta r1 „Private → blit” nu e validă pentru o textură multisample: crash-ul dispărea, dar masca rămânea goală). Acum, pentru ORICE
//   textură cu sampleCount > 1 (orice proces armat, orice GPU fără memorie unificată):
//   - Stencil8: octeții aplicației intră într-o textură R8Uint temporară (o singură probă), apoi, pe coada gărzii, un singur render pass
//     cu ținta ca stencil (Load/Store, scissor = regiunea): un desen scrie 0 peste regiune, apoi câte un desen pentru fiecare bit
//     prezent în date scrie 0xFF prin masca de scriere 1<<bit, iar shaderul de fragment aruncă pixelii fără acel bit (HD4000 și
//     GT650M nu pot exporta stencil din shader). Cost: 1 + numărul de biți folosiți (masca 0/1 a Vremii: 2 desene). Sincron, ca
//     replaceRegion.
//   - formate de culoare (float/unorm/snorm, uint, sint): aceeași textură temporară în formatul țintei, copiată în toate probele de un
//     desen care citește texelul (un shader pe tip).
//   - adâncime și formatele combinate depth/stencil multisample: sărite, numărate și semnalate (fără date CPU definite pentru ele).
//   getBytes pe o textură multisample (invalid pentru driver) răspunde din copia CPU a ultimelor scrieri (umbra), altfel zero; o
//   randare ulterioară a aplicației în țintă nu apare în umbră (limită documentată, ca upstream).
//   GG_CPUGUARD_MS_DISABLE=1 oprește doar r2 (comutator de probă: revine ruta r1).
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
#include <time.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define CG_EXT "/System/Library/Extensions/"

static _Atomic unsigned cgUp, cgDown, cgBracket, cgEmpty, cgFail, cgTexClasses, cgLog;
static _Atomic unsigned cgMsUp, cgMsGet, cgMsSkip, cgMsFail, cgMsLog;   // r2
static int cgMsOff;
static int cgMsyncOff;                                            // r6
static _Atomic unsigned cgMsyncN, cgMsyncFail, cgMsyncSkip;
static _Atomic unsigned long long cgMsyncNs;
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


// ---- r2: scrieri CPU în texturi multisample, făcute de GPU
static NSUInteger cgKind(NSUInteger f) {   // 0 float/unorm/snorm, 1 uint, 2 sint, 3 stencil8, 9 nesuportat (adâncime, combinat, necunoscut)
    if (f == 253) return 3;
    if (f == 250 || f == 252 || f == 255 || f == 260 || f == 261) return 9;
    if (f == 13 || f == 23 || f == 33 || f == 53 || f == 63 || f == 73 || f == 91 || f == 103 || f == 113 || f == 123) return 1;
    if (f == 14 || f == 24 || f == 34 || f == 54 || f == 64 || f == 74 || f == 104 || f == 114 || f == 124) return 2;
    return cgBpp(f) ? 0 : 9;
}
static NSString *const cgMsSrc = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "struct V { float4 p [[position]]; };\n"
  "struct K { uint bit; uint ox; uint oy; uint pad; };\n"
  "vertex V gg_cg_vs(uint i [[vertex_id]]) { V o; float2 q = float2(float((i << 1) & 2u), float(i & 2u)); o.p = float4(q * 2.0f - 1.0f, 0.0f, 1.0f); return o; }\n"
  "fragment void gg_cg_zero(V in [[stage_in]]) { }\n"
  "fragment void gg_cg_bit(V in [[stage_in]], texture2d<uint, access::read> s [[texture(0)]], constant K &k [[buffer(0)]]) {\n"
  "  if ((s.read(uint2(in.p.xy) - uint2(k.ox, k.oy)).r & k.bit) == 0u) discard_fragment(); }\n"
  "fragment float4 gg_cg_cf(V in [[stage_in]], texture2d<float, access::read> s [[texture(0)]], constant K &k [[buffer(0)]]) { return s.read(uint2(in.p.xy) - uint2(k.ox, k.oy)); }\n"
  "fragment uint4 gg_cg_cu(V in [[stage_in]], texture2d<uint, access::read> s [[texture(0)]], constant K &k [[buffer(0)]]) { return s.read(uint2(in.p.xy) - uint2(k.ox, k.oy)); }\n"
  "fragment int4 gg_cg_ci(V in [[stage_in]], texture2d<int, access::read> s [[texture(0)]], constant K &k [[buffer(0)]]) { return s.read(uint2(in.p.xy) - uint2(k.ox, k.oy)); }\n";
static char cgMsDevKey, cgMsShadowKey, cgMsVerKey;
static pthread_mutex_t cgMsLock = PTHREAD_MUTEX_INITIALIZER;
// obiectele per dispozitiv (bibliotecă, pipeline-uri, stări de stencil), create la prima nevoie; nil la eșec (jurnalizat o dată)
static id cgMsObj(id<MTLDevice> dev, NSString *key, id (^make)(id<MTLLibrary>)) {
    pthread_mutex_lock(&cgMsLock);
    NSMutableDictionary *m = objc_getAssociatedObject(dev, &cgMsDevKey);
    if (!m) { m = [NSMutableDictionary dictionary]; objc_setAssociatedObject(dev, &cgMsDevKey, m, OBJC_ASSOCIATION_RETAIN); }
    id o = m[key];
    if (!o) {
        id<MTLLibrary> lib = m[@"lib"];
        if (!lib && !m[@"lib-failed"]) {
            NSError *e = nil; lib = [dev newLibraryWithSource:cgMsSrc options:nil error:&e];
            if (lib) { m[@"lib"] = lib; [lib release]; }
            else { m[@"lib-failed"] = @YES; gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_library_failed %s\n", e ? e.localizedDescription.UTF8String : "?"); }
        }
        o = lib ? make(lib) : nil;
        if (o) { m[key] = o; [o release]; } else if (lib) gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_object_failed %s\n", key.UTF8String);
    }
    pthread_mutex_unlock(&cgMsLock);
    return o;
}
static id<MTLRenderPipelineState> cgMsPipe(id<MTLDevice> dev, NSUInteger kind, NSUInteger fmt, NSUInteger samples, BOOL zero) {
    NSString *key = [NSString stringWithFormat:@"p-%lu-%lu-%lu-%d", (unsigned long)kind, (unsigned long)fmt, (unsigned long)samples, zero];
    return cgMsObj(dev, key, ^id(id<MTLLibrary> lib) {
        static NSString *const fr[4] = { @"gg_cg_cf", @"gg_cg_cu", @"gg_cg_ci", @"gg_cg_bit" };
        MTLRenderPipelineDescriptor *d = [MTLRenderPipelineDescriptor new];
        id<MTLFunction> v = [lib newFunctionWithName:@"gg_cg_vs"], f = [lib newFunctionWithName:zero ? @"gg_cg_zero" : fr[kind]];
        d.vertexFunction = v; d.fragmentFunction = f; d.rasterSampleCount = samples;
        if (kind == 3) { NSUInteger sf = (fmt == MTLPixelFormatDepth32Float_Stencil8 || fmt == MTLPixelFormatDepth24Unorm_Stencil8) ? fmt : MTLPixelFormatStencil8;
            d.stencilAttachmentPixelFormat = (MTLPixelFormat)sf; if (sf != MTLPixelFormatStencil8) d.depthAttachmentPixelFormat = (MTLPixelFormat)sf; }   // K1i: și combinat
        else d.colorAttachments[0].pixelFormat = (MTLPixelFormat)fmt;
        NSError *e = nil; id p = (v && f) ? [dev newRenderPipelineStateWithDescriptor:d error:&e] : nil;
        if (!p) gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_pipeline_failed fmt=%lu samples=%lu %s\n", (unsigned long)fmt, (unsigned long)samples, e ? e.localizedDescription.UTF8String : "");
        [v release]; [f release]; [d release];
        return p;
    });
}
static id<MTLDepthStencilState> cgMsStencil(id<MTLDevice> dev, int bit) {   // bit < 0: scrie 0 cu masca 0xFF; altfel scrie 0xFF cu masca 1<<bit
    return cgMsObj(dev, [NSString stringWithFormat:@"s%d", bit], ^id(id<MTLLibrary> lib) {
        (void)lib;
        MTLStencilDescriptor *sd = [MTLStencilDescriptor new];
        sd.stencilCompareFunction = MTLCompareFunctionAlways; sd.depthStencilPassOperation = MTLStencilOperationReplace;
        sd.stencilFailureOperation = MTLStencilOperationKeep; sd.depthFailureOperation = MTLStencilOperationKeep;
        sd.readMask = 0xFF; sd.writeMask = bit < 0 ? 0xFF : (uint32_t)(1u << bit);
        MTLDepthStencilDescriptor *d = [MTLDepthStencilDescriptor new];
        d.depthCompareFunction = MTLCompareFunctionAlways; d.depthWriteEnabled = NO; d.frontFaceStencil = sd; d.backFaceStencil = sd;
        id st = [dev newDepthStencilStateWithDescriptor:d];
        [d release]; [sd release];
        return st;
    });
}
// umbra CPU (pentru getBytes): w×h×bpp×felii, creată la prima scriere
static NSMutableData *cgMsShadow(id<MTLTexture> t, NSUInteger bpp, BOOL create) {
    pthread_mutex_lock(&cgMsLock);
    NSMutableData *d = objc_getAssociatedObject(t, &cgMsShadowKey);
    if (!d && create) {
        NSUInteger sl = t.textureType == MTLTextureType2DMultisampleArray ? t.arrayLength : 1;
        d = [NSMutableData dataWithLength:t.width * t.height * bpp * (sl ? sl : 1)];
        if (d) objc_setAssociatedObject(t, &cgMsShadowKey, d, OBJC_ASSOCIATION_RETAIN);
    }
    pthread_mutex_unlock(&cgMsLock);
    return d;
}
static void cgMsSay(const char *what, id<MTLTexture> t, MTLRegion r, NSUInteger extra) {
    if (atomic_fetch_add(&cgMsLog, 1) < 12)
        gg_kepler_fprintf(stderr, "GG_CPUGUARD %s class=%s fmt=%lu samples=%lu storage=%lu %lux%lu at %lu,%lu tex=%lux%lu draws=%lu\n", what, object_getClassName(t),
                          (unsigned long)t.pixelFormat, (unsigned long)t.sampleCount, (unsigned long)t.storageMode, (unsigned long)r.size.width,
                          (unsigned long)r.size.height, (unsigned long)r.origin.x, (unsigned long)r.origin.y, (unsigned long)t.width, (unsigned long)t.height, (unsigned long)extra);
}
// 1 = scris, 0 = eșuat, 2 = sărit (format nesuportat)
static int cgMsUpload(id<MTLTexture> t, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr) {
    NSUInteger fmt = t.pixelFormat, kind = cgKind(fmt), bpp = cgBpp(fmt), w = r.size.width, h = r.size.height;
    if (kind == 9 || !bpp || t.storageMode == MTLStorageModeMemoryless) { atomic_fetch_add(&cgMsSkip, 1); cgMsSay("ms_up_unsupported", t, r, 0); return 2; }
    if (!b || !w || !h) return 1;
    if (lv || r.origin.x + w > t.width || r.origin.y + h > t.height || bpr < w * bpp) { atomic_fetch_add(&cgMsFail, 1); cgMsSay("ms_up_bad_region", t, r, 0); return 0; }
    id<MTLDevice> dev = t.device;
    // umbra CPU
    NSMutableData *sh = cgMsShadow(t, bpp, YES);
    NSUInteger slices = t.textureType == MTLTextureType2DMultisampleArray ? t.arrayLength : 1;
    if (sh && sl < slices) {
        uint8_t *base = (uint8_t *)sh.mutableBytes + sl * t.width * t.height * bpp;
        for (NSUInteger y = 0; y < h; y++) memcpy(base + ((r.origin.y + y) * t.width + r.origin.x) * bpp, (const uint8_t *)b + y * bpr, w * bpp);
    }
    // textura temporară (o probă) cu datele regiunii
    MTLTextureDescriptor *sd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:(MTLPixelFormat)(kind == 3 ? MTLPixelFormatR8Uint : fmt) width:w height:h mipmapped:NO];
    sd.storageMode = MTLStorageModeManaged; sd.usage = MTLTextureUsageShaderRead;
    id<MTLTexture> st = [dev newTextureWithDescriptor:sd];
    if (!st) { atomic_fetch_add(&cgMsFail, 1); cgMsSay("ms_up_staging_failed", t, r, 0); return 0; }
    [st replaceRegion:MTLRegionMake2D(0, 0, w, h) mipmapLevel:0 withBytes:b bytesPerRow:bpr];
    unsigned bits = 0;
    if (kind == 3) for (NSUInteger y = 0; y < h; y++) { const uint8_t *row = (const uint8_t *)b + y * bpr; for (NSUInteger x = 0; x < w; x++) bits |= row[x]; }
    id<MTLRenderPipelineState> pz = kind == 3 ? cgMsPipe(dev, 3, fmt, t.sampleCount, YES) : nil, pb = cgMsPipe(dev, kind, fmt, t.sampleCount, NO);
    id<MTLCommandQueue> q = cgQueue(dev);
    BOOL ok = NO; NSUInteger draws = 0;
    if (q && pb && (kind != 3 || pz)) @autoreleasepool {
        MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
        if (kind == 3) {
            rp.stencilAttachment.texture = t; rp.stencilAttachment.slice = sl;
            rp.stencilAttachment.loadAction = MTLLoadActionLoad; rp.stencilAttachment.storeAction = MTLStoreActionStore;
        } else {
            rp.colorAttachments[0].texture = t; rp.colorAttachments[0].slice = sl;
            rp.colorAttachments[0].loadAction = MTLLoadActionLoad; rp.colorAttachments[0].storeAction = MTLStoreActionStore;
        }
        rp.renderTargetWidth = t.width; rp.renderTargetHeight = t.height;
        id<MTLCommandBuffer> cb = [q commandBuffer];
        id<MTLRenderCommandEncoder> e = [cb renderCommandEncoderWithDescriptor:rp];
        if (e) {
            MTLScissorRect sc = { r.origin.x, r.origin.y, w, h };
            [e setScissorRect:sc];
            [e setFragmentTexture:st atIndex:0];
            uint32_t k[4] = { 0, (uint32_t)r.origin.x, (uint32_t)r.origin.y, 0 };
            if (kind == 3) {
                [e setRenderPipelineState:pz]; [e setDepthStencilState:cgMsStencil(dev, -1)]; [e setStencilReferenceValue:0];
                [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; draws++;
                [e setRenderPipelineState:pb]; [e setStencilReferenceValue:0xFF];
                for (int i = 0; i < 8; i++) if (bits & (1u << i)) {
                    id<MTLDepthStencilState> ds = cgMsStencil(dev, i);
                    if (!ds) { draws = 0; break; }
                    k[0] = 1u << i; [e setFragmentBytes:k length:sizeof k atIndex:0]; [e setDepthStencilState:ds];
                    [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; draws++;
                }
            } else {
                [e setRenderPipelineState:pb]; [e setFragmentBytes:k length:sizeof k atIndex:0];
                [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; draws++;
            }
            [e endEncoding];
            [cb commit]; [cb waitUntilCompleted];
            ok = draws && cb.status == MTLCommandBufferStatusCompleted;
        }
    }
    [st release];
    if (!ok) { atomic_fetch_add(&cgMsFail, 1); cgMsSay("ms_up_failed", t, r, draws); return 0; }
    if (kind == 3) { pthread_mutex_lock(&cgMsLock); NSNumber *v = objc_getAssociatedObject(t, &cgMsVerKey);   // K1i: versiunea scrierilor CPU
        objc_setAssociatedObject(t, &cgMsVerKey, @(v.unsignedLongValue + 1), OBJC_ASSOCIATION_RETAIN); pthread_mutex_unlock(&cgMsLock); }
    if (atomic_fetch_add(&cgMsUp, 1) < 4) cgMsSay(kind == 3 ? "ms_up_stencil" : "ms_up_color", t, r, draws);
    return 1;
}
// ---- K1i: sincronizarea măștii scrise din CPU în umbra combinată DSGUARD
static _Atomic unsigned cgSync, cgSyncFail, cgSyncLog;
static char cgSyncKey;
__attribute__((visibility("hidden"))) unsigned long gg_cg_ms_version(id t) {
    if (!t) return 0;
    pthread_mutex_lock(&cgMsLock); NSNumber *v = objc_getAssociatedObject(t, &cgMsVerKey); pthread_mutex_unlock(&cgMsLock);
    return v.unsignedLongValue;
}
// cb = command buffer-ul aplicației (niciun encoder activ: suntem înaintea pass-ului ei); src = masca originală (Stencil8 MSAA),
// dst = umbra combinată (aceleași dimensiuni/eșantioane). 1 = sincronizat, 0 = nimic de făcut, -1 = eșec (pass-ul aplicației continuă).
__attribute__((visibility("hidden"))) int gg_cg_ms_stencil_sync(id cb, id<MTLTexture> src, id<MTLTexture> dst, NSUInteger slice) {
    if (cgMsOff || !cb || !src || !dst || src.pixelFormat != MTLPixelFormatStencil8) return 0;
    unsigned long ver = gg_cg_ms_version(src);
    if (!ver) return 0;
    @synchronized(dst) {
        NSMutableDictionary *m = objc_getAssociatedObject(dst, &cgSyncKey);
        NSValue *k = [NSValue valueWithPointer:(const void *)src]; NSNumber *kv = m[@(slice)];
        if (m && [m[@"src"] isEqual:k] && kv.unsignedLongValue == ver) return 0;
        NSUInteger w = src.width, h = src.height, slices = src.textureType == MTLTextureType2DMultisampleArray ? src.arrayLength : 1;
        NSMutableData *sh = cgMsShadow(src, 1, NO);
        if (!sh || slice >= slices || dst.width != w || dst.height != h || dst.sampleCount != src.sampleCount) { atomic_fetch_add(&cgSyncFail, 1); return -1; }
        const uint8_t *b = (const uint8_t *)sh.bytes + slice * w * h;
        unsigned bits = 0; for (NSUInteger i = 0; i < w * h; i++) bits |= b[i];
        id<MTLDevice> dev = dst.device;
        MTLTextureDescriptor *sd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR8Uint width:w height:h mipmapped:NO];
        sd.storageMode = MTLStorageModeManaged; sd.usage = MTLTextureUsageShaderRead;
        id<MTLTexture> st = [dev newTextureWithDescriptor:sd];
        id<MTLRenderPipelineState> pb = cgMsPipe(dev, 3, dst.pixelFormat, dst.sampleCount, NO);
        if (!st || !pb) { [st release]; atomic_fetch_add(&cgSyncFail, 1); gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_sync_failed staging=%d pipe=%d\n", st != nil, pb != nil); return -1; }
        [st replaceRegion:MTLRegionMake2D(0, 0, w, h) mipmapLevel:0 withBytes:b bytesPerRow:w];
        NSUInteger draws = 0;
        @autoreleasepool {
            MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
            rp.depthAttachment.texture = dst; rp.depthAttachment.slice = slice;
            rp.depthAttachment.loadAction = MTLLoadActionLoad; rp.depthAttachment.storeAction = MTLStoreActionStore;   // adâncimea umbrei păstrată
            rp.stencilAttachment.texture = dst; rp.stencilAttachment.slice = slice;
            rp.stencilAttachment.loadAction = MTLLoadActionClear; rp.stencilAttachment.clearStencil = 0; rp.stencilAttachment.storeAction = MTLStoreActionStore;
            rp.renderTargetWidth = w; rp.renderTargetHeight = h;
            id<MTLRenderCommandEncoder> e = [(id<MTLCommandBuffer>)cb renderCommandEncoderWithDescriptor:rp];
            if (e) {
                [e setRenderPipelineState:pb]; [e setFragmentTexture:st atIndex:0]; [e setStencilReferenceValue:0xFF];
                uint32_t kk[4] = { 0, 0, 0, 0 };
                for (int i = 0; i < 8; i++) if (bits & (1u << i)) {
                    id<MTLDepthStencilState> ds = cgMsStencil(dev, i); if (!ds) { draws = 0; break; }
                    kk[0] = 1u << i; [e setFragmentBytes:kk length:sizeof kk atIndex:0]; [e setDepthStencilState:ds];
                    [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; draws++;
                }
                [e endEncoding];
            }
            if (!e || (bits && !draws)) { [st release]; atomic_fetch_add(&cgSyncFail, 1); gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_sync_failed encoder=%d draws=%lu\n", e != nil, (unsigned long)draws); return -1; }
        }
        [(id<MTLCommandBuffer>)cb addCompletedHandler:^(id<MTLCommandBuffer> c) { (void)c; [st release]; }];
        if (!m) { m = [NSMutableDictionary new]; objc_setAssociatedObject(dst, &cgSyncKey, m, OBJC_ASSOCIATION_RETAIN); [m release]; }
        if (![m[@"src"] isEqual:k]) [m removeAllObjects];
        m[@"src"] = k; m[@(slice)] = @(ver);
        if (atomic_fetch_add(&cgSyncLog, 1) < 6)
            gg_kepler_fprintf(stderr, "GG_CPUGUARD ms_sync_stencil src=%lu dst=%lu samples=%lu %lux%lu slice=%lu version=%lu draws=%lu\n", (unsigned long)src.pixelFormat,
                              (unsigned long)dst.pixelFormat, (unsigned long)dst.sampleCount, (unsigned long)w, (unsigned long)h, (unsigned long)slice, ver, (unsigned long)draws);
        atomic_fetch_add(&cgSync, 1);
        return 1;
    }
}
GG_PUBLIC void gg_hao_k1i_sync_stats(unsigned *synced, unsigned *failed) { if (synced) *synced = atomic_load(&cgSync); if (failed) *failed = atomic_load(&cgSyncFail); }
static void cgMsDownload(id<MTLTexture> t, MTLRegion r, NSUInteger lv, NSUInteger sl, void *b, NSUInteger bpr) {
    NSUInteger bpp = cgBpp(t.pixelFormat), w = r.size.width, h = r.size.height;
    if (!b || !bpp || lv || r.origin.x + w > t.width || r.origin.y + h > t.height || bpr < w * bpp) { atomic_fetch_add(&cgMsSkip, 1); cgMsSay("ms_get_unsupported", t, r, 0); return; }
    NSMutableData *sh = cgMsShadow(t, bpp, NO);
    NSUInteger slices = t.textureType == MTLTextureType2DMultisampleArray ? t.arrayLength : 1;
    const uint8_t *base = sh && sl < slices ? (const uint8_t *)sh.bytes + sl * t.width * t.height * bpp : NULL;
    for (NSUInteger y = 0; y < h; y++) {
        if (base) memcpy((uint8_t *)b + y * bpr, base + ((r.origin.y + y) * t.width + r.origin.x) * bpp, w * bpp);
        else memset((uint8_t *)b + y * bpr, 0, w * bpp);
    }
    if (atomic_fetch_add(&cgMsGet, 1) < 2) cgMsSay(base ? "ms_get_shadow" : "ms_get_zero", t, r, 0);
}
static BOOL cgMs(id t) { return !cgMsOff && [(id<MTLTexture>)t sampleCount] > 1; }

// ---- r6 MANAGED-SYNC: copia GPU → CPU a unei texturi Managed înaintea citirii CPU, doar pe GPU fără memorie unificată
static BOOL cgUnified(id<MTLDevice> d) { return [(id)d respondsToSelector:@selector(hasUnifiedMemory)] && d.hasUnifiedMemory; }
static void cgMsync(id<MTLTexture> t, NSUInteger sl, NSUInteger lv) {
    if (cgMsyncOff || t.storageMode != MTLStorageModeManaged) return;
    id<MTLDevice> d = t.device;
    if (!d || cgUnified(d)) return;
    id<MTLTexture> root = t; BOOL whole = NO;
    while (root.parentTexture) { root = root.parentTexture; whole = YES; }            // vedere: rădăcina, întreagă
    id<MTLResource> res = root;
    if (root.buffer) {                                                                 // textură din buffer: bufferul
        id<MTLBuffer> b = root.buffer;
        if (b.storageMode != MTLStorageModeManaged) { atomic_fetch_add(&cgMsyncSkip, 1); return; }   // Shared (ex. BUFCOH): coerent
        res = b; whole = YES;
    } else if (root.storageMode != MTLStorageModeManaged) { atomic_fetch_add(&cgMsyncSkip, 1); return; }
    id<MTLCommandQueue> q = cgQueue(d);
    BOOL ok = NO;
    uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    if (q) @autoreleasepool {
        id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
        if (cb && e) {
            if (whole) [e synchronizeResource:res]; else [e synchronizeTexture:root slice:sl level:lv];
            [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
            ok = cb.status == MTLCommandBufferStatusCompleted;
        }
    }
    uint64_t dt = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0;
    if (!ok) {
        if (atomic_fetch_add(&cgMsyncFail, 1) < 4)
            gg_kepler_fprintf(stderr, "GG_CPUGUARD managed_sync_failed class=%s fmt=%lu %lux%lu queue=%d\n", object_getClassName(t),
                              (unsigned long)t.pixelFormat, (unsigned long)t.width, (unsigned long)t.height, q != nil);
        return;
    }
    unsigned n = atomic_fetch_add(&cgMsyncN, 1) + 1;
    unsigned long long tot = atomic_fetch_add(&cgMsyncNs, (unsigned long long)dt) + dt;
    if ((n & (n - 1)) == 0)
        gg_kepler_fprintf(stderr, "GG_CPUGUARD managed_sync n=%u us_mean=%llu us_last=%llu class=%s fmt=%lu %lux%lu sl=%lu lv=%lu %s\n", n,
                          tot / n / 1000, (unsigned long long)dt / 1000, object_getClassName(t), (unsigned long)t.pixelFormat,
                          (unsigned long)t.width, (unsigned long)t.height, (unsigned long)sl, (unsigned long)lv, whole ? "resursa" : "felia");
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
    if (cgMs(s)) { cgInside++; @autoreleasepool { cgMsUpload(s, r, lv, 0, b, bpr); } cgInside--; return; }   // r2
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, YES, &rs);
    if (route == 0) { cgInside++; f(s, sel, r, lv, b, bpr); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgUpload(s, r, lv, 0, b, bpr, 0); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgUp, 1) < 4) cgSay("staged_up", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_up_failed", s, r.size, lv, bpr); } }
}
static void cgRep6At(unsigned ix, id s, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
    Rep6 f = (Rep6)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, r, lv, sl, b, bpr, bpi); return; }
    if (cgMs(s)) { cgInside++; @autoreleasepool { cgMsUpload(s, r, lv, sl, b, bpr); } cgInside--; return; }   // r2
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, YES, &rs);
    if (route == 0) { cgInside++; f(s, sel, r, lv, sl, b, bpr, bpi); cgInside--; cgRestore(s, rs); return; }
    if (route == 1) { cgInside++; BOOL ok = cgUpload(s, r, lv, sl, b, bpr, bpi); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgUp, 1) < 4) cgSay("staged_up", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_up_failed", s, r.size, lv, bpr); } }
}
static void cgGet4At(unsigned ix, id s, void *b, NSUInteger bpr, MTLRegion r, NSUInteger lv) {
    Get4 f = (Get4)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, b, bpr, r, lv); return; }
    if (cgMs(s)) { cgInside++; @autoreleasepool { cgMsDownload(s, r, lv, 0, b, bpr); } cgInside--; return; }   // r2
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, NO, &rs);
    if (route == 0) { cgInside++; @autoreleasepool { cgMsync(s, 0, lv); } f(s, sel, b, bpr, r, lv); cgInside--; cgRestore(s, rs); return; }   // r6
    if (route == 1) { cgInside++; BOOL ok = cgDownload(s, r, lv, 0, b, bpr, 0); cgInside--;
        if (ok) { if (atomic_fetch_add(&cgDown, 1) < 4) cgSay("staged_down", s, r.size, lv, bpr); } else { atomic_fetch_add(&cgFail, 1); cgSay("staged_down_failed", s, r.size, lv, bpr); } }
}
static void cgGet6At(unsigned ix, id s, void *b, NSUInteger bpr, NSUInteger bpi, MTLRegion r, NSUInteger lv, NSUInteger sl) {
    Get6 f = (Get6)cgOrigAt(ix); if (!f) return;
    SEL sel = cgHooks[ix].sel;
    if (cgInside) { f(s, sel, b, bpr, bpi, r, lv, sl); return; }
    if (cgMs(s)) { cgInside++; @autoreleasepool { cgMsDownload(s, r, lv, sl, b, bpr); } cgInside--; return; }   // r2
    MTLPurgeableState rs; int route = cgDecide(s, r, lv, bpr, NO, &rs);
    if (route == 0) { cgInside++; @autoreleasepool { cgMsync(s, sl, lv); } f(s, sel, b, bpr, bpi, r, lv, sl); cgInside--; cgRestore(s, rs); return; }   // r6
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
    { const char *v = getenv("GG_CPUGUARD_MS_DISABLE"); cgMsOff = v && v[0] == '1' && v[1] == 0; }   // r2: doar probe
    { const char *v = getenv("GG_CPUGUARD_MSYNC_DISABLE"); cgMsyncOff = v && v[0] == '1' && v[1] == 0; }   // r6: doar probe
    _dyld_register_func_for_add_image(cgAddImage);
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    const char *known[] = { "NVMTLTexture" };   // K1w: doar NVIDIA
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
    gg_kepler_fprintf(stderr, "GG_CPUGUARD armed r6-k1z lifecycle=%d drivers=%u segments=%u textures=%u multisample=%s managed_sync=%s\n", reg != NULL,
                      atomic_load(&cgImages), atomic_load(&cgRangeN), atomic_load(&cgTexClasses), cgMsOff ? "off" : "gpu", cgMsyncOff ? "off" : "on");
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
GG_PUBLIC void gg_hao_cpuguard_ms_stats(unsigned *up, unsigned *get, unsigned *skipped, unsigned *failed) {   // r2
    if (up) *up = atomic_load(&cgMsUp);
    if (get) *get = atomic_load(&cgMsGet);
    if (skipped) *skipped = atomic_load(&cgMsSkip);
    if (failed) *failed = atomic_load(&cgMsFail);
}
