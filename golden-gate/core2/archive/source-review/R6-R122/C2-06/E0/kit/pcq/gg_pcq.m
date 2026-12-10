// GG-C2 PRECOMPILARE r3 · CORE2 · ISS-054 · GG-C2-METAL-PRECOMPILE-R1 · procesul auxiliar generic (x86_64, fără watchdog).
// gg_pcq <intrare> <limită s>: intrarea = director scris de libGGKeplerFramebuffer r3 (v.air, f.air, desc.plist).
// Împachetează bitcode-ul AIR ca metallib (format MTLB, ca mtlb.py), reface descriptorul și compilează pipeline-ul în spațiul de cache
// al clientului: sufixul DIRHELPER din GG_DIR_SUFFIX, identitatea din bundle-ul .app în care agentul îl rulează. Rezultatul e real
// (compilarea Metal a sistemului); nu returnează și nu fabrică nimic pentru client. Ieșire: GG_PCQ END ok|FAIL|TIMEOUT, cod 0/6/5.
#import <Metal/Metal.h>
#include <CommonCrypto/CommonDigest.h>
#include <mach/mach_time.h>
#include <unistd.h>
extern int _set_user_dir_suffix(const char *);
static double now_ms(void){ static mach_timebase_info_data_t tb; if(!tb.denom) mach_timebase_info(&tb); return (double)mach_absolute_time()*tb.numer/tb.denom/1e6; }
static void tag(NSMutableData *b,const char *t,const void *v,uint16_t n){ [b appendBytes:t length:4]; [b appendBytes:&n length:2]; [b appendBytes:v length:n]; }
static NSData *metallib(NSArray<NSString*> *names, NSArray<NSNumber*> *types, NSArray<NSData*> *codes, const uint16_t vers[4]){
  static const uint8_t hdr[16]={0x4d,0x54,0x4c,0x42,0x01,0x80,0x02,0x00,0x09,0x00,0x00,0x81,0x1a,0x00,0x07,0x00};
  NSMutableData *fl=[NSMutableData data]; uint32_t n=(uint32_t)names.count; [fl appendBytes:&n length:4]; uint64_t bco=0;
  for(uint32_t i=0;i<n;i++){ NSMutableData *e=[NSMutableData data]; NSData *bc=codes[i]; const char *nm=names[i].UTF8String; uint8_t ty=types[i].unsignedCharValue;
    unsigned char h[32]; CC_SHA256(bc.bytes,(CC_LONG)bc.length,h); uint64_t sz=bc.length, off[3]={8ull*i,8ull*i,bco};
    tag(e,"NAME",nm,(uint16_t)(strlen(nm)+1)); tag(e,"TYPE",&ty,1); tag(e,"HASH",h,32); tag(e,"MDSZ",&sz,8); tag(e,"OFFT",off,24); tag(e,"VERS",vers,8);
    [e appendBytes:"ENDT" length:4]; uint32_t es=(uint32_t)e.length+4; [fl appendBytes:&es length:4]; [fl appendData:e]; bco+=bc.length; }
  [fl appendBytes:"ENDT" length:4];
  NSMutableData *pub=[NSMutableData data]; for(uint32_t i=0;i<n;i++){ uint32_t f=4; [pub appendBytes:&f length:4]; [pub appendBytes:"ENDT" length:4]; }
  uint64_t lo=0x58, po=lo+fl.length, qo=po+pub.length, bo=qo+pub.length, size=bo+bco;
  uint64_t q[9]={size,lo,fl.length-8,po,pub.length,qo,pub.length,bo,bco};
  NSMutableData *o=[NSMutableData dataWithBytes:hdr length:16]; [o appendBytes:q length:sizeof q]; [o appendData:fl]; [o appendData:pub]; [o appendData:pub];
  for(NSData *c in codes) [o appendData:c]; return o; }
