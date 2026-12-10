#ifndef GG_GL_TSD_PIN_H
#define GG_GL_TSD_PIN_H
/* GG-LEGACY-GL-TSD-GUARD r4 (file name kept: gl_tsd_pin.h) — systemic guard for GG-ISS-028 / GG-ISS-043
 * (family GG-LEGACY-GPU-CONTRACT). Replaces r1b (RTLD_NODELETE pin), withdrawn after GG-GLPIN-R2 08.12:
 *   - on this dyld, RTLD_NODELETE did not stop the unload (the image left the list and the process still
 *     crashed at thread exit);
 *   - the pin ran asynchronously and lost the race with a fast unload (REFUSED noload).
 *
 * Proven defect (R14/R15, 07.12): the legacy GPU user-space drivers (PSP) register pthread keys WITH a
 * destructor (GeForceGLDriver+0x27172d key 265, libclh+0x62a020 key 264) and never delete them when their
 * image is unloaded. Once the image is gone, the next thread exit runs the dead destructor:
 * SIGSEGV in _pthread_tsd_cleanup (cmio.registerassistantservice). On 08.12 this crash during a Photo Booth
 * session made the restarted service reload a stale "camera active" record => green Video pill (GG-ISS-043).
 *
 * r2 guard, aimed at the cause (the dead destructor), synchronous, no unload prevented:
 *  1. (removed in r4) add-image notifier (runs after binding, BEFORE the image's initializers): for a non-cache image that
 *     links OpenGL/OpenCL/GPUSupport or libclh, that image's own import pointers for pthread_key_create /
 *     pthread_key_delete are redirected to this adapter. No other image changes; no dyld call in the notifier.
 *  2. gg_glpin_key_create (outside dyld, dladdr allowed): if the destructor lies in a GL/CL driver image
 *     (r1b scope: /System/Library/Extensions/<x>.bundle/Contents/MacOS/<..GLDriver|..CLDriver>, libclh.dylib,
 *     OpenGL/OpenCL.framework), the key gets a trampoline owned by this adapter, which calls the driver's
 *     destructor while the driver is loaded. Any other destructor is passed through unchanged.
 *  3. remove-image notifier (runs before the image is unmapped): the driver's destructors are cleared and its
 *     keys deleted, so no later thread exit can call into the unloaded driver. The slot is then reused.
 *     A key the driver deletes itself releases its slot (gg_glpin_key_delete), so a reused key number of
 *     another library is never touched.
 * Metal drivers, AIR plugins and every other image keep their own destructors (no interaction with
 * BUFCOH / ISS-035 or WindowServer). Cost on unload: values still held by live threads for those keys are
 * leaked (a few bytes per thread) instead of being freed by a destructor that no longer exists.
 * Limit: a driver already loaded (and already initialized) before the install keeps its raw destructors.
 *
 * Coverage: carried by the common adapter (libGGMetalABI), installed from gg_metal_abi_prepare() (every
 * native process that asks for a Metal device, every HAO process), BEFORE the ABI admission.
 * r3 (GG-ISS-028 on R6E, 09.12: cmio still runs GeForceGLDriver+0x27172d after the unload, because there the GL
 * driver is loaded and initialized before, or without, a Metal device request, so r2 is armed too late): the
 * guard no longer depends on Metal. The cache's export trie of libsystem_pthread sends _pthread_key_create and
 * _pthread_key_delete to gg_glpin_pthread_key_create / gg_glpin_pthread_key_delete below, so every image bound
 * through the trie (everything outside the dyld cache: the GL/CL drivers, plugins, programs) reaches the guard
 * when it creates its keys, in every process, whatever loads the driver. Images inside the cache keep their
 * prebound calls (no change for them). Any destructor outside the GL/CL driver scope passes through unchanged.
 * The remove-image notifier is registered on the first guarded key.
 * r4 (GG-S2 qualification, 09.12): step 1 of r2 (the add-image notifier that rewrote the import pointers of the
 * GL/CL images) is removed. Inside the dyld cache (R6E) it could not write at all: every Metal-first process
 * logged REBOUND pointers=0 failed=1/2 (vm_protect refused) and the camera crash stayed. In stage 2 every image
 * it targeted is already bound to the guard through the trie, so it only skipped. One mechanism remains, the
 * trie, the same in every process and on every code path that binds through dyld; the adapter writes no other
 * image's memory. gg_glpin_install (from gg_metal_abi_prepare) only reports the state.
 * Kill switch: GG_GLPIN_DISABLE. Diagnostics: GG_E_GLPIN INSTALLED / GUARDED / NEUTRALIZED / FULL / DISABLED.
 * x86_64 only (the legacy drivers exist only there); elsewhere it is a no-op. */
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach-o/nlist.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "live_libsystem.h"   /* GG-LIVE-LIBSYSTEM r1: the drivers' keys come from the loaded libsystem_pthread */

