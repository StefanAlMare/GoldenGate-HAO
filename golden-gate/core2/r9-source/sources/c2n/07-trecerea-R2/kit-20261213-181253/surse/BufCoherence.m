// GG-R4 BUFCOH r1 (calificat privat: P11 PASS varianta B, P12 PASS modulul exact; prag 256 KiB) — coerența bufferelor MANAGED pe GPU-urile Mac fără memorie
// unificată (GT650M; orice driver Metal din /System/Library/Extensions cu hasUnifiedMemory == NO). GG-ISS-035 (canonic GG-ISSUE-17):
// pâlpâirea zonelor transparente și a contururilor albe când NVIDIA desenează ecranul.
//
// Dovedit (GG-NVFLICKER-P10, 07.12 23:02, MacBookPro9,1): pe GT650M, synchronizeResource: pe un buffer MANAGED copiază înapoi TOT
//   bufferul; scrierile CPU făcute între timp în alte felii ale aceluiași buffer sunt suprascrise (1984/2000 operații) și GPU le vede
//   vechi (1864/2000). Identic cu GG_KEPLER_DISABLE=1. Pe HD4000 (memorie unificată) și cu buffer SHARED pe GT650M: corect, mai rapid.
// Dezasamblarea QuartzCore (P6b + selectorii P8): CA::OGL::MetalBufferPool::create_external_buffer servește calculate_average_luma
//   (synchronizeResource: pe tot bufferul extern, în fiecare cadru în care o sticlă urmărește luminozitatea), stroke_lines / stroke_arcs
//   (memcpy CPU al contururilor; didModifyRange: abia la retire_metal_buffer) și compute_surface_apl_dimming_factor. macOS 27 presupune
//   memorie unificată (Apple silicon), unde sincronizarea nu face nimic; pe placa discretă ea strică datele contururilor.
//   QuartzCore folosește newBufferWithBytesNoCopy:…options:0x10 (Managed) doar în copy_image_to_texture, unde citește înapoi
//   buffer.storageMode și îl pune în descriptorul texturii liniare; acel buffer nu e sincronizat niciodată.
//
// Ce face (sistemic: toate procesele în care e instalat, toate drumurile de cod; fără fișiere Apple modificate, fără protecții relaxate):
//   1. Dispozitiv (clase din drivere), DOAR dacă hasUnifiedMemory == NO și apelul nu vine din imaginea unui driver:
//      newBufferWithLength:options:, newBufferWithBytes:length:options:, newBufferWithBytesNoCopy:length:options:deallocator:
//      cu MTLStorageModeManaged și lungime ≤ BC_CAP → aceeași cerere cu MTLStorageModeShared (cache mode, hazard tracking neschimbate).
//      Bufferul primește marcajul „convertit” (obiect asociat, fără retain). Heap-urile nu sunt atinse.
//      Adică exact semantica pe care o are MANAGED pe memoria unificată: o singură copie, vizibilă imediat ambelor părți.
//   2. Buffer (clase din drivere): didModifyRange: pe un buffer CONVERTIT → no-op. newTextureWithDescriptor:offset:bytesPerRow: și
//      newLinearTextureWithDescriptor:offset:bytesPerRow:bytesPerImage: pe un buffer CONVERTIT cu descriptor Managed → o COPIE a
//      descriptorului cu Shared (descriptorul apelantului rămâne neatins); textura primește și ea marcajul.
//   3. Blit encoder (clase din drivere): synchronizeResource: / synchronizeTexture:slice:level: pe o resursă CONVERTITĂ → no-op.
//   Intel, Apple și orice dispozitiv cu memorie unificată: neatinse. Resursele Shared create ca Shared: neatinse.
// Instalare: gg_bufcoh_install(), sincron, o dată pe proces (WindowServer: din drumul constructorului ws_display_guard.c, după
//   match_main; procesele HAO: din gg_hao_kepler_arm, K1f). Dacă modulul e legat în două imagini, a doua deleagă primei (simbolul
//   exportat). Fără fire, fără dispatch, fără notificare dyld add-image (clasele se recunosc după class_getImageName, la inițializare).
// GG_BUFCOH_DISABLE=1 îl oprește (doar pentru probe A/B). Compilat FĂRĂ ARC (familia „new” întoarce +1, exact ca driverul).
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

