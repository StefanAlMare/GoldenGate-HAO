/* Native Foundation/CFBundle must be able to open an ARM-only guest bundle.
 * dyld owns native handles; the runtime owns only explicitly recognized guest
 * handles. The hook is enabled after the guest main image has been verified. */
#include "hao/native_bundle.h"
#include "hao/identity.h"
#include <dlfcn.h>
#include <pthread.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* GG-ARCH-2.3 — R5R1. One R4R1 converter, optional inert HAO dependency.
 * Do not call Objective-C, adapter, or logging while publishing loader hooks,
 * on failed opens, or for RTLD_NOLOAD queries (which HAO also uses from dyld
 * callbacks). Preserve the real dlopen caller for all non-demand requests.
 * Production code never opens Metal or the adapter on its own. */
#include <errno.h>
#include <unistd.h>
#include <stdint.h>
#include "gg_cache_provider.h"
#include <stdbool.h>
#include <os/log.h>
/* r5i (S9, 11.12): fără copia identității a gărzii Binary Archive (GG-LEGACY-METAL-ARCHIVE-GUARD r3 în identitate).
 * Garda rămâne una singură, cea din adaptorul G5 (varianta 2), confirmată aici ca înainte; dacă nu e confirmată,
 * identitatea doar o notează (GG_E_R5I_ARCHIVE unconfirmed), o dată pe proces, fără să instaleze o copie. */
#include <stdarg.h>
/* r5i r2: chiuveta liniilor GG_E_KEPLER, aceeași ca în gg_archive_activation.h (r5h), fără nimic din garda de arhive:
 * cel mult 16 linii pe proces, os_log public, fără fișier, fără alocare. */
static _Atomic unsigned gg_diag_count;
static void gg_diag(const char *fmt,...) {
    if (atomic_fetch_add_explicit(&gg_diag_count,1,memory_order_relaxed)>=16) return;
    char line[256]; va_list ap; va_start(ap,fmt); vsnprintf(line,sizeof line,fmt,ap); va_end(ap);
    os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"%{public}s",line);
}
#include "gg_kepler_activation.h"
/* r5j (14.12): GG-HAO-IDENTITY-AKS57 r1 — AppleKeyStore selector 57 (Apple Watch Unlock, GG-ISS-075); credit KGP / HAO-X299. */
#include "gg_aks57.h"
/* No LC_LOAD_WEAK_DYLIB of Metal adapter: only the legitimate, successful
 * graphics demand reaches the cached provider. Never use a disk fallback. */
static _Atomic(void *) gg_cache_handle;
static atomic_bool gg_archive_checked, gg_archive_noprov;   /* r5i: confirmarea gărzii adaptorului / providerul neadmis, notate o dată pe proces */

static atomic_bool gg_graphics_ready;
static _Atomic(pid_t) gg_graphics_pid;
static pthread_once_t gg_graphics_key_once=PTHREAD_ONCE_INIT;
static pthread_key_t gg_graphics_key;
static int gg_graphics_key_ok;
static void gg_graphics_key_init(void) { gg_graphics_key_ok=(pthread_key_create(&gg_graphics_key,NULL)==0); }

static bool gg_graphics_request(const char *path,int mode)
{
    if (!path || path[0] != '/' || (mode & RTLD_NOLOAD)) return false;
#ifdef GG_R5R1_TEST
    return !strcmp(path, GG_TEST_PROVIDER1) || !strcmp(path, GG_TEST_PROVIDER2) || !strcmp(path, GG_TEST_MISSING);
#else
    return !strcmp(path,"/System/Library/Frameworks/Metal.framework/Versions/A/Metal") ||
           !strcmp(path,"/System/Library/Frameworks/Metal.framework/Versions/Current/Metal") ||
           !strcmp(path,"/System/Library/Frameworks/Metal.framework/Metal") ||
           !strcmp(path,"/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver") ||
           !strcmp(path,"/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver");
#endif
}

/* Called only on a successful, explicit graphics provider request. R4R1 owns
 * all actual layout/UUID/IMP validation, and serializes and deduplicates its
 * hooks, including native WS admission. No second converter or swizzle here. */
/* r5b: the adapter's archive guard is live iff the current implementations of both guarded selectors resolve into
 * the same image as the admitted adapter's exported gg_metal_abi_status. Read-only; no swizzle here. */
