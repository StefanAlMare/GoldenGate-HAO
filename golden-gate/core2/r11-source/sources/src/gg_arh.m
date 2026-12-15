// GG-C2 ARHIVA-PROBA r3 · CORE2 · GG-C2-ISS-100 (întârzierea la prima deschidere a aplicațiilor noi) · doar măsurare, nu e patch.
// r3 (R8, 15.12): r2 a arătat că arhitectura falsă oprește abort-ul, dar serializeToURL dă „MTLBinaryArchiveDomain 1 Serialization of
// binaries to file failed” (17 ms, fișier 0 B) pentru ambele tipuri încercate. r3 măsoară unde se oprește serializarea:
//   - eroarea întreagă: domeniu, cod, toate cheile userInfo, lanțul NSUnderlyingError;
//   - gol-scrie A: arhivă nouă FĂRĂ funcții, serializată (separă scrierea fișierului de binarele driverului);
//   - mic-scrie: după un eșec, aceeași arhivă serializată și în /tmp (alt volum logic, alt dosar);
//   - arhitectura: și lanțul clasei arhivei (toate metodele, cu imaginea care le implementează) și ce răspunde ea
//     la getterii fără argumente legați de felie/arhitectură/serializare.
// r1 (R6, 15.12 10:37): adăugarea în arhivă merge (randare 86 ms, calcul 8 ms), dar serializarea se oprește în
// +[MTLLoader sliceIDForDevice:legacyDriverVersion:airntDriverVersion:] cu „Target device architecture is nil”: driverul Kepler
// (Monterey) nu are -targetDeviceArchitecture, pe care Metal 26B131 îl cere pentru felia arhivei (registrul R338, R397).
// r2 măsoară, fără nicio schimbare în sistem, ce ar trebui să dea driverul pentru ca arhiva comună să meargă:
//   arhitectura                       lanțul clasei dispozitivului, metodele legate de arhitectură/felie/driver/versiune (și imaginea
//                                     care le implementează), MTLLoader, clasa MTLTargetDeviceArchitecture (metode, ivare, proprietăți),
//                                     clasele potrivite din Metal și din driver. Apelează doar getteri fără argumente pe care îi are clasa.
//   fals-<mod r1> ...                 aceleași moduri ca r1 (mic-scrie, mic-verifica, intrare-scrie, intrare-verifica), dar întâi pune,
//                                     DOAR în acest proces (class_addMethod pe clasa dispozitivului), un -targetDeviceArchitecture care
//                                     întoarce un MTLTargetDeviceArchitecture cu valori proprii: GG_ARH_CPU, GG_ARH_SUB, GG_ARH_DRV, GG_ARH_VC
//                                     (cheile întregi ale clasei, după nume: cputype, subtype, driverversion, versioncombined).
//                                     GG_ARH_URMA=1: obiectul e învelit într-un proxy care scrie fiecare mesaj pe care i-l trimite Metal.
// Modurile r1 (info, mic-*, intrare-*) sunt neschimbate.
// Fără limită de timp în unealtă (regula Alex 14.12). Ieșire: linii GG_ARH; cod 0 = pasul a mers, 1 = uz, 2 = intrare/dispozitiv, 3 = eșec măsurat.
#import <Metal/Metal.h>
#include <CommonCrypto/CommonDigest.h>
#include <mach/mach_time.h>
#include <unistd.h>
#include <dlfcn.h>
#include <sys/stat.h>
#include <string.h>
#include <objc/runtime.h>
#include <objc/message.h>
extern int _set_user_dir_suffix(const char *);
static double now_ms(void){ static mach_timebase_info_data_t tb; if(!tb.denom) mach_timebase_info(&tb); return (double)mach_absolute_time()*tb.numer/tb.denom/1e6; }
static void tag(NSMutableData *b,const char *t,const void *v,uint16_t n){ [b appendBytes:t length:4]; [b appendBytes:&n length:2]; [b appendBytes:v length:n]; }
// identic cu gg_pcq r4 (ef83b271): împachetarea AIR ca metallib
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
static const char *S(NSError *e){ return e ? (e.description.UTF8String ?: "?") : "-"; }
// r3: eroarea întreagă, cu lanțul NSUnderlyingError (fără limită de adâncime: se oprește când lanțul se termină sau revine)
static void Sfull(NSError *e, const char *et){
  NSMutableSet *vazut=[NSMutableSet set];
  for(int k=0; e && ![vazut containsObject:e]; k++){ [vazut addObject:e];
    printf("GG_ARH eroare %s [%d] domeniu=%s cod=%ld\n",et,k,e.domain.UTF8String?:"?",(long)e.code);
    for(id key in e.userInfo){ id v=e.userInfo[key]; if([key isEqual:NSUnderlyingErrorKey]) continue;
      printf("GG_ARH eroare %s [%d] %s=%s\n",et,k,[key description].UTF8String?:"?",[[v description] UTF8String]?:"?"); }
    id u=e.userInfo[NSUnderlyingErrorKey]; e=[u isKindOfClass:[NSError class]]?u:nil; } }
