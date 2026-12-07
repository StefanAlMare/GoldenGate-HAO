// GG-WS-CA-DISPLAY-GUARD r2 — translation unit of libGGMetalABIIngress (HAO), for GG-ISS-025 / GG-ISSUE-45
// (WindowServer SIGSEGV at 0x100 when a client starts the camera: FaceTime, Photo Booth, any CMIO client).
// Proven chain (R4, R7, R8, R9; QuartzCore 185CE95A, build 26B131):
//   SkyLight __MetalCompositeLayer_block_invoke passes a C callback struct (first word = &SkyLight`quartzcore_vtable)
//   to CARenderOGLRenderDisplayWithOptions; QuartzCore wraps it in (anonymous namespace)::VTableDisplay.
//   VTableDisplay::native_display() (vtable slot 0x10) returns that raw C struct by design.
//   CA::OGL::prepare_one_filter+2020 calls native_display() and at +2034 calls virtual slot 0x3f0 on the result as
//   if it were a C++ display object -> reads 0x100 from SkyLight __bss -> jumps to 0x100.
//   QuartzCore already handles NULL there (je +2088 = "display capability false": filter condition 0).
// Contract guard (r2):
//   * every caller: a real C++ object (vptr in a const segment, slot 0x3f0 in __TEXT) passes unchanged;
//   * a non-C++ result is replaced by NULL ONLY for call sites proven to dereference it as C++ (table below,
//     verified byte-for-byte at install); every other caller keeps the raw struct, exactly as natively, and the
//     first unknown caller is logged with its offset so a new site can be qualified, never guessed.
// Activation (r1 used dispatch_async: that would make WindowServer multithreaded before SLXServer and silently
// disable the ingress' classic-scheduler selection, which requires a single-threaded main thread):
//   * only inside WindowServer 53B401F5; dyld add-image notification; QuartzCore identified by LC_UUID only;
//   * install is synchronous inside the notification: no dlsym, no dladdr, no logging, no thread, no allocation;
//   * status is logged after registration (constructor) or on the first guarded call.
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach/mach.h>
#include <dlfcn.h>
#include <os/log.h>
#include <stdatomic.h>
#include <stdint.h>
#include <string.h>

#ifndef GG_WS_PATH
#include "gg_ws_profile.h"
#endif
static const unsigned char gg_qc_uuid[16]={0x18,0x5c,0xe9,0x5a,0xbf,0x48,0x3f,0x58,0xa0,0x8a,0x8d,0xc4,0xe5,0x25,0x8b,0x94};
/* Header-relative offsets in QuartzCore 185CE95A (unslid header 0x7ff810edd000). */
#define GG_FN_OFF      0x21f1ffu   /* CARenderOGLRenderDisplayWithOptions (0x7ff8110fc1ff) */
#define GG_LEAQ_OFF    82u         /* leaq VTableDisplay vtable(%rip),%rdx */
#define GG_ND_DELTA    (0x7ff8110fc742u-0x7ff8110fc1ffu)  /* VTableDisplay::native_display */
#define GG_GS_DELTA    (0x7ff8110fc74cu-0x7ff8110fc1ffu)  /* VTableDisplay::get_surface */
#define GG_SLOT        2           /* byte 0x10 */
#define GG_PROBE_SLOT  0x3f0u
static const uint32_t gg_sites[]={0x1cd2e1u};  /* return address of prepare_one_filter+2020 (0x7ff8110aa2e1) */
#define GG_NSITES (sizeof(gg_sites)/sizeof(gg_sites[0]))
/* bytes around each site: callq *0x10(%rax) ; testq %rax,%rax ; je ; movq (%rax),%rcx ; movq %rax,%rdi ; callq *0x3f0(%rcx) */
static const unsigned char gg_site_before[3]={0xff,0x50,0x10};
static const unsigned char gg_site_after[3]={0x48,0x85,0xc0};
static const unsigned char gg_site_deref[9]={0x48,0x8b,0x08,0x48,0x89,0xc7,0xff,0x91,0xf0};

typedef void *(*gg_nd_fn)(const void *);
static _Atomic(gg_nd_fn) gg_nd_orig;
static _Atomic int gg_state;          /* 0 not tried, 1 installed, <0 refused (reason code) */
static _Atomic int gg_reported;
static uintptr_t gg_qc_base;
static uintptr_t gg_site_abs[GG_NSITES];
static _Atomic unsigned long gg_nulled,gg_passed,gg_raw_other;
static _Atomic uintptr_t gg_bad_vptr,gg_good_vptr,gg_first_other;
__attribute__((used)) static void **gg_vt;

