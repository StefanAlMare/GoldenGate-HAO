// GG-C2 K1i (CORE2, 11.12): DSGUARD r4 = r3 + înaintea unui pass substituit cu umbră combinată al cărui stencil e Load, masca scrisă
//   din CPU în textura Stencil8 originală (CPUGUARD r3, versiune nouă) e rescrisă în umbră pe același command buffer
//   (gg_cg_ms_stencil_sync). Restul neschimbat; Intel rămâne nativ (pass_native).
// GG-VREME-R2 DSGUARD r3 — garda formatelor de adâncime/stencil separate pentru GPU-urile Mac fără familia Apple (HD4000, GT650M,
// orice driver Metal din /System/Library/Extensions). Candidat pentru libGGKeplerFramebuffer.dylib (K1f), lângă TEXGUARD. GG-ISS-033.
// Dovedit (GG-VREME-R2-P1, 08.12 01:37, stderr Vremea; .ips 01:01:00, 01:09:45, 01:37:39): la închiderea hărții mari după schimbarea
//   stratului, WeatherMaps (VectorKit) cere un pipeline cu depthAttachmentPixelFormat=Depth32Float și stencilAttachmentPixelFormat=Stencil8
//   → „Render Pipeline Descriptor Validation: depthAttachmentPixelFormat (MTLPixelFormatDepth32Float) and stencilAttachmentPixelFormat
//   (MTLPixelFormatStencil8) must match.” → abort. Adâncimea și stencil-ul separate există doar pe GPU-urile Apple; pe Mac-urile clasice
//   ele trebuie să fie același format combinat.
// Ce face: pe orice clasă de dispozitiv Metal dintr-un driver din /System/Library/Extensions, cele 4 căi de creare a pipeline-ului de randare
//   (sync cu/fără opțiuni, async cu/fără opțiuni) primesc — DOAR dacă depth și stencil sunt ambele setate și diferite, iar dispozitivul nu
//   e din familia Apple — o copie a descriptorului cu ambele formate = formatul combinat (cel combinat deja cerut, altfel Depth32Float_Stencil8).
//   Orice alt descriptor trece neatins (același obiect). Descriptorul aplicației nu e modificat. Se înlănțuie cu cârligele existente
//   (libmetal-framebuffer, coborârea Kepler): fiecare clasă are IMP-ul ei, originalul păstrat e IMP-ul curent.
// r2 (după GG-VREME-R2-P2, 08.12 02:03): pipeline-ul corectat desenează corect cu texturi SEPARATE pe HD4000, dar pe GT650M comanda
//   se termină cu „Internal Error” (00000001); cu o singură textură combinată desenul e corect pe ambele GPU, cu 1 și 4 eșantioane.
//   Deci și render pass-ul: pe clasele de command buffer din drivere, renderCommandEncoderWithDescriptor: și
//   parallelRenderCommandEncoderWithDescriptor: primesc — DOAR dacă depth și stencil sunt texturi DIFERITE, iar dispozitivul nu e din
//   familia Apple — o copie a descriptorului în care ambele atașamente folosesc o textură combinată-umbră (Private, aceleași dimensiuni,
//   tip, eșantioane, mipmap-uri, felii), păstrată pe textura de adâncime per pereche, ca Load/Store între pass-uri să rămână coerente.
//   Neacoperit (sărit, numărat, eroarea originală rămâne): resolve pe depth/stencil, nivel/felie diferite, dimensiuni diferite.
//   Limită documentată: conținutul adâncimii/stencil-ului rămâne în umbră (o citire ulterioară a texturii originale ca shader nu-l vede).
// r3 (după GG-VREME-R2-P4, 08.12 03:50, verificările cerute de Installer §5): f_mixed a DEMONSTRAT limita umbrei pe ambele GPU (după
//   un pass substituit cu Store, un pass doar-adâncime cu Load pe D original și un blit din D citesc 0.000 în loc de .3/1.0). Corectat
//   doar ce e dovedit, prin limitarea aplicabilității: substituția pass-ului se face numai pe driverele care NU desenează corect
//   atașamentele separate. Intel (clasele MTLIGAccel*) le desenează nativ corect (P2: 1 și 4 eșantioane), deci acolo pass-ul trece
//   NEATINS și semantica e integral păstrată (pass_native, numărat). Pe NVIDIA (și pe driverele nedovedite) umbra rămâne, pentru că
//   alternativa dovedită e „Internal Error” (P2); un pass substituit cu Store e numărat și semnalat (pass_store), ca tiparul real al
//   aplicației să fie vizibil în jurnal. Partea de pipeline e neschimbată. GG_DSGUARD_PASS_FORCE=1 forțează umbra și pe Intel (doar probe).
// Nimic nu rulează la încărcare: gg_hao_dsguard_install() e chemată o dată pe proces. GG_DSGUARD_DISABLE=1 o oprește (doar pentru probe).
// Compilat FĂRĂ ARC (familia „new” întoarce +1, exact ca driverul).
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
#define DS_EXT "/System/Library/Extensions/"

