/* GG-LIVE-LIBSYSTEM r2 (Build E, S3, 10.12.2026) — GG-ISS-052 (garda Vremii), GG-ISS-028 (cheile GL), gate-ul Metal (demand.h).
 *
 * Found (crash reports of the S3 qualification, 10.12 03:29 and 03:55, and every MTLCompilerService report on S2): HAO loads
 * libsystem_kernel, libsystem_platform and libsystem_pthread from disk, outside the shared cache; libsystem_c and the rest run
 * from the cache. The cache keeps its own copies of those three, mapped but never initialized. dyld points the cache images it
 * loads at the disk copies; this adapter is reached through export tries without being loaded (GG-ISS-051), so its import
 * pointers keep the cache copies. Pure calls are unaffected (string/memory, setjmp, syscalls, TSD get/set, once and mutexes on
 * the adapter's own objects). Calls that use the process state of libpthread / libsystem_kernel are not:
 *   pthread_create      the thread's signature is made with the cache copy's pointer-munge token (never set); the kernel starts
 *                       the thread in the disk copy, which aborts with "PThread Corruption" (the compiler guard's exit thread);
 *   pthread_key_create  a second key allocator that always starts at 256, blind to the keys the disk copy hands out
 *   pthread_key_delete  (probes: the adapter's keys are 256, 257, 258 in every process), so TSD slots can be shared;
 *   getpid              the cache copy's cached pid is not reset in a fork child;
 *   pthread_setspecific r2 (S3 qualification 10.12 11:56): the cache copy accepts only keys from ITS table, so it refused
 *   pthread_getspecific (EINVAL) the keys of the loaded allocator: the compiler guard's frame was never stored (the fault went to
 *                       the default action) and the Metal gate's re-entry flag failed, so demand.h skipped prepare/admission.
 *                       Get and set always go together to the loaded copy (set also raises the thread's max key for cleanup).
 * These go to the LOADED copy, found by install name (dlopen RTLD_NOLOAD + dlsym), resolved once per call kind. If the loaded
 * copy cannot be found, or the name leads back into this image (a system where the cache copy is the loaded one and its trie
 * points here), the import pointer is used, as before. Every header that calls them includes this file; macros rename the calls.
 * State per call kind (gg_live_state): 'L' loaded copy differs from the import (rerouted), 'S' same as the import, 'I' import
 * used because no loaded copy was found, '-' not resolved yet. */
#ifndef GG_LIVE_LIBSYSTEM_H
#define GG_LIVE_LIBSYSTEM_H
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdint.h>
#include <string.h>
#include <sys/types.h>
#include <unistd.h>

#define GG_LIVE_UNUSED __attribute__((unused))
extern struct mach_header __dso_handle;   /* the same declaration as <os/log.h>: this image's own header */

enum { GG_LIVE_CREATE, GG_LIVE_DETACH, GG_LIVE_KEY_CREATE, GG_LIVE_KEY_DELETE, GG_LIVE_GETPID, GG_LIVE_GETSPEC, GG_LIVE_SETSPEC, GG_LIVE_N };
static void *gg_live_ptr[GG_LIVE_N];
static char gg_live_st[GG_LIVE_N];

/* p inside this image's __TEXT (the trie targets of the S3 cache live there) */
GG_LIVE_UNUSED static int gg_live_in_self(const void *p) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)(const void *)&__dso_handle;
    const char *c = (const char *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)c;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *s = (const struct segment_command_64 *)lc;
            if (!strncmp(s->segname, "__TEXT", sizeof s->segname))
                return (uintptr_t)p - (uintptr_t)h < (uintptr_t)s->vmsize;
        }
        c += lc->cmdsize;
    }
    return 0;
}

GG_LIVE_UNUSED static void *gg_live_resolve(int i, void *import) {
    static const char *const lib[GG_LIVE_N] = {
        "/usr/lib/system/libsystem_pthread.dylib", "/usr/lib/system/libsystem_pthread.dylib",
        "/usr/lib/system/libsystem_pthread.dylib", "/usr/lib/system/libsystem_pthread.dylib",
        "/usr/lib/system/libsystem_kernel.dylib", "/usr/lib/system/libsystem_pthread.dylib", "/usr/lib/system/libsystem_pthread.dylib"};
    static const char *const sym[GG_LIVE_N] = {"pthread_create", "pthread_detach", "pthread_key_create", "pthread_key_delete", "getpid",
                                             "pthread_getspecific", "pthread_setspecific"};
    void *p = __atomic_load_n(&gg_live_ptr[i], __ATOMIC_ACQUIRE);
    if (p) return p;
    void *h = dlopen(lib[i], RTLD_LAZY | RTLD_NOLOAD);   /* stays open: the library is loaded for the life of the process */
    p = h ? dlsym(h, sym[i]) : 0;
    char st = !p || gg_live_in_self(p) ? 'I' : p == import ? 'S' : 'L';
    if (st == 'I') p = import;
    __atomic_store_n(&gg_live_st[i], st, __ATOMIC_RELAXED);
    __atomic_store_n(&gg_live_ptr[i], p, __ATOMIC_RELEASE);
    return p;
}

