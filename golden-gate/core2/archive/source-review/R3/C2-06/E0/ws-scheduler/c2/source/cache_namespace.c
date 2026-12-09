/* Select a per-device function-cache name only in the verified native Metal naming call.
 * Nothing in this translation unit runs at image load. */
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <mach/machine.h>
#include <os/log.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <stdatomic.h>
#include <objc/runtime.h>
#include <IOKit/IOKitLib.h>
#include <CoreFoundation/CoreFoundation.h>

#include "scheduler.h"

struct api {
    __typeof__(objc_lookUpClass) *lookup;
    __typeof__(sel_registerName) *selector;
    __typeof__(class_getInstanceMethod) *method;
    __typeof__(method_getImplementation) *implementation;
    __typeof__(method_getTypeEncoding) *encoding;
    __typeof__(class_addMethod) *add;
    __typeof__(object_getClass) *object_class;
    __typeof__(class_getSuperclass) *superclass;
    __typeof__(class_getName) *class_name;
    void *send;
};
static struct api objc;
struct gpu { const char *class_name, *driver; uint32_t vendor, device; unsigned matches; id architecture; };
static struct gpu devices[] = {
    {"MTLIGAccelDevice", "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver", 0x8086, 0, 0, 0},
    {"NVMTLDevice", "/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver", 0x10de, 0, 0, 0}
};
static const unsigned gpu_count = sizeof(devices)/sizeof(devices[0]);
static const char metal_path[] = "/System/Library/Frameworks/Metal.framework/Versions/A/Metal";
static const uint8_t metal_uuid[] = {0x48,0xf1,0x71,0xcd,0xfa,0xce,0x36,0xbc,0xb4,0x93,0x35,0xd0,0x97,0x29,0x95,0x2e};
static const uint8_t native_nil[] = {0x55,0x48,0x89,0xe5,0x31,0xc0,0x5d,0xc3};
static const uint8_t cache_call[] = {0x4c,0x89,0xf7,0xff,0xd3,0x49,0x89,0xc6};
static const void *cache_caller;
static id (*native_getter)(id,SEL);
static atomic_bool announced[2];
static bool published;

static bool load_objc(void) {
#define LOAD(field,name) do { objc.field = dlsym(RTLD_DEFAULT, name); if (!objc.field) return false; } while (0)
    LOAD(lookup,"objc_lookUpClass"); LOAD(selector,"sel_registerName"); LOAD(method,"class_getInstanceMethod");
    LOAD(implementation,"method_getImplementation"); LOAD(encoding,"method_getTypeEncoding"); LOAD(add,"class_addMethod");
    LOAD(object_class,"object_getClass"); LOAD(superclass,"class_getSuperclass"); LOAD(class_name,"class_getName"); LOAD(send,"objc_msgSend");
#undef LOAD
    return true;
}

/* The LC_UUID qualifies the two measured offsets of this Metal implementation, independently
 * of the enclosing dyld shared cache. Both code sequences must be in its executable __TEXT. */
static bool profile(const struct mach_header_64 *h, IMP getter) {
    if (!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_X86_64 || h->ncmds>4096 || h->sizeofcmds>1048576) return false;
    const uint8_t *base=(const void *)h,*p=base+sizeof(*h),*end=p+h->sizeofcmds;
    bool uuid=false,text=false;
    for (uint32_t i=0;i<h->ncmds;i++) {
        if ((size_t)(end-p)<sizeof(struct load_command)) return false;
        const struct load_command *lc=(const void *)p;
        if (lc->cmdsize<sizeof(*lc) || (size_t)(end-p)<lc->cmdsize) return false;
        if (lc->cmd==LC_UUID && lc->cmdsize==sizeof(struct uuid_command)) uuid=!memcmp(((const struct uuid_command *)lc)->uuid,metal_uuid,16);
        if (lc->cmd==LC_SEGMENT_64 && lc->cmdsize>=sizeof(struct segment_command_64)) {
            const struct segment_command_64 *s=(const void *)lc;
            if (!strncmp(s->segname,"__TEXT",16) && (s->initprot&5)==5 && s->vmsize>=0x189a34+sizeof(cache_call)) text=true;
        }
        p+=lc->cmdsize;
    }
    return uuid && text && (const void *)getter==base+0x119e55 && !memcmp((const void *)getter,native_nil,sizeof(native_nil)) && !memcmp(base+0x189a34,cache_call,sizeof(cache_call));
}

