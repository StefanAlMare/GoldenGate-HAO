// GG-C2 K1v (CORE2) · GGLegacyAstc.m — texturi ASTC pe driverul Metal Kepler (GG-C2-ISS-079: Vremea, VFX nativ).
//
// Problema: GTX 780 Ti (GK110) nu are eșantionare ASTC. Driverul Metal Kepler (GeForceMTLDriver, PSP 12.0 Beta 6) răspunde
// isASTCPixelFormatsSupported = NO, iar VFX refuză atunci fiecare imagine ASTC („Compression type %d not supported”): cerul Vremii
// nu are norii (texturi ASTC 4x4/6x6). Hărțile Vremii (WeatherMaps) încarcă dale KTX ASTC 8x8 (MTLPixelFormatASTC_8x8_LDR).
//
// Reparația, sistemică, în orice proces armat de gg_hao_kepler_arm, pe imaginea GeForceMTLDriver și fără poartă de proces sau aplicație:
//   - o textură ASTC se creează ca RGBA8 (variantele sRGB ca RGBA8 sRGB) și se marchează; datele urcate în ea (replaceRegion, forma
//     scurtă și cea lungă, blit copyFromBuffer:...toTexture:) se decodează la urcare cu decodorul sistemului (libate,
//     at_encoder_decompress_texels); eșantionarea merge apoi nativ pe RGBA8;
//   - o vedere cu format ASTC de aceeași mărime de bloc este o vedere RGBA8 marcată la fel;
//   - -pixelFormat răspunde formatul ASTC cerut de aplicație apelanților din afara stivei Metal (WeatherMaps urcă o dală doar dacă
//     tile.pixelFormat este formatul KTX) și RGBA8 stivei: Metal, driverele (/Extensions/), adaptorul HAO și biblioteca aceasta;
//   - citirea înapoi (getBytes, blit copyFromTexture:...toBuffer:) dă blocuri ASTC codate din nou de libate (4x4 și 8x8), doar pe un
//     CPU cu AVX: codorul libate din cache-ul x86_64 este cod AVX (recensământul P7/P8: EncodeASTC_*_AVX și ajutoarele lui), deci pe
//     Penryn citirea înapoi se refuză și se notează, memoria apelantului rămâne neatinsă; decodorul nu are AVX, SSE4.2, POPCNT sau LZCNT;
//   - clasa dispozitivului răspunde isASTCPixelFormatsSupported = YES, numai dacă libate poate decoda.
//
// Port din lythka/hao 63b057bd metal/shims/argbuf/src/device/astc.m (stiva HD 4000), cu trei schimbări CORE2:
//   1. clasele se găsesc în imaginea driverului, nu după nume: dispozitivul (conform MTLDevice) și heap-ul (conform MTLHeap) care fac
//      newTextureWithDescriptor:, plus fiecare clasă care are în propria listă de metode selectorii blit de urcare sau citire;
//   2. o gardă pe fir (gg_astc_depth): o metodă care cheamă metoda superclasei (subclasele _Device/_Validation/_Statistics ale
//      encoderelor Kepler) sau forma lungă din cea scurtă transformă datele o singură dată;
//   3. codarea (citirea înapoi) cere AVX (vezi mai sus).
// Lecții folosite (fără binare): MBP91 K1e/K1h (ASTC 8x8 emulat pe Kepler), CORE2 proba 160 (traseul dalelor: format 212 → 70,
// replaceRegion, bpr 1024, decodare corectă pe GPU).
//
// Compilat CU ARC, ca originalul. Legat slab de libate (-weak-late).
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <os/lock.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <mach-o/getsect.h>
#import <stdatomic.h>
#import <sys/sysctl.h>
#import <AppleTextureEncoder.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf, 2, 3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_DRIVER_TAIL "/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver"

