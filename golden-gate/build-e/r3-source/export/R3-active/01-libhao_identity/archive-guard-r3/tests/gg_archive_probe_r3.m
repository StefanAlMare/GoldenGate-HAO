// GG-METAL-ARCHIVE-R3 — probă izolată pentru garda Binary Archive activată din identitate.
// Rulează ca utilizator, fără sudo, doar în procese copil (SIGABRT/SIGSEGV prinse; fără rapoarte de crash).
// Moduri copil: --arch MOD IDENT DEV CALE TRASEU OPT | --obsopts | --rbdump | --conv MOD IDENT
//   MOD: bare (Metal fără nicio activare) | base (identitatea R7R7 curentă) | g0 (candidat, poarta R2.1) | g2 (candidat de producție, poarta „nevid”)
//   IDENT: calea identității pentru base/g0/g2. Activarea = exact traseul real: gg_native_open(Metal) -> dlopen -> gg_graphics_admit.
// Părinte (fără argumente): GG_R3_DIR=<dir cu ident-*.dylib> ./probe <dir>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <signal.h>
#include <spawn.h>
#include <poll.h>
#include <sys/wait.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <dirent.h>
#include <unistd.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <time.h>
#include <uuid/uuid.h>
#include <stdatomic.h>
#include <execinfo.h>

extern char **environ;
#define RBRES "/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/"
#define METAL "/System/Library/Frameworks/Metal.framework/Versions/A/Metal"
static char self_path[4096], test_dir[1024];

static void on_abort(int s) { (void)s; static const char m[] = "\nGG_CHILD_SIGABRT (prins; fără raport de crash)\n"; write(2, m, sizeof m - 1); _exit(134); }
static void on_fault(int s) {
    static const char m[] = "\nGG_CHILD_FAULT (SIGSEGV/SIGBUS prins) backtrace:\n"; write(2, m, sizeof m - 1);
    void *f[30]; int n = backtrace(f, 30); backtrace_symbols_fd(f, n, 2); (void)s; _exit(139);
}
static void handlers(void) { signal(SIGABRT, on_abort); signal(SIGILL, on_abort); signal(SIGTRAP, on_abort); signal(SIGSEGV, on_fault); signal(SIGBUS, on_fault); }
static void uuid_hex(const void *base, char out[33]) {
    strcpy(out, "?");
    const struct mach_header_64 *h = base;
    if (!h || h->magic != MH_MAGIC_64) return;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds && i < 4096; i++) {
        const struct load_command *lc = (const void *)p;
        if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid; for (int k = 0; k < 16; k++) sprintf(out + 2 * k, "%02x", u[k]); return; }
        p += lc->cmdsize;
    }
}

// ---------- activarea prin identitate (traseul real, hook-uri HAO = stub-uri de trecere) ----------
typedef void *(*open_fn)(const char *, int);
static void *s_open2(const char *p, int m, const void *c, char *e, size_t n) { (void)p; (void)m; (void)c; (void)e; (void)n; return NULL; }
static int s_sym2(void *h, const char *n, const void *c, void **o) { (void)h; (void)n; (void)c; (void)o; return -1; }
static int s_close(void *h) { (void)h; return -1; }
static const char *s_class(const void *c) { (void)c; return NULL; }
static int s_expand(const char *p, const void *c, char *o, size_t n) { (void)p; (void)c; (void)o; (void)n; return 0; }
static bool activate(const char *mode, const char *ident) {
    if (!strcmp(mode, "bare")) return true;
    void *h = dlopen(ident, RTLD_NOW | RTLD_LOCAL);
    if (!h) { printf("CHILD identitate nu se încarcă: %s\n", dlerror()); return false; }
    typedef open_fn (*hooks_fn)(void *, void *, void *, void *, void *);
    hooks_fn hk = (hooks_fn)dlsym(h, "hao_identity_bundle_hooks2");
    if (!hk) { printf("CHILD hooks2 lipsește\n"); return false; }
    open_fn nopen = hk((void *)s_open2, (void *)s_sym2, (void *)s_close, (void *)s_class, (void *)s_expand);
    if (!nopen) return false;
    void *m = nopen(METAL, RTLD_NOW);
    printf("CHILD activare %s: gg_native_open(Metal)=%s\n", mode, m ? "ok" : "eșec");
    return m != NULL;
}

