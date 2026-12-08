// GG-NVFLICKER-P11 fixture: calificarea privată a reparației pentru GG-ISS-035.
//  P10 a arătat: pe NVIDIA, synchronizeResource pe un buffer MANAGED copiază înapoi tot bufferul și suprascrie datele scrise între timp de CPU
//  în alte felii ale aceluiași buffer (iar GPU le vede apoi vechi). În WindowServer, același buffer „extern” e folosit de măsurarea
//  luminozității (sincronizat) și de desenul contururilor (stroke_lines/stroke_arcs, date scrise de CPU).
//  race <intel|nvidia> <V> <N> <INFL> <0|A|B>
//     V: M, MW (ca în P10); MWn = scrieri CPU + didModifyRange fără synchronizeResource; Msep = luminozitatea și datele CPU în buffere separate;
//        S, SW = buffer shared.  INFL = câte comenzi în zbor (1 = fără suprapunere).
//     reparația candidată, instalată doar în procesul acesta și doar pe placa fără memorie unificată:
//        A = bufferele cerute MANAGED se creează SHARED (memorie unificată, ca pe Apple silicon); apelurile didModifyRange/synchronizeResource rămân;
//        B = A + gărzi: didModifyRange: și synchronizeResource: devin no-op pentru resursele shared.
//  perf <intel|nvidia> <managed|shared> <KiB> <desene> : cost GPU pentru citirea vârfurilor dintr-un buffer de mărimea dată.
// Doar citire: totul se întâmplă în procesul propriu; nimic instalat.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <math.h>
#include <mach/mach_time.h>
static NSString *SRC=@"#include <metal_stdlib>\nusing namespace metal;\n"
 "kernel void lum(texture2d<float, access::read> t [[texture(0)]], device float4* out [[buffer(0)]], const device uchar* cpu [[buffer(1)]],\n"
 "  uint li [[thread_index_in_threadgroup]], uint n [[threads_per_threadgroup]]) {\n"
 "  threadgroup float4 acc[64]; float4 s=float4(0); uint W=t.get_width(), H=t.get_height();\n"
 "  for(uint p=li; p<W*H; p+=n){ float4 c=t.read(uint2(p%W,p/W)); s+=float4(c.rgb,1.0); }\n"
 "  acc[li]=s; threadgroup_barrier(mem_flags::mem_threadgroup);\n"
 "  for(uint k=n/2;k>0;k>>=1){ if(li<k) acc[li]+=acc[li+k]; threadgroup_barrier(mem_flags::mem_threadgroup); }\n"
 "  if(li==0){ out[0]=acc[0]; uint cs=0; for(uint b=0;b<256;b++) cs+=cpu[b]; out[1]=float4(float(cs),0,0,0); } }\n"
 "struct VO{ float4 p [[position]]; float s [[point_size]]; };\n"
 "vertex VO vs(uint vid [[vertex_id]], const device float4* v [[buffer(0)]]){ VO o; o.p=float4(v[vid].x+2.5, v[vid].y, 0, 1); o.s=1; return o; }\n"
 "fragment float4 fs(){ return float4(1); }\n";
