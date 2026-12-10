// GG-VREME-R4: proba privată a bibliotecii K1g (K1f-ds4 + GG-LEGACY-METAL-TEXVIEW r1 + GG-LEGACY-METAL-ASTC r2), încărcată în acest
// program de test (nu în Vremea, nu instalată). Pe fiecare GPU (GT 650M și HD 4000):
//   armarea: poarta veche (0) rămâne doar pentru Vremea; modul sistemic (2) armează în orice proces;
//   K1g-b ASTC: dala încărcată pe toate drumurile (replaceRegion 4/6 argumente, blit simplu / din commandBuffer fără reținere /
//     din encoderul cu descriptor, copierea între texturi, textura din MTLBuffer, textura din MTLHeap)
//     și citită în shader, comparată exact cu decodarea de referință; sRGB 194 → RGBA8 sRGB; o textură RGBA8 obișnuită neatinsă;
//   K1g-a vederi cu 5 argumente: rampa ColorRamps (K1d), R32Float 1D (55), RGBA16Float 2D (115), RGBA8 felie din 2DArray (70),
//     citite prin blit și comparate exact; swizzle neidentitate: fără excepție (nil pe GeForce, restrâns).
// Compilat fără ARC. Liniile GG_* ale bibliotecii apar în stderr cu GG_DIAG_STDERR=1.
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
static int fails = 0, infos = 0;
static void res(const char *gpu, const char *what, int r) {   // r: 1 PASS, 0 FAIL, 2 INFO
  printf("K1G   %-4s %s: %s\n", r == 1 ? "PASS" : r == 2 ? "INFO" : "FAIL", what, gpu); if (r == 0) fails++; if (r == 2) infos++;
}
static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint8_t *want) {
  if (!t) return 0; if (!p) return 0;
  id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(N/16, N/16, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  int ok = cb.error == nil && memcmp(b.contents, want, N*N*4) == 0;
  if (!ok) { const uint8_t *g = b.contents; printf("K1G         primul pixel: %02x%02x%02x%02x (așteptat %02x%02x%02x%02x)%s\n", g[0],g[1],g[2],g[3], want[0],want[1],want[2],want[3], cb.error ? " eroare GPU" : ""); }
  [b release]; [q release];
  return ok;
}
// citește o textură (felia 0, nivelul 0) prin blit într-un buffer și compară cu datele așteptate
static int viaBlit(id<MTLDevice> d, id<MTLTexture> t, NSUInteger w, NSUInteger h, NSUInteger bpp, const void *want) {
  if (!t) return 0;
  NSUInteger len = w * h * bpp;
  id<MTLBuffer> b = [d newBufferWithLength:len options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, len);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
  [e copyFromTexture:t sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(w, h, 1) toBuffer:b destinationOffset:0 destinationBytesPerRow:w * bpp destinationBytesPerImage:len];
  [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  int ok = cb.error == nil && memcmp(b.contents, want, len) == 0;
  [b release]; [q release];
  return ok;
}
static id<MTLTexture> astcTex(id<MTLDevice> d, MTLStorageMode sm, MTLPixelFormat f) {
  MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:N height:N mipmapped:NO];
  td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView; td.storageMode = sm;
  return [d newTextureWithDescriptor:td];
}
static void blitUp(id<MTLDevice> d, id<MTLBuffer> up, id<MTLTexture> t, int how) {   // 0 simplu, 1 fără reținere, 2 encoder cu descriptor
  id<MTLCommandQueue> q = [d newCommandQueue];
  id<MTLCommandBuffer> cb = how == 1 ? [q commandBufferWithUnretainedReferences] : [q commandBuffer];
  id<MTLBlitCommandEncoder> be = how == 2 && [(id)cb respondsToSelector:@selector(blitCommandEncoderWithDescriptor:)]
      ? [cb blitCommandEncoderWithDescriptor:[MTLBlitPassDescriptor blitPassDescriptor]] : [cb blitCommandEncoder];
  [be copyFromBuffer:up sourceOffset:0 sourceBytesPerRow:(N/8)*16 sourceBytesPerImage:(N/8)*(N/8)*16 sourceSize:MTLSizeMake(N, N, 1)
           toTexture:t destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
  [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
  [q release];
}

int main(int argc, char **argv) { @autoreleasepool {
  if (argc < 2) return 2;
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("K1G nu pot încărca biblioteca: %s\nK1G REZULTAT FAIL\n", dlerror()); return 1; }
  int (*inst)(int) = (int (*)(int))dlsym(h, "gg_hao_weather_ramp_install");
  void (*st)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_weather_astc_stats");
  void (*kst)(unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_k1g_astc_stats");
  void (*vst)(unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_texview_stats");
  if (!inst || !st || !kst || !vst) { printf("K1G lipsesc exporturile K1g\nK1G REZULTAT FAIL\n"); return 1; }
  int g0 = inst(0); printf("K1G poarta veche (0) în alt proces decât Vremea: %d (așteptat 3) %s\n", g0, g0 == 3 ? "PASS" : "FAIL"); fails += g0 != 3;
  int g2 = inst(2); printf("K1G armare sistemică (2) în acest proces: %d (așteptat 2) %s\n", g2, g2 == 2 ? "PASS" : "FAIL"); fails += g2 != 2;
  void *ate = dlopen("/usr/lib/libate.dylib", RTLD_NOW | RTLD_LOCAL);
  __typeof__(&at_encoder_create) pC = ate ? dlsym(ate, "at_encoder_create") : NULL;
  __typeof__(&at_encoder_compress_texels) pK = ate ? dlsym(ate, "at_encoder_compress_texels") : NULL;
  __typeof__(&at_encoder_decompress_texels) pD = ate ? dlsym(ate, "at_encoder_decompress_texels") : NULL;
  if (!pC || !pK || !pD) { printf("K1G libate lipsește\nK1G REZULTAT FAIL\n"); return 1; }
  uint8_t *rgba = malloc(N*N*4), *ref = malloc(N*N*4), *blocks = calloc(1, (N/8)*(N/8)*16);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) {
    uint8_t *p = rgba + (y*N + x)*4; int r2 = (x-256)*(x-256) + (y-256)*(y-256);
    p[0] = (uint8_t)(x/2); p[1] = (uint8_t)(r2 < 160*160 ? 200 : y/2); p[2] = (uint8_t)((x^y) & 0x3F ? 64 : 255); p[3] = (uint8_t)(r2 < 200*200 ? 255 : (x+y)/4); }
  at_encoder_t enc = pC(GG_AT_TEXEL, GG_AT_ALPHA, GG_AT_BLOCK, GG_AT_ALPHA, NULL);
  at_texel_region_t src = { .texels = rgba, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  at_block_buffer_t blk = { .blocks = blocks, .rowBytes = (N/8)*16, .sliceBytes = (N/8)*(N/8)*16 };
  at_texel_region_t dst = { .texels = ref, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  if (!enc || (double)pK(enc, &src, &blk, 0.01f, (at_flags_t)0) < 0 || (long)pD(enc, &blk, &dst, (at_flags_t)0) < 0) { printf("K1G dala de referință a eșuat\nK1G REZULTAT FAIL\n"); return 1; }
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) {
    const char *g = d.name.UTF8String;
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLComputePipelineState> pr = lib ? [d newComputePipelineStateWithFunction:[[lib newFunctionWithName:@"rd"] autorelease] error:&err] : nil;
    IMP cur = class_getMethodImplementation(object_getClass(d), @selector(newTextureWithDescriptor:));
    Dl_info di = {0}; dladdr((const void *)cur, &di);
    BOOL armed = di.dli_fname && strstr(di.dli_fname, strrchr(argv[1], '/')) != NULL;
    printf("K1G GPU %s (%s): newTextureWithDescriptor: %s\n", g, object_getClassName(d), armed ? "emulat de K1g" : "NEEMULAT");
    if (!armed) { res(g, "armare pe acest GPU", 0); continue; }
    if (!pr) res(g, "shaderul de citire", 0);
    id<MTLBuffer> up = [d newBufferWithBytes:blocks length:(N/8)*(N/8)*16 options:MTLResourceStorageModeShared];
    // --- K1g-b: ASTC pe toate drumurile
    id<MTLTexture> t1 = astcTex(d, MTLStorageModeManaged, (MTLPixelFormat)212);
    [t1 replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:blocks bytesPerRow:(N/8)*16];
    printf("K1G   textura 212: clasa %s, format real %lu\n", t1 ? object_getClassName(t1) : "-", (unsigned long)t1.pixelFormat);
    res(g, "ASTC replaceRegion 4 argumente (Managed)", viaShader(d, pr, t1, ref));
    id<MTLTexture> t2 = astcTex(d, MTLStorageModeManaged, (MTLPixelFormat)212);
    [t2 replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 slice:0 withBytes:blocks bytesPerRow:(N/8)*16 bytesPerImage:(N/8)*(N/8)*16];
    res(g, "ASTC replaceRegion 6 argumente (Managed)", viaShader(d, pr, t2, ref));
    id<MTLTexture> t3 = astcTex(d, MTLStorageModePrivate, (MTLPixelFormat)212); blitUp(d, up, t3, 0);
    res(g, "ASTC blit simplu (Private)", viaShader(d, pr, t3, ref));
    id<MTLTexture> t4 = astcTex(d, MTLStorageModePrivate, (MTLPixelFormat)212); blitUp(d, up, t4, 1);
    res(g, "ASTC blit din commandBuffer fără reținere (Private)", viaShader(d, pr, t4, ref));
    id<MTLTexture> t5 = astcTex(d, MTLStorageModePrivate, (MTLPixelFormat)212); blitUp(d, up, t5, 2);
    res(g, "ASTC blit din encoderul cu descriptor (Private)", viaShader(d, pr, t5, ref));
    id<MTLTexture> v6 = [t1 newTextureViewWithPixelFormat:(MTLPixelFormat)212];
    res(g, "ASTC vedere 212", viaShader(d, pr, v6, ref));
    id<MTLTexture> t8 = astcTex(d, MTLStorageModePrivate, (MTLPixelFormat)212);
    { id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
      [be copyFromTexture:t1 sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(N, N, 1) toTexture:t8 destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
      [be endEncoding]; [cb commit]; [cb waitUntilCompleted]; [q release]; }
    res(g, "ASTC copiere între texturi", viaShader(d, pr, t8, ref));
    id<MTLBuffer> bb = [d newBufferWithBytes:blocks length:(N/8)*(N/8)*16 options:MTLResourceStorageModeManaged];
    MTLTextureDescriptor *bd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:(MTLPixelFormat)212 width:N height:N mipmapped:NO];
    bd.usage = MTLTextureUsageShaderRead; bd.storageMode = MTLStorageModeManaged;
    id<MTLTexture> t9 = [bb newTextureWithDescriptor:bd offset:0 bytesPerRow:(N/8)*16];
    res(g, "ASTC textură din MTLBuffer (Managed)", viaShader(d, pr, t9, ref));
    MTLHeapDescriptor *hd = [MTLHeapDescriptor new]; hd.size = 8u << 20; hd.storageMode = MTLStorageModePrivate;
    id<MTLHeap> heap = [d newHeapWithDescriptor:hd]; [hd release];
    MTLTextureDescriptor *pd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:(MTLPixelFormat)212 width:N height:N mipmapped:NO];
    pd.usage = MTLTextureUsageShaderRead; pd.storageMode = MTLStorageModePrivate;
    id<MTLTexture> t10 = heap ? [heap newTextureWithDescriptor:pd] : nil;
    if (t10) blitUp(d, up, t10, 0);
    if (!heap) res(g, "ASTC textură din MTLHeap (heap indisponibil pe acest GPU)", 2); else res(g, "ASTC textură din MTLHeap (Private)", viaShader(d, pr, t10, ref));
    id<MTLTexture> t11 = astcTex(d, MTLStorageModeManaged, (MTLPixelFormat)194);
    res(g, "ASTC sRGB 194 → RGBA8 sRGB (71)", t11 && t11.pixelFormat == MTLPixelFormatRGBA8Unorm_sRGB);
    MTLTextureDescriptor *nd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:N height:N mipmapped:NO];
    nd.usage = MTLTextureUsageShaderRead; nd.storageMode = MTLStorageModeManaged;
    id<MTLTexture> tn = [d newTextureWithDescriptor:nd];
    [tn replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:rgba bytesPerRow:N*4];
    res(g, "textură RGBA8 obișnuită neatinsă", viaShader(d, pr, tn, rgba));
    // --- K1g-a: vederile cu 5 argumente
    MTLTextureDescriptor *rd = [MTLTextureDescriptor new]; rd.textureType = MTLTextureType1DArray; rd.pixelFormat = MTLPixelFormatRGBA16Float;
    rd.width = 256; rd.height = 1; rd.arrayLength = 2; rd.storageMode = MTLStorageModeManaged; rd.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> ramp = [d newTextureWithDescriptor:rd]; [rd release];
    id rv = ((New5)objc_msgSend)(ramp, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault);
    res(g, "vedere ColorRamps (K1d, neschimbată)", rv != nil);
    float f1[64]; for (int i = 0; i < 64; i++) f1[i] = 0.25f * i - 3.0f;
    MTLTextureDescriptor *d1 = [MTLTextureDescriptor new]; d1.textureType = MTLTextureType1D; d1.pixelFormat = MTLPixelFormatR32Float;
    d1.width = 64; d1.height = 1; d1.storageMode = MTLStorageModeManaged; d1.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> x1 = [d newTextureWithDescriptor:d1]; [d1 release];
    [x1 replaceRegion:MTLRegionMake1D(0, 64) mipmapLevel:0 withBytes:f1 bytesPerRow:64 * 4];
    id w1 = ((New5)objc_msgSend)(x1, s5, MTLPixelFormatR32Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(0,1), MTLTextureSwizzleChannelsDefault);
    res(g, "vedere R32Float 1D (formatul 55 refuzat în Vremea), date exacte", viaBlit(d, w1, 64, 1, 4, f1));
    uint16_t *h2 = malloc(64*64*8); for (int i = 0; i < 64*64*4; i++) h2[i] = (uint16_t)(0x3C00 + (i % 977));
    MTLTextureDescriptor *d2 = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA16Float width:64 height:64 mipmapped:NO];
    d2.storageMode = MTLStorageModeManaged; d2.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> x2 = [d newTextureWithDescriptor:d2];
    [x2 replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 withBytes:h2 bytesPerRow:64 * 8];
    id w2 = ((New5)objc_msgSend)(x2, s5, MTLPixelFormatRGBA16Float, MTLTextureType2D, NSMakeRange(0,1), NSMakeRange(0,1), MTLTextureSwizzleChannelsDefault);
    res(g, "vedere RGBA16Float 2D (formatul 115), date exacte", viaBlit(d, w2, 64, 64, 8, h2));
    uint8_t *s3 = malloc(64*64*4*2); for (int i = 0; i < 64*64*4*2; i++) s3[i] = (uint8_t)(i * 7 + (i >= 64*64*4 ? 99 : 0));
    MTLTextureDescriptor *d3 = [MTLTextureDescriptor new]; d3.textureType = MTLTextureType2DArray; d3.pixelFormat = MTLPixelFormatRGBA8Unorm;
    d3.width = 64; d3.height = 64; d3.arrayLength = 2; d3.storageMode = MTLStorageModeManaged; d3.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> x3 = [d newTextureWithDescriptor:d3]; [d3 release];
    for (int sl = 0; sl < 2; sl++) [x3 replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 slice:sl withBytes:s3 + sl*64*64*4 bytesPerRow:64*4 bytesPerImage:64*64*4];
    id w3 = ((New5)objc_msgSend)(x3, s5, MTLPixelFormatRGBA8Unorm, MTLTextureType2D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault);
    int r3 = viaBlit(d, w3, 64, 64, 4, s3 + 64*64*4);
    BOOL intel = strstr(object_getClassName(d), "MTLIGAccel") != NULL;
    res(g, intel ? "vedere RGBA8 felia 1 din 2DArray (Intel: felia nativă a driverului, informativ)" : "vedere RGBA8 felia 1 din 2DArray, date exacte", intel && !r3 ? 2 : r3);
    MTLTextureSwizzleChannels bgra = { MTLTextureSwizzleBlue, MTLTextureSwizzleGreen, MTLTextureSwizzleRed, MTLTextureSwizzleAlpha };
    id w4 = nil; int exc = 0;
    @try { w4 = ((New5)objc_msgSend)(x2, s5, MTLPixelFormatRGBA16Float, MTLTextureType2D, NSMakeRange(0,1), NSMakeRange(0,1), bgra); } @catch (id e) { exc = 1; }
    printf("K1G   swizzle neidentitate: %s\n", exc ? "EXCEPȚIE" : w4 ? "vedere (driverul o are)" : "nil (restrâns, fără excepție)");
    res(g, "swizzle neidentitate fără excepție", !exc);
    [w4 release]; [w3 release]; [x3 release]; free(s3); [w2 release]; [x2 release]; free(h2); [w1 release]; [x1 release]; [rv release]; [ramp release];
    [tn release]; [t11 release]; [t10 release]; [heap release]; [t9 release]; [bb release]; [t8 release]; [v6 release];
    [t5 release]; [t4 release]; [t3 release]; [t2 release]; [t1 release]; [up release]; [pr release]; [lib release];
  }
  unsigned t = 0, u = 0, bl = 0, vv = 0, fl = 0, pm = 0, rh = 0, bt = 0, ht = 0, gv = 0, gn = 0, rf = 0;
  st(&t, &u, &bl, &vv, &fl); kst(&pm, &rh, &bt, &ht); vst(&gv, &gn, &rf);
  printf("K1G statistici ASTC: texturi %u, încărcări %u, blituri %u, vederi %u, eșecuri %u; drumuri 0x%x, cârlige pe clase reale %u, din buffer %u, din heap %u\n", t, u, bl, vv, fl, pm, rh, bt, ht);
  printf("K1G statistici vederi K1g-a: generice %u (nil %u), swizzle refuzat %u\n", gv, gn, rf);
  if (fl) fails++;
  printf("K1G REZULTAT %s (FAIL=%d INFO=%d)\n", fails ? "FAIL" : "PASS", fails, infos);
  return fails ? 1 : 0;
}}
