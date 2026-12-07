// GG-METAL-ARCHIVE-R3 — teste de activare, în procese izolate. Rulează ca utilizator, fără sudo.
// Nu leagă Metal/Foundation la pornire (altfel Metal ar exista înainte de frontiera grafică și testul ar fi fals).
// Identitatea testată (baza R7R7 sau candidatul) se încarcă cu dlopen; hook-urile HAO sunt înlocuite cu stub-uri
// de trecere (guest_open2 -> NULL, sym2 -> -1, close -> -1, class -> NULL, expand -> 0), deci tot ce rulează
// din identitate este traseul real gg_native_open -> dlopen -> gg_graphics_admit.
// Utilizare: gg_r3_actprobe --sc SCENARIU IDENTITATE   (fiecare scenariu = un proces)
//            gg_r3_actprobe --all IDENTITATE            (părintele: rulează scenariile, câte un copil)
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#include <uuid/uuid.h>

#define METAL "/System/Library/Frameworks/Metal.framework/Versions/A/Metal"
#define METAL_CUR "/System/Library/Frameworks/Metal.framework/Versions/Current/Metal"
#define NVDRV "/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver"
#define INTELDRV "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"
#define ADAPTER "/usr/lib/hao/libGGMetalABI.dylib"
#define ARCH "/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib"

typedef void *(*open_fn)(const char *, int);
static open_fn nopen;
static char ident_path[1024];
static void *ident_handle;

static void *s_open2(const char *p, int m, const void *c, char *e, size_t n) { (void)p; (void)m; (void)c; (void)e; (void)n; return NULL; }
static int s_sym2(void *h, const char *n, const void *c, void **o) { (void)h; (void)n; (void)c; (void)o; return -1; }
static int s_close(void *h) { (void)h; return -1; }
static const char *s_class(const void *c) { (void)c; return NULL; }
static int s_expand(const char *p, const void *c, char *o, size_t n) { (void)p; (void)c; (void)o; (void)n; return 0; }

