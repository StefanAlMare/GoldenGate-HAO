// GG-VREME K1e — harta mică a Vremii pe E: emularea texturilor ASTC 8×8 (pixelFormat 212 / sRGB 194), în libGGKeplerFramebuffer.dylib.
// Dovedit pe E: P9 (06.12 21:58) — WeatherMaps cere -[MTLIGAccelDevice newTextureWithDescriptor:] cu pixelFormat 212 → aserție Metal
//   „invalid pixelFormat (212)” → crash (HD4000 și GT650M n-au ASTC). P10 (22:02) — decodorul de sistem /usr/lib/libate.dylib
//   (AppleTextureEncoder) decodează o dală 512×512 în ~1 ms, iar textura RGBA8 cu pixelii decodați e citită exact pe ambele GPU-uri.
// Ce face, doar pe driverele cu UUID-ul verificat de WeatherRamp.m:
//   newTextureWithDescriptor: cu ASTC 8×8 → aceeași textură în RGBA8Unorm (sRGB → RGBA8Unorm_sRGB), marcată;
//   încărcările în ea (replaceRegion cu/ fără felie, blit din buffer) → blocurile ASTC se decodează pe CPU în RGBA8, apoi se încarcă;
//   vederile cerute în formatul ASTC al unei texturi marcate → vedere RGBA8. Orice altă textură trece neatinsă.
// K1g (GG-VREME-R4, 10.12) — GG-LEGACY-METAL-ASTC r2, ASTC pe TOATE drumurile, în toate procesele armate (nu doar Vremea).
//   Dovada (VREME-P12 07.12 16:42, VREME-R2-P1 08.12 01:37): în Vremea reală cele 4 dale 212 se creează (pe MTLIGAccelDevice,
//   Managed, 512×512), dar nu apare nicio încărcare (upload/blit) — datele intră pe un drum pe care K1e nu-l prinde. K1g:
//   (1) cârligele de textură se pun și pe CLASA REALĂ a fiecărei texturi/vederi marcate, dacă ea are implementarea ei proprie;
//   (2) blit: clasele de encoder din commandBuffer, commandBufferWithUnretainedReferences și blitCommandEncoderWithDescriptor:;
//       copyFromTexture: între texturi marcate (nativ corect, RGBA8↔RGBA8) doar jurnalizat;
//   (3) texturi din MTLBuffer (newTextureWithDescriptor:offset:bytesPerRow:) cu ASTC → textură RGBA8 a dispozitivului, decodată
//       din conținutul bufferului la creare (instantaneu; un buffer Private rămâne gol, jurnalizat);
//   (4) texturi din MTLHeap cu ASTC → aceeași textură emulată, creată de dispozitiv (în afara heap-ului; jurnalizat);
//   (5) MTLIO (newIOCommandQueueWithDescriptor:error:) doar jurnalizat (încărcarea directă din fișier nu se poate decoda aici).
//   Fiecare drum scrie o linie „GG_WEATHER_ASTC path=…” o singură dată pe proces: jurnalul deosebește singur „drumul lipsă” de
//   „cadrele nu se compun”. Apelul originalului ține minte nivelul clasei (pe fir), ca un apel [super …] al driverului din
//   subclasă să ajungă la originalul clasei de bază, nu înapoi în subclasă (fără recursie).
// Biblioteca de decodare se deschide doar la prima textură ASTC (dlopen), deci K1e/K1g au aceleași dependențe ca K1c.
// K1h (GG-VREME-R5, 11.12) — GG-LEGACY-METAL-ASTC r3, formatul LOGIC raportat aplicației. Dovada (S4-colect 11.12 00:47, upstream
//   lythka/hao-patcher b65768bf, diag#0055): WeatherMaps încarcă o dală KTX doar dacă texture.pixelFormat == formatul KTX (212); textura
//   emulată răspundea 70 (RGBA8), deci orice dală era aruncată în tăcere (0 linii „path=” în Vremea reală, dar dalele sosesc).
//   Acum -pixelFormat al oricărei texturi/vederi emulate (marcate) răspunde formatul ASTC cerut (212/194) apelanților din afara stivei
//   Metal și formatul fizic (RGBA8) stivei: Metal.framework, MetalTools, MetalPerformanceShaders, IOGPU, driverele din
//   /System/Library/Extensions, libmetal-framebuffer și această bibliotecă (adresa de întoarcere, intervalele __TEXT ale imaginilor).
//   Texturile nemarcate (native) răspund neschimbat, oricui. Codul ghid de sub HAO ajunge prin libhao (în afara stivei) → logic.
//   GG_ASTC_REPORT_RGBA8=1 oprește doar această parte (comutator de probă). O linie „path=logical_format” + apelantul primelor 4 răspunsuri.
// Compilat FĂRĂ ARC (familia „new” întoarce +1, exact ca driverul).
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <AppleTextureEncoder.h>
#include "gg_at.h"
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <os/log.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_HIDDEN __attribute__((visibility("hidden")))
#define GG_ASTC8_LDR  212
#define GG_ASTC8_SRGB 194
static char kMark, kStaging;
static _Atomic unsigned gTex, gUp, gBlit, gView, gFail, gLog;
static _Atomic unsigned gPaths, gRealHooked, gBufTex, gHeapTex;
static __thread int gInside;   // încărcările făcute de noi (sau de driver în interiorul lor) trec neatinse

