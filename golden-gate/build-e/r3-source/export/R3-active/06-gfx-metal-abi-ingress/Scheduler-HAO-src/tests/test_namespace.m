#import <Foundation/Foundation.h>
#include <assert.h>
#include <dlfcn.h>
static int test_address(const void *,Dl_info *);
#define dladdr test_address
#import "../source/cache_namespace.c"
#undef dladdr
@interface GGDeviceTest : NSObject
- (id)targetDeviceArchitecture;
@end
static id native_result;
@implementation GGDeviceTest
- (id)targetDeviceArchitecture { return native_result; }
@end
@interface MTLIGAccelDevice : GGDeviceTest @end
@implementation MTLIGAccelDevice @end
@interface NVMTLDevice : GGDeviceTest @end
@implementation NVMTLDevice @end
static bool wrong_image;
static int test_address(const void *p,Dl_info *info) {
    if(p==(const void *)[MTLIGAccelDevice class] || p==(const void *)[NVMTLDevice class]) {
        info->dli_fname=wrong_image?"unrelated.dylib":devices[p==(const void *)[NVMTLDevice class]].driver;
        return 1;
    }return dladdr(p,info);
}
int main(void) {
 @autoreleasepool {
    assert(dlopen("/System/Library/Frameworks/Metal.framework/Versions/A/Metal",RTLD_LOCAL|RTLD_NOW));
    assert(load_objc());msg_id=objc.send;
    assert(objc.lookup("MTLTargetDeviceArchitecture"));
    bool pair=discover_gpus();printf("Host PCI display inventory (host target pair=%d): Intel=%u NVIDIA=%u\n",pair,devices[0].matches,devices[1].matches);
    devices[0].device=0x0166;devices[1].device=0x0fd5;
    for(unsigned i=0;i<2;i++){devices[i].architecture=make_id(objc.lookup("MTLTargetDeviceArchitecture"),devices[i].vendor,devices[i].device);assert(devices[i].architecture);}
    SEL sel=objc.selector("targetDeviceArchitecture");native_getter=(id(*)(id,SEL))objc.implementation(objc.method([GGDeviceTest class],sel));
    static char caller,other;cache_caller=&caller;
    id intel=[MTLIGAccelDevice new], nv=[NVMTLDevice new], unknown=[GGDeviceTest new];
    assert(resolve(intel,sel,&caller)==devices[0].architecture);
    assert(resolve(nv,sel,&caller)==devices[1].architecture);
    assert(devices[0].architecture!=devices[1].architecture);
    assert(!resolve(unknown,sel,&caller)); assert(!resolve(nv,sel,&other));
    wrong_image=true;assert(!resolve(intel,sel,&caller));wrong_image=false;
    native_result=[NSObject new];assert(resolve(nv,sel,&caller)==native_result);
    puts("PASS: real Metal architecture objects, native nonnil preserved, two PCI namespaces, other caller/class/provider unchanged.");
 }
}