static int k1state(void){ int (*ks)(void)=(int(*)(void))dlsym(RTLD_DEFAULT,"gg_hao_kepler_state"); return ks ? ks() : -99; }
// descriptorul refăcut din intrarea pcq, identic cu gg_pcq r4
static MTLRenderPipelineDescriptor *entryDesc(id<MTLDevice> d, NSString *dir, MTLPipelineOption *opt, NSString **frag){
  NSDictionary *m=[NSDictionary dictionaryWithContentsOfFile:[dir stringByAppendingPathComponent:@"desc.plist"]];
  NSData *va=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:@"v.air"]], *fa=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:@"f.air"]];
  if(!m||!va||!fa){ puts("GG_ARH intrare incompletă"); return nil; }
  uint16_t vers[4]={2,9,4,0}; NSArray *av=m[@"airVers"]; if(av.count==4) for(int i=0;i<4;i++) vers[i]=(uint16_t)U(av[i]);
  NSError *e=nil; NSString *vn=m[@"vertex"], *fn=m[@"fragment"]; *frag=fn?:@"-";
  NSData *lib=metallib(@[vn,fn],@[@0,@1],@[va,fa],vers);
  dispatch_data_t dd=dispatch_data_create(lib.bytes,lib.length,NULL,DISPATCH_DATA_DESTRUCTOR_DEFAULT);
  id<MTLLibrary> L=[d newLibraryWithData:dd error:&e]; if(!L){ printf("GG_ARH library FAIL %s\n",S(e)); return nil; }
  id<MTLFunction> V=[L newFunctionWithName:vn], F=[L newFunctionWithName:fn]; if(!V||!F){ puts("GG_ARH funcții lipsă"); return nil; }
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
  *opt=(MTLPipelineOption)U(m[@"options"]);
  printf("GG_ARH intrare %s frag=%s bundle=%s proces=%s opțiuni=0x%lx\n",dir.lastPathComponent.UTF8String,fn.UTF8String?:"-",[m[@"bundle"] UTF8String]?:"-",[m[@"process"] UTF8String]?:"-",(unsigned long)*opt);
  return p; }
static NSString *SRC=@"#include <metal_stdlib>\nusing namespace metal;\n"
  "struct VO { float4 p [[position]]; float2 t; };\n"
  "vertex VO gg_arh_v(uint i [[vertex_id]], constant float4 *q [[buffer(0)]]) { VO o; o.p = q[i]; o.t = q[i].xy; return o; }\n"
  "fragment float4 gg_arh_f(VO i [[stage_in]], texture2d<float> t [[texture(0)]], sampler s [[sampler(0)]]) { return t.sample(s, i.t) * float4(i.t, 0.5, 1); }\n"
  "kernel void gg_arh_k(device float *b [[buffer(0)]], uint g [[thread_position_in_grid]]) { b[g] = sqrt(b[g]) * 2.0f + 1.0f; }\n";
