#ifndef GG_KEPLER_ACTIVATION_H
#define GG_KEPLER_ACTIVATION_H
/* GG-METAL-KEPLER-R1 — early activation of the validated Kepler framebuffer encoder from the identity.
 *
 * Evidence (E, 04.12, GG-E-Kepler-HAO-Cerere-20261204-145808): the encoder of R12 (Encoder.m, verbatim)
 * with the D lowerer (libmetal-framebuffer.dylib, sha256 50d01dad…) makes the RenderBox symbols visible
 * on the GT 650M only when it is registered before the first device enumeration (341/417 px), never
 * when registered late (0/0). The existing graphics boundary (gg_graphics_admit) runs right after a
 * successful dlopen of Metal or of a Metal driver, i.e. before any device exists in that process.
 *
 * This header adds no load-time work, no constructor and no link dependency to the identity: the encoder
 * lives in its own HAO library, next to this identity, and is opened with dlopen only here, once per
 * process, after the converter and the archive guard were admitted. Hooks are installed only on the
 * NVIDIA device class (NVMTLDevice) by the encoder itself; Intel is never touched. GG_KEPLER_DISABLE in the
 * environment of a process keeps the original behaviour for that process (kill switch, also honoured by
 * the encoder). No OCLP, PSP or Apple file is involved; no driver load command is added. */
#include <dlfcn.h>
#include <limits.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define GG_KEPLER_LIBRARY "libGGKeplerFramebuffer.dylib"

/* 0 = not attempted, 1 = in progress, 2 = armed, -1 = refused for this process (permanent). */
static _Atomic int gg_kepler_state;

/* The library must sit in the identity's own directory, be a regular file, not writable by group or
 * others, and belong to root or to the caller (root for /usr/lib/hao; the caller only for the private
 * test copy). The same rule is applied by the library to the lowerer next to it. */
static bool gg_kepler_file_ok(const char *path) {
    struct stat st;
    return lstat(path,&st)==0 && S_ISREG(st.st_mode) && (st.st_mode & 022)==0 &&
           (st.st_uid==0 || st.st_uid==geteuid()) && st.st_size>0 && st.st_size<8*1024*1024;
}

static void gg_kepler_admit(void) {
    int expected=0;
    if (!atomic_compare_exchange_strong_explicit(&gg_kepler_state,&expected,1,memory_order_acq_rel,memory_order_acquire)) return;
    if (getenv("GG_KEPLER_DISABLE")) {
        gg_diag("GG_E_KEPLER DISABLED env=GG_KEPLER_DISABLE");
        atomic_store_explicit(&gg_kepler_state,-1,memory_order_release);
        return;
    }
    Dl_info self={0};
    char dir[PATH_MAX], path[PATH_MAX];
    const char *slash=NULL;
    if (!dladdr((const void *)gg_kepler_admit,&self) || !self.dli_fname || !(slash=strrchr(self.dli_fname,'/')) ||
        (size_t)(slash-self.dli_fname)>=sizeof dir) {
        gg_diag("GG_E_KEPLER REFUSED reason=identity_path");
        atomic_store_explicit(&gg_kepler_state,-1,memory_order_release);
        return;
    }
    memcpy(dir,self.dli_fname,(size_t)(slash-self.dli_fname)); dir[slash-self.dli_fname]=0;
    if (snprintf(path,sizeof path,"%s/%s",dir,GG_KEPLER_LIBRARY)>=(int)sizeof path || !gg_kepler_file_ok(path)) {
        gg_diag("GG_E_KEPLER REFUSED reason=library_missing_or_unsafe dir=%s",dir);
        atomic_store_explicit(&gg_kepler_state,-1,memory_order_release);
        return;
    }
    void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
    if (!h) {
        const char *e=dlerror();
        gg_diag("GG_E_KEPLER REFUSED reason=open %s",e?e:"?");
        atomic_store_explicit(&gg_kepler_state,-1,memory_order_release);
        return;
    }
    int (*arm)(const char *)=(int (*)(const char *))dlsym(h,"gg_hao_kepler_arm");
    int r=arm ? arm(dir) : -9;
    gg_diag("GG_E_KEPLER ADMISSION armed=%d result=%d",r==0,r);
    /* The library stays mapped: its hooks may already be registered with the runtime. */
    atomic_store_explicit(&gg_kepler_state,r==0?2:-1,memory_order_release);
}
#endif
