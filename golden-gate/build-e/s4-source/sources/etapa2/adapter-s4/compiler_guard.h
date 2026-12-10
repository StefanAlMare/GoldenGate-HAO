/* GG-METAL-COMPILER-GUARD r1c (Build E, S3, 10.12.2026) — GG-ISS-052. Included by adapter.m.
 * r1b: the exit thread and the key come from the loaded libsystem_pthread (live_libsystem.h); ARMED shows live=…
 * r1c: the frame is stored and read through the loaded libsystem_pthread too (GG-LIVE-LIBSYSTEM r2)
 *
 * Why: when Weather (or any app) builds Metal pipelines, MTLCompilerService hands each request to
 * MTLCompiler (32023/32024, in the shared cache), which hands the AIR bitcode to the NVIDIA plugin
 * (GeForceAIRPlugin, PSP) and LLVM 3802. For some requests LLVM 3802 faults in parseBitcodeFile
 * (GPF on a misread field) instead of returning an error: the service dies, ReportCrash spends
 * ~6 s of CPU per report, and the client starts a new service (11 reports per Weather launch on S2).
 * Requests that LLVM 3802 rejects cleanly (air.amplification_id) are not affected by this guard.
 *
 * What: the S3 cache sends the export _MTLCodeGenServiceBuildRequest of both MTLCompiler versions to
 * gg_mtlc_build_request_32023/_32024 below; the original function stays exported in the same image as
 * _gg_mtlc_build_request_orig (added by the cache stage GG-S3-EXPORTS r2). Because the redirected address
 * is no longer inside MTLCompiler, the PSP shim libMTLRestore no longer wraps it, so this gate applies the
 * same request copy as libMTLRestore's buildLegacyAIR when, and only when, libMTLRestore is loaded.
 * Only in MTLCompilerService, a fault (SIGSEGV/SIGBUS) raised on the calling thread while the original
 * runs is contained: the request gets a clean error through its own reply block, the event is logged
 * (GG_E_COMPILER_GUARD CONTAINED, with the request fingerprint = the capture of GG-ISS-052), and the
 * service exits with status 0 one second later (the compiler state after a fault is not trusted; new
 * requests in that second wait and are served by the next service, as after a crash today).
 * Faults on other threads, or outside the original call, go to the previous handler or crash as before.
 * Reached through the trie, this image may run without its initializers (GG-ISS-051): no TLV, no
 * static constructors; lazy state through pthread_once and a pthread key. */
#ifndef GG_METAL_COMPILER_GUARD_H
#define GG_METAL_COMPILER_GUARD_H
#include <dlfcn.h>
#include <errno.h>
#include <mach-o/dyld.h>
#include <pthread.h>
#include <setjmp.h>
#include <signal.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "diag.h"
#include "live_libsystem.h"   /* GG-LIVE-LIBSYSTEM r1: the exit thread and the key come from the loaded libsystem_pthread */

#define GG_CG_PUBLIC __attribute__((visibility("default")))
typedef void (*gg_cg_build_fn)(void *service, int a2, int type, const void *request, size_t size, void *reply);
typedef void (*gg_cg_invoke_fn)(void *reply, int status, const void *data, size_t size, const char *message);

static const char *const gg_cg_path[2] = {
    "/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler",
    "/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32024/MTLCompiler"};
static const char *const gg_cg_version[2] = {"32023", "32024"};

struct gg_cg_frame {
    sigjmp_buf jb;
    volatile int sig, fired;
    volatile uintptr_t pc, addr;
};

static pthread_once_t gg_cg_once = PTHREAD_ONCE_INIT;
static pthread_key_t gg_cg_key;
static int gg_cg_key_ok, gg_cg_service, gg_cg_restore;
static gg_cg_build_fn gg_cg_orig[2];
static struct sigaction gg_cg_old_segv, gg_cg_old_bus;
static volatile int gg_cg_handlers, gg_cg_poisoned;

static void gg_cg_handler(int sig, siginfo_t *si, void *uc) {
    int saved = errno;
    struct gg_cg_frame *f = gg_cg_key_ok ? (struct gg_cg_frame *)pthread_getspecific(gg_cg_key) : 0;
    if (f && !f->fired) {
        f->fired = 1; f->sig = sig; f->addr = si ? (uintptr_t)si->si_addr : 0;
#if defined(__x86_64__)
        f->pc = uc ? (uintptr_t)((ucontext_t *)uc)->uc_mcontext->__ss.__rip : 0;
#endif
        siglongjmp(f->jb, 1);
    }
    const struct sigaction *old = sig == SIGBUS ? &gg_cg_old_bus : &gg_cg_old_segv;
    if ((old->sa_flags & SA_SIGINFO) && old->sa_sigaction) { old->sa_sigaction(sig, si, uc); errno = saved; return; }
    if (!(old->sa_flags & SA_SIGINFO) && old->sa_handler != SIG_DFL && old->sa_handler != SIG_IGN) {
        old->sa_handler(sig); errno = saved; return;
    }
    /* No previous handler: restore the default action; the faulting instruction runs again and the
     * process ends exactly as it would have without the guard. */
    struct sigaction dfl; memset(&dfl, 0, sizeof dfl); dfl.sa_handler = SIG_DFL; sigemptyset(&dfl.sa_mask);
    (void)sigaction(sig, &dfl, 0);
    errno = saved;
}