static BOOL micDesc(id<MTLDevice> d, MTLRenderPipelineDescriptor **rp, MTLComputePipelineDescriptor **cp){
  NSError *e=nil; double t=now_ms(); id<MTLLibrary> L=[d newLibraryWithSource:SRC options:nil error:&e];
  printf("GG_ARH sursa %s ms=%.0f err=%s\n",L?"ok":"FAIL",now_ms()-t,L?"-":S(e)); if(!L) return NO;
  MTLRenderPipelineDescriptor *r=[MTLRenderPipelineDescriptor new]; r.label=@"gg_arh_r";
  r.vertexFunction=[L newFunctionWithName:@"gg_arh_v"]; r.fragmentFunction=[L newFunctionWithName:@"gg_arh_f"];
  r.colorAttachments[0].pixelFormat=MTLPixelFormatBGRA8Unorm;
  MTLComputePipelineDescriptor *c=[MTLComputePipelineDescriptor new]; c.label=@"gg_arh_c"; c.computeFunction=[L newFunctionWithName:@"gg_arh_k"];
  if(!r.vertexFunction||!r.fragmentFunction||!c.computeFunction){ puts("GG_ARH funcții mici lipsă"); return NO; }
  *rp=r; *cp=c; return YES; }
static id<MTLBinaryArchive> openArch(id<MTLDevice> d, NSString *path){
  MTLBinaryArchiveDescriptor *ad=[MTLBinaryArchiveDescriptor new]; if(path) ad.url=[NSURL fileURLWithPath:path];
  NSError *e=nil; double t=now_ms(); id<MTLBinaryArchive> a=[d newBinaryArchiveWithDescriptor:ad error:&e];
  printf("GG_ARH arhivă %s %s ms=%.0f err=%s\n",path?"deschisă":"nouă",a?"ok":"FAIL",now_ms()-t,a?"-":S(e)); return a; }
static int serialize1(id<MTLBinaryArchive> a, NSString *path, const char *et){
  NSError *e=nil; double t=now_ms(); BOOL ok=[a serializeToURL:[NSURL fileURLWithPath:path] error:&e]; struct stat st={0}; stat(path.fileSystemRepresentation,&st);
  printf("GG_ARH serializare%s %s ms=%.0f mărime=%lld err=%s\n",et,ok?"ok":"FAIL",now_ms()-t,(long long)st.st_size,ok?"-":S(e));
  if(!ok) Sfull(e,"serializare"); return ok?0:3; }
static int serialize(id<MTLBinaryArchive> a, NSString *path){
  int rc=serialize1(a,path,"");
  if(rc){ NSString *t=[NSString stringWithFormat:@"/tmp/gg-arh3-%d.metallib",getpid()]; unlink(t.fileSystemRepresentation);
    serialize1(a,t," /tmp"); unlink(t.fileSystemRepresentation); }   // r3: aceeași arhivă, alt dosar; rezultatul pasului rămâne cel de mai sus
  return rc; }
static int renderTry(id<MTLDevice> d, MTLRenderPipelineDescriptor *p, MTLPipelineOption o, const char *what){
  NSError *e=nil; double t=now_ms(); id<MTLRenderPipelineState> s=[d newRenderPipelineStateWithDescriptor:p options:o reflection:nil error:&e];
  printf("GG_ARH %s %s ms=%.0f err=%s\n",what,s?"ok":"FAIL",now_ms()-t,s?"-":S(e)); fflush(stdout); return s?0:3; }
// ---------------------------------------------------------------- r2: introspecția arhitecturii (GG-C2-ISS-100)
static const char *imgOf(const void *p){ Dl_info i; if(p && dladdr(p,&i) && i.dli_fname){ const char *s=strrchr(i.dli_fname,'/'); return s?s+1:i.dli_fname; } return "?"; }
static BOOL interesant(const char *n){
  static const char *w[]={"architecture","target","slice","driver","version","family","cputype","subtype","arch","airnt","legacy","serializ"};
  for(unsigned i=0;i<sizeof w/sizeof w[0];i++) if(strcasestr(n,w[i])) return YES;
  return NO; }
static void metode(Class c, BOOL meta, BOOL toate, const char *et){
  unsigned n=0; Method *m=class_copyMethodList(meta?object_getClass((id)c):c,&n);
  for(unsigned i=0;i<n;i++){ const char *nm=sel_getName(method_getName(m[i])); if(!toate && !interesant(nm)) continue;
    printf("GG_ARH arh %s %c[%s %s] tip=%s img=%s\n",et,meta?'+':'-',class_getName(c),nm,method_getTypeEncoding(m[i])?:"-",imgOf((const void*)method_getImplementation(m[i]))); }
  free(m); }
