// GG-WS-CA-DISPLAY-GUARD r1 — HAO-owned guard for GG-ISS-025 (WindowServer SIGSEGV at 0x100, FaceTime camera).
// Proven chain (R4, R7, R8, QuartzCore 185CE95A / build 26B131):
//   SkyLight __MetalCompositeLayer_block_invoke passes a C callback struct (first word = &SkyLight`quartzcore_vtable)
//   to CARenderOGLRenderDisplayWithOptions; QuartzCore wraps it in (anonymous namespace)::VTableDisplay and stores
//   it at Context+0x280. VTableDisplay::native_display() (vtable slot 0x10) returns that raw C struct.
//   CA::OGL::prepare_one_filter treats native_display() as a C++ object and calls its virtual slot 0x3f0 -> 0x100.
// Guard (systemic, every caller of VTableDisplay::native_display): the result is passed through only when it is a
// real C++ object (vtable pointer in a read-only const segment of a loaded image, slot 0x3f0 pointing into __TEXT).
// Otherwise NULL, which QuartzCore already handles (prepare_one_filter je +2088: capability = false).
// Nothing is guessed: QuartzCore UUID, the leaq at CARenderOGLRenderDisplayWithOptions+82, the vtable header and
// the two neighbouring slots are verified before one pointer is swapped; any mismatch = no change, logged.
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach/mach.h>
#include <os/log.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <string.h>

#define GG_QC_PATH "/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore"
#define GG_WS_PATH "/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer"
static const unsigned char gg_qc_uuid[16]={0x18,0x5c,0xe9,0x5a,0xbf,0x48,0x3f,0x58,0xa0,0x8a,0x8d,0xc4,0xe5,0x25,0x8b,0x94};
#ifndef GG_WSG_FIXTURE
static const unsigned char gg_ws_uuid[16]={0x53,0xb4,0x01,0xf5,0x05,0x5f,0x30,0x30,0xa0,0x0b,0x1c,0xe9,0x1d,0xa4,0xa1,0x9c};
#endif
// Static layout (unslid, QuartzCore 185CE95A): CARenderOGLRenderDisplayWithOptions 0x7ff8110fc1ff,
// VTableDisplay::native_display 0x7ff8110fc742, ::get_surface 0x7ff8110fc74c, vtable 0x7ff841053670 (+16 address point).
#define GG_LEAQ_OFF 82
#define GG_NATIVE_DISPLAY_DELTA (0x7ff8110fc742-0x7ff8110fc1ff)
#define GG_GET_SURFACE_DELTA (0x7ff8110fc74c-0x7ff8110fc1ff)
#define GG_SLOT 2              /* byte offset 0x10 */
#define GG_PROBE_SLOT 0x3f0    /* the virtual call prepare_one_filter makes on the result */

typedef void *(*gg_nd_fn)(const void *);
static _Atomic(gg_nd_fn) gg_nd_orig;
static _Atomic int gg_state;   /* 0 = not tried, 1 = installed, -1 = refused */
static _Atomic unsigned long gg_nulled, gg_passed;
static void **gg_vt;           /* VTableDisplay address point (exposed to the fixture) */

static void gg_log(const char *s){os_log(OS_LOG_DEFAULT,"GG_WS_CA_DISPLAY_GUARD %{public}s",s);}