static _Atomic unsigned dsFixed, dsDevClasses, dsLog, dsSeen, dsPassFixed, dsPassSkip, dsCbClasses, dsPassLog, dsPassNative, dsPassStore;
static int dsPassForce;

// ---- intervalele segmentelor driverelor Metal (aceeași metodă ca TEXGUARD r1)
typedef struct { uintptr_t lo, hi; } DSRange;
static DSRange dsRanges[96];
static _Atomic unsigned dsImages, dsRangeN;
static pthread_mutex_t dsRangeLock = PTHREAD_MUTEX_INITIALIZER;
static void dsAddImage(const struct mach_header *mh, intptr_t slide) {
    Dl_info i = {0};
    if (!mh || mh->magic != MH_MAGIC_64 || !dladdr(mh, &i) || !i.dli_fname || strncmp(i.dli_fname, DS_EXT, sizeof DS_EXT - 1) != 0) return;
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    const struct load_command *lc = (const struct load_command *)(h + 1);
    pthread_mutex_lock(&dsRangeLock);
    for (uint32_t k = 0; k < h->ncmds; k++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize)) {
        if (lc->cmd != LC_SEGMENT_64) continue;
        const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
        if (!strcmp(sg->segname, "__PAGEZERO") || !strcmp(sg->segname, "__LINKEDIT") || !strcmp(sg->segname, "__TEXT") || !sg->vmsize) continue;
        unsigned n = atomic_load(&dsRangeN);
        if (n >= sizeof dsRanges / sizeof *dsRanges) break;
        dsRanges[n].lo = (uintptr_t)(sg->vmaddr + slide); dsRanges[n].hi = dsRanges[n].lo + (uintptr_t)sg->vmsize;
        atomic_store(&dsRangeN, n + 1);
    }
    atomic_fetch_add(&dsImages, 1);
    pthread_mutex_unlock(&dsRangeLock);
}
static BOOL dsInDriver(const void *p) {
    uintptr_t a = (uintptr_t)p; unsigned n = atomic_load(&dsRangeN);
    for (unsigned i = 0; i < n; i++) if (a >= dsRanges[i].lo && a < dsRanges[i].hi) return YES;
    return NO;
}

