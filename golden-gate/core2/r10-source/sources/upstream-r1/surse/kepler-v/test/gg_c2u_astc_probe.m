// GG-C2U-05 (CORE2) · proba pe iMac a modulului GGLegacyAstc.m (K1v), pe GPU-ul gazdă, care nici el nu are ASTC.
// Se leagă de libggastc-test.dylib (GGLegacyAstc.m cu -DGG_ASTC_TEST, bibliotecă separată ca în producție) și se instalează pe imaginea driverului GPU-ului gazdă, ca pe GeForceMTLDriver pe P5Q.
// Fiecare bloc este un bloc void-extent de o singură culoare (255 64 0 255); un caz trece când toți texelii eșantionați pe GPU au culoarea.
//   C   răspunsul isASTCPixelFormatsSupported înainte și după instalare
//   R8  ASTC 8x8 512x512 Managed, formatul raportat aplicației = 212, urcare cu replaceRegion forma scurtă (calea WeatherMaps)
//   B8  ASTC 8x8, urcare prin blit copyFromBuffer:...options:
//   R4  ASTC 4x4 256x256 (norii VFX), forma scurtă
//   L4  ASTC 4x4, forma lungă replaceRegion:...slice:withBytes:bytesPerRow:bytesPerImage:
//   R6  ASTC 6x6 240x240 (norii VFX), doar decodare
//   V8  vedere ASTC 8x8 a texturii R8: format raportat 212, aceiași texeli
//   S8  subclasă care cheamă metoda superclasei, agățată și ea: urcarea se decodează o singură dată (garda pe fir)
//   G8  citire înapoi getBytes (cere AVX): blocurile primite, decodate din nou, dau culoarea (±2)
//   P   o textură RGBA8 obișnuită rămâne RGBA8 (70)
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <AppleTextureEncoder.h>

int gg_legacy_astc_install_image(const char *image);
void gg_legacy_astc_hook_class(Class c);
unsigned gg_legacy_astc_stats(unsigned *textures, unsigned *uploads, unsigned *refused);

static int pass, fail;
static void result(const char *c, BOOL ok, NSString *detail) {
    printf("GG_C2U_05_PROBA %s %s %s\n", c, ok ? "PASS" : "FAIL", detail.UTF8String);
    if (ok) pass++; else fail++;
}

static NSData *payload(NSUInteger w, NSUInteger h, NSUInteger bw, NSUInteger bh) {
    NSUInteger n = ((w + bw - 1) / bw) * ((h + bh - 1) / bh);
    NSMutableData *d = [NSMutableData dataWithLength:n * 16];
    uint8_t *p = d.mutableBytes;
    for (NSUInteger b = 0; b < n; b++) {
        uint64_t lo = 0xFFFFFFFFFFFFFDFCull, hi = 0xFFFF00004040FFFFull;   // void extent, RGBA16 FFFF 4040 0000 FFFF
        memcpy(p + b * 16, &lo, 8); memcpy(p + b * 16 + 8, &hi, 8);
    }
    return d;
}

static id<MTLComputePipelineState> g_ps;
static NSUInteger sampled(id<MTLDevice> d, id<MTLCommandQueue> q, id<MTLTexture> t, NSUInteger w, NSUInteger h) {
    if (!t) return 0;
    if (!g_ps) {
        NSError *e = nil;
        id<MTLLibrary> lib = [d newLibraryWithSource:@"#include <metal_stdlib>\nusing namespace metal;\n"
            "kernel void k(texture2d<float, access::sample> t [[texture(0)]], device uchar4 *o [[buffer(0)]], constant uint &w [[buffer(1)]],\n"
            "              uint2 g [[thread_position_in_grid]]) {\n"
            "  if (g.x >= t.get_width() || g.y >= t.get_height()) return;\n"
            "  constexpr sampler s(coord::pixel, filter::nearest); o[g.y * w + g.x] = uchar4(round(saturate(t.sample(s, float2(g) + 0.5)) * 255.0)); }\n"
            options:nil error:&e];
        g_ps = lib ? [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"k"] error:&e] : nil;
        if (!g_ps) { printf("GG_C2U_05_PROBA kernel FAIL %s\n", e.localizedDescription.UTF8String); exit(1); }
    }
    id<MTLBuffer> out = [d newBufferWithLength:w * h * 4 options:MTLResourceStorageModeShared];
    memset(out.contents, 0xEE, out.length);
    uint32_t w32 = (uint32_t)w;
    id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLComputeCommandEncoder> ce = [cb computeCommandEncoder];
    [ce setComputePipelineState:g_ps]; [ce setTexture:t atIndex:0]; [ce setBuffer:out offset:0 atIndex:0]; [ce setBytes:&w32 length:4 atIndex:1];
    [ce dispatchThreads:MTLSizeMake(w, h, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)]; [ce endEncoding];
    [cb commit]; [cb waitUntilCompleted];
    const uint8_t *p = out.contents; NSUInteger n = 0;
    for (NSUInteger i = 0; i < w * h; i++) n += p[4 * i] == 255 && p[4 * i + 1] == 64 && p[4 * i + 2] == 0 && p[4 * i + 3] == 255;
    return n;
}