// ---------- hartă cache + proprietar IMP (pentru convertor) ----------
typedef struct { uint64_t version, loadAddressUnslid, textSegmentSize; uuid_t dylibUuid; const char *path; uint64_t textSegmentOffset; } gg_dsc_info;
static uintptr_t a_lo, a_hi;
static void cache_map(void) {
    int (*iter)(const uuid_t, void (^)(const gg_dsc_info *)) = dlsym(RTLD_DEFAULT, "dyld_shared_cache_iterate_text");
    bool (*getu)(uuid_t) = dlsym(RTLD_DEFAULT, "_dyld_get_shared_cache_uuid");
    Dl_info mi = {0}; dladdr((const void *)&MTLCopyAllDevices, &mi);
    if (!iter || !getu || !mi.dli_fbase) return;
    uuid_t cu; if (!getu(cu)) return;
    __block uint64_t mu = 0, au = 0, as = 0;
    iter(cu, ^(const gg_dsc_info *i) {
        if (!i->path) return;
        if (!strcmp(i->path, METAL)) mu = i->loadAddressUnslid;
        if (!strcmp(i->path, "/usr/lib/hao/libGGMetalABI.dylib")) { au = i->loadAddressUnslid; as = i->textSegmentSize; }
    });
    if (!mu || !au) return;
    intptr_t slide = (intptr_t)((uintptr_t)mi.dli_fbase - mu); a_lo = (uintptr_t)(au + slide); a_hi = a_lo + as;
}
static const char *owner_s(const void *p, char *b, size_t n) {
    Dl_info i = {0};
    if (a_lo && (uintptr_t)p >= a_lo && (uintptr_t)p < a_hi) { snprintf(b, n, "ADAPTOR_DIN_CACHE+0x%lx", (unsigned long)((uintptr_t)p - a_lo)); return b; }
    if (dladdr(p, &i) && i.dli_fname) { const char *s = strrchr(i.dli_fname, '/'); snprintf(b, n, "%s", s ? s + 1 : i.dli_fname); return b; }
    snprintf(b, n, "FĂRĂ_IMAGINE"); return b;
}
static void print_imp(const char *cls, const char *sel) {
    Class c = objc_lookUpClass(cls); Method m = c ? class_getInstanceMethod(c, sel_registerName(sel)) : NULL; char b[160];
    if (!m) { printf("CONV %s %s: absentă\n", cls, sel); return; }
    printf("CONV -[%s %s] -> %s\n", cls, sel, owner_s((const void *)method_getImplementation(m), b, sizeof b));
}
static int child_conv(const char *mode, const char *ident) {
    handlers(); setvbuf(stdout, NULL, _IONBF, 0);
    cache_map();
    if (!activate(mode, ident)) return 5;
    NSArray *all = MTLCopyAllDevices(); printf("CONV %lu dispozitive\n", (unsigned long)all.count);
    print_imp("MTLRenderPipelineDescriptorInternal", "_descriptorPrivate");
    print_imp("MTLRenderPipelineColorAttachmentDescriptorInternal", "_descriptorPrivate");
    print_imp("_MTLBinaryArchive", "initWithOptions:device:url:error:");
    print_imp("_MTLDevice", "newBinaryArchiveWithDescriptor:error:");
    void *h = dlopen("/usr/lib/hao/libGGMetalABI.dylib", RTLD_LAZY | RTLD_LOCAL);
    int (*st)(void) = h ? (int (*)(void))dlsym(h, "gg_metal_abi_status") : NULL;
    printf("CONV gg_metal_abi_status()=%d\n", st ? st() : -1);
    return 0;
}

