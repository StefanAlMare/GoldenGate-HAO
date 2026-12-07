#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <assert.h>
#include "../source/scheduler.h"

int main(int argc, char **argv){
 @autoreleasepool {
   assert(argc==2);void *metal=dlopen("/System/Library/Frameworks/Metal.framework/Versions/A/Metal",RTLD_NOW|RTLD_LOCAL);
   int (*sel)(void)=dlsym(metal,"MTLShouldEnableNewCompilerScheduler");assert(sel);
   if(strcmp(argv[1],"classic")==0)assert(gg_select_scheduler(sel)==GG_SCHEDULER_CLASSIC);
   id<MTLDevice> d=MTLCreateSystemDefaultDevice();
   printf("env=%s selected=%d real-device=%s\n",getenv("MTL_COMPILER_SCHEDULER_VERSION"),sel(), d? d.name.UTF8String:"(none)");
   if(!d)return 77;
   SEL s=sel_registerName("getCompilerConnectionManager:");assert([(NSObject*)d respondsToSelector:s]);
   int (*version)(id)=dlsym(metal,"_Z38_MTLGetMTLCompilerLLVMVersionForDevicePU19objcproto9MTLDevice11objc_object");
   if(!version){puts("compiler version accessor missing");return 77;}
   int n=version(d);printf("native LLVM %d, native task count %lu\n",n,(unsigned long)d.maximumConcurrentCompilationTaskCount);
   void *p=((void*(*)(id,SEL,int))objc_msgSend)(d,s,n);if(!p)return 77;
   void **v=*(void ***)p;Dl_info info={0};
   for(unsigned i=0;i<5;i++){if(dladdr(v[i],&info))printf("[%u] %s +0x%lx\n",i,info.dli_sname?info.dli_sname:"(unnamed)",(unsigned long)((uintptr_t)v[i]-(uintptr_t)info.dli_fbase));}
   return 0;
 }
}
