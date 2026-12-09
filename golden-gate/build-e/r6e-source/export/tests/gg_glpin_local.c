/* GG-GLPIN r2 local test harness (iMac, no GPU, no SSH): includes the adapter's guard header directly.
 * usage: gg_glpin_local <bundle> <ctl|cand|off> <own|live|self> */
#include <dlfcn.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static void gg_diag(const char *fmt, ...) { va_list ap; va_start(ap, fmt); vfprintf(stderr, fmt, ap); va_end(ap); fputc('\n', stderr); }
#include "gl_tsd_pin.h"
static const char *B, *M;
static void *h;
static void unload(void) {
    int n = 0;
    for (; n < 10; n++) { void *x = dlopen(B, RTLD_NOLOAD); if (!x) break; dlclose(x); dlclose(x); }
    fprintf(stderr, "UNLOAD %s after %d\n", dlopen(B, RTLD_NOLOAD) ? "STILL_LOADED" : "UNLOADED", n);
}
static void *t_load_touch(void *a) {
    (void)a;
    h = dlopen(B, RTLD_NOW);
    if (!h) { fprintf(stderr, "DLOPEN_FAIL %s\n", dlerror()); exit(3); }
    ((void (*)(void))dlsym(h, "fake_touch"))();
    if (!strcmp(M, "self")) ((void (*)(void))dlsym(h, "fake_selfdelete"))();
    if (!strcmp(M, "own")) unload();         /* the thread still holds a value for the driver's key */
    return NULL;                              /* thread exit: _pthread_tsd_cleanup */
}
static pthread_key_t hk;
static void harness_dtor(void *v) { fprintf(stderr, "HARNESS_DTOR\n"); (void)v; }
static void *t_harness(void *a) { (void)a; pthread_setspecific(hk, (void *)1); return NULL; }
static void run(void *(*f)(void *)) { pthread_t t; pthread_create(&t, NULL, f, NULL); pthread_join(t, NULL); }
int main(int argc, char **argv) {
    if (argc < 4) return 2;
    B = argv[1]; M = argv[3];
    if (strcmp(argv[2], "ctl")) gg_glpin_install();
    run(t_load_touch);                       /* own: crash here in ctl; live: FAKE_DTOR via trampoline */
    if (!strcmp(M, "live")) { unload(); usleep(100000); }
    if (!strcmp(M, "self")) {                 /* driver deleted its key: a reused key number must stay intact */
        pthread_key_create(&hk, harness_dtor);
        fprintf(stderr, "HARNESS_KEY=%lu\n", (unsigned long)hk);
        unload();
        run(t_harness);
    }
    usleep(200000);
    fprintf(stderr, "SURVIVED\n");
    return 0;
}