#ifndef MH_DYLIB_IN_CACHE
#define MH_DYLIB_IN_CACHE 0x80000000u
#endif

static pthread_once_t gg_glpin_once = PTHREAD_ONCE_INIT;

#if defined(__x86_64__)

static int gg_glpin_suffix(const char *p, const char *suf) {
    size_t n = strlen(p), m = strlen(suf);
    return n >= m && !strcmp(p + n - m, suf);
}

/* r1b scope, unchanged: the images whose destructors are guarded. */
static int gg_glpin_tree(const char *p) {
    static const char ext[] = "/System/Library/Extensions/";
    static const char gl[] = "/System/Library/Frameworks/OpenGL.framework/";
    static const char cl[] = "/System/Library/Frameworks/OpenCL.framework/";
    const char *base = strrchr(p, '/');
    base = base ? base + 1 : p;
#ifdef GG_GLPIN_TEST_PREFIX /* private test builds only (tests/), never defined in the adapter build */
    if (!strncmp(p, GG_GLPIN_TEST_PREFIX, sizeof GG_GLPIN_TEST_PREFIX - 1)) return 1;
#endif
    if (!strncmp(p, gl, sizeof gl - 1) || !strncmp(p, cl, sizeof cl - 1)) return 1;
    if (!strcmp(base, "libclh.dylib")) return 1;
    return !strncmp(p, ext, sizeof ext - 1) && strstr(p, ".bundle/Contents/MacOS/") &&
           (gg_glpin_suffix(base, "GLDriver") || gg_glpin_suffix(base, "CLDriver"));
}

#define GG_GLPIN_SLOTS 32
typedef void (*gg_glpin_dtor_t)(void *);
static struct {
    _Atomic(gg_glpin_dtor_t) dtor;      /* the driver's destructor; NULL once neutralized */
    const struct mach_header *mh;       /* image that owns the destructor */
    pthread_key_t key;
    int used;
} gg_glpin_slot[GG_GLPIN_SLOTS];
static pthread_mutex_t gg_glpin_lock = PTHREAD_MUTEX_INITIALIZER;
static _Atomic unsigned gg_glpin_logs;
static int gg_glpin_log_ok(void) { return atomic_fetch_add(&gg_glpin_logs, 1) < 24; }

#define GG_GLPIN_T(i) static void gg_glpin_tramp_##i(void *v) { \
    gg_glpin_dtor_t f = atomic_load(&gg_glpin_slot[i].dtor); if (f) f(v); }
