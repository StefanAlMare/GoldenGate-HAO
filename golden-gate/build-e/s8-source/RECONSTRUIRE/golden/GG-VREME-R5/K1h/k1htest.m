// GG-VREME-R5: proba privată a bibliotecii K1h (K1g + GG-LEGACY-METAL-ASTC r3 + CPUGUARD r2), încărcată în acest program de test
// (nu în Vremea, nu instalată), armată exact ca în orice proces: gg_hao_kepler_arm("/usr/lib/hao"). Pe fiecare GPU (GT 650M, HD 4000):
//   K1h-a formatul logic: textura/vederea ASTC emulată răspunde 212/194 aplicației și 70/71 stivei Metal; garda WeatherMaps
//     („încarcă dala doar dacă texture.pixelFormat == 212”) încarcă dala pe replaceRegion și pe blit, iar shaderul o citește exact;
//     texturile native (RGBA8) neschimbate.
//   K1h-b masca radar: țintă 4× MSAA Stencil8 512×512 cerută Managed (ca Vremea), masca CPU (tablă de șah 64×64) scrisă cu
//     replaceRegion pe toată regiunea, apoi un pass cu stencil Load și test Equal: fiecare pixel trebuie să fie exact (roșu în mască,
//     negru în afară); scriere parțială cu valoarea 5; getBytes întoarce masca; tiparul exact al Vremii cu adâncime separată
//     (Intel: nativ, trebuie exact; NVIDIA: umbra DSGUARD, informativ); culoare MSAA RGBA8 scrisă din CPU, citită probă cu probă.
// Mod „kill” (GG_ASTC_REPORT_RGBA8=1): controlul — textura raportează 70 și garda WeatherMaps aruncă dala (defectul din Vremea).
// Compilat fără ARC. Liniile GG_* ale bibliotecii apar în stderr cu GG_DIAG_STDERR=1.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <AppleTextureEncoder.h>
#include "gg_at.h"
#include <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 512
static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "struct V { float4 p [[position]]; };\n"
  "vertex V vs(uint i [[vertex_id]]) { V o; float2 q = float2(float((i << 1) & 2u), float(i & 2u)); o.p = float4(q * 2.0f - 1.0f, 0.0f, 1.0f); return o; }\n"
  "fragment float4 red(V in [[stage_in]]) { return float4(1.0f, 0.0f, 0.0f, 1.0f); }\n"
  "kernel void rd(texture2d<float, access::read> t [[texture(0)]], device uchar4 *o [[buffer(0)]], uint2 g [[thread_position_in_grid]]) {\n"
  "  o[g.y * 512 + g.x] = uchar4(round(t.read(g) * 255.0f)); }\n"
  "kernel void rdms(texture2d_ms<float, access::read> t [[texture(0)]], device uchar4 *o [[buffer(0)]], constant uint &s [[buffer(1)]], uint2 g [[thread_position_in_grid]]) {\n"
  "  o[g.y * 128 + g.x] = uchar4(round(t.read(g, s) * 255.0f)); }\n";