static void ivare(Class c, const char *et){
  unsigned n=0; Ivar *v=class_copyIvarList(c,&n);
  for(unsigned i=0;i<n;i++) printf("GG_ARH arh %s ivar %s.%s tip=%s off=%ld\n",et,class_getName(c),ivar_getName(v[i])?:"?",ivar_getTypeEncoding(v[i])?:"?",(long)ivar_getOffset(v[i]));
  free(v); }
static void proprietati(Class c, const char *et){
  unsigned n=0; objc_property_t *p=class_copyPropertyList(c,&n);
  for(unsigned i=0;i<n;i++) printf("GG_ARH arh %s prop %s.%s atr=%s\n",et,class_getName(c),property_getName(p[i]),property_getAttributes(p[i])?:"?");
  free(p); }
static void claseImagine(const char *img, const char *et){
  unsigned n=0, k=0; const char **cn=objc_copyClassNamesForImage(img,&n);
  for(unsigned i=0;i<n;i++){ const char *x=cn[i];
    if(strcasestr(x,"TargetDevice")||strcasestr(x,"Architecture")||strcasestr(x,"Slice")||strcasestr(x,"Loader")||strcasestr(x,"BinaryArchive")){ printf("GG_ARH arh %s clasă %s\n",et,x); k++; } }
  printf("GG_ARH arh %s clase=%u potrivite=%u img=%s\n",et,n,k,img); free(cn); }
static void arhivaClasa(id<MTLDevice> d){   // r3: clasa arhivei, unde se face serializarea
  id<MTLBinaryArchive> a=openArch(d,nil); if(!a) return;
  for(Class c=object_getClass(a); c && c!=[NSObject class]; c=class_getSuperclass(c)){
    printf("GG_ARH arh lanț-arhivă %s img=%s\n",class_getName(c),class_getImageName(c)?:"?"); metode(c,NO,YES,"arhivă"); ivare(c,"arhivă"); }
  static const char *g[]={"targetDeviceArchitecture","architecture","sliceID","device","label","url"};
  for(unsigned i=0;i<sizeof g/sizeof g[0];i++){ SEL s=sel_registerName(g[i]); Method m=class_getInstanceMethod(object_getClass(a),s);
    if(!m || strncmp(method_getTypeEncoding(m)?:"","@16@0:8",7)) { printf("GG_ARH arh arhivă %s: nu are getter obiect\n",g[i]); continue; }
    id r=((id(*)(id,SEL))objc_msgSend)(a,s); printf("GG_ARH arh arhivă %s=%s\n",g[i],r?[[r description] UTF8String]:"nil"); } }
static int arhitectura(id<MTLDevice> d){
  arhivaClasa(d);
  Class dc=object_getClass(d); SEL tda=sel_registerName("targetDeviceArchitecture"), arc=sel_registerName("architecture");
  for(Class c=dc; c && c!=[NSObject class]; c=class_getSuperclass(c)){
    printf("GG_ARH arh lanț %s img=%s\n",class_getName(c),class_getImageName(c)?:"?"); metode(c,NO,NO,"dispozitiv"); metode(c,YES,NO,"dispozitiv"); }
  printf("GG_ARH arh răspunde targetDeviceArchitecture=%d architecture=%d\n",class_respondsToSelector(dc,tda),class_respondsToSelector(dc,arc));
  if(class_respondsToSelector(dc,tda)){ id a=((id(*)(id,SEL))objc_msgSend)(d,tda);
    printf("GG_ARH arh targetDeviceArchitecture=%s %s\n",a?class_getName(object_getClass(a)):"nil",a?([[a description] UTF8String]?:"-"):"-"); }
  if(class_respondsToSelector(dc,arc)){ id a=((id(*)(id,SEL))objc_msgSend)(d,arc);
    id nm=(a && [a respondsToSelector:@selector(name)]) ? ((id(*)(id,SEL))objc_msgSend)(a,@selector(name)) : nil;
    printf("GG_ARH arh architecture=%s name=%s\n",a?class_getName(object_getClass(a)):"nil",nm?([[nm description] UTF8String]?:"-"):"-"); }
  Class L=objc_getClass("MTLLoader"); printf("GG_ARH arh MTLLoader=%s\n",L?"da":"lipsă");
  if(L){ metode(L,YES,YES,"loader"); metode(L,NO,YES,"loader"); ivare(L,"loader"); }
  Class A=objc_getClass("MTLTargetDeviceArchitecture"); printf("GG_ARH arh MTLTargetDeviceArchitecture=%s\n",A?"da":"lipsă");
  for(Class c=A; c && c!=[NSObject class]; c=class_getSuperclass(c)){
    printf("GG_ARH arh tda lanț %s img=%s\n",class_getName(c),class_getImageName(c)?:"?");
    metode(c,NO,YES,"tda"); metode(c,YES,YES,"tda"); ivare(c,"tda"); proprietati(c,"tda"); }
  Dl_info mi; if(dladdr((const void*)MTLCreateSystemDefaultDevice,&mi) && mi.dli_fname) claseImagine(mi.dli_fname,"metal");
  const char *di=class_getImageName(dc); if(di) claseImagine(di,"driver");
  return 0; }

