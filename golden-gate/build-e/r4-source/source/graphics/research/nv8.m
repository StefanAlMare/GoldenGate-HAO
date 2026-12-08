// GG-NVFLICKER-P8 fixture: sticla Liquid Glass reală (NSGlassEffectView) desenată de QuartzCore (CARenderer) offscreen.
//  scene <intel|nvidia> <M1|M2|M3> <eticheta> DIR : M1 texturi private A/B, cadre complete (ca P7); M2 suprafețe IOSurface x3 (ca ecranul), cadre complete;
//                                                 M3 suprafețe IOSurface x3, redesenare parțială doar peste sticlă (ca WindowServer)
//  log   <intel|nvidia> <eticheta> DIR           : jurnalul proprietăților cerute plăcii (cine întreabă, ce primește, ce ar primi cealaltă placă)
//  ovr   <intel|nvidia> <sel[,sel...]> <eticheta> DIR : placa răspunde la selectorii dați ca cealaltă placă; arată pe ce rută ajunge sticla
// Doar citire: totul se întâmplă în procesul propriu; nimic instalat.
#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#import <IOSurface/IOSurface.h>
#import <ImageIO/ImageIO.h>
#import <CoreServices/CoreServices.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <execinfo.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <os/lock.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#define W 520
#define H 300
#define NFMAX 40
static id<MTLDevice> dev, other; static id<MTLCommandQueue> q; static id<MTLBuffer> rb; static CALayer *tick;
static NSRect rs[4];
static const char *OVR=NULL; static int LOGMODE=0; static void *selfBase=NULL; static IMP oldFwd=NULL;
typedef struct { char name[160]; long n, nnil; uint64_t val; char rt; int hasarg; uint64_t arg; char callers[240]; } rec_t;
static rec_t recs[3000]; static int nrec=0; static os_unfair_lock lk=OS_UNFAIR_LOCK_INIT;

static id<MTLDevice> pick(const char*n){ id<MTLDevice> r=nil; for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(n,"intel"))==(d.lowPower?1:0)) r=d; return r; }
static int isScalar(const char*t){ return strlen(t)==1 && strchr("cCsSiIlLqQBfd",t[0])!=NULL; }
static int inList(const char*list,const char*s){ if(!list) return 0; size_t L=strlen(s); const char*p=list;
  while((p=strstr(p,s))){ if((p==list||p[-1]==',') && (p[L]==0||p[L]==',')) return 1; p+=L; } return 0; }
static const char* callerImage(void){ void*bt[14]; int n=backtrace(bt,14);
  for(int i=1;i<n;i++){ Dl_info di; if(!dladdr(bt[i],&di)||!di.dli_fname) continue; if(di.dli_fbase==selfBase) return "nv8";
    const char*b=strrchr(di.dli_fname,'/'); b=b?b+1:di.dli_fname;
    if(!strcmp(b,"CoreFoundation")||!strcmp(b,"libobjc.A.dylib")||!strcmp(b,"Foundation")) continue; return b; }
  return "?"; }
static void gg_fwd(id self, SEL _cmd, NSInvocation *inv){
  SEL s=inv.selector; const char*sn=sel_getName(s); char on[200]; snprintf(on,sizeof on,"gg_o_%s",sn); SEL os=sel_registerName(on);
  if(!class_respondsToSelector(object_getClass(self),os)){ if(oldFwd) ((void(*)(id,SEL,NSInvocation*))oldFwd)(self,_cmd,inv); else [self doesNotRecognizeSelector:s]; return; }
  NSMethodSignature*sig=inv.methodSignature; const char*rt=sig.methodReturnType;
  if(OVR && inList(OVR,sn) && isScalar(rt) && [(NSObject*)other respondsToSelector:s]) [inv invokeWithTarget:other];
  else { inv.selector=os; [inv invokeWithTarget:self]; inv.selector=s; }
  if(!LOGMODE) return;
  uint64_t v=0; int isnil=0; if(isScalar(rt) && sig.methodReturnLength<=8) [inv getReturnValue:&v]; else if(rt[0]=='@'){ void*p=NULL; [inv getReturnValue:&p]; isnil=(p==NULL); }
  uint64_t a=0; int ha=0; if(sig.numberOfArguments==3){ const char*at=[sig getArgumentTypeAtIndex:2]; if(strlen(at)==1&&strchr("cCsSiIlLqQB",at[0])){ [inv getArgument:&a atIndex:2]; ha=1; } }
  const char*ci=callerImage();
  os_unfair_lock_lock(&lk);
  int k=-1; for(int i=0;i<nrec;i++) if(!strcmp(recs[i].name,sn) && recs[i].hasarg==ha && recs[i].arg==a){k=i;break;}
  if(k<0 && nrec<3000){ k=nrec++; memset(&recs[k],0,sizeof recs[k]); snprintf(recs[k].name,sizeof recs[k].name,"%s",sn); recs[k].hasarg=ha; recs[k].arg=a; recs[k].rt=rt[0]; }
  if(k>=0){ recs[k].n++; recs[k].nnil+=isnil; recs[k].val=v; if(!strstr(recs[k].callers,ci) && strlen(recs[k].callers)+strlen(ci)+2<sizeof recs[k].callers){ if(recs[k].callers[0]) strcat(recs[k].callers,","); strcat(recs[k].callers,ci);} }
  os_unfair_lock_unlock(&lk); }
