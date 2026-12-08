// GG-NVFLICKER-P12 fixture: calificarea privată a modulului EXACT BufCoherence.m (GG-R4 BUFCOH r1), legat în procesul de test.
//  p12 [--modul] race|perf ...   : nv11 (P11) cu modulul instalat înaintea primei enumerări a plăcilor
//  p12 [--modul] scena ...       : nv7 (P7), sticla reală desenată de QuartzCore (CARenderer) offscreen, 12 cadre brute
//  p12 [--modul] luma intel|nvidia DIR eticheta N : scenă QuartzCore (CARenderer) cu 3 CABackdropLayer care urmăresc luminozitatea, contururi
//                                      rotunjite și fundal cu dungi; N cadre fără așteptare între ele (ca WindowServer); compară cadrele cu referința
//  p12 [--modul] nocopy intel|nvidia : buffer NoCopy cerut Managed (ca QuartzCore copy_image_to_texture) + textură liniară din buffer,
//                                      citită de GPU; apoi CPU schimbă datele și GPU trebuie să le vadă
// GG_BUFCOH_DISABLE=1 oprește modulul (proba A/B). Doar citire; procesul propriu; nimic instalat.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdatomic.h>
extern int gg_bufcoh_install(void);
extern int gg_bufcoh_state(void);
extern void gg_bufcoh_stats(unsigned *buffers, unsigned *textures, unsigned *skippedModify, unsigned *skippedSync);
extern int nv7_main(int, char **);
extern int nv11_main(int, char **);
static NSString *K=@"#include <metal_stdlib>\nusing namespace metal;\n"
 "kernel void sumt(texture2d<float, access::read> t [[texture(0)]], device float* out [[buffer(0)]], uint li [[thread_index_in_threadgroup]]) {\n"
 "  if(li!=0) return; float s=0; for(uint y=0;y<t.get_height();y++) for(uint x=0;x<t.get_width();x++) s+=t.read(uint2(x,y)).r; out[0]=s; }\n";