// ---------------------------------------------------------------- r2: arhitectura falsă, doar în procesul probei
@interface GGArhUrma : NSProxy { @public id t; NSMutableDictionary<NSString*,NSNumber*> *n; }
+ (instancetype)cu:(id)x;
- (void)raport;
@end
@implementation GGArhUrma
+ (instancetype)cu:(id)x { GGArhUrma *p=[GGArhUrma alloc]; p->t=x; p->n=[NSMutableDictionary dictionary]; return p; }
- (void)nota:(NSString *)k { @synchronized(self){ NSNumber *c=n[k]; n[k]=@(c.intValue+1); if(!c){ printf("GG_ARH urma primul %s\n",k.UTF8String); fflush(stdout); } } }
- (NSMethodSignature *)methodSignatureForSelector:(SEL)s {
  NSMethodSignature *m=[t methodSignatureForSelector:s];
  if(!m){ printf("GG_ARH urma lipsă %s\n",sel_getName(s)); fflush(stdout); m=[NSMethodSignature signatureWithObjCTypes:"@@:"]; }
  return m; }
- (void)forwardInvocation:(NSInvocation *)i {
  [self nota:NSStringFromSelector(i.selector)];
  if([t respondsToSelector:i.selector]) [i invokeWithTarget:t]; else { void *z=NULL; [i setReturnValue:&z]; } }
- (BOOL)respondsToSelector:(SEL)s { [self nota:[@"respondsToSelector:" stringByAppendingString:NSStringFromSelector(s)]]; return [t respondsToSelector:s]; }
- (BOOL)isKindOfClass:(Class)c { [self nota:[@"isKindOfClass:" stringByAppendingString:NSStringFromClass(c)]]; return [t isKindOfClass:c]; }
- (BOOL)isMemberOfClass:(Class)c { [self nota:[@"isMemberOfClass:" stringByAppendingString:NSStringFromClass(c)]]; return [t isMemberOfClass:c]; }
- (BOOL)conformsToProtocol:(Protocol *)p { [self nota:[@"conformsToProtocol:" stringByAppendingString:NSStringFromProtocol(p)]]; return [t conformsToProtocol:p]; }
- (Class)class { [self nota:@"class"]; return [t class]; }
- (NSString *)description { return [NSString stringWithFormat:@"urma(%@)",[t description]]; }
- (void)raport { @synchronized(self){ for(NSString *k in [n.allKeys sortedArrayUsingSelector:@selector(compare:)]) printf("GG_ARH urma total %s=%d\n",k.UTF8String,n[k].intValue); } }
@end
static id gArh; static GGArhUrma *gUrma;
static id ggTDA(id self, SEL _cmd){ return gArh; }
static unsigned long long envU(const char *k, unsigned long long def){ const char *v=getenv(k); return (v && *v) ? strtoull(v,NULL,0) : def; }
static BOOL intreg(char c){ return c && strchr("cCsSiIlLqQB",c)!=NULL; }
static BOOL scrieIvar(id o, const char *key, unsigned long long val){   // rezerva când KVC refuză: ivarul _cheie sau cheie, după tip
  char nm[128]; snprintf(nm,sizeof nm,"_%s",key); Ivar iv=class_getInstanceVariable(object_getClass(o),nm); if(!iv) iv=class_getInstanceVariable(object_getClass(o),key);
  const char *t=iv?ivar_getTypeEncoding(iv):NULL; if(!t || !intreg(t[0]) || t[1]) return NO;
  char *p=(char *)(__bridge void *)o+ivar_getOffset(iv);
  switch(t[0]){ case 'c': case 'C': case 'B': *(uint8_t *)p=(uint8_t)val; break; case 's': case 'S': *(uint16_t *)p=(uint16_t)val; break;
    case 'i': case 'I': *(uint32_t *)p=(uint32_t)val; break; default: *(uint64_t *)p=(uint64_t)val; }
  return YES; }