static int skipName(const char*n){ const char*bad[]={"retain","release","autorelease","dealloc",".cxx","_tryRetain","_isDeallocating","allowsWeakReference","retainWeakReference","isEqual","hash","respondsToSelector","forwardInvocation","methodSignatureForSelector","class","isKindOfClass","isMemberOfClass","conformsToProtocol","description","debugDescription","init","copy","mutableCopy","zone","self","superclass","isProxy","performSelector","doesNotRecognizeSelector","forwardingTargetForSelector",NULL};
  for(int i=0;bad[i];i++) if(!strncmp(n,bad[i],strlen(bad[i]))) return 1; return 0; }
static int wrapDevice(id d,const char*only){ Class C=object_getClass(d); int n=0; NSMutableSet*seen=[NSMutableSet set];
  oldFwd=class_getMethodImplementation(C,@selector(forwardInvocation:));
  for(Class k=C; k && k!=[NSObject class]; k=class_getSuperclass(k)){ unsigned cnt=0; Method*ml=class_copyMethodList(k,&cnt);
    for(unsigned i=0;i<cnt;i++){ SEL s=method_getName(ml[i]); const char*sn=sel_getName(s); NSString*ns=@(sn); if([seen containsObject:ns]) continue; [seen addObject:ns];
      if(only && !inList(only,sn)) continue; if(skipName(sn)) continue;
      const char*te=method_getTypeEncoding(ml[i]); if(!te) continue; NSMethodSignature*sig=nil; @try{ sig=[NSMethodSignature signatureWithObjCTypes:te]; }@catch(id e){ sig=nil; } if(!sig) continue;
      const char*rt=sig.methodReturnType;
      int okq=isScalar(rt) && sig.numberOfArguments<=3;                                   // interogări: valoare scalară, cel mult un argument scalar
      int okp=!strcmp(rt,"@") && !strncmp(sn,"new",3) && strstr(sn,"Pipeline") && sig.numberOfArguments<=4; // creare pipeline (detectez NIL)
      if(!(okq||okp)) continue;
      int bad=0; for(unsigned x=2;x<sig.numberOfArguments;x++){ const char*at=[sig getArgumentTypeAtIndex:x]; if(at[0]=='{'||at[0]=='('||at[0]=='['||at[0]=='b'||at[0]=='D') bad=1; } if(bad) continue;
      Method m=class_getInstanceMethod(C,s); if(!m) continue; IMP imp=method_getImplementation(m); if(imp==_objc_msgForward) continue;
      char on[200]; snprintf(on,sizeof on,"gg_o_%s",sn); class_addMethod(C,sel_registerName(on),imp,te); class_replaceMethod(C,s,_objc_msgForward,te); n++; }
    free(ml); }
  class_replaceMethod(C,@selector(forwardInvocation:),(IMP)gg_fwd,"v@:@"); return n; }
static int otherValue(rec_t*r,uint64_t*out){ SEL s=sel_registerName(r->name); if(![(NSObject*)other respondsToSelector:s]) return 0;
  NSMethodSignature*sig=[(NSObject*)other methodSignatureForSelector:s]; if(!sig||sig.numberOfArguments!=(unsigned)(r->hasarg?3:2)||!isScalar(sig.methodReturnType)||sig.methodReturnLength>8) return 0;
  NSInvocation*iv=[NSInvocation invocationWithMethodSignature:sig]; iv.selector=s; if(r->hasarg){ uint64_t a=r->arg; [iv setArgument:&a atIndex:2]; }
  [iv invokeWithTarget:other]; uint64_t v=0; [iv getReturnValue:&v]; *out=v; return 1; }
