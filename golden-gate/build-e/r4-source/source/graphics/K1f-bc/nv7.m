// GG-NVFLICKER-P7 fixture: sticlă Liquid Glass reală (NSGlassEffectView) desenată de QuartzCore (CARenderer) offscreen pe un GPU ales,
// 60 de cadre consecutive cu scena nemișcată. Măsoară dacă elementele de sticlă își schimbă starea de la un cadru la altul. Doar citire.
#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageIO/ImageIO.h>
#import <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#import <objc/runtime.h>
#define W 520
#define H 300
#define NF 60
static id<MTLDevice> dev; static id<MTLCommandQueue> q; static id<MTLBuffer> rb; static CALayer *tick;
static id<MTLTexture> mk(void){MTLTextureDescriptor*d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:W height:H mipmapped:NO];
  d.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead; d.storageMode=MTLStorageModePrivate; return [dev newTextureWithDescriptor:d];}
static void flushq(void){id<MTLCommandBuffer> b=[q commandBuffer]; [b commit]; [b waitUntilCompleted];}
static void readback(id<MTLTexture> t,uint8_t*out){id<MTLCommandBuffer> b=[q commandBuffer]; id<MTLBlitCommandEncoder> e=[b blitCommandEncoder];
  [e copyFromTexture:t sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(W,H,1) toBuffer:rb destinationOffset:0 destinationBytesPerRow:W*4 destinationBytesPerImage:W*H*4];
  [e endEncoding]; [b commit]; [b waitUntilCompleted]; memcpy(out,rb.contents,W*H*4);}
static void savepng(uint8_t*px,const char*path){CGColorSpaceRef cs=CGColorSpaceCreateDeviceRGB();
  CGContextRef c=CGBitmapContextCreate(px,W,H,8,W*4,cs,(CGBitmapInfo)kCGImageAlphaPremultipliedFirst|kCGBitmapByteOrder32Little); CGImageRef im=CGBitmapContextCreateImage(c);
  CFURLRef u=CFURLCreateFromFileSystemRepresentation(NULL,(const UInt8*)path,strlen(path),false); CGImageDestinationRef d=CGImageDestinationCreateWithURL(u,kUTTypePNG,1,NULL);
  if(d){CGImageDestinationAddImage(d,im,NULL); CGImageDestinationFinalize(d); CFRelease(d);} CFRelease(u); CGImageRelease(im); CGContextRelease(c); CGColorSpaceRelease(cs);}
static void dump(CALayer*l,int depth){ if(depth>7) return; printf("  %*s%s",depth*2,"",object_getClassName(l));
  if(l.filters.count){printf(" filters=["); for(id f in l.filters) printf("%s ",[[f description] UTF8String]); printf("]");}
  if(l.compositingFilter) printf(" compositing=%s",[[l.compositingFilter description] UTF8String]);
  if(l.opacity<1) printf(" opacity=%.3f",l.opacity); if(!l.allowsGroupOpacity) printf(" noGroupOpacity");
  for(NSString*k in @[@"statisticsType",@"statisticsInterval",@"captureOnly",@"groupName",@"scale",@"marginWidth"]){ @try{ id v=[l valueForKey:k]; if(v && ![v isEqual:@0] && ![v isEqual:@NO]) printf(" %s=%s",k.UTF8String,[[v description] UTF8String]); }@catch(id e){} }
  printf(" frame=%.0f,%.0f,%.0fx%.0f\n",l.frame.origin.x,l.frame.origin.y,l.frame.size.width,l.frame.size.height);
  for(CALayer*s in l.sublayers) dump(s,depth+1);}