// ---------- Binary Archive ----------
static NSString *oneline(NSString *s) { return [[s stringByReplacingOccurrencesOfString:@"\n" withString:@" "] stringByReplacingOccurrencesOfString:@"\r" withString:@" "]; }
static int child_arch(const char *mode, const char *ident, int idx, const char *path, const char *how, long opt) {
    handlers(); setvbuf(stdout, NULL, _IONBF, 0);
    if (!activate(mode, ident)) return 5;
    NSArray *all = MTLCopyAllDevices();
    id<MTLDevice> d = nil; if (idx >= 0 && (NSUInteger)idx < all.count) d = [all objectAtIndexedSubscript:(NSUInteger)idx];
    if (!d) { printf("CHILD fără dispozitiv\n"); return 3; }
    printf("CHILD DISPOZITIV %s\n", [[d name] UTF8String]);
    int rc = 1;
    @autoreleasepool {
        NSURL *url = strcmp(path, "-") ? [NSURL fileURLWithPath:[NSString stringWithUTF8String:path]] : nil;
        NSError *err = nil; id ar = nil;
        if (!strcmp(how, "factory")) {
            MTLBinaryArchiveDescriptor *desc = [MTLBinaryArchiveDescriptor new]; desc.url = url;
            ar = [d newBinaryArchiveWithDescriptor:desc error:&err];
        } else {
            Class A = objc_lookUpClass("_MTLBinaryArchive"); SEL s = sel_registerName("initWithOptions:device:url:error:");
            Method m = A ? class_getInstanceMethod(A, s) : NULL;
            if (!m || strcmp(method_getTypeEncoding(m), "@48@0:8Q16@24@32^@40")) { printf("CHILD semnătură init neașteptată\n"); return 4; }
            id o = ((id (*)(id, SEL))objc_msgSend)((id)A, sel_registerName("alloc"));
            ar = ((id (*)(id, SEL, unsigned long long, id, id, NSError **))objc_msgSend)(o, s, (unsigned long long)opt, d, url, &err);
        }
        printf("CHILD REZULTAT arhivă=%s domeniu=%s cod=%ld eroare=%s\n", ar ? "obiect" : "nil", err ? [[err domain] UTF8String] : "-", err ? (long)err.code : 0L,
               err ? [oneline([err localizedDescription]) UTF8String] : "-");
        rc = ar ? 0 : 1;
        if (ar) [ar release];
    }
    printf("CHILD DUPĂ_ELIBERARE ok (pool golit, obiecte eliberate)\n");
    return rc;
}

// ---------- observator: opțiunile reale ale fabricii publice (și apelantul) ----------
static IMP obs_init_orig; static _Atomic int obs_calls;
static id obs_init(id self, SEL cmd, unsigned long long opt, id dev, id url, NSError **err) {
    int n = atomic_fetch_add(&obs_calls, 1);
    Dl_info ci = {0}; const void *ra = __builtin_return_address(0);
    const char *caller = (dladdr(ra, &ci) && ci.dli_fname) ? (strrchr(ci.dli_fname, '/') ? strrchr(ci.dli_fname, '/') + 1 : ci.dli_fname) : "?";
    printf("OBS init #%d apelant=%s opțiuni=0x%llx dispozitiv=%s url=%s\n", n + 1, caller, opt, dev ? object_getClassName(dev) : "nil", url ? [[url description] UTF8String] : "nil");
    NSError *local = nil; NSError **e = err ? err : &local;
    return ((id (*)(id, SEL, unsigned long long, id, id, NSError **))obs_init_orig)(self, cmd, opt, dev, url, e);
}
static int child_obsopts(int idx, const char *path) {
    handlers(); setvbuf(stdout, NULL, _IONBF, 0);
    Class A = objc_lookUpClass("_MTLBinaryArchive"); Method m = A ? class_getInstanceMethod(A, sel_registerName("initWithOptions:device:url:error:")) : NULL;
    if (!m) { printf("OBS init absent\n"); return 4; }
    NSArray *all = MTLCopyAllDevices(); id<MTLDevice> d = (NSUInteger)idx < all.count ? [all objectAtIndexedSubscript:(NSUInteger)idx] : nil;
    if (!d) return 3;
    obs_init_orig = method_setImplementation(m, (IMP)obs_init);
    NSURL *url = strcmp(path, "-") ? [NSURL fileURLWithPath:[NSString stringWithUTF8String:path]] : nil;
    MTLBinaryArchiveDescriptor *desc = [MTLBinaryArchiveDescriptor new]; desc.url = url; NSError *err = nil;
    printf("OBS fabrică publică pe %s, url=%s\n", [[d name] UTF8String], path);
    id ar = [d newBinaryArchiveWithDescriptor:desc error:&err];
    printf("OBS fabrică a revenit: %s\n", ar ? "obiect" : "nil");
    return 0;
}

