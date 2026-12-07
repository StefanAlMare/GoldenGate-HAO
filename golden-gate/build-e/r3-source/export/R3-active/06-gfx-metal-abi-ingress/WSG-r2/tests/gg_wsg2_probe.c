// Private fixture for GG-WS-CA-DISPLAY-GUARD r2 (ordinary process, no root, nothing installed).
//  D  activation: dyld add-image registration installs synchronously, process stays single-threaded,
//     and the header offset of CARenderOGLRenderDisplayWithOptions equals dlsym's address
//  A  verified call site + SkyLight-like C struct      -> NULL
//  B  verified call site + C++ object (MetalContext)   -> unchanged
//  C  NULL                                             -> NULL
//  E  unverified caller + C struct                     -> raw struct kept (native behaviour), logged once
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
extern void gg_wsg_fixture_register(void);extern int gg_wsg_state(void);extern void **gg_wsg_vtable(void);
extern void gg_wsg_fixture_add_site(uintptr_t);extern uintptr_t gg_wsg_first_other(void);
extern unsigned long gg_wsg_nulled(void),gg_wsg_passed(void),gg_wsg_raw_other(void);
#define QC "/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore"
static void *c_table[14];
struct fake_display{void **vptr;void *a;void *native;};
typedef void *(*nd_fn)(const void*);
__attribute__((noinline)) static void *site_call(nd_fn f,const void *o){void *r=f(o);__asm__ volatile("":::"memory");return r;}
__attribute__((noinline)) static void *other_call(nd_fn f,const void *o){void *r=f(o);__asm__ volatile("":::"memory");return r;}
int main(void){
    int mt0=pthread_is_threaded_np();
    gg_wsg_fixture_register();                       /* QuartzCore not loaded yet: nothing happens */
    int st0=gg_wsg_state();
    if(!dlopen(QC,RTLD_NOW)){puts("GGWSG2 FAIL dlopen QuartzCore");return 2;}
    int st=gg_wsg_state(),mt1=pthread_is_threaded_np();
    const void *qc=NULL;intptr_t slide=0;
    for(uint32_t i=0;i<_dyld_image_count();i++)if(!strcmp(_dyld_get_image_name(i),QC)){qc=_dyld_get_image_header(i);slide=_dyld_get_image_vmaddr_slide(i);}
    void *sym=dlsym(RTLD_DEFAULT,"CARenderOGLRenderDisplayWithOptions");
    int d_ok=(st0==0)&&(st==1)&&(sym==(const char*)qc+0x21f1ff);
    printf("GGWSG2 D activare: inainte=%d dupa-incarcare=%d multithread %d->%d offset %s  => %s\n",st0,st,mt0,mt1,
           sym==(const char*)qc+0x21f1ff?"=dlsym":"DIFERIT",d_ok?"OK":"FAIL");
    if(st!=1){puts("GGWSG2 FAIL install");return 3;}
    void **vt=gg_wsg_vtable();nd_fn nd=(nd_fn)vt[2];
    struct {void *vptr;} sky={c_table};
    struct {void *vptr;} cpp={(void*)(uintptr_t)(0x7ff8410552b0ULL+16+slide)};
    struct fake_display A={vt,0,&sky},B={vt,0,&cpp},C={vt,0,NULL};
    /* learn the guard's view of site_call's return address (first unverified caller), then make it the verified site */
    void *r0=site_call(nd,&A);
    uintptr_t site=gg_wsg_first_other();
    gg_wsg_fixture_add_site(site);
    void *ra=site_call(nd,&A),*rb=site_call(nd,&B),*rc=site_call(nd,&C);
    void *re=other_call(nd,&A);
    int a_ok=(r0==(void*)&sky)&&(ra==NULL),b_ok=(rb==(void*)&cpp),c_ok=(rc==NULL),e_ok=(re==(void*)&sky)&&gg_wsg_raw_other()==2;
    printf("GGWSG2 A(loc verificat, struct C)->%p %s\n",ra,a_ok?"OK":"FAIL");
    printf("GGWSG2 B(loc verificat, C++ MetalContext)->%s %s\n",rb==(void*)&cpp?"PASTRAT":"ALTERAT",b_ok?"OK":"FAIL");
    printf("GGWSG2 C(NULL)->%p %s\n",rc,c_ok?"OK":"FAIL");
    printf("GGWSG2 E(apelant neverificat, struct C)->%s %s\n",re==(void*)&sky?"PASTRAT (nativ)":"ALTERAT",e_ok?"OK":"FAIL");
    printf("GGWSG2 contoare nulled=%lu passed=%lu raw_other=%lu multithread=%d\n",gg_wsg_nulled(),gg_wsg_passed(),gg_wsg_raw_other(),pthread_is_threaded_np());
    int ok=d_ok&&a_ok&&b_ok&&c_ok&&e_ok;
    puts(ok?"GGWSG2 PASS":"GGWSG2 FAIL");return ok?0:1;
}