static _Atomic unsigned ggLogLines;
static void alog(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
static void alog(const char *fmt, ...) {
    if (atomic_fetch_add_explicit(&ggLogLines, 1, memory_order_relaxed) >= 16) return;
    char line[224];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    gg_kepler_fprintf(stderr, "GG_C2_ASTC %s\n", line);
}

static char astcKey, hookedKey, formatKey, tempsKey;
static _Atomic unsigned ggTextures, ggUploads, ggRefused;

// Clasa internă a modulului: ascunsă (nu e export al bibliotecii) și cu nume propriu CORE2, fără coliziune în runtime-ul ObjC.
__attribute__((visibility("hidden"))) @interface GGC2KeplerAstc : NSObject { @public at_encoder_t enc; NSUInteger bw, bh; MTLPixelFormat outFormat; } @end
@implementation GGC2KeplerAstc @end

// ASTC sRGB: 186..200, LDR: 204..218 (LDR = sRGB + 18); libate decodează blocuri LDR.
static int is_astc(MTLPixelFormat pf) { return (pf >= 186 && pf <= 200) || (pf >= 204 && pf <= 218); }
static GGC2KeplerAstc *info_for(MTLPixelFormat pf) {
    static NSMutableDictionary<NSNumber *, GGC2KeplerAstc *> *cache; static os_unfair_lock lock = OS_UNFAIR_LOCK_INIT;
    os_unfair_lock_lock(&lock);
    if (!cache) cache = [NSMutableDictionary new];
    GGC2KeplerAstc *i = cache[@(pf)];
    if (!i) {
        int srgb = pf <= 200; MTLPixelFormat ldr = srgb ? pf + 18 : pf;
        for (int b = 0; b < 64 && !i; b++) {
            if (at_block_format_to_MTLPixelFormat((at_block_format_t)b) != ldr) continue;
            at_encoder_t e = at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, (at_block_format_t)b,
                                               at_alpha_not_premultiplied, NULL);
            if (!e) break;
            i = [GGC2KeplerAstc new]; i->enc = e;
            at_size_t d = at_encoder_get_block_dimensions(e); i->bw = d.x; i->bh = d.y;
            i->outFormat = srgb ? MTLPixelFormatRGBA8Unorm_sRGB : MTLPixelFormatRGBA8Unorm;
            cache[@(pf)] = i;
        }
        if (!i) alog("format %lu: libate nu are decodor", (unsigned long)pf);
    }
    os_unfair_lock_unlock(&lock);
    return i;
}

// Garda pe fir: o singură transformare pe lanțul de apeluri (subclasă → superclasă, forma scurtă → forma lungă).
static __thread int gg_astc_depth;

// Decodează `depth` felii de blocuri ASTC în RGBA8 compact; întoarce texeli alocați cu malloc sau NULL.
static uint8_t *decode(GGC2KeplerAstc *i, const void *blocks, NSUInteger bpr, NSUInteger bpi, MTLSize size) {
    NSUInteger by = (size.height + i->bh - 1) / i->bh, outRow = size.width * 4, outImg = outRow * size.height;
    if (!bpi) bpi = bpr * by;
    uint8_t *out = malloc(outImg * MAX(size.depth, (NSUInteger)1));
    if (!out) return NULL;
    void *aligned = NULL;
    for (NSUInteger z = 0; z < MAX(size.depth, (NSUInteger)1); z++) {
        const uint8_t *src = (const uint8_t *)blocks + z * bpi;
        if ((uintptr_t)src & 15) {   // libate vrea blocuri aliniate la 16 octeți
            if (!aligned && posix_memalign(&aligned, 16, bpr * by)) { free(out); return NULL; }
            memcpy(aligned, src, bpr * by); src = aligned;
        }
        at_block_buffer_t sb = { (void *)src, bpr, bpr * by };
        at_texel_region_t dr = { out + z * outImg, { (uint32_t)size.width, (uint32_t)size.height, 1 }, outRow, outImg };
        at_error_t err = at_encoder_decompress_texels(i->enc, &sb, &dr, at_flags_default);
        if (err != at_error_success) { alog("decodare eșuată (%d)", (int)err); free(aligned); free(out); return NULL; }
    }
    free(aligned);
    atomic_fetch_add_explicit(&ggUploads, 1, memory_order_relaxed);
    return out;
}

// Intervalele __TEXT ale imaginilor care trebuie să vadă textura cum este (RGBA8): Metal, MetalTools, driverele (/Extensions/),
// lowererul și adaptorul Metal HAO, biblioteca aceasta. Completate pe măsură ce se încarcă imaginile.
#define GG_STACK_MAX 64
static struct { uintptr_t lo, hi; } stack_ranges[GG_STACK_MAX];
static _Atomic int stack_count;
static void stack_image(const struct mach_header *mh, intptr_t slide) {
    (void)slide;
    Dl_info di; if (!dladdr(mh, &di) || !di.dli_fname) return;
    static const char *const marks[] = { "/Metal.framework/", "/MetalTools.framework/", "/Extensions/", "libmetal-framebuffer",
                                         "libGGMetalABI", "MetalOld" };
    int hit = 0;
    for (size_t k = 0; k < sizeof marks / sizeof *marks && !hit; k++) hit = strstr(di.dli_fname, marks[k]) != NULL;
    Dl_info self; if (!hit && dladdr((const void *)stack_image, &self) && self.dli_fbase == (void *)mh) hit = 1;
    if (!hit) return;
    unsigned long size = 0; uint8_t *text = getsegmentdata((const struct mach_header_64 *)mh, "__TEXT", &size);
    if (!text || !size) return;
    int n = atomic_load(&stack_count); if (n >= GG_STACK_MAX) return;
    stack_ranges[n].lo = (uintptr_t)text; stack_ranges[n].hi = (uintptr_t)text + size;
    atomic_store(&stack_count, n + 1);   // dyld cheamă funcția în serie
}
static int from_stack(uintptr_t pc) {
    int n = atomic_load(&stack_count);
    for (int k = 0; k < n; k++) if (pc >= stack_ranges[k].lo && pc < stack_ranges[k].hi) return 1;
    return 0;
}

