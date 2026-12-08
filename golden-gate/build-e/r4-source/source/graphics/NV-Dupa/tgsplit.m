// GG-R4-NV-Dupa / tgsplit — separă singurul FAIL al gărzii de texturi pe NVIDIA (P13, P13b, P13c: „atașamente convertite”, cod 77).
// În P13b și P13c procesul copil a căzut cu NSInvalidArgumentException „-[_MTLFunctionInternal layouts]: unrecognized selector”,
// aruncată DIN GeForceMTLDriver, în -[MTLCompiler createVertexStageAndLinkPipelineWithFragment:…], când driverul își construia singur
// un pipeline (newRenderPipelineStateWithDescriptor: apelat din driver, nu din program; programul nu creează niciun pipeline).
// Aici aceleași treceri de randare, pe rând, cu texturi create DIRECT Private (adică exact ce produce garda): dacă tot cade fără K1f și
// fără gardă, defectul e al perechii driver GeForce 2019 ↔ Metal macOS 27 (cale internă a driverului), nu al gărzii.
// Ipoteza de verificat (dovezi P13c): adaptorul ABI de sistem (GG_E_R4_ABI, RENDER_CONVERTED receiver=MTLVertexDescriptorInternal
// native=0x110 legacy=0x100) se pregătește doar la primul pipeline creat de PROGRAM; în tgtest nu apare nicio linie GG_E_R4_ABI, deci
// pipeline-ul intern al driverului ar trece neconvertit și driverul ar citi funcția de vârfuri în locul descriptorului de vârfuri
// („layouts” e o proprietate a MTLVertexDescriptor). Cazul G = F precedat de un pipeline creat de program.
//   tgsplit intel|nvidia A..F
//   A culoare MSAA: clear + resolve                     B = A + adâncime MSAA clear (DontCare)   (trecerea 1 din P13)
//   C doar adâncime 2D: clear 0,25 + Store (trecerea 2 din P13)    D = C cu clear 1,0    E = culoare 2D + adâncime 2D clear 0,25
//   F = B + C + citirea prin blit (P13 complet, cu texturi Private)     G = F, dar programul creează întâi un pipeline propriu
// Cu GG_BC_LIB (prin bcshim.o) se încarcă și se armează biblioteca dată (BUFCOH; cu GG_BC_TG=1 și garda), ca în P13c; fără ea, nicio
// bibliotecă GG. Doar citire; procesul propriu; nimic instalat. Compilat FĂRĂ ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int gg_bufcoh_install(void);
static MTLTextureDescriptor *td(MTLPixelFormat f, MTLTextureType t, NSUInteger s, MTLTextureUsage u) {
  MTLTextureDescriptor *x = [[MTLTextureDescriptor new] autorelease];
  x.pixelFormat = f; x.textureType = t; x.sampleCount = s; x.width = 64; x.height = 64; x.storageMode = MTLStorageModePrivate; x.usage = u;
  return x;
}
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  if (argc < 3) { fprintf(stderr, "uz: tgsplit intel|nvidia A|B|C|D|E|F|G\n"); return 2; }
  const char *g = argv[1]; char c = argv[2][0];
  const char *lib = getenv("GG_BC_LIB");
  if (lib && *lib) gg_bufcoh_install();
  id<MTLDevice> dev = nil; NSArray *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) if ((!strcmp(g, "intel")) == (d.lowPower ? 1 : 0)) dev = d;
  if (!dev) { printf("TS %c %s: fără dispozitiv\nTS REZ %c %s FAIL\n", c, g, c, g); return 3; }
  const char *dn = dev.name.UTF8String;
  BOOL msC = (c == 'A' || c == 'B' || c == 'F' || c == 'G'), msD = (c == 'B' || c == 'F' || c == 'G'), dz = (c == 'C' || c == 'D' || c == 'E' || c == 'F' || c == 'G'), col2 = (c == 'E');
  float cd = (c == 'D') ? 1.0f : 0.25f;
  MTLTextureUsage RT = MTLTextureUsageRenderTarget, RTS = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
  id<MTLTexture> cms = msC ? [dev newTextureWithDescriptor:td(MTLPixelFormatRGBA8Unorm, MTLTextureType2DMultisample, 4, RT)] : nil;
  id<MTLTexture> rs = msC ? [dev newTextureWithDescriptor:td(MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, RTS)] : nil;
  id<MTLTexture> dms = msD ? [dev newTextureWithDescriptor:td(MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, RT)] : nil;
  id<MTLTexture> d2 = dz ? [dev newTextureWithDescriptor:td(MTLPixelFormatDepth32Float, MTLTextureType2D, 1, RT)] : nil;
  id<MTLTexture> c2 = col2 ? [dev newTextureWithDescriptor:td(MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, RTS)] : nil;
  if ((msC && (!cms || !rs)) || (msD && !dms) || (dz && !d2) || (col2 && !c2)) { printf("TS %c %s: texturi nil\nTS REZ %c %s FAIL\n", c, dn, c, dn); return 4; }
  printf("TS %c %s: texturi create direct Private (fără gardă)%s\n", c, dn, (lib && *lib) ? "; biblioteca din GG_BC_LIB armată" : "; nicio bibliotecă GG");
  if (c == 'G') {   // un pipeline creat de program, înaintea trecerilor (pregătește adaptorul ABI, dacă există)
    NSString *src = @"#include <metal_stdlib>\nusing namespace metal;\nvertex float4 gv(uint i [[vertex_id]]) { return float4(0, 0, 0, 1); }\nfragment float4 gf() { return float4(1); }\n";
    NSError *e = nil; id<MTLLibrary> lb = [dev newLibraryWithSource:src options:nil error:&e];
    MTLRenderPipelineDescriptor *pd = [[MTLRenderPipelineDescriptor new] autorelease];
    pd.vertexFunction = lb ? [[lb newFunctionWithName:@"gv"] autorelease] : nil; pd.fragmentFunction = lb ? [[lb newFunctionWithName:@"gf"] autorelease] : nil;
    pd.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm;
    id<MTLRenderPipelineState> ps = (pd.vertexFunction && pd.fragmentFunction) ? [dev newRenderPipelineStateWithDescriptor:pd error:&e] : nil;
    printf("TS G %s: pipeline creat de program înaintea trecerilor: %s\n", dn, ps ? "da" : (e ? e.localizedDescription.UTF8String : "nu"));
  }
  id<MTLBuffer> out = [dev newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared]; memset(out.contents, 0xEE, 64 * 64 * 4);
  id<MTLBuffer> dout = [dev newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared]; memset(dout.contents, 0xEE, 64 * 64 * 4);
  id<MTLCommandQueue> q = [dev newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
  if (msC) {
    MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
    rp.colorAttachments[0].texture = cms; rp.colorAttachments[0].resolveTexture = rs; rp.colorAttachments[0].loadAction = MTLLoadActionClear;
    rp.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 1); rp.colorAttachments[0].storeAction = MTLStoreActionMultisampleResolve;
    if (msD) { rp.depthAttachment.texture = dms; rp.depthAttachment.loadAction = MTLLoadActionClear; rp.depthAttachment.clearDepth = 1.0; rp.depthAttachment.storeAction = MTLStoreActionDontCare; }
    printf("TS %c %s: trecerea 1 (culoare MSAA clear + resolve%s)\n", c, dn, msD ? " + adâncime MSAA clear" : "");
    id<MTLRenderCommandEncoder> re = [cb renderCommandEncoderWithDescriptor:rp]; [re endEncoding];
    printf("TS %c %s: trecerea 1 codată\n", c, dn);
  }
  if (dz) {
    MTLRenderPassDescriptor *rp2 = [MTLRenderPassDescriptor renderPassDescriptor];
    if (col2) { rp2.colorAttachments[0].texture = c2; rp2.colorAttachments[0].loadAction = MTLLoadActionClear; rp2.colorAttachments[0].clearColor = MTLClearColorMake(0, 1, 0, 1); rp2.colorAttachments[0].storeAction = MTLStoreActionStore; }
    rp2.depthAttachment.texture = d2; rp2.depthAttachment.loadAction = MTLLoadActionClear; rp2.depthAttachment.clearDepth = cd; rp2.depthAttachment.storeAction = MTLStoreActionStore;
    printf("TS %c %s: trecerea 2 (adâncime 2D clear %.2f + Store%s)\n", c, dn, cd, col2 ? " + culoare 2D" : ", fără culoare");
    id<MTLRenderCommandEncoder> re2 = [cb renderCommandEncoderWithDescriptor:rp2]; [re2 endEncoding];
    printf("TS %c %s: trecerea 2 codată\n", c, dn);
  }
  id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
  id<MTLTexture> ct = msC ? rs : c2;
  if (ct) [be copyFromTexture:ct sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1) toBuffer:out destinationOffset:0 destinationBytesPerRow:64 * 4 destinationBytesPerImage:64 * 64 * 4];
  if (dz) [be copyFromTexture:d2 sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1) toBuffer:dout destinationOffset:0 destinationBytesPerRow:64 * 4 destinationBytesPerImage:64 * 64 * 4];
  [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("TS %c %s: eroare GPU: %s\nTS REZ %c %s FAIL\n", c, dn, cb.error.localizedDescription.UTF8String, c, dn); return 5; }
  const uint8_t *px = (const uint8_t *)out.contents + (32 * 64 + 32) * 4; float dv = ((const float *)dout.contents)[32 * 64 + 32];
  int okc = !ct || (msC ? (px[0] == 0xff && px[1] == 0 && px[2] == 0 && px[3] == 0xff) : (px[0] == 0 && px[1] == 0xff && px[2] == 0 && px[3] == 0xff));
  int okd = !dz || (dv > cd - 0.0001f && dv < cd + 0.0001f);
  printf("TS %c %s: culoare %02x%02x%02x%02x%s, adâncime %.4f (așteptat %.4f)\n", c, dn, px[0], px[1], px[2], px[3], ct ? "" : " (fără culoare)", dz ? dv : 0.0f, dz ? cd : 0.0f);
  printf("TS REZ %c %s %s\n", c, dn, okc && okd ? "PASS" : "FAIL");
  return okc && okd ? 0 : 1;
}}
