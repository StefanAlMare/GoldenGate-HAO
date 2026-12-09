#ifndef GG_KEPLER_NATIVE_ADMIT_H
#define GG_KEPLER_NATIVE_ADMIT_H
/* GG-KEPLER-NATIVE-ADMIT r1 (GG-ISS-023, GG-SECAGENT-R1 §4) — Kepler admission from the common adapter.
 * The Kepler encoder (libGGKeplerFramebuffer, K1f) was armed only by the HAO identity, so native processes that get
 * their Metal device through the cache slots (SecurityAgent, Safari, UI services) never armed it: RenderBox shaders
 * with air.render_target fail on the GT 650M ("Compiler failed to build request"). Here the same admission runs from
 * the adapter's device gate, after prepare() (converter + archive guard + GLPIN) and before the first enumeration.
 * Same rules as the identity (gg_kepler_activation.h): the library sits in the adapter's own directory (dladdr;
 * /usr/lib/hao when the cache image is not registered), regular file, not writable by group/others, owner root or
 * the caller; gg_hao_kepler_arm() is idempotent (CAS), so HAO processes already armed by the identity are a no-op.
 * GG_KEPLER_DISABLE keeps the original behaviour (kill switch). WindowServer is excluded (its device comes through
 * SkyLight + ingress; nothing changes there). Runs only on a real device request, never at image load. */
#include <dlfcn.h>
#include <limits.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define GG_KNA_LIBRARY "libGGKeplerFramebuffer.dylib"
#define GG_KNA_DEFAULT_DIR "/usr/lib/hao"

static _Atomic int gg_kna_state; /* 0 not attempted, 1 in progress, 2 armed, -1 refused/excluded (permanent) */

static bool gg_kna_file_ok(const char *path) {
    struct stat st;
    return lstat(path,&st)==0 && S_ISREG(st.st_mode) && (st.st_mode & 022)==0 &&
           (st.st_uid==0 || st.st_uid==geteuid()) && st.st_size>0 && st.st_size<8*1024*1024;
}

__attribute__((visibility("hidden"))) void gg_metal_abi_kepler_admit(void) {
    int expected=0;
    if (!atomic_compare_exchange_strong(&gg_kna_state,&expected,1)) return;
    const char *prog=getprogname();
    if (getenv("GG_KEPLER_DISABLE")) {
        gg_diag("GG_E_KEPLER_NATIVE DISABLED env=GG_KEPLER_DISABLE process=%s",prog?prog:"?");
        atomic_store(&gg_kna_state,-1); return;
    }
    if (prog && !strcmp(prog,"WindowServer")) {
        gg_diag("GG_E_KEPLER_NATIVE SKIPPED process=WindowServer");
        atomic_store(&gg_kna_state,-1); return;
    }
    Dl_info self={0};
    char dir[PATH_MAX], path[PATH_MAX];
    const char *slash=NULL;
    if (dladdr((const void *)gg_metal_abi_kepler_admit,&self) && self.dli_fname && (slash=strrchr(self.dli_fname,'/')) &&
        (size_t)(slash-self.dli_fname)<sizeof dir) {
        memcpy(dir,self.dli_fname,(size_t)(slash-self.dli_fname)); dir[slash-self.dli_fname]=0;
    } else {
        snprintf(dir,sizeof dir,"%s",GG_KNA_DEFAULT_DIR);
    }
    if (snprintf(path,sizeof path,"%s/%s",dir,GG_KNA_LIBRARY)>=(int)sizeof path || !gg_kna_file_ok(path)) {
        gg_diag("GG_E_KEPLER_NATIVE REFUSED reason=library_missing_or_unsafe dir=%s process=%s",dir,prog?prog:"?");
        atomic_store(&gg_kna_state,-1); return;
    }
    void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
    if (!h) {
        const char *e=dlerror();
        gg_diag("GG_E_KEPLER_NATIVE REFUSED reason=open %s process=%s",e?e:"?",prog?prog:"?");
        atomic_store(&gg_kna_state,-1); return;
    }
    int (*arm)(const char *)=(int (*)(const char *))dlsym(h,"gg_hao_kepler_arm");
    int r=arm ? arm(dir) : -9;
    gg_diag("GG_E_KEPLER_NATIVE ADMISSION armed=%d result=%d process=%s dir=%s",r==0,r,prog?prog:"?",dir);
    /* The library stays mapped: its hooks may already be registered with the runtime. */
    atomic_store(&gg_kna_state,r==0?2:-1);
}
#endif
