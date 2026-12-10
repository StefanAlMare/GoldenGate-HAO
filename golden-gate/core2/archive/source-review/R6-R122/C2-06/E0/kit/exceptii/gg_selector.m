// GG-C2-62 · CORE2 · ISS-040 · doar citire. GG-C2-61: pointerul 0x0020019008070c10 e personality-ul din CIE-ul libdispatch și apare
// identic pe iMac Apple 25G342 → nu e defectul; procesele cad oricum pe o excepție necapturată. Aici aflăm excepția exactă:
// apelăm -[WiFiShim networkProfileAttributes] (SymptomEvaluator) în @try și listăm imaginile încărcate din afara cache-ului dyld.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
extern const void *_dyld_get_shared_cache_range(size_t *len);
int main(void){ @autoreleasepool{ setvbuf(stdout,NULL,_IONBF,0);
  void *h=dlopen("/System/Library/PrivateFrameworks/Symptoms.framework/Versions/A/Frameworks/SymptomEvaluator.framework/Versions/A/SymptomEvaluator",RTLD_LAZY);
  printf("GG_SEL SymptomEvaluator %s\n",h?"încărcat":dlerror());
  Class c=NSClassFromString(@"WiFiShim"); printf("GG_SEL WiFiShim=%s\n",c?"da":"nu");
  if(c){ id o=nil; @try{ SEL s=NSSelectorFromString(@"sharedInstance"); o=[c respondsToSelector:s]?[c performSelector:s]:[c new];
      printf("GG_SEL instanță=%s\n",o?NSStringFromClass([o class]).UTF8String:"nil");
      id r=[o performSelector:NSSelectorFromString(@"networkProfileAttributes")]; printf("GG_SEL rezultat=%s\n",[[r description] substringToIndex:MIN((NSUInteger)200,[[r description] length])].UTF8String);
    } @catch(NSException *e){ printf("GG_SEL EXCEPȚIE %s: %s\n",e.name.UTF8String,e.reason.UTF8String); } }
  size_t len=0; const uint8_t *b=_dyld_get_shared_cache_range(&len);
  for(uint32_t i=0;i<_dyld_image_count();i++){ const uint8_t *m=(const void*)_dyld_get_image_header(i); if(m>=b&&m<b+len) continue; printf("GG_SEL în afara cache-ului: %s\n",_dyld_get_image_name(i)); }
  return 0; } }