static void gg_cg_install_handlers(void) {
    /* Installed once, at the first request in MTLCompilerService, never at image load. */
    if (gg_cg_handlers) return;
    struct sigaction sa; memset(&sa, 0, sizeof sa);
    sa.sa_sigaction = gg_cg_handler; sa.sa_flags = SA_SIGINFO | SA_ONSTACK; sigemptyset(&sa.sa_mask);
    if (sigaction(SIGSEGV, &sa, &gg_cg_old_segv) == 0 && sigaction(SIGBUS, &sa, &gg_cg_old_bus) == 0) gg_cg_handlers = 1;
}

static int gg_cg_suffix(const char *s, const char *tail) {
    size_t a = s ? strlen(s) : 0, b = strlen(tail);
    return a >= b && !strcmp(s + a - b, tail);
}

static void gg_cg_init(void) {
    gg_cg_key_ok = pthread_key_create(&gg_cg_key, 0) == 0;
    const char *name = getprogname();
    gg_cg_service = name && !strcmp(name, "MTLCompilerService");
    for (uint32_t i = 0, n = _dyld_image_count(); i < n; i++)
        if (gg_cg_suffix(_dyld_get_image_name(i), "/libMTLRestore.dylib")) { gg_cg_restore = 1; break; }
    /* r1b: the exit thread is created after a fault, where no dyld call is wanted: resolve its calls now */
    gg_live_prepare(GG_LIVE_CREATE); gg_live_prepare(GG_LIVE_DETACH);
    gg_live_prepare(GG_LIVE_GETSPEC); gg_live_prepare(GG_LIVE_SETSPEC);   /* r1c: the handler reads the frame through the loaded copy */
    if (gg_cg_service && gg_cg_key_ok) gg_cg_install_handlers();
    if (gg_cg_service) gg_amp_install();   /* S4: GG-LEGACY-METAL-AIR-AMPLIFICATION r1, MTLCompilerService only */
}

/* The original of version v, from the export the S3 cache adds next to the redirected one. Resolved at the first
 * request of that version (its MTLCompiler is loaded by then: the caller found this gate in its trie). */
static gg_cg_build_fn gg_cg_original(int v) {
    gg_cg_build_fn fn = __atomic_load_n(&gg_cg_orig[v], __ATOMIC_ACQUIRE);
    if (fn) return fn;
    void *h = dlopen(gg_cg_path[v], RTLD_LAZY | RTLD_NOLOAD);   /* stays open: the image must stay loaded */
    fn = h ? (gg_cg_build_fn)dlsym(h, "gg_mtlc_build_request_orig") : 0;
    Dl_info d; memset(&d, 0, sizeof d);
    if (fn) (void)dladdr((const void *)fn, &d);
    const char *name = getprogname();
    gg_diag("GG_E_COMPILER_GUARD ARMED r1c v=%s process=%s guard=%s restore=%d orig=%s+0x%lx live=create:%c,detach:%c,key:%c,get:%c,set:%c",
            gg_cg_version[v], name ? name : "?", gg_cg_service && gg_cg_handlers ? "on" : "off", gg_cg_restore,
            fn ? "MTLCompiler" : "MISSING", fn ? (unsigned long)((uintptr_t)fn - (uintptr_t)d.dli_fbase) : 0UL,
            gg_live_state(GG_LIVE_CREATE), gg_live_state(GG_LIVE_DETACH), gg_live_state(GG_LIVE_KEY_CREATE),
            gg_live_state(GG_LIVE_GETSPEC), gg_live_state(GG_LIVE_SETSPEC));
    if (fn) __atomic_store_n(&gg_cg_orig[v], fn, __ATOMIC_RELEASE);
    return fn;
}

static void gg_cg_reply(void *reply, const char *message) {
    if (!reply) return;
    gg_cg_invoke_fn invoke = *(gg_cg_invoke_fn *)((char *)reply + 0x10);   /* block literal: isa, flags, invoke */
    if (invoke) invoke(reply, 1, 0, 0, message);
}

static void *gg_cg_exit_thread(void *arg) {
    (void)arg;
    usleep(1000000);
    _exit(0);
}

static uint64_t gg_cg_fnv(const unsigned char *p, size_t n) {
    uint64_t h = 1469598103934665603ULL;
    for (size_t i = 0; i < n; i++) { h ^= p[i]; h *= 1099511628211ULL; }
    return h;
}

static uint32_t gg_cg_word(const void *req, size_t size, size_t at) {
    uint32_t w = 0;
    if (req && size >= at + 4) memcpy(&w, (const char *)req + at, 4);
    return w;
}