GG_GLPIN_T(0) GG_GLPIN_T(1) GG_GLPIN_T(2) GG_GLPIN_T(3) GG_GLPIN_T(4) GG_GLPIN_T(5) GG_GLPIN_T(6) GG_GLPIN_T(7)
GG_GLPIN_T(8) GG_GLPIN_T(9) GG_GLPIN_T(10) GG_GLPIN_T(11) GG_GLPIN_T(12) GG_GLPIN_T(13) GG_GLPIN_T(14) GG_GLPIN_T(15)
GG_GLPIN_T(16) GG_GLPIN_T(17) GG_GLPIN_T(18) GG_GLPIN_T(19) GG_GLPIN_T(20) GG_GLPIN_T(21) GG_GLPIN_T(22) GG_GLPIN_T(23)
GG_GLPIN_T(24) GG_GLPIN_T(25) GG_GLPIN_T(26) GG_GLPIN_T(27) GG_GLPIN_T(28) GG_GLPIN_T(29) GG_GLPIN_T(30) GG_GLPIN_T(31)
#undef GG_GLPIN_T
static const gg_glpin_dtor_t gg_glpin_tramp[GG_GLPIN_SLOTS] = {
    gg_glpin_tramp_0, gg_glpin_tramp_1, gg_glpin_tramp_2, gg_glpin_tramp_3, gg_glpin_tramp_4, gg_glpin_tramp_5,
    gg_glpin_tramp_6, gg_glpin_tramp_7, gg_glpin_tramp_8, gg_glpin_tramp_9, gg_glpin_tramp_10, gg_glpin_tramp_11,
    gg_glpin_tramp_12, gg_glpin_tramp_13, gg_glpin_tramp_14, gg_glpin_tramp_15, gg_glpin_tramp_16,
    gg_glpin_tramp_17, gg_glpin_tramp_18, gg_glpin_tramp_19, gg_glpin_tramp_20, gg_glpin_tramp_21,
    gg_glpin_tramp_22, gg_glpin_tramp_23, gg_glpin_tramp_24, gg_glpin_tramp_25, gg_glpin_tramp_26,
    gg_glpin_tramp_27, gg_glpin_tramp_28, gg_glpin_tramp_29, gg_glpin_tramp_30, gg_glpin_tramp_31};

static void gg_glpin_removed(const struct mach_header *mh, intptr_t slide);
static pthread_once_t gg_glpin_rm_once = PTHREAD_ONCE_INIT;
static void gg_glpin_rm_init(void) { _dyld_register_func_for_remove_image(gg_glpin_removed); }

/* Called by the redirected drivers instead of pthread_key_create (outside dyld: dladdr is allowed). */
static int gg_glpin_key_create(pthread_key_t *key, gg_glpin_dtor_t dtor) {
    Dl_info d;
    memset(&d, 0, sizeof d);
    if (!dtor || !key || !dladdr((const void *)dtor, &d) || !d.dli_fname || !d.dli_fbase ||
        !gg_glpin_tree(d.dli_fname))
        return pthread_key_create(key, dtor);
    (void)pthread_once(&gg_glpin_rm_once, gg_glpin_rm_init); /* r3: before the driver can be unloaded */
    pthread_mutex_lock(&gg_glpin_lock);
    int s = -1;
    for (int i = 0; i < GG_GLPIN_SLOTS; i++) if (!gg_glpin_slot[i].used) { s = i; break; }
    if (s < 0) {
        pthread_mutex_unlock(&gg_glpin_lock);
        gg_diag("GG_E_GLPIN FULL path=%s (destructor left unguarded)", d.dli_fname);
        return pthread_key_create(key, dtor);
    }
    atomic_store(&gg_glpin_slot[s].dtor, dtor);
    gg_glpin_slot[s].mh = (const struct mach_header *)d.dli_fbase;
    int r = pthread_key_create(key, gg_glpin_tramp[s]);
    if (r) { atomic_store(&gg_glpin_slot[s].dtor, (gg_glpin_dtor_t)0); gg_glpin_slot[s].mh = 0; }
    else { gg_glpin_slot[s].key = *key; gg_glpin_slot[s].used = 1; }
    pthread_mutex_unlock(&gg_glpin_lock);
    if (!r && gg_glpin_log_ok())
        gg_diag("GG_E_GLPIN GUARDED key=%lu dtor=+0x%lx path=%s", (unsigned long)*key,
                (unsigned long)((uintptr_t)dtor - (uintptr_t)d.dli_fbase), d.dli_fname);
    return r;
}