// ---- K1g: jurnalul propriu (bugetul lui, ca să nu consume cele 24 de linii ale gg_kepler_fprintf); stderr doar cu GG_DIAG_STDERR=1
static _Atomic unsigned gK1gLines;
static _Atomic int gK1gStderr = -1;
GG_HIDDEN void gg_k1g_log(const char *fmt, ...) __attribute__((format(printf,1,2)));
GG_HIDDEN void gg_k1g_log(const char *fmt, ...) {
    char line[320];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    int e = atomic_load(&gK1gStderr);
    if (e < 0) { const char *v = getenv("GG_DIAG_STDERR"); e = (v && v[0] == '1' && v[1] == 0) ? 1 : 0; atomic_store(&gK1gStderr, e); }
    if (e) fprintf(stderr, "%s\n", line);
    if (atomic_fetch_add_explicit(&gK1gLines, 1, memory_order_relaxed) < 48)
        os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT, "GG_E_KEPLER %{public}s", line);
}
enum { P_REP4, P_REP6, P_BLIT9, P_BLIT10, P_VIEW1, P_VIEW4, P_REAL, P_COPYTEX, P_COPYTEX2, P_BUFTEX, P_BUFTEX_EMPTY, P_HEAPTEX,
       P_IOQUEUE, P_BLITCLASS, P_READBACK, P_LOGICAL };
static void pathOnce(unsigned bit, const char *name, id obj, NSUInteger a, NSUInteger b) {
    unsigned m = 1u << bit;
    if (atomic_fetch_or(&gPaths, m) & m) return;
    gg_k1g_log("GG_WEATHER_ASTC path=%s class=%s %lux%lu", name, obj ? object_getClassName(obj) : "-", (unsigned long)a, (unsigned long)b);
}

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
    gg_k1g_log("GG_WEATHER_ASTC decoder=%s", gEnc ? "libate" : "LIPSA");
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
static _Atomic int gAnyMark;   // K1h: până la prima textură emulată, -pixelFormat nu caută marcajul
static void mark(id t, NSUInteger f) { objc_setAssociatedObject(t, &kMark, [NSNumber numberWithUnsignedInteger:f], OBJC_ASSOCIATION_RETAIN_NONATOMIC); atomic_store(&gAnyMark, 1); }
static void say(const char *what, id obj, NSUInteger a, NSUInteger b) {
    if (atomic_fetch_add(&gLog, 1) < 12) gg_k1g_log("GG_WEATHER_ASTC %s class=%s %lux%lu", what, obj ? object_getClassName(obj) : "-", (unsigned long)a, (unsigned long)b);
}

// ---- tabela IMP-urilor originale, pe (clasă, selector)
typedef struct { Class cls; SEL sel; IMP imp; } GGHook;
static GGHook gHooks[192];
static _Atomic unsigned gHookN;
static pthread_mutex_t gHookLock = PTHREAD_MUTEX_INITIALIZER;
static IMP origFrom(Class start, SEL sel, Class *at) {
    unsigned n = atomic_load(&gHookN);
    for (Class k = start; k; k = class_getSuperclass(k))
        for (unsigned i = 0; i < n; i++) if (gHooks[i].cls == k && gHooks[i].sel == sel) { if (at) *at = k; return gHooks[i].imp; }
    return NULL;
}
// K1g: nivelul clasei pe fir. Un apel imbricat pe ACELAȘI obiect și selector (ex. [super …] din implementarea subclasei) începe
// căutarea de deasupra clasei al cărei original rulează deja; orice alt apel începe de la clasa obiectului.
typedef struct { id obj; SEL sel; Class from; } GGLevel;
static __thread GGLevel gLevel;
static IMP origEnter(id self, SEL sel, GGLevel *saved) {
    *saved = gLevel;
    Class at = Nil, start = (gLevel.obj == self && gLevel.sel == sel && gLevel.from) ? gLevel.from : object_getClass(self);
    IMP imp = origFrom(start, sel, &at);
    if (!imp) { at = Nil; imp = origFrom(object_getClass(self), sel, &at); }
    gLevel.obj = self; gLevel.sel = sel; gLevel.from = at ? class_getSuperclass(at) : Nil;
    return imp;
}
static void origLeave(const GGLevel *saved) { gLevel = *saved; }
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
// K1g: o clasă se cârligă doar dacă are implementarea EI pentru selector (altfel moștenește lanțul clasei de bază, deja cârligat)
static int hookOwn(Class k, SEL sel, IMP repl) {
    if (!k) return 0;
    unsigned n = 0; BOOL own = NO;
    Method *l = class_copyMethodList(k, &n);
    for (unsigned i = 0; i < n; i++) if (method_getName(l[i]) == sel) { own = YES; break; }
    free(l);
    if (!own) return 0;
    if (method_getImplementation(class_getInstanceMethod(k, sel)) == repl) return 0;
    return hookClass(k, sel, repl) ? 1 : 0;
}
static Class gSeen[64];
static unsigned gSeenN;
static pthread_mutex_t gSeenLock = PTHREAD_MUTEX_INITIALIZER;
static BOOL firstTime(Class k) {   // o singură dată pe clasă
    BOOL first = YES;
    pthread_mutex_lock(&gSeenLock);
    for (unsigned i = 0; i < gSeenN; i++) if (gSeen[i] == k) { first = NO; break; }
    if (first && gSeenN < sizeof gSeen / sizeof *gSeen) gSeen[gSeenN++] = k;
    else if (first) first = NO;   // tabel plin: nu mai cârligăm clase noi
    pthread_mutex_unlock(&gSeenLock);
    return first;
}