// ---------- octeții după apelul RenderBox ----------
static int child_rbdump(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    void *h = dlopen("/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/RenderBox", RTLD_LAZY);
    if (!h) { printf("RB nu se încarcă\n"); return 1; }
    Class c = objc_lookUpClass("RBDrawable"); Dl_info i = {0};
    void *any = dlsym(h, "RBDrawableStatisticsDefaultFrameInterval"); if (!any && c) any = (void *)c;
    if (!any || !dladdr(any, &i)) { printf("RB bază necunoscută\n"); return 1; }
    char u[33]; uuid_hex(i.dli_fbase, u); printf("RB %s uuid=%s\n", i.dli_fname, u);
    if (strcmp(u, "4a060bfa519d337fbc4aa5ac355b19af")) { printf("RB UUID diferit; nu folosesc offsetul\n"); return 1; }
    const uint8_t *r = (const uint8_t *)i.dli_fbase + 0x6f275;
    printf("RB octeți DUPĂ apelul de la +0x6f275 (160):");
    for (int k = 0; k < 160; k++) printf("%s%02x", k % 16 ? " " : "\n  ", r[k]);
    printf("\n"); return 0;
}

// ---------- părinte ----------
typedef struct { char dev[4], file[40], how[10], mode[8], res[320]; } rec_t;
static rec_t recs[4096]; static int nrec;
static char last_res[320], last_dev[96]; static long last_obs = -1;
static void capture(const char *line) {
    const char *k = strstr(line, "CHILD REZULTAT ");
    if (k) snprintf(last_res, sizeof last_res, "%s", k + strlen("CHILD REZULTAT "));
    const char *o = strstr(line, "OBS init #1 "); const char *ov = o ? strstr(o, "opțiuni=0x") : NULL;
    if (ov) last_obs = strtol(ov + strlen("opțiuni=0x"), NULL, 16);
    const char *d = strstr(line, "CHILD DISPOZITIV "); if (d) snprintf(last_dev, sizeof last_dev, "%s", d + strlen("CHILD DISPOZITIV "));
}
static int run_child(char *const argv[], int timeout_s, bool verbose, char *outstate, size_t on) {
    last_res[0] = 0; last_dev[0] = 0; last_obs = -1;
    int fd[2]; if (pipe(fd)) return -1;
    posix_spawn_file_actions_t fa; posix_spawn_file_actions_init(&fa);
    posix_spawn_file_actions_adddup2(&fa, fd[1], 1); posix_spawn_file_actions_adddup2(&fa, fd[1], 2); posix_spawn_file_actions_addclose(&fa, fd[0]);
    pid_t pid; int rc = posix_spawn(&pid, self_path, &fa, NULL, argv, environ);
    posix_spawn_file_actions_destroy(&fa); close(fd[1]);
    if (rc) { close(fd[0]); printf("  spawn eșuat %d\n", rc); return -1; }
    char buf[8192]; size_t used = 0; time_t end = time(NULL) + timeout_s; int killed = 0;
    for (;;) {
        struct pollfd p = {fd[0], POLLIN, 0}; int left = (int)(end - time(NULL));
        if (left <= 0) { kill(pid, SIGKILL); killed = 1; break; }
        if (poll(&p, 1, left * 1000) <= 0) continue;
        ssize_t n = read(fd[0], buf + used, sizeof buf - 1 - used); if (n <= 0) break;
        used += (size_t)n; buf[used] = 0;
        char *s = buf, *nl;
        while ((nl = strchr(s, '\n'))) { *nl = 0; if (*s) { if (verbose) printf("  | %s\n", s); capture(s); } s = nl + 1; }
        used = strlen(s); memmove(buf, s, used + 1);
        if (used >= sizeof buf - 1) { used = 0; }
    }
    if (used) { if (verbose) printf("  | %s\n", buf); capture(buf); }
    close(fd[0]); int st = 0; waitpid(pid, &st, 0);
    int code = killed ? 1000 : WIFEXITED(st) ? WEXITSTATUS(st) : 2000 + WTERMSIG(st);
    if (outstate) snprintf(outstate, on, "%s", killed ? "TIMEOUT" : WIFEXITED(st) ? (WEXITSTATUS(st) == 134 ? "ABORT" : WEXITSTATUS(st) == 139 ? "SEGV" : "") : "SEMNAL");
    if (verbose) printf("  => ieșire %d\n", code);
    return code;
}
static void write_file(const char *p, const void *d, size_t n) { int f = open(p, O_WRONLY | O_CREAT | O_TRUNC, 0600); if (f >= 0) { if (n) (void)!write(f, d, n); close(f); } }
static size_t read_prefix(const char *p, uint8_t *b, size_t cap) { int f = open(p, O_RDONLY); if (f < 0) return 0; ssize_t n = read(f, b, cap); close(f); return n < 0 ? 0 : (size_t)n; }
static void hexline(const char *label, const char *p) {
    uint8_t b[32]; size_t n = read_prefix(p, b, 32); struct stat st; long sz = stat(p, &st) == 0 ? (long)st.st_size : -1;
    printf("  %-14s %8ld B  primii %zu octeți:", label, sz, n); for (size_t k = 0; k < n; k++) printf(" %02x", b[k]); printf("  |");
    for (size_t k = 0; k < n; k++) printf("%c", b[k] >= 32 && b[k] < 127 ? b[k] : '.'); printf("|\n");
}
#define MAXF 48
static struct { char name[40], path[1100]; } F[MAXF]; static int nf;
static void addf(const char *n, const char *p) { if (nf < MAXF) { snprintf(F[nf].name, sizeof F[nf].name, "%s", n); snprintf(F[nf].path, sizeof F[nf].path, "%s", p); nf++; } }
static void discover(const char *dir, int depth) {
    if (depth > 4) return;
    DIR *d = opendir(dir); if (!d) return; struct dirent *e;
    while ((e = readdir(d))) {
        if (e->d_name[0] == '.') continue;
        char p[1100]; snprintf(p, sizeof p, "%s/%s", dir, e->d_name);
        if (e->d_type == DT_DIR) { discover(p, depth + 1); continue; }
        const char *x = strrchr(e->d_name, '.');
        if (x && (!strcmp(x, ".metallib") || !strcmp(x, ".metalar") || !strcmp(x, ".metallibsym") || !strcmp(x, ".archive"))) {
            struct stat st; if (stat(p, &st) == 0 && st.st_size > 0) { char n[40]; snprintf(n, sizeof n, "desc%d", nf); printf("  DESCOPERIT %s %lld B\n", p, (long long)st.st_size); addf(n, p); }
        }
    }
    closedir(d);
}
static const char *shortres(const char *state, const char *res, char *b, size_t n) {
    if (state[0]) { snprintf(b, n, "%s", state); return b; }
    if (!res[0]) { snprintf(b, n, "FĂRĂ_REZULTAT"); return b; }
    snprintf(b, n, "%s", res); return b;
}
int main(int argc, char **argv) {
    @autoreleasepool {
        const char *td = getenv("GG_R3_DIR"); if (td) snprintf(test_dir, sizeof test_dir, "%s", td);
        if (argc >= 4 && !strcmp(argv[1], "--conv")) return child_conv(argv[2], argv[3]);
        if (argc >= 4 && !strcmp(argv[1], "--obsopts")) return child_obsopts(atoi(argv[2]), argv[3]);
        if (argc >= 2 && !strcmp(argv[1], "--rbdump")) return child_rbdump();
        if (argc >= 8 && !strcmp(argv[1], "--arch")) return child_arch(argv[2], argv[3], atoi(argv[4]), argv[5], argv[6], atol(argv[7]));
        uint32_t sz = sizeof self_path; if (_NSGetExecutablePath(self_path, &sz)) return 2;
        if (argc >= 2) { snprintf(test_dir, sizeof test_dir, "%s", argv[1]); setenv("GG_R3_DIR", test_dir, 1); }
        setvbuf(stdout, NULL, _IOLBF, 0);
        printf("=== GG-METAL-ARCHIVE-R3 probă v1 pid=%d uid=%d dir=%s ===\n", getpid(), getuid(), test_dir);
        char idb[1200], id0[1200], id2[1200];
        snprintf(idb, sizeof idb, "%s/ident-base.dylib", test_dir); snprintf(id0, sizeof id0, "%s/ident-g0.dylib", test_dir); snprintf(id2, sizeof id2, "%s/ident-g2.dylib", test_dir);

        printf("\n=== A. ARHIVELE REALE RenderBox / IconRendering (identificare) ===\n");
        hexline("archive", RBRES "archive.metallib"); hexline("default", RBRES "default.metallib");
        char fdir[1200]; snprintf(fdir, sizeof fdir, "%s/f", test_dir); mkdir(fdir, 0700);
        // fișiere sintetice la granița incompatibilității
        uint8_t big[8192]; size_t bn = read_prefix(RBRES "archive.metallib", big, sizeof big);
        char p[1300];
        addf("url-nil", "-"); addf("lipsa", "/private/tmp/gg-mar3-inexistent.metallib");
        snprintf(p, sizeof p, "%s/gol", fdir); write_file(p, "", 0); addf("gol", p);
        snprintf(p, sizeof p, "%s/b1", fdir); write_file(p, "M", 1); addf("b1", p);
        snprintf(p, sizeof p, "%s/b2", fdir); write_file(p, "MT", 2); addf("b2", p);
        snprintf(p, sizeof p, "%s/b3", fdir); write_file(p, "MTL", 3); addf("b3", p);
        snprintf(p, sizeof p, "%s/text", fdir); write_file(p, "salut, nu sunt o arhiva\n", 24); addf("text", p);
        uint8_t z[64] = {0}; snprintf(p, sizeof p, "%s/zero64", fdir); write_file(p, z, 64); addf("zero64", p);
        uint8_t rnd[4096]; uint32_t x = 12345; for (int k = 0; k < 4096; k++) { x = x * 1103515245u + 12345u; rnd[k] = (uint8_t)(x >> 16); }
        snprintf(p, sizeof p, "%s/rand4k", fdir); write_file(p, rnd, 4096); addf("rand4k", p);
        uint8_t mj[256]; memcpy(mj, "MTLB", 4); memcpy(mj + 4, rnd, 252);
        snprintf(p, sizeof p, "%s/mtlb-junk", fdir); write_file(p, mj, 256); addf("mtlb-junk", p);
        uint8_t mz[16]; memset(mz, 0, 16); memcpy(mz, "MTLB", 4);
        snprintf(p, sizeof p, "%s/mtlb-zero16", fdir); write_file(p, mz, 16); addf("mtlb-zero16", p);
        if (bn >= 4096) {
            int cuts[] = {4, 8, 16, 32, 64, 256, 4096};
            for (int k = 0; k < 7; k++) { char n[40]; snprintf(n, sizeof n, "trunc%d", cuts[k]); snprintf(p, sizeof p, "%s/%s", fdir, n); write_file(p, big, (size_t)cuts[k]); addf(n, p); }
            uint8_t bm[8192]; memcpy(bm, big, bn); bm[0] ^= 0xff; snprintf(p, sizeof p, "%s/magic-stricat", fdir); write_file(p, bm, bn); addf("magic-stricat", p);
        }
        snprintf(p, sizeof p, "%s/director", fdir); mkdir(p, 0700); addf("director", p);
        snprintf(p, sizeof p, "%s/legatura", fdir); unlink(p); symlink(RBRES "archive.metallib", p); addf("legatura", p);
        snprintf(p, sizeof p, "%s/fara-drept", fdir); write_file(p, big, bn); chmod(p, 0); addf("fara-drept", p);
        addf("archive-RB", RBRES "archive.metallib"); addf("default-RB", RBRES "default.metallib");
        printf("  fișiere descoperite în RenderBox / IconRendering / IconServices (extensii metallib/metalar/archive):\n");
        discover("/System/Library/PrivateFrameworks/RenderBox.framework", 0);
        discover("/System/Library/PrivateFrameworks/IconRendering.framework", 0);
        discover("/System/Library/PrivateFrameworks/IconServices.framework", 0);
        // elimină duplicatele față de archive-RB/default-RB
        for (int a = 0; a < nf; a++) for (int b = a + 1; b < nf; b++) if (F[a].path[0] == '/' && !strcmp(F[a].path, F[b].path)) { F[b].path[0] = 0; }
        for (int a = 0; a < nf; a++) if (!F[a].path[0]) { for (int b = a; b < nf - 1; b++) F[b] = F[b + 1]; nf--; a--; }
        for (int a = 0; a < nf; a++) if (!strncmp(F[a].name, "desc", 4)) { char l[40]; snprintf(l, sizeof l, "%s", F[a].name); hexline(l, F[a].path); }

        printf("\n=== B. OPȚIUNILE REALE: fabrica publică -> inițializatorul privat (fără gardă; observator în copil) ===\n");
        long opt_arc = -1;
        for (int dv = 0; dv < 2; dv++) { char ds[4]; snprintf(ds, sizeof ds, "%d", dv);
            char *a1[] = {self_path, "--obsopts", ds, "-", NULL}; printf("[dev %d | URL nil]\n", dv); run_child(a1, 30, true, NULL, 0);
            char *a2[] = {self_path, "--obsopts", ds, RBRES "archive.metallib", NULL}; printf("[dev %d | archive.metallib]\n", dv); run_child(a2, 30, true, NULL, 0);
            if (last_obs >= 0 && opt_arc < 0) opt_arc = last_obs; }
        printf("OPȚIUNI folosite pe ruta directă: %ld (sursa: %s)\n", opt_arc >= 0 ? opt_arc : 1L, opt_arc >= 0 ? "observate la fabrica publică cu archive.metallib" : "valoare de rezervă");

        printf("\n=== C. MATRICE Binary Archive: bare | base | g0 (poarta R2.1) | g2 (poarta „nevid”) ===\n");
        const char *modes[] = {"bare", "base", "g0", "g2"}; const char *idents[] = {"-", idb, id0, id2};
        const char *hows[] = {"factory", "direct"};
        for (int dv = 0; dv < 2; dv++) for (int f = 0; f < nf; f++) for (int h = 0; h < 2; h++) for (int m = 0; m < 4; m++) {
            if (m == 0 && h == 0) continue;  // bare doar pe ruta directă (referință)
            char ds[4], ob[16]; snprintf(ds, sizeof ds, "%d", dv); snprintf(ob, sizeof ob, "%ld", opt_arc >= 0 ? opt_arc : 1L);
            char *a[] = {self_path, "--arch", (char *)modes[m], (char *)idents[m], ds, F[f].path, (char *)hows[h], ob, NULL};
            char state[16] = ""; run_child(a, 25, false, state, sizeof state);
            if (nrec < 4096) { rec_t *r = &recs[nrec++]; snprintf(r->dev, sizeof r->dev, "%s", ds); snprintf(r->file, sizeof r->file, "%s", F[f].name);
                snprintf(r->how, sizeof r->how, "%s", hows[h]); snprintf(r->mode, sizeof r->mode, "%s", modes[m]); char b[320]; shortres(state, last_res, b, sizeof b); snprintf(r->res, sizeof r->res, "%s", b); }
            printf("[dev %d | %-13s | %-7s | %-4s] %s\n", dv, F[f].name, hows[h], modes[m], recs[nrec - 1].res);
        }

        printf("\n=== D. DELIMITAREA: base (sistemul actual) față de g0 și g2, pe fiecare intrare ===\n");
        int g0_abort = 0, g2_abort = 0, g0_changed = 0, g2_changed = 0, base_abort = 0, g0_prev = 0, g2_prev = 0, total = 0;
        for (int dv = 0; dv < 2; dv++) for (int f = 0; f < nf; f++) for (int h = 0; h < 2; h++) {
            const char *rb = NULL, *r0 = NULL, *r2 = NULL; char ds[4]; snprintf(ds, sizeof ds, "%d", dv);
            for (int i = 0; i < nrec; i++) if (!strcmp(recs[i].dev, ds) && !strcmp(recs[i].file, F[f].name) && !strcmp(recs[i].how, hows[h])) {
                if (!strcmp(recs[i].mode, "base")) rb = recs[i].res; else if (!strcmp(recs[i].mode, "g0")) r0 = recs[i].res; else if (!strcmp(recs[i].mode, "g2")) r2 = recs[i].res; }
            if (!rb || !r0 || !r2) continue; total++;
            bool ab = !strcmp(rb, "ABORT") || !strcmp(rb, "SEGV") || !strcmp(rb, "TIMEOUT"); if (ab) base_abort++;
            const char *v0, *v2;
            if (ab) { const char *PREF = "arhivă=nil domeniu=MTLBinaryArchiveDomain cod=1"; bool ok0 = !strncmp(r0, PREF, strlen(PREF)), ok1 = !strncmp(r2, PREF, strlen(PREF));
                v0 = ok0 ? "PREVINE_CĂDEREA" : "CĂDEREA_RĂMÂNE"; v2 = ok1 ? "PREVINE_CĂDEREA" : "CĂDEREA_RĂMÂNE"; if (ok0) g0_prev++; else g0_abort++; if (ok1) g2_prev++; else g2_abort++; }
            else { bool s0 = !strcmp(rb, r0), s1 = !strcmp(rb, r2); v0 = s0 ? "IDENTIC_cu_base" : "SCHIMBAT"; v2 = s1 ? "IDENTIC_cu_base" : "SCHIMBAT"; if (!s0) g0_changed++; if (!s1) g2_changed++; }
            printf("VERDICT dev=%d %-13s %-7s | base=%s | g0=%s | g2=%s\n", dv, F[f].name, hows[h], rb, v0, v2);
            if (!ab && (strcmp(v0, "IDENTIC_cu_base") || strcmp(v2, "IDENTIC_cu_base"))) printf("   g0: %s\n   g2: %s\n", r0, r2);
        }
        printf("SUMAR_DELIMITARE intrări=%d base_cad=%d | g0: previne=%d cădere_rămâne=%d schimbă_non-cădere=%d | g2: previne=%d cădere_rămâne=%d schimbă_non-cădere=%d\n",
               total, base_abort, g0_prev, g0_abort, g0_changed, g2_prev, g2_abort, g2_changed);

        printf("\n=== E. CONVERTORUL METAL PĂSTRAT (descriptor/adaptor) după activare: base vs g0 vs g2 ===\n");
        for (int m = 1; m < 4; m++) { printf("[conv | %s]\n", modes[m]); char *a[] = {self_path, "--conv", (char *)modes[m], (char *)idents[m], NULL}; run_child(a, 40, true, NULL, 0); }

        printf("\n=== F. RenderBox: octeții după apelul fabricii (cum tratează un rezultat nil) ===\n");
        { char *a[] = {self_path, "--rbdump", NULL}; run_child(a, 20, true, NULL, 0); }
        printf("\n=== GG-METAL-ARCHIVE-R3 probă: sfârșit ===\n");
    }
    return 0;
}
