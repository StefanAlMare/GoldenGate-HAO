
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach/machine.h>
#include <os/log.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "gg_ws_profile.h"
#include "diag.h"
#include "retry.h"
extern int gg_metal_abi_prepare(void);
extern int gg_metal_abi_status(void);
extern void gg_prepare_cache_namespace(void);
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
static unsigned attempts;
static void marker(const char *s){gg_diag("GG_E_R4_NATIVE %s",s);}
static int match_main(void){
    const struct mach_header_64 *h=(const void*)_dyld_get_image_header(0);
    const char *path=_dyld_get_image_name(0);
    if(!h||!path||strcmp(path,GG_WS_PATH)||h->magic!=MH_MAGIC_64||
       h->cputype!=CPU_TYPE_X86_64||h->ncmds>4096||h->sizeofcmds>1048576)return 0;
    const unsigned char *p=(const void*)(h+1),*end=p+h->sizeofcmds;
    for(uint32_t i=0;i<h->ncmds;i++){
        if((size_t)(end-p)<8)return 0;
        const struct load_command *lc=(const void*)p;
        if(lc->cmdsize<8||lc->cmdsize>(size_t)(end-p))return 0;
        if(lc->cmd==LC_UUID&&lc->cmdsize>=sizeof(struct uuid_command))
            return !memcmp(((const struct uuid_command*)lc)->uuid,gg_ws_uuid,16);
        p+=lc->cmdsize;
    }
    return 0;
}
// Explicit Metal and Foundation dependencies are required in the linked image.
// Constructor follows dependency initialization. R3 SLXServer ingress remains a bounded retry.
static void prepare(const char *route){
    gg_diag("GG_E_R4_NATIVE ingress=%s",route);
    if(!match_main()){marker("REFUSED main identity mismatch");return;}
    if(pthread_mutex_trylock(&lock)!=0){marker("DEFER reentrant prepare");return;}
    if (!strcmp(route,"SLXServer")) gg_prepare_cache_namespace();
    enum gg_retry_action action=gg_retry_next(gg_metal_abi_status(),&attempts);
    if(action==GG_READY){marker("ALREADY_PREPARED");pthread_mutex_unlock(&lock);return;}
    if(action==GG_EXHAUSTED){marker("REFUSED retry bound");pthread_mutex_unlock(&lock);return;}
    if(gg_metal_abi_prepare()&&gg_metal_abi_status()==1)marker("PREPARED before native graphics");
    else marker("REFUSED profile not admitted; original calls retained");
    pthread_mutex_unlock(&lock);
}
__attribute__((constructor)) static void gg_initial_ingress(void){prepare("dependency-constructor");}
__attribute__((visibility("hidden"))) void gg_native_prepare(void){prepare("SLXServer");}

extern void SLXServer(void);
extern void gg_slx_trampoline(void);
__attribute__((used,section("__DATA,__interpose")))
static const struct { const void *replacement; const void *original; } gg_interpose[]={
    {(const void *)gg_slx_trampoline,(const void *)SLXServer}
};
