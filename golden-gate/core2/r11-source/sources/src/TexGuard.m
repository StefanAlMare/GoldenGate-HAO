// GG-C2 · CORE2 · K1m (12.12.2026): copie a GG-R4/K1f-tg/TexGuard.m doar cu clasa NVIDIA (NVMTLDevice) în lista celor deja încărcate. Restul neschimbat.
// GG-R4 TEXGUARD r1 — garda de descriptori de textură pentru GPU-urile Mac fără familia Apple (pe Core 2: GK110; orice driver Metal
// din /System/Library/Extensions), în libGGKeplerFramebuffer.dylib (K1f). GG-ISS-033.
// Dovedit (GG-VREME-P12, 07.12 16:42, stderr Vremea): WeatherMaps cere o textură de adâncime/stencil multisample cu MTLStorageModeShared →
//   „Depth, Stencil, DepthStencil textures cannot be allocated with MTLStorageModeShared or MTLStorageModeManaged on this device.”
//   „Multisample textures cannot be allocated with MTLStorageModeShared or MTLStorageModeManaged on this device.” → abort.
//   Pe GPU-urile Apple (memorie unificată, TBDR) asemenea texturi sunt valide; pe driverele Mac vechi trebuie să fie Private.
// Ce face: pe orice clasă de dispozitiv Metal definită într-un driver din /System/Library/Extensions (găsită când clasa e inițializată,
//   fără să încarce vreun driver), newTextureWithDescriptor: primește — DOAR dacă driverul ar refuza descriptorul și dispozitivul nu e
//   din familia Apple — o copie cu MTLStorageModePrivate. Exact cele două reguli dovedite de P12: adâncime/stencil sau multisample
//   cu Shared/Managed. Orice alt descriptor trece neatins (același obiect, același apel), inclusiv memoryless și orice alt format:
//   erorile Metal originale rămân. Copia păstrează formatul, dimensiunile, mipmap-urile, feliile, usage, sRGB; doar storageMode diferă.
//   Descriptorul aplicației nu e modificat.
// Heap-uri: doar observare (GG_TEXGUARD heap_invalid), fără schimbare în r1.
// Nimic nu rulează la încărcare: gg_hao_texguard_install() e chemată o dată pe proces de gg_hao_kepler_arm() (KeplerHAO.m, K1f).
// GG_TEXGUARD_DISABLE=1 o oprește (doar pentru probe). Compilat FĂRĂ ARC (familia „new” întoarce +1, exact ca driverul).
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
#define TG_EXT "/System/Library/Extensions/"

static _Atomic unsigned tgFixed, tgHeapBad, tgDevClasses, tgHeapClasses, tgLog;

// ---- imaginile driverelor Metal: intervalele de adrese ale fiecărui segment (nu doar min..max, ca o imagine din cache-ul partajat
//      să nu acopere alte biblioteci), înregistrate la încărcarea lor; verificarea unei clase = câteva comparații
typedef struct { uintptr_t lo, hi; } TGRange;
static TGRange tgRanges[96];
static _Atomic unsigned tgImages;
static _Atomic unsigned tgRangeN;
static pthread_mutex_t tgRangeLock = PTHREAD_MUTEX_INITIALIZER;
static void tgAddImage(const struct mach_header *mh, intptr_t slide) {
    Dl_info i = {0};
    if (!mh || mh->magic != MH_MAGIC_64 || !dladdr(mh, &i) || !i.dli_fname || strncmp(i.dli_fname, TG_EXT, sizeof TG_EXT - 1) != 0) return;
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    const struct load_command *lc = (const struct load_command *)(h + 1);
    pthread_mutex_lock(&tgRangeLock);
    for (uint32_t k = 0; k < h->ncmds; k++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize)) {
        if (lc->cmd != LC_SEGMENT_64) continue;
        const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
        if (!strcmp(sg->segname, "__PAGEZERO") || !strcmp(sg->segname, "__LINKEDIT") || !strcmp(sg->segname, "__TEXT") || !sg->vmsize) continue;
        unsigned n = atomic_load(&tgRangeN);
        if (n >= sizeof tgRanges / sizeof *tgRanges) break;
        tgRanges[n].lo = (uintptr_t)(sg->vmaddr + slide); tgRanges[n].hi = tgRanges[n].lo + (uintptr_t)sg->vmsize;
        atomic_store(&tgRangeN, n + 1);
    }
    atomic_fetch_add(&tgImages, 1);
    pthread_mutex_unlock(&tgRangeLock);
}
static BOOL tgInDriver(const void *p) {
    uintptr_t a = (uintptr_t)p; unsigned n = atomic_load(&tgRangeN);
    for (unsigned i = 0; i < n; i++) if (a >= tgRanges[i].lo && a < tgRanges[i].hi) return YES;
    return NO;
}