static uint64_t mask(char rt,uint64_t v){ switch(rt){case 'c':case 'C':case 'B': return v&0xff; case 's':case 'S': return v&0xffff; case 'i':case 'I':case 'f': return v&0xffffffffu; default: return v;} }

static void dumpsel(const char*want,FILE*o){ for(uint32_t i=0;i<_dyld_image_count();i++){ const char*n=_dyld_get_image_name(i); const char*b=strrchr(n,'/'); b=b?b+1:n; if(strcmp(b,want)) continue;
    const struct mach_header_64*h=(const struct mach_header_64*)_dyld_get_image_header(i); intptr_t sl=_dyld_get_image_vmaddr_slide(i); unsigned long sz=0;
    uint8_t*p=getsectiondata(h,"__DATA_CONST","__objc_selrefs",&sz); if(!p) p=getsectiondata(h,"__DATA","__objc_selrefs",&sz);
    fprintf(o,"# %s slide=0x%lx selrefs=%lu\n",want,(long)sl,sz/8); if(!p) return;
    for(unsigned long k=0;k+8<=sz;k+=8){ SEL s=*(SEL*)(p+k); fprintf(o,"0x%llX %s\n",(unsigned long long)((uintptr_t)(p+k)-(uintptr_t)sl),s?sel_getName(s):"?"); }
    return; }
  fprintf(o,"# %s: nu e încărcat\n",want); }
static id<MTLTexture> mkpriv(void){ MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:W height:H mipmapped:NO];
  d.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead; d.storageMode=MTLStorageModePrivate; return [dev newTextureWithDescriptor:d]; }
static id<MTLTexture> mkio(void){ NSDictionary*p=@{(id)kIOSurfaceWidth:@W,(id)kIOSurfaceHeight:@H,(id)kIOSurfaceBytesPerElement:@4,(id)kIOSurfacePixelFormat:@((uint32_t)'BGRA')};
  IOSurfaceRef s=IOSurfaceCreate((__bridge CFDictionaryRef)p); if(!s) return nil;
  MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:W height:H mipmapped:NO];
  d.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead; d.storageMode=MTLStorageModeManaged; id<MTLTexture> t=[dev newTextureWithDescriptor:d iosurface:s plane:0]; CFRelease(s); return t; }
static void flushq(void){ id<MTLCommandBuffer> b=[q commandBuffer]; [b commit]; [b waitUntilCompleted]; }
static void readback(id<MTLTexture> t,uint8_t*out){ id<MTLCommandBuffer> b=[q commandBuffer]; id<MTLBlitCommandEncoder> e=[b blitCommandEncoder];
  [e copyFromTexture:t sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(W,H,1) toBuffer:rb destinationOffset:0 destinationBytesPerRow:W*4 destinationBytesPerImage:W*H*4];
  [e endEncoding]; [b commit]; [b waitUntilCompleted]; memcpy(out,rb.contents,W*H*4); }
static void savepng(uint8_t*px,const char*path){ CGColorSpaceRef cs=CGColorSpaceCreateDeviceRGB();
  CGContextRef c=CGBitmapContextCreate(px,W,H,8,W*4,cs,(CGBitmapInfo)kCGImageAlphaPremultipliedFirst|kCGBitmapByteOrder32Little); CGImageRef im=CGBitmapContextCreateImage(c);
  CFURLRef u=CFURLCreateFromFileSystemRepresentation(NULL,(const UInt8*)path,strlen(path),false); CGImageDestinationRef d=CGImageDestinationCreateWithURL(u,kUTTypePNG,1,NULL);
  if(d){ CGImageDestinationAddImage(d,im,NULL); CGImageDestinationFinalize(d); CFRelease(d);} CFRelease(u); CGImageRelease(im); CGContextRelease(c); CGColorSpaceRelease(cs); }
