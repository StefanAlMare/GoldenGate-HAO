// GG-METAL-KEPLER-R1 — activation probe, one process per arm. Runs as the user, no sudo, writes nothing
// outside its private /private/tmp directory.
// It does not link Metal, Foundation or AppKit, so Metal does not exist before the graphics boundary.
// The identity under test (installed-equivalent g2, or the K1 candidate) is opened with dlopen and given
// pass-through HAO hooks (same stubs as gg_r3_actprobe.c of R3), so what runs from the identity is the real
// path gg_native_open -> dlopen(Metal) -> gg_graphics_admit (converter, archive guard, Kepler activation).
// Only then is the catalog library (SwiftUI symbols, numeric oracle, archive regression) opened.
// Usage: gg_k1_probe ARM IDENTITY CATALOG ORACLE
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define METAL "/System/Library/Frameworks/Metal.framework/Versions/A/Metal"
#define INTEL_DRIVER "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"

typedef void *(*open_fn)(const char *, int);
static void *s_open2(const char *p, int m, const void *c, char *e, size_t n) { (void)p; (void)m; (void)c; (void)e; (void)n; return NULL; }
static int s_sym2(void *h, const char *n, const void *c, void **o) { (void)h; (void)n; (void)c; (void)o; return -1; }
static int s_close(void *h) { (void)h; return -1; }
static const char *s_class(const void *c) { (void)c; return NULL; }
static int s_expand(const char *p, const void *c, char *o, size_t n) { (void)p; (void)c; (void)o; (void)n; return 0; }

static int mapped(const char *base) {
    int hits = 0;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *n = _dyld_get_image_name(i), *b = n ? strrchr(n, '/') : NULL;
        if (b && !strcmp(b + 1, base)) hits++;
    }
    return hits;
}
static void images(const char *when) {
    printf("GG_K1_IMAGES when=%s metal=%d kepler=%d lowerer=%d foundation=%d nvdriver=%d\n", when, mapped("Metal"),
           mapped("libGGKeplerFramebuffer.dylib"), mapped("libmetal-framebuffer.dylib"), mapped("Foundation"),
           mapped("GeForceMTLDriver"));
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc != 5) { printf("GG_K1_INCOMPLETE reason=usage\n"); return 2; }
    const char *arm = argv[1], *ident = argv[2], *catalog = argv[3], *oracle = argv[4];
    printf("GG_K1_ARM start=%s pid=%d disable_env=%d\n", arm, getpid(), getenv("GG_KEPLER_DISABLE") != NULL);
    // K1b: GG_K1_PRELOAD_INTEL=1 reproduces the order seen after a restart (Diagnostic-Repornire 03:19): the
    // Intel driver, and with it the MTLIGAccelDevice class, is already in the process at the graphics boundary.
    int preload = getenv("GG_K1_PRELOAD_INTEL") != NULL;
    if (preload) {
        void *ih0 = dlopen(INTEL_DRIVER, RTLD_NOW | RTLD_GLOBAL);
        void *(*lookup)(const char *) = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "objc_lookUpClass");
        printf("GG_K1_PRELOAD_INTEL driver=%d class=%d\n", ih0 != NULL, lookup ? lookup("MTLIGAccelDevice") != NULL : -1);
    }
    images("before_identity");
    if (!preload && mapped("Metal") != 0) { printf("GG_K1_INCOMPLETE reason=metal_before_boundary\n"); return 3; }
    void *ih = dlopen(ident, RTLD_NOW | RTLD_LOCAL);
    if (!ih) { printf("GG_K1_INCOMPLETE reason=identity_open %s\n", dlerror()); return 4; }
    typedef open_fn (*hooks_fn)(void *, void *, void *, void *, void *);
    hooks_fn hk = (hooks_fn)dlsym(ih, "hao_identity_bundle_hooks2");
    open_fn nopen = hk ? hk((void *)s_open2, (void *)s_sym2, (void *)s_close, (void *)s_class, (void *)s_expand) : NULL;
    if (!nopen) { printf("GG_K1_INCOMPLETE reason=identity_hooks\n"); return 5; }
    printf("GG_K1_IDENTITY path=%s\n", ident);
    void *m = nopen(METAL, RTLD_NOW | RTLD_GLOBAL);
    printf("GG_K1_BOUNDARY metal_open=%d\n", m != NULL);
    images("after_boundary");
    // Kepler state, read from the library the identity opened (NOLOAD: never opens it here).
    char kdir[1024], kpath[1100];
    snprintf(kdir, sizeof kdir, "%s", ident);
    char *sl = strrchr(kdir, '/'); if (sl) *sl = 0;
    snprintf(kpath, sizeof kpath, "%s/libGGKeplerFramebuffer.dylib", kdir);
    void *kh = dlopen(kpath, RTLD_NOLOAD | RTLD_LAZY);
    int (*kstate)(void) = kh ? (int (*)(void))dlsym(kh, "gg_hao_kepler_state") : NULL;
    unsigned (*kpipes)(void) = kh ? (unsigned (*)(void))dlsym(kh, "gg_hao_kepler_pipelines") : NULL;
    unsigned (*kbinds)(void) = kh ? (unsigned (*)(void))dlsym(kh, "gg_hao_kepler_bindings") : NULL;
    int (*kready)(void) = kh ? (int (*)(void))dlsym(kh, "gg_hao_kepler_ready") : NULL;
    printf("GG_K1_KEPLER_AFTER_BOUNDARY loaded=%d state=%d ready=%d\n", kh != NULL, kstate ? kstate() : 0, kready ? kready() : 0);
    void *ch = dlopen(catalog, RTLD_NOW | RTLD_LOCAL);
    if (!ch) { printf("GG_K1_INCOMPLETE reason=catalog_open %s\n", dlerror()); return 6; }
    int (*run)(const char *) = (int (*)(const char *))dlsym(ch, "gg_k1_catalog_run");
    if (!run) { printf("GG_K1_INCOMPLETE reason=catalog_symbol\n"); return 7; }
    int rc = run(oracle);
    images("end");
    printf("GG_K1_KEPLER_END loaded=%d state=%d ready=%d pipelines=%u bindings=%u\n", kh != NULL, kstate ? kstate() : 0,
           kready ? kready() : 0, kpipes ? kpipes() : 0, kbinds ? kbinds() : 0);
    printf("GG_K1_ARM end=%s catalog_rc=%d\n", arm, rc);
    fflush(stdout);
    _exit(rc == 0 ? 0 : 10 + rc);
}
