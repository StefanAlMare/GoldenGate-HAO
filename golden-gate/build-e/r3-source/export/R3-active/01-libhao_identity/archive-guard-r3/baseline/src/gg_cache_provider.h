#ifndef GG_CACHE_PROVIDER_H
#define GG_CACHE_PROVIDER_H
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include <mach-o/loader.h>
#ifndef GG_CACHE_TEST
#define GG_CACHE_PATH "/usr/lib/hao/libGGMetalABI.dylib"
static bool gg_cache_uuid(const void *p) {
    static const unsigned char expected[16]={0xba,0xc8,0xcc,0x00,0xa7,0x17,0x30,0x2d,0xbe,0x12,0x80,0xdc,0xc1,0x52,0x4b,0x96};
    const struct mach_header_64 *h=p;
    if (!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_X86_64 || h->sizeofcmds>1u<<20 || h->ncmds>h->sizeofcmds/8) return false;
    const unsigned char *q=(const unsigned char *)(h+1), *end=q+h->sizeofcmds;
    for (uint32_t k=0;k<h->ncmds;k++) {
        if (end-q<8) return false;
        const struct load_command *lc=(const void*)q;
        if (lc->cmdsize<8 || lc->cmdsize>(size_t)(end-q)) return false;
        if (lc->cmd==LC_UUID) return lc->cmdsize==sizeof(struct uuid_command) && !memcmp(((const struct uuid_command*)lc)->uuid,expected,16);
        q+=lc->cmdsize;
    }
    return false;
}
#else
static bool gg_cache_uuid(const void *p) {return p!=NULL;}
#endif
static bool gg_cache_functions(void *h,int (**status)(void),int (**prepare)(void)) {
    if (!h) return false;
    *status=(int(*)(void))dlsym(h,"gg_metal_abi_status");
    *prepare=(int(*)(void))dlsym(h,"gg_metal_abi_prepare");
    Dl_info a,b;
    return *status && *prepare && dladdr((void*)*status,&a) && dladdr((void*)*prepare,&b) &&
        a.dli_fbase==b.dli_fbase && a.dli_fname && !strcmp(a.dli_fname,GG_CACHE_PATH) && gg_cache_uuid(a.dli_fbase);
}
static void *gg_cache_open(void) {
    int (*status)(void),(*prepare)(void);
    /* The caller has already successfully opened a graphics provider. */
    void *h=dlopen(GG_CACHE_PATH,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if (!h) {(void)dlerror();return NULL;}
    if (!gg_cache_functions(h,&status,&prepare)) {dlclose(h);(void)dlerror();return NULL;}
    return h; /* Keep exactly one owning handle while swizzles may be installed. */
}
static bool gg_cache_admit(void *h) {
    int (*status)(void),(*prepare)(void);
    if (!gg_cache_functions(h,&status,&prepare)) {(void)dlerror();return false;}
    return status()==1 || (prepare()==1 && status()==1);
}
#endif
