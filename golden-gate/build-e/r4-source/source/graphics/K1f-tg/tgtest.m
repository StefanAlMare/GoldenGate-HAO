// GG-R4 P13: proba privată a gărzii de descriptori de textură (TexGuard.m) din K1f, încărcată în acest program de test.
// Pe fiecare GPU: (control, într-un proces copil fără gardă) descriptorul WeatherMaps oprește procesul; cu garda: texturile de
// adâncime/stencil și multisample cerute Shared/Managed se creează Private, fără aserție, cu toate celelalte proprietăți neschimbate
// (format, dimensiuni, felii, mipmap-uri, usage); texturile valide rămân neatinse; memoryless NU e atins (proces copil cu garda:
// eroarea Metal originală rămâne); texturile convertite merg ca atașamente (MSAA curățat și rezolvat, adâncime curățată și citită prin blit; proces copil);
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

// Verificarea texturilor convertite ca atașamente, FĂRĂ pipeline de randare: un program nativ simplu nu are shim-ul de layout
// Metal 27 al adaptorului (metal-adapter/README), iar driverul 2019 cade la primul pipeline de randare
// (-[_MTLFunctionInternal attributes], văzut în P13 18:17). Procesele reale îl au; proba nu depinde de el.
// Trecerea 1: culoare MSAA + adâncime MSAA (cerute Shared, convertite) curățate, culoarea rezolvată în 2D Private.
// Trecerea 2: adâncime 2D (cerută Shared, convertită) curățată la 0.25 și păstrată. Ambele citite prin blit.
static int renderCheck(id<MTLDevice> d, const char *dn) {
  id<MTLTexture> cms = [d newTextureWithDescriptor:desc(MTLPixelFormatRGBA8Unorm, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
  id<MTLTexture> dms = [d newTextureWithDescriptor:desc(MTLPixelFormatDepth32Float, MTLTextureType2DMultisample, 4, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
  id<MTLTexture> rs = [d newTextureWithDescriptor:desc(MTLPixelFormatRGBA8Unorm, MTLTextureType2D, 1, MTLStorageModePrivate, MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead)];
  id<MTLTexture> dz = [d newTextureWithDescriptor:desc(MTLPixelFormatDepth32Float, MTLTextureType2D, 1, MTLStorageModeShared, MTLTextureUsageRenderTarget)];
  if (!cms || !dms || !rs || !dz) { printf("TGT       %s texturi: cms=%d dms=%d rs=%d dz=%d\n", dn, cms != nil, dms != nil, rs != nil, dz != nil); return 0; }
  id<MTLBuffer> out = [d newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared]; memset(out.contents, 0xEE, 64 * 64 * 4);
  id<MTLBuffer> dout = [d newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared]; memset(dout.contents, 0xEE, 64 * 64 * 4);
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
  MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
  rp.colorAttachments[0].texture = cms; rp.colorAttachments[0].resolveTexture = rs; rp.colorAttachments[0].loadAction = MTLLoadActionClear;
  rp.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 1); rp.colorAttachments[0].storeAction = MTLStoreActionMultisampleResolve;
  rp.depthAttachment.texture = dms; rp.depthAttachment.loadAction = MTLLoadActionClear; rp.depthAttachment.clearDepth = 1.0; rp.depthAttachment.storeAction = MTLStoreActionDontCare;
  id<MTLRenderCommandEncoder> re = [cb renderCommandEncoderWithDescriptor:rp]; [re endEncoding];
  MTLRenderPassDescriptor *rp2 = [MTLRenderPassDescriptor renderPassDescriptor];
  rp2.depthAttachment.texture = dz; rp2.depthAttachment.loadAction = MTLLoadActionClear; rp2.depthAttachment.clearDepth = 0.25; rp2.depthAttachment.storeAction = MTLStoreActionStore;
  id<MTLRenderCommandEncoder> re2 = [cb renderCommandEncoderWithDescriptor:rp2]; [re2 endEncoding];
  id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
  [be copyFromTexture:rs sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1) toBuffer:out destinationOffset:0 destinationBytesPerRow:64 * 4 destinationBytesPerImage:64 * 64 * 4];
  [be copyFromTexture:dz sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1) toBuffer:dout destinationOffset:0 destinationBytesPerRow:64 * 4 destinationBytesPerImage:64 * 64 * 4];
  [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("TGT       %s eroare GPU: %s\n", dn, cb.error.localizedDescription.UTF8String); return 0; }
  const uint8_t *px = (const uint8_t *)out.contents + (32 * 64 + 32) * 4;
  float dv = ((const float *)dout.contents)[32 * 64 + 32];
  printf("TGT       %s MSAA rezolvat: %02x%02x%02x%02x (așteptat ff0000ff); adâncime convertită citită: %.4f (așteptat 0.2500)\n", dn, px[0], px[1], px[2], px[3], dv);
  int ok = px[0] == 0xff && px[1] == 0 && px[2] == 0 && px[3] == 0xff && dv > 0.2499f && dv < 0.2501f;
  [cms release]; [dms release]; [rs release]; [dz release]; [out release]; [dout release]; [q release];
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
  if (argc >= 4 && !strcmp(argv[2], "render")) {           // copil: CU gardă, texturile convertite folosite ca atașamente pe argv[3]
    signal(SIGABRT, onAbort);
    void *hh = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL); int (*in)(void) = hh ? (int (*)(void))dlsym(hh, "gg_hao_texguard_install") : NULL;
    if (!in) return 4;
    in();
    NSArray *all = MTLCopyAllDevices(); unsigned i = (unsigned)atoi(argv[3]);
    if (i >= all.count) return 3;
    return renderCheck(all[i], [[all[i] name] UTF8String]) ? 0 : 1;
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
    {   // atașamentele convertite, într-un proces copil cu garda (o aserție acolo nu oprește restul probei)
      unsigned di = (unsigned)[all indexOfObject:d]; char idx[8]; snprintf(idx, sizeof idx, "%u", di);
      char *cargv[] = { argv[0], argv[1], "render", idx, NULL }; pid_t pid; int st = 0;
      if (posix_spawn(&pid, argv[0], NULL, NULL, cargv, environ) != 0) res(0, dn, "atașamente: nu pot porni procesul copil");
      else { waitpid(pid, &st, 0); int code = WIFEXITED(st) ? WEXITSTATUS(st) : 128 + WTERMSIG(st);
             char w[160]; snprintf(w, sizeof w, "atașamente convertite (MSAA curățat și rezolvat, adâncime curățată și citită prin blit): cod %d%s", code, code == 77 ? " (aserție/abort)" : "");
             res(code == 0, dn, w); }
    }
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