@interface NSObject (P12CAFilter)
+ (id)filterWithType:(NSString *)t;
@end
@interface P12Del : NSObject <CALayerDelegate>
@end
static _Atomic int G_lumaCb;
@implementation P12Del
- (void)backdropLayer:(id)l didChangeLuma:(double)v { (void)l; (void)v; atomic_fetch_add(&G_lumaCb,1); }
- (void)backdropLayer:(id)l didSampleProtectedLuma:(double)v { (void)l; (void)v; }
- (id<CAAction>)actionForLayer:(CALayer *)l forKey:(NSString *)k { (void)l; (void)k; return (id<CAAction>)[NSNull null]; }
@end
static CGColorRef col(double r,double g,double b,double a){ return CGColorCreateSRGB(r,g,b,a); }
static int lumascene(const char*g,const char*dir,const char*tag,int NF){
  id<MTLDevice> dev=nil; for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(g,"intel"))==(d.lowPower?1:0)) dev=d;
  if(!dev){ printf("NU găsesc %s\n",g); return 3; }
  if(NF<24) NF=24; if(NF>240) NF=240;
  const int W=480,H=320; id<MTLCommandQueue> q=[dev newCommandQueue];
  MTLTextureDescriptor*td=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:W height:H mipmapped:NO];
  td.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead; td.storageMode=MTLStorageModePrivate;
  id<MTLTexture> tex=[dev newTextureWithDescriptor:td];
  CARenderer*r=[CARenderer rendererWithMTLTexture:tex options:@{kCARendererMetalCommandQueue:q}];
  if(!r){ printf("NU: CARenderer\n"); return 4; }
  P12Del*del=[P12Del new];
  [CATransaction begin]; [CATransaction setDisableActions:YES];
  CALayer*root=[CALayer layer]; root.frame=CGRectMake(0,0,W,H); root.backgroundColor=col(0.5,0.5,0.5,1); root.delegate=del;
  for(int i=0;i<12;i++){ CALayer*s=[CALayer layer]; s.frame=CGRectMake(i*40,0,20,H); s.backgroundColor=(i%2)?col(1,1,1,1):col(0.1,0.1,0.15,1); s.delegate=del; [root addSublayer:s]; }
  CALayer*grad=[CALayer layer]; grad.frame=CGRectMake(0,0,W,90); grad.backgroundColor=col(0.9,0.2,0.3,1); grad.delegate=del; [root addSublayer:grad];
  for(int i=0;i<6;i++){ CALayer*b=[CALayer layer]; b.frame=CGRectMake(15+i*77,220,62,62); b.cornerRadius=14; b.borderWidth=1.5; b.borderColor=col(1,1,1,0.9);
    b.backgroundColor=col(0.2,0.4,0.9,0.35); b.delegate=del; [root addSublayer:b]; }
  Class BD=NSClassFromString(@"CABackdropLayer"), CF=NSClassFromString(@"CAFilter"); int nbd=0;
  for(int i=0;i<3 && BD;i++){ CALayer*bd=(CALayer*)[BD layer]; bd.frame=CGRectMake(25+i*150,40,125,130); bd.cornerRadius=18; bd.borderWidth=1; bd.borderColor=col(1,1,1,0.8);
    if(CF){ id f=[CF filterWithType:@"gaussianBlur"]; [f setValue:@8 forKey:@"inputRadius"]; bd.filters=@[f]; }
    @try{ [bd setValue:@YES forKey:@"tracksLuma"]; [bd setValue:@YES forKey:@"tracksLumaWhileHidden"]; [bd setValue:@60 forKey:@"lumaUpdateRate"]; }@catch(NSException*e){ printf("NU: tracksLuma (%s)\n",e.reason.UTF8String); }
    bd.delegate=del; [root addSublayer:bd]; nbd++; }
  [CATransaction commit]; [CATransaction flush];
  r.layer=root; r.bounds=CGRectMake(0,0,W,H);
  NSMutableArray*fb=[NSMutableArray array]; for(int f=0;f<NF;f++) [fb addObject:[dev newBufferWithLength:(NSUInteger)W*H*4 options:MTLResourceStorageModeShared]];
  CFTimeInterval t0=CACurrentMediaTime();
  for(int f=0;f<NF;f++){ @autoreleasepool{
    [r beginFrameAtTime:t0+f/60.0 timeStamp:NULL]; [r addUpdateRect:r.bounds]; [r render]; [r endFrame];
    id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLBlitCommandEncoder> be=[cb blitCommandEncoder];
    [be copyFromTexture:tex sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(W,H,1) toBuffer:fb[f] destinationOffset:0 destinationBytesPerRow:W*4 destinationBytesPerImage:W*H*4];
    [be endEncoding]; [cb commit]; if(f==NF-1) [cb waitUntilCompleted]; } }
  CFTimeInterval el=CACurrentMediaTime()-t0;
  const int REF=8; const uint8_t*ref=(const uint8_t*)((id<MTLBuffer>)fb[REF]).contents; int dif=0, maxpx=0, maxd=0, firstdif=-1; long sum=0;
  for(int f=REF+1;f<NF;f++){ const uint8_t*c=(const uint8_t*)((id<MTLBuffer>)fb[f]).contents; int npx=0;
    for(int p=0;p<W*H;p++){ int dd=0; for(int k=0;k<3;k++){ int d=abs((int)c[p*4+k]-(int)ref[p*4+k]); if(d>dd) dd=d; } if(dd>2){ npx++; if(dd>maxd) maxd=dd; } }
    if(npx){ dif++; if(firstdif<0) firstdif=f; if(npx>maxpx) maxpx=npx; } }
  for(int p=0;p<W*H;p++) sum+=ref[p*4]+ref[p*4+1]+ref[p*4+2];
  char path[1024]; snprintf(path,sizeof path,"%s/%s-cadre.raw",dir,tag); FILE*fp=fopen(path,"wb");
  if(fp){ for(int f=REF;f<NF && f<REF+12;f++) fwrite(((id<MTLBuffer>)fb[f]).contents,1,(size_t)W*H*4,fp); fclose(fp); }
  printf("DEV %s unified=%d\n",dev.name.UTF8String,(int)dev.hasUnifiedMemory);
  printf("REZULTAT luma %s %s: %d straturi CABackdropLayer cu urmărirea luminozității; apeluri luminozitate %d; cadre diferite de referință %d din %d (primul %d), pixeli diferiți max %d, diferență maximă %d; medie referință %.1f; %.1f cadre/s\n",
    g,tag,nbd,atomic_load(&G_lumaCb),dif,NF-REF-1,firstdif,maxpx,maxd,(double)sum/(W*H*3),NF/el);
  printf("GATA\n"); return 0; }