// ---- tabela cârligelor (per clasă, per selector; fără buclă la apelurile prin super)
enum { DS_OPT = 0, DS_ERR = 1, DS_ASYNC = 2, DS_ASYNC_OPT = 3, DS_ENC = 4 };
typedef struct { Class cls; SEL sel; IMP imp; IMP repl; } DSHook;
static DSHook dsHooks[96];
static _Atomic unsigned dsHookN;
static pthread_mutex_t dsHookLock = PTHREAD_MUTEX_INITIALIZER;
static id dsOptAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id *r, NSError **e);
static id dsErrAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, NSError **e);
static void dsAsyncAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, id h);
static void dsAsyncOptAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id h);
static id dsEncAt(unsigned ix, id s, MTLRenderPassDescriptor *p);
static IMP dsMake(int kind, unsigned ix) {
    switch (kind) {
    case DS_OPT: return imp_implementationWithBlock((id)^id(id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id *r, NSError **e) { return dsOptAt(ix, s, d, o, r, e); });
    case DS_ERR: return imp_implementationWithBlock((id)^id(id s, MTLRenderPipelineDescriptor *d, NSError **e) { return dsErrAt(ix, s, d, e); });
    case DS_ASYNC: return imp_implementationWithBlock((id)^(id s, MTLRenderPipelineDescriptor *d, id h) { dsAsyncAt(ix, s, d, h); });
    case DS_ASYNC_OPT: return imp_implementationWithBlock((id)^(id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id h) { dsAsyncOptAt(ix, s, d, o, h); });
    default: return imp_implementationWithBlock((id)^id(id s, MTLRenderPassDescriptor *p) { return dsEncAt(ix, s, p); });
    }
}
static int dsHookLocked(Class k, SEL sel, int kind) {
    Method m = class_getInstanceMethod(k, sel);
    if (!m) return 0;
    unsigned n = atomic_load(&dsHookN);
    IMP cur = method_getImplementation(m);
    for (unsigned i = 0; i < n; i++) if ((dsHooks[i].cls == k && dsHooks[i].sel == sel) || dsHooks[i].repl == cur) return 1;
    if (n >= sizeof dsHooks / sizeof *dsHooks) return 0;
    IMP repl = dsMake(kind, n);
    if (!repl) return 0;
    dsHooks[n].cls = k; dsHooks[n].sel = sel; dsHooks[n].imp = cur; dsHooks[n].repl = repl;
    atomic_store(&dsHookN, n + 1);
    Class sup = class_getSuperclass(k);
    if (!(sup && class_getInstanceMethod(sup, sel) == m)) { method_setImplementation(m, repl); return 2; }
    return class_addMethod(k, sel, repl, method_getTypeEncoding(m)) ? 2 : 0;
}
static int dsHook(Class k, SEL sel, int kind) {
    if (!k) return 0;
    pthread_mutex_lock(&dsHookLock);
    int r = dsHookLocked(k, sel, kind);
    pthread_mutex_unlock(&dsHookLock);
    return r;
}
static IMP dsOrigAt(unsigned ix) { return ix < atomic_load(&dsHookN) ? dsHooks[ix].imp : NULL; }

// ---- regula: exact ce refuză validarea Metal pe GPU-urile Mac clasice, nimic mai larg
static BOOL dsCombinedFormat(MTLPixelFormat f) {
    return f == MTLPixelFormatDepth24Unorm_Stencil8 || f == MTLPixelFormatDepth32Float_Stencil8;
}
static MTLPixelFormat dsTarget(MTLPixelFormat depth, MTLPixelFormat stencil) {
    if (depth == MTLPixelFormatInvalid || stencil == MTLPixelFormatInvalid || depth == stencil) return MTLPixelFormatInvalid;
    if (dsCombinedFormat(depth)) return depth;
    if (dsCombinedFormat(stencil)) return stencil;
    return MTLPixelFormatDepth32Float_Stencil8;
}
static BOOL dsAppleGPU(id dev) {
    return [dev respondsToSelector:@selector(supportsFamily:)] && [(id<MTLDevice>)dev supportsFamily:MTLGPUFamilyApple1];
}
// întoarce o copie +1 corectată sau nil (= descriptorul trece neatins)
static MTLRenderPipelineDescriptor *dsFix(id dev, MTLRenderPipelineDescriptor *d) {
    atomic_fetch_add(&dsSeen, 1);
    if (!d || ![d respondsToSelector:@selector(depthAttachmentPixelFormat)]) return nil;
    MTLPixelFormat dp = d.depthAttachmentPixelFormat, sp = d.stencilAttachmentPixelFormat, t = dsTarget(dp, sp);
    if (t == MTLPixelFormatInvalid || dsAppleGPU(dev)) return nil;
    MTLRenderPipelineDescriptor *c = [d copy];
    c.depthAttachmentPixelFormat = t; c.stencilAttachmentPixelFormat = t;
    atomic_fetch_add(&dsFixed, 1);
    if (atomic_fetch_add(&dsLog, 1) < 8)
        gg_kepler_fprintf(stderr, "GG_DSGUARD combined class=%s depth=%lu stencil=%lu -> %lu samples=%lu label=%s\n", object_getClassName(dev),
                          (unsigned long)dp, (unsigned long)sp, (unsigned long)t, (unsigned long)d.rasterSampleCount, d.label ? d.label.UTF8String : "-");
    return c;
}