static bool gg_r5_imp_in(const char *cls,const char *sel,const void *base)
{
    Class c=objc_lookUpClass(cls); Method m=c?class_getInstanceMethod(c,sel_registerName(sel)):NULL;
    IMP imp=m?method_getImplementation(m):NULL; Dl_info i;
    return imp && dladdr((const void *)imp,&i) && i.dli_fbase==base;
}
static bool gg_r5_adapter_guard_confirmed(void *h)
{
    void *st=h?dlsym(h,"gg_metal_abi_status"):NULL; Dl_info a;
    if (!st || !dladdr(st,&a) || !a.dli_fbase) return false;
    return gg_r5_imp_in("_MTLBinaryArchive","initWithOptions:device:url:error:",a.dli_fbase) &&
           gg_r5_imp_in("_MTLDevice","newBinaryArchiveWithDescriptor:error:",a.dli_fbase);
}

static void gg_graphics_admit(void)
{
    if (atomic_load_explicit(&gg_graphics_ready,memory_order_acquire) &&
        atomic_load_explicit(&gg_archive_checked,memory_order_acquire) &&
        atomic_load_explicit(&gg_kepler_state,memory_order_acquire)!=0) return;
    int saved_errno=errno;
    pid_t pid=getpid(), owner=0;
    (void)atomic_compare_exchange_strong_explicit(&gg_graphics_pid,&owner,pid,memory_order_acq_rel,memory_order_acquire);
    /* Inherited state is not a new process admission. A new exec resets it.
     * Do not acquire inherited adapter locks in a fork child. */
    if (atomic_load_explicit(&gg_graphics_pid,memory_order_acquire)!=pid) { errno=saved_errno; return; }
    if (pthread_once(&gg_graphics_key_once,gg_graphics_key_init)!=0 || !gg_graphics_key_ok ||
        pthread_getspecific(gg_graphics_key) || pthread_setspecific(gg_graphics_key,(void *)(uintptr_t)1)!=0) { errno=saved_errno; return; }
    /* The validated R4R1 converter has its own mutex and ready state. */
    void *h=atomic_load_explicit(&gg_cache_handle,memory_order_acquire);
    if (!h) {
        void *fresh=gg_cache_open();
        if (fresh) {
            void *empty=NULL;
            if (!atomic_compare_exchange_strong_explicit(&gg_cache_handle,&empty,fresh,memory_order_acq_rel,memory_order_acquire))
                dlclose(fresh);
            h=atomic_load_explicit(&gg_cache_handle,memory_order_acquire);
        }
    }
    if (h && gg_cache_admit(h))
        atomic_store_explicit(&gg_graphics_ready,true,memory_order_release);
    /* r5i (S9): the identity no longer installs its own archive guard copy. The G5 adapter (variant 2) installs the single
     * guard in its prepare(); the identity confirms it as in r5c and, if it is not confirmed, only records that once. */
    if (atomic_load_explicit(&gg_graphics_ready,memory_order_acquire)) {
        if (!atomic_exchange_explicit(&gg_archive_checked,true,memory_order_acq_rel) &&
            !(atomic_load_explicit(&gg_cache_variant,memory_order_acquire)==2 && gg_r5_adapter_guard_confirmed(h)))
            os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"GG_E_R5I_ARCHIVE unconfirmed variant=%d",
                             (int)atomic_load_explicit(&gg_cache_variant,memory_order_acquire));
    } else if (!atomic_exchange_explicit(&gg_archive_noprov,true,memory_order_acq_rel))
        os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"GG_E_R5I_ARCHIVE provider_not_admitted");
    /* KEPLER-R1: the validated framebuffer encoder, at this same boundary, after the converter and the
     * guard, under the same reentrancy key, once per process, before any device exists here. */
    if (atomic_load_explicit(&gg_graphics_ready,memory_order_acquire)) gg_kepler_admit();
    (void)pthread_setspecific(gg_graphics_key,NULL);
    errno=saved_errno;
}

static void *gg_native_open(const char *path,int mode)
{
    if (!gg_graphics_request(path,mode)) {
        /* A normal call frame here would change dyld's @loader_path/@rpath
         * resolution relative to HAO's original returned dlopen pointer. */
        __attribute__((musttail)) return dlopen(path,mode);
    }
    void *h=dlopen(path,mode); /* explicit absolute provider path */
    if (h) gg_graphics_admit();
    return h;
}