// ---- K1h: -pixelFormat logic (ASTC) pentru aplicație, fizic (RGBA8) pentru stiva Metal
typedef struct { uintptr_t lo, hi; } GGRange;
static GGRange gStack[64];
static _Atomic unsigned gStackN, gPfLogical, gPfHooks;
static pthread_mutex_t gStackLock = PTHREAD_MUTEX_INITIALIZER;
static const char *const kStackMarks[] = { "/Metal.framework/", "/MetalTools.framework/", "/MetalPerformanceShaders.framework/",
                                           "/IOGPU.framework/", "/System/Library/Extensions/", "libmetal-framebuffer", "libmetalold-selectors" };
static void stackImage(const struct mach_header *mh, intptr_t slide) {
    Dl_info i = {0}, me = {0};
    if (!mh || mh->magic != MH_MAGIC_64 || !dladdr(mh, &i) || !i.dli_fname) return;
    int hit = 0;
    for (size_t k = 0; k < sizeof kStackMarks / sizeof *kStackMarks && !hit; k++) hit = strstr(i.dli_fname, kStackMarks[k]) != NULL;
    if (!hit && dladdr((const void *)stackImage, &me) && me.dli_fbase == (void *)mh) hit = 1;   // această bibliotecă, oriunde e încărcată
    if (!hit) return;
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    const struct load_command *lc = (const struct load_command *)(h + 1);
    pthread_mutex_lock(&gStackLock);
    for (uint32_t k = 0; k < h->ncmds; k++, lc = (const struct load_command *)((const char *)lc + lc->cmdsize)) {
        if (lc->cmd != LC_SEGMENT_64) continue;
        const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
        if (strcmp(sg->segname, "__TEXT") || !sg->vmsize) continue;
        unsigned n = atomic_load(&gStackN);
        if (n < sizeof gStack / sizeof *gStack) {
            gStack[n].lo = (uintptr_t)(sg->vmaddr + slide); gStack[n].hi = gStack[n].lo + (uintptr_t)sg->vmsize;
            atomic_store(&gStackN, n + 1);
        }
        break;
    }
    pthread_mutex_unlock(&gStackLock);
}
static BOOL fromStack(uintptr_t pc) {
    unsigned n = atomic_load(&gStackN);
    for (unsigned k = 0; k < n; k++) if (pc >= gStack[k].lo && pc < gStack[k].hi) return YES;
    return NO;
}
// originalele -pixelFormat, separat de tabela generală (apel foarte frecvent: căutare scurtă), cu nivelul clasei pe fir (fără recursie
// când implementarea unei subclase cheamă [super pixelFormat])
static Class gPfCls[16];
static IMP gPfImp[16];
static _Atomic unsigned gPfN;
static __thread id gPfObj;
static __thread Class gPfFrom;
static IMP pfOrig(id self, Class *at) {
    Class start = (gPfObj == self && gPfFrom) ? gPfFrom : object_getClass(self);
    unsigned n = atomic_load(&gPfN);
    for (Class k = start; k; k = class_getSuperclass(k))
        for (unsigned i = 0; i < n; i++) if (gPfCls[i] == k) { *at = k; return gPfImp[i]; }
    return NULL;
}
typedef NSUInteger (*PixFmt)(id, SEL);
static NSUInteger wPixFmt(id self, SEL _cmd);
static NSUInteger physicalFormat(id self, SEL _cmd) {
    Class at = Nil; PixFmt f = (PixFmt)pfOrig(self, &at);
    if (!f) {   // clasă necârligată (ex. comutatorul de probă): metoda ei e chiar originalul
        IMP cur = class_getMethodImplementation(object_getClass(self), _cmd);
        return cur && cur != (IMP)wPixFmt ? ((PixFmt)cur)(self, _cmd) : 0;
    }
    id so = gPfObj; Class sf = gPfFrom;
    gPfObj = self; gPfFrom = class_getSuperclass(at);
    NSUInteger r = f(self, _cmd);
    gPfObj = so; gPfFrom = sf;
    return r;
}
static __attribute__((noinline)) NSUInteger wPixFmt(id self, SEL _cmd) {
    uintptr_t pc = (uintptr_t)__builtin_return_address(0);
    if (atomic_load_explicit(&gAnyMark, memory_order_relaxed) && !fromStack(pc)) {
        NSUInteger m = markOf(self);
        if (m) {
            unsigned c = atomic_fetch_add_explicit(&gPfLogical, 1, memory_order_relaxed);
            if (c < 4) {
                Dl_info di = {0}; dladdr((const void *)pc, &di);
                const char *img = di.dli_fname ? strrchr(di.dli_fname, '/') : NULL;
                if (!c) pathOnce(P_LOGICAL, "logical_format", self, m, physicalFormat(self, _cmd));
                gg_k1g_log("GG_WEATHER_ASTC logical_format=%lu caller=%s+0x%lx", (unsigned long)m, img ? img + 1 : "?",
                           (unsigned long)(di.dli_fbase ? pc - (uintptr_t)di.dli_fbase : pc));
            }
            return m;
        }
    }
    return physicalFormat(self, _cmd);
}
// ownOnly: doar dacă clasa își are implementarea ei; altfel metoda moștenită se adaugă pe clasă (doar ea și subclasele ei o primesc)
static int hookPixFmt(Class k, BOOL ownOnly) {
    SEL sel = @selector(pixelFormat);
    Method m = k ? class_getInstanceMethod(k, sel) : NULL;
    if (!m) return 0;
    unsigned cnt = 0; BOOL own = NO;
    Method *l = class_copyMethodList(k, &cnt);
    for (unsigned i = 0; i < cnt; i++) if (method_getName(l[i]) == sel) { own = YES; break; }
    free(l);
    if (ownOnly && !own) return 0;
    int r = 0;
    pthread_mutex_lock(&gHookLock);
    unsigned n = atomic_load(&gPfN);
    BOOL dup = NO;
    for (unsigned i = 0; i < n; i++) if (gPfCls[i] == k) dup = YES;
    IMP cur = method_getImplementation(m);
    if (!dup && cur != (IMP)wPixFmt && n < sizeof gPfCls / sizeof *gPfCls) {
        gPfCls[n] = k; gPfImp[n] = cur; atomic_store(&gPfN, n + 1);       // originalul întâi, apoi înlocuirea (fără fereastră fără original)
        if (own) { method_setImplementation(m, (IMP)wPixFmt); r = 1; }
        else if (class_addMethod(k, sel, (IMP)wPixFmt, method_getTypeEncoding(m))) r = 1;
        else atomic_store(&gPfN, n);
        if (r) atomic_fetch_add(&gPfHooks, 1);
    }
    pthread_mutex_unlock(&gHookLock);
    return r;
}
static int gPfOff = -1;
static pthread_once_t gStackOnce = PTHREAD_ONCE_INIT;
static void stackRegister(void) {
    const char *v = getenv("GG_ASTC_REPORT_RGBA8");
    gPfOff = (v && v[0] == '1' && v[1] == 0) ? 1 : 0;
    if (!gPfOff) _dyld_register_func_for_add_image(stackImage);
}
static BOOL pfEnabled(void) { pthread_once(&gStackOnce, stackRegister); return gPfOff == 0; }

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
    GGLevel sv; Blit9 f = (Blit9)origEnter(self, _cmd, &sv);
    if (gInside || !markOf(tex)) { f(self, _cmd, buf, off, bpr, bpi, sz, tex, sl, lv, o); origLeave(&sv); return; }
    id nb = staging(buf, tex, off, bpr, sz);
    if (nb) { gInside++; f(self, _cmd, nb, 0, sz.width * 4, sz.width * 4 * sz.height, sz, tex, sl, lv, o); gInside--; }   // fără date CPU: dala rămâne goală, fără crash
    origLeave(&sv);
    if (!nb) return;
    pathOnce(P_BLIT9, "blit", self, sz.width, sz.height);
    if (atomic_fetch_add(&gBlit, 1) < 2) say("blit", tex, sz.width, sz.height);
}
static void wBlit10(id self, SEL _cmd, id buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize sz, id tex, NSUInteger sl, NSUInteger lv, MTLOrigin o, NSUInteger opt) {
    GGLevel sv; Blit10 f = (Blit10)origEnter(self, _cmd, &sv);
    if (gInside || !markOf(tex)) { f(self, _cmd, buf, off, bpr, bpi, sz, tex, sl, lv, o, opt); origLeave(&sv); return; }
    id nb = staging(buf, tex, off, bpr, sz);
    if (nb) { gInside++; f(self, _cmd, nb, 0, sz.width * 4, sz.width * 4 * sz.height, sz, tex, sl, lv, o, opt); gInside--; }
    origLeave(&sv);
    if (!nb) return;
    pathOnce(P_BLIT10, "blit_options", self, sz.width, sz.height);
    if (atomic_fetch_add(&gBlit, 1) < 2) say("blit", tex, sz.width, sz.height);
}
// K1g: copii între texturi (nativ corecte când ambele sunt emulate: RGBA8↔RGBA8) și citirea înapoi într-un buffer (ar da RGBA8,
// nu blocuri ASTC) — doar jurnalizate.
typedef void (*CopyTex9)(id, SEL, id, NSUInteger, NSUInteger, MTLOrigin, MTLSize, id, NSUInteger, NSUInteger, MTLOrigin);
typedef void (*CopyTex2)(id, SEL, id, id);
typedef void (*ToBuf)(id, SEL, id, NSUInteger, NSUInteger, MTLOrigin, MTLSize, id, NSUInteger, NSUInteger, NSUInteger);
static void wCopyTex9(id self, SEL _cmd, id s, NSUInteger ss, NSUInteger sl, MTLOrigin so, MTLSize sz, id d, NSUInteger ds, NSUInteger dl, MTLOrigin dor) {
    if (!gInside && (markOf(s) || markOf(d))) pathOnce(P_COPYTEX, markOf(s) && markOf(d) ? "copy_texture_both" : "copy_texture_one", self, sz.width, sz.height);
    GGLevel sv; CopyTex9 f = (CopyTex9)origEnter(self, _cmd, &sv);
    f(self, _cmd, s, ss, sl, so, sz, d, ds, dl, dor); origLeave(&sv);
}
static void wCopyTex2(id self, SEL _cmd, id s, id d) {
    if (!gInside && (markOf(s) || markOf(d))) pathOnce(P_COPYTEX2, markOf(s) && markOf(d) ? "copy_texture2_both" : "copy_texture2_one", self, 0, 0);
    GGLevel sv; CopyTex2 f = (CopyTex2)origEnter(self, _cmd, &sv);
    f(self, _cmd, s, d); origLeave(&sv);
}
static void wToBuf(id self, SEL _cmd, id s, NSUInteger ss, NSUInteger sl, MTLOrigin so, MTLSize sz, id b, NSUInteger off, NSUInteger bpr, NSUInteger bpi) {
    if (!gInside && markOf(s)) pathOnce(P_READBACK, "readback_to_buffer", self, sz.width, sz.height);
    GGLevel sv; ToBuf f = (ToBuf)origEnter(self, _cmd, &sv);
    f(self, _cmd, s, ss, sl, so, sz, b, off, bpr, bpi); origLeave(&sv);
}
static void hookBlitClass(Class ek) {
    if (!ek || !firstTime(ek)) return;
    BOOL a = hookClass(ek, @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:), (IMP)wBlit9);
    BOOL b = hookClass(ek, @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:options:), (IMP)wBlit10);
    BOOL c = hookClass(ek, @selector(copyFromTexture:sourceSlice:sourceLevel:sourceOrigin:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:), (IMP)wCopyTex9);
    BOOL d = hookClass(ek, @selector(copyFromTexture:toTexture:), (IMP)wCopyTex2);
    BOOL e = hookClass(ek, @selector(copyFromTexture:sourceSlice:sourceLevel:sourceOrigin:sourceSize:toBuffer:destinationOffset:destinationBytesPerRow:destinationBytesPerImage:), (IMP)wToBuf);
    gg_k1g_log("GG_WEATHER_ASTC blit_hooks class=%s plain=%d options=%d copy=%d copy2=%d readback=%d", class_getName(ek), a, b, c, d, e);
}