#define GG_PUBLIC __attribute__((visibility("default")))
#ifndef BC_LOGF
#define BC_LOGF(...) fprintf(stderr, __VA_ARGS__)            // K1f: definit ca gg_kepler_fprintf(stderr, ...) la construire
#endif
#define BC_EXT "/System/Library/Extensions/"
#ifndef BC_CAP
#define BC_CAP ((NSUInteger)256 * 1024)   // prag: 256 KiB, decizia lui proprietar 07.12.2026 23:36 (P12: 256 KiB +15%, 1 MiB ~2x timp GPU în cazul extrem; QuartzCore folosește ≤256 KiB); 0 = fără prag
#endif

static _Atomic unsigned bcConv, bcConvTex, bcSkipMod, bcSkipSync, bcDevClasses, bcBufClasses, bcBlitClasses, bcLog;
static char bcMarkKey;                                       // cheia obiectului asociat „convertit”

// ---- imaginile driverelor: recunoscute după numele imaginii clasei; intervalele lor (pentru „apelul vine din driver”) se calculează
//      la prima clasă a fiecărei imagini, în afara oricărei notificări dyld
typedef struct { uintptr_t lo, hi; } BCRange;
static BCRange bcRanges[96];
static const char *bcImgs[16];
static _Atomic unsigned bcRangeN, bcImgN;
static pthread_mutex_t bcLock = PTHREAD_MUTEX_INITIALIZER;
static BOOL bcDriverImage(const char *img) { return img && strncmp(img, BC_EXT, sizeof BC_EXT - 1) == 0; }
static void bcAddRangesLocked(const char *img) {
    unsigned n = atomic_load(&bcImgN);
    for (unsigned i = 0; i < n; i++) if (bcImgs[i] == img || !strcmp(bcImgs[i], img)) return;
    if (n >= sizeof bcImgs / sizeof *bcImgs) return;
    bcImgs[n] = img; atomic_store(&bcImgN, n + 1);
    for (uint32_t i = 0, c = _dyld_image_count(); i < c; i++) {
        const char *nm = _dyld_get_image_name(i);
        if (!nm || strcmp(nm, img)) continue;
        const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(i);
        intptr_t slide = _dyld_get_image_vmaddr_slide(i);
        if (!h || h->magic != MH_MAGIC_64) return;
        const struct load_command *lc = (const struct load_command *)(h + 1);
        for (uint32_t k = 0; k < h->ncmds; k++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize)) {
            if (lc->cmd != LC_SEGMENT_64) continue;
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (!strcmp(sg->segname, "__PAGEZERO") || !strcmp(sg->segname, "__LINKEDIT") || !sg->vmsize) continue;
            unsigned r = atomic_load(&bcRangeN);
            if (r >= sizeof bcRanges / sizeof *bcRanges) return;
            bcRanges[r].lo = (uintptr_t)(sg->vmaddr + slide); bcRanges[r].hi = bcRanges[r].lo + (uintptr_t)sg->vmsize;
            atomic_store(&bcRangeN, r + 1);
        }
        return;
    }
}
// Notă P12: sub HAO adresele de întoarcere nu aparțin imaginilor văzute de dyld (dladdr → „?”), deci excluderea de mai jos nu se
// declanșează acolo; P12 arată că driverul tolerează conversia (heap-urile rămân oricum neatinse). Păstrată pentru procesele native.
static BOOL bcFromDriver(const void *p) {
    uintptr_t a = (uintptr_t)p; unsigned n = atomic_load(&bcRangeN);
    for (unsigned i = 0; i < n; i++) if (a >= bcRanges[i].lo && a < bcRanges[i].hi) return YES;
    return NO;
}

// ---- marcajul „convertit”
static void bcMark(id o) { if (o) objc_setAssociatedObject(o, &bcMarkKey, (id)(void *)&bcMarkKey, OBJC_ASSOCIATION_ASSIGN); }   // santinelă, fără CoreFoundation
static BOOL bcMarked(id o) { return o && objc_getAssociatedObject(o, &bcMarkKey) != nil; }
static BOOL bcDiscrete(id dev) {
    return dev && [dev respondsToSelector:@selector(hasUnifiedMemory)] && ![(id<MTLDevice>)dev hasUnifiedMemory];
}
static BOOL bcWants(id dev, NSUInteger len, MTLResourceOptions o, const void *caller) {
    return (o & MTLResourceStorageModeMask) == MTLResourceStorageModeManaged && (BC_CAP == 0 || len <= BC_CAP) && !bcFromDriver(caller) && bcDiscrete(dev);
}
static MTLResourceOptions bcShared(MTLResourceOptions o) { return (o & ~MTLResourceStorageModeMask) | MTLResourceStorageModeShared; }
// primele câteva evenimente: ce clasă, ce mărime și cine a cerut (imaginea apelantului; dladdr e permis aici, nu e notificarea dyld)
static void bcSay(const char *what, id obj, unsigned long a, const void *caller) {
    if (atomic_fetch_add(&bcLog, 1) >= 12) return;
    Dl_info di = {0}; const char *img = "?";
    if (caller && dladdr(caller, &di) && di.dli_fname) { img = strrchr(di.dli_fname, '/'); img = img ? img + 1 : di.dli_fname; }
    BC_LOGF("GG_BUFCOH %s class=%s arg=%lu caller=%s\n", what, obj ? object_getClassName(obj) : "-", a, img);
}

