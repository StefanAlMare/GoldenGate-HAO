#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <dlfcn.h>
static const char *G = "/p/q/xcodebuild"; static const char *guest(void) { return G; }
static int exported; static const char *cfpath = "/usr/libexec/hao", *cfname = "hao";
static const char **gp(void) { return &cfpath; } static const char **gn(void) { return &cfname; }
static void *mdlopen(const char *p, int m) { (void)p; (void)m; return (void *)1; }
static void *mdlsym(void *h, const char *n) { (void)h; if (!exported) return NULL; return !strcmp(n, "_CFGetProcessPath") ? (void *)gp : !strcmp(n, "_CFGetProgname") ? (void *)gn : NULL; }
static int mdlclose(void *h) { (void)h; return 0; }
#define dlopen mdlopen
#define dlsym mdlsym
#define dlclose mdlclose
#define visibility(x) unused
#include "cfid3.inc"
int main(int c, char **v){ (void)v; exported = c > 1; cf_identity(); hao_identity_cf_late();
  if (exported) { int ok = !strcmp(cfpath, G) && !strcmp(cfname, "xcodebuild"); printf("  %s CF exportă: scris la hao_identity_image\n", ok ? "OK  " : "FAIL"); return !ok; }
  int ok = !strcmp(cfpath, "/usr/libexec/hao"); printf("  %s CF fără simboluri: nimic scris, fără căderi\n", ok ? "OK  " : "FAIL"); return !ok; }
