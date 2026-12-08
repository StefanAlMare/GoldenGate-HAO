// GG-NVFLICKER-P10 fixture: copia drumului de luminozitate din QuartzCore/WindowServer (MetalContext::calculate_average_luma, cale compute):
//  compute citește o textură și scrie media într-o felie de 256 B a unui buffer din pool → blit synchronizeResource:(buffer) → addCompletedHandler → contents.
//  În același buffer, CPU scrie date noi în alte felii (ca datele de desen din MetalBufferPool) și GPU le citește în aceeași comandă.
//  Variante: M  = buffer managed + synchronizeResource (ca WindowServer pe placa discretă);
//            MW = M + scrieri CPU în alte felii cu didModifyRange, cât timp alte comenzi sunt în zbor;
//            S  = buffer shared, fără synchronizeResource (comportamentul „memorie unificată”, candidatul de reparație);
//            SW = S + scrieri CPU în alte felii.
//  Verifică 3 lucruri: (1) luminozitatea citită e corectă; (2) GPU vede datele proaspete scrise de CPU; (3) datele CPU nu sunt suprascrise
//  de sincronizarea unei comenzi anterioare. Măsoară și viteza (operații/s).
// Uz: nv10 intel|nvidia M|MW|S|SW N. Doar citire; procesul propriu; nimic instalat.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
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
 "  if(li==0){ out[0]=acc[0]; uint cs=0; for(uint b=0;b<256;b++) cs+=cpu[b]; out[1]=float4(float(cs),0,0,0); } }\n";