static NSUInteger U(id x){ return [x unsignedIntegerValue]; }
int main(int argc,const char**argv){ @autoreleasepool{
  if(argc<3){ puts("uz: gg_pcq <intrare> <limită s>"); return 1; }
  NSString *dir=@(argv[1]); int lim=atoi(argv[2]);
  const char *suf=getenv("GG_DIR_SUFFIX"); if(suf && *suf) _set_user_dir_suffix(suf);
  char cd[1024]={0}; confstr(_CS_DARWIN_USER_CACHE_DIR,cd,sizeof cd);
  NSDictionary *m=[NSDictionary dictionaryWithContentsOfFile:[dir stringByAppendingPathComponent:@"desc.plist"]];
  NSData *va=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:@"v.air"]], *fa=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:@"f.air"]];
  if(!m||!va||!fa){ puts("GG_PCQ intrare incompletă"); return 2; }
  printf("GG_PCQ bundle=%s cache=%s frag=%s\n",NSBundle.mainBundle.bundleIdentifier.UTF8String?:"(nil)",cd,[m[@"fragment"] UTF8String]);
  if(![NSBundle.mainBundle.bundleIdentifier?:@"" isEqualToString:m[@"bundle"]?:@""]){ puts("GG_PCQ identitate diferită de client: oprit"); return 7; }
  id<MTLDevice> d=MTLCreateSystemDefaultDevice(); if(!d){ puts("GG_PCQ device=nil"); return 2; }
  uint16_t vers[4]={2,9,4,0}; NSArray *av=m[@"airVers"]; if(av.count==4) for(int i=0;i<4;i++) vers[i]=(uint16_t)U(av[i]);
  NSError *e=nil; NSString *vn=m[@"vertex"], *fn=m[@"fragment"];
  NSData *lib=metallib(@[vn,fn],@[@0,@1],@[va,fa],vers);
  dispatch_data_t dd=dispatch_data_create(lib.bytes,lib.length,NULL,DISPATCH_DATA_DESTRUCTOR_DEFAULT);
  id<MTLLibrary> L=[d newLibraryWithData:dd error:&e]; if(!L){ printf("GG_PCQ library FAIL %s\n",e.description.UTF8String); return 3; }
  id<MTLFunction> V=[L newFunctionWithName:vn], F=[L newFunctionWithName:fn]; if(!V||!F){ puts("GG_PCQ funcții lipsă"); return 4; }
  MTLRenderPipelineDescriptor *p=[MTLRenderPipelineDescriptor new]; if([m[@"label"] length]) p.label=m[@"label"];
  p.vertexFunction=V; p.fragmentFunction=F; p.rasterSampleCount=U(m[@"rasterSampleCount"]?:@1);
  p.alphaToCoverageEnabled=[m[@"alphaToCoverage"] boolValue]; p.alphaToOneEnabled=[m[@"alphaToOne"] boolValue];
  p.rasterizationEnabled=m[@"rasterization"]?[m[@"rasterization"] boolValue]:YES; p.inputPrimitiveTopology=U(m[@"topology"]);
  p.depthAttachmentPixelFormat=U(m[@"depthFormat"]); p.stencilAttachmentPixelFormat=U(m[@"stencilFormat"]); p.supportIndirectCommandBuffers=[m[@"supportICB"] boolValue];
  if(m[@"maxVertexAmplification"]) p.maxVertexAmplificationCount=U(m[@"maxVertexAmplification"]);
  for(NSDictionary *c in m[@"color"]){ MTLRenderPipelineColorAttachmentDescriptor *a=p.colorAttachments[U(c[@"i"])];
    a.pixelFormat=U(c[@"format"]); a.blendingEnabled=[c[@"blend"] boolValue]; a.sourceRGBBlendFactor=U(c[@"srcRGB"]); a.destinationRGBBlendFactor=U(c[@"dstRGB"]);
    a.rgbBlendOperation=U(c[@"opRGB"]); a.sourceAlphaBlendFactor=U(c[@"srcA"]); a.destinationAlphaBlendFactor=U(c[@"dstA"]); a.alphaBlendOperation=U(c[@"opA"]); a.writeMask=U(c[@"mask"]); }
  for(NSDictionary *b in m[@"vertexBuffers"]) p.vertexBuffers[U(b[@"i"])].mutability=U(b[@"m"]);
  for(NSDictionary *b in m[@"fragmentBuffers"]) p.fragmentBuffers[U(b[@"i"])].mutability=U(b[@"m"]);
  if([m[@"attributes"] count]||[m[@"layouts"] count]){ MTLVertexDescriptor *vd=[MTLVertexDescriptor vertexDescriptor];
    for(NSDictionary *a in m[@"attributes"]){ MTLVertexAttributeDescriptor *x=vd.attributes[U(a[@"i"])]; x.format=U(a[@"format"]); x.offset=U(a[@"offset"]); x.bufferIndex=U(a[@"buffer"]); }
    for(NSDictionary *l in m[@"layouts"]){ MTLVertexBufferLayoutDescriptor *y=vd.layouts[U(l[@"i"])]; y.stride=U(l[@"stride"]); y.stepFunction=U(l[@"step"]); y.stepRate=U(l[@"rate"]); }
    p.vertexDescriptor=vd; }
  // aceleași opțiuni ca cererea clientului; biblioteca Kepler din acest proces face aceeași coborâre și adaugă ArgumentInfo, ca la client
  MTLPipelineOption o=(MTLPipelineOption)U(m[@"options"]);
  __block int done=0; __block double ms=0; __block NSString *err=nil; double t1=now_ms();
  [d newRenderPipelineStateWithDescriptor:p options:o completionHandler:^(id<MTLRenderPipelineState> s, MTLRenderPipelineReflection *r, NSError *x){ ms=now_ms()-t1; err=s?nil:(x.description?:@"nil"); done=1; }];
  for(int i=1; !done && i<=lim; i++){ sleep(1); if(i%60==0 && !done){ printf("GG_PCQ încă compilează t=%ds\n",i); fflush(stdout);} }
  if(!done){ printf("GG_PCQ END TIMEOUT %d s\n",lim); return 5; }
  if(err){ printf("GG_PCQ END FAIL ms=%.0f %s\n",ms,err.UTF8String); return 6; }
  printf("GG_PCQ END ok ms=%.0f\n",ms); return 0; } }
