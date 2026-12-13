#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <CommonCrypto/CommonDigest.h>
#include <dlfcn.h>
#include <mutex>
#include <stdexcept>
#include <os/log.h>
#include <cstdio>
#include "frontend.h"
#include "lower.h"

typedef void *Ref;
// Use the compiler shipped with the legacy graphics stack; no host toolchain at runtime.
#define FB_LLVM_API(X) \
 X(Ref,ContextCreate,(void)) \
 X(void,ContextDispose,(Ref)) \
 X(Ref,CreateMemoryBufferWithMemoryRangeCopy,(const char *,size_t,const char *)) \
 X(int,ParseBitcodeInContext,(Ref,Ref,Ref *,char **)) \
 X(int,ParseIRInContext,(Ref,Ref,Ref *,char **)) \
 X(char *,PrintModuleToString,(Ref)) \
 X(void,DisposeMessage,(char *)) \
 X(void,DisposeModule,(Ref)) \
 X(void,DisposeMemoryBuffer,(Ref)) \
 X(int,VerifyModule,(Ref,int,char **)) \
 X(Ref,WriteBitcodeToMemoryBuffer,(Ref)) \
 X(const char *,GetBufferStart,(Ref)) \
 X(size_t,GetBufferSize,(Ref))
#define DECL(ret,name,args) static ret (*L##name)args;
FB_LLVM_API(DECL)
#undef DECL
static std::once_flag llvmOnce;
static std::string llvmError;
static char variantsKey;
static std::string legacyError;
static const char *(*LGetTarget)(Ref);
static Ref (*LCreatePassManager)(void);
static void (*LAddAlwaysInlinerPass)(Ref);
static int (*LRunPassManager)(Ref,Ref);
static void (*LDisposePassManager)(Ref);
static bool (*LDowngradeAIR)(Ref,uint64_t,unsigned);
static Ref (*LWriteAIR)(Ref,unsigned);
#ifndef GG_FB_HOST_LLVM
#define GG_FB_HOST_LLVM "/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/32023/Libraries/libLLVM.dylib"
#define GG_FB_HOST_GPU "/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/32023/Libraries/libGPUCompiler.dylib"
#endif
static void loadLLVM() {
    // Always the legacy stack's own library: no path from the environment.
    const char *path=GG_FB_HOST_LLVM;
    void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if(!h) {llvmError=dlerror();return;}
#define LOAD(ret,name,args) L##name=(ret(*)args)dlsym(h,"LLVM" #name); if(!L##name)llvmError="Missing LLVM" #name;
    FB_LLVM_API(LOAD)
#undef LOAD
    // Resolve all legacy-writer APIs from the same compiler generation.
    // No environment path and no cross-generation LLVM object exchange.
    void *gpu=dlopen(GG_FB_HOST_GPU,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if(!gpu) {legacyError=dlerror();return;}
#define GET(ptr,handle,symbol) ptr=reinterpret_cast<decltype(ptr)>(dlsym(handle,symbol)); if(!ptr)legacyError="Missing " symbol
    GET(LGetTarget,h,"LLVMGetTarget");
    GET(LCreatePassManager,h,"LLVMCreatePassManager");
    GET(LAddAlwaysInlinerPass,h,"LLVMAddAlwaysInlinerPass");
    GET(LRunPassManager,h,"LLVMRunPassManager");
    GET(LDisposePassManager,h,"LLVMDisposePassManager");
    GET(LDowngradeAIR,gpu,"MTLDowngradeAIRModule");
    GET(LWriteAIR,gpu,"MTLWriteAIRBitcodeToMemoryBuffer");
#undef GET
}
struct Module {
    Ref context=nullptr,module=nullptr;
    ~Module(){if(module)LDisposeModule(module);if(context)LContextDispose(context);}
};
static void check(int failed,char *message,const char *fallback) {
    std::string why=message?message:fallback;if(message)LDisposeMessage(message);
    if(failed)throw std::runtime_error(why);
}
static void u16(NSMutableData *data,uint16_t n){[data appendBytes:&n length:2];}
static void u32(NSMutableData *data,uint32_t n){[data appendBytes:&n length:4];}
static void u64(NSMutableData *data,uint64_t n){[data appendBytes:&n length:8];}
static void tag(NSMutableData *data,const char *name,NSData *value) {
    [data appendBytes:name length:4];u16(data,(uint16_t)value.length);[data appendData:value];
}
static NSData *library(NSData *air,NSString *name,const std::string &ir,bool vertex) {
    // A specialized fragment has no library-level constants or vertex attributes.
    // Its input/output reflection is in AIR. Let Metal form every cache key anew.
    NSMutableData *entry=[NSMutableData new],*field=[NSMutableData new];
    NSData *utf8=[name dataUsingEncoding:NSUTF8StringEncoding];[field appendData:utf8];uint8_t zero=0;[field appendBytes:&zero length:1];tag(entry,"NAME",field);
    uint8_t type=vertex?0:1;tag(entry,"TYPE",[NSData dataWithBytes:&type length:1]);
    unsigned char hash[CC_SHA256_DIGEST_LENGTH];CC_SHA256(air.bytes,(CC_LONG)air.length,hash);tag(entry,"HASH",[NSData dataWithBytes:hash length:sizeof(hash)]);
    field=[NSMutableData new];u64(field,air.length);tag(entry,"MDSZ",field);
    field=[NSMutableData new];u64(field,0);u64(field,0);u64(field,0);tag(entry,"OFFT",field);
    // Derive VERS from this module, including its post-specialization AIR version.
    field=[NSMutableData new];
    for(const auto &key: {std::string("air.version"),std::string("air.language_version")}) {
        auto version=fbAirVersion(ir,key);
        u16(field,(uint16_t)version.first);u16(field,(uint16_t)version.second);
    }
    tag(entry,"VERS",field);[entry appendBytes:"ENDT" length:4];
    NSMutableData *functions=[NSMutableData new];u32(functions,1);u32(functions,(uint32_t)entry.length+4);[functions appendData:entry];[functions appendBytes:"ENDT" length:4];
    uint64_t publicOffset=88+functions.length,privateOffset=publicOffset+8,bitcodeOffset=privateOffset+8;
    const unsigned char header[]={ 'M','T','L','B',1,0x80,2,0,7,0,0,0x81,13,0,0,0 };
    NSMutableData *data=[NSMutableData dataWithBytes:header length:sizeof(header)];
    for(uint64_t n: {bitcodeOffset+air.length,uint64_t(88),uint64_t(entry.length+4),publicOffset,uint64_t(8),privateOffset,uint64_t(8),bitcodeOffset,uint64_t(air.length)})u64(data,n);
    [data appendData:functions];u32(data,4);[data appendBytes:"ENDT" length:4];u32(data,4);[data appendBytes:"ENDT" length:4];[data appendData:air];return data;
}

static std::string moduleText(Ref m) {
    char *p=LPrintModuleToString(m);
    if(!p)throw std::runtime_error("Cannot print AIR");
    std::string text(p);LDisposeMessage(p);return text;
}
static void verifyAIR(Ref m) {
    char *message=nullptr;int rc=LVerifyModule(m,2,&message);
    check(rc,message,"Invalid AIR");
}
static bool eligible(const FBLowered &lowered) {
    if(lowered.plans.empty())return false;
    for(const auto &p:lowered.plans) {
        if(p.multisample || p.bindings.empty())return false;
        for(const auto &b:p.bindings)
            if(b.type.rfind("half",0)!=0 && b.type.rfind("float",0)!=0)return false;
    }
    return true;
}
// Shared by the real MTLFunction path and the offline replay. A nil result
// means the original shader must be passed through, exactly as in HAO.
static NSData *prepareAIR(NSData *data, NSUInteger samples, bool vertex,
                          std::string &serializedIR,bool &legacy) {
    legacy=false;
    std::call_once(llvmOnce,loadLLVM);
    if(!llvmError.empty())throw std::runtime_error(llvmError);
    if(!data.length)throw std::runtime_error("Fragment AIR is unavailable");
    Module original;original.context=LContextCreate();
    Ref buffer=LCreateMemoryBufferWithMemoryRangeCopy((const char *)data.bytes,data.length,"framebuffer");
    char *message=nullptr;
    int status=LParseBitcodeInContext(original.context,buffer,&original.module,&message);
    LDisposeMemoryBuffer(buffer);check(status,message,"Cannot parse fragment AIR");
    std::string ir=moduleText(original.module);
    std::string draw=fbDrawInputs(ir,vertex);
    FBLowered lowered=vertex?FBLowered{draw,{}}:fbLower(draw,samples>1);
    if(!vertex && lowered.plans.empty())lowered.text=ir;
    if(lowered.text==ir)return nil;
    // Only the ABI actually reproduced and validated: legacy Metal 3802 single-sample
    // floating-point framebuffer reads. Preserve the existing other routes.
    if(!vertex && samples<=1 && eligible(lowered)) {
        auto ver=fbAirVersion(ir,"air.version");
        if(!LGetTarget)throw std::runtime_error("Missing LLVMGetTarget");
        const char *target=LGetTarget(original.module);
        if(!target)throw std::runtime_error("Missing AIR target");
        std::string triple=target;
        bool golden=triple.rfind("air64_v29-apple-macosx27.",0)==0;
        bool old=triple.rfind("air64-apple-macosx",0)==0 &&
            ver==std::make_pair(2u,0u);
        if(golden || old) {
            if(!legacyError.empty())throw std::runtime_error(legacyError);
            if(golden && !LDowngradeAIR(original.module,2,0))
                throw std::runtime_error("PSP 2.0.9 AIR downgrade failed");
            if(std::string(LGetTarget(original.module)).rfind("air64-apple-macosx",0)!=0)
                throw std::runtime_error("Expected AIR 2.0 legacy triple");
            verifyAIR(original.module);
            std::string oldIR=moduleText(original.module);
            if(fbAirVersion(oldIR,"air.version")!=std::make_pair(2u,0u))
                throw std::runtime_error("Expected AIR 2.0 metadata");
            auto legacyLower=fbLower(fbDrawInputs(oldIR,false),false,true);
            if(!eligible(legacyLower))throw std::runtime_error("Legacy framebuffer plan changed");
            // Check the binding ABI, not just successful parsing.
            if(legacyLower.plans.size()!=lowered.plans.size())
                throw std::runtime_error("Framebuffer plan count changed");
            for(size_t i=0;i<legacyLower.plans.size();++i) {
                auto &a=legacyLower.plans[i];auto &b=lowered.plans[i];
                if(a.function!=b.function || a.bindings.size()!=b.bindings.size())
                    throw std::runtime_error("Framebuffer function/binding count changed");
                for(size_t k=0;k<a.bindings.size();++k) {
                    auto &x=a.bindings[k];auto &y=b.bindings[k];
                    if(x.attachment!=y.attachment || x.slot!=y.slot ||
                       x.type!=y.type || x.name!=y.name)
                        throw std::runtime_error("Framebuffer reflection ABI changed");
                }
            }
            lowered=std::move(legacyLower);
            legacy=true;
        }
    }
    Module rewritten;rewritten.context=LContextCreate();
    buffer=LCreateMemoryBufferWithMemoryRangeCopy(lowered.text.data(),lowered.text.size(),"framebuffer");
    message=nullptr;
    status=LParseIRInContext(rewritten.context,buffer,&rewritten.module,&message);
    check(status,message,"Cannot assemble lowered AIR");
    verifyAIR(rewritten.module);
    if(legacy) {
        Ref pm=LCreatePassManager();
        if(!pm)throw std::runtime_error("Cannot create AIR pass manager");
        LAddAlwaysInlinerPass(pm);
        LRunPassManager(pm,rewritten.module);
        LDisposePassManager(pm);
        verifyAIR(rewritten.module);
        serializedIR=moduleText(rewritten.module);
        if(fbAirVersion(serializedIR,"air.version")!=std::make_pair(2u,0u))
            throw std::runtime_error("AIR version changed after lowering");
        buffer=LWriteAIR(rewritten.module,3);
    } else {
        serializedIR=lowered.text;
        buffer=LWriteBitcodeToMemoryBuffer(rewritten.module);
    }
    if(!buffer)throw std::runtime_error("AIR serialization failed");
    NSData *air=[NSData dataWithBytes:LGetBufferStart(buffer) length:LGetBufferSize(buffer)];
    LDisposeMemoryBuffer(buffer);
    if(!air.length)throw std::runtime_error("AIR serialization empty");
    return air;
}

#ifdef GG_FB_HOST
// Uses the exact same preparation and MTLB packing code as the driver.
int main(int argc,char **argv) { @autoreleasepool {
    if(argc!=5)return 64;
    try {
        NSData *original=[NSData dataWithContentsOfFile:@(argv[1])];
        std::string ir; bool legacy=false;
        NSData *air=prepareAIR(original,1,false,ir,legacy);
        if(!air || !legacy)throw std::runtime_error("Expected validated legacy route");
        NSData *mtlb=library(air,@(argv[2]),ir,false);
        if(![air writeToFile:@(argv[3]) atomically:YES] ||
           ![mtlb writeToFile:@(argv[4]) atomically:YES])
            throw std::runtime_error("Cannot write candidate");
        fprintf(stderr,"GG_FB_RUNTIME_PATH_PASS\n");
        return 0;
    } catch(const std::exception &e) {fprintf(stderr,"%s\n",e.what());return 1;}
}}
#endif

static id<MTLFunction> transform(id<MTLFunction> function,NSUInteger samples,bool vertex,NSError **error) {
    if(!function)return function;
    SEL selector=sel_registerName("bitcodeData");
    if(![function respondsToSelector:selector])return function;
    @synchronized(function) {
        NSMutableDictionary *variants=objc_getAssociatedObject(function,&variantsKey);
        NSNumber *key=@(samples>1);if(variants[key])return variants[key]==NSNull.null?function:variants[key];
        try {
            NSData *data=((id(*)(id,SEL))objc_msgSend)(function,selector);
            std::string serializedIR;
            bool legacy=false;
            NSData *air=prepareAIR(data,samples,vertex,serializedIR,legacy);
            id<MTLFunction> result=function;
            if(air) {
                if(legacy) os_log(OS_LOG_DEFAULT,"GoldenGate FB3802 legacy vector ABI: %{public}@",function.name);
                NSData *container=library(air,function.name,serializedIR,vertex);
                dispatch_data_t bytes=dispatch_data_create(container.bytes,container.length,NULL,DISPATCH_DATA_DESTRUCTOR_DEFAULT);
                id<MTLLibrary> lib=[function.device newLibraryWithData:bytes error:error];if(!lib)return nil;
                result=[lib newFunctionWithName:function.name];
                if(!result)throw std::runtime_error("Lowered fragment missing from new library");
            }
            if(!variants) {variants=[NSMutableDictionary new];objc_setAssociatedObject(function,&variantsKey,variants,OBJC_ASSOCIATION_RETAIN_NONATOMIC);}
            // Do not retain the original function through its own associated dictionary.
            variants[key]=result==function?(id)NSNull.null:result;
            return result;
        } catch(const std::exception &e) {
            if(error)*error=[NSError errorWithDomain:@"FramebufferLowering" code:1 userInfo:@{NSLocalizedDescriptionKey:@(e.what())}];return nil;
        }
    }
}
id<MTLFunction> FBFramebufferFunction(id<MTLFunction> function,NSUInteger samples,NSError **error) {
    return function.functionType==MTLFunctionTypeFragment?transform(function,samples,false,error):function;
}
id<MTLFunction> FBFramebufferVertexFunction(id<MTLFunction> function,NSError **error) {
    return function.functionType==MTLFunctionTypeVertex?transform(function,1,true,error):function;
}