#define NT 4
#define TS 32
#define SLOT 256
#define NSLOT 64
#define INFL 8
static atomic_long G_good, G_bad, G_zero, G_stale, G_gpuold, G_clob, G_err;
static float G_worst=0; static char G_ex[6][200]; static atomic_int G_nex;
static uint8_t pat(int i,int b){ return (uint8_t)(i*13+b); }
static void addex(const char*s){ int k=atomic_fetch_add(&G_nex,1); if(k<6) snprintf(G_ex[k],sizeof G_ex[k],"%s",s); }
int main(int argc,char**argv){ @autoreleasepool{
  setvbuf(stdout,NULL,_IOLBF,0);
  if(argc<4){ fprintf(stderr,"uz: nv10 intel|nvidia M|MW|S|SW N\n"); return 2; }
  id<MTLDevice> dev=nil; for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(argv[1],"intel"))==(d.lowPower?1:0)) dev=d;
  if(!dev){ printf("NU găsesc %s\n",argv[1]); return 3; }
  const char*V=argv[2]; int N=atoi(argv[3]); int shared=(V[0]=='S'), cpuw=(V[1]=='W');
  NSError*err=nil; id<MTLLibrary> lib=[dev newLibraryWithSource:SRC options:nil error:&err]; if(!lib){ printf("NU compilează: %s\n",err.description.UTF8String); return 4; }
  id<MTLComputePipelineState> ps=[dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"lum"] error:&err]; if(!ps){ printf("NU pipeline: %s\n",err.description.UTF8String); return 5; }
  id<MTLCommandQueue> q=[dev newCommandQueue];
  id<MTLTexture> T[NT]; float expR[NT];
  for(int i=0;i<NT;i++){ MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:TS height:TS mipmapped:NO];
    d.usage=MTLTextureUsageShaderRead; d.storageMode=MTLStorageModeManaged; T[i]=[dev newTextureWithDescriptor:d];
    static uint8_t px[TS*TS*4]; uint8_t v=(uint8_t)(30+i*60); for(int p=0;p<TS*TS;p++){ px[p*4]=v; px[p*4+1]=(uint8_t)(255-v); px[p*4+2]=(uint8_t)(v/2); px[p*4+3]=255; }
    [T[i] replaceRegion:MTLRegionMake2D(0,0,TS,TS) mipmapLevel:0 withBytes:px bytesPerRow:TS*4]; expR[i]=v/255.0f; }
  id<MTLBuffer> pool=[dev newBufferWithLength:SLOT*NSLOT options:(shared?MTLResourceStorageModeShared:MTLResourceStorageModeManaged)];
  memset(pool.contents,0xEE,SLOT*NSLOT); if(!shared) [pool didModifyRange:NSMakeRange(0,SLOT*NSLOT)];
  printf("DEV %s unified=%d; varianta %s (%s%s); %d operații, până la %d în zbor\n",dev.name.UTF8String,(int)dev.hasUnifiedMemory,V,
    shared?"buffer shared, fără synchronizeResource":"buffer managed + synchronizeResource",cpuw?" + scrieri CPU în alte felii":"",N,INFL);
  dispatch_semaphore_t inflight=dispatch_semaphore_create(INFL);
  uint64_t t0=mach_absolute_time();
  for(int i=0;i<N;i++){ dispatch_semaphore_wait(inflight,DISPATCH_TIME_FOREVER);
    int slot=i%32, cs=32+(i%32), ti=(i+i/32)%NT; NSUInteger off=(NSUInteger)slot*SLOT, coff=(NSUInteger)cs*SLOT; float e=expR[ti]*TS*TS;
    uint32_t expC=0; uint8_t*c=(uint8_t*)pool.contents+coff;
    if(cpuw){ for(int b=0;b<SLOT;b++) c[b]=pat(i,b); if(!shared) [pool didModifyRange:NSMakeRange(coff,SLOT)]; }
    for(int b=0;b<SLOT;b++) expC+=c[b];
    id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLComputeCommandEncoder> ce=[cb computeCommandEncoder];
    [ce setComputePipelineState:ps]; [ce setTexture:T[ti] atIndex:0]; [ce setBuffer:pool offset:off atIndex:0]; [ce setBuffer:pool offset:coff atIndex:1];
    [ce dispatchThreadgroups:MTLSizeMake(1,1,1) threadsPerThreadgroup:MTLSizeMake(64,1,1)]; [ce endEncoding];
    if(!shared){ id<MTLBlitCommandEncoder> be=[cb blitCommandEncoder]; [be synchronizeResource:pool]; [be endEncoding]; }
    [cb addCompletedHandler:^(id<MTLCommandBuffer> b){
      char m[200]; if(b.status!=MTLCommandBufferStatusCompleted){ atomic_fetch_add(&G_err,1); snprintf(m,sizeof m,"op %d: comanda GPU în stare %ld (%s)",i,(long)b.status,b.error.localizedDescription.UTF8String?:""); addex(m); }
      float*o=(float*)((uint8_t*)pool.contents+off); float r=o[0], w=o[3], g=o[4]; float d=fabsf(r-e)/e;
      if(w==TS*TS && d<0.01f) atomic_fetch_add(&G_good,1);
      else { atomic_fetch_add(&G_bad,1); if(r==0&&w==0) atomic_fetch_add(&G_zero,1); if(((uint32_t*)o)[0]==0xEEEEEEEEu) atomic_fetch_add(&G_stale,1); if(d>G_worst) G_worst=d;
        snprintf(m,sizeof m,"op %d felia %d: luminozitate %.1f (corect %.1f), pixeli %.0f (corect %d)",i,slot,r,e,w,TS*TS); addex(m); }
      if(w==TS*TS && fabsf(g-(float)expC)>0.5f){ atomic_fetch_add(&G_gpuold,1); snprintf(m,sizeof m,"op %d: GPU a văzut date CPU vechi (sumă %.0f, corect %u)",i,g,expC); addex(m); }
      if(cpuw){ const uint8_t*cc=(const uint8_t*)pool.contents+coff; int bad=0; for(int bb=0;bb<SLOT;bb++) if(cc[bb]!=pat(i,bb)){ bad++; }
        if(bad){ atomic_fetch_add(&G_clob,1); snprintf(m,sizeof m,"op %d: %d octeți scriși de CPU au fost suprascriși după sincronizare",i,bad); addex(m); } }
      dispatch_semaphore_signal(inflight); }];
    [cb commit]; }
  for(int k=0;k<INFL;k++) dispatch_semaphore_wait(inflight,DISPATCH_TIME_FOREVER);
  mach_timebase_info_data_t tb; mach_timebase_info(&tb); double sec=(double)(mach_absolute_time()-t0)*tb.numer/tb.denom/1e9;
  printf("REZULTAT %s %s: luminozitate corectă %ld, greșită %ld (zero %ld, neatinsă %ld; abatere maximă %.0f%%) | GPU a văzut date CPU vechi %ld | date CPU suprascrise %ld | erori GPU %ld | %.0f op/s\n",
    argv[1],V,(long)G_good,(long)G_bad,(long)G_zero,(long)G_stale,G_worst*100,(long)G_gpuold,(long)G_clob,(long)G_err,N/sec);
  int ne=atomic_load(&G_nex); for(int k=0;k<6 && k<ne;k++) printf("  exemplu: %s\n",G_ex[k]);
  printf("GATA\n"); return 0; }}