// ---- tabela cârligelor: pentru fiecare (clasă, selector) agățat, IMP-ul original și IMP-ul gărzii instalat acolo.
//      Fiecare clasă primește propriul IMP (un bloc care știe intrarea lui din tabelă): dacă o subclasă de driver agățată cheamă
//      [super newTextureWithDescriptor:] și clasa-bază e și ea agățată, apelul ajunge la originalul bazei, nu înapoi la al subclasei
//      (căutarea după clasa obiectului ar face buclă infinită). Se înlănțuie cu cârligele WeatherASTC (originalul păstrat e IMP-ul curent).
typedef struct { Class cls; SEL sel; IMP imp; IMP repl; } TGHook;
static TGHook tgHooks[32];
static _Atomic unsigned tgHookN;
static pthread_mutex_t tgHookLock = PTHREAD_MUTEX_INITIALIZER;
static id tgNewTexAt(unsigned ix, id self, MTLTextureDescriptor *d);
static id tgHeapTexAt(unsigned ix, id self, MTLTextureDescriptor *d);
static id tgHeapTexOffAt(unsigned ix, id self, MTLTextureDescriptor *d, NSUInteger off);
static IMP tgMake(int kind, unsigned ix) {
    if (kind == 0) return imp_implementationWithBlock((id)^id(id s, MTLTextureDescriptor *d) { return tgNewTexAt(ix, s, d); });
    if (kind == 1) return imp_implementationWithBlock((id)^id(id s, MTLTextureDescriptor *d) { return tgHeapTexAt(ix, s, d); });
    return imp_implementationWithBlock((id)^id(id s, MTLTextureDescriptor *d, NSUInteger o) { return tgHeapTexOffAt(ix, s, d, o); });
}
// 0 = imposibil, 1 = deja tratat (sau moștenit de la o clasă tratată, care trece deja prin gardă), 2 = agățat acum
static int tgHookLocked(Class k, SEL sel, int kind) {
    Method m = class_getInstanceMethod(k, sel);
    if (!m) return 0;
    unsigned n = atomic_load(&tgHookN);
    IMP cur = method_getImplementation(m);
    for (unsigned i = 0; i < n; i++) if ((tgHooks[i].cls == k && tgHooks[i].sel == sel) || tgHooks[i].repl == cur) return 1;
    if (n >= sizeof tgHooks / sizeof *tgHooks) return 0;
    IMP repl = tgMake(kind, n);
    if (!repl) return 0;
    tgHooks[n].cls = k; tgHooks[n].sel = sel; tgHooks[n].imp = cur; tgHooks[n].repl = repl;
    atomic_store(&tgHookN, n + 1);                           // intrarea e completă înainte ca IMP-ul gărzii să poată fi chemat
    Class sup = class_getSuperclass(k);
    if (!(sup && class_getInstanceMethod(sup, sel) == m)) { method_setImplementation(m, repl); return 2; }   // metodă proprie a clasei
    return class_addMethod(k, sel, repl, method_getTypeEncoding(m)) ? 2 : 0;                              // moștenită: doar pe clasa asta
}
static int tgHook(Class k, SEL sel, int kind) {
    if (!k) return 0;
    pthread_mutex_lock(&tgHookLock);
    int r = tgHookLocked(k, sel, kind);
    pthread_mutex_unlock(&tgHookLock);
    return r;
}
static IMP tgOrigAt(unsigned ix) { return ix < atomic_load(&tgHookN) ? tgHooks[ix].imp : NULL; }

