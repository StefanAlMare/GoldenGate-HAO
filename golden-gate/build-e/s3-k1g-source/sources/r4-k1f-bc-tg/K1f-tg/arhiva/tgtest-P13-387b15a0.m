// GG-R4 P13: proba privată a gărzii de descriptori de textură (TexGuard.m) din K1f, încărcată în acest program de test.
// Pe fiecare GPU: (control, într-un proces copil fără gardă) descriptorul WeatherMaps oprește procesul; cu garda: texturile de
// adâncime/stencil și multisample cerute Shared/Managed se creează Private, fără aserție, cu toate celelalte proprietăți neschimbate
// (format, dimensiuni, felii, mipmap-uri, usage); texturile valide rămân neatinse; memoryless NU e atins (proces copil cu garda:
// eroarea Metal originală rămâne); o trecere de randare cu adâncime multisample convertită dă pixelul corect (testul de adâncime funcționează);
// emularea ASTC 8×8 din K1e merge în continuare înlănțuită cu garda. Compilat fără ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
static int gPass, gFail;
static void res(int ok, const char *dev, const char *what) { ok ? gPass++ : gFail++; printf("TGT %s %s: %s\n", ok ? "PASS" : "FAIL", dev, what); fflush(stdout); }
static MTLTextureDescriptor *desc(MTLPixelFormat f, MTLTextureType t, NSUInteger samples, MTLStorageMode m, MTLTextureUsage u) {
  MTLTextureDescriptor *d = [[MTLTextureDescriptor new] autorelease];
  d.pixelFormat = f; d.textureType = t; d.width = 64; d.height = 64; d.sampleCount = samples; d.storageMode = m; d.usage = u;
  if (t == MTLTextureType2DArray) d.arrayLength = 3;
  return d;
}
static void onAbort(int s) { (void)s; static const char m[] = "TGT_CONTROL_ABORT\n"; write(2, m, sizeof m - 1); _exit(77); }

static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "struct V { float4 p [[position]]; };\n"
  "vertex V vs(uint vid [[vertex_id]], constant float &z [[buffer(0)]]) {\n"
  "  const float2 q[6] = { float2(-1,-1), float2(1,-1), float2(-1,1), float2(-1,1), float2(1,-1), float2(1,1) };\n"
  "  V o; o.p = float4(q[vid], z, 1); return o; }\n"
  "fragment float4 fs(constant float4 &c [[buffer(0)]]) { return c; }\n";