static double lum(uint8_t*p,int x0,int y0,int x1,int y1){ double s=0; long c=0; for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++){ uint8_t*o=p+(y*W+x)*4; s+=0.0722*o[0]+0.7152*o[1]+0.2126*o[2]; c++; } return c?s/c:0; }
static void ebox(int k,int*x0,int*y0,int*x1,int*y1){ NSRect e=rs[k]; *x0=(int)e.origin.x; *x1=*x0+(int)e.size.width; *y0=H-(int)(e.origin.y+e.size.height); *y1=H-(int)e.origin.y; }
static long diffpx(uint8_t*a,uint8_t*b,int k,int*mx){ int x0,y0,x1,y1; ebox(k,&x0,&y0,&x1,&y1); long c=0; for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++){ int o=(y*W+x)*4, m=0;
  for(int ch=0;ch<3;ch++){ int d=abs(a[o+ch]-b[o+ch]); if(d>m) m=d; } if(m>8) c++; if(mx && m>*mx) *mx=m; } return c; }
static double meanabs(uint8_t*a,uint8_t*b){ double s=0; long c=0; for(int k=0;k<4;k++){ int x0,y0,x1,y1; ebox(k,&x0,&y0,&x1,&y1); for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++) for(int ch=0;ch<3;ch++){ int o=(y*W+x)*4+ch; s+=abs(a[o]-b[o]); c++; } } return c?s/c:0; }
static void bump(int i){ [CATransaction begin]; [CATransaction setDisableActions:YES]; tick.opacity=(i%2)?0.02f:0.03f; [CATransaction commit]; [CATransaction flush]; }

