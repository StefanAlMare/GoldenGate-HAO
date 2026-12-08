// GG-VREME-P11: proba privată a bibliotecii K1e construite (K1d + emularea ASTC 8×8), încărcată în acest program de test.
// Pe fiecare GPU: textura ASTC 8×8 (212) cerută ca WeatherMaps nu mai oprește procesul; dala ASTC încărcată prin replaceRegion
// (Managed) și prin blit din buffer (Private) și o vedere 212 sunt citite în shader și comparate exact cu decodarea de referință;
// o textură RGBA8 obișnuită rămâne neatinsă; rampa VFX (K1d) merge în continuare. Compilat fără ARC.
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

static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint8_t *want) {
  if (!t) return -1; if (!p) return -3;
  id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(N/16, N/16, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("K1E       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  int ok = memcmp(b.contents, want, N*N*4) == 0 ? 1 : 0;
  if (!ok) { const uint8_t *g = b.contents; printf("K1E       primul pixel: %02x%02x%02x%02x (așteptat %02x%02x%02x%02x)\n", g[0],g[1],g[2],g[3], want[0],want[1],want[2],want[3]); }
  [b release]; [q release];
  return ok;
}
static const char *v(int n) { return n == 1 ? "PASS" : "FAIL"; }

int main(int argc, char **argv) { @autoreleasepool {
  if (argc < 2) return 2;
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("K1E nu pot încărca biblioteca: %s\nK1E REZULTAT FAIL\n", dlerror()); return 1; }
  int (*inst)(int) = (int (*)(int))dlsym(h, "gg_hao_weather_ramp_install");
  void (*st)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_weather_astc_stats");
  if (!inst || !st) { printf("K1E lipsesc exporturile K1e\nK1E REZULTAT FAIL\n"); return 1; }
  int fails = 0;
  int g0 = inst(0); printf("K1E poarta în alt proces decât Vremea: %d (așteptat 3) %s\n", g0, g0 == 3 ? "PASS" : "FAIL"); fails += g0 != 3;
  int g1 = inst(1); printf("K1E armare forțată (doar proba): %d (așteptat 2) %s\n", g1, g1 == 2 ? "PASS" : "FAIL"); fails += g1 != 2;
  // dala de referință: RGBA cu transparență, codată ASTC 8×8 și decodată independent (aceeași bibliotecă de sistem)
  void *ate = dlopen("/usr/lib/libate.dylib", RTLD_NOW | RTLD_LOCAL);
  __typeof__(&at_encoder_create) pC = ate ? dlsym(ate, "at_encoder_create") : NULL;
  __typeof__(&at_encoder_compress_texels) pK = ate ? dlsym(ate, "at_encoder_compress_texels") : NULL;
  __typeof__(&at_encoder_decompress_texels) pD = ate ? dlsym(ate, "at_encoder_decompress_texels") : NULL;
  if (!pC || !pK || !pD) { printf("K1E libate lipsește\nK1E REZULTAT FAIL\n"); return 1; }
  uint8_t *rgba = malloc(N*N*4), *ref = malloc(N*N*4), *blocks = calloc(1, (N/8)*(N/8)*16);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) {
    uint8_t *p = rgba + (y*N + x)*4; int r2 = (x-256)*(x-256) + (y-256)*(y-256);
    p[0] = (uint8_t)(x/2); p[1] = (uint8_t)(r2 < 160*160 ? 200 : y/2); p[2] = (uint8_t)((x^y) & 0x3F ? 64 : 255); p[3] = (uint8_t)(r2 < 200*200 ? 255 : (x+y)/4); }
  at_encoder_t enc = pC(GG_AT_TEXEL, GG_AT_ALPHA, GG_AT_BLOCK, GG_AT_ALPHA, NULL);
  at_texel_region_t src = { .texels = rgba, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  at_block_buffer_t blk = { .blocks = blocks, .rowBytes = (N/8)*16, .sliceBytes = (N/8)*(N/8)*16 };
  at_texel_region_t dst = { .texels = ref, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  if (!enc || (double)pK(enc, &src, &blk, 0.01f, (at_flags_t)0) < 0 || (long)pD(enc, &blk, &dst, (at_flags_t)0) < 0) { printf("K1E dala de referință a eșuat\nK1E REZULTAT FAIL\n"); return 1; }
  double sum = 0; for (int i = 0; i < N*N*4; i++) sum += abs((int)ref[i] - (int)rgba[i]);
  printf("K1E dala de referință ASTC 8×8 512×512 cu transparență: eroare medie %.2f\n", sum / (N*N*4));
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) {
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLComputePipelineState> pr = lib ? [d newComputePipelineStateWithFunction:[[lib newFunctionWithName:@"rd"] autorelease] error:&err] : nil;
    IMP cur = class_getMethodImplementation(object_getClass(d), @selector(newTextureWithDescriptor:));
    Dl_info di = {0}; dladdr((const void *)cur, &di);
    BOOL armed = di.dli_fname && strstr(di.dli_fname, strrchr(argv[1], '/')) != NULL;
    printf("K1E %s: clasa %s; newTextureWithDescriptor: %s\n", d.name.UTF8String, object_getClassName(d), armed ? "emulat de K1e" : "NEEMULAT");
    if (!armed) { printf("K1E   STOP pe acest GPU: fără emulare, textura 212 ar opri procesul\n"); fails++; continue; }
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:(MTLPixelFormat)212 width:N height:N mipmapped:NO];
    td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    td.storageMode = MTLStorageModeManaged; id<MTLTexture> tm = [d newTextureWithDescriptor:td];
    [tm replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:blocks bytesPerRow:(N/8)*16];
    td.storageMode = MTLStorageModePrivate; id<MTLTexture> tp = [d newTextureWithDescriptor:td];
    id<MTLBuffer> up = [d newBufferWithBytes:blocks length:(N/8)*(N/8)*16 options:MTLResourceStorageModeShared];
    id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
    [be copyFromBuffer:up sourceOffset:0 sourceBytesPerRow:(N/8)*16 sourceBytesPerImage:(N/8)*(N/8)*16 sourceSize:MTLSizeMake(N, N, 1)
             toTexture:tp destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
    [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
    id<MTLTexture> vw = [tm newTextureViewWithPixelFormat:(MTLPixelFormat)212];
    printf("K1E   textura 212: %s (format real %lu, clasa %s)\n", tm ? "creată, fără aserție" : "nil", (unsigned long)tm.pixelFormat, tm ? object_getClassName(tm) : "-");
    int a = viaShader(d, pr, tm, ref), b = viaShader(d, pr, tp, ref), c = viaShader(d, pr, vw, ref);
    printf("K1E   ASTC prin replaceRegion (Managed): %s | prin blit din buffer (Private): %s | vedere 212: %s\n", v(a), v(b), v(c));
    fails += (a != 1) + (b != 1) + (c != 1);
    MTLTextureDescriptor *nd = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:N height:N mipmapped:NO];
    nd.usage = MTLTextureUsageShaderRead; nd.storageMode = MTLStorageModeManaged;
    id<MTLTexture> tn = [d newTextureWithDescriptor:nd];
    [tn replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:rgba bytesPerRow:N*4];
    int n = viaShader(d, pr, tn, rgba);
    printf("K1E   textură RGBA8 obișnuită (trebuie neatinsă): %s\n", v(n)); fails += n != 1;
    MTLTextureDescriptor *rd = [MTLTextureDescriptor new]; rd.textureType = MTLTextureType1DArray; rd.pixelFormat = MTLPixelFormatRGBA16Float;
    rd.width = 256; rd.arrayLength = 2; rd.storageMode = MTLStorageModeManaged; rd.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> ramp = [d newTextureWithDescriptor:rd]; [rd release];
    id rv = ((New5)objc_msgSend)(ramp, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault);
    printf("K1E   rampa VFX (K1d) încă merge: %s\n", rv ? "PASS" : "FAIL"); fails += rv == nil;
    [rv release]; [ramp release]; [tn release]; [vw release]; [up release]; [q release]; [tp release]; [tm release]; [pr release]; [lib release];
  }
  unsigned t = 0, u = 0, bl = 0, vv = 0, fl = 0; st(&t, &u, &bl, &vv, &fl);
  printf("K1E statistici ASTC: texturi %u, încărcări %u, blituri %u, vederi %u, eșecuri %u\n", t, u, bl, vv, fl);
  if (fl) fails++;
  printf("K1E REZULTAT %s\n", fails ? "FAIL" : "PASS");
  return fails ? 1 : 0;
}}