// Fiecare metodă primește cârligul o singură dată; o clasă care moștenește o metodă deja agățată o păstrează. Sub lacăt: firele de
// randare VFX fac primele texturi ASTC în același timp.
static os_unfair_lock hook_lock = OS_UNFAIR_LOCK_INIT;
static IMP our_imps[48];
static int our_count;
static BOOL ours(IMP imp) { for (int k = 0; k < our_count; k++) if (our_imps[k] == imp) return YES; return NO; }
static void remember(IMP imp) { if (our_count < (int)(sizeof our_imps / sizeof *our_imps)) our_imps[our_count++] = imp; }
static void put_hook(Class c, Method m, SEL s, IMP imp) {
    remember(imp);
    // metoda e de obicei moștenită: se adaugă clasei acesteia, ca superclasa (alte clase de textură) să rămână neatinsă
    if (!class_addMethod(c, s, imp, method_getTypeEncoding(m))) method_setImplementation(class_getInstanceMethod(c, s), imp);
}

typedef MTLPixelFormat (*FormatIMP)(id, SEL);
static void hook_pixel_format(Class c) {
    static dispatch_once_t once; dispatch_once(&once, ^{ _dyld_register_func_for_add_image(stack_image); });
    SEL s = @selector(pixelFormat);
    Method m = class_getInstanceMethod(c, s); if (!m) { alog("%s nu are pixelFormat", class_getName(c)); return; }
    if (ours(method_getImplementation(m))) return;
    FormatIMP orig = (FormatIMP)method_getImplementation(m);
    put_hook(c, m, s, imp_implementationWithBlock(^MTLPixelFormat(id tex) {
        uintptr_t pc = (uintptr_t)__builtin_return_address(0);
        if (from_stack(pc)) return orig(tex, s);
        NSNumber *f = objc_getAssociatedObject(tex, &formatKey);
        return f ? (MTLPixelFormat)f.unsignedLongValue : orig(tex, s);
    }));
}

// Codorul libate din cache-ul x86_64 este cod AVX; fără AVX (Penryn) citirea înapoi se refuză.
static BOOL cpu_avx(void) {
    static int v = -1;
    if (v < 0) { int x = 0; size_t n = sizeof x; v = (sysctlbyname("hw.optional.avx1_0", &x, &n, NULL, 0) == 0 && x) ? 1 : 0; }
    return v == 1;
}
static BOOL can_encode(GGC2KeplerAstc *i) { return cpu_avx() && ((i->bw == 4 && i->bh == 4) || (i->bw == 8 && i->bh == 8)); }
static const char *why_not_encode(GGC2KeplerAstc *i) { (void)i; return !cpu_avx() ? "codorul libate cere AVX" : "libate nu codează această mărime de bloc"; }

// Codează `depth` felii de texeli RGBA8 compacți în blocuri ASTC la dst, cu octeții pe rând și pe imagine ai apelantului (0: compact).
static BOOL encode(GGC2KeplerAstc *i, const uint8_t *texels, MTLSize size, uint8_t *dst, NSUInteger bpr, NSUInteger bpi) {
    NSUInteger bx = (size.width + i->bw - 1) / i->bw, by = (size.height + i->bh - 1) / i->bh, row = bx * 16, img = row * by;
    NSUInteger depth = MAX(size.depth, (NSUInteger)1), inRow = size.width * 4, inImg = inRow * size.height;
    if (!bpr) bpr = row;
    if (!bpi) bpi = bpr * by;
    if (!can_encode(i) || bpr < row || !size.width || !size.height) return NO;
    uint8_t *blocks = NULL;
    if (posix_memalign((void **)&blocks, 16, img * depth)) return NO;
    for (NSUInteger z = 0; z < depth; z++) {
        at_texel_region_t src = { (void *)(texels + z * inImg), { (uint32_t)size.width, (uint32_t)size.height, 1 }, inRow, inImg };
        at_block_buffer_t out = { blocks + z * img, row, img };
        float err = at_encoder_compress_texels(i->enc, &src, &out, 1.0f / 1024, at_flags_default);
        if (err < 0) { alog("codare eșuată (%d)", (int)err); free(blocks); return NO; }
    }
    for (NSUInteger z = 0; z < depth; z++)
        for (NSUInteger y = 0; y < by; y++) memcpy(dst + z * bpi + y * bpr, blocks + z * img + y * row, row);
    free(blocks);
    return YES;
}

static void refuse(const char *what, GGC2KeplerAstc *i, const char *why) {
    atomic_fetch_add_explicit(&ggRefused, 1, memory_order_relaxed);
    alog("%s ASTC %lux%lu refuzat (%s)", what, (unsigned long)i->bw, (unsigned long)i->bh, why);
}

