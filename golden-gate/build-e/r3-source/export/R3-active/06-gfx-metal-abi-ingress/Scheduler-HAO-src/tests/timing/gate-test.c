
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
extern void gg_test_namespace(void);
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
static unsigned attempts;
static void marker(const char *s){gg_diag("GG_E_R4_NATIVE %s",s);}
static int match_main(void){return 1;}
// Explicit Metal and Foundation dependencies are required in the linked image.
// Constructor follows dependency initialization. R3 SLXServer ingress remains a bounded retry.
static void prepare(const char *route){
    gg_diag("GG_E_R4_NATIVE ingress=%s main=%d threaded=%d",route,pthread_main_np(),pthread_is_threaded_np());
    if(!match_main()){marker("REFUSED main identity mismatch");return;}
    if(pthread_mutex_trylock(&lock)!=0){marker("DEFER reentrant prepare");return;}
    if (!strcmp(route,"SLXServer")) gg_test_namespace();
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
