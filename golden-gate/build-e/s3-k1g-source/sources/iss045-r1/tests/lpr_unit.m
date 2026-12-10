// Unit test (iMac, no GPU needed): GG-METAL-LOWPOWER-ROUTE filter on mock devices. MRR, like the adapter.
#import <Foundation/Foundation.h>
#include "../adapter/diag.h"
#include "../adapter/lowpower_route.h"
@interface Dev : NSObject { @public BOOL low, rem; const char *n; } @end
@implementation Dev - (BOOL)isLowPower{return low;} - (BOOL)isRemovable{return rem;} - (BOOL)isHeadless{return NO;} @end
static Dev *mk(const char *n, BOOL low, BOOL rem){Dev *d=[Dev new]; d->n=n; d->low=low; d->rem=rem; return d;}
static int fails;
static void check(const char *name, NSArray *in, unsigned long want, BOOL sameObj){
  [in retain]; NSArray *out=(NSArray*)gg_metal_abi_route_devices(in);
  BOOL ok = out.count==want && ((out==in)==sameObj);
  for (Dev *d in out) if (want<in.count && d->low) ok=NO;
  printf("%s %s (in=%lu out=%lu)\n", ok?"PASS":"FAIL", name, (unsigned long)in.count, (unsigned long)out.count); if(!ok)fails++;
  [out release];
}
int main(void){ @autoreleasepool{
  Dev *hd=mk("HD4000",YES,NO), *nv=mk("GT650M",NO,NO), *eg=mk("eGPU",NO,YES);
  check("hd+nv -> nv", @[hd,nv], 1, NO);
  check("nv+hd order -> nv", @[nv,hd], 1, NO);
  check("only hd -> unchanged", @[hd], 1, YES);
  check("only nv -> unchanged", @[nv], 1, YES);
  check("hd+egpu (no internal high) -> unchanged", @[hd,eg], 2, YES);
  check("hd+nv+egpu -> nv+egpu", @[hd,nv,eg], 2, NO);
  check("empty -> unchanged", @[], 0, YES);
  if (gg_metal_abi_route_devices(NULL)) { puts("FAIL null"); fails++; } else puts("PASS null");
  setenv("GG_LOWPOWER_ROUTE_DISABLE","1",1); /* state is per process; checked in a separate run */
  printf("REZULTAT %s fails=%d\n", fails?"FAIL":"PASS", fails);
  return fails!=0; } }