struct registry {
    __typeof__(IOServiceMatching) *matching;
    __typeof__(IOServiceGetMatchingServices) *services;
    __typeof__(IOIteratorNext) *next;
    __typeof__(IORegistryEntryCreateCFProperty) *property;
    __typeof__(IOObjectRelease) *release_io;
    __typeof__(CFStringCreateWithCString) *string;
    __typeof__(CFGetTypeID) *type;
    __typeof__(CFDataGetTypeID) *data_type;
    __typeof__(CFDataGetLength) *length;
    __typeof__(CFDataGetBytePtr) *bytes;
    __typeof__(CFRelease) *release_cf;
};
static bool read_pci(struct registry *r,io_registry_entry_t entry,CFStringRef key,uint32_t *value) {
    CFTypeRef cf=r->property(entry,key,NULL,0); if (!cf) return false;
    bool ok=false;
    if (r->type(cf)==r->data_type()) {
        CFIndex n=r->length((CFDataRef)cf);
        if (n>=2 && n<=4) { *value=0; memcpy(value,r->bytes((CFDataRef)cf),(size_t)n);ok=true; }
    }
    r->release_cf(cf);return ok;
}
static bool discover_gpus(void) {
    struct registry r;
#define LOAD(field,name) do { r.field=dlsym(RTLD_DEFAULT,name);if(!r.field)return false; } while(0)
    LOAD(matching,"IOServiceMatching");LOAD(services,"IOServiceGetMatchingServices");LOAD(next,"IOIteratorNext");LOAD(property,"IORegistryEntryCreateCFProperty");LOAD(release_io,"IOObjectRelease");
    LOAD(string,"CFStringCreateWithCString");LOAD(type,"CFGetTypeID");LOAD(data_type,"CFDataGetTypeID");LOAD(length,"CFDataGetLength");LOAD(bytes,"CFDataGetBytePtr");LOAD(release_cf,"CFRelease");
#undef LOAD
    io_iterator_t iter=IO_OBJECT_NULL;CFMutableDictionaryRef spec=r.matching("IOPCIDevice");
    if(!spec || r.services(0,spec,&iter)!=KERN_SUCCESS || !iter) return false;
    CFStringRef keys[3]; const char *names[]={"class-code","vendor-id","device-id"};
    for (unsigned i=0;i<3;i++) keys[i]=r.string(NULL,names[i],kCFStringEncodingUTF8);
    for (unsigned i=0;i<gpu_count;i++){devices[i].device=0;devices[i].matches=0;}
    io_registry_entry_t entry;
    while (keys[0]&&keys[1]&&keys[2]&&(entry=r.next(iter))!=IO_OBJECT_NULL) {
        uint32_t kind,vendor,device;
        if(read_pci(&r,entry,keys[0],&kind) && ((kind>>16)&0xff)==3 && read_pci(&r,entry,keys[1],&vendor) && read_pci(&r,entry,keys[2],&device) && device && device<=0xffff) {
            for(unsigned i=0;i<gpu_count;i++)if(devices[i].vendor==vendor){devices[i].matches++;devices[i].device=device;}
        }
        r.release_io(entry);
    }
    for (unsigned i=0;i<3;i++)if(keys[i])r.release_cf(keys[i]);
    r.release_io(iter);
    return devices[0].matches==1 && devices[1].matches==1;
}

static id (*msg_id)(id,SEL);
static id make_id(Class cls,uint32_t vendor,uint32_t device) {
    id a=msg_id((id)cls,objc.selector("alloc"));a=msg_id(a,objc.selector("init")); if (!a) return NULL;
    void (*set)(id,SEL,uint32_t)=objc.send; uint32_t (*get)(id,SEL)=objc.send;
    set(a,objc.selector("setCpuType:"),vendor);set(a,objc.selector("setSubType:"),device);
    if(get(a,objc.selector("cpuType"))==vendor && get(a,objc.selector("subType"))==device) return a;
    ((void(*)(id,SEL))objc.send)(a,objc.selector("release"));return NULL;
}
static id resolve(id device,SEL sel,const void *caller) {
    id original=native_getter(device,sel);
    if(original||caller!=cache_caller)return original;
    for(Class cls=objc.object_class(device);cls;cls=objc.superclass(cls)) {
        const char *name=objc.class_name(cls);
        for(unsigned i=0;i<gpu_count;i++) {
            if(strcmp(devices[i].class_name,name))continue;
            Dl_info info={0};
            if(!dladdr((const void *)cls,&info)||!info.dli_fname||strcmp(info.dli_fname,devices[i].driver)) return original;
            if(!atomic_exchange(&announced[i],true))os_log(OS_LOG_DEFAULT,"GG_E_GPU_CACHE WindowServer %{public}u_%{public}u",devices[i].vendor,devices[i].device);
            return devices[i].architecture;
        }
    }
    return original;
}
__attribute__((noinline)) static id cache_architecture(id device,SEL sel){return resolve(device,sel,__builtin_return_address(0));}