static int falsInstaleaza(id<MTLDevice> d){
  Class A=objc_getClass("MTLTargetDeviceArchitecture"); if(!A){ puts("GG_ARH fals clasa MTLTargetDeviceArchitecture lipsă"); return 2; }
  unsigned long long cpu=envU("GG_ARH_CPU",0x1000016), sub=envU("GG_ARH_SUB",1), drv=envU("GG_ARH_DRV",1), vc=envU("GG_ARH_VC",1);
  id a=[[A alloc] init]; if(!a){ puts("GG_ARH fals init nil"); return 2; }
  NSMutableOrderedSet<NSString*> *chei=[NSMutableOrderedSet orderedSet];
  for(Class c=A; c && c!=[NSObject class]; c=class_getSuperclass(c)){ unsigned n=0;
    Ivar *v=class_copyIvarList(c,&n);
    for(unsigned i=0;i<n;i++){ const char *nm=ivar_getName(v[i]), *t=ivar_getTypeEncoding(v[i]); if(nm && t && intreg(t[0]) && !t[1]) [chei addObject:@(nm[0]=='_'?nm+1:nm)]; }
    free(v);
    objc_property_t *p=class_copyPropertyList(c,&n);
    for(unsigned i=0;i<n;i++){ const char *at=property_getAttributes(p[i]); if(at && at[0]=='T' && intreg(at[1]) && at[2]==',') [chei addObject:@(property_getName(p[i]))]; }
    free(p); }
  if(!chei.count) puts("GG_ARH fals clasa nu are chei întregi (nici ivare, nici proprietăți)");
  for(NSString *k in chei){ const char *kn=k.UTF8String; unsigned long long val=0; BOOL set=YES, ok=YES;
    if(strcasestr(kn,"cputype")) val=cpu; else if(strcasestr(kn,"subtype")) val=sub; else if(strcasestr(kn,"versioncombined")) val=vc; else if(strcasestr(kn,"driverversion")) val=drv; else set=NO;
    id inainte=nil, dupa=nil; @try{ inainte=[a valueForKey:k]; }@catch(NSException *x){}
    if(set){ @try{ [a setValue:@(val) forKey:k]; }@catch(NSException *x){ ok=scrieIvar(a,kn,val); printf("GG_ARH fals cheie %s KVC refuzat (%s); ivar direct: %s\n",kn,x.reason.UTF8String?:"?",ok?"ok":"EȘEC"); } }
    @try{ dupa=[a valueForKey:k]; }@catch(NSException *x){}
    printf("GG_ARH fals cheie %s înainte=%s după=%s%s\n",kn,inainte?([[inainte description] UTF8String]?:"?"):"-",dupa?([[dupa description] UTF8String]?:"?"):"-",set?(ok?"":" (nescrisă)"):" (nesetată)"); }
  printf("GG_ARH fals obiect %s cpu=0x%llx sub=0x%llx drv=0x%llx vc=0x%llx urma=%d\n",[[a description] UTF8String]?:"-",cpu,sub,drv,vc,getenv("GG_ARH_URMA")!=NULL);
  if(getenv("GG_ARH_URMA")){ gUrma=[GGArhUrma cu:a]; gArh=(id)gUrma; } else gArh=a;
  Class dc=object_getClass(d); SEL s=sel_registerName("targetDeviceArchitecture");
  if(class_respondsToSelector(dc,s)){ id cur=((id(*)(id,SEL))objc_msgSend)(d,s);
    printf("GG_ARH fals dispozitivul răspunde deja: %s\n",cur?class_getName(object_getClass(cur)):"nil"); if(cur) return 0;
    method_setImplementation(class_getInstanceMethod(dc,s),(IMP)ggTDA); puts("GG_ARH fals metoda existentă (nil) înlocuită, doar în acest proces"); }
  else { BOOL ok=class_addMethod(dc,s,(IMP)ggTDA,"@@:"); printf("GG_ARH fals metoda adăugată pe %s, doar în acest proces: %s\n",class_getName(dc),ok?"ok":"EȘEC"); if(!ok) return 2; }
  id got=((id(*)(id,SEL))objc_msgSend)(d,s); printf("GG_ARH fals targetDeviceArchitecture acum=%s\n",got?"obiectul fals":"nil"); fflush(stdout);
  return got?0:2; }