static hao_bundle_open_fn guest_open;
static hao_bundle_sym_fn guest_sym;
static hao_bundle_close_fn guest_close;
static hao_bundle_class_fn guest_class;
static hao_bundle_sym2_fn guest_sym2;
static hao_bundle_expand_fn guest_expand;
static hao_bundle_open2_fn guest_open2;
static atomic_bool enabled;
static hao_bundle_principal_fn guest_principal;
static Class (*principal_original)(id, SEL);
static pthread_once_t principal_once = PTHREAD_ONCE_INIT;
static char principal_key;

static Class bundle_principalClass(id receiver, SEL selector)
{
    Class answer = principal_original(receiver, selector);
    if (answer) return answer;
    answer = (Class)objc_getAssociatedObject(receiver, &principal_key);
    if (answer) return answer;
    hao_bundle_principal_fn lookup = __atomic_load_n(&guest_principal, __ATOMIC_ACQUIRE);
    if (!lookup) return Nil;
    id path = ((id (*)(id, SEL))objc_msgSend)(receiver, sel_registerName("executablePath"));
    const char *file = ((const char *(*)(id, SEL))objc_msgSend)(path, sel_registerName("fileSystemRepresentation"));
    answer = (Class)lookup(file);
    /* Guest bundle code and its registered classes remain resident. Never
     * cache nil: a later successful load can make the answer available. */
    if (answer) objc_setAssociatedObject(receiver, &principal_key, (id)answer, OBJC_ASSOCIATION_ASSIGN);
    return answer;
}
static void principal_install(void)
{
    Class cls = objc_getClass("NSBundle");
    SEL selector = sel_registerName("principalClass");
    Method method = class_getInstanceMethod(cls, selector);
    principal_original = (Class (*)(id, SEL))method_getImplementation(method);
    class_replaceMethod(cls, selector, (IMP)bundle_principalClass, method_getTypeEncoding(method));
    hao_identity_methods_changed();
}
static void principal_install_if_available(void)
{
    if (__atomic_load_n(&guest_principal, __ATOMIC_ACQUIRE) && objc_getClass("NSBundle"))
        pthread_once(&principal_once, principal_install);
}
void hao_identity_set_bundle_principal(hao_bundle_principal_fn lookup)
{
    __atomic_store_n(&guest_principal, lookup, __ATOMIC_RELEASE);
    principal_install_if_available();
}
static pthread_key_t error_key;
static pthread_once_t error_once = PTHREAD_ONCE_INIT;
struct error_state { int pending; char text[1024]; };
static void error_init(void) { pthread_key_create(&error_key, free); }
static struct error_state *error_state(void)
{
    pthread_once(&error_once, error_init);
    struct error_state *s = pthread_getspecific(error_key);
    if (!s) { s = calloc(1, sizeof *s); if (s) pthread_setspecific(error_key, s); }
    return s;
}
static void set_error(const char *text)
{
    struct error_state *s = error_state();
    if (s) { s->pending = text != NULL; if (text) snprintf(s->text, sizeof s->text, "%s", text); }
}
hao_real_dlopen_fn hao_identity_bundle_hooks(hao_bundle_open_fn o, hao_bundle_sym_fn s, hao_bundle_close_fn c, hao_bundle_class_fn i)
{
    guest_open = o; guest_sym = s; guest_close = c; guest_class = i;
    atomic_store_explicit(&enabled, true, memory_order_release);
    return gg_native_open; /* non-graphics paths tail-call real dlopen */
}
hao_real_dlopen_fn hao_identity_bundle_hooks2(hao_bundle_open2_fn o, hao_bundle_sym2_fn s, hao_bundle_close_fn c,
                                              hao_bundle_class_fn i, hao_bundle_expand_fn e)
{
    guest_open2 = o; guest_sym2 = s; guest_close = c; guest_class = i; guest_expand = e;
    atomic_store_explicit(&enabled, true, memory_order_release);
    return gg_native_open;
}
static void *bundle_dlopen_from(const char *path, int mode, const void *ra)
{
    if (!atomic_load_explicit(&enabled, memory_order_acquire)) return dlopen(path, mode);
    principal_install_if_available();
    /* dyld expands @rpath, @loader_path and @executable_path against its caller, which is this image: for a
     * guest caller the runtime expands them against the guest image that called (dyld's rules) */
    char expanded[1024];
    if (path && path[0] == '@' && guest_expand && guest_expand(path, ra, expanded, sizeof expanded) > 0)
        path = expanded;
    set_error(NULL);
    /* The runtime selects guest-owned ARM libraries before dyld can open their native slice.
     * An error from a selected guest image is final, including signature/library-validation failure. */
    char early[1024] = "";
    void *h = guest_open2 ? guest_open2(path, mode, ra, early, sizeof early) : NULL;
    if (h || early[0]) {
        if (!h) set_error(early);
        return h;
    }
    h = gg_native_open(path, mode);
    if (h || !path) return h;
    const char *native = dlerror();
    char original[1024], why[1024] = "";
    snprintf(original, sizeof original, "%s", native ? native : "dlopen failed");
    h = guest_open2 ? guest_open2(path, mode, NULL, why, sizeof why) : guest_open(path, mode, why, sizeof why);
    if (!h) set_error(why[0] ? why : original);
    else (void)dlerror();
    return h;
}
/* GG-HAO-CF-IDENTITY r3: a CoreFoundation that this dlopen loaded gets the guest's process path and name
 * before the caller uses it (process_identity.c, hao_identity_cf_late; one atomic load once done).
 * The caller's return address is taken here and passed on, as bundle_dlopen took it before. */