static int countbd(CALayer*l){int n=strstr(object_getClassName(l),"Backdrop")?1:0; for(CALayer*s in l.sublayers) n+=countbd(s); return n;}
static int countfl(CALayer*l){int n=l.filters.count?1:0; for(CALayer*s in l.sublayers) n+=countfl(s); return n;}
static double lum(uint8_t*p,int x0,int y0,int x1,int y1){double s=0; long c=0; for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){uint8_t*o=p+(y*W+x)*4; s+=0.0722*o[0]+0.7152*o[1]+0.2126*o[2]; c++;} return c?s/c:0;}
static void bump(int i){[CATransaction begin]; [CATransaction setDisableActions:YES]; tick.opacity=(i%2)?0.02f:0.03f; [CATransaction commit]; [CATransaction flush];}
int main(int argc,char**argv){@autoreleasepool{
  if(argc<3){fprintf(stderr,"uz: nv7 intel|nvidia DIR [eticheta]\n"); return 2;} const char*TG=argc>3?argv[3]:argv[1];
  [NSApplication sharedApplication];
  for(id<MTLDevice> d in MTLCopyAllDevices()) if((!strcmp(argv[1],"intel"))==(d.lowPower?1:0)) dev=d;
  if(!dev){printf("NU găsesc %s\n",argv[1]); return 3;}
  printf("DEV %s unified=%d kepler_disable=%s\n",dev.name.UTF8String,dev.hasUnifiedMemory,getenv("GG_KEPLER_DISABLE")?"1":"0");
  q=[dev newCommandQueue]; rb=[dev newBufferWithLength:W*H*4 options:MTLResourceStorageModeShared];
  NSView*root=[[NSView alloc] initWithFrame:NSMakeRect(0,0,W,H)]; root.wantsLayer=YES; root.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
  CAGradientLayer*g=[CAGradientLayer layer]; g.frame=CGRectMake(0,0,W,H);
  g.colors=@[(__bridge_transfer id)CGColorCreateGenericRGB(0.9,0.2,0.1,1),(__bridge_transfer id)CGColorCreateGenericRGB(0.1,0.4,0.9,1),(__bridge_transfer id)CGColorCreateGenericRGB(0.1,0.8,0.3,1)];
  g.startPoint=CGPointMake(0,0); g.endPoint=CGPointMake(1,1); [root.layer addSublayer:g];
  for(int i=0;i<13;i++){CALayer*s=[CALayer layer]; s.frame=CGRectMake(i*40,0,14,H); s.backgroundColor=CGColorCreateGenericGray(i%2?0.05:0.95,1); [root.layer addSublayer:s];}
  tick=[CALayer layer]; tick.frame=CGRectMake(0,0,1,1); tick.backgroundColor=CGColorCreateGenericGray(0.5,1); tick.opacity=0.02f; [root.layer addSublayer:tick];
  Class GC=NSClassFromString(@"NSGlassEffectView"); printf("NSGlassEffectView: %s\n",GC?"da":"NU (folosesc NSVisualEffectView)");
  NSRect rs[4]={NSMakeRect(20,230,52,52),NSMakeRect(300,236,110,44),NSMakeRect(420,236,80,44),NSMakeRect(40,40,300,150)};
  NSMutableArray*glass=[NSMutableArray array];
  for(int i=0;i<4;i++){NSView*v;
    if(GC){v=[[GC alloc] initWithFrame:rs[i]]; @try{[v setValue:@(i<3?22.0:18.0) forKey:@"cornerRadius"];}@catch(id e){}
      NSTextField*t=[NSTextField labelWithString:i==1?@"−   +":@"×"]; t.frame=NSMakeRect(10,8,60,24); t.textColor=NSColor.whiteColor;
      @try{[v setValue:t forKey:@"contentView"];}@catch(id e){}}
    else {NSVisualEffectView*e=[[NSVisualEffectView alloc] initWithFrame:rs[i]]; e.material=NSVisualEffectMaterialHUDWindow; e.blendingMode=NSVisualEffectBlendingModeWithinWindow; e.state=NSVisualEffectStateActive; e.wantsLayer=YES; v=e;}
    [root addSubview:v]; [glass addObject:v];}
  [root layoutSubtreeIfNeeded]; [root displayIfNeeded];
  [CATransaction flush];
  int bd=countbd(root.layer); printf("straturi backdrop fără fereastră: %d (straturi cu filtre: %d)\n",bd,countfl(root.layer));
  NSWindow*win=nil;
  if(bd==0){ win=[[NSWindow alloc] initWithContentRect:NSMakeRect(-30000,-30000,W,H) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    win.releasedWhenClosed=NO; win.contentView=root; [root layoutSubtreeIfNeeded]; [root displayIfNeeded]; [CATransaction flush];
    bd=countbd(root.layer); printf("straturi backdrop cu fereastră ascunsă (neafișată pe ecran): %d (straturi cu filtre: %d)\n",bd,countfl(root.layer)); }
  id<MTLTexture> A=mk(),B=mk();
  CARenderer*r=[CARenderer rendererWithMTLTexture:A options:@{kCARendererMetalCommandQueue:q}]; r.layer=root.layer; r.bounds=CGRectMake(0,0,W,H);
  [CATransaction flush];
  printf("arborele de straturi (sticla):\n"); dump(((NSView*)glass[0]).layer,1); dump(((NSView*)glass[3]).layer,1);
  static uint8_t f[NF][W*H*4]; char path[1024]; const char*O=argv[2];
  for(int i=0;i<NF+4;i++){ id<MTLTexture> t=(i%2)?B:A; bump(i); [r setDestination:t]; [r beginFrameAtTime:CACurrentMediaTime() timeStamp:NULL];
    [r addUpdateRect:r.bounds]; [r render]; [r endFrame]; flushq(); if(i>=4) readback(t,f[i-4]); usleep(16000);}
  // per element: număr de cadre consecutive cu schimbare >8 niveluri pe >100 px (y în textură e de sus)
  int changed[4]={0}; int maxd[4]={0}; long anyc=0;
  for(int k=0;k<4;k++){ NSRect e=rs[k]; int x0=e.origin.x,x1=x0+e.size.width,y0=H-(int)(e.origin.y+e.size.height),y1=H-(int)e.origin.y;
    for(int i=1;i<NF;i++){ long c=0; for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){int o=(y*W+x)*4; int m=0; for(int ch=0;ch<3;ch++){int d=abs(f[i][o+ch]-f[i-1][o+ch]); if(d>m)m=d;} if(m>8)c++; if(m>maxd[k])maxd[k]=m;} if(c>100)changed[k]++; anyc+=c;}}
  // ping-pong: cadrul i diferă de i-1 dar e identic cu i-2 (stare legată de textura A/B)
  int pp[4]={0};
  for(int k=0;k<4;k++){ NSRect e=rs[k]; int x0=e.origin.x,x1=x0+e.size.width,y0=H-(int)(e.origin.y+e.size.height),y1=H-(int)e.origin.y;
    for(int i=2;i<NF;i++){ long c1=0,c2=0; for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){int o=(y*W+x)*4; int m1=0,m2=0; for(int ch=0;ch<3;ch++){int d1=abs(f[i][o+ch]-f[i-1][o+ch]),d2=abs(f[i][o+ch]-f[i-2][o+ch]); if(d1>m1)m1=d1; if(d2>m2)m2=d2;} if(m1>8)c1++; if(m2>8)c2++;} if(c1>100&&c2<=100) pp[k]++; }}
  printf("REZULTAT %s: din care alternanță A/B (identic cu cadrul de acum 2): %d/%d/%d/%d\n",TG,pp[0],pp[1],pp[2],pp[3]);
  printf("luminozitate medie pe cadru (primele 12) buton/butoane-dublu/buton-mic/panou/tot:\n");
  for(int i=0;i<12;i++){ printf("  cadru %2d (%c):",i,(i%2)?'B':'A'); for(int k=0;k<4;k++){NSRect e=rs[k]; printf(" %6.1f",lum(f[i],e.origin.x,H-(int)(e.origin.y+e.size.height),e.origin.x+e.size.width,H-(int)e.origin.y));} printf(" %6.1f\n",lum(f[i],0,0,W,H)); }
  int whole=0; for(int i=1;i<NF;i++){ long c=0; for(long p=0;p<(long)W*H;p++){int m=0; for(int ch=0;ch<3;ch++){int d=abs(f[i][p*4+ch]-f[i-1][p*4+ch]); if(d>m)m=d;} if(m>8)c++;} if(c>100) whole++; }
  printf("REZULTAT %s: cadre (din %d) cu schimbări oriunde în imagine: %d\n",TG,NF-1,whole);
  printf("REZULTAT %s: cadre (din %d) în care elementul de sticlă s-a schimbat: buton=%d, butoane-dublu=%d, buton-mic=%d, panou=%d; diferențe maxime %d/%d/%d/%d\n",
    TG,NF-1,changed[0],changed[1],changed[2],changed[3],maxd[0],maxd[1],maxd[2],maxd[3]);
  for(int i=0;i<4;i++){snprintf(path,sizeof path,"%s/%s-cadru-%02d.png",O,TG,i); savepng(f[i],path);}
  snprintf(path,sizeof path,"%s/%s-cadre.raw",O,TG); FILE*fp=fopen(path,"wb"); if(fp){fwrite(f,1,sizeof f>W*H*4*12?W*H*4*12:sizeof f,fp); fclose(fp);}
  printf("GATA %s\n",TG); return 0;}}