#define NT 4
#define TS 32
#define SLOT 256
#define INFL_MAX 8
static atomic_long G_good, G_bad, G_zero, G_stale, G_gpuold, G_clob, G_err, G_conv, G_skipd, G_skips;
static float G_worst=0; static char G_ex[6][200]; static atomic_int G_nex;
static uint8_t pat(int i,int b){ return (uint8_t)(i*13+b); }
static void addex(const char*s){ int k=atomic_fetch_add(&G_nex,1); if(k<6) snprintf(G_ex[k],sizeof G_ex[k],"%s",s); }
// ---- reparația candidată (în proces) ----
static IMP o_nbl, o_nbb, o_dmr, o_sync;
static NSUInteger fixopt(NSUInteger opt){ if((opt & 0xF0)==MTLResourceStorageModeManaged){ opt=(opt & ~(NSUInteger)0xF0)|MTLResourceStorageModeShared; atomic_fetch_add(&G_conv,1); } return opt; }
static id h_nbl(id self, SEL c, NSUInteger len, NSUInteger opt){ return ((id(*)(id,SEL,NSUInteger,NSUInteger))o_nbl)(self,c,len,fixopt(opt)); }
static id h_nbb(id self, SEL c, const void*p, NSUInteger len, NSUInteger opt){ return ((id(*)(id,SEL,const void*,NSUInteger,NSUInteger))o_nbb)(self,c,p,len,fixopt(opt)); }
static void h_dmr(id self, SEL c, NSRange r){ if([(id<MTLBuffer>)self storageMode]==MTLStorageModeShared){ atomic_fetch_add(&G_skipd,1); return; } ((void(*)(id,SEL,NSRange))o_dmr)(self,c,r); }
static void h_sync(id self, SEL c, id res){ if([(id<MTLResource>)res storageMode]==MTLStorageModeShared){ atomic_fetch_add(&G_skips,1); return; } ((void(*)(id,SEL,id))o_sync)(self,c,res); }
static IMP hook(Class cl, SEL s, IMP n){ Method m=class_getInstanceMethod(cl,s); if(!m) return NULL; IMP o=method_getImplementation(m);
  if(!class_addMethod(cl,s,n,method_getTypeEncoding(m))) o=method_setImplementation(m,n); return o; }