// ---- tabela cârligelor (modelul TexGuard.m: un IMP propriu pe intrare, fără buclă la [super ...], înlănțuire cu IMP-ul curent)
typedef struct { Class cls; SEL sel; IMP imp; IMP repl; } BCHook;
static BCHook bcHooks[64];
static _Atomic unsigned bcHookN;
static IMP bcOrigAt(unsigned ix) { return ix < atomic_load(&bcHookN) ? bcHooks[ix].imp : NULL; }

typedef id (*BCNewLen)(id, SEL, NSUInteger, MTLResourceOptions);
typedef id (*BCNewBytes)(id, SEL, const void *, NSUInteger, MTLResourceOptions);
typedef id (*BCNewNoCopy)(id, SEL, void *, NSUInteger, MTLResourceOptions, void (^)(void *, NSUInteger));
typedef void (*BCDidMod)(id, SEL, NSRange);
typedef id (*BCBufTex)(id, SEL, MTLTextureDescriptor *, NSUInteger, NSUInteger);
typedef id (*BCBufLinTex)(id, SEL, MTLTextureDescriptor *, NSUInteger, NSUInteger, NSUInteger);
typedef void (*BCSync)(id, SEL, id);
typedef void (*BCSyncTex)(id, SEL, id, NSUInteger, NSUInteger);
enum { K_LEN, K_BYTES, K_NOCOPY, K_DIDMOD, K_BUFTEX, K_BUFLINTEX, K_SYNC, K_SYNCTEX };

