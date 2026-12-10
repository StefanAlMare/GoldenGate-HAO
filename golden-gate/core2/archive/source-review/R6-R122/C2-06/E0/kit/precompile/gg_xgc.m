// GG-C2-49 · CORE2 · proces auxiliar nativ x86_64 (fără HAO, fără watchdog): compilează exact pipeline-ul CoreAnimation
// care blochează procesul GPU WebKit (com.apple.coreanimation.PBGRAXb_Xgc: VfxXgb + Xgc, BGRA8Unorm, fără blending)
// din bitcode-ul AIR scris de captura r2 (împachetat ca metallib) și măsoară timpul. Nu scrie nimic în afară de cache-ul Metal propriu al procesului.
#import <Metal/Metal.h>
#include <stdio.h>
#include <stdlib.h>
#include <mach/mach_time.h>
#include <unistd.h>
extern int _set_user_dir_suffix(const char *);
static double now_ms(void){ static mach_timebase_info_data_t tb; if(!tb.denom) mach_timebase_info(&tb); return (double)mach_absolute_time()*tb.numer/tb.denom/1e6; }
int main(int argc,const char**argv){ @autoreleasepool{
  // gg_xgc <metallib> <vertex> <fragment> <limită s> <reflecție 0/1>
  if(argc<6){ puts("uz: gg_xgc lib.metallib VfxXgb Xgc 900 1"); return 1; }
  const char *path=argv[1], *vn=argv[2], *fn=argv[3]; int lim=atoi(argv[4]), refl=atoi(argv[5]);
  // GG-C2-52: în spațiul de cache al clientului (sufix DIRHELPER + identitatea bundle-ului din __info_plist), înainte de orice Metal
  const char *suf=getenv("GG_DIR_SUFFIX"); if(suf && *suf){ int r=_set_user_dir_suffix(suf); printf("GG_XGC sufix=%s rc=%d\n", suf, r); }
  char cd[1024]={0}; confstr(_CS_DARWIN_USER_CACHE_DIR, cd, sizeof cd);
  printf("GG_XGC bundle=%s cache=%s\n", NSBundle.mainBundle.bundleIdentifier.UTF8String?:"(nil)", cd);
  id<MTLDevice> d = MTLCreateSystemDefaultDevice(); if(!d){ puts("GG_XGC device=nil"); return 2; }
  printf("GG_XGC device=%s\n", d.name.UTF8String);
  NSError *e=nil; NSURL *u=[NSURL fileURLWithPath:@(path)];
  double t0=now_ms(); id<MTLLibrary> L=[d newLibraryWithURL:u error:&e];
  if(!L){ printf("GG_XGC library FAIL %s\n", e.description.UTF8String); return 3; }
  printf("GG_XGC library ok %.0f ms, %lu funcții\n", now_ms()-t0, (unsigned long)L.functionNames.count);
  id<MTLFunction> V=[L newFunctionWithName:@(vn)], F=[L newFunctionWithName:@(fn)];
  if(!V||!F){ printf("GG_XGC lipsă %s=%d %s=%d; nume Xg*/VfxXg*:", vn,!!V, fn,!!F); int k=0;
    for(NSString*s in L.functionNames) if(([s hasPrefix:@"Xg"]||[s hasPrefix:@"VfxXg"])&&k++<40) printf(" %s", s.UTF8String); puts(""); return 4; }
  MTLRenderPipelineDescriptor *p=[MTLRenderPipelineDescriptor new]; p.label=@"com.apple.coreanimation.PBGRAXb_Xgc";
  p.vertexFunction=V; p.fragmentFunction=F; p.colorAttachments[0].pixelFormat=MTLPixelFormatBGRA8Unorm; p.colorAttachments[0].blendingEnabled=NO;
  __block int done=0; __block double ms=0; __block NSString *err=nil; double t1=now_ms();
  printf("GG_XGC BEGIN %s+%s reflecție=%d\n", vn, fn, refl); fflush(stdout);
  MTLPipelineOption o = refl ? MTLPipelineOptionArgumentInfo : MTLPipelineOptionNone;
  [d newRenderPipelineStateWithDescriptor:p options:o completionHandler:^(id<MTLRenderPipelineState> s, MTLRenderPipelineReflection *r, NSError *x){ ms=now_ms()-t1; err=s?nil:(x.description?:@"nil"); done=1; }];
  for(int i=1; !done && i<=lim; i++){ sleep(1); if(i%30==0 && !done){ printf("GG_XGC încă compilează t=%ds\n", i); fflush(stdout);} }
  if(!done){ printf("GG_XGC TIMEOUT după %d s (nu s-a terminat)\n", lim); return 5; }
  if(err){ printf("GG_XGC END FAIL ms=%.0f %s\n", ms, err.UTF8String); return 6; }
  printf("GG_XGC END ok ms=%.0f\n", ms); return 0; } }