/* Previously admitted by exact WindowServer, PCI pair, native Metal UUID and
 * the original cache caller. Resolve only the getter exported by that image.
 * This is called by the normal SLXServer path, never by a constructor. */
static void select_native_scheduler(const void *metal_base) {
    int (*select_native)(void) = dlsym(RTLD_DEFAULT, "MTLShouldEnableNewCompilerScheduler");
    Dl_info image = {0};
    const uint8_t *expected = (const uint8_t *)metal_base + 0xcdc52;
    /* Confirm that the code deciding the environment policy is this E export. */
    const uint8_t prefix[] = {0x55,0x48,0x89,0xe5,0x53,0x50,0x48,0x8d};
    if (!select_native || !dladdr((const void *)select_native,&image) ||
        image.dli_fbase != metal_base || (const void *)select_native != expected ||
        memcmp(expected, prefix, sizeof(prefix))) return;
    gg_scheduler_result r = gg_select_scheduler(select_native);
    switch (r) {
        case GG_SCHEDULER_CLASSIC:
            os_log(OS_LOG_DEFAULT,"GG_E_MTL_SCHEDULER native classic confirmed after environment cleanup"); break;
        case GG_SCHEDULER_ALREADY_NEW:
            os_log(OS_LOG_DEFAULT,"GG_E_MTL_SCHEDULER native new already selected before ingress"); break;
        case GG_SCHEDULER_MULTITHREADED:
            os_log(OS_LOG_DEFAULT,"GG_E_MTL_SCHEDULER thread guard retained native settings"); break;
        case GG_SCHEDULER_PRESET:
            os_log(OS_LOG_DEFAULT,"GG_E_MTL_SCHEDULER prior process preference preserved"); break;
        default:
            os_log(OS_LOG_DEFAULT,"GG_E_MTL_SCHEDULER environment result %{public}u",(unsigned)r); break;
    }
}

static bool scheduler_tried;
/* Caller serializes registration with the existing ingress mutex. */
__attribute__((visibility("hidden"))) void gg_prepare_cache_namespace(void) {
    if(published || !load_objc())return;
    Class base=objc.lookup("_MTLDevice"), accel=objc.lookup("MTLIOAccelDevice"), arch=objc.lookup("MTLTargetDeviceArchitecture");
    SEL sel=objc.selector("targetDeviceArchitecture");
    if(!base||!accel||!arch)return;
    Method method=objc.method(base,sel);
    if(!method||objc.method(accel,sel)!=method) return;
    IMP imp=objc.implementation(method); Dl_info image={0};
    if(!imp||!dladdr((const void *)imp,&image)||!image.dli_fname||strcmp(image.dli_fname,metal_path)||!profile(image.dli_fbase,imp))return;
    /* CORE2 GG-C2-ISS-036: the classic compiler scheduler belongs to the legacy Metal compiler
     * path on every GPU topology (one or two GPUs). Only the per-GPU cache namespace below needs
     * two GPUs. Attempted once, on the first SLXServer call, before any graphics work. */
    if(!scheduler_tried){scheduler_tried=true;select_native_scheduler(image.dli_fbase);}
    const char *methods[]={"setCpuType:","setSubType:","cpuType","subType"};
    for(unsigned i=0;i<4;i++)if(!objc.method(arch,objc.selector(methods[i])))return;
    if(!discover_gpus())return;
    msg_id=objc.send;
    for(unsigned i=0;i<gpu_count;i++) {
        devices[i].architecture=make_id(arch,devices[i].vendor,devices[i].device);
        if(!devices[i].architecture)goto release_objects;
    }
    native_getter=(id(*)(id,SEL))imp;
    cache_caller=(const uint8_t *)image.dli_fbase+0x189a39;
    if(objc.add(accel,sel,(IMP)cache_architecture,objc.encoding(method))) {
        published=true;
        os_log(OS_LOG_DEFAULT,"GG_E_GPU_CACHE registered WindowServer PCI %{public}u_%{public}u and %{public}u_%{public}u",devices[0].vendor,devices[0].device,devices[1].vendor,devices[1].device);
        return;
    }
release_objects:
    for(unsigned i=0;i<gpu_count;i++)if(devices[i].architecture){((void(*)(id,SEL))objc.send)(devices[i].architecture,objc.selector("release"));devices[i].architecture=NULL;}
}