static const struct mach_header_64 *gg_image(const char *path,intptr_t *slide){
    for(uint32_t i=0,n=_dyld_image_count();i<n;i++){const char *p=_dyld_get_image_name(i);
        if(p&&!strcmp(p,path)){*slide=_dyld_get_image_vmaddr_slide(i);return (const void*)_dyld_get_image_header(i);}}
    return NULL;
}
static int gg_uuid(const struct mach_header_64 *h,const unsigned char *want){
    if(!h||h->magic!=MH_MAGIC_64||h->cputype!=CPU_TYPE_X86_64||h->ncmds>4096||h->sizeofcmds>1048576)return 0;
    const unsigned char *p=(const void*)(h+1),*end=p+h->sizeofcmds;
    for(uint32_t i=0;i<h->ncmds;i++){if((size_t)(end-p)<8)return 0;const struct load_command *lc=(const void*)p;
        if(lc->cmdsize<8||lc->cmdsize>(size_t)(end-p))return 0;
        if(lc->cmd==LC_UUID&&lc->cmdsize>=sizeof(struct uuid_command))return !memcmp(((const struct uuid_command*)lc)->uuid,want,16);
        p+=lc->cmdsize;}
    return 0;
}
/* segment of image h (slide) containing a; returns its name, or NULL */
static const char *gg_segment(const void *hdr,intptr_t slide,uintptr_t a,uintptr_t *lo,uintptr_t *hi){
    const struct mach_header_64 *h=hdr;if(!h||h->magic!=MH_MAGIC_64)return NULL;
    const unsigned char *p=(const void*)(h+1);
    for(uint32_t i=0;i<h->ncmds;i++){const struct load_command *lc=(const void*)p;
        if(lc->cmd==LC_SEGMENT_64){const struct segment_command_64 *s=(const void*)lc;
            uintptr_t b=(uintptr_t)s->vmaddr+slide,e=b+(uintptr_t)s->vmsize;
            if(a>=b&&a<e){*lo=b;*hi=e;return s->segname;}}
        p+=lc->cmdsize;}
    return NULL;
}
static intptr_t gg_slide_of(const void *hdr){
    for(uint32_t i=0,n=_dyld_image_count();i<n;i++)if((const void*)_dyld_get_image_header(i)==hdr)return _dyld_get_image_vmaddr_slide(i);
    return 0;
}
/* a real C++ object: vptr inside a read-only const segment of a loaded image, and vptr[GG_PROBE_SLOT] inside __TEXT */
static int gg_cpp_object(const void *o){
    const void *vptr=*(const void *const*)o;Dl_info d;
    if(!vptr||!dladdr(vptr,&d)||!d.dli_fbase)return 0;
    intptr_t sl=gg_slide_of(d.dli_fbase);uintptr_t lo,hi;
    const char *seg=gg_segment(d.dli_fbase,sl,(uintptr_t)vptr,&lo,&hi);
    if(!seg||(strcmp(seg,"__DATA_CONST")&&strcmp(seg,"__AUTH_CONST")&&strcmp(seg,"__TEXT")))return 0;
    uintptr_t slot=(uintptr_t)vptr+GG_PROBE_SLOT;if(slot+8>hi)return 0;
    const void *fn=*(const void *const*)slot;Dl_info f;
    if(!fn||!dladdr(fn,&f)||!f.dli_fbase)return 0;
    seg=gg_segment(f.dli_fbase,gg_slide_of(f.dli_fbase),(uintptr_t)fn,&lo,&hi);
    return seg&&!strcmp(seg,"__TEXT");
}
static void *gg_native_display_guard(const void *self){
    gg_nd_fn o=atomic_load_explicit(&gg_nd_orig,memory_order_acquire);
    void *r=o(self);
    if(!r||gg_cpp_object(r)){atomic_fetch_add_explicit(&gg_passed,1,memory_order_relaxed);return r;}
    if(atomic_fetch_add_explicit(&gg_nulled,1,memory_order_relaxed)==0)
        gg_log("NULLED native_display: C callback struct, not a C++ display (first occurrence; GG-ISS-025)");
    return NULL;
}
static int gg_write_ptr(void **slot,void *val){
    vm_address_t page=(vm_address_t)slot&~(vm_address_t)(vm_page_size-1);
    if(vm_protect(mach_task_self(),page,vm_page_size,0,VM_PROT_READ|VM_PROT_WRITE|VM_PROT_COPY)!=KERN_SUCCESS)return 0;
    *slot=val;
    vm_protect(mach_task_self(),page,vm_page_size,0,VM_PROT_READ);
    return *slot==val;
}
static pthread_mutex_t gg_lock=PTHREAD_MUTEX_INITIALIZER;
__attribute__((visibility("default"))) int gg_wsg_install(void){
    pthread_mutex_lock(&gg_lock);int st=atomic_load(&gg_state);
    if(st){pthread_mutex_unlock(&gg_lock);return st;}
    st=-1;intptr_t slide=0;
    const struct mach_header_64 *qc=gg_image(GG_QC_PATH,&slide);(void)slide;
    if(!qc||!gg_uuid(qc,gg_qc_uuid)){gg_log("REFUSED QuartzCore absent or UUID != 185CE95A");goto out;}
    const unsigned char *fn=dlsym(RTLD_DEFAULT,"CARenderOGLRenderDisplayWithOptions");Dl_info d;
    if(!fn||!dladdr(fn,&d)||d.dli_fbase!=(void*)qc){gg_log("REFUSED CARenderOGLRenderDisplayWithOptions not in QuartzCore");goto out;}
    const unsigned char *ip=fn+GG_LEAQ_OFF;
    if(ip[0]!=0x48||ip[1]!=0x8d||ip[2]!=0x15){gg_log("REFUSED leaq at +82 not found");goto out;}
    int32_t rel;memcpy(&rel,ip+3,4);void **vt=(void**)(ip+7+rel);
    if(vt[-2]!=NULL){gg_log("REFUSED vtable header mismatch");goto out;}
    if(vt[GG_SLOT]!=(void*)(fn+GG_NATIVE_DISPLAY_DELTA)||vt[GG_SLOT+1]!=(void*)(fn+GG_GET_SURFACE_DELTA)){gg_log("REFUSED VTableDisplay slots differ from 185CE95A layout");goto out;}
    atomic_store_explicit(&gg_nd_orig,(gg_nd_fn)vt[GG_SLOT],memory_order_release);
    if(!gg_write_ptr(&vt[GG_SLOT],(void*)gg_native_display_guard)){gg_log("REFUSED vm_protect on VTableDisplay vtable");goto out;}
    gg_vt=vt;st=1;gg_log("INSTALLED VTableDisplay::native_display guard (QuartzCore 185CE95A)");
out:atomic_store(&gg_state,st);pthread_mutex_unlock(&gg_lock);return st;
}
__attribute__((visibility("default"))) void **gg_wsg_vtable(void){return gg_vt;}
__attribute__((visibility("default"))) unsigned long gg_wsg_nulled(void){return atomic_load(&gg_nulled);}
__attribute__((visibility("default"))) unsigned long gg_wsg_passed(void){return atomic_load(&gg_passed);}

#ifndef GG_WSG_FIXTURE
/* Production: only inside WindowServer 53B401F5. QuartzCore is soft-linked by SkyLight and may load after this
 * image, so installation is tied to dyld's add-image notification (runs for already-loaded images too). */
static void gg_wsg_async(void *ctx){(void)ctx;gg_wsg_install();}
static void gg_wsg_on_image(const struct mach_header *mh,intptr_t slide){
    (void)slide;if(atomic_load(&gg_state))return;Dl_info d;
    /* never call dlsym under dyld's notifier lock: install asynchronously, once */
    if(dladdr(mh,&d)&&d.dli_fname&&!strcmp(d.dli_fname,GG_QC_PATH))
        dispatch_async_f(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE,0),NULL,gg_wsg_async);
}
__attribute__((constructor)) static void gg_wsg_ctor(void){
    const struct mach_header_64 *h=(const void*)_dyld_get_image_header(0);const char *p=_dyld_get_image_name(0);
    if(!p||strcmp(p,GG_WS_PATH)||!gg_uuid(h,gg_ws_uuid))return;   /* silent outside WindowServer */
    _dyld_register_func_for_add_image(gg_wsg_on_image);
}
#endif