// ---------------------------------------------------------------- pașii r1, ca funcții (aceleași mesaje)
static int scrieMic(id<MTLDevice> d, NSString *path){
  MTLRenderPipelineDescriptor *rp=nil; MTLComputePipelineDescriptor *cp=nil; if(!micDesc(d,&rp,&cp)) return 3;
  id<MTLBinaryArchive> a=openArch(d,nil); if(!a) return 3;
  NSError *e=nil; double t=now_ms(); BOOL r1=[a addRenderPipelineFunctionsWithDescriptor:rp error:&e];
  printf("GG_ARH adăugare randare %s ms=%.0f err=%s\n",r1?"ok":"FAIL",now_ms()-t,r1?"-":S(e)); e=nil;
  t=now_ms(); BOOL c1=[a addComputePipelineFunctionsWithDescriptor:cp error:&e];
  printf("GG_ARH adăugare calcul %s ms=%.0f err=%s\n",c1?"ok":"FAIL",now_ms()-t,c1?"-":S(e)); fflush(stdout);
  if(!r1&&!c1) return 3; return serialize(a,path); }
static int verificaMic(id<MTLDevice> d, NSString *path){
  MTLRenderPipelineDescriptor *rp=nil; MTLComputePipelineDescriptor *cp=nil; if(!micDesc(d,&rp,&cp)) return 3;
  id<MTLBinaryArchive> a=openArch(d,path); if(!a) return 3;
  rp.binaryArchives=@[a]; cp.binaryArchives=@[a];
  int rr=renderTry(d,rp,MTLPipelineOptionFailOnBinaryArchiveMiss,"verificare randare din arhivă");
  NSError *e=nil; double t=now_ms(); id<MTLComputePipelineState> cs=[d newComputePipelineStateWithDescriptor:cp options:MTLPipelineOptionFailOnBinaryArchiveMiss reflection:nil error:&e];
  printf("GG_ARH verificare calcul din arhivă %s ms=%.0f err=%s\n",cs?"ok":"FAIL",now_ms()-t,cs?"-":S(e));
  rp.binaryArchives=nil; cp.binaryArchives=nil; renderTry(d,rp,MTLPipelineOptionNone,"comparație randare fără arhivă");
  e=nil; t=now_ms(); cs=[d newComputePipelineStateWithDescriptor:cp options:MTLPipelineOptionNone reflection:nil error:&e];
  printf("GG_ARH comparație calcul fără arhivă %s ms=%.0f err=%s\n",cs?"ok":"FAIL",now_ms()-t,cs?"-":S(e));
  return rr; }
static int scrieIntrare(id<MTLDevice> d, NSString *dir, NSString *path){
  MTLPipelineOption o=0; NSString *fr=nil; MTLRenderPipelineDescriptor *p=entryDesc(d,dir,&o,&fr); if(!p) return 2;
  id<MTLBinaryArchive> a=openArch(d,nil); if(!a) return 3;
  __block volatile int done=0; __block BOOL ok=NO; __block NSError *err=nil; double t=now_ms();
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{ NSError *x=nil; ok=[a addRenderPipelineFunctionsWithDescriptor:p error:&x]; err=x; done=1; });
  for(int i=1; !done; i++){ sleep(1); if(i%60==0 && !done) printf("GG_ARH încă adaugă t=%ds frag=%s\n",i,fr.UTF8String); }
  printf("GG_ARH adăugare intrare %s ms=%.0f frag=%s err=%s\n",ok?"ok":"FAIL",now_ms()-t,fr.UTF8String,ok?"-":S(err));
  if(!ok) return 3; return serialize(a,path); }
