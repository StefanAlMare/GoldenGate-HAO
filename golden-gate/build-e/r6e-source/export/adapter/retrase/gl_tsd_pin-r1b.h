#ifndef GG_GL_TSD_PIN_H
#define GG_GL_TSD_PIN_H
/* GG-LEGACY-GL-TSD-PIN r1b — systemic guard for GG-ISS-028 / GG-ISS-043 (family GG-LEGACY-GPU-CONTRACT).
 *
 * Proven defect (R14/R15, 07.12): the legacy GPU user-space drivers (PSP) register pthread keys WITH a
 * destructor (GeForceGLDriver+0x27172d key 265, libclh+0x62a020 key 264) and never delete them when their
 * image is unloaded. Once the image is gone, the next thread exit runs the dead destructor:
 * SIGSEGV in _pthread_tsd_cleanup (cmio.registerassistantservice, 10 reports 07–08.12). On 08.12 the crash
 * during a Photo Booth session made the restarted service reload a stale "camera active" record
 * (crash recovery) => green Video icon left in the menu bar (GG-ISS-043).
 *
 * Guard: the GL/CL drivers are never unloaded. r1b scope (narrowed after the R5 review, 08.12): only images
 * that are NOT in the dyld shared cache and are either (a) a GL or CL driver bundle in /System/Library/Extensions
 * (executable name ending in GLDriver or CLDriver: GeForceGLDriver, AppleIntelHD4000GraphicsGLDriver, ...),
 * (b) libclh.dylib, or (c) any image of OpenGL.framework / OpenCL.framework. Metal drivers, AIR plugins,
 * video decoders and every other bundle are NOT touched (no interaction with BUFCOH / ISS-035 or WindowServer).
 * They are marked RTLD_NODELETE as soon as they are loaded (and those already loaded at install time).
 * A pinned image keeps its destructor code mapped, so a key left behind stays valid; nothing else changes
 * (no hook, no result changed, no Apple/OCLP/PSP file touched). Cost: the driver stays mapped after its
 * last context, as it does in any process that keeps a GL context alive.
 *
 * Coverage: carried by the common adapter (libGGMetalABI), installed from gg_metal_abi_prepare(), i.e. in
 * every native process that asks for a Metal device (__interpose MTLCreateSystemDefaultDevice /
 * MTLCopyAllDevices) and in every HAO process (gg_cache_admit -> prepare). Installed BEFORE the ABI
 * admission, so it is active even where the descriptor adapter refuses. Kill switch: GG_GLPIN_DISABLE.
 *
 * dyld rule: no dlopen/dladdr inside the add-image notifier (dyld lock). The notifier only queues the
 * header; a private serial queue does the lookup and the RTLD_NOLOAD|RTLD_NODELETE mark. If the image was
 * already unloaded in between, dladdr fails and nothing happens. */
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>

#ifndef MH_DYLIB_IN_CACHE
#define MH_DYLIB_IN_CACHE 0x80000000u
#endif

static dispatch_queue_t gg_glpin_queue;
static _Atomic unsigned gg_glpin_count;
static pthread_once_t gg_glpin_once = PTHREAD_ONCE_INIT;

static int gg_glpin_suffix(const char *p, const char *suf) {
    size_t n = strlen(p), m = strlen(suf);
    return n >= m && !strcmp(p + n - m, suf);
}

static int gg_glpin_tree(const char *p) {
    static const char ext[] = "/System/Library/Extensions/";
    static const char gl[] = "/System/Library/Frameworks/OpenGL.framework/";
    static const char cl[] = "/System/Library/Frameworks/OpenCL.framework/";
    const char *base = strrchr(p, '/');
    base = base ? base + 1 : p;
    if (!strncmp(p, gl, sizeof gl - 1) || !strncmp(p, cl, sizeof cl - 1)) return 1;
    if (!strcmp(base, "libclh.dylib")) return 1;
    return !strncmp(p, ext, sizeof ext - 1) && strstr(p, ".bundle/Contents/MacOS/") &&
           (gg_glpin_suffix(base, "GLDriver") || gg_glpin_suffix(base, "CLDriver"));
}

static void gg_glpin_work(void *ctx) {
    const struct mach_header *mh = (const struct mach_header *)ctx;
    Dl_info d = {0};
    if (!dladdr(mh, &d) || !d.dli_fname || d.dli_fbase != (void *)mh || !gg_glpin_tree(d.dli_fname)) return;
    void *h = dlopen(d.dli_fname, RTLD_LAZY | RTLD_NOLOAD | RTLD_NODELETE);
    if (!h) { gg_diag("GG_E_GLPIN REFUSED noload path=%s", d.dli_fname); return; }
    /* The handle is kept on purpose: together with RTLD_NODELETE the image can never be unloaded. */
    if (atomic_fetch_add(&gg_glpin_count, 1) < 24) gg_diag("GG_E_GLPIN PINNED path=%s", d.dli_fname);
}

static void gg_glpin_added(const struct mach_header *mh, intptr_t slide) {
    (void)slide;
    if (!mh || (mh->flags & MH_DYLIB_IN_CACHE) || (mh->filetype != MH_BUNDLE && mh->filetype != MH_DYLIB)) return;
    dispatch_async_f(gg_glpin_queue, (void *)mh, gg_glpin_work);
}

static void gg_glpin_init(void) {
    if (getenv("GG_GLPIN_DISABLE")) { gg_diag("GG_E_GLPIN DISABLED env=GG_GLPIN_DISABLE"); return; }
    gg_glpin_queue = dispatch_queue_create("gg.glpin", DISPATCH_QUEUE_SERIAL);
    if (!gg_glpin_queue) { gg_diag("GG_E_GLPIN REFUSED queue"); return; }
    _dyld_register_func_for_add_image(gg_glpin_added); /* also replays the images already loaded */
    gg_diag("GG_E_GLPIN INSTALLED");
}

static void gg_glpin_install(void) { (void)pthread_once(&gg_glpin_once, gg_glpin_init); }
#endif