typedef id (*DSOpt)(id, SEL, MTLRenderPipelineDescriptor *, MTLPipelineOption, id *, NSError **);
typedef id (*DSErr)(id, SEL, MTLRenderPipelineDescriptor *, NSError **);
typedef void (*DSAsync)(id, SEL, MTLRenderPipelineDescriptor *, id);
typedef void (*DSAsyncOpt)(id, SEL, MTLRenderPipelineDescriptor *, MTLPipelineOption, id);
static id dsOptAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id *r, NSError **e) {
    DSOpt f = (DSOpt)dsOrigAt(ix); if (!f) return nil;
    MTLRenderPipelineDescriptor *c = dsFix(s, d);
    id p = f(s, dsHooks[ix].sel, c ? c : d, o, r, e);
    [c release]; return p;
}
static id dsErrAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, NSError **e) {
    DSErr f = (DSErr)dsOrigAt(ix); if (!f) return nil;
    MTLRenderPipelineDescriptor *c = dsFix(s, d);
    id p = f(s, dsHooks[ix].sel, c ? c : d, e);
    [c release]; return p;
}
static void dsAsyncAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, id h) {
    DSAsync f = (DSAsync)dsOrigAt(ix); if (!f) return;
    MTLRenderPipelineDescriptor *c = dsFix(s, d);
    f(s, dsHooks[ix].sel, c ? c : d, h);
    [c release];
}
static void dsAsyncOptAt(unsigned ix, id s, MTLRenderPipelineDescriptor *d, MTLPipelineOption o, id h) {
    DSAsyncOpt f = (DSAsyncOpt)dsOrigAt(ix); if (!f) return;
    MTLRenderPipelineDescriptor *c = dsFix(s, d);
    f(s, dsHooks[ix].sel, c ? c : d, o, h);
    [c release];
}