typedef void (*GetBytesIMP)(id, SEL, void *, NSUInteger, NSUInteger, MTLRegion, NSUInteger, NSUInteger);
typedef void (*GetBytes4IMP)(id, SEL, void *, NSUInteger, MTLRegion, NSUInteger);
static void read_back(id tex, GGC2KeplerAstc *i, void *bytes, NSUInteger bpr, NSUInteger bpi, MTLRegion r, void (^get)(void *t, NSUInteger row, NSUInteger img)) {
    if (!can_encode(i)) { refuse("getBytes", i, why_not_encode(i)); return; }
    NSUInteger row = r.size.width * 4, img = row * r.size.height;
    uint8_t *t = malloc(img * MAX(r.size.depth, (NSUInteger)1)); if (!t) return;
    get(t, row, img);
    if (!encode(i, t, r.size, bytes, bpr, bpi)) refuse("getBytes", i, "necodat");
    free(t);
    (void)tex;
}
static void hook_get_bytes(Class c) {
    SEL s = @selector(getBytes:bytesPerRow:bytesPerImage:fromRegion:mipmapLevel:slice:);
    Method m = class_getInstanceMethod(c, s);
    if (m && !ours(method_getImplementation(m))) {
        GetBytesIMP orig = (GetBytesIMP)method_getImplementation(m);
        put_hook(c, m, s, imp_implementationWithBlock(^(id tex, void *bytes, NSUInteger bpr, NSUInteger bpi, MTLRegion r, NSUInteger level, NSUInteger slice) {
            GGC2KeplerAstc *i = gg_astc_depth ? nil : objc_getAssociatedObject(tex, &astcKey);
            if (!i || !bytes) { orig(tex, s, bytes, bpr, bpi, r, level, slice); return; }
            gg_astc_depth++;
            read_back(tex, i, bytes, bpr, bpi, r, ^(void *t, NSUInteger row, NSUInteger img) { orig(tex, s, t, row, img, r, level, slice); });
            gg_astc_depth--;
        }));
    }
    SEL s4 = @selector(getBytes:bytesPerRow:fromRegion:mipmapLevel:);
    Method m4 = class_getInstanceMethod(c, s4);
    if (m4 && !ours(method_getImplementation(m4))) {
        GetBytes4IMP orig4 = (GetBytes4IMP)method_getImplementation(m4);
        put_hook(c, m4, s4, imp_implementationWithBlock(^(id tex, void *bytes, NSUInteger bpr, MTLRegion r, NSUInteger level) {
            GGC2KeplerAstc *i = gg_astc_depth ? nil : objc_getAssociatedObject(tex, &astcKey);
            if (!i || !bytes) { orig4(tex, s4, bytes, bpr, r, level); return; }
            gg_astc_depth++;
            read_back(tex, i, bytes, bpr, 0, r, ^(void *t, NSUInteger row, NSUInteger img) { (void)img; orig4(tex, s4, t, row, r, level); });
            gg_astc_depth--;
        }));
    }
}

// O vedere cu format ASTC a unei texturi ASTC: aceeași vedere în RGBA8 (sRGB cum cere formatul), marcată cu formatul. Altă mărime de
// bloc nu e o vedere permisă de Metal: nil, notat.
static void hook_texture_class(Class c);
static id astc_view(id tex, MTLPixelFormat pf, id (^make)(MTLPixelFormat)) {
    GGC2KeplerAstc *i = objc_getAssociatedObject(tex, &astcKey), *vi = i && is_astc(pf) ? info_for(pf) : nil;
    if (!vi) return make(pf);
    if (vi->bw != i->bw || vi->bh != i->bh) {
        alog("vedere ASTC %lux%lu ca format %lu: mărimi de bloc diferite", (unsigned long)i->bw, (unsigned long)i->bh, (unsigned long)pf);
        return nil;
    }
    id v = make(vi->outFormat);
    if (v) {
        objc_setAssociatedObject(v, &astcKey, vi, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(v, &formatKey, @(pf), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        hook_texture_class(object_getClass(v));   // o vedere de altă clasă primește aceleași cârlige
    }
    return v;
}
typedef id (*ViewIMP)(id, SEL, MTLPixelFormat) __attribute__((ns_returns_retained));
typedef id (*ViewRangeIMP)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange) __attribute__((ns_returns_retained));
typedef id (*ViewSwizzleIMP)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange, MTLTextureSwizzleChannels) __attribute__((ns_returns_retained));
static void hook_views(Class c) {
    SEL s1 = @selector(newTextureViewWithPixelFormat:), s2 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:),
        s3 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
    Method m1 = class_getInstanceMethod(c, s1), m2 = class_getInstanceMethod(c, s2), m3 = class_getInstanceMethod(c, s3);
    if (m1 && !ours(method_getImplementation(m1))) {
        ViewIMP o = (ViewIMP)method_getImplementation(m1);
        put_hook(c, m1, s1, imp_implementationWithBlock(^id(id tex, MTLPixelFormat pf) __attribute__((ns_returns_retained)) {
            return astc_view(tex, pf, ^id(MTLPixelFormat f) { return o(tex, s1, f); });
        }));
    }
    if (m2 && !ours(method_getImplementation(m2))) {
        ViewRangeIMP o = (ViewRangeIMP)method_getImplementation(m2);
        put_hook(c, m2, s2, imp_implementationWithBlock(^id(id tex, MTLPixelFormat pf, MTLTextureType type, NSRange levels, NSRange slices)
                                                         __attribute__((ns_returns_retained)) {
            return astc_view(tex, pf, ^id(MTLPixelFormat f) { return o(tex, s2, f, type, levels, slices); });
        }));
    }
    if (m3 && !ours(method_getImplementation(m3))) {   // pe Kepler: vederea cu swizzle adăugată de GGLegacyTexture (K1u)
        ViewSwizzleIMP o = (ViewSwizzleIMP)method_getImplementation(m3);
        put_hook(c, m3, s3, imp_implementationWithBlock(^id(id tex, MTLPixelFormat pf, MTLTextureType type, NSRange levels, NSRange slices,
                                                            MTLTextureSwizzleChannels sw) __attribute__((ns_returns_retained)) {
            return astc_view(tex, pf, ^id(MTLPixelFormat f) { return o(tex, s3, f, type, levels, slices, sw); });
        }));
    }
}