static MTLTextureDescriptor *bcTexDesc(id buf, MTLTextureDescriptor *d) {   // copie Shared doar pentru buffer convertit + descriptor Managed
    if (!d || d.storageMode != MTLStorageModeManaged || !bcMarked(buf)) return nil;
    MTLTextureDescriptor *c = [d copy]; c.storageMode = MTLStorageModeShared; return c;
}
static IMP bcMake(int kind, unsigned ix) {
    switch (kind) {
    case K_LEN: return imp_implementationWithBlock((id)^id(id s, NSUInteger len, MTLResourceOptions o) {
        BCNewLen f = (BCNewLen)bcOrigAt(ix); if (!f) return nil;
        if (!bcWants(s, len, o, __builtin_return_address(0))) return f(s, bcHooks[ix].sel, len, o);
        id b = f(s, bcHooks[ix].sel, len, bcShared(o)); bcMark(b); atomic_fetch_add(&bcConv, 1); bcSay("shared", b, len, __builtin_return_address(0)); return b; });
    case K_BYTES: return imp_implementationWithBlock((id)^id(id s, const void *p, NSUInteger len, MTLResourceOptions o) {
        BCNewBytes f = (BCNewBytes)bcOrigAt(ix); if (!f) return nil;
        if (!bcWants(s, len, o, __builtin_return_address(0))) return f(s, bcHooks[ix].sel, p, len, o);
        id b = f(s, bcHooks[ix].sel, p, len, bcShared(o)); bcMark(b); atomic_fetch_add(&bcConv, 1); bcSay("shared_bytes", b, len, __builtin_return_address(0)); return b; });
    case K_NOCOPY: return imp_implementationWithBlock((id)^id(id s, void *p, NSUInteger len, MTLResourceOptions o, void (^d)(void *, NSUInteger)) {
        BCNewNoCopy f = (BCNewNoCopy)bcOrigAt(ix); if (!f) return nil;
        if (!bcWants(s, len, o, __builtin_return_address(0))) return f(s, bcHooks[ix].sel, p, len, o, d);
        id b = f(s, bcHooks[ix].sel, p, len, bcShared(o), d); bcMark(b); atomic_fetch_add(&bcConv, 1); bcSay("shared_nocopy", b, len, __builtin_return_address(0)); return b; });
    case K_DIDMOD: return imp_implementationWithBlock((id)^void(id s, NSRange r) {
        BCDidMod f = (BCDidMod)bcOrigAt(ix); if (!f) return;
        if (bcMarked(s)) { if (atomic_fetch_add(&bcSkipMod, 1) == 0) bcSay("skip_didModifyRange", s, (unsigned long)r.length, __builtin_return_address(0)); return; }
        f(s, bcHooks[ix].sel, r); });
    case K_BUFTEX: return imp_implementationWithBlock((id)^id(id s, MTLTextureDescriptor *d, NSUInteger off, NSUInteger bpr) {
        BCBufTex f = (BCBufTex)bcOrigAt(ix); if (!f) return nil;
        MTLTextureDescriptor *c = bcTexDesc(s, d); if (!c) return f(s, bcHooks[ix].sel, d, off, bpr);
        id t = f(s, bcHooks[ix].sel, c, off, bpr); [c release]; bcMark(t); atomic_fetch_add(&bcConvTex, 1); bcSay(t ? "buffer_texture_shared" : "buffer_texture_FAILED", s, off, __builtin_return_address(0)); return t; });
    case K_BUFLINTEX: return imp_implementationWithBlock((id)^id(id s, MTLTextureDescriptor *d, NSUInteger off, NSUInteger bpr, NSUInteger bpi) {
        BCBufLinTex f = (BCBufLinTex)bcOrigAt(ix); if (!f) return nil;
        MTLTextureDescriptor *c = bcTexDesc(s, d); if (!c) return f(s, bcHooks[ix].sel, d, off, bpr, bpi);
        id t = f(s, bcHooks[ix].sel, c, off, bpr, bpi); [c release]; bcMark(t); atomic_fetch_add(&bcConvTex, 1); bcSay(t ? "linear_texture_shared" : "linear_texture_FAILED", s, off, __builtin_return_address(0)); return t; });
    case K_SYNC: return imp_implementationWithBlock((id)^void(id s, id res) {
        BCSync f = (BCSync)bcOrigAt(ix); if (!f) return;
        if (bcMarked(res)) { if (atomic_fetch_add(&bcSkipSync, 1) == 0) bcSay("skip_synchronizeResource", s, 0, __builtin_return_address(0)); return; }
        f(s, bcHooks[ix].sel, res); });
    default: return imp_implementationWithBlock((id)^void(id s, id tex, NSUInteger slice, NSUInteger level) {
        BCSyncTex f = (BCSyncTex)bcOrigAt(ix); if (!f) return;
        if (bcMarked(tex)) { if (atomic_fetch_add(&bcSkipSync, 1) == 0) bcSay("skip_synchronizeTexture", s, 0, __builtin_return_address(0)); return; }
        f(s, bcHooks[ix].sel, tex, slice, level); });
    }
}
// 0 = imposibil, 1 = deja tratat (sau moștenit de la o clasă tratată), 2 = agățat acum. Apelat sub bcLock.
static int bcHookLocked(Class k, SEL sel, int kind) {
    Method m = class_getInstanceMethod(k, sel);
    if (!m) return 0;
    unsigned n = atomic_load(&bcHookN);
    IMP cur = method_getImplementation(m);
    for (unsigned i = 0; i < n; i++) if ((bcHooks[i].cls == k && bcHooks[i].sel == sel) || bcHooks[i].repl == cur) return 1;
    if (n >= sizeof bcHooks / sizeof *bcHooks) return 0;
    IMP repl = bcMake(kind, n);
    if (!repl) return 0;
    bcHooks[n].cls = k; bcHooks[n].sel = sel; bcHooks[n].imp = cur; bcHooks[n].repl = repl;
    atomic_store(&bcHookN, n + 1);                           // intrarea e completă înainte ca IMP-ul nou să poată fi chemat
    Class sup = class_getSuperclass(k);
    if (!(sup && class_getInstanceMethod(sup, sel) == m)) { method_setImplementation(m, repl); return 2; }
    return class_addMethod(k, sel, repl, method_getTypeEncoding(m)) ? 2 : 0;
}
static BOOL bcConforms(Class c, Protocol *p) {
    for (Class k = c; k; k = class_getSuperclass(k)) if (class_conformsToProtocol(k, p)) return YES;
    return NO;
}
static void bcConsider(Class c) {
    if (!c || class_isMetaClass(c)) return;
    const char *img = class_getImageName(c);                 // clasă creată la rulare (ex. NVMTLBlitCommandEncoder_KEPLER_A): imaginea
    for (Class k = class_getSuperclass(c); !img && k; k = class_getSuperclass(k)) img = class_getImageName(k);   // primei baze cu imagine
    if (!bcDriverImage(img)) return;
    pthread_mutex_lock(&bcLock);
    bcAddRangesLocked(img);
    if (bcConforms(c, @protocol(MTLDevice))) {
        int a = bcHookLocked(c, @selector(newBufferWithLength:options:), K_LEN);
        int b = bcHookLocked(c, @selector(newBufferWithBytes:length:options:), K_BYTES);
        int d = bcHookLocked(c, @selector(newBufferWithBytesNoCopy:length:options:deallocator:), K_NOCOPY);
        if (a == 2 || b == 2 || d == 2) { atomic_fetch_add(&bcDevClasses, 1); BC_LOGF("GG_BUFCOH hooked device=%s\n", class_getName(c)); }
    } else if (bcConforms(c, @protocol(MTLBuffer))) {
        int a = bcHookLocked(c, @selector(didModifyRange:), K_DIDMOD);
        bcHookLocked(c, @selector(newTextureWithDescriptor:offset:bytesPerRow:), K_BUFTEX);
        bcHookLocked(c, sel_registerName("newLinearTextureWithDescriptor:offset:bytesPerRow:bytesPerImage:"), K_BUFLINTEX);
        if (a == 2) { atomic_fetch_add(&bcBufClasses, 1); BC_LOGF("GG_BUFCOH guarded buffer=%s\n", class_getName(c)); }
    } else if (bcConforms(c, @protocol(MTLBlitCommandEncoder))) {
        int a = bcHookLocked(c, @selector(synchronizeResource:), K_SYNC);
        bcHookLocked(c, @selector(synchronizeTexture:slice:level:), K_SYNCTEX);
        if (a == 2) { atomic_fetch_add(&bcBlitClasses, 1); BC_LOGF("GG_BUFCOH guarded blit=%s\n", class_getName(c)); }
    }
    pthread_mutex_unlock(&bcLock);
}
static void bcWillInit(void *ctx, Class c) { (void)ctx; bcConsider(c); }

