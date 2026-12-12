#ifndef GG_ARCHIVE_GUARD_H
#define GG_ARCHIVE_GUARD_H
#include "archive_policy.h"
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
/* Route of the private-loader guard (R2.1):
 *   GG_ARCHIVE_ROUTE_INIT=1 (default): -[_MTLBinaryArchive initWithOptions:device:url:error:]
 *     returns nil + NSError before Metal initializes the object (RenderBox calls it directly).
 *     GG_ARCHIVE_INIT_RELEASE=1 (default) releases the alloc-ed receiver as an init failure must.
 *   GG_ARCHIVE_ROUTE_INIT=0: R6/R2 route on -loadFromURL:error: (R2: SIGSEGV after the error on the direct path). */
#ifndef GG_ARCHIVE_ROUTE_INIT
#define GG_ARCHIVE_ROUTE_INIT 1
#endif
#ifndef GG_ARCHIVE_INIT_RELEASE
#define GG_ARCHIVE_INIT_RELEASE 1
#endif
/* R3: GG_ARCHIVE_GATE_NONEMPTY=0 is the R2.1 gate: any readable regular file at a file URL.
 * GG_ARCHIVE_GATE_NONEMPTY=1 (set by gg_archive_activation.h) additionally requires st_size>0. Measured on both
 * GPUs (R3 boundary matrix): +[MTLLoader sliceIDForDevice:...] aborts for every non-empty regular file
 * (text, zeros, random bytes, truncated or corrupt containers, symlinks to them, the real archives), while an
 * empty file already gets Metal's own "invalid format" error: that case keeps Metal's result. */
#ifndef GG_ARCHIVE_GATE_NONEMPTY
#define GG_ARCHIVE_GATE_NONEMPTY 0
#endif
/* Included in the existing R4R1 adapter: no constructor or eager dependencies.
 * Restore the original PSP's unsupported-archive contract for admitted devices.
 * The private loader guard is needed because RenderBox calls the archive
 * initializer directly, without necessarily passing through the device factory.
 * Never invent a slice ID, architecture or successful archive. */
#ifdef GG_ARCHIVE_FIXTURE
#define GG_DEVICE_CLASS "GGTestDevice"
#define GG_INTEL_CLASS "GGTestIntel"
#define GG_NVIDIA_CLASS "GGTestNV"
#define GG_ARCHIVE_CLASS "GGTestArchive"
#else
#define GG_DEVICE_CLASS "_MTLDevice"
#define GG_INTEL_CLASS "MTLIGAccelDevice"
#define GG_NVIDIA_CLASS "NVMTLDevice"
#define GG_ARCHIVE_CLASS "_MTLBinaryArchive"
#endif
static _Atomic(IMP) gg_archive_factory_orig,gg_archive_load_orig,gg_archive_init_orig;
static _Atomic unsigned gg_archive_refusals;
static bool gg_archive_type(Method m,unsigned index,bool (*check)(const char *)){
    char *t=method_copyArgumentType(m,index);bool ok=t&&check(t);free(t);return ok;
}
static bool gg_archive_self(const char *t){return gg_hidden(t,'@');}
static bool gg_archive_cmd(const char *t){return gg_hidden(t,':');}
static bool gg_archive_signature(Method m,bool load){
    if(!m||method_getNumberOfArguments(m)!=4)return false;
    char *r=method_copyReturnType(m);
    bool ok=r&&gg_archive_resulttype(r,load);free(r);
    return ok&&gg_archive_type(m,0,gg_archive_self)&&gg_archive_type(m,1,gg_archive_cmd)&&
           gg_archive_type(m,2,gg_archive_objtype)&&gg_archive_type(m,3,gg_archive_errtype);
}
static bool gg_archive_getter(Method m){
    if(!m||method_getNumberOfArguments(m)!=2)return false;
    char *r=method_copyReturnType(m);bool ok=r&&gg_archive_objtype(r);free(r);
    return ok&&gg_archive_type(m,0,gg_archive_self)&&gg_archive_type(m,1,gg_archive_cmd);
}
static bool gg_archive_own_method(Class c,Method m){
    unsigned n=0;Method *list=class_copyMethodList(c,&n);bool found=false;
    for(unsigned i=0;i<n;++i)if(list[i]==m)found=true;
    free(list);return found;
}
static bool gg_archive_known_device(id device){
    if(!device)return false;
    Class nv=objc_lookUpClass(GG_NVIDIA_CLASS),intel=objc_lookUpClass(GG_INTEL_CLASS);
    /* The class identities, not arbitrary receiver names, must belong to the
     * verified provider images already admitted by the descriptor adapter. */
    for(Class c=object_getClass(device);c;c=class_getSuperclass(c)){
        if((nv&&c==nv&&owner((const void*)c,nvidia_path,nvidia_uuid))||
           (intel&&c==intel&&owner((const void*)c,intel_path,intel_uuid)))return true;
    }
    return false;
}
static bool gg_archive_unsupported(id device){
    if(!gg_archive_known_device(device))return false;
    SEL s=sel_registerName("targetDeviceArchitecture");
    Method m=class_getInstanceMethod(object_getClass(device),s);
    if(!gg_archive_getter(m))return false;
    IMP imp=method_getImplementation(m);
    if(!owner((const void*)imp,metal_path,metal_uuid)&&!legacy((const void*)imp))return false;
    id architecture=((id(*)(id,SEL))imp)(device,s);
    return gg_archive_reject(true,true,architecture!=nil,true);
}
static id gg_archive_domain(void){
#ifdef GG_ARCHIVE_FIXTURE
    return @"GGFixtureDomain";
#else
    /* Resolve the exact exported Metal domain, never a made-up name. This is
     * executed only when an actual archive call needs an error, not in dyld. */
    void *p=dlsym(RTLD_DEFAULT,"MTLBinaryArchiveDomain");
    if(!p||!owner(p,metal_path,metal_uuid))return nil;
    return *(id const *)p;
#endif
}
static bool gg_archive_error(id *error){
    if(!error)return true;
    Class cls=objc_lookUpClass("NSError");id domain=gg_archive_domain();
    if(!cls||!domain)return false;
    SEL s=sel_registerName("errorWithDomain:code:userInfo:");
    if(!class_getClassMethod(cls,s))return false;
    /* PSP's original unsupported-device path uses MTLBinaryArchiveDomain, 1. */
    id e=((id(*)(id,SEL,id,long,id))objc_msgSend)((id)cls,s,domain,1,nil);
    if(!e)return false;
    *error=e;return true;
}
/* R2.1: intervene only where Metal would deserialize an archive file: a readable
 * regular file at a file URL. R2 showed that a plain metallib also reaches
 * +[MTLLoader sliceIDForDevice:...] on these devices, so the content is not
 * inspected. Absent URL and missing/unreadable path keep Metal's own result
 * ("Invalid URL") and error. */
