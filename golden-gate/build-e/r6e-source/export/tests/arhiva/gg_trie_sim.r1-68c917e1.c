/* GG-S2 — test only, never installed. Simulates, inside one private test process, the stage-2 export-trie
 * redirect of libsystem_pthread (GG-LEGACY-GL-TSD-GUARD r3): every pthread_key_create / pthread_key_delete
 * call made by an image OUTSIDE the dyld cache goes to the candidate adapter's gg_glpin_pthread_key_create /
 * gg_glpin_pthread_key_delete; images inside the cache (prebound, the trie does not reach them) and the adapter
 * itself keep the original. Use: DYLD_INSERT_LIBRARIES=<candidate adapter>:<this>. Without the candidate it
 * is a pass-through. Diagnostics on stderr: GG_TRIE_SIM route caller=<image> (first 8). */
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

typedef int (*kc_t)(pthread_key_t *, void (*)(void *));
typedef int (*kd_t)(pthread_key_t);
static _Atomic(kc_t) KC;
static _Atomic(kd_t) KD;
static const void *_Atomic CB;
static _Atomic int sim_logs;

static void sim_bind(void) {
    if (atomic_load(&KC)) return;
    kc_t c = (kc_t)dlsym(RTLD_DEFAULT, "gg_glpin_pthread_key_create");
    kd_t d = (kd_t)dlsym(RTLD_DEFAULT, "gg_glpin_pthread_key_delete");
    Dl_info i;
    if (!c || !d || !dladdr((const void *)c, &i) || !i.dli_fbase) return;
    atomic_store(&CB, (const void *)i.dli_fbase);
    atomic_store(&KD, d);
    atomic_store(&KC, c);
}

/* 1 when the caller is an image the cache's export trie would bind (outside the cache, not the adapter) */
static int sim_via_trie(const void *ra) {
    Dl_info i;
    if (!dladdr(ra, &i) || !i.dli_fbase) return 0;
    if ((const void *)i.dli_fbase == atomic_load(&CB)) return 0;
    if (((const struct mach_header *)i.dli_fbase)->flags & 0x80000000u /* MH_DYLIB_IN_CACHE */) return 0;
    if (atomic_fetch_add(&sim_logs, 1) < 8) {
        char b[600];
        int n = snprintf(b, sizeof b, "GG_TRIE_SIM route caller=%s\n", i.dli_fname ? i.dli_fname : "?");
        if (n > 0) (void)write(2, b, (size_t)n < sizeof b ? (size_t)n : sizeof b - 1);
    }
    return 1;
}

static int sim_key_create(pthread_key_t *k, void (*d)(void *)) {
    const void *ra = __builtin_return_address(0);
    sim_bind();
    kc_t c = atomic_load(&KC);
    if (c && sim_via_trie(ra)) return c(k, d);
    return pthread_key_create(k, d);
}

static int sim_key_delete(pthread_key_t k) {
    const void *ra = __builtin_return_address(0);
    sim_bind();
    kd_t d = atomic_load(&KD);
    if (d && sim_via_trie(ra)) return d(k);
    return pthread_key_delete(k);
}

__attribute__((used, section("__DATA,__interpose"))) static const struct { const void *r, *o; } sim_pairs[] = {
    {(const void *)sim_key_create, (const void *)pthread_key_create},
    {(const void *)sim_key_delete, (const void *)pthread_key_delete},
};
