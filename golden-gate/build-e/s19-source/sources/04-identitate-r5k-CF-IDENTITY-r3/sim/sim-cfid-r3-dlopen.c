#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <dlfcn.h>
static const char *G; static const char *guest(void) { return G; }
static int loaded, exported = 1, nopen; static const char *cfpath = "/usr/libexec/hao", *cfname = "hao";
static const char **gp(void) { return &cfpath; } static const char **gn(void) { return &cfname; }
static void *mdlopen(const char *p, int m) { nopen++; return (m & RTLD_NOLOAD) && loaded && !strcmp(p, "/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation") ? (void *)1 : NULL; }
static void *mdlsym(void *h, const char *n) { (void)h; if (!exported) return NULL; return !strcmp(n, "_CFGetProcessPath") ? (void *)gp : !strcmp(n, "_CFGetProgname") ? (void *)gn : NULL; }
static int mdlclose(void *h) { (void)h; return 0; }
#define dlopen mdlopen
#define dlsym mdlsym
#define dlclose mdlclose
#define visibility(x) unused
#include "cfid3.inc"
int f, k;
#define C(c,m) do{ if(c){k++;printf("  OK   %s\n",m);}else{f++;printf("  FAIL %s\n",m);} }while(0)
/* bundle_dlopen r5k, cu dlopen-ul r5j simulat */
static void *open_r5j(const char *p, int m, const void *ra) { (void)m; (void)ra; if (!strcmp(p, "CF-lazy")) loaded = 1; return strcmp(p, "lipsa") ? (void *)2 : NULL; }
static void *b_dlopen(const char *p, int m) { void *h = open_r5j(p, m, __builtin_return_address(0)); if (h) hao_identity_cf_late(); return h; }
int main(void){
  G = NULL; loaded = 1; cf_identity(); C(!strcmp(cfpath,"/usr/libexec/hao"), "fără drum de oaspete (stub încorporat): nimic schimbat");
  b_dlopen("x", 0); C(!strcmp(cfpath,"/usr/libexec/hao"), "fără drum de oaspete: nici după dlopen");
  G = "/Users/gg-user/x/swift-driver"; loaded = 0; cf_identity(); C(!strcmp(cfpath,"/usr/libexec/hao"), "CoreFoundation neîncărcat la hao_identity_image: nimic schimbat");
  b_dlopen("lipsa", 0); C(!strcmp(cfpath,"/usr/libexec/hao"), "dlopen eșuat: nimic schimbat");
  b_dlopen("altceva", 0); C(!strcmp(cfpath,"/usr/libexec/hao"), "dlopen care nu încarcă CoreFoundation: nimic schimbat");
  b_dlopen("CF-lazy", 0); C(!strcmp(cfpath,"/Users/gg-user/x/swift-driver") && !strcmp(cfname,"swift-driver"), "CoreFoundation încărcat târziu printr-un dlopen: drumul și numele oaspetelui");
  int n0 = nopen; b_dlopen("altceva", 0); b_dlopen("altceva", 0); C(nopen - n0 == 0, "după scriere, dlopen-urile nu mai cheamă dyld din cârlig (doar o citire atomică)");
  cfpath = "/usr/libexec/hao"; G = "/alt/y"; cf_identity(); b_dlopen("x", 0); C(!strcmp(cfpath,"/usr/libexec/hao"), "o singură scriere pe proces");
  /* proces nou: CF încărcat înainte, scriere la hao_identity_image */
  return f ? 1 : 0;
}
