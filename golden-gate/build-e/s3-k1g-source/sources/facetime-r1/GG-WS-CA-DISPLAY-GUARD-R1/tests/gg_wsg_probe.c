// Private fixture for GG-WS-CA-DISPLAY-GUARD r1: runs in an ordinary process (no WindowServer, no root).
// It loads QuartzCore, installs the guard in its own copy of the VTableDisplay vtable, and calls slot 0x10
// on fake VTableDisplay objects: (A) holding a C callback struct like SkyLight's -> must become NULL;
// (B) holding an object whose vptr is QuartzCore's CA::OGL::MetalContext vtable -> must pass unchanged.
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
extern int gg_wsg_install(void);extern void **gg_wsg_vtable(void);
extern unsigned long gg_wsg_nulled(void),gg_wsg_passed(void);
static void *c_table[14];                          /* like SkyLight`quartzcore_vtable: writable data, not a C++ vtable */
struct fake_display{void **vptr;void *a;void *native;};
int main(void){
    if(!dlopen("/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore",RTLD_NOW)){puts("GGWSG FAIL dlopen QuartzCore");return 2;}
    intptr_t slide=0;const void *qc=NULL;
    for(uint32_t i=0;i<_dyld_image_count();i++)if(!strcmp(_dyld_get_image_name(i),"/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore")){qc=_dyld_get_image_header(i);slide=_dyld_get_image_vmaddr_slide(i);}
    printf("GGWSG QuartzCore %p slide 0x%lx\n",qc,(long)slide);
    int st=gg_wsg_install();printf("GGWSG install=%d\n",st);if(st!=1){puts("GGWSG FAIL install");return 3;}
    void **vt=gg_wsg_vtable();
    struct {void *vptr;} skylight_like={c_table};
    void **metal_vt=(void**)(uintptr_t)(0x7ff8410552b0ULL+16+slide);   /* vtable for CA::OGL::MetalContext (R5), address point */
    struct {void *vptr;} cpp_like={metal_vt};
    struct fake_display A={vt,0,&skylight_like},B={vt,0,&cpp_like},C={vt,0,NULL};
    void *(*nd)(const void*)=(void*(*)(const void*))vt[2];
    void *ra=nd(&A),*rb=nd(&B),*rc=nd(&C);
    int ok=(ra==NULL)&&(rb==(void*)&cpp_like)&&(rc==NULL);
    printf("GGWSG A(C-struct)->%p (asteptat NULL)  B(C++ MetalContext)->%s  C(NULL)->%p  nulled=%lu passed=%lu\n",ra,rb==(void*)&cpp_like?"PASTRAT":"ALTERAT",rc,gg_wsg_nulled(),gg_wsg_passed());
    puts(ok?"GGWSG PASS":"GGWSG FAIL");return ok?0:1;
}
