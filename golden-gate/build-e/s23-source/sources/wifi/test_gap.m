// Program de test MBP91: clasa falsa (dupa -D) + dlopen; afiseaza ce raspunde metoda.
#include <dlfcn.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <stdio.h>
#include <string.h>
#include <mach-o/dyld.h>
#ifdef FAKE
__attribute__((objc_root_class)) @interface CWFNetworkProfile { Class isa;
#if FAKE == 2
  BOOL _isConnectivityAssistEnabled;
#endif
}
#if FAKE == 3
- (BOOL)isConnectivityAssistEnabled;
#endif
@end
@implementation CWFNetworkProfile
#if FAKE == 3
- (BOOL)isConnectivityAssistEnabled { return YES; }
#endif
@end
#endif
int main(int c, char **v) {
  SEL s = sel_registerName("isConnectivityAssistEnabled");
  Class k = objc_lookUpClass("CWFNetworkProfile");
  printf("inainte: clasa=%d metoda=%d\n", k != 0, k && class_getInstanceMethod(k, s));
  for (int i = 1; i < c; i++) { void *h = dlopen(v[i], RTLD_NOW); printf("dlopen %s: %s\n", strrchr(v[i], '/') + 1, h ? "OK" : dlerror()); if (!h) return 2; }
  k = objc_lookUpClass("CWFNetworkProfile");
  printf("dupa: clasa=%d", k != 0);
  if (k) {
    Method m = class_getInstanceMethod(k, s); printf(" imagine=%s metoda=%d", class_getImageName(k), m != 0);
    if (m) {
      id o = class_createInstance(k, 0); Dl_info d; dladdr((void *)method_getImplementation(m), &d);
      printf(" din=%s valoare=%d", strrchr(d.dli_fname, '/') + 1, ((BOOL(*)(id, SEL))objc_msgSend)(o, s));
#if defined(FAKE) && FAKE == 2
      *((BOOL *)(void *)o + ivar_getOffset(class_getInstanceVariable(k, "_isConnectivityAssistEnabled"))) = YES;
      printf(" valoare_ivar_YES=%d", ((BOOL(*)(id, SEL))objc_msgSend)(o, s));
#endif
    }
  }
  printf("\nimagini GG/CoreWiFi/CoreSpotlight:\n");
  for (uint32_t i = 0; i < _dyld_image_count(); i++) { const char *n = _dyld_get_image_name(i); if (strstr(n, "GGCWF") || strstr(n, "g.dylib") || strstr(n, "CoreWiFi") || strstr(n, "CoreSpotlight")) printf("  %s\n", n); }
  return 0;
}