GG_LIVE_UNUSED static char gg_live_state(int i) {
    char c = __atomic_load_n(&gg_live_st[i], __ATOMIC_RELAXED);
    return c ? c : '-';
}

typedef int (*gg_live_create_fn)(pthread_t *, const pthread_attr_t *, void *(*)(void *), void *);
typedef int (*gg_live_detach_fn)(pthread_t);
typedef int (*gg_live_key_create_fn)(pthread_key_t *, void (*)(void *));
typedef int (*gg_live_key_delete_fn)(pthread_key_t);
typedef pid_t (*gg_live_getpid_fn)(void);
typedef void *(*gg_live_getspec_fn)(pthread_key_t);
typedef int (*gg_live_setspec_fn)(pthread_key_t, const void *);

/* the import pointers (cache copies) — taken here, before the macros below rename the names */
GG_LIVE_UNUSED static void *gg_live_import(int i) {
    switch (i) {
    case GG_LIVE_CREATE: return (void *)pthread_create;
    case GG_LIVE_DETACH: return (void *)pthread_detach;
    case GG_LIVE_KEY_CREATE: return (void *)pthread_key_create;
    case GG_LIVE_KEY_DELETE: return (void *)pthread_key_delete;
    case GG_LIVE_GETPID: return (void *)getpid;
    case GG_LIVE_GETSPEC: return (void *)pthread_getspecific;
    case GG_LIVE_SETSPEC: return (void *)pthread_setspecific;
    }
    return 0;
}
/* resolve ahead of time, where a dyld call is safe (the compiler guard does it before running any request) */
GG_LIVE_UNUSED static void gg_live_prepare(int i) { (void)gg_live_resolve(i, gg_live_import(i)); }

GG_LIVE_UNUSED static int gg_live_pthread_create(pthread_t *t, const pthread_attr_t *a, void *(*f)(void *), void *arg) {
    return ((gg_live_create_fn)gg_live_resolve(GG_LIVE_CREATE, gg_live_import(GG_LIVE_CREATE)))(t, a, f, arg);
}
GG_LIVE_UNUSED static int gg_live_pthread_detach(pthread_t t) {
    return ((gg_live_detach_fn)gg_live_resolve(GG_LIVE_DETACH, gg_live_import(GG_LIVE_DETACH)))(t);
}
GG_LIVE_UNUSED static int gg_live_pthread_key_create(pthread_key_t *k, void (*d)(void *)) {
    return ((gg_live_key_create_fn)gg_live_resolve(GG_LIVE_KEY_CREATE, gg_live_import(GG_LIVE_KEY_CREATE)))(k, d);
}
GG_LIVE_UNUSED static int gg_live_pthread_key_delete(pthread_key_t k) {
    return ((gg_live_key_delete_fn)gg_live_resolve(GG_LIVE_KEY_DELETE, gg_live_import(GG_LIVE_KEY_DELETE)))(k);
}
GG_LIVE_UNUSED static pid_t gg_live_getpid(void) {
    return ((gg_live_getpid_fn)gg_live_resolve(GG_LIVE_GETPID, gg_live_import(GG_LIVE_GETPID)))();
}

/* r2: async-signal-safe once resolved (an atomic load and the loaded copy's direct TSD read); the guard resolves it in gg_cg_init */
GG_LIVE_UNUSED static void *gg_live_pthread_getspecific(pthread_key_t k) {
    return ((gg_live_getspec_fn)gg_live_resolve(GG_LIVE_GETSPEC, gg_live_import(GG_LIVE_GETSPEC)))(k);
}
GG_LIVE_UNUSED static int gg_live_pthread_setspecific(pthread_key_t k, const void *v) {
    return ((gg_live_setspec_fn)gg_live_resolve(GG_LIVE_SETSPEC, gg_live_import(GG_LIVE_SETSPEC)))(k, v);
}

#define pthread_create gg_live_pthread_create
#define pthread_detach gg_live_pthread_detach
#define pthread_key_create gg_live_pthread_key_create
#define pthread_key_delete gg_live_pthread_key_delete
#define getpid gg_live_getpid
#define pthread_getspecific gg_live_pthread_getspecific
#define pthread_setspecific gg_live_pthread_setspecific
#endif