static int nocopy(const char *g) {
  id<MTLDevice> dev=nil; for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(g,"intel"))==(d.lowPower?1:0)) dev=d;
  if(!dev){ printf("NU găsesc %s\n",g); return 3; }
  NSError*err=nil; id<MTLLibrary> lib=[dev newLibraryWithSource:K options:nil error:&err]; if(!lib){ printf("NU compilează: %s\n",err.description.UTF8String); return 4; }
  id<MTLComputePipelineState> ps=[dev newComputePipelineStateWithFunction:[lib newFunctionWithName:@"sumt"] error:&err]; if(!ps){ printf("NU pipeline\n"); return 5; }
  id<MTLCommandQueue> q=[dev newCommandQueue];
  const NSUInteger W=64,H=64,BPR=256,LEN=16384*2; void*mem=NULL; if(posix_memalign(&mem,16384,LEN)){ printf("NU memorie\n"); return 6; }
  memset(mem,0,LEN); for(NSUInteger i=0;i<W*H;i++) ((uint8_t*)mem)[i*4]=100;
  id<MTLBuffer> b=[dev newBufferWithBytesNoCopy:mem length:LEN options:MTLResourceStorageModeManaged deallocator:nil];
  if(!b){ printf("REZULTAT nocopy %s: bufferul NoCopy NU s-a creat\n",g); return 7; }
  const char*sm=b.storageMode==MTLStorageModeShared?"shared":(b.storageMode==MTLStorageModeManaged?"managed":"altul");
  id<MTLBuffer> out=[dev newBufferWithLength:16 options:MTLResourceStorageModeShared];
  int okAll=1; char rep[900]=""; 
  SEL linSel=sel_registerName("newLinearTextureWithDescriptor:offset:bytesPerRow:bytesPerImage:"); int hasLin=[(id)b respondsToSelector:linSel];
  for(int variant=0; variant<3; variant++){   // 0: descriptor cu storageMode citit din buffer (ca QuartzCore); 1: descriptor Managed explicit; 2: varianta liniară (ca QuartzCore copy_image_to_texture)
    if(variant==2 && !hasLin){ snprintf(rep+strlen(rep),sizeof rep-strlen(rep)," [varianta 2: bufferul nu are newLinearTextureWithDescriptor]"); continue; }
    MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:W height:H mipmapped:NO];
    d.usage=MTLTextureUsageShaderRead; d.storageMode=variant==0?b.storageMode:MTLStorageModeManaged;
    id<MTLTexture> t= variant<2 ? [b newTextureWithDescriptor:d offset:0 bytesPerRow:BPR]
      : ((id(*)(id,SEL,MTLTextureDescriptor*,NSUInteger,NSUInteger,NSUInteger))objc_msgSend)((id)b,linSel,d,0,BPR,BPR*H);
    if(!t){ okAll=0; snprintf(rep+strlen(rep),sizeof rep-strlen(rep)," [varianta %d: textura NU s-a creat]",variant); continue; }
    float got[2]; for(int pass=0;pass<2;pass++){
      uint8_t val=pass==0?100:200; if(pass==1){ for(NSUInteger i=0;i<W*H;i++) ((uint8_t*)mem)[i*4]=val; [b didModifyRange:NSMakeRange(0,W*H*4)]; }
      id<MTLCommandBuffer> cb=[q commandBuffer]; id<MTLComputeCommandEncoder> ce=[cb computeCommandEncoder]; [ce setComputePipelineState:ps]; [ce setTexture:t atIndex:0]; [ce setBuffer:out offset:0 atIndex:0];
      [ce dispatchThreadgroups:MTLSizeMake(1,1,1) threadsPerThreadgroup:MTLSizeMake(1,1,1)]; [ce endEncoding]; [cb commit]; [cb waitUntilCompleted];
      got[pass]=((float*)out.contents)[0]; float e=W*H*val/255.0f; if(cb.status!=MTLCommandBufferStatusCompleted || fabsf(got[pass]-e)>e*0.01f) okAll=0; }
    snprintf(rep+strlen(rep),sizeof rep-strlen(rep)," [varianta %d: textura %s, GPU a citit %.0f apoi %.0f (corect %.0f apoi %.0f)]",variant,
      t.storageMode==MTLStorageModeShared?"shared":(t.storageMode==MTLStorageModeManaged?"managed":"altul"),got[0],got[1],W*H*100/255.0f,W*H*200/255.0f);
    for(NSUInteger i=0;i<W*H;i++) ((uint8_t*)mem)[i*4]=100; [b didModifyRange:NSMakeRange(0,W*H*4)]; }
  printf("DEV %s unified=%d\n",dev.name.UTF8String,(int)dev.hasUnifiedMemory);
  printf("REZULTAT nocopy %s: buffer cerut managed, creat %s;%s => %s\n",g,sm,rep,okAll?"corect":"PROBLEMĂ");
  b=nil; free(mem); printf("GATA\n"); return 0; }
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout,NULL,_IOLBF,0);
  int a=1, mod=0; if(argc>1 && !strcmp(argv[1],"--modul")){ mod=1; a=2; }
  if(mod){ int r=gg_bufcoh_install(); printf("MODUL BUFCOH: gg_bufcoh_install()=%d (2 = armat, -1 = oprit cu GG_BUFCOH_DISABLE)\n",r); }
  else printf("MODUL BUFCOH: neinstalat (comportamentul de azi)\n");
  if(argc<=a){ fprintf(stderr,"uz: p12 [--modul] race|perf|scena|luma|nocopy ...\n"); return 2; }
  int rc;
  if(!strcmp(argv[a],"race")||!strcmp(argv[a],"perf")) rc=nv11_main(argc-a+1, argv+a-1);
  else if(!strcmp(argv[a],"scena")) rc=nv7_main(argc-a, argv+a);
  else if(!strcmp(argv[a],"nocopy") && argc>a+1) rc=nocopy(argv[a+1]);
  else if(!strcmp(argv[a],"luma") && argc>a+4) rc=lumascene(argv[a+1],argv[a+2],argv[a+3],atoi(argv[a+4]));
  else { fprintf(stderr,"mod necunoscut\n"); return 2; }
  if(mod){ unsigned b=0,t=0,m=0,s=0; gg_bufcoh_stats(&b,&t,&m,&s); printf("BUFCOH contoare: buffere convertite %u, texturi din buffere convertite %u, didModifyRange sărite %u, sincronizări sărite %u (stare %d)\n",b,t,m,s,gg_bufcoh_state()); }
  return rc; }}