static MTLTextureDescriptor *desc(MTLPixelFormat pf, NSUInteger w, NSUInteger h) {
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:pf width:w height:h mipmapped:NO];
    td.usage = MTLTextureUsageShaderRead; td.storageMode = MTLStorageModeManaged;
    return td;
}

static int claim(id d) {
    SEL s = sel_registerName("isASTCPixelFormatsSupported");
    return [d respondsToSelector:s] ? ((BOOL (*)(id, SEL))objc_msgSend)(d, s) : -1;
}

// subclasa de la cazul S8: forma lungă a urcării cheamă implementarea superclasei
typedef void (*ReplaceIMP)(id, SEL, MTLRegion, NSUInteger, NSUInteger, const void *, NSUInteger, NSUInteger);
static Class make_sub(Class base) {
    Class sub = objc_allocateClassPair(base, "GGC2U05ProbeTextureSubclass", 0);
    SEL s = @selector(replaceRegion:mipmapLevel:slice:withBytes:bytesPerRow:bytesPerImage:);
    Method m = class_getInstanceMethod(base, s);
    ReplaceIMP sup = (ReplaceIMP)method_getImplementation(m);
    class_addMethod(sub, s, imp_implementationWithBlock(^(id t, MTLRegion r, NSUInteger l, NSUInteger sl, const void *b, NSUInteger bpr, NSUInteger bpi) {
        sup(t, s, r, l, sl, b, bpr, bpi);
    }), method_getTypeEncoding(m));
    objc_registerClassPair(sub);
    return sub;
}