// trecere de randare: culoare MSAA + adâncime MSAA (ambele cerute Shared, convertite de gardă), rezolvare în 2D Private, citire prin blit
static int renderCheck(id<MTLDevice> d, const char *dn) {
  NSError *e = nil;
  id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&e];
  if (!lib) { printf("TGT       %s shader: %s\n", dn, e.localizedDescription.UTF8String); return 0; }
  id<MTLFunction> vf = [lib newFunctionWithName:@"vs"], ff = [lib newFunctionWithName:@"fs"];
  MTLRenderPipelineDescriptor *pd = [[MTLRenderPipelineDescriptor new] autorelease];
  pd.vertexFunction = vf; pd.fragmentFunction = ff; pd.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm;
  pd.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float; pd.rasterSampleCount = 4;
  id<MTLRenderPipelineState> ps = [d newRenderPipelineStateWithDescriptor:pd error:&e];
  if (!ps) { printf("TGT       %s pipeline: %s\n", dn, e.localizedDescription.UTF8String); return 0; }
  MTLDepthStencilDescriptor *dd = [[MTLDepthStencilDescriptor new] autorelease]; dd.depthCompareFunction = MTLCompareFunctionLess; dd.depthWriteEnabled = YES;
  id<MTLDepthStencilState> ds = [d newDepthStencilStateWithDescriptor:dd];
  id<MTLTexture> cms = [d newTextureWithDescriptor:desc(MTLPixelFormatRGBA8Unorm, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
  id<MTLTexture> dms = [d newTextureWithDescriptor:desc(MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
  id<MTLTexture> rs = [d newTextureWithDescriptor:desc(MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, MTLStorageModePrivate, MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead)];
  if (!cms || !dms || !rs) { printf("TGT       %s texturi: cms=%d dms=%d rs=%d\n", dn, cms != nil, dms != nil, rs != nil); return 0; }
  id<MTLBuffer> out = [d newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared]; memset(out.contents, 0xEE, 64 * 64 * 4);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
  MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
  rp.colorAttachments[0].texture = cms; rp.colorAttachments[0].resolveTexture = rs; rp.colorAttachments[0].loadAction = MTLLoadActionClear;
  rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1); rp.colorAttachments[0].storeAction = MTLStoreActionMultisampleResolve;
  rp.depthAttachment.texture = dms; rp.depthAttachment.loadAction = MTLLoadActionClear; rp.depthAttachment.clearDepth = 1.0; rp.depthAttachment.storeAction = MTLStoreActionDontCare;
  id<MTLRenderCommandEncoder> re = [cb renderCommandEncoderWithDescriptor:rp];
  [re setRenderPipelineState:ps]; [re setDepthStencilState:ds];
  float z1 = 0.5f, z2 = 0.75f; float red[4] = {1, 0, 0, 1}, green[4] = {0, 1, 0, 1};
  [re setVertexBytes:&z1 length:sizeof z1 atIndex:0]; [re setFragmentBytes:red length:sizeof red atIndex:0]; [re drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:6];
  [re setVertexBytes:&z2 length:sizeof z2 atIndex:0]; [re setFragmentBytes:green length:sizeof green atIndex:0]; [re drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:6];
  [re endEncoding];
  id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
  [be copyFromTexture:rs sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1) toBuffer:out destinationOffset:0 destinationBytesPerRow:64 * 4 destinationBytesPerImage:64 * 64 * 4];
  [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("TGT       %s eroare GPU: %s\n", dn, cb.error.localizedDescription.UTF8String); return 0; }
  const uint8_t *px = (const uint8_t *)out.contents + (32 * 64 + 32) * 4;
  printf("TGT       %s pixel central: %02x%02x%02x%02x (așteptat ff0000ff: roșul din față, verdele din spate respins de adâncime)\n", dn, px[0], px[1], px[2], px[3]);
  int ok = px[0] == 0xff && px[1] == 0 && px[2] == 0 && px[3] == 0xff;
  [cms release]; [dms release]; [rs release]; [out release]; [q release]; [ps release]; [ds release]; [vf release]; [ff release]; [lib release];
  return ok;
}

int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  if (argc >= 4 && !strcmp(argv[2], "control")) {          // copil: fără gardă, descriptorul WeatherMaps pe dispozitivul argv[3]
    signal(SIGABRT, onAbort);
    NSArray *all = MTLCopyAllDevices(); unsigned i = (unsigned)atoi(argv[3]);
    if (i >= all.count) return 3;
    id<MTLDevice> d = all[i];
    id t = [d newTextureWithDescriptor:desc(MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
    printf("TGT_CONTROL_CREATED %d\n", t != nil); return 0;
  }
  if (argc >= 4 && !strcmp(argv[2], "memctl")) {           // copil: CU gardă, memoryless pe dispozitivul argv[3] trebuie să rămână neatins
    signal(SIGABRT, onAbort);
    void *hh = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL); int (*in)(void) = hh ? (int (*)(void))dlsym(hh, "gg_hao_texguard_install") : NULL;
    if (!in) return 4;
    in();
    NSArray *all = MTLCopyAllDevices(); unsigned i = (unsigned)atoi(argv[3]);
    if (i >= all.count) return 3;
    id<MTLTexture> t = [all[i] newTextureWithDescriptor:desc(MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, MTLStorageModeMemoryless, MTLTextureUsageRenderTarget)];
    printf("TGT_MEM %lu\n", (unsigned long)(t ? t.storageMode : 99)); return t && t.storageMode == MTLStorageModeMemoryless ? 0 : 5;
  }
  if (argc < 2) return 2;
  NSArray *all = MTLCopyAllDevices();
  // 1) control în procese copil, înainte de a încărca biblioteca
  for (unsigned i = 0; i < all.count; i++) {
    const char *dn = [[all[i] name] UTF8String];
    char idx[8]; snprintf(idx, sizeof idx, "%u", i);
    char *cargv[] = { argv[0], argv[1], "control", idx, NULL }; pid_t pid; int st = 0;
    if (posix_spawn(&pid, argv[0], NULL, NULL, cargv, environ) != 0) { res(0, dn, "control: nu pot porni procesul copil"); continue; }
    waitpid(pid, &st, 0);
    int aborted = WIFEXITED(st) && WEXITSTATUS(st) == 77;
    printf("TGT       %s control fără gardă: %s\n", dn, aborted ? "aserție Metal → oprit (reproduce GG-ISS-033)" : WIFEXITED(st) ? "a creat textura (driverul o acceptă)" : "alt sfârșit");
    if (aborted) gPass++; else printf("TGT INFO %s: controlul nu reproduce defectul pe acest GPU\n", dn);
  }
  // 1b) memoryless cu garda încărcată, în procese copil: garda NU îl atinge (aserția Metal originală rămâne, sau textura rămâne memoryless)
  for (unsigned i = 0; i < all.count; i++) {
    const char *dn = [[all[i] name] UTF8String];
    char idx[8]; snprintf(idx, sizeof idx, "%u", i);
    char *cargv[] = { argv[0], argv[1], "memctl", idx, NULL }; pid_t pid; int st = 0;
    if (posix_spawn(&pid, argv[0], NULL, NULL, cargv, environ) != 0) { res(0, dn, "memoryless: nu pot porni procesul copil"); continue; }
    waitpid(pid, &st, 0);
    int code = WIFEXITED(st) ? WEXITSTATUS(st) : 128 + WTERMSIG(st);
    char w[160]; snprintf(w, sizeof w, "memoryless cu garda: %s (cod %d)", code == 77 ? "aserția Metal originală rămâne, garda nu-l atinge" :
                          code == 0 ? "textura rămâne memoryless (driverul îl acceptă), garda nu-l atinge" : "garda l-a schimbat sau alt sfârșit", code);
    res(code == 77 || code == 0, dn, w);
  }
  // 2) biblioteca K1f: emularea ASTC (K1e, forțată) + garda
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("TGT nu pot încărca biblioteca: %s\nTGT REZULTAT FAIL\n", dlerror()); return 1; }
  int (*ramp)(int) = (int (*)(int))dlsym(h, "gg_hao_weather_ramp_install");
  int (*inst)(void) = (int (*)(void))dlsym(h, "gg_hao_texguard_install");
  void (*stats)(unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_texguard_stats");
  if (!ramp || !inst || !stats) { printf("TGT lipsesc exporturile (ramp=%d inst=%d stats=%d)\nTGT REZULTAT FAIL\n", ramp != NULL, inst != NULL, stats != NULL); return 1; }
  printf("TGT rampa/ASTC K1e (forțat): %d\n", ramp(1));
  printf("TGT garda: stare %d\n", inst());
  for (id<MTLDevice> d in all) {
    const char *dn = d.name.UTF8String;
    printf("TGT --- %s (lowPower=%d, Apple1=%d)\n", dn, d.lowPower, [d supportsFamily:MTLGPUFamilyApple1]);
    struct { const char *n; MTLPixelFormat f; MTLTextureType t; NSUInteger s; MTLStorageMode m; MTLTextureUsage u; MTLStorageMode want; } cs[] = {
      { "adâncime multisample Shared (WeatherMaps)", MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget, MTLStorageModePrivate },
      { "adâncime 2D Shared", MTLPixelFormatDepth32Float, MTLTextureType2D, 1, MTLStorageModeShared, MTLTextureUsageRenderTarget, MTLStorageModePrivate },
      { "adâncime+stencil 2D Managed", MTLPixelFormatDepth32Float_Stencil8, MTLTextureType2D, 1, MTLStorageModeManaged, MTLTextureUsageRenderTarget, MTLStorageModePrivate },
      { "culoare multisample Shared", MTLPixelFormatRGBA8Unorm, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget, MTLStorageModePrivate },
      { "adâncime 2D array (3 felii) Shared", MTLPixelFormatDepth32Float, MTLTextureType2DArray, 1, MTLStorageModeShared, MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead, MTLStorageModePrivate },
      { "control: culoare 2D Managed rămâne Managed", MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, MTLStorageModeManaged, MTLTextureUsageShaderRead, MTLStorageModeManaged },
      { "control: adâncime multisample Private rămâne Private", MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, MTLStorageModePrivate, MTLTextureUsageRenderTarget, MTLStorageModePrivate },
    };
    for (unsigned k = 0; k < sizeof cs / sizeof *cs; k++) {
      MTLTextureDescriptor *x = desc(cs[k].f, cs[k].t, cs[k].s, cs[k].m, cs[k].u);
      id<MTLTexture> t = [d newTextureWithDescriptor:x];
      char w[200]; snprintf(w, sizeof w, "%s → %s (storage %lu, fmt %lu, samples %lu; descriptorul aplicației: storage %lu)", cs[k].n, t ? "creată" : "nil",
                            (unsigned long)(t ? t.storageMode : 99), (unsigned long)(t ? t.pixelFormat : 0), (unsigned long)(t ? t.sampleCount : 0), (unsigned long)x.storageMode);
      BOOL same = t && t.textureType == x.textureType && t.width == x.width && t.height == x.height && t.depth == x.depth && t.arrayLength == x.arrayLength &&
                  t.mipmapLevelCount == x.mipmapLevelCount && t.usage == x.usage;     // tot restul descriptorului păstrat
      res(t && same && t.storageMode == cs[k].want && t.pixelFormat == cs[k].f && t.sampleCount == cs[k].s && x.storageMode == cs[k].m, dn, w);
      [t release];
    }
    res(renderCheck(d, dn), dn, "randare cu adâncime multisample convertită: testul de adâncime corect");
    MTLTextureDescriptor *a = desc((MTLPixelFormat)212, MTLTextureType2D, 1, MTLStorageModeManaged, MTLTextureUsageShaderRead);
    a.width = 512; a.height = 512;
    id<MTLTexture> at = [d newTextureWithDescriptor:a];
    char w2[120]; snprintf(w2, sizeof w2, "ASTC 8×8 (K1e) înlănțuit cu garda → %s fmt %lu", at ? "creată" : "nil", (unsigned long)(at ? at.pixelFormat : 0));
    res(at && at.pixelFormat == MTLPixelFormatRGBA8Unorm, dn, w2);
    [at release];
  }
  unsigned fx = 0, hb = 0, dc = 0, hc = 0; stats(&fx, &hb, &dc, &hc);
  printf("TGT statistici gardă: convertite=%u heap_invalid=%u clase_dispozitiv=%u clase_heap=%u\n", fx, hb, dc, hc);
  printf("TGT REZULTAT %s (PASS=%d FAIL=%d)\n", gFail == 0 && gPass > 0 ? "PASS" : "FAIL", gPass, gFail);
  return gFail ? 1 : 0;
}}