static _Atomic int bcState;   // 0 nimic, 1 în lucru, 2 armat, -1 oprit
GG_PUBLIC int gg_bufcoh_install(void) {
    int (*first)(void) = (int (*)(void))dlsym(RTLD_DEFAULT, "gg_bufcoh_install");
    if (first && first != gg_bufcoh_install) return first();  // modulul e și în altă imagine încărcată înainte: o singură instalare
    int expected = 0;
    if (!atomic_compare_exchange_strong(&bcState, &expected, 1)) return atomic_load(&bcState);
    if (getenv("GG_BUFCOH_DISABLE")) { atomic_store(&bcState, -1); BC_LOGF("GG_BUFCOH disabled\n"); return -1; }
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    const char *known[] = { "NVMTLDevice", "NVMTLBuffer", "NVMTLBlitCommandEncoder_KEPLER_A" };   // P11: clasele reale pe GT650M; restul, la inițializare
    for (unsigned i = 0; i < sizeof known / sizeof *known; i++) bcConsider(objc_lookUpClass(known[i]));
    if (reg) reg(bcWillInit, NULL);                          // celelalte clase din drivere, la inițializarea lor
    atomic_store(&bcState, 2);
    BC_LOGF("GG_BUFCOH armed lifecycle=%d cap=%lu devices=%u buffers=%u blits=%u\n", reg != NULL, (unsigned long)BC_CAP,
            atomic_load(&bcDevClasses), atomic_load(&bcBufClasses), atomic_load(&bcBlitClasses));
    return 2;
}
GG_PUBLIC int gg_bufcoh_state(void) { return atomic_load(&bcState); }
GG_PUBLIC void gg_bufcoh_stats(unsigned *buffers, unsigned *textures, unsigned *skippedModify, unsigned *skippedSync) {
    if (buffers) *buffers = atomic_load(&bcConv);
    if (textures) *textures = atomic_load(&bcConvTex);
    if (skippedModify) *skippedModify = atomic_load(&bcSkipMod);
    if (skippedSync) *skippedSync = atomic_load(&bcSkipSync);
}