// ---- render pass (r2): adâncime și stencil în texturi diferite → o umbră combinată pentru ambele atașamente
static char dsShadowKey;
static id<MTLTexture> dsShadow(id<MTLTexture> dt, id<MTLTexture> st, MTLPixelFormat f) {
    @synchronized(dt) {
        NSMutableDictionary *m = objc_getAssociatedObject(dt, &dsShadowKey);
        NSValue *k = [NSValue valueWithPointer:(const void *)st];
        id<MTLTexture> t = m[k];
        if (t && t.pixelFormat == f && t.width == dt.width && t.height == dt.height && t.sampleCount == dt.sampleCount) return t;
        MTLTextureDescriptor *d = [MTLTextureDescriptor new];
        d.textureType = dt.textureType; d.pixelFormat = f; d.width = dt.width; d.height = dt.height; d.depth = dt.depth;
        d.mipmapLevelCount = dt.mipmapLevelCount; d.sampleCount = dt.sampleCount; d.arrayLength = dt.arrayLength;
        d.storageMode = MTLStorageModePrivate; d.usage = MTLTextureUsageRenderTarget;
        t = [dt.device newTextureWithDescriptor:d];
        [d release];
        if (!t) return nil;
        if (!m) { m = [NSMutableDictionary new]; objc_setAssociatedObject(dt, &dsShadowKey, m, OBJC_ASSOCIATION_RETAIN); [m release]; }
        m[k] = t; [t release];
        return t;                                          // ținută de dicționarul texturii de adâncime
    }
}
static MTLRenderPassDescriptor *dsPass(MTLRenderPassDescriptor *p) {
    if (!p) return nil;
    MTLRenderPassDepthAttachmentDescriptor *da = p.depthAttachment; MTLRenderPassStencilAttachmentDescriptor *sa = p.stencilAttachment;
    id<MTLTexture> dt = da.texture, st = sa.texture;
    if (!dt || !st || dt == st || dsAppleGPU(dt.device)) return nil;
    if (!dsPassForce && !strncmp(object_getClassName(dt.device), "MTLIGAccel", 10)) {   // r3: Intel desenează nativ corect atașamentele separate
        if (atomic_fetch_add(&dsPassNative, 1) == 0)
            gg_kepler_fprintf(stderr, "GG_DSGUARD pass_native class=%s depth=%lu stencil=%lu (separate, desenate nativ; fără umbră)\n",
                              object_getClassName(dt.device), (unsigned long)dt.pixelFormat, (unsigned long)st.pixelFormat);
        return nil;
    }
    MTLPixelFormat f = dsTarget(dt.pixelFormat, st.pixelFormat);
    const char *why = NULL;
    if (f == MTLPixelFormatInvalid) why = "format";
    else if (da.resolveTexture || sa.resolveTexture) why = "resolve";
    else if (da.level != sa.level || da.slice != sa.slice || da.depthPlane != sa.depthPlane) why = "subresursă";
    else if (dt.width != st.width || dt.height != st.height || dt.sampleCount != st.sampleCount || dt.textureType != st.textureType ||
             dt.arrayLength != st.arrayLength || dt.mipmapLevelCount != st.mipmapLevelCount || dt.depth != st.depth) why = "dimensiuni";
    id<MTLTexture> sh = why ? nil : dsShadow(dt, st, f);
    if (!why && !sh) why = "umbra";
    if (why) {
        atomic_fetch_add(&dsPassSkip, 1);
        if (atomic_fetch_add(&dsPassLog, 1) < 8) gg_kepler_fprintf(stderr, "GG_DSGUARD pass_skip motiv=%s depth=%lu stencil=%lu\n", why, (unsigned long)dt.pixelFormat, (unsigned long)st.pixelFormat);
        return nil;
    }
    MTLRenderPassDescriptor *c = [p copy];
    c.depthAttachment.texture = sh; c.stencilAttachment.texture = sh;
    atomic_fetch_add(&dsPassFixed, 1);
    if ((da.storeAction != MTLStoreActionDontCare || sa.storeAction != MTLStoreActionDontCare) && atomic_fetch_add(&dsPassStore, 1) < 4)
        gg_kepler_fprintf(stderr, "GG_DSGUARD pass_store class=%s store=%lu/%lu (conținutul rămâne în umbră; texturile originale nu-l văd)\n",
                          object_getClassName(dt.device), (unsigned long)da.storeAction, (unsigned long)sa.storeAction);
    if (atomic_fetch_add(&dsPassLog, 1) < 8)
        gg_kepler_fprintf(stderr, "GG_DSGUARD pass_combined class=%s depth=%lu stencil=%lu -> %lu %lux%lu samples=%lu load=%lu/%lu store=%lu/%lu\n",
                          object_getClassName(dt.device), (unsigned long)dt.pixelFormat, (unsigned long)st.pixelFormat, (unsigned long)f,
                          (unsigned long)dt.width, (unsigned long)dt.height, (unsigned long)dt.sampleCount, (unsigned long)da.loadAction,
                          (unsigned long)sa.loadAction, (unsigned long)da.storeAction, (unsigned long)sa.storeAction);
    return c;
}
typedef id (*DSEnc)(id, SEL, MTLRenderPassDescriptor *);
extern int gg_cg_ms_stencil_sync(id cb, id<MTLTexture> src, id<MTLTexture> dst, NSUInteger slice);
static id dsEncAt(unsigned ix, id s, MTLRenderPassDescriptor *p) {
    DSEnc f = (DSEnc)dsOrigAt(ix); if (!f) return nil;
    MTLRenderPassDescriptor *c = dsPass(p);
    if (c && p.stencilAttachment.loadAction == MTLLoadActionLoad)   // r4: masca scrisă din CPU ajunge și în umbră
        gg_cg_ms_stencil_sync(s, p.stencilAttachment.texture, c.stencilAttachment.texture, p.stencilAttachment.slice);
    id e = f(s, dsHooks[ix].sel, c ? c : p);
    [c release]; return e;
}