static bool load_identity(void) {
    ident_handle = dlopen(ident_path, RTLD_NOW | RTLD_LOCAL);
    if (!ident_handle) { printf("ACT identitate nu se încarcă: %s\n", dlerror()); return false; }
    typedef open_fn (*hooks_fn)(void *, void *, void *, void *, void *);
    hooks_fn hk = (hooks_fn)dlsym(ident_handle, "hao_identity_bundle_hooks2");
    if (!hk) { printf("ACT hao_identity_bundle_hooks2 lipsește\n"); return false; }
    nopen = hk((void *)s_open2, (void *)s_sym2, (void *)s_close, (void *)s_class, (void *)s_expand);
    printf("ACT identitate încărcată; gg_native_open=%p\n", (void *)nopen);
    return nopen != NULL;
}
static bool image_loaded(const char *needle) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) { const char *n = _dyld_get_image_name(i); if (n && strstr(n, needle)) return true; }
    return false;
}
// Cine deține implementarea: identitatea testată / Metal / adaptor (cache) / altceva.
typedef struct { uint64_t version, loadAddressUnslid, textSegmentSize; uuid_t dylibUuid; const char *path; uint64_t textSegmentOffset; } gg_dsc_info;
static uintptr_t a_lo, a_hi;
static void cache_map(void *metal_any) {
    int (*iter)(const uuid_t, void (^)(const gg_dsc_info *)) = dlsym(RTLD_DEFAULT, "dyld_shared_cache_iterate_text");
    bool (*getu)(uuid_t) = dlsym(RTLD_DEFAULT, "_dyld_get_shared_cache_uuid");
    Dl_info mi = {0};
    if (!iter || !getu || !metal_any || !dladdr(metal_any, &mi)) return;
    uuid_t cu; if (!getu(cu)) return;
    __block uint64_t mu = 0, au = 0, as = 0;
    iter(cu, ^(const gg_dsc_info *i) {
        if (!i->path) return;
        if (!strcmp(i->path, METAL)) mu = i->loadAddressUnslid;
        if (!strcmp(i->path, ADAPTER)) { au = i->loadAddressUnslid; as = i->textSegmentSize; }
    });
    if (!mu || !au) return;
    intptr_t slide = (intptr_t)((uintptr_t)mi.dli_fbase - mu);
    a_lo = (uintptr_t)(au + slide); a_hi = a_lo + as;
}
static const char *owner_of(const void *p, char *buf, size_t n) {
    Dl_info i = {0};
    if (a_lo && (uintptr_t)p >= a_lo && (uintptr_t)p < a_hi) { snprintf(buf, n, "ADAPTOR_DIN_CACHE"); return buf; }
    if (dladdr(p, &i) && i.dli_fname) {
        const char *b = strrchr(i.dli_fname, '/'); b = b ? b + 1 : i.dli_fname;
        const char *ib = strrchr(ident_path, '/'); ib = ib ? ib + 1 : ident_path;
        if (!strcmp(b, ib)) snprintf(buf, n, "IDENTITATE(%s)", b); else snprintf(buf, n, "%s", b);
        return buf;
    }
    snprintf(buf, n, "FĂRĂ_IMAGINE"); return buf;
}
static IMP method_imp(const char *cls, const char *sel) {
    Class c = objc_lookUpClass(cls); if (!c) return NULL;
    Method m = class_getInstanceMethod(c, sel_registerName(sel)); return m ? method_getImplementation(m) : NULL;
}
static void state(const char *tag) {
    char o1[96], o2[96], o3[96], o4[96];
    IMP a = method_imp("_MTLBinaryArchive", "initWithOptions:device:url:error:"), f = method_imp("_MTLDevice", "newBinaryArchiveWithDescriptor:error:");
    IMP d1 = method_imp("MTLRenderPipelineDescriptorInternal", "_descriptorPrivate"), d2 = method_imp("MTLRenderPipelineColorAttachmentDescriptorInternal", "_descriptorPrivate");
    printf("STARE[%s] pid=%d Metal_încărcat=%d clasa__MTLBinaryArchive=%d clasa__MTLDevice=%d\n", tag, getpid(), image_loaded("Metal.framework/Versions/A/Metal"),
           !!objc_lookUpClass("_MTLBinaryArchive"), !!objc_lookUpClass("_MTLDevice"));
    printf("STARE[%s] IMP init=%s | factory=%s | descr_render=%s | descr_culoare=%s\n", tag, a ? owner_of((void *)a, o1, sizeof o1) : "-", f ? owner_of((void *)f, o2, sizeof o2) : "-",
           d1 ? owner_of((void *)d1, o3, sizeof o3) : "-", d2 ? owner_of((void *)d2, o4, sizeof o4) : "-");
}
static void *metal_any(void) {
    void *h = dlopen(METAL, RTLD_NOLOAD | RTLD_LAZY); if (!h) return NULL;
    return dlsym(h, "MTLCopyAllDevices");
}