// ---- K1g: texturi din MTLBuffer și din MTLHeap
static void hookTextureReal(id t);
typedef id (*BufTex)(id, SEL, id, NSUInteger, NSUInteger);
static id wBufTex(id self, SEL _cmd, MTLTextureDescriptor *d, NSUInteger off, NSUInteger bpr) {
    GGLevel sv; BufTex f = (BufTex)origEnter(self, _cmd, &sv);
    NSUInteger fmt = d.pixelFormat;
    if (!isASTC8(fmt) || !decoderReady()) { id r = f(self, _cmd, d, off, bpr); origLeave(&sv); return r; }
    origLeave(&sv);
    id<MTLBuffer> b = (id<MTLBuffer>)self;
    MTLTextureDescriptor *c = [d copy];
    c.pixelFormat = rgbaFor(fmt);
    if (c.storageMode == MTLStorageModeShared) c.storageMode = MTLStorageModeManaged;   // textură obișnuită pe GPU fără memorie unificată
    id t = [[b device] newTextureWithDescriptor:c];   // RGBA8: trece neatinsă prin wNewTex
    if (t) {
        mark(t, fmt); hookTextureReal(t); atomic_fetch_add(&gBufTex, 1);
        const uint8_t *src = c.storageMode == MTLStorageModePrivate ? NULL : (const uint8_t *)[b contents];
        uint8_t *rgba = src ? decode(src + off, bpr, c.width, c.height) : NULL;
        if (rgba) {
            gInside++; [(id<MTLTexture>)t replaceRegion:MTLRegionMake2D(0, 0, c.width, c.height) mipmapLevel:0 withBytes:rgba bytesPerRow:c.width * 4]; gInside--;
            free(rgba);
            pathOnce(P_BUFTEX, "buffer_texture", self, c.width, c.height);
        } else pathOnce(P_BUFTEX_EMPTY, "buffer_texture_empty", self, c.width, c.height);
    }
    [c release];
    return t;
}
static void hookBufferClass(Class k) {
    if (!k || !firstTime(k)) return;
    BOOL a = hookClass(k, @selector(newTextureWithDescriptor:offset:bytesPerRow:), (IMP)wBufTex);
    gg_k1g_log("GG_WEATHER_ASTC buffer_hooks class=%s texture=%d", class_getName(k), a);
}
typedef id (*HeapTex)(id, SEL, id);
typedef id (*HeapTexOff)(id, SEL, id, NSUInteger);
static id heapEmulated(id heap, MTLTextureDescriptor *d) {
    id t = [[(id<MTLHeap>)heap device] newTextureWithDescriptor:d];   // trece prin wNewTex: ASTC → emulată și marcată
    if (t) { atomic_fetch_add(&gHeapTex, 1); pathOnce(P_HEAPTEX, "heap_texture", heap, d.width, d.height); }
    return t;
}
static id wHeapTex(id self, SEL _cmd, MTLTextureDescriptor *d) {
    if (isASTC8(d.pixelFormat) && decoderReady()) return heapEmulated(self, d);
    GGLevel sv; HeapTex f = (HeapTex)origEnter(self, _cmd, &sv); id r = f(self, _cmd, d); origLeave(&sv); return r;
}
static id wHeapTexOff(id self, SEL _cmd, MTLTextureDescriptor *d, NSUInteger off) {
    if (isASTC8(d.pixelFormat) && decoderReady()) return heapEmulated(self, d);
    GGLevel sv; HeapTexOff f = (HeapTexOff)origEnter(self, _cmd, &sv); id r = f(self, _cmd, d, off); origLeave(&sv); return r;
}
static void hookHeapClass(Class k) {
    if (!k || !firstTime(k)) return;
    BOOL a = hookClass(k, @selector(newTextureWithDescriptor:), (IMP)wHeapTex);
    BOOL b = hookClass(k, @selector(newTextureWithDescriptor:offset:), (IMP)wHeapTexOff);
    gg_k1g_log("GG_WEATHER_ASTC heap_hooks class=%s texture=%d offset=%d", class_getName(k), a, b);
}
typedef id (*NewHeap)(id, SEL, id);
static id wNewHeap(id self, SEL _cmd, id desc) {
    GGLevel sv; NewHeap f = (NewHeap)origEnter(self, _cmd, &sv); id h = f(self, _cmd, desc); origLeave(&sv);
    if (h) hookHeapClass(object_getClass(h));
    return h;
}
typedef id (*NewIOQ)(id, SEL, id, NSError **);
static id wNewIOQueue(id self, SEL _cmd, id desc, NSError **err) {
    GGLevel sv; NewIOQ f = (NewIOQ)origEnter(self, _cmd, &sv); id q = f(self, _cmd, desc, err); origLeave(&sv);
    if (q) pathOnce(P_IOQUEUE, "io_queue", q, 0, 0);
    return q;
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
    hookBlitClass(object_getClass(e)); [e endEncoding];
    e = [[q commandBufferWithUnretainedReferences] blitCommandEncoder];   // K1g
    hookBlitClass(object_getClass(e)); [e endEncoding];
    id<MTLCommandBuffer> cb = [q commandBuffer];
    if ([(id)cb respondsToSelector:@selector(blitCommandEncoderWithDescriptor:)]) {
        e = [cb blitCommandEncoderWithDescriptor:[MTLBlitPassDescriptor blitPassDescriptor]];
        if (e) { hookBlitClass(object_getClass(e)); [e endEncoding]; }
    }
    [q release];
    MTLResourceOptions modes[3] = { MTLResourceStorageModeShared, MTLResourceStorageModeManaged, MTLResourceStorageModePrivate };
    for (int i = 0; i < 3; i++) {   // K1g: clasele de buffer (texturi din buffer)
        id<MTLBuffer> b = [dev newBufferWithLength:4096 options:modes[i]];
        if (b) { hookBufferClass(object_getClass(b)); [b release]; }
    }
}