static BOOL dsConforms(Class c, Protocol *p) {
    for (Class k = c; k; k = class_getSuperclass(k)) if (class_conformsToProtocol(k, p)) return YES;
    return NO;
}
static void dsConsider(Class c) {
    if (!c || class_isMetaClass(c) || !dsInDriver((const void *)c)) return;
    if (dsConforms(c, @protocol(MTLCommandBuffer))) {
        int e = dsHook(c, @selector(renderCommandEncoderWithDescriptor:), DS_ENC);
        int q = dsHook(c, @selector(parallelRenderCommandEncoderWithDescriptor:), DS_ENC);
        if (e == 2 || q == 2) { atomic_fetch_add(&dsCbClasses, 1); gg_kepler_fprintf(stderr, "GG_DSGUARD hooked commandbuffer=%s paths=%d%d\n", class_getName(c), e, q); }
        return;
    }
    if (!dsConforms(c, @protocol(MTLDevice))) return;
    int a = dsHook(c, @selector(newRenderPipelineStateWithDescriptor:options:reflection:error:), DS_OPT);
    int b = dsHook(c, @selector(newRenderPipelineStateWithDescriptor:error:), DS_ERR);
    int x = dsHook(c, @selector(newRenderPipelineStateWithDescriptor:completionHandler:), DS_ASYNC);
    int y = dsHook(c, @selector(newRenderPipelineStateWithDescriptor:options:completionHandler:), DS_ASYNC_OPT);
    if (a == 2 || b == 2 || x == 2 || y == 2) {
        atomic_fetch_add(&dsDevClasses, 1);
        gg_kepler_fprintf(stderr, "GG_DSGUARD hooked device=%s paths=%d%d%d%d\n", class_getName(c), a, b, x, y);
    }
}
static void dsWillInit(void *ctx, Class c) { (void)ctx; dsConsider(c); }

static _Atomic int dsState;   // 0 nimic, 1 în lucru, 2 armată, -1 oprită
GG_PUBLIC int gg_hao_dsguard_install(void) {
    int expected = 0;
    if (!atomic_compare_exchange_strong(&dsState, &expected, 1)) return atomic_load(&dsState);
    if (getenv("GG_DSGUARD_DISABLE")) { atomic_store(&dsState, -1); gg_kepler_fprintf(stderr, "GG_DSGUARD disabled\n"); return -1; }
    dsPassForce = getenv("GG_DSGUARD_PASS_FORCE") != NULL;
    _dyld_register_func_for_add_image(dsAddImage);
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    const char *known[] = { "MTLIGAccelDevice", "NVMTLDevice", "MTLIGAccelCommandBuffer", "NVMTLCommandBuffer" };
    for (unsigned i = 0; i < sizeof known / sizeof *known; i++) dsConsider(objc_lookUpClass(known[i]));
    for (uint32_t i = 0, n = _dyld_image_count(); i < n; i++) {   // toate clasele driverelor deja încărcate, nu doar cele cunoscute
        const char *img = _dyld_get_image_name(i);
        if (!img || strncmp(img, DS_EXT, sizeof DS_EXT - 1) != 0) continue;
        unsigned cn = 0; const char **names = objc_copyClassNamesForImage(img, &cn);
        for (unsigned j = 0; names && j < cn; j++) dsConsider(objc_lookUpClass(names[j]));
        free(names);
    }
    if (reg) reg(dsWillInit, NULL);
    atomic_store(&dsState, 2);
    gg_kepler_fprintf(stderr, "GG_DSGUARD armed r4 pass_force=%d lifecycle=%d drivers=%u segments=%u devices=%u commandbuffers=%u\n", dsPassForce, reg != NULL,
                      atomic_load(&dsImages), atomic_load(&dsRangeN), atomic_load(&dsDevClasses), atomic_load(&dsCbClasses));
    return 2;
}
GG_PUBLIC int gg_hao_dsguard_state(void) { return atomic_load(&dsState); }
GG_PUBLIC void gg_hao_dsguard_stats(unsigned *fixed, unsigned *seen, unsigned *devices) {
    if (fixed) *fixed = atomic_load(&dsFixed);
    if (seen) *seen = atomic_load(&dsSeen);
    if (devices) *devices = atomic_load(&dsDevClasses);
}
GG_PUBLIC void gg_hao_dsguard_pass_stats(unsigned *fixed, unsigned *skipped, unsigned *cbClasses) {
    if (fixed) *fixed = atomic_load(&dsPassFixed);
    if (skipped) *skipped = atomic_load(&dsPassSkip);
    if (cbClasses) *cbClasses = atomic_load(&dsCbClasses);
}
