/* GG-C2N ingress-n (CORE2) — derivat din cache_namespace.c al candidatului CORE2 2eb6fbb8 (PATCH-006), doar NVIDIA.
 * Păstrează exact: admiterea Metal (LC_UUID + cele două deplasamente măsurate) și alegerea planificatorului clasic al
 * compilatorului Metal (GG-C2-ISS-036), o singură dată, pe primul apel SLXServer, înainte de orice lucru grafic.
 * Scoate: spațiul de nume al cache-ului per GPU, care exista doar pentru o mașină cu două plăci grafice (tabela cu două
 * rânduri și discover_gpus cereau exact câte o placă din fiecare); pe P5Q, cu un singur GPU, ramura nu se activa niciodată.
 * Numele gg_prepare_cache_namespace rămâne, pentru ca gate4.c să rămână identic octet cu octet. Nimic nu rulează la încărcare. */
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
static const char metal_path[] = "/System/Library/Frameworks/Metal.framework/Versions/A/Metal";
static const uint8_t metal_uuid[] = {0x48,0xf1,0x71,0xcd,0xfa,0xce,0x36,0xbc,0xb4,0x93,0x35,0xd0,0x97,0x29,0x95,0x2e};
static const uint8_t native_nil[] = {0x55,0x48,0x89,0xe5,0x31,0xc0,0x5d,0xc3};
static const uint8_t cache_call[] = {0x4c,0x89,0xf7,0xff,0xd3,0x49,0x89,0xc6};  /* verificat doar ca semnătură a acestui Metal */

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

/* Admitted by the exact WindowServer (gate4.c), the native Metal UUID and the two measured
 * offsets (profile). Resolve only the getter exported by that image.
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
    if(scheduler_tried || !load_objc())return;
    Class base=objc.lookup("_MTLDevice"), accel=objc.lookup("MTLIOAccelDevice"), arch=objc.lookup("MTLTargetDeviceArchitecture");
    SEL sel=objc.selector("targetDeviceArchitecture");
    if(!base||!accel||!arch)return;   /* aceeași admitere ca în 2eb6fbb8 */
    Method method=objc.method(base,sel);
    if(!method||objc.method(accel,sel)!=method) return;
    IMP imp=objc.implementation(method); Dl_info image={0};
    if(!imp||!dladdr((const void *)imp,&image)||!image.dli_fname||strcmp(image.dli_fname,metal_path)||!profile(image.dli_fbase,imp))return;
    /* CORE2 GG-C2-ISS-036: the classic compiler scheduler belongs to the legacy Metal compiler
     * path. Attempted once, on the first SLXServer call, before any graphics work. */
    scheduler_tried=true;select_native_scheduler(image.dli_fbase);
}