// ---- dispozitiv: crearea texturii
typedef id (*NewTex)(id, SEL, id);
static id wNewTex(id self, SEL _cmd, MTLTextureDescriptor *d) {
    GGLevel sv; NewTex f = (NewTex)origEnter(self, _cmd, &sv);
    NSUInteger fmt = d.pixelFormat;
    if (!isASTC8(fmt) || !decoderReady()) { id r = f(self, _cmd, d); origLeave(&sv); return r; }
    MTLTextureDescriptor *c = [d copy];
    c.pixelFormat = rgbaFor(fmt);
    id t = f(self, _cmd, c);
    origLeave(&sv);
    if (t) {
        mark(t, fmt); ensureBlitHooks(self); hookTextureReal(t);
        if (atomic_fetch_add(&gTex, 1) < 4)
            gg_k1g_log("GG_WEATHER_ASTC texture fmt=%lu → %lu %lux%lu type=%lu storage=%lu usage=0x%lx mips=%lu class=%s device=%s", (unsigned long)fmt,
                       (unsigned long)c.pixelFormat, (unsigned long)c.width, (unsigned long)c.height, (unsigned long)c.textureType,
                       (unsigned long)c.storageMode, (unsigned long)c.usage, (unsigned long)c.mipmapLevelCount, object_getClassName(t), object_getClassName(self));
    }
    [c release];
    return t;
}