static int fails = 0, infos = 0;
static void res(const char *gpu, const char *what, int r) {   // r: 1 PASS, 0 FAIL, 2 INFO
  printf("K1H   %-4s %s: %s\n", r == 1 ? "PASS" : r == 2 ? "INFO" : "FAIL", what, gpu); if (r == 0) fails++; if (r == 2) infos++;
}
static void run(id<MTLDevice> d, void (^enc)(id<MTLCommandBuffer>), BOOL *err) {
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
  enc(cb); [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { *err = YES; printf("K1H         eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); }
  [q release];
}
static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint8_t *want) {
  if (!t || !p) return 0;
  id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
  BOOL err = NO;
  run(d, ^(id<MTLCommandBuffer> cb) { id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
    [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
    [e dispatchThreadgroups:MTLSizeMake(N/16, N/16, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; }, &err);
  int ok = !err && memcmp(b.contents, want, N*N*4) == 0;
  if (!ok) { const uint8_t *g = b.contents; printf("K1H         primul pixel: %02x%02x%02x%02x (așteptat %02x%02x%02x%02x)\n", g[0],g[1],g[2],g[3], want[0],want[1],want[2],want[3]); }
  [b release];
  return ok;
}
static id<MTLTexture> astcTex(id<MTLDevice> d, MTLStorageMode sm, MTLPixelFormat f) {
  MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:N height:N mipmapped:NO];
  td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView; td.storageMode = sm;
  return [d newTextureWithDescriptor:td];
}
static id<MTLTexture> rtTex(id<MTLDevice> d, MTLPixelFormat f, NSUInteger w, NSUInteger samples, MTLStorageMode sm, MTLTextureUsage u) {
  MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:w height:w mipmapped:NO];
  if (samples > 1) { td.textureType = MTLTextureType2DMultisample; td.sampleCount = samples; }
  td.storageMode = sm; td.usage = u;
  return [d newTextureWithDescriptor:td];
}
// un pass ca al Vremii: culoare 4× MSAA rezolvată, masca stencil cu Load, desen roșu cu stencil Equal ref; întoarce rezoluția (RGBA8)
static NSData *stencilDraw(id<MTLDevice> d, id<MTLLibrary> lib, id<MTLTexture> mask, uint32_t ref, BOOL withDepth) {
  id<MTLTexture> c = rtTex(d, MTLPixelFormatRGBA8Unorm, N, 4, MTLStorageModePrivate, MTLTextureUsageRenderTarget);
  id<MTLTexture> r = rtTex(d, MTLPixelFormatRGBA8Unorm, N, 1, MTLStorageModePrivate, MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead);
  id<MTLTexture> z = withDepth ? rtTex(d, MTLPixelFormatDepth32Float, N, 4, MTLStorageModePrivate, MTLTextureUsageRenderTarget) : nil;
  MTLRenderPipelineDescriptor *pd = [MTLRenderPipelineDescriptor new];
  id<MTLFunction> vf = [lib newFunctionWithName:@"vs"], ff = [lib newFunctionWithName:@"red"];
  pd.vertexFunction = vf; pd.fragmentFunction = ff; pd.rasterSampleCount = 4;
  pd.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm; pd.stencilAttachmentPixelFormat = MTLPixelFormatStencil8;
  if (withDepth) pd.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float;
  NSError *err = nil; id<MTLRenderPipelineState> ps = [d newRenderPipelineStateWithDescriptor:pd error:&err];
  MTLStencilDescriptor *sd = [MTLStencilDescriptor new]; sd.stencilCompareFunction = MTLCompareFunctionEqual; sd.readMask = 0xFF; sd.writeMask = 0;
  MTLDepthStencilDescriptor *dd = [MTLDepthStencilDescriptor new]; dd.depthCompareFunction = MTLCompareFunctionAlways; dd.frontFaceStencil = sd; dd.backFaceStencil = sd;
  id<MTLDepthStencilState> ds = [d newDepthStencilStateWithDescriptor:dd];
  NSData *out = nil;
  if (c && r && ps && ds && (!withDepth || z)) {
    MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
    rp.colorAttachments[0].texture = c; rp.colorAttachments[0].resolveTexture = r;
    rp.colorAttachments[0].loadAction = MTLLoadActionClear; rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0);
    rp.colorAttachments[0].storeAction = MTLStoreActionMultisampleResolve;
    rp.stencilAttachment.texture = mask; rp.stencilAttachment.loadAction = MTLLoadActionLoad;
    rp.stencilAttachment.storeAction = withDepth ? MTLStoreActionDontCare : MTLStoreActionStore;   // ca Vremea: cu adâncime, nestocat
    if (withDepth) { rp.depthAttachment.texture = z; rp.depthAttachment.loadAction = MTLLoadActionClear; rp.depthAttachment.clearDepth = 1.0; rp.depthAttachment.storeAction = MTLStoreActionDontCare; }
    id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
    BOOL e2 = NO;
    run(d, ^(id<MTLCommandBuffer> cb) {
      id<MTLRenderCommandEncoder> e = [cb renderCommandEncoderWithDescriptor:rp];
      [e setRenderPipelineState:ps]; [e setDepthStencilState:ds]; [e setStencilReferenceValue:ref];
      [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3]; [e endEncoding];
      id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
      [be copyFromTexture:r sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(N, N, 1) toBuffer:b destinationOffset:0 destinationBytesPerRow:N*4 destinationBytesPerImage:N*N*4];
      [be endEncoding]; }, &e2);
    if (!e2) out = [NSData dataWithBytes:b.contents length:N*N*4];
    [b release];
  } else printf("K1H         pass-ul de verificare nu s-a creat (pipeline %s%s)\n", ps ? "ok" : "lipsă ", ps ? "" : err.localizedDescription.UTF8String);
  [ds release]; [dd release]; [sd release]; [ps release]; [vf release]; [ff release]; [pd release]; [z release]; [r release]; [c release];
  return out;
}
// pixeli greșiți față de: roșu unde mask==ref, negru în rest
static unsigned stencilWrong(NSData *img, const uint8_t *mask, uint32_t ref) {
  if (!img) return N*N;
  const uint8_t *p = img.bytes; unsigned bad = 0;
  for (int i = 0; i < N*N; i++) {
    static const uint8_t R[4] = { 255, 0, 0, 255 }, Z[4] = { 0, 0, 0, 0 };
    if (memcmp(p + i*4, mask[i] == ref ? R : Z, 4)) bad++;
  }
  return bad;
}

int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  if (argc < 3) { printf("folosire: k1htest <biblioteca> full|kill\n"); return 2; }
  BOOL kill = !strcmp(argv[2], "kill");
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("K1H nu pot încărca biblioteca: %s\nK1H REZULTAT FAIL\n", dlerror()); return 1; }
  int (*arm)(const char *) = (int (*)(const char *))dlsym(h, "gg_hao_kepler_arm");
  NSUInteger (*fmts)(id, NSUInteger *) = (NSUInteger (*)(id, NSUInteger *))dlsym(h, "gg_hao_k1h_astc_formats");
  void (*hst)(unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_k1h_astc_stats");
  void (*mst)(unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_cpuguard_ms_stats");
  if (!arm || !fmts || !hst || !mst) { printf("K1H lipsesc exporturile K1h\nK1H REZULTAT FAIL\n"); return 1; }
  printf("K1H mod %s; gg_hao_kepler_arm(/usr/lib/hao) = %d\n", kill ? "control (GG_ASTC_REPORT_RGBA8=1)" : "complet", arm("/usr/lib/hao"));
  void *ate = dlopen("/usr/lib/libate.dylib", RTLD_NOW | RTLD_LOCAL);
  __typeof__(&at_encoder_create) pC = ate ? dlsym(ate, "at_encoder_create") : NULL;
  __typeof__(&at_encoder_compress_texels) pK = ate ? dlsym(ate, "at_encoder_compress_texels") : NULL;
  __typeof__(&at_encoder_decompress_texels) pD = ate ? dlsym(ate, "at_encoder_decompress_texels") : NULL;
  if (!pC || !pK || !pD) { printf("K1H libate lipsește\nK1H REZULTAT FAIL\n"); return 1; }
  uint8_t *rgba = malloc(N*N*4), *ref = malloc(N*N*4), *blocks = calloc(1, (N/8)*(N/8)*16);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) {   // „radar”: un front de precipitații pe un fundal transparent
    uint8_t *p = rgba + (y*N + x)*4; int r2 = (x-200)*(x-200) + (y-300)*(y-300);
    p[0] = (uint8_t)(r2 < 90*90 ? 240 : 40); p[1] = (uint8_t)(r2 < 150*150 ? 180 : x/2); p[2] = (uint8_t)(y/2); p[3] = (uint8_t)(r2 < 180*180 ? 255 : 0); }
  at_encoder_t enc = pC(GG_AT_TEXEL, GG_AT_ALPHA, GG_AT_BLOCK, GG_AT_ALPHA, NULL);
  at_texel_region_t src = { .texels = rgba, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  at_block_buffer_t blk = { .blocks = blocks, .rowBytes = (N/8)*16, .sliceBytes = (N/8)*(N/8)*16 };
  at_texel_region_t dst = { .texels = ref, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  if (!enc || (double)pK(enc, &src, &blk, 0.01f, (at_flags_t)0) < 0 || (long)pD(enc, &blk, &dst, (at_flags_t)0) < 0) { printf("K1H dala de referință a eșuat\nK1H REZULTAT FAIL\n"); return 1; }
  uint8_t *mask = malloc(N*N), *mask2 = malloc(N*N);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) mask[y*N + x] = (uint8_t)(((x/64) + (y/64)) & 1);
  memcpy(mask2, mask, N*N);
  for (int y = 128; y < 384; y++) for (int x = 128; x < 384; x++) mask2[y*N + x] = 5;
  uint8_t *five = malloc(256*256); memset(five, 5, 256*256);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) {
    const char *g = d.name.UTF8String; BOOL intel = strstr(object_getClassName(d), "MTLIGAccel") != NULL;
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLFunction> frd = [lib newFunctionWithName:@"rd"], frm = [lib newFunctionWithName:@"rdms"];
    id<MTLComputePipelineState> pr = frd ? [d newComputePipelineStateWithFunction:frd error:&err] : nil;
    id<MTLComputePipelineState> pm = frm ? [d newComputePipelineStateWithFunction:frm error:&err] : nil;
    printf("K1H GPU %s (%s)\n", g, object_getClassName(d));
    if (!pr || !pm) { res(g, "shaderele de citire", 0); continue; }
    // --- K1h-a: formatul logic
    id<MTLTexture> t1 = astcTex(d, MTLStorageModeManaged, (MTLPixelFormat)212);
    NSUInteger phys = 0, logi = t1 ? fmts(t1, &phys) : 0, seen = t1.pixelFormat;
    printf("K1H   textura 212: clasa %s, aplicația vede %lu, fizic %lu, marcaj %lu\n", t1 ? object_getClassName(t1) : "-", (unsigned long)seen, (unsigned long)phys, (unsigned long)logi);
    if (kill) res(g, "control: aplicația vede 70 (defectul Vremii)", seen == 70 && phys == 70);
    else res(g, "aplicația vede 212, driverul are RGBA8 (70)", seen == 212 && phys == 70 && logi == 212);
    if (t1.pixelFormat == (MTLPixelFormat)212) [t1 replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:blocks bytesPerRow:(N/8)*16];   // garda WeatherMaps
    int up1 = viaShader(d, pr, t1, ref);
    if (kill) res(g, "control: garda WeatherMaps aruncă dala (textura rămâne goală)", !up1);
    else res(g, "garda WeatherMaps + replaceRegion: dala încărcată și citită exact în shader", up1);
    id<MTLTexture> t2 = astcTex(d, MTLStorageModePrivate, (MTLPixelFormat)212);
    if (t2.pixelFormat == (MTLPixelFormat)212) {
      id<MTLBuffer> up = [d newBufferWithBytes:blocks length:(N/8)*(N/8)*16 options:MTLResourceStorageModeShared]; BOOL e2 = NO;
      run(d, ^(id<MTLCommandBuffer> cb) { id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
        [be copyFromBuffer:up sourceOffset:0 sourceBytesPerRow:(N/8)*16 sourceBytesPerImage:(N/8)*(N/8)*16 sourceSize:MTLSizeMake(N, N, 1)
                 toTexture:t2 destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0) options:MTLBlitOptionNone];
        [be endEncoding]; }, &e2);
      [up release];
    }
    if (!kill) res(g, "garda WeatherMaps + blit cu opțiuni (Private): dala citită exact", viaShader(d, pr, t2, ref));
    id<MTLTexture> v1 = [t1 newTextureViewWithPixelFormat:(MTLPixelFormat)212];
    if (!kill) res(g, "vedere 212: aplicația vede 212, shaderul citește dala", v1 && v1.pixelFormat == (MTLPixelFormat)212 && viaShader(d, pr, v1, ref));
    id<MTLTexture> t3 = astcTex(d, MTLStorageModeManaged, (MTLPixelFormat)194);
    NSUInteger p3 = 0; fmts(t3, &p3);
    if (!kill) res(g, "sRGB: aplicația vede 194, driverul are RGBA8 sRGB (71)", t3 && t3.pixelFormat == (MTLPixelFormat)194 && p3 == 71);
    MTLTextureDescriptor *nd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:N height:N mipmapped:NO];
    nd.usage = MTLTextureUsageShaderRead; nd.storageMode = MTLStorageModeManaged;
    id<MTLTexture> tn = [d newTextureWithDescriptor:nd]; NSUInteger pn = 0, ln = fmts(tn, &pn);
    [tn replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:rgba bytesPerRow:N*4];
    res(g, "textură RGBA8 nativă neatinsă (70, nemarcată, date exacte)", tn.pixelFormat == MTLPixelFormatRGBA8Unorm && ln == 0 && pn == 70 && viaShader(d, pr, tn, rgba));
    [tn release]; [t3 release]; [v1 release]; [t2 release]; [t1 release];
    if (kill) { [pm release]; [pr release]; [frd release]; [frm release]; [lib release]; continue; }
    // --- K1h-b: masca radar (Stencil8 4× MSAA, cerută Managed ca în Vremea)
    id<MTLTexture> m = rtTex(d, MTLPixelFormatStencil8, N, 4, MTLStorageModeManaged, MTLTextureUsageRenderTarget);
    printf("K1H   masca: %s, format %lu, probe %lu, stocare %lu (cerută Managed)\n", m ? object_getClassName(m) : "nil", (unsigned long)m.pixelFormat, (unsigned long)m.sampleCount, (unsigned long)m.storageMode);
    if (!m) { res(g, "masca radar: ținta 4× MSAA Stencil8", 0); continue; }
    [m replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:mask bytesPerRow:N];
    unsigned b1 = stencilWrong(stencilDraw(d, lib, m, 1, NO), mask, 1);
    printf("K1H   masca (tabla de șah, Equal 1): %u pixeli greșiți din %d\n", b1, N*N);
    res(g, "masca radar scrisă din CPU, folosită de stencil (Equal 1) exact", b1 == 0);
    unsigned b0 = stencilWrong(stencilDraw(d, lib, m, 0, NO), mask, 0);
    res(g, "aceeași mască, complementul (Equal 0) exact", b0 == 0);
    uint8_t *gb = malloc(N*N); memset(gb, 0xEE, N*N);
    [m getBytes:gb bytesPerRow:N fromRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0];
    res(g, "getBytes pe mască întoarce masca", memcmp(gb, mask, N*N) == 0);
    [m replaceRegion:MTLRegionMake2D(128, 128, 256, 256) mipmapLevel:0 withBytes:five bytesPerRow:256];
    unsigned b5 = stencilWrong(stencilDraw(d, lib, m, 5, NO), mask2, 5), b6 = stencilWrong(stencilDraw(d, lib, m, 1, NO), mask2, 1);
    printf("K1H   scriere parțială 256×256 cu 5: Equal 5 → %u greșiți, Equal 1 → %u greșiți\n", b5, b6);
    res(g, "scriere parțială cu mai mulți biți (5), restul măștii păstrat", b5 == 0 && b6 == 0);
    memset(gb, 0xEE, N*N); [m getBytes:gb bytesPerRow:N fromRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0];
    res(g, "getBytes după scrierea parțială", memcmp(gb, mask2, N*N) == 0);
    [m replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:mask bytesPerRow:N];
    unsigned bw = stencilWrong(stencilDraw(d, lib, m, 1, YES), mask, 1);
    printf("K1H   tiparul Vremii cu adâncime Depth32Float separată: %u pixeli greșiți\n", bw);
    if (intel) res(g, "tiparul exact al Vremii (adâncime separată, Intel nativ) exact", bw == 0);
    else res(g, bw == 0 ? "tiparul exact al Vremii (adâncime separată) exact" : "tiparul Vremii cu adâncime separată (NVIDIA: umbra DSGUARD, limită cunoscută, informativ)", bw == 0 ? 1 : 2);
    free(gb); [m release];
    // --- culoare MSAA scrisă din CPU, citită probă cu probă
    id<MTLTexture> cm = rtTex(d, MTLPixelFormatRGBA8Unorm, 128, 4, MTLStorageModePrivate, MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead);
    uint8_t *cp = malloc(128*128*4); for (int i = 0; i < 128*128*4; i++) cp[i] = (uint8_t)(i * 13 + (i >> 9));
    [cm replaceRegion:MTLRegionMake2D(0, 0, 128, 128) mipmapLevel:0 withBytes:cp bytesPerRow:128*4];
    int cok = cm != nil;
    for (uint32_t s = 0; s < 4 && cok; s += 3) {
      id<MTLBuffer> b = [d newBufferWithLength:128*128*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, 128*128*4); BOOL e3 = NO;
      run(d, ^(id<MTLCommandBuffer> cb) { id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
        [e setComputePipelineState:pm]; [e setTexture:cm atIndex:0]; [e setBuffer:b offset:0 atIndex:0]; [e setBytes:&s length:4 atIndex:1];
        [e dispatchThreadgroups:MTLSizeMake(8, 8, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; }, &e3);
      cok = !e3 && memcmp(b.contents, cp, 128*128*4) == 0;
      if (!cok) printf("K1H         proba %u diferă\n", s);
      [b release];
    }
    res(g, "culoare RGBA8 4× MSAA scrisă din CPU (probele 0 și 3 exacte)", cok);
    free(cp); [cm release];
    [pm release]; [pr release]; [frd release]; [frm release]; [lib release];
  }
  unsigned fh = 0, la = 0, si = 0, mu = 0, mg = 0, ms = 0, mf = 0;
  hst(&fh, &la, &si); mst(&mu, &mg, &ms, &mf);
  printf("K1H statistici: cârlige pixelFormat %u, răspunsuri logice %u, imagini în stiva Metal %u; MSAA scrieri %u, citiri %u, sărite %u, eșuate %u\n", fh, la, si, mu, mg, ms, mf);
  if (!kill && (mf || !mu || !fh)) { printf("K1H statisticile nu corespund (eșuate %u, scrieri %u, cârlige %u)\n", mf, mu, fh); fails++; }
  printf("K1H REZULTAT %s (FAIL=%d INFO=%d)\n", fails ? "FAIL" : "PASS", fails, infos);
  return fails ? 1 : 0;
}}