static void shim(id<MTLDevice> dev, id<MTLCommandQueue> q, char mode){
  if(mode!='A' && mode!='B') { printf("REPARAȚIE: nu (comportamentul de azi)\n"); return; }
  if(dev.hasUnifiedMemory){ printf("REPARAȚIE %c: neaplicată (placă cu memorie unificată; rămâne neschimbată)\n",mode); return; }
  Class dc=object_getClass(dev); o_nbl=hook(dc,@selector(newBufferWithLength:options:),(IMP)h_nbl); o_nbb=hook(dc,@selector(newBufferWithBytes:length:options:),(IMP)h_nbb);
  char bcn[120]="-", ecn[120]="-";
  if(mode=='B'){ id<MTLBuffer> tb=[dev newBufferWithLength:256 options:MTLResourceStorageModeShared]; Class bc=object_getClass(tb); snprintf(bcn,sizeof bcn,"%s",class_getName(bc));
    o_dmr=hook(bc,@selector(didModifyRange:),(IMP)h_dmr);
    id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLBlitCommandEncoder> be=[cb blitCommandEncoder]; Class ec=object_getClass(be); snprintf(ecn,sizeof ecn,"%s",class_getName(ec)); [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
    o_sync=hook(ec,@selector(synchronizeResource:),(IMP)h_sync);
    if(!o_dmr || !o_sync){ printf("NU pot instala gărzile (didModifyRange %s, synchronizeResource %s)\n",o_dmr?"ok":"lipsă",o_sync?"ok":"lipsă"); exit(6); } }
  printf("REPARAȚIE %c instalată: placa %s%s%s; buffer %s; blit %s\n",mode,class_getName(dc),o_nbl?" newBufferWithLength:options:":"",o_nbb?" newBufferWithBytes:length:options:":"",bcn,ecn);
  if(!o_nbl){ printf("NU pot instala conversia\n"); exit(6); } }
static id<MTLDevice> pick(const char*n){ id<MTLDevice> r=nil; for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(n,"intel"))==(d.lowPower?1:0)) r=d; return r; }
static const char* smode(id<MTLResource> r){ switch(r.storageMode){ case MTLStorageModeShared: return "shared"; case MTLStorageModeManaged: return "managed"; case MTLStorageModePrivate: return "private"; default: return "?"; } }
static int race(int argc,char**argv){
  if(argc<7){ fprintf(stderr,"uz: nv11 race intel|nvidia V N INFL 0|A|B\n"); return 2; }
  id<MTLDevice> dev=pick(argv[2]); if(!dev){ printf("NU găsesc %s\n",argv[2]); return 3; }
  const char*V=argv[3]; int N=atoi(argv[4]), INFL=atoi(argv[5]); char SH=argv[6][0]; if(INFL<1||INFL>INFL_MAX) INFL=8;
  int shared=(V[0]=='S'), cpuw=(strchr(V,'W')!=NULL), nosync=!strcmp(V,"MWn"), sep=(!strcmp(V,"Msep")||nosync); if(sep) cpuw=1;
  NSError*err=nil; id<MTLLibrary> lib=[dev newLibraryWithSource:SRC options:nil error:&err]; if(!lib){ printf("NU compilează: %s\n",err.description.UTF8String); return 4; }
  id<MTLComputePipelineState> ps=[dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"lum"] error:&err]; if(!ps){ printf("NU pipeline: %s\n",err.description.UTF8String); return 5; }
  id<MTLCommandQueue> q=[dev newCommandQueue];
  shim(dev,q,SH);
  id<MTLTexture> T[NT]; float expR[NT];
  for(int i=0;i<NT;i++){ MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:TS height:TS mipmapped:NO];
    d.usage=MTLTextureUsageShaderRead; d.storageMode=MTLStorageModeManaged; T[i]=[dev newTextureWithDescriptor:d];
    static uint8_t px[TS*TS*4]; uint8_t v=(uint8_t)(30+i*60); for(int p=0;p<TS*TS;p++){ px[p*4]=v; px[p*4+1]=(uint8_t)(255-v); px[p*4+2]=(uint8_t)(v/2); px[p*4+3]=255; }
    [T[i] replaceRegion:MTLRegionMake2D(0,0,TS,TS) mipmapLevel:0 withBytes:px bytesPerRow:TS*4]; expR[i]=v/255.0f; }
  MTLResourceOptions ro=shared?MTLResourceStorageModeShared:MTLResourceStorageModeManaged;
  // MWn: rezultatul în buffer SHARED (se citește fără sincronizare), datele CPU în buffer MANAGED separat cu didModifyRange
  id<MTLBuffer> R=[dev newBufferWithLength:SLOT*64 options:(nosync?MTLResourceStorageModeShared:ro)]; id<MTLBuffer> C=sep?[dev newBufferWithLength:SLOT*32 options:ro]:R;
  memset(R.contents,0xEE,R.length); if(!shared && !nosync) [R didModifyRange:NSMakeRange(0,R.length)];
  if(sep){ memset(C.contents,0xEE,C.length); if(!shared) [C didModifyRange:NSMakeRange(0,C.length)]; }
  printf("DEV %s unified=%d; varianta %s, %d în zbor; bufferul cerut %s, creat %s (date CPU: %s)%s; %d operații\n",dev.name.UTF8String,(int)dev.hasUnifiedMemory,V,INFL,
    shared?"shared":"managed",smode(R),smode(C),nosync?" (rezultatul în buffer shared separat; datele CPU în buffer managed cu didModifyRange, fără synchronizeResource)":(sep?" (luminozitate și date CPU în buffere separate)":""),N);
  dispatch_semaphore_t inflight=dispatch_semaphore_create(INFL);
  uint64_t t0=mach_absolute_time();
  for(int i=0;i<N;i++){ dispatch_semaphore_wait(inflight,DISPATCH_TIME_FOREVER);
    int slot=i%32, ti=(i+i/32)%NT; NSUInteger off=(NSUInteger)slot*SLOT, coff=(NSUInteger)(sep?slot:32+slot)*SLOT; float e=expR[ti]*TS*TS;
    uint32_t expC=0; uint8_t*c=(uint8_t*)C.contents+coff;
    if(cpuw){ for(int b=0;b<SLOT;b++) c[b]=pat(i,b); if(!shared) [C didModifyRange:NSMakeRange(coff,SLOT)]; }
    for(int b=0;b<SLOT;b++) expC+=c[b];
    id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLComputeCommandEncoder> ce=[cb computeCommandEncoder];
    [ce setComputePipelineState:ps]; [ce setTexture:T[ti] atIndex:0]; [ce setBuffer:R offset:off atIndex:0]; [ce setBuffer:C offset:coff atIndex:1];
    [ce dispatchThreadgroups:MTLSizeMake(1,1,1) threadsPerThreadgroup:MTLSizeMake(64,1,1)]; [ce endEncoding];
    if(!shared && !nosync){ id<MTLBlitCommandEncoder> be=[cb blitCommandEncoder]; [be synchronizeResource:R]; [be endEncoding]; }
    [cb addCompletedHandler:^(id<MTLCommandBuffer> b){
      char m[200]; if(b.status!=MTLCommandBufferStatusCompleted){ atomic_fetch_add(&G_err,1); snprintf(m,sizeof m,"op %d: comanda GPU în stare %ld (%s)",i,(long)b.status,b.error.localizedDescription.UTF8String?:""); addex(m); }
      float*o=(float*)((uint8_t*)R.contents+off); float r=o[0], w=o[3]; float d=fabsf(r-e)/e;
      { if(w==TS*TS && d<0.01f) atomic_fetch_add(&G_good,1);
        else { atomic_fetch_add(&G_bad,1); if(r==0&&w==0) atomic_fetch_add(&G_zero,1); if(((uint32_t*)o)[0]==0xEEEEEEEEu) atomic_fetch_add(&G_stale,1); if(d>G_worst) G_worst=d;
          snprintf(m,sizeof m,"op %d felia %d: luminozitate %.1f (corect %.1f), pixeli %.0f (corect %d)",i,slot,r,e,w,TS*TS); addex(m); }
        if(w==TS*TS && fabsf(o[4]-(float)expC)>0.5f){ atomic_fetch_add(&G_gpuold,1); snprintf(m,sizeof m,"op %d: GPU a văzut date CPU vechi (sumă %.0f, corect %u)",i,o[4],expC); addex(m); } }
      if(cpuw){ const uint8_t*cc=(const uint8_t*)C.contents+coff; int bad=0; for(int bb=0;bb<SLOT;bb++) if(cc[bb]!=pat(i,bb)) bad++;
        if(bad){ atomic_fetch_add(&G_clob,1); snprintf(m,sizeof m,"op %d: %d octeți scriși de CPU au fost suprascriși după sincronizare",i,bad); addex(m); } }
      dispatch_semaphore_signal(inflight); }];
    [cb commit]; }
  for(int k=0;k<INFL;k++) dispatch_semaphore_wait(inflight,DISPATCH_TIME_FOREVER);
  for(int k=0;k<INFL;k++) dispatch_semaphore_signal(inflight);
  mach_timebase_info_data_t tb; mach_timebase_info(&tb); double sec=(double)(mach_absolute_time()-t0)*tb.numer/tb.denom/1e9;
  printf("REZULTAT %s %s în_zbor=%d reparație=%c: luminozitate corectă %ld, greșită %ld (zero %ld, neatinsă %ld; abatere maximă %.0f%%) | GPU a văzut date CPU vechi %ld | date CPU suprascrise %ld | erori GPU %ld | %.0f op/s | buffere convertite %ld, didModifyRange sărite %ld, synchronizeResource sărite %ld\n",
    argv[2],V,INFL,SH,(long)G_good,(long)G_bad,(long)G_zero,(long)G_stale,G_worst*100,(long)G_gpuold,(long)G_clob,(long)G_err,N/sec,(long)G_conv,(long)G_skipd,(long)G_skips);
  int ne=atomic_load(&G_nex); for(int k=0;k<6 && k<ne;k++) printf("  exemplu: %s\n",G_ex[k]);
  printf("GATA\n"); return 0; }