// ---- exact condițiile pe care driverele Mac vechi le refuză (validarea Metal), nimic mai larg
static BOOL tgDepthStencil(MTLPixelFormat f) {
    switch (f) {
        case MTLPixelFormatDepth16Unorm: case MTLPixelFormatDepth32Float: case MTLPixelFormatStencil8:
        case MTLPixelFormatDepth24Unorm_Stencil8: case MTLPixelFormatDepth32Float_Stencil8:
        case MTLPixelFormatX32_Stencil8: case MTLPixelFormatX24_Stencil8: return YES;
        default: return NO;
    }
}
static BOOL tgMultisample(MTLTextureDescriptor *d) {
    MTLTextureType t = d.textureType;
    return t == MTLTextureType2DMultisample || t == MTLTextureType2DMultisampleArray || d.sampleCount > 1;
}
static BOOL tgRejected(MTLTextureDescriptor *d) {
    MTLStorageMode m = d.storageMode;                         // memoryless NU se convertește (handover R4 07.12): eroarea Metal rămâne
    if (m != MTLStorageModeShared && m != MTLStorageModeManaged) return NO;
    return tgDepthStencil(d.pixelFormat) || tgMultisample(d);
}
static BOOL tgAppleGPU(id dev) {
    return [dev respondsToSelector:@selector(supportsFamily:)] && [(id<MTLDevice>)dev supportsFamily:MTLGPUFamilyApple1];
}
static void tgSay(const char *what, id obj, MTLTextureDescriptor *d, NSUInteger was, BOOL ok) {
    if (atomic_fetch_add(&tgLog, 1) < 8)
        gg_kepler_fprintf(stderr, "GG_TEXGUARD %s class=%s fmt=%lu type=%lu samples=%lu storage=%lu %lux%lu usage=0x%lx ok=%d\n", what,
                          object_getClassName(obj), (unsigned long)d.pixelFormat, (unsigned long)d.textureType, (unsigned long)d.sampleCount,
                          (unsigned long)was, (unsigned long)d.width, (unsigned long)d.height, (unsigned long)d.usage, ok);
}

// ---- dispozitiv: crearea texturii
typedef id (*TGNewTex)(id, SEL, MTLTextureDescriptor *);
static id tgNewTexAt(unsigned ix, id self, MTLTextureDescriptor *d) {
    TGNewTex f = (TGNewTex)tgOrigAt(ix); SEL _cmd = tgHooks[ix].sel;
    if (!f) return nil;
    if (!d || !tgRejected(d) || tgAppleGPU(self)) return f(self, _cmd, d);
    MTLTextureDescriptor *c = [d copy];
    NSUInteger was = c.storageMode;
    c.storageMode = MTLStorageModePrivate;
    id t = f(self, _cmd, c);
    atomic_fetch_add(&tgFixed, 1);
    tgSay("private", self, c, was, t != nil);
    [c release];
    return t;
}
// ---- heap: doar observare (r1)
typedef id (*TGHeapTex)(id, SEL, MTLTextureDescriptor *);
typedef id (*TGHeapTexOff)(id, SEL, MTLTextureDescriptor *, NSUInteger);
static id tgHeapTexAt(unsigned ix, id self, MTLTextureDescriptor *d) {
    TGHeapTex f = (TGHeapTex)tgOrigAt(ix); SEL _cmd = tgHooks[ix].sel;
    if (!f) return nil;
    if (d && tgRejected(d)) { atomic_fetch_add(&tgHeapBad, 1); tgSay("heap_invalid", self, d, d.storageMode, NO); }
    return f(self, _cmd, d);
}
static id tgHeapTexOffAt(unsigned ix, id self, MTLTextureDescriptor *d, NSUInteger off) {
    TGHeapTexOff f = (TGHeapTexOff)tgOrigAt(ix); SEL _cmd = tgHooks[ix].sel;
    if (!f) return nil;
    if (d && tgRejected(d)) { atomic_fetch_add(&tgHeapBad, 1); tgSay("heap_invalid", self, d, d.storageMode, NO); }
    return f(self, _cmd, d, off);
}