int main(void) { @autoreleasepool {
    id<MTLDevice> d = MTLCreateSystemDefaultDevice(); id<MTLCommandQueue> q = [d newCommandQueue];
    const char *image = class_getImageName(object_getClass(d));
    printf("GG_C2U_05_PROBA gazda %s · %s · %s\n", d.name.UTF8String, class_getName(object_getClass(d)), image ? image : "?");
    int before = claim(d);
    int st = image ? gg_legacy_astc_install_image(image) : -1;
    unsigned cls = gg_legacy_astc_stats(NULL, NULL, NULL);
    printf("GG_C2U_05_PROBA instalare stare=%d dispozitive=%u heap=%u clase-blit=%u\n", st, cls & 0xff, (cls >> 8) & 0xff, cls >> 16);
    int after = claim(d);
    result("C", st == 2 && after == 1 && (cls >> 16) > 0, [NSString stringWithFormat:@"isASTCPixelFormatsSupported %d -> %d", before, after]);

    NSData *p8 = payload(512, 512, 8, 8), *p4 = payload(256, 256, 4, 4), *p6 = payload(240, 240, 6, 6);
    id<MTLTexture> r8 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_8x8_LDR, 512, 512)];
    BOOL up = r8.pixelFormat == MTLPixelFormatASTC_8x8_LDR;   // garda WeatherMaps
    if (up) [r8 replaceRegion:MTLRegionMake2D(0, 0, 512, 512) mipmapLevel:0 withBytes:p8.bytes bytesPerRow:64 * 16];
    NSUInteger n = sampled(d, q, r8, 512, 512);
    result("R8", up && n == 512 * 512, [NSString stringWithFormat:@"raportat %lu texeli %lu/%d", (unsigned long)r8.pixelFormat, (unsigned long)n, 512 * 512]);

    id<MTLTexture> b8 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_8x8_LDR, 512, 512)];
    id<MTLBuffer> src = [d newBufferWithBytes:p8.bytes length:p8.length options:MTLResourceStorageModeShared];
    { id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
      [be copyFromBuffer:src sourceOffset:0 sourceBytesPerRow:64 * 16 sourceBytesPerImage:p8.length sourceSize:MTLSizeMake(512, 512, 1)
               toTexture:b8 destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0) options:MTLBlitOptionNone];
      [be endEncoding]; [cb commit]; [cb waitUntilCompleted]; }
    n = sampled(d, q, b8, 512, 512);
    result("B8", n == 512 * 512, [NSString stringWithFormat:@"texeli %lu/%d", (unsigned long)n, 512 * 512]);

    id<MTLTexture> r4 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_4x4_LDR, 256, 256)];
    [r4 replaceRegion:MTLRegionMake2D(0, 0, 256, 256) mipmapLevel:0 withBytes:p4.bytes bytesPerRow:64 * 16];
    n = sampled(d, q, r4, 256, 256);
    result("R4", r4.pixelFormat == MTLPixelFormatASTC_4x4_LDR && n == 256 * 256, [NSString stringWithFormat:@"raportat %lu texeli %lu/%d", (unsigned long)r4.pixelFormat, (unsigned long)n, 256 * 256]);

    id<MTLTexture> l4 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_4x4_LDR, 256, 256)];
    [l4 replaceRegion:MTLRegionMake2D(0, 0, 256, 256) mipmapLevel:0 slice:0 withBytes:p4.bytes bytesPerRow:64 * 16 bytesPerImage:p4.length];
    n = sampled(d, q, l4, 256, 256);
    result("L4", n == 256 * 256, [NSString stringWithFormat:@"texeli %lu/%d", (unsigned long)n, 256 * 256]);

    id<MTLTexture> r6 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_6x6_LDR, 240, 240)];
    [r6 replaceRegion:MTLRegionMake2D(0, 0, 240, 240) mipmapLevel:0 withBytes:p6.bytes bytesPerRow:40 * 16];
    n = sampled(d, q, r6, 240, 240);
    result("R6", r6.pixelFormat == MTLPixelFormatASTC_6x6_LDR && n == 240 * 240, [NSString stringWithFormat:@"raportat %lu texeli %lu/%d", (unsigned long)r6.pixelFormat, (unsigned long)n, 240 * 240]);

    id<MTLTexture> v8 = [r8 newTextureViewWithPixelFormat:MTLPixelFormatASTC_8x8_LDR];
    n = sampled(d, q, v8, 512, 512);
    result("V8", v8 && v8.pixelFormat == MTLPixelFormatASTC_8x8_LDR && n == 512 * 512,
           [NSString stringWithFormat:@"vedere %s raportat %lu texeli %lu/%d", v8 ? "da" : "nil", (unsigned long)v8.pixelFormat, (unsigned long)n, 512 * 512]);

    id<MTLTexture> s8 = [d newTextureWithDescriptor:desc(MTLPixelFormatASTC_8x8_LDR, 512, 512)];
    Class sub = s8 ? make_sub(object_getClass(s8)) : Nil;
    if (sub) { object_setClass(s8, sub); gg_legacy_astc_hook_class(sub); }
    [s8 replaceRegion:MTLRegionMake2D(0, 0, 512, 512) mipmapLevel:0 slice:0 withBytes:p8.bytes bytesPerRow:64 * 16 bytesPerImage:p8.length];
    n = sampled(d, q, s8, 512, 512);
    result("S8", sub && n == 512 * 512, [NSString stringWithFormat:@"texeli %lu/%d (o singură decodare)", (unsigned long)n, 512 * 512]);

    NSMutableData *back = [NSMutableData dataWithLength:p8.length];
    memset(back.mutableBytes, 0xAB, back.length);
    [r8 getBytes:back.mutableBytes bytesPerRow:64 * 16 bytesPerImage:back.length fromRegion:MTLRegionMake2D(0, 0, 512, 512) mipmapLevel:0 slice:0];
    NSUInteger g = 0;
    at_encoder_t enc = at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_8x8_ldr, at_alpha_not_premultiplied, NULL);
    uint8_t *tex = malloc(512 * 512 * 4);
    if (enc && tex) {
        at_block_buffer_t sb = { back.mutableBytes, 64 * 16, back.length };
        at_texel_region_t dr = { tex, { 512, 512, 1 }, 512 * 4, 512 * 512 * 4 };
        if (at_encoder_decompress_texels(enc, &sb, &dr, at_flags_default) == at_error_success)
            for (NSUInteger i = 0; i < 512 * 512; i++)   // codorul poate rotunji cu o unitate sau două
                g += tex[4 * i] >= 253 && abs((int)tex[4 * i + 1] - 64) <= 2 && tex[4 * i + 2] <= 2 && tex[4 * i + 3] >= 253;
    }
    free(tex);
    result("G8", g == 512 * 512, [NSString stringWithFormat:@"texeli după recodare %lu/%d", (unsigned long)g, 512 * 512]);

    id<MTLTexture> plain = [d newTextureWithDescriptor:[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:4 height:4 mipmapped:NO]];
    result("P", plain.pixelFormat == MTLPixelFormatRGBA8Unorm, [NSString stringWithFormat:@"raportat %lu", (unsigned long)plain.pixelFormat]);

    unsigned t = 0, u = 0, rf = 0; gg_legacy_astc_stats(&t, &u, &rf);
    printf("GG_C2U_05_PROBA statistici texturi=%u urcari=%u refuzuri=%u\n", t, u, rf);
    printf("GG_C2U_05_PROBA_TOTAL pass=%d fail=%d\n", pass, fail);
    return fail ? 1 : 0;
} }
