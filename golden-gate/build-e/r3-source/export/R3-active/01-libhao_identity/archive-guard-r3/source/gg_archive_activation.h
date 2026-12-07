#ifndef GG_ARCHIVE_ACTIVATION_H
#define GG_ARCHIVE_ACTIVATION_H
/* GG-METAL-ARCHIVE-R3 — activation of the validated R2.1 Binary Archive guard from the identity.
 *
 * The guard itself (archive_guard.h, archive_policy.h, signature.h) is included byte-identical to the
 * R2.1 candidate. This header only supplies what the guard expects from its host: the provider
 * identities, the owner()/legacy() helpers (lines copied verbatim from the active adapter source),
 * and a bounded diagnostic sink. Nothing runs at load time: no constructor, no Metal/ObjC call, no
 * dependency beyond libobjc and libSystem. gg_archive_admit() is called only from the existing graphics
 * boundary (gg_graphics_admit), after a graphics provider dlopen succeeded and under its reentrancy key. */
#include <stddef.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <inttypes.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdatomic.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <mach-o/loader.h>
#include <mach/machine.h>
#include <os/log.h>

/* ---- verbatim from adapter.m of the active R7R2R3 adapter (lines 20-25, 29-37, 43) ---- */
static const unsigned char metal_uuid[16]={0x48,0xf1,0x71,0xcd,0xfa,0xce,0x36,0xbc,0xb4,0x93,0x35,0xd0,0x97,0x29,0x95,0x2e};
static const unsigned char intel_uuid[16]={0xd5,0xce,0x00,0x08,0xca,0xe6,0x34,0xe9,0x90,0xe3,0x7f,0x28,0xf9,0x89,0xa2,0xcb};
static const unsigned char nvidia_uuid[16]={0x8e,0xca,0x20,0xa6,0xe8,0xbc,0x35,0x89,0xa3,0x28,0xdc,0x87,0xb4,0x62,0xf4,0xbc};
static const char *metal_path="/System/Library/Frameworks/Metal.framework/Versions/A/Metal";
static const char *intel_path="/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver";
static const char *nvidia_path="/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver";
static bool uuid_at(const struct mach_header_64 *h,const unsigned char *want){
 if(!h||h->magic!=MH_MAGIC_64||h->cputype!=CPU_TYPE_X86_64||h->ncmds>4096||h->sizeofcmds>1048576)return false;
 const unsigned char *p=(const void *)(h+1),*end=p+h->sizeofcmds;
 for(uint32_t i=0;i<h->ncmds;i++){if((size_t)(end-p)<8)return false;const struct load_command *lc=(const void*)p;if(lc->cmdsize<8||lc->cmdsize>(size_t)(end-p))return false;if(lc->cmd==LC_UUID&&lc->cmdsize>=sizeof(struct uuid_command))return !memcmp(((const struct uuid_command*)lc)->uuid,want,16);p+=lc->cmdsize;}return false;
}
static const char *basename_of(const char *s){const char *q=s?strrchr(s,'/'):NULL;return q?q+1:(s?s:"");}
static bool owner(const void *p,const char *path,const unsigned char *uuid){
 Dl_info d={0};return p&&dladdr(p,&d)&&d.dli_fname&&!strcmp(basename_of(d.dli_fname),basename_of(path))&&uuid_at(d.dli_fbase,uuid);
}
static bool legacy(const void *p){return owner(p,intel_path,intel_uuid)||owner(p,nvidia_path,nvidia_uuid);}
/* ---- end of verbatim block ---- */

/* Bounded sink for the guard's own GG_E_R2_ARCHIVE lines (same text as in the R2.1 adapter): at most 16
 * lines per process, each through os_log (public) so they can be read with `log show`. No file, no
 * crash-info section, no allocation. */
static _Atomic unsigned gg_diag_count;
static void gg_diag(const char *fmt,...) {
    if (atomic_fetch_add_explicit(&gg_diag_count,1,memory_order_relaxed)>=16) return;
    char line[256]; va_list ap; va_start(ap,fmt); vsnprintf(line,sizeof line,fmt,ap); va_end(ap);
    os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"%{public}s",line);
}

/* Production gate: R2.1 plus "non-empty" (see archive_guard.h). -DGG_ARCHIVE_GATE_NONEMPTY=0 builds the R2.1 gate for tests. */
#ifndef GG_ARCHIVE_GATE_NONEMPTY
#define GG_ARCHIVE_GATE_NONEMPTY 1
#endif
#include "archive_guard.h"

static pthread_mutex_t gg_archive_lock=PTHREAD_MUTEX_INITIALIZER;
static atomic_bool gg_archive_ready;
static _Atomic unsigned gg_archive_attempts;

/* Install the guard (both hooks) once Metal's classes exist. Idempotent: gg_archive_install_one/_init
 * return early when the hook is already in place, and the mutex serializes concurrent admissions so the
 * original IMP is read and replaced exactly once. A bounded number of attempts is made, so a Metal that
 * lacks either class or has another signature is refused permanently and silently after the diagnostics. */
static void gg_archive_admit(void) {
    if (atomic_load_explicit(&gg_archive_ready,memory_order_acquire)) return;
    if (atomic_fetch_add_explicit(&gg_archive_attempts,1,memory_order_relaxed)>=8) return;
    pthread_mutex_lock(&gg_archive_lock);
    if (!atomic_load_explicit(&gg_archive_ready,memory_order_acquire)) {
        unsigned n=gg_archive_install();
        if ((n&3)==3) atomic_store_explicit(&gg_archive_ready,true,memory_order_release);
    }
    pthread_mutex_unlock(&gg_archive_lock);
}
#endif
