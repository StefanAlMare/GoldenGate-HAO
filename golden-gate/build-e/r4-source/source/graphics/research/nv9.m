// GG-NVFLICKER-P9 observator: fereastră reală pe ecran cu straturi CABackdropLayer care cer luminozitatea de sub ele (tracksLuma).
// WindowServer o calculează pe GPU-ul ecranului și o trimite înapoi (backdropLayer:didChangeLuma:). Scena e nemișcată, deci valorile corecte sunt constante.
// Uz: nv9 SECUNDE FISIER. Doar citire; nimic instalat; fereastra se închide singură.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <stdio.h>
#define NL 4
static double T0; static FILE *LOG; static long cnt[NL]; static double mn[NL],mx[NL],sum[NL],sq[NL],last[NL]; static long jumps[NL], prot[NL]; static int haveLast[NL];
static NSArray *LAYERS; static NSMutableSet *asked;
@interface Obs : NSObject @end
@implementation Obs
- (BOOL)respondsToSelector:(SEL)s { const char*n=sel_getName(s); if(strstr(n,"uma")||strstr(n,"backdrop")||strstr(n,"Backdrop")){ @synchronized(asked){ [asked addObject:@(n)]; } } return [super respondsToSelector:s]; }
- (void)backdropLayer:(id)layer didChangeLuma:(double)luma {
  NSUInteger k=[LAYERS indexOfObjectIdenticalTo:layer]; int i=(k==NSNotFound)?NL-1:(int)k; double t=CACurrentMediaTime()-T0;
  fprintf(LOG,"%.3f strat=%d luma=%.5f\n",t,i,luma);
  if(!cnt[i]){ mn[i]=mx[i]=luma; } cnt[i]++; if(luma<mn[i]) mn[i]=luma; if(luma>mx[i]) mx[i]=luma; sum[i]+=luma; sq[i]+=luma*luma;
  if(haveLast[i] && fabs(luma-last[i])>0.05) jumps[i]++; last[i]=luma; haveLast[i]=1; }
- (void)backdropLayer:(id)layer didSampleProtectedLuma:(double)luma { NSUInteger k=[LAYERS indexOfObjectIdenticalTo:layer]; int i=(k==NSNotFound)?NL-1:(int)k; prot[i]++;
  fprintf(LOG,"%.3f strat=%d PROTECTED luma=%.5f\n",CACurrentMediaTime()-T0,i,luma); }
- (id<CAAction>)actionForLayer:(CALayer*)l forKey:(NSString*)k { return (id)[NSNull null]; }
@end
int main(int argc,char**argv){ @autoreleasepool{
  double secs=argc>1?atof(argv[1]):15; LOG=fopen(argc>2?argv[2]:"/dev/stdout","w"); if(!LOG) return 2; asked=[NSMutableSet set];
  [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
  NSRect fr=NSMakeRect(80,260,640,300);
  NSWindow*w=[[NSWindow alloc] initWithContentRect:fr styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
  w.title=@"GG-NVFLICKER-P9 (se închide singură)"; w.level=NSFloatingWindowLevel; w.releasedWhenClosed=NO;
  NSView*cv=w.contentView; cv.wantsLayer=YES; CALayer*root=cv.layer; root.backgroundColor=CGColorCreateGenericGray(0.5,1);
  // dreapta: dungi alb/negru și gradient colorat, nemișcate
  for(int i=0;i<8;i++){ CALayer*s=[CALayer layer]; s.frame=CGRectMake(320+i*40,0,20,300); s.backgroundColor=CGColorCreateGenericGray(i%2?0.05:0.95,1); [root addSublayer:s]; }
  CAGradientLayer*g=[CAGradientLayer layer]; g.frame=CGRectMake(0,0,320,90);
  g.colors=@[(__bridge_transfer id)CGColorCreateGenericRGB(0.9,0.2,0.1,1),(__bridge_transfer id)CGColorCreateGenericRGB(0.1,0.4,0.9,1)]; g.startPoint=CGPointMake(0,0.5); g.endPoint=CGPointMake(1,0.5); [root addSublayer:g];
  Class BD=NSClassFromString(@"CABackdropLayer"); if(!BD){ fprintf(LOG,"NU există CABackdropLayer\n"); return 3; }
  Obs*o=[Obs new]; NSMutableArray*L=[NSMutableArray array];
  CGRect rr[NL-1]={CGRectMake(40,140,160,110),CGRectMake(360,140,240,110),CGRectMake(40,10,240,70)};
  const char*nm[NL]={"gri 50%","dungi alb/negru","gradient roșu-albastru","necunoscut"};
  for(int i=0;i<NL-1;i++){ CALayer*b=[BD layer]; b.frame=rr[i]; b.delegate=(id)o; b.cornerRadius=18;
    @try{ [b setValue:@YES forKey:@"tracksLuma"]; }@catch(id e){ fprintf(LOG,"tracksLuma refuzat\n"); }
    @try{ [b setValue:@YES forKey:@"tracksLumaWhileHidden"]; }@catch(id e){}
    @try{ [b setValue:@60.0 forKey:@"lumaUpdateRate"]; }@catch(id e){}
    Class F=NSClassFromString(@"CAFilter"); if(F){ id blur=[F performSelector:@selector(filterWithType:) withObject:@"gaussianBlur"]; [blur setValue:@8 forKey:@"inputRadius"]; b.filters=@[blur]; }
    [root addSublayer:b]; [L addObject:b]; }
  LAYERS=L;
  Class GC=NSClassFromString(@"NSGlassEffectView"); if(GC){ NSView*gv=[[GC alloc] initWithFrame:NSMakeRect(420,20,180,60)]; [cv addSubview:gv]; }
  [w orderFrontRegardless]; [CATransaction flush];
  fprintf(LOG,"START %.0f s; ecranul: %s\n",secs,[[NSScreen mainScreen].localizedName UTF8String]);
  for(int i=0;i<NL-1;i++){ id b=L[i]; fprintf(LOG,"  strat %d (%s): tracksLuma=%s lumaUpdateRate=%s\n",i,nm[i],[[[b valueForKey:@"tracksLuma"] description] UTF8String],[[[b valueForKey:@"lumaUpdateRate"] description] UTF8String]); }
  fflush(LOG); T0=CACurrentMediaTime();
  [NSTimer scheduledTimerWithTimeInterval:secs repeats:NO block:^(NSTimer*t){ [NSApp stop:nil]; NSEvent*e=[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0]; [NSApp postEvent:e atStart:YES]; }];
  [NSApp run];
  [w orderOut:nil];
  fprintf(LOG,"\nREZUMAT (%.0f s, scena nemișcată; valorile corecte ar trebui să fie constante):\n",secs);
  for(int i=0;i<NL;i++){ if(!cnt[i] && !prot[i] && i==NL-1) continue; double m=cnt[i]?sum[i]/cnt[i]:0, sd=cnt[i]>1?sqrt(fmax(0,sq[i]/cnt[i]-m*m)):0;
    fprintf(LOG,"REZULTAT strat %d (%s): %ld valori, min %.4f, max %.4f, medie %.4f, abatere %.4f, salturi >0.05: %ld, protejate: %ld\n",i,nm[i],cnt[i],cnt[i]?mn[i]:0,cnt[i]?mx[i]:0,m,sd,jumps[i],prot[i]); }
  fprintf(LOG,"întrebări ale delegatului: "); for(NSString*s in asked) fprintf(LOG,"%s ",s.UTF8String); fprintf(LOG,"\nGATA\n"); fclose(LOG); return 0; }}