void hao_identity_cf_late(void) __attribute__((visibility("hidden")));
static void *bundle_dlopen(const char *path, int mode)
{
    void *h = bundle_dlopen_from(path, mode, __builtin_return_address(0));
    if (h) hao_identity_cf_late();
    return h;
}
static void *bundle_dlsym(void *handle, const char *name)
{
    if (!atomic_load_explicit(&enabled, memory_order_acquire)) return dlsym(handle, name);
    set_error(NULL);
    (void)dlerror();
    void *address = NULL;
    if (handle == RTLD_DEFAULT) {
        address = dlsym(handle, name);
        if (address) return address;
        if ((guest_sym2 ? guest_sym2(handle, name, __builtin_return_address(0), &address)
                        : guest_sym(handle, name, &address)) > 0) { (void)dlerror(); return address; }
        return NULL; /* preserve native lookup error */
    }
    int owned = guest_sym2 ? guest_sym2(handle, name, __builtin_return_address(0), &address) : guest_sym(handle, name, &address);
    if (owned < 0) return dlsym(handle, name);
    set_error(owned ? NULL : "dlsym: guest bundle symbol missing or untyped function export unsupported");
    return address;
}
static int bundle_dlclose(void *handle)
{
    if (!atomic_load_explicit(&enabled, memory_order_acquire)) return dlclose(handle);
    set_error(NULL);
    (void)dlerror();
    int owned = guest_close(handle);
    return owned < 0 ? dlclose(handle) : owned;
}

static char *bundle_dlerror(void)
{
    if (atomic_load_explicit(&enabled, memory_order_acquire)) {
        struct error_state *s = error_state();
        if (s && s->pending) { s->pending = 0; return s->text; }
    }
    return dlerror();
}
static const char *bundle_class_getImageName(Class cls)
{
    if (atomic_load_explicit(&enabled, memory_order_acquire)) {
        const char *path = guest_class(cls);
        if (path) return path;
    }
    return class_getImageName(cls);
}
__attribute__((used, section("__DATA,__interpose")))
static const struct { const void *replacement, *original; } interposers[] = {
    {(void *)bundle_dlopen, (void *)dlopen}, {(void *)bundle_dlsym, (void *)dlsym},
    {(void *)bundle_class_getImageName, (void *)class_getImageName},
    {(void *)bundle_dlclose, (void *)dlclose}, {(void *)bundle_dlerror, (void *)dlerror},
    {(void *)gg_aks_IOConnectCallMethod, (void *)IOConnectCallMethod},
};
const void *hao_bundle_original(const void *fn)
{
    for (size_t k = 0; k < sizeof interposers / sizeof *interposers; k++)
        if (interposers[k].replacement == fn) return interposers[k].original;
    return NULL;
}
