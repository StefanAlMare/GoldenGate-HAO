// GG-USDZ-R14: native read-only check of the Metal devices (families RealityKit may need) and of hardware video decoding
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <VideoToolbox/VideoToolbox.h>
int main(void) {
    @autoreleasepool {
        NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
        printf("GG_MTL devices %lu\n", (unsigned long)all.count);
        for (id<MTLDevice> d in all)
            printf("GG_MTL %s | lowPower %d | removable %d | headless %d | Mac2 %d | Common1 %d | Common2 %d | Common3 %d | Metal3 %d | maxThreadsPerThreadgroup %lu\n",
                   d.name.UTF8String, d.isLowPower, d.isRemovable, d.isHeadless, [d supportsFamily:MTLGPUFamilyMac2],
                   [d supportsFamily:MTLGPUFamilyCommon1], [d supportsFamily:MTLGPUFamilyCommon2], [d supportsFamily:MTLGPUFamilyCommon3],
                   [d supportsFamily:MTLGPUFamilyMetal3], (unsigned long)d.maxThreadsPerThreadgroup.width);
        id<MTLDevice> def = MTLCreateSystemDefaultDevice();
        printf("GG_MTL default %s\n", def ? def.name.UTF8String : "nil");
        printf("GG_VT hardware decode hvc1 %d avc1 %d\n", (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_HEVC),
               (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_H264));
    }
    return 0;
}