/* Called by the redirected drivers instead of pthread_key_delete: a key deleted by its owner frees its slot. */
static int gg_glpin_key_delete(pthread_key_t key) {
    pthread_mutex_lock(&gg_glpin_lock);
    for (int i = 0; i < GG_GLPIN_SLOTS; i++) {
        if (!gg_glpin_slot[i].used || gg_glpin_slot[i].key != key) continue;
        atomic_store(&gg_glpin_slot[i].dtor, (gg_glpin_dtor_t)0);
        gg_glpin_slot[i].used = 0; gg_glpin_slot[i].mh = 0;
    }
    int r = pthread_key_delete(key);
    pthread_mutex_unlock(&gg_glpin_lock);
    return r;
}

/* r3: the trie targets of libsystem_pthread's _pthread_key_create / _pthread_key_delete (see the header). */
static _Atomic int gg_glpin_trie_state; /* 0 unknown, 1 on, -1 off (GG_GLPIN_DISABLE, or WindowServer) */
static int gg_glpin_trie_on(void) {
    int s = atomic_load(&gg_glpin_trie_state);
    if (!s) {
        const char *prog = getprogname();
        /* WindowServer is not changed beyond ingress (project rule): there the trie entry is a plain pass-through */
        s = (getenv("GG_GLPIN_DISABLE") || (prog && !strcmp(prog, "WindowServer"))) ? -1 : 1;
        atomic_store(&gg_glpin_trie_state, s);
    }
    return s > 0;
}
__attribute__((visibility("default"))) int gg_glpin_pthread_key_create(pthread_key_t *key, void (*dtor)(void *)) {
    return gg_glpin_trie_on() ? gg_glpin_key_create(key, dtor) : pthread_key_create(key, dtor);
}
__attribute__((visibility("default"))) int gg_glpin_pthread_key_delete(pthread_key_t key) {
    return gg_glpin_trie_on() ? gg_glpin_key_delete(key) : pthread_key_delete(key);
}

/* remove-image notifier: runs before the image is unmapped. No dyld API in here. */
static void gg_glpin_removed(const struct mach_header *mh, intptr_t slide) {
    (void)slide;
    int n = 0;
    pthread_mutex_lock(&gg_glpin_lock);
    for (int i = 0; i < GG_GLPIN_SLOTS; i++) {
        if (!gg_glpin_slot[i].used || gg_glpin_slot[i].mh != mh) continue;
        atomic_store(&gg_glpin_slot[i].dtor, (gg_glpin_dtor_t)0);
        (void)pthread_key_delete(gg_glpin_slot[i].key); /* no later thread exit can reach this key */
        gg_glpin_slot[i].used = 0; gg_glpin_slot[i].mh = 0;
        n++;
    }
    pthread_mutex_unlock(&gg_glpin_lock);
    if (n && gg_glpin_log_ok()) gg_diag("GG_E_GLPIN NEUTRALIZED mh=%p keys=%d", (const void *)mh, n);
}

/* r4: nothing to arm here (the trie reaches the guard in every process); the Metal path only reports the state. */
static void gg_glpin_init(void) {
    if (getenv("GG_GLPIN_DISABLE")) { gg_diag("GG_E_GLPIN DISABLED env=GG_GLPIN_DISABLE"); return; }
    gg_diag("GG_E_GLPIN INSTALLED r4 trie");
}
#else
static void gg_glpin_init(void) {}
__attribute__((visibility("default"))) int gg_glpin_pthread_key_create(pthread_key_t *key, void (*dtor)(void *)) {
    return pthread_key_create(key, dtor);
}
__attribute__((visibility("default"))) int gg_glpin_pthread_key_delete(pthread_key_t key) { return pthread_key_delete(key); }
#endif

static void gg_glpin_install(void) { (void)pthread_once(&gg_glpin_once, gg_glpin_init); }
#endif