typedef void (*ReplaceIMP)(id, SEL, MTLRegion, NSUInteger, NSUInteger, const void *, NSUInteger, NSUInteger);
typedef void (*Replace4IMP)(id, SEL, MTLRegion, NSUInteger, const void *, NSUInteger);
static void hook_replace(Class c) {
    SEL s = @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:);
    Method m = class_getInstanceMethod(c, s);
    if (m && !ours(method_getImplementation(m))) {
        ReplaceIMP orig = (ReplaceIMP)method_getImplementation(m);
        put_hook(c, m, s, imp_implementationWithBlock(^(id tex, MTLRegion r, NSUInteger level, NSUInteger slice, const void *bytes,
                                                        NSUInteger bpr, NSUInteger bpi) {
            GGC2KeplerAstc *i = gg_astc_depth ? nil : objc_getAssociatedObject(tex, &astcKey);
            if (!i || !bytes) { orig(tex, s, r, level, slice, bytes, bpr, bpi); return; }
            uint8_t *t = decode(i, bytes, bpr, bpi, r.size);
            if (!t) return;
            gg_astc_depth++;
            orig(tex, s, r, level, slice, t, r.size.width * 4, r.size.width * 4 * r.size.height);
            gg_astc_depth--;
            free(t);
        }));
    }
    SEL s4 = @selector(replaceRegion:mipmapLevel:withBytes:bytesPerRow:);   // forma scurtă (calea WeatherMaps)
    Method m4 = class_getInstanceMethod(c, s4);
    if (m4 && !ours(method_getImplementation(m4))) {
        Replace4IMP orig4 = (Replace4IMP)method_getImplementation(m4);
        put_hook(c, m4, s4, imp_implementationWithBlock(^(id tex, MTLRegion r, NSUInteger level, const void *bytes, NSUInteger bpr) {
            GGC2KeplerAstc *i = gg_astc_depth ? nil : objc_getAssociatedObject(tex, &astcKey);
            if (!i || !bytes) { orig4(tex, s4, r, level, bytes, bpr); return; }
            uint8_t *t = decode(i, bytes, bpr, 0, r.size);
            if (!t) return;
            gg_astc_depth++;
            orig4(tex, s4, r, level, t, r.size.width * 4);
            gg_astc_depth--;
            free(t);
        }));
    }
}