static int gg_uuid(const struct mach_header_64 *h,const unsigned char *want){
    if(!h||h->magic!=MH_MAGIC_64||h->cputype!=CPU_TYPE_X86_64||h->ncmds>4096||h->sizeofcmds>1048576)return 0;
    const unsigned char *p=(const void*)(h+1),*end=p+h->sizeofcmds;
    for(uint32_t i=0;i<h->ncmds;i++){if((size_t)(end-p)<8)return 0;const struct load_command *lc=(const void*)p;
        if(lc->cmdsize<8||lc->cmdsize>(size_t)(end-p))return 0;
        if(lc->cmd==LC_UUID&&lc->cmdsize>=sizeof(struct uuid_command))return !memcmp(((const struct uuid_command*)lc)->uuid,want,16);
        p+=lc->cmdsize;}
    return 0;
}
static const char *gg_segment(const void *hdr,uintptr_t a,uintptr_t *lo,uintptr_t *hi){
    const struct mach_header_64 *h=hdr;if(!h||h->magic!=MH_MAGIC_64)return NULL;
    intptr_t slide=0;const unsigned char *p=(const void*)(h+1);
    for(uint32_t i=0;i<h->ncmds;i++){const struct load_command *lc=(const void*)p;
        if(lc->cmd==LC_SEGMENT_64){const struct segment_command_64 *s=(const void*)lc;
            if(!strcmp(s->segname,"__TEXT"))slide=(intptr_t)((uintptr_t)h-(uintptr_t)s->vmaddr);}
        p+=lc->cmdsize;}
    p=(const void*)(h+1);
    for(uint32_t i=0;i<h->ncmds;i++){const struct load_command *lc=(const void*)p;
        if(lc->cmd==LC_SEGMENT_64){const struct segment_command_64 *s=(const void*)lc;
            uintptr_t b=(uintptr_t)s->vmaddr+(uintptr_t)slide,e=b+(uintptr_t)s->vmsize;
            if(a>=b&&a<e){*lo=b;*hi=e;return s->segname;}}
        p+=lc->cmdsize;}
    return NULL;
}
/* real C++ object: vptr in a const segment of a loaded image, vptr+0x3f0 inside it, target in __TEXT */
static int gg_cpp_object(const void *o){
    uintptr_t vptr=*(const uintptr_t*)o;
    if(!vptr)return 0;
    if(vptr==atomic_load_explicit(&gg_good_vptr,memory_order_relaxed))return 1;
    if(vptr==atomic_load_explicit(&gg_bad_vptr,memory_order_relaxed))return 0;
    int ok=0;Dl_info d;uintptr_t lo,hi;
    if(dladdr((const void*)vptr,&d)&&d.dli_fbase){
        const char *seg=gg_segment(d.dli_fbase,vptr,&lo,&hi);
        if(seg&&(!strcmp(seg,"__DATA_CONST")||!strcmp(seg,"__AUTH_CONST")||!strcmp(seg,"__TEXT"))&&vptr+GG_PROBE_SLOT+8<=hi){
            const void *fn=*(const void *const*)(vptr+GG_PROBE_SLOT);Dl_info f;
            if(fn&&dladdr(fn,&f)&&f.dli_fbase){seg=gg_segment(f.dli_fbase,(uintptr_t)fn,&lo,&hi);ok=seg&&!strcmp(seg,"__TEXT");}
        }
    }
    atomic_store_explicit(ok?&gg_good_vptr:&gg_bad_vptr,vptr,memory_order_relaxed);
    return ok;
}
static void gg_report(void){
    if(atomic_exchange(&gg_reported,1))return;
    int st=atomic_load(&gg_state);
    if(st==1)os_log(OS_LOG_DEFAULT,"GG_WS_CA_DISPLAY_GUARD INSTALLED r2 (QuartzCore 185CE95A, %{public}u verified site(s))",(unsigned)GG_NSITES);
    else if(st<0)os_log(OS_LOG_DEFAULT,"GG_WS_CA_DISPLAY_GUARD REFUSED r2 code %{public}d (no change)",st);
    else atomic_store(&gg_reported,0);
}
static int gg_site(uintptr_t ra){for(unsigned i=0;i<GG_NSITES;i++)if(gg_site_abs[i]==ra)return 1;return 0;}
static void *gg_resolve(const void *self,uintptr_t ra){
    gg_nd_fn o=atomic_load_explicit(&gg_nd_orig,memory_order_acquire);
    void *r=o(self);
    if(!atomic_load_explicit(&gg_reported,memory_order_relaxed))gg_report();
    if(!r||gg_cpp_object(r)){atomic_fetch_add_explicit(&gg_passed,1,memory_order_relaxed);return r;}
    if(gg_site(ra)){
        if(atomic_fetch_add_explicit(&gg_nulled,1,memory_order_relaxed)==0)
            os_log(OS_LOG_DEFAULT,"GG_WS_CA_DISPLAY_GUARD NULLED native_display at prepare_one_filter (C callback struct, GG-ISS-025)");
        return NULL;
    }
    atomic_fetch_add_explicit(&gg_raw_other,1,memory_order_relaxed);
    uintptr_t none=0;
    if(atomic_compare_exchange_strong(&gg_first_other,&none,ra))
        os_log(OS_LOG_DEFAULT,"GG_WS_CA_DISPLAY_GUARD raw struct kept for caller QuartzCore+0x%{public}lx (not a verified site)",(unsigned long)(ra-gg_qc_base));
    return r;
}
__attribute__((noinline)) static void *gg_native_display_guard(const void *self){
    return gg_resolve(self,(uintptr_t)__builtin_return_address(0));
}
static int gg_write_ptr(void **slot,void *val){
    vm_address_t page=(vm_address_t)slot&~(vm_address_t)(vm_page_size-1);
    if(vm_protect(mach_task_self(),page,vm_page_size,0,VM_PROT_READ|VM_PROT_WRITE|VM_PROT_COPY)!=KERN_SUCCESS)return 0;
    *slot=val;
    vm_protect(mach_task_self(),page,vm_page_size,0,VM_PROT_READ);
    return *slot==val;
}
/* Synchronous and lock-free with respect to dyld: pure memory reads + one vm_protect'ed pointer store. */
static int gg_install_at(const struct mach_header_64 *qc){
    int expected=0;
    if(!atomic_compare_exchange_strong(&gg_state,&expected,2))return atomic_load(&gg_state);
    int st;
    const unsigned char *fn=(const unsigned char*)qc+GG_FN_OFF,*ip=fn+GG_LEAQ_OFF;
    if(ip[0]!=0x48||ip[1]!=0x8d||ip[2]!=0x15){st=-2;goto out;}
    int32_t rel;memcpy(&rel,ip+3,4);void **vt=(void**)(ip+7+rel);
    if(vt[-2]!=NULL){st=-3;goto out;}
    if(vt[GG_SLOT]!=(void*)(fn+GG_ND_DELTA)||vt[GG_SLOT+1]!=(void*)(fn+GG_GS_DELTA)){st=-4;goto out;}
    for(unsigned i=0;i<GG_NSITES;i++){const unsigned char *s=(const unsigned char*)qc+gg_sites[i];
        if(memcmp(s-3,gg_site_before,3)||memcmp(s,gg_site_after,3)||memcmp(s+5,gg_site_deref,9)){st=-5;goto out;}
        gg_site_abs[i]=(uintptr_t)s;}
    gg_qc_base=(uintptr_t)qc;
    atomic_store_explicit(&gg_nd_orig,(gg_nd_fn)vt[GG_SLOT],memory_order_release);
    if(!gg_write_ptr(&vt[GG_SLOT],(void*)gg_native_display_guard)){st=-6;goto out;}
    gg_vt=vt;st=1;
out:atomic_store(&gg_state,st);return st;
}
static void gg_on_image(const struct mach_header *mh,intptr_t slide){
    (void)slide;if(atomic_load_explicit(&gg_state,memory_order_relaxed))return;
    if(gg_uuid((const struct mach_header_64*)mh,gg_qc_uuid))gg_install_at((const struct mach_header_64*)mh);
}