// ---- textură: încărcări CPU și vederi
typedef void (*Rep4)(id, SEL, MTLRegion, NSUInteger, const void *, NSUInteger);
typedef void (*Rep6)(id, SEL, MTLRegion, NSUInteger, NSUInteger, const void *, NSUInteger, NSUInteger);
static void wRep4(id self, SEL _cmd, MTLRegion r, NSUInteger lv, const void *b, NSUInteger bpr) {
    GGLevel sv; Rep4 f = (Rep4)origEnter(self, _cmd, &sv);
    if (gInside || !markOf(self)) { f(self, _cmd, r, lv, b, bpr); origLeave(&sv); return; }
    uint8_t *rgba = decode(b, bpr, r.size.width, r.size.height);
    if (!rgba) { origLeave(&sv); say("upload_decode_failed", self, r.size.width, r.size.height); return; }
    gInside++; f(self, _cmd, r, lv, rgba, r.size.width * 4); gInside--;
    origLeave(&sv);
    free(rgba);
    pathOnce(P_REP4, "upload", self, r.size.width, r.size.height);
    if (atomic_fetch_add(&gUp, 1) < 2) say("upload", self, r.size.width, r.size.height);
}
static void wRep6(id self, SEL _cmd, MTLRegion r, NSUInteger lv, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
    GGLevel sv; Rep6 f = (Rep6)origEnter(self, _cmd, &sv);
    if (gInside || !markOf(self)) { f(self, _cmd, r, lv, sl, b, bpr, bpi); origLeave(&sv); return; }
    uint8_t *rgba = decode(b, bpr, r.size.width, r.size.height);
    if (!rgba) { origLeave(&sv); say("upload_decode_failed", self, r.size.width, r.size.height); return; }
    gInside++; f(self, _cmd, r, lv, sl, rgba, r.size.width * 4, r.size.width * 4 * r.size.height); gInside--;
    origLeave(&sv);
    free(rgba);
    pathOnce(P_REP6, "upload_slice", self, r.size.width, r.size.height);
    if (atomic_fetch_add(&gUp, 1) < 2) say("upload", self, r.size.width, r.size.height);
}
typedef id (*View1)(id, SEL, MTLPixelFormat);
typedef id (*View4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
static id wView1(id self, SEL _cmd, MTLPixelFormat f) {
    GGLevel sv; View1 o = (View1)origEnter(self, _cmd, &sv);
    NSUInteger m = markOf(self);
    if (!m || !isASTC8(f)) { id r = o(self, _cmd, f); origLeave(&sv); return r; }
    id v = o(self, _cmd, rgbaFor(f));
    origLeave(&sv);
    if (v) { mark(v, f); hookTextureReal(v); atomic_fetch_add(&gView, 1); pathOnce(P_VIEW1, "view", v, 0, 0); }
    return v;
}
static id wView4(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    GGLevel sv; View4 o = (View4)origEnter(self, _cmd, &sv);
    NSUInteger m = markOf(self);
    if (!m || !isASTC8(f)) { id r = o(self, _cmd, f, t, l, s); origLeave(&sv); return r; }
    id v = o(self, _cmd, rgbaFor(f), t, l, s);
    origLeave(&sv);
    if (v) { mark(v, f); hookTextureReal(v); atomic_fetch_add(&gView, 1); pathOnce(P_VIEW4, "view_range", v, 0, 0); }
    return v;
}
// K1g: clasa reală a unei texturi/vederi emulate primește cârligele doar dacă își are implementarea ei proprie
static void hookTextureReal(id t) {
    Class k = t ? object_getClass(t) : Nil;
    if (!k || !firstTime(k)) return;
    int n = hookOwn(k, @selector(replaceRegion:mipmapLevel:withBytes:bytesPerRow:), (IMP)wRep4)
          + hookOwn(k, @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:), (IMP)wRep6)
          + hookOwn(k, @selector(newTextureViewWithPixelFormat:), (IMP)wView1)
          + hookOwn(k, @selector(newTextureViewWithPixelFormat:textureType:levels:slices:), (IMP)wView4)
          + (pfEnabled() && class_getMethodImplementation(k, @selector(pixelFormat)) != (IMP)wPixFmt ? hookPixFmt(k, NO) : 0);   // K1h: orice clasă reală
    atomic_fetch_add(&gRealHooked, (unsigned)n);
    if (n) pathOnce(P_REAL, "real_class_hooked", t, (NSUInteger)n, 4);
    gg_k1g_log("GG_WEATHER_ASTC real_class class=%s own_hooks=%d", class_getName(k), n);
}