static bool gg_archive_container(id url){
    if(!url)return false;
    SEL isf=sel_registerName("isFileURL"),fsr=sel_registerName("fileSystemRepresentation");
    Class c=object_getClass(url);
    if(!class_respondsToSelector(c,isf)||!class_respondsToSelector(c,fsr))return false;
    if(!((BOOL(*)(id,SEL))objc_msgSend)(url,isf))return false;
    const char *path=((const char*(*)(id,SEL))objc_msgSend)(url,fsr);
    if(!path)return false;
    int fd=open(path,O_RDONLY|O_CLOEXEC);
    if(fd<0)return false;
    struct stat st;bool ok=fstat(fd,&st)==0&&S_ISREG(st.st_mode);
#if GG_ARCHIVE_GATE_NONEMPTY
    if(ok)ok=st.st_size>0;
#endif
    close(fd);
    return ok;
}
static id gg_archive_descriptor_url(id descriptor){
    if(!descriptor)return nil;
    SEL s=sel_registerName("url");
    Method m=class_getInstanceMethod(object_getClass(descriptor),s);
    if(!gg_archive_getter(m))return nil;
    return ((id(*)(id,SEL))method_getImplementation(m))(descriptor,s);
}
static void gg_archive_marker(const char *route){
    if(atomic_fetch_add_explicit(&gg_archive_refusals,1,memory_order_relaxed)<6)
        gg_diag("GG_E_R2_ARCHIVE UNSUPPORTED_LEGACY route=%s genuine_error=1",route);
}
static id gg_archive_factory(id self,SEL cmd,id descriptor,id *error){
    IMP orig=atomic_load_explicit(&gg_archive_factory_orig,memory_order_acquire);
    if(gg_archive_container(gg_archive_descriptor_url(descriptor))&&gg_archive_unsupported(self)&&gg_archive_error(error)){
        gg_archive_marker("device-factory");return nil;
    }
    return ((id(*)(id,SEL,id,id*))orig)(self,cmd,descriptor,error);
}
__attribute__((unused)) static BOOL gg_archive_load(id self,SEL cmd,id url,id *error){
    IMP orig=atomic_load_explicit(&gg_archive_load_orig,memory_order_acquire);
    if(gg_archive_container(url)){
        SEL s=sel_registerName("device");Method m=class_getInstanceMethod(object_getClass(self),s);
        if(gg_archive_getter(m)){
            IMP getter=method_getImplementation(m);
            if(owner((const void*)getter,metal_path,metal_uuid)){
                id device=((id(*)(id,SEL))getter)(self,s);
                if(gg_archive_unsupported(device)&&gg_archive_error(error)){
                    gg_archive_marker("archive-loadFromURL");return (BOOL)0;
                }
            }
        }
    }
    return ((BOOL(*)(id,SEL,id,id*))orig)(self,cmd,url,error);
}
static bool gg_archive_u64(const char *t){return gg_hidden(t,'Q');}
static bool gg_archive_init_signature(Method m){
    if(!m||method_getNumberOfArguments(m)!=6)return false;
    char *r=method_copyReturnType(m);bool ok=r&&gg_archive_objtype(r);free(r);
    return ok&&gg_archive_type(m,0,gg_archive_self)&&gg_archive_type(m,1,gg_archive_cmd)&&gg_archive_type(m,2,gg_archive_u64)&&
           gg_archive_type(m,3,gg_archive_objtype)&&gg_archive_type(m,4,gg_archive_objtype)&&gg_archive_type(m,5,gg_archive_errtype);
}
static id gg_archive_init(id self,SEL cmd,unsigned long long options,id device,id url,id *error){
    IMP orig=atomic_load_explicit(&gg_archive_init_orig,memory_order_acquire);
    if(gg_archive_container(url)&&gg_archive_unsupported(device)&&gg_archive_error(error)){
        gg_archive_marker("archive-init");
#if GG_ARCHIVE_INIT_RELEASE
        ((void(*)(id,SEL))objc_msgSend)(self,sel_registerName("release"));
#endif
        return nil;
    }
    return ((id(*)(id,SEL,unsigned long long,id,id,id*))orig)(self,cmd,options,device,url,error);
}
__attribute__((unused)) static bool gg_archive_install_init(void){
    Class c=objc_lookUpClass(GG_ARCHIVE_CLASS);if(!c)return false;
    Method m=class_getInstanceMethod(c,sel_registerName("initWithOptions:device:url:error:"));
    if(!gg_archive_init_signature(m)||!gg_archive_own_method(c,m))return false;
    IMP old=method_getImplementation(m);
    if(old==(IMP)gg_archive_init)return atomic_load_explicit(&gg_archive_init_orig,memory_order_acquire)!=NULL;
    if(!owner((const void*)old,metal_path,metal_uuid))return false;
    atomic_store_explicit(&gg_archive_init_orig,old,memory_order_release);
    IMP replaced=method_setImplementation(m,(IMP)gg_archive_init);
    if(replaced!=old){method_setImplementation(m,replaced);atomic_store_explicit(&gg_archive_init_orig,replaced,memory_order_release);return false;}
    return true;
}
__attribute__((unused)) static bool gg_archive_install_one(const char *cls,const char *sel,bool load,IMP hook,_Atomic(IMP)*orig){
    Class c=objc_lookUpClass(cls);if(!c)return false;
    Method m=class_getInstanceMethod(c,sel_registerName(sel));
    if(!gg_archive_signature(m,load)||!gg_archive_own_method(c,m))return false;
    IMP old=method_getImplementation(m);
    if(old==hook)return atomic_load_explicit(orig,memory_order_acquire)!=NULL;
    if(!owner((const void*)old,metal_path,metal_uuid))return false;
    atomic_store_explicit(orig,old,memory_order_release);
    IMP replaced=method_setImplementation(m,hook);
    if(replaced!=old){
        method_setImplementation(m,replaced);
        atomic_store_explicit(orig,replaced,memory_order_release);return false;
    }
    return true;
}
/* Caller holds the adapter's existing activation lock. Independent admission
 * avoids breaking the already-proven render/color route if a private method
 * differs. No calls into Foundation or Metal factories at install time. */
static unsigned gg_archive_install(void){
    unsigned n=0;
    if(gg_archive_install_one(GG_DEVICE_CLASS,"newBinaryArchiveWithDescriptor:error:",false,(IMP)gg_archive_factory,&gg_archive_factory_orig))n|=1;
#if GG_ARCHIVE_ROUTE_INIT
    if(gg_archive_install_init())n|=2;
#else
    if(gg_archive_install_one(GG_ARCHIVE_CLASS,"loadFromURL:error:",true,(IMP)gg_archive_load,&gg_archive_load_orig))n|=2;
#endif
    gg_diag("GG_E_R2_ARCHIVE ADMISSION factory=%u %s=%u release=%d",n&1,GG_ARCHIVE_ROUTE_INIT?"init":"load",(n>>1)&1,GG_ARCHIVE_INIT_RELEASE);
    return n;
}
#endif