static NSView* scene(NSWindow**winOut){
  rs[0]=NSMakeRect(20,230,52,52); rs[1]=NSMakeRect(300,236,110,44); rs[2]=NSMakeRect(420,236,80,44); rs[3]=NSMakeRect(40,40,300,150);
  NSView*root=[[NSView alloc] initWithFrame:NSMakeRect(0,0,W,H)]; root.wantsLayer=YES; root.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
  CAGradientLayer*g=[CAGradientLayer layer]; g.frame=CGRectMake(0,0,W,H);
  g.colors=@[(__bridge_transfer id)CGColorCreateGenericRGB(0.9,0.2,0.1,1),(__bridge_transfer id)CGColorCreateGenericRGB(0.1,0.4,0.9,1),(__bridge_transfer id)CGColorCreateGenericRGB(0.1,0.8,0.3,1)];
  g.startPoint=CGPointMake(0,0); g.endPoint=CGPointMake(1,1); [root.layer addSublayer:g];
  for(int i=0;i<13;i++){ CALayer*s=[CALayer layer]; s.frame=CGRectMake(i*40,0,14,H); s.backgroundColor=CGColorCreateGenericGray(i%2?0.05:0.95,1); [root.layer addSublayer:s]; }
  tick=[CALayer layer]; tick.frame=CGRectMake(0,0,1,1); tick.backgroundColor=CGColorCreateGenericGray(0.5,1); tick.opacity=0.02f; [root.layer addSublayer:tick];
  Class GC=NSClassFromString(@"NSGlassEffectView");
  for(int i=0;i<4;i++){ NSView*v;
    if(GC){ v=[[GC alloc] initWithFrame:rs[i]]; @try{ [v setValue:@(i<3?22.0:18.0) forKey:@"cornerRadius"]; }@catch(id e){}
      NSTextField*t=[NSTextField labelWithString:i==1?@"-   +":@"x"]; t.frame=NSMakeRect(10,8,60,24); t.textColor=NSColor.whiteColor; @try{ [v setValue:t forKey:@"contentView"]; }@catch(id e){} }
    else { NSVisualEffectView*e=[[NSVisualEffectView alloc] initWithFrame:rs[i]]; e.material=NSVisualEffectMaterialHUDWindow; e.blendingMode=NSVisualEffectBlendingModeWithinWindow; e.state=NSVisualEffectStateActive; e.wantsLayer=YES; v=e; }
    [root addSubview:v]; }
  NSWindow*win=[[NSWindow alloc] initWithContentRect:NSMakeRect(-30000,-30000,W,H) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
  win.releasedWhenClosed=NO; win.contentView=root; [root layoutSubtreeIfNeeded]; [root displayIfNeeded]; [CATransaction flush]; *winOut=win; return root; }

static uint8_t F[NFMAX][W*H*4];
// mod: 1 = private A/B, complet; 2 = IOSurface x3, complet; 3 = IOSurface x3, parțial peste sticlă
static int render(NSView*root,int mod,int nf){
  int nb=(mod==1)?2:3; id<MTLTexture> T[3]; for(int i=0;i<nb;i++){ T[i]=(mod==1)?mkpriv():mkio(); if(!T[i]){ printf("NU pot crea ținta %d (mod %d)\n",i,mod); return 0; } }
  CARenderer*r=[CARenderer rendererWithMTLTexture:T[0] options:@{kCARendererMetalCommandQueue:q}]; r.layer=root.layer; r.bounds=CGRectMake(0,0,W,H); [CATransaction flush];
  for(int i=0;i<nf+4;i++){ id<MTLTexture> t=T[i%nb]; bump(i); [r setDestination:t]; [r beginFrameAtTime:CACurrentMediaTime() timeStamp:NULL];
    if(mod==3 && i>=4){ for(int k=0;k<4;k++) [r addUpdateRect:NSRectToCGRect(NSInsetRect(rs[k],-12,-12))]; [r addUpdateRect:CGRectMake(0,0,2,2)]; }
    else [r addUpdateRect:r.bounds];
    [r render]; [r endFrame]; flushq(); if(i>=4) readback(t,F[i-4]); usleep(16000); }
  return nb; }
static void report(const char*TG,int nb,int nf,const char*O){
  int ch[4]={0},same[4]={0},mx[4]={0};
  for(int k=0;k<4;k++) for(int i=1;i<nf;i++){ if(diffpx(F[i],F[i-1],k,&mx[k])>100) ch[k]++; if(i>=nb && diffpx(F[i],F[i-nb],k,NULL)>100) same[k]++; }
  printf("REZULTAT %s: cadre (din %d) în care sticla s-a schimbat: buton=%d, butoane-dublu=%d, buton-mic=%d, panou=%d; dif. max %d/%d/%d/%d; schimbări față de ACELAȘI buffer (acum %d cadre): %d/%d/%d/%d\n",
    TG,nf-1,ch[0],ch[1],ch[2],ch[3],mx[0],mx[1],mx[2],mx[3],nb,same[0],same[1],same[2],same[3]);
  for(int i=0;i<6;i++){ printf("  cadru %d (buffer %d):",i,i%nb); for(int k=0;k<4;k++){ int x0,y0,x1,y1; ebox(k,&x0,&y0,&x1,&y1); printf(" %6.1f",lum(F[i],x0,y0,x1,y1)); } printf("\n"); }
  char path[1024]; for(int i=0;i<2;i++){ snprintf(path,sizeof path,"%s/%s-cadru-%02d.png",O,TG,i); savepng(F[i],path); } }
static void route(const char*TG,const char*O){
  static uint8_t bi[W*H*4], bn[W*H*4]; char p[1024]; FILE*f;
  snprintf(p,sizeof p,"%s/base-intel.raw",O); f=fopen(p,"rb"); size_t a=f?fread(bi,1,sizeof bi,f):0; if(f) fclose(f);
  snprintf(p,sizeof p,"%s/base-nvidia.raw",O); f=fopen(p,"rb"); size_t b=f?fread(bn,1,sizeof bn,f):0; if(f) fclose(f);
  int x0,y0,x1,y1; ebox(3,&x0,&y0,&x1,&y1); double L=lum(F[0],x0,y0,x1,y1);
  if(a!=sizeof bi||b!=sizeof bn){ printf("RUTA %s: panou %.1f (lipsesc referințele)\n",TG,L); return; }
  double dI=meanabs(F[0],bi), dN=meanabs(F[0],bn);
  printf("RUTA %s: panou %.1f; distanța față de Intel %.2f, față de NVIDIA %.2f => %s\n",TG,L,dI,dN, dI<1.0?"RUTA REDUSĂ (ca Intel)":(dN<1.0?"RUTA COMPLETĂ (ca NVIDIA)":(dI<dN?"mai aproape de Intel":"mai aproape de NVIDIA"))); }

int main(int argc,char**argv){ @autoreleasepool{
  if(argc>=3 && !strcmp(argv[1],"sel")){ dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight",RTLD_NOW); dlopen("/System/Library/Frameworks/CoreDisplay.framework/CoreDisplay",RTLD_NOW);
    FILE*o=fopen(argv[2],"w"); if(!o) return 5; dumpsel("QuartzCore",o); dumpsel("SkyLight",o); dumpsel("CoreDisplay",o); dumpsel("Metal",o); fclose(o); printf("GATA sel\n"); return 0; }
  if(argc<4){ fprintf(stderr,"uz: nv8 sel|scene|log|ovr ...\n"); return 2; }
  Dl_info me; if(dladdr((void*)&main,&me)) selfBase=me.dli_fbase;
  const char*cmd=argv[1]; const char*gpu=argv[2];
  dev=pick(gpu); other=pick(strcmp(gpu,"intel")?"intel":"nvidia"); if(!dev||!other){ printf("NU găsesc ambele plăci\n"); return 3; }
  int mod=1, nf=12; const char*TG=NULL,*O=NULL;
  if(!strcmp(cmd,"scene")){ if(argc<6) return 2; mod=atoi(argv[3]+1); TG=argv[4]; O=argv[5]; nf=(mod==1)?12:NFMAX; }
  else if(!strcmp(cmd,"log")){ if(argc<5) return 2; TG=argv[3]; O=argv[4]; LOGMODE=1; }
  else if(!strcmp(cmd,"ovr")){ if(argc<6) return 2; OVR=argv[3]; TG=argv[4]; O=argv[5]; }
  else return 2;
  int nw=0; if(LOGMODE) nw=wrapDevice(dev,NULL); else if(OVR) nw=wrapDevice(dev,OVR);
  printf("DEV %s (%s) unified=%d; cealaltă: %s; metode urmărite: %d\n",dev.name.UTF8String,object_getClassName(dev),dev.hasUnifiedMemory,other.name.UTF8String,nw);
  [NSApplication sharedApplication];
  q=[dev newCommandQueue]; rb=[dev newBufferWithLength:W*H*4 options:MTLResourceStorageModeShared];
  NSWindow*win=nil; NSView*root=scene(&win); (void)win;
  int nb=render(root,mod,nf); if(!nb) return 4;
  char p[1024];
  if(!strcmp(cmd,"scene")){ report(TG,nb,nf,O);
    if(mod==1){ snprintf(p,sizeof p,"%s/base-%s.raw",O,gpu); FILE*f=fopen(p,"wb"); if(f){ fwrite(F[0],1,W*H*4,f); fclose(f);} } route(TG,O); }
  if(!strcmp(cmd,"ovr")){ route(TG,O); snprintf(p,sizeof p,"%s/%s-cadru-00.png",O,TG); savepng(F[0],p); }
  if(LOGMODE){ LOGMODE=0; route(TG,O); int nd=0; char dl[4000]=""; 
    printf("JURNAL %s: %d selectori distincți (apelant, n, valoare pe %s, valoare pe cealaltă)\n",TG,nrec,gpu);
    for(int i=0;i<nrec;i++){ rec_t*r=&recs[i]; if(!strcmp(r->callers,"nv8")) continue; uint64_t ov=0; int ho=0; char vs[64]="", os2[64]="-";
      if(r->rt && strchr("cCsSiIlLqQB",r->rt)){ snprintf(vs,sizeof vs,"%llu",(unsigned long long)mask(r->rt,r->val)); if((ho=otherValue(r,&ov))) snprintf(os2,sizeof os2,"%llu",(unsigned long long)mask(r->rt,ov)); }
      else if(r->rt=='f'||r->rt=='d'){ snprintf(vs,sizeof vs,"(real)"); }
      else if(r->rt=='@') snprintf(vs,sizeof vs,"obiect%s",r->nnil?" NIL!":""); else snprintf(vs,sizeof vs,"void");
      int dif=(ho && mask(r->rt,ov)!=mask(r->rt,r->val));
      printf("  Q %-28s %s%s%s n=%ld val=%s cealaltă=%s%s%s\n",r->callers,r->name,r->hasarg?"(":"",r->hasarg?[[NSString stringWithFormat:@"%llu)",(unsigned long long)r->arg] UTF8String]:"",r->n,vs,os2,dif?"  <== DIFERĂ":"",r->nnil?"  <== a întors NIL":"");
      if(dif && !inList(dl,r->name) && strlen(dl)+strlen(r->name)+2<sizeof dl){ if(dl[0]) strcat(dl,","); strcat(dl,r->name); nd++; } }
    printf("DIFERA_LISTA %s\n",dl[0]?dl:"(niciuna)"); }
  printf("GATA %s\n",TG); return 0; }}