// Chemată de gg_hao_weather_ramp_install (aceeași poartă), după ce driverul a trecut verificarea UUID.
unsigned gg_weather_astc_install(const char *deviceClass, const char *textureClass) {
    Class dk = objc_getClass(deviceClass), tk = objc_getClass(textureClass);
    unsigned n = 0;
    n += hookClass(dk, @selector(newTextureWithDescriptor:), (IMP)wNewTex);
    n += hookClass(tk, @selector(replaceRegion:mipmapLevel:withBytes:bytesPerRow:), (IMP)wRep4);
    n += hookClass(tk, @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:), (IMP)wRep6);
    n += hookClass(tk, @selector(newTextureViewWithPixelFormat:), (IMP)wView1);
    n += hookClass(tk, @selector(newTextureViewWithPixelFormat:textureType:levels:slices:), (IMP)wView4);
    unsigned x = hookClass(dk, @selector(newHeapWithDescriptor:), (IMP)wNewHeap);                       // K1g
    x += hookClass(dk, @selector(newIOCommandQueueWithDescriptor:error:), (IMP)wNewIOQueue);           // K1g (doar jurnal)
    int pf = pfEnabled() ? hookPixFmt(tk, NO) : -1;                                                     // K1h
    gg_k1g_log("GG_WEATHER_ASTC armed device=%s texture=%s hooks=%u/5 k1g=%u/2 k1h_logical_format=%s stack_images=%u", deviceClass, textureClass, n, x,
               pf < 0 ? "off(GG_ASTC_REPORT_RGBA8)" : pf ? "on" : (atomic_load(&gPfN) ? "on(already)" : "FAILED"), atomic_load(&gStackN));
    return n;
}
GG_PUBLIC void gg_hao_weather_astc_stats(unsigned *textures, unsigned *uploads, unsigned *blits, unsigned *views, unsigned *failures) {
    if (textures) *textures = atomic_load(&gTex);
    if (uploads) *uploads = atomic_load(&gUp);
    if (blits) *blits = atomic_load(&gBlit);
    if (views) *views = atomic_load(&gView);
    if (failures) *failures = atomic_load(&gFail);
}
GG_PUBLIC void gg_hao_k1g_astc_stats(unsigned *paths, unsigned *realHooks, unsigned *bufferTextures, unsigned *heapTextures) {   // K1g-b
    if (paths) *paths = atomic_load(&gPaths);
    if (realHooks) *realHooks = atomic_load(&gRealHooked);
    if (bufferTextures) *bufferTextures = atomic_load(&gBufTex);
    if (heapTextures) *heapTextures = atomic_load(&gHeapTex);
}
GG_PUBLIC void gg_hao_k1h_astc_stats(unsigned *formatHooks, unsigned *logicalAnswers, unsigned *stackImages) {   // K1h
    if (formatHooks) *formatHooks = atomic_load(&gPfHooks);
    if (logicalAnswers) *logicalAnswers = atomic_load(&gPfLogical);
    if (stackImages) *stackImages = atomic_load(&gStackN);
}
// K1h (probe): formatul logic (marcajul; 0 = textură nativă) și formatul fizic (originalul driverului) ale unei texturi
GG_PUBLIC NSUInteger gg_hao_k1h_astc_formats(id texture, NSUInteger *physical) {
    if (physical) *physical = texture ? physicalFormat(texture, @selector(pixelFormat)) : 0;
    return markOf(texture);
}
