/* GG-S3 r2 (10.12, GG-ISS-052) — garda compilatorului pe cache-ul S3 REAL, mapat privat (DYLD_SHARED_REGION=private).
 * look  : pentru MTLCompiler 32023 și 32024 din cache: dlsym("MTLCodeGenServiceBuildRequest") trebuie să ducă în adaptorul
 *         /usr/lib/hao/libGGMetalABI.dylib (garda), iar dlsym("gg_mtlc_build_request_orig") la funcția originală din MTLCompiler.
 * call  : apelează exportul redirecționat al lui 32023 cu un serviciu la o adresă non-canonică (ca GPF-ul din parseBitcodeFile):
 *         sub numele MTLCompilerService garda e activă: un răspuns de eroare prin bloc, ieșire curată cu 0 după 1 s, fără raport;
 *         sub alt nume garda nu intervine (martorul: procesul cade, ca serviciul de azi). Același cod al adaptorului DIN CACHE,
 *         atins prin trie, fără inițializatorii imaginii (GG-ISS-051).
 * keys  : r2d (GG-LIVE-LIBSYSTEM r1) — un singur alocator de chei TSD în proces. HAO încarcă libsystem_pthread de pe disc;
 *         copia din cache nu e inițializată. k1 și k3 vin direct din libsystem_pthread ÎNCĂRCAT (dlopen NOLOAD), k2 prin
 *         libSystem.B (trie-ul S3 → GLPIN în adaptor → pthread_key_create al adaptorului). Un singur alocator: k1 < k2 < k3,
 *         iar după ștergerea lui k2 prin adaptor, următoarea cheie din copia încărcată e chiar k2. Două alocatoare (bugul): k2 = 256
 *         indiferent de k1, iar ștergerea nu eliberează nimic în copia încărcată. */
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdbool.h>
#include <uuid/uuid.h>
#include <pthread.h>

/* privat (mach-o/dyld_priv.h), exportat de libdyld; nu e declarat în SDK-ul public */
extern bool _dyld_get_shared_cache_uuid(uuid_t uuid);

typedef void (*build_fn)(void *, int, int, const void *, size_t, void *);
struct blk { void *isa; int flags, reserved; void (*invoke)(void *, int, const void *, size_t, const char *); void *descriptor; };
static void inv(void *b, int st, const void *d, size_t n, const char *m) {
    (void)b; (void)d; (void)n;
    printf("GG_MC reply status=%d msg=%s\n", st, m ? m : "(null)"); fflush(stdout);
}
static struct blk blk = {0, 0, 0, inv, 0};
static const char *const path[2] = {
    "/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler",
    "/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32024/MTLCompiler"};

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "look";
    setvbuf(stdout, 0, _IOLBF, 0);
    uuid_t cu; char s[40] = "?";
    if (_dyld_get_shared_cache_uuid(cu)) uuid_unparse_upper(cu, s);
    printf("GG_MC_CACHE_UUID %s process=%s pid=%d\n", s, getprogname(), (int)getpid());
    build_fn first = 0;
    for (int v = 0; v < 2; v++) {
        void *h = dlopen(path[v], RTLD_LAZY);
        if (!h) { printf("GG_MC v=%s dlopen FAILED %s\n", v ? "32024" : "32023", dlerror()); continue; }
        void *r = dlsym(h, "MTLCodeGenServiceBuildRequest"), *o = dlsym(h, "gg_mtlc_build_request_orig");
        Dl_info dr, dor; memset(&dr, 0, sizeof dr); memset(&dor, 0, sizeof dor);
        if (r) dladdr(r, &dr);
        if (o) dladdr(o, &dor);
        printf("GG_MC v=%s redirect=%s sym=%s orig=%s+0x%lx\n", v ? "32024" : "32023",
               dr.dli_fname ? dr.dli_fname : "(none)", dr.dli_sname ? dr.dli_sname : "(none)",
               dor.dli_fname ? dor.dli_fname : "(none)", o ? (unsigned long)((uintptr_t)o - (uintptr_t)dor.dli_fbase) : 0UL);
        if (!v) first = (build_fn)r;
    }
    if (!strcmp(mode, "keys")) {
        typedef int (*kc_fn)(pthread_key_t *, void (*)(void *));
        typedef int (*kd_fn)(pthread_key_t);
        void *lp = dlopen("/usr/lib/system/libsystem_pthread.dylib", RTLD_LAZY | RTLD_NOLOAD);
        void *ls = dlopen("/usr/lib/libSystem.B.dylib", RTLD_LAZY | RTLD_NOLOAD);
        kc_fn live = lp ? (kc_fn)dlsym(lp, "pthread_key_create") : 0, via = ls ? (kc_fn)dlsym(ls, "pthread_key_create") : 0;
        kd_fn viad = ls ? (kd_fn)dlsym(ls, "pthread_key_delete") : 0;
        Dl_info dl; memset(&dl, 0, sizeof dl);
        if (live) dladdr((void *)live, &dl);
        printf("GG_MC keys live=%p (%s) via_libSystem=%p\n", (void *)live, dl.dli_fname ? dl.dli_fname : "?", (void *)via);
        if (!live || !via || !viad || (void *)live == (void *)via) { printf("GG_MC keys UNAVAILABLE\n"); return 6; }
        pthread_key_t k1 = 0, k2 = 0, k3 = 0, k4 = 0;
        int r1 = live(&k1, 0), r2 = via(&k2, 0), r3 = live(&k3, 0), rd = viad(k2), r4 = live(&k4, 0);
        printf("GG_MC keys k1=%lu k2=%lu k3=%lu k4=%lu rc=%d,%d,%d,%d,%d\n", (unsigned long)k1, (unsigned long)k2,
               (unsigned long)k3, (unsigned long)k4, r1, r2, r3, rd, r4);
        int one = !r1 && !r2 && !r3 && !rd && !r4 && k1 < k2 && k2 < k3 && k4 == k2;
        printf("GG_MC keys %s\n", one ? "ONE_ALLOCATOR" : "TWO_ALLOCATORS");
        return one ? 0 : 7;
    }
    if (!strcmp(mode, "call") && first) {
        printf("GG_MC call 32023 service=0x3000000000000000\n"); fflush(stdout);
        first((void *)0x3000000000000000ULL, 0, 1, 0, 0, &blk);
        printf("GG_MC returned\n"); fflush(stdout);
        for (int i = 0; i < 10; i++) sleep(1);   /* garda activă încheie procesul cu 0 după 1 s */
        printf("GG_MC still-alive-after-10s\n");
        return 5;
    }
    return 0;
}