// --------- scenarii ---------
static int sc_nongfx(void) {
    state("înainte");
    void *a = nopen("/usr/lib/libz.1.dylib", RTLD_NOW), *b = nopen("/usr/lib/libsqlite3.dylib", RTLD_NOW);
    printf("ACT deschideri non-grafice: libz=%s sqlite3=%s\n", a ? "ok" : "eșec", b ? "ok" : "eșec");
    state("după");
    return 0;
}
static int sc_noload(void) {
    state("înainte");
    void *a = nopen(METAL, RTLD_NOLOAD | RTLD_LAZY);
    printf("ACT RTLD_NOLOAD Metal (neîncărcat) -> %s\n", a ? "HANDLE (neașteptat)" : "NULL (corect)");
    state("după NOLOAD pe Metal neîncărcat");
    void *b = nopen(METAL, RTLD_NOW);
    printf("ACT dlopen Metal (cerere grafică explicită) -> %s\n", b ? "ok" : "eșec");
    cache_map(metal_any());
    state("după cererea grafică");
    void *c = nopen(METAL, RTLD_NOLOAD | RTLD_LAZY);
    printf("ACT RTLD_NOLOAD Metal (încărcat) -> %s\n", c ? "handle (corect)" : "NULL");
    state("după NOLOAD pe Metal încărcat");
    return 0;
}
static int sc_once(void) {
    state("înainte");
    void *m = nopen(METAL, RTLD_NOW);
    cache_map(metal_any());
    state("după prima cerere (Metal)");
    void *m2 = nopen(METAL_CUR, RTLD_NOW), *n = nopen(NVDRV, RTLD_NOW), *i = nopen(INTELDRV, RTLD_NOW), *m3 = nopen(METAL, RTLD_NOW);
    printf("ACT cereri ulterioare: Current=%s NVDriver=%s IntelDriver=%s Metal=%s (prima=%s)\n", m2 ? "ok" : "eșec", n ? "ok" : "eșec", i ? "ok" : "eșec", m3 ? "ok" : "eșec", m ? "ok" : "eșec");
    state("după cererile ulterioare");
    return 0;
}
static pthread_t th[8];
// macOS nu are pthread_barrier: ușă simplă cu contor
static volatile int go; static volatile int arrived;
static void *th_fn(void *x) {
    (void)x; __sync_fetch_and_add(&arrived, 1); while (!go) { }
    nopen(METAL, RTLD_NOW); return NULL;
}
static int sc_threads(void) {
    state("înainte");
    for (int k = 0; k < 8; k++) pthread_create(&th[k], NULL, th_fn, NULL);
    while (arrived < 8) usleep(1000);
    go = 1;
    for (int k = 0; k < 8; k++) pthread_join(th[k], NULL);
    cache_map(metal_any());
    state("după 8 fire concurente");
    return 0;
}
static int sc_fork(void) {
    nopen(METAL, RTLD_NOW); cache_map(metal_any());
    state("părinte, după admitere");
    pid_t p = fork();
    if (p == 0) { void *h = nopen(METAL, RTLD_NOW); printf("ACT copil fork pid=%d: dlopen Metal %s\n", getpid(), h ? "ok" : "eșec"); fflush(stdout); _exit(h ? 0 : 1); }
    int st = 0; waitpid(p, &st, 0);
    printf("ACT copil fork ieșire=%d\n", WIFEXITED(st) ? WEXITSTATUS(st) : -1);
    state("părinte, după fork");
    return 0;
}

static const struct { const char *name; int (*fn)(void); } SC[] = {
    {"nongfx", sc_nongfx}, {"noload", sc_noload}, {"once", sc_once}, {"threads", sc_threads}, {"fork", sc_fork}, {NULL, NULL}};
static int run_sc(const char *name) {
    setvbuf(stdout, NULL, _IONBF, 0);
    for (int k = 0; SC[k].name; k++) if (!strcmp(SC[k].name, name)) {
        if (!load_identity()) return 5;
        return SC[k].fn();
    }
    printf("ACT scenariu necunoscut %s\n", name); return 2;
}
static void on_abort(int s) { static const char m[] = "ACT_CHILD_SIGNAL (prins; fără raport de crash)\n"; write(1, m, sizeof m - 1); _exit(128 + s); }
int main(int argc, char **argv) {
    signal(SIGABRT, on_abort); signal(SIGSEGV, on_abort); signal(SIGBUS, on_abort);
    if (argc >= 4 && !strcmp(argv[1], "--sc")) { snprintf(ident_path, sizeof ident_path, "%s", argv[3]); return run_sc(argv[2]); }
    if (argc >= 3 && !strcmp(argv[1], "--all")) {
        char self[4096]; uint32_t sz = sizeof self; if (_NSGetExecutablePath(self, &sz)) return 2;
        for (int k = 0; SC[k].name; k++) {
            printf("[scenariu %s | %s]\n", SC[k].name, strrchr(argv[2], '/') ? strrchr(argv[2], '/') + 1 : argv[2]); fflush(stdout);
            pid_t p = fork();
            if (p == 0) { execl(self, self, "--sc", SC[k].name, argv[2], (char *)NULL); _exit(127); }
            int st = 0; waitpid(p, &st, 0);
            printf("  => ieșire %d\n", WIFEXITED(st) ? WEXITSTATUS(st) : -WTERMSIG(st)); fflush(stdout);
        }
        return 0;
    }
    fprintf(stderr, "utilizare: --sc SCENARIU IDENTITATE | --all IDENTITATE\n"); return 2;
}