static void hook_texture_class(Class c) {
    os_unfair_lock_lock(&hook_lock);
    if (!objc_getAssociatedObject(c, &hookedKey)) {
        objc_setAssociatedObject(c, &hookedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        hook_pixel_format(c);
        hook_replace(c);
        hook_get_bytes(c);
        hook_views(c);
        alog("clasa de textură %s", class_getName(c));
    }
    os_unfair_lock_unlock(&hook_lock);
}

typedef id (*NewTexIMP)(id, SEL, MTLTextureDescriptor *) __attribute__((ns_returns_retained));
static BOOL hook_new_texture(Class c) {
    SEL s = @selector(newTextureWithDescriptor:);
    Method m = class_getInstanceMethod(c, s); if (!m || ours(method_getImplementation(m))) return NO;
    NewTexIMP orig = (NewTexIMP)method_getImplementation(m);
    IMP imp = imp_implementationWithBlock(^id(id owner, MTLTextureDescriptor *td) __attribute__((ns_returns_retained)) {
        GGC2KeplerAstc *i = td && is_astc(td.pixelFormat) ? info_for(td.pixelFormat) : nil;
        if (!i) return orig(owner, s, td);
        MTLTextureDescriptor *c2 = [td copy]; c2.pixelFormat = i->outFormat;
        id t = orig(owner, s, c2);
        if (t) {
            objc_setAssociatedObject(t, &astcKey, i, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(t, &formatKey, @(td.pixelFormat), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            atomic_fetch_add_explicit(&ggTextures, 1, memory_order_relaxed);
            hook_texture_class(object_getClass(t));
        }
        return t;
    });
    os_unfair_lock_lock(&hook_lock);
    put_hook(c, m, s, imp);
    os_unfair_lock_unlock(&hook_lock);
    return YES;
}

// Copia decodată stă într-un buffer partajat nou, ținut în viață cu encoderul.
static id<MTLBuffer> decoded_buffer(id enc, id<MTLBuffer> src, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize size, GGC2KeplerAstc *i) {
    const uint8_t *p = src.contents;
    if (!p) { alog("blit ASTC dintr-un buffer fără conținut CPU"); return nil; }
    uint8_t *t = decode(i, p + off, bpr, bpi, size); if (!t) return nil;
    NSUInteger len = size.width * 4 * size.height * MAX(size.depth, (NSUInteger)1);
    id<MTLBuffer> b = [src.device newBufferWithBytes:t length:len options:MTLResourceStorageModeShared];
    free(t);
    NSMutableArray *temps = objc_getAssociatedObject(enc, &tempsKey);
    if (!temps) { temps = [NSMutableArray new]; objc_setAssociatedObject(enc, &tempsKey, temps, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
    if (b) [temps addObject:b];
    return b;
}
// Citire înapoi prin blit: GPU-ul copiază texelii RGBA8 într-un buffer al nostru, iar handlerul de terminare al command buffer-ului îi
// codează în bufferul apelantului. Refuzată (notat, nimic copiat) fără codare, fără conținut CPU la destinație sau fără command buffer.
static void blit_read_back(id enc, id<MTLTexture> tex, MTLSize size, id<MTLBuffer> dst, NSUInteger off, NSUInteger bpr, NSUInteger bpi,
                           GGC2KeplerAstc *i, void (^copy)(id<MTLBuffer> tmp, NSUInteger row, NSUInteger img)) {
    uint8_t *p = dst.contents;
    SEL getcb = sel_registerName("commandBuffer");
    id<MTLCommandBuffer> cb = [enc respondsToSelector:getcb] ? ((id (*)(id, SEL))objc_msgSend)(enc, getcb) : nil;
    if (!can_encode(i) || !p || !cb) {
        refuse("blit", i, !can_encode(i) ? why_not_encode(i) : !p ? "destinație fără conținut CPU" : "fără command buffer");
        return;
    }
    NSUInteger depth = MAX(size.depth, (NSUInteger)1), row = size.width * 4, img = row * size.height;
    id<MTLBuffer> tmp = [tex.device newBufferWithLength:img * depth options:MTLResourceStorageModeShared];
    if (!tmp) return;
    copy(tmp, row, img);
    [cb addCompletedHandler:^(id<MTLCommandBuffer> b) {
        if (b.status == MTLCommandBufferStatusCompleted && !encode(i, tmp.contents, size, p + off, bpr, bpi)) refuse("blit", i, "necodat");
        (void)dst;   // destinația rămâne în viață până primește blocurile
    }];
}

typedef void (*BlitIMP)(id, SEL, id, NSUInteger, NSUInteger, NSUInteger, MTLSize, id, NSUInteger, NSUInteger, MTLOrigin);
typedef void (*BlitOptIMP)(id, SEL, id, NSUInteger, NSUInteger, NSUInteger, MTLSize, id, NSUInteger, NSUInteger, MTLOrigin, MTLBlitOption);
typedef void (*ToBufferIMP)(id, SEL, id, NSUInteger, NSUInteger, MTLOrigin, MTLSize, id, NSUInteger, NSUInteger, NSUInteger);
typedef void (*ToBufferOptIMP)(id, SEL, id, NSUInteger, NSUInteger, MTLOrigin, MTLSize, id, NSUInteger, NSUInteger, NSUInteger, MTLBlitOption);
static SEL sUp1, sUp2, sDown1, sDown2;

// Agață metoda M din lista proprie a unei clase de encoder blit (o dată pe metodă). Întoarce 1 dacă a agățat.
static int hook_blit_method(Method m) {
    SEL s = method_getName(m);
    IMP cur = method_getImplementation(m);
    if (ours(cur)) return 0;
    IMP imp = NULL;
    if (sel_isEqual(s, sUp1)) {
        BlitIMP o = (BlitIMP)cur;
        imp = imp_implementationWithBlock(^(id enc, id<MTLBuffer> buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize size,
                                            id<MTLTexture> tex, NSUInteger slice, NSUInteger level, MTLOrigin org) {
            GGC2KeplerAstc *i = tex && !gg_astc_depth ? objc_getAssociatedObject(tex, &astcKey) : nil;
            if (!i) { o(enc, s, buf, off, bpr, bpi, size, tex, slice, level, org); return; }
            id<MTLBuffer> d = decoded_buffer(enc, buf, off, bpr, bpi, size, i);
            if (!d) return;
            gg_astc_depth++;
            o(enc, s, d, 0, size.width * 4, size.width * 4 * size.height, size, tex, slice, level, org);
            gg_astc_depth--;
        });
    } else if (sel_isEqual(s, sUp2)) {
        BlitOptIMP o = (BlitOptIMP)cur;
        imp = imp_implementationWithBlock(^(id enc, id<MTLBuffer> buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLSize size,
                                            id<MTLTexture> tex, NSUInteger slice, NSUInteger level, MTLOrigin org, MTLBlitOption opt) {
            GGC2KeplerAstc *i = tex && !gg_astc_depth ? objc_getAssociatedObject(tex, &astcKey) : nil;
            if (!i) { o(enc, s, buf, off, bpr, bpi, size, tex, slice, level, org, opt); return; }
            id<MTLBuffer> d = decoded_buffer(enc, buf, off, bpr, bpi, size, i);
            if (!d) return;
            gg_astc_depth++;
            o(enc, s, d, 0, size.width * 4, size.width * 4 * size.height, size, tex, slice, level, org, opt);
            gg_astc_depth--;
        });
    } else if (sel_isEqual(s, sDown1)) {
        ToBufferIMP o = (ToBufferIMP)cur;
        imp = imp_implementationWithBlock(^(id enc, id<MTLTexture> tex, NSUInteger slice, NSUInteger level, MTLOrigin org, MTLSize size,
                                            id<MTLBuffer> buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi) {
            GGC2KeplerAstc *i = tex && !gg_astc_depth ? objc_getAssociatedObject(tex, &astcKey) : nil;
            if (!i) { o(enc, s, tex, slice, level, org, size, buf, off, bpr, bpi); return; }
            gg_astc_depth++;
            blit_read_back(enc, tex, size, buf, off, bpr, bpi, i, ^(id<MTLBuffer> tmp, NSUInteger row, NSUInteger img) {
                o(enc, s, tex, slice, level, org, size, tmp, 0, row, img); });
            gg_astc_depth--;
        });
    } else if (sel_isEqual(s, sDown2)) {
        ToBufferOptIMP o = (ToBufferOptIMP)cur;
        imp = imp_implementationWithBlock(^(id enc, id<MTLTexture> tex, NSUInteger slice, NSUInteger level, MTLOrigin org, MTLSize size,
                                            id<MTLBuffer> buf, NSUInteger off, NSUInteger bpr, NSUInteger bpi, MTLBlitOption opt) {
            GGC2KeplerAstc *i = tex && !gg_astc_depth ? objc_getAssociatedObject(tex, &astcKey) : nil;
            if (!i) { o(enc, s, tex, slice, level, org, size, buf, off, bpr, bpi, opt); return; }
            gg_astc_depth++;
            blit_read_back(enc, tex, size, buf, off, bpr, bpi, i, ^(id<MTLBuffer> tmp, NSUInteger row, NSUInteger img) {
                o(enc, s, tex, slice, level, org, size, tmp, 0, row, img, opt); });
            gg_astc_depth--;
        });
    }
    if (!imp) return 0;
    remember(imp);
    method_setImplementation(m, imp);
    return 1;
}

// Cu cârligele de mai sus dispozitivul suportă texturi ASTC, deci o spune. Doar dacă libate poate decoda și doar pe clasa dispozitivului
// din imaginea driverului.
static void claim_astc(Class device) {
    SEL s = sel_registerName("isASTCPixelFormatsSupported");   // SPI, nu e în antetele SDK
    Method m = class_getInstanceMethod(device, s);
    IMP yes = imp_implementationWithBlock(^BOOL(id d) { (void)d; return YES; });
    if (!class_addMethod(device, s, yes, m ? method_getTypeEncoding(m) : "c16@0:8")) method_setImplementation(class_getInstanceMethod(device, s), yes);
}

static BOOL conforms(Class k, Protocol *p) {
    for (Class c = k; c; c = class_getSuperclass(c)) if (class_conformsToProtocol(c, p)) return YES;
    return NO;
}

static _Atomic int ggAstcState;   // 0 neinstalat, 1 în lucru, 2 instalat, 3 fără driver, 4 fără decodor
static _Atomic unsigned ggDevices, ggHeaps, ggBlits;

static int install_image(const char *image) {
    // libate e legată slab (-weak-late): fără ea biblioteca se încarcă mai departe, doar fără ASTC
    if (!dlsym(RTLD_DEFAULT, "at_encoder_create") || !dlsym(RTLD_DEFAULT, "at_encoder_decompress_texels")) {
        alog("libate lipsește; dispozitivul rămâne fără ASTC");
        return 4;
    }
    if (!info_for(MTLPixelFormatASTC_4x4_LDR) || !info_for(MTLPixelFormatASTC_8x8_LDR)) {
        alog("libate nu poate decoda; dispozitivul rămâne fără ASTC");
        return 4;
    }
    sUp1 = @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:);
    sUp2 = @selector(copyFromBuffer:sourceOffset:sourceBytesPerRow:sourceBytesPerImage:sourceSize:toTexture:destinationSlice:destinationLevel:destinationOrigin:options:);
    sDown1 = @selector(copyFromTexture:sourceSlice:sourceLevel:sourceOrigin:sourceSize:toBuffer:destinationOffset:destinationBytesPerRow:destinationBytesPerImage:);
    sDown2 = @selector(copyFromTexture:sourceSlice:sourceLevel:sourceOrigin:sourceSize:toBuffer:destinationOffset:destinationBytesPerRow:destinationBytesPerImage:options:);
    SEL sNew = @selector(newTextureWithDescriptor:);
    Protocol *pDev = @protocol(MTLDevice), *pHeap = @protocol(MTLHeap);
    unsigned n = 0, dev = 0, heap = 0, blit = 0;
    const char **names = objc_copyClassNamesForImage(image, &n);
    for (unsigned k = 0; names && k < n; k++) {
        Class c = objc_getClass(names[k]);
        if (!c) continue;
        if (class_getInstanceMethod(c, sNew)) {
            if (conforms(c, pDev)) { if (hook_new_texture(c)) { claim_astc(c); dev++; } }
            else if (conforms(c, pHeap)) { if (hook_new_texture(c)) heap++; }
        }
        unsigned mc = 0; Method *ml = class_copyMethodList(c, &mc);
        int hooked = 0;
        os_unfair_lock_lock(&hook_lock);
        for (unsigned j = 0; ml && j < mc; j++) hooked |= hook_blit_method(ml[j]);
        os_unfair_lock_unlock(&hook_lock);
        free(ml);
        if (hooked) blit++;
    }
    free(names);
    atomic_store(&ggDevices, dev); atomic_store(&ggHeaps, heap); atomic_store(&ggBlits, blit);
    alog("instalat: dispozitive=%u heap=%u clase-blit=%u codare=%s", dev, heap, blit, cpu_avx() ? "da" : "nu (fără AVX)");
    return dev ? 2 : 3;
}

static const char *driver_image(void) {
    static const char kTail[] = GG_DRIVER_TAIL;
    void *h = dlopen("/System/Library/Extensions" GG_DRIVER_TAIL, RTLD_NOW | RTLD_GLOBAL | RTLD_NOLOAD);
    if (!h) h = dlopen("/System/Library/Extensions" GG_DRIVER_TAIL, RTLD_NOW | RTLD_GLOBAL);
    if (!h) return NULL;
    for (uint32_t i = 0, n = _dyld_image_count(); i < n; i++) {
        const char *p = _dyld_get_image_name(i);
        size_t lp = p ? strlen(p) : 0, lt = sizeof kTail - 1;
        if (lp >= lt && strcmp(p + lp - lt, kTail) == 0) return p;
    }
    return NULL;
}

// Întoarce starea: 2 instalat, 3 fără driver GeForce (sau fără clasă de dispozitiv), 4 fără decodor libate.
GG_PUBLIC int gg_legacy_astc_install(void) {
    int e = 0;
    if (!atomic_compare_exchange_strong(&ggAstcState, &e, 1)) return atomic_load(&ggAstcState);
    const char *image = driver_image();
    int r = image ? install_image(image) : 3;
    atomic_store(&ggAstcState, r);
    return r;
}
GG_PUBLIC unsigned gg_legacy_astc_stats(unsigned *textures, unsigned *uploads, unsigned *refused) {
    if (textures) *textures = atomic_load(&ggTextures);
    if (uploads) *uploads = atomic_load(&ggUploads);
    if (refused) *refused = atomic_load(&ggRefused);
    return atomic_load(&ggDevices) | atomic_load(&ggHeaps) << 8 | atomic_load(&ggBlits) << 16;
}

#ifdef GG_ASTC_TEST
// Doar pentru proba de pe iMac (obiect separat, nu intră în bibliotecă): instalarea pe imaginea driverului GPU-ului gazdă și agățarea
// explicită a unei clase de textură (cazul subclasei care cheamă superclasa).
int gg_legacy_astc_install_image(const char *image) {
    int e = 0;
    if (!atomic_compare_exchange_strong(&ggAstcState, &e, 1)) return atomic_load(&ggAstcState);
    int r = install_image(image);
    atomic_store(&ggAstcState, r);
    return r;
}
void gg_legacy_astc_hook_class(Class c) { hook_texture_class(c); }
#endif