static void gg_cg_contained(int v, const struct gg_cg_frame *f, int type, const void *req, size_t size, int lg, void *reply) {
    /* 1. the exit comes first and needs no lock that the faulting code may hold (Darwin allocates a thread's stack
     *    with mach_vm, not malloc); if anything below blocks, the service still ends cleanly in 1 s.
     *    r1b: created by the LOADED libsystem_pthread (resolved in gg_cg_init; GG-LIVE-LIBSYSTEM r1): a thread made by the
     *    cache copy aborted at start with "PThread Corruption" (S3 qualification 10.12). Default attributes, then detached. */
    pthread_t t;
    if (pthread_create(&t, 0, gg_cg_exit_thread, 0)) _exit(0);
    (void)pthread_detach(t);
    gg_cg_poisoned = 1;
    /* 2. a clean error for this request, through its own reply block (as libMTLRestore does on its own errors) */
    gg_cg_reply(reply, "GG_E_COMPILER_GUARD: the GPU compiler faulted on this request; "
                       "the request was refused and the compiler service restarts");
    /* 3. the capture */
    Dl_info d; memset(&d, 0, sizeof d);
    const char *img = "?"; uintptr_t off = f->pc;
    if (f->pc && dladdr((const void *)f->pc, &d) && d.dli_fname) {
        img = strrchr(d.dli_fname, '/') ? strrchr(d.dli_fname, '/') + 1 : d.dli_fname;
        off = f->pc - (uintptr_t)d.dli_fbase;
    }
    gg_diag("GG_E_COMPILER_GUARD CONTAINED v=%s sig=%d pc=%s+0x%lx addr=0x%lx type=%d size=0x%lx copy=%d "
            "w30=0x%x w34=0x%x we0=0x%x fnv=%016llx exit=1s",
            gg_cg_version[v], f->sig, img, (unsigned long)off, (unsigned long)f->addr, type, (unsigned long)size, lg,
            gg_cg_word(req, size, 0x30), gg_cg_word(req, size, 0x34), gg_cg_word(req, size, 0xe0),
            (unsigned long long)gg_cg_fnv((const unsigned char *)req, req ? size : 0));
}

/* The gate proper; fn, restore and guard are parameters so that the self-test drives exactly this code. */
static void gg_cg_call(int v, gg_cg_build_fn fn, int restore, int guard,
                       void *service, int a2, int type, const void *req, size_t size, void *reply) {
    if (!fn) {
        gg_diag("GG_E_COMPILER_GUARD ORIG_MISSING v=%s", gg_cg_version[v]);
        gg_cg_reply(reply, "GG_E_COMPILER_GUARD: MTLCodeGenServiceBuildRequest original not found");
        return;
    }
    if (guard && gg_cg_poisoned) for (;;) sleep(60);   /* the service is ending; the client retries elsewhere */
    void *copy = 0; int lg = 0;
    /* libMTLRestore buildLegacyAIR, reproduced: type 1, a request of at least 0xe4 bytes with the 0xEDA tag at
     * 0xe0, 2 at 0x30 and a non-zero word at 0x34 goes as a copy with 0x34 = 0; the caller's request is untouched */
    if (restore && type == 1 && req && size >= 0xe4 && gg_cg_word(req, size, 0xe0) == 0xEDA &&
        gg_cg_word(req, size, 0x30) == 2 && gg_cg_word(req, size, 0x34) != 0) {
        copy = malloc(size);
        if (!copy) { gg_cg_reply(reply, "Could not allocate a legacy AIR request"); return; }
        memcpy(copy, req, size); memset((char *)copy + 0x34, 0, 4);
        req = copy; lg = 1;
    }
    if (!guard || !gg_cg_key_ok || !gg_cg_handlers) {
        fn(service, a2, type, req, size, reply);
        free(copy);
        return;
    }
    struct gg_cg_frame frame; memset(&frame, 0, sizeof frame);
    void *previous = pthread_getspecific(gg_cg_key);
    if (sigsetjmp(frame.jb, 1) == 0) {
        (void)pthread_setspecific(gg_cg_key, &frame);
        fn(service, a2, type, req, size, reply);
        (void)pthread_setspecific(gg_cg_key, previous);
        free(copy);
        return;
    }
    (void)pthread_setspecific(gg_cg_key, previous);
    /* the copy stays allocated on purpose: the heap is not trusted after the fault */
    gg_cg_contained(v, &frame, type, req, size, lg, reply);
}

static void gg_cg_entry(int v, void *service, int a2, int type, const void *req, size_t size, void *reply) {
    int saved = errno;
    (void)pthread_once(&gg_cg_once, gg_cg_init);
    gg_cg_build_fn fn = gg_cg_original(v);
    errno = saved;
    gg_cg_call(v, fn, gg_cg_restore, gg_cg_service, service, a2, type, req, size, reply);
}

GG_CG_PUBLIC void gg_mtlc_build_request_32023(void *service, int a2, int type, const void *req, size_t size, void *reply) {
    gg_cg_entry(0, service, a2, type, req, size, reply);
}
GG_CG_PUBLIC void gg_mtlc_build_request_32024(void *service, int a2, int type, const void *req, size_t size, void *reply) {
    gg_cg_entry(1, service, a2, type, req, size, reply);
}
#endif