static int verificaIntrare(id<MTLDevice> d, NSString *dir, NSString *path){
  MTLPipelineOption o=0; NSString *fr=nil; MTLRenderPipelineDescriptor *p=entryDesc(d,dir,&o,&fr); if(!p) return 2;
  id<MTLBinaryArchive> a=openArch(d,path); if(!a) return 3;
  p.binaryArchives=@[a];
  return renderTry(d,p,o|MTLPipelineOptionFailOnBinaryArchiveMiss,"verificare intrare din arhivă"); }
int main(int argc,const char**argv){ @autoreleasepool{
  setvbuf(stdout,NULL,_IOLBF,0);
  if(argc<2){ puts("uz: gg_arh info|arhitectura|[fals-]gol-scrie A|[fals-]mic-scrie A|[fals-]mic-verifica A|[fals-]intrare-scrie I A|[fals-]intrare-verifica I A"); return 1; }
  const char *suf=getenv("GG_DIR_SUFFIX"); if(suf && *suf) _set_user_dir_suffix(suf);
  char cd[1024]={0}; confstr(_CS_DARWIN_USER_CACHE_DIR,cd,sizeof cd);
  NSString *mode=@(argv[1]);
  id<MTLDevice> d=MTLCreateSystemDefaultDevice(); if(!d){ puts("GG_ARH device=nil"); return 2; }
  printf("GG_ARH %s device=%s k1=%d cache=%s pid=%d r3\n",argv[1],d.name.UTF8String?:"-",k1state(),cd,getpid());
  if([mode isEqualToString:@"info"]){
    printf("GG_ARH info unificată=%d lowPower=%d headless=%d removable=%d registryID=0x%llx\n",d.hasUnifiedMemory,d.isLowPower,d.isHeadless,d.isRemovable,d.registryID);
    struct { const char *n; MTLGPUFamily f; } fam[]={{"Mac2",MTLGPUFamilyMac2},{"Common1",MTLGPUFamilyCommon1},{"Common2",MTLGPUFamilyCommon2},{"Common3",MTLGPUFamilyCommon3},{"Metal3",MTLGPUFamilyMetal3}};
    for(unsigned i=0;i<sizeof fam/sizeof fam[0];i++) printf("GG_ARH info familie %s=%d\n",fam[i].n,[d supportsFamily:fam[i].f]);
    return 0; }
  if([mode isEqualToString:@"arhitectura"]) return arhitectura(d);
  BOOL fals=[mode hasPrefix:@"fals-"]; NSString *m=fals?[mode substringFromIndex:5]:mode;
  if(fals){ int r=falsInstaleaza(d); if(r) return r; }
  int rc=-1;
  if([m isEqualToString:@"mic-scrie"] && argc>=3){ rc=scrieMic(d,@(argv[2]));
    if(fals && rc==0){ puts("GG_ARH în același proces: arhiva scrisă, redeschisă din fișier"); verificaMic(d,@(argv[2])); } }
  else if([m isEqualToString:@"mic-verifica"] && argc>=3) rc=verificaMic(d,@(argv[2]));
  else if([m isEqualToString:@"gol-scrie"] && argc>=3){ id<MTLBinaryArchive> a=openArch(d,nil); rc=a?serialize(a,@(argv[2])):3; }   // r3
  else if([m isEqualToString:@"intrare-scrie"] && argc>=4) rc=scrieIntrare(d,@(argv[2]),@(argv[3]));
  else if([m isEqualToString:@"intrare-verifica"] && argc>=4) rc=verificaIntrare(d,@(argv[2]),@(argv[3]));
  if(gUrma) [gUrma raport];
  if(rc<0){ puts("GG_ARH mod necunoscut"); return 1; }
  return rc; } }