// ---- descoperirea claselor: doar clase din imaginile driverelor, care se declară dispozitiv sau heap Metal
static BOOL tgConforms(Class c, Protocol *p) {
    for (Class k = c; k; k = class_getSuperclass(k)) if (class_conformsToProtocol(k, p)) return YES;
    return NO;
}
static void tgConsider(Class c) {
    if (!c || class_isMetaClass(c) || !tgInDriver((const void *)c)) return;
    if (tgConforms(c, @protocol(MTLDevice))) {
        if (tgHook(c, @selector(newTextureWithDescriptor:), 0) == 2) {
            atomic_fetch_add(&tgDevClasses, 1);
            gg_kepler_fprintf(stderr, "GG_TEXGUARD hooked device=%s\n", class_getName(c));
        }
    } else if (tgConforms(c, @protocol(MTLHeap))) {
        int a = tgHook(c, @selector(newTextureWithDescriptor:), 1);
        int b = tgHook(c, @selector(newTextureWithDescriptor:offset:), 2);
        if (a == 2 || b == 2) { atomic_fetch_add(&tgHeapClasses, 1); gg_kepler_fprintf(stderr, "GG_TEXGUARD observed heap=%s\n", class_getName(c)); }
    }
}
static void tgWillInit(void *ctx, Class c) { (void)ctx; tgConsider(c); }

static _Atomic int tgState;   // 0 nimic, 1 în lucru, 2 armată, -1 oprită
GG_PUBLIC int gg_hao_texguard_install(void) {
    int expected = 0;
    if (!atomic_compare_exchange_strong(&tgState, &expected, 1)) return atomic_load(&tgState);
    if (getenv("GG_TEXGUARD_DISABLE")) { atomic_store(&tgState, -1); gg_kepler_fprintf(stderr, "GG_TEXGUARD disabled\n"); return -1; }
    _dyld_register_func_for_add_image(tgAddImage);          // cheamă și pentru imaginile deja încărcate
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    const char *known[] = { "NVMTLDevice" };   // K1m: deja încărcat, tratat acum
    for (unsigned i = 0; i < sizeof known / sizeof *known; i++) tgConsider(objc_lookUpClass(known[i]));
    if (reg) reg(tgWillInit, NULL);                          // restul, la inițializarea fiecărei clase
    atomic_store(&tgState, 2);
    gg_kepler_fprintf(stderr, "GG_TEXGUARD armed lifecycle=%d drivers=%u segments=%u devices=%u heaps=%u\n", reg != NULL,
                      atomic_load(&tgImages), atomic_load(&tgRangeN), atomic_load(&tgDevClasses), atomic_load(&tgHeapClasses));
    return 2;
}
GG_PUBLIC void gg_hao_texguard_stats(unsigned *fixed, unsigned *heapInvalid, unsigned *devices, unsigned *heaps) {
    if (fixed) *fixed = atomic_load(&tgFixed);
    if (heapInvalid) *heapInvalid = atomic_load(&tgHeapBad);
    if (devices) *devices = atomic_load(&tgDevClasses);
    if (heaps) *heaps = atomic_load(&tgHeapClasses);
}