static int perf(int argc,char**argv){
  if(argc<6){ fprintf(stderr,"uz: nv11 perf intel|nvidia managed|shared KiB desene\n"); return 2; }
  id<MTLDevice> dev=pick(argv[2]); if(!dev){ printf("NU găsesc %s\n",argv[2]); return 3; }
  int sh=!strcmp(argv[3],"shared"); NSUInteger len=(NSUInteger)atol(argv[4])*1024; int draws=atoi(argv[5]);
  NSError*err=nil; id<MTLLibrary> lib=[dev newLibraryWithSource:SRC options:nil error:&err]; if(!lib){ printf("NU compilează: %s\n",err.description.UTF8String); return 4; }
  MTLRenderPipelineDescriptor*pd=[MTLRenderPipelineDescriptor new]; pd.vertexFunction=[lib newFunctionWithName:@"vs"]; pd.fragmentFunction=[lib newFunctionWithName:@"fs"];
  pd.colorAttachments[0].pixelFormat=MTLPixelFormatRGBA8Unorm;
  id<MTLRenderPipelineState> rp=[dev newRenderPipelineStateWithDescriptor:pd error:&err]; if(!rp){ printf("NU pipeline: %s\n",err.description.UTF8String); return 5; }
  MTLTextureDescriptor*td=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:64 height:64 mipmapped:NO]; td.usage=MTLTextureUsageRenderTarget; td.storageMode=MTLStorageModePrivate;
  id<MTLTexture> rt=[dev newTextureWithDescriptor:td]; id<MTLCommandQueue> q=[dev newCommandQueue];
  id<MTLBuffer> vb=[dev newBufferWithLength:len options:sh?MTLResourceStorageModeShared:MTLResourceStorageModeManaged];
  float*f=(float*)vb.contents; for(NSUInteger k=0;k<len/4;k++) f[k]=(float)((k*2654435761u)%1000)/1000.0f; if(!sh) [vb didModifyRange:NSMakeRange(0,len)];
  NSUInteger nv=len/16; double best=1e9;
  for(int rep=0;rep<5;rep++){ MTLRenderPassDescriptor*rpd=[MTLRenderPassDescriptor renderPassDescriptor]; rpd.colorAttachments[0].texture=rt; rpd.colorAttachments[0].loadAction=MTLLoadActionClear; rpd.colorAttachments[0].storeAction=MTLStoreActionStore;
    uint64_t w0=mach_absolute_time(); id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLRenderCommandEncoder> re=[cb renderCommandEncoderWithDescriptor:rpd]; [re setRenderPipelineState:rp]; [re setVertexBuffer:vb offset:0 atIndex:0];
    for(int d=0;d<draws;d++) [re drawPrimitives:MTLPrimitiveTypePoint vertexStart:0 vertexCount:nv]; [re endEncoding]; [cb commit]; [cb waitUntilCompleted];
    if(cb.status!=MTLCommandBufferStatusCompleted){ printf("NU: comanda GPU în stare %ld\n",(long)cb.status); return 7; }
    mach_timebase_info_data_t tb; mach_timebase_info(&tb); double wall=(double)(mach_absolute_time()-w0)*tb.numer/tb.denom/1e9;
    double g=cb.GPUEndTime-cb.GPUStartTime; if(g<=0) g=wall; if(rep>0 && g>0 && g<best) best=g; }
  printf("DEV %s unified=%d\n",dev.name.UTF8String,(int)dev.hasUnifiedMemory);
  printf("PERF %s %s %lu KiB x %d desene: %.2f ms GPU, %.2f GB/s citire vârfuri\n",argv[2],argv[3],(unsigned long)(len/1024),draws,best*1000,(double)len*draws/best/1e9);
  printf("GATA\n"); return 0; }
int main(int argc,char**argv){ @autoreleasepool{ setvbuf(stdout,NULL,_IOLBF,0);
  if(argc>1 && !strcmp(argv[1],"race")) return race(argc,argv);
  if(argc>1 && !strcmp(argv[1],"perf")) return perf(argc,argv);
  fprintf(stderr,"uz: nv11 race|perf ...\n"); return 2; }}