#ifdef GG_WSG_FIXTURE
/* private fixture hooks (never built into the shipped ingress) */
int gg_wsg_fixture_install(const void *qc){return gg_install_at(qc);}
void gg_wsg_fixture_register(void){_dyld_register_func_for_add_image(gg_on_image);}
int gg_wsg_state(void){return atomic_load(&gg_state);}
void **gg_wsg_vtable(void){return gg_vt;}
void gg_wsg_fixture_add_site(uintptr_t ra){gg_site_abs[0]=ra;}
uintptr_t gg_wsg_first_other(void){return atomic_load(&gg_first_other);}
unsigned long gg_wsg_nulled(void){return atomic_load(&gg_nulled);}
unsigned long gg_wsg_passed(void){return atomic_load(&gg_passed);}
unsigned long gg_wsg_raw_other(void){return atomic_load(&gg_raw_other);}
#else
__attribute__((constructor)) static void gg_ws_display_guard_ctor(void){
    const struct mach_header_64 *h=(const void*)_dyld_get_image_header(0);const char *p=_dyld_get_image_name(0);
    if(!p||strcmp(p,GG_WS_PATH)||!gg_uuid(h,gg_ws_uuid))return;          /* silent outside WindowServer 53B401F5 */
    _dyld_register_func_for_add_image(gg_on_image);                       /* runs now for loaded images, later for new ones */
    gg_report();                                                           /* outside dyld's notifier: safe to log */
}
#endif
