// GG-METAL-KEPLER-R1 — numeric oracle and Binary Archive regression of the K1 probe.
// gg_k1_oracle: the pixel matrix of Bridge.m (R12 candidate, gg_kepler_oracle) on a given device, with the
// same Probe.metallib (sha256 f707fade…): seed pass, then a fragment that reads the framebuffer (gg_fetchN),
// attachments 0 (RGBA8) and 1 (RG16F), 1 and 4 draws. Returns how many of the 4 runs were 256/256 correct.
// gg_k1_archive: R2.1/g2 semantics must still hold with the candidate: nil URL -> archive object;
// the RenderBox archive (Apple-GPU slices only) -> legitimate error, no abort. 0 = both as expected.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int gg_k1_oracle(const char *path, id<MTLDevice> d) {
    @autoreleasepool {
        NSError *error = nil;
        id<MTLLibrary> lib = [d newLibraryWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:path]] error:&error];
        if (!lib) { printf("GG_K1_ORACLE_LIBRARY_FAIL %s\n", error.description.UTF8String); return -1; }
        id<MTLCommandQueue> q = [d newCommandQueue];
        if (!q) return -2;
        int good = 0;
        for (unsigned a = 0; a < 2; ++a) {
            MTLPixelFormat fmt = a ? MTLPixelFormatRG16Float : MTLPixelFormatRGBA8Unorm;
            for (unsigned n = 1; n <= 4; n += 3) {
                @try {
                    id<MTLRenderPipelineState> ps[2] = {nil, nil};
                    for (unsigned k = 0; k < 2; ++k) {
                        MTLRenderPipelineDescriptor *pd = [MTLRenderPipelineDescriptor new];
                        pd.vertexFunction = [lib newFunctionWithName:@"gg_vertex"];
                        pd.fragmentFunction = [lib newFunctionWithName:[NSString stringWithFormat:@"gg_%s%u", k ? "fetch" : "seed", a]];
                        pd.colorAttachments[a].pixelFormat = fmt;
                        error = nil;
                        ps[k] = [d newRenderPipelineStateWithDescriptor:pd error:&error];
                        if (!ps[k]) {
                            const char *why = error.description.UTF8String;
                            printf("GG_K1_ORACLE_PIPELINE_FAIL attachment=%u stage=%u %.200s\n", a, k, why ? why : "?");
                            break;
                        }
                    }
                    if (!ps[0] || !ps[1]) continue;
                    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:16 height:16 mipmapped:NO];
                    td.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead; td.storageMode = MTLStorageModePrivate;
                    id<MTLTexture> t = [d newTextureWithDescriptor:td];
                    id<MTLBuffer> b = [d newBufferWithLength:4096 options:MTLResourceStorageModeShared];
                    if (!t || !b) continue;
                    memset(b.contents, 0, 4096);
                    MTLRenderPassDescriptor *rp = [MTLRenderPassDescriptor renderPassDescriptor];
                    rp.colorAttachments[a].texture = t;
                    rp.colorAttachments[a].loadAction = MTLLoadActionClear;
                    rp.colorAttachments[a].storeAction = MTLStoreActionStore;
                    id<MTLCommandBuffer> cb = [q commandBuffer];
                    id<MTLRenderCommandEncoder> e = [cb renderCommandEncoderWithDescriptor:rp];
                    if (!e) continue;
                    [e setRenderPipelineState:ps[0]];
                    [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
                    [e setRenderPipelineState:ps[1]];
                    for (unsigned k = 0; k < n; ++k) [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
                    [e endEncoding];
                    id<MTLBlitCommandEncoder> blit = [cb blitCommandEncoder];
                    [blit copyFromTexture:t sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0)
                               sourceSize:MTLSizeMake(16, 16, 1) toBuffer:b destinationOffset:0
                   destinationBytesPerRow:256 destinationBytesPerImage:4096];
                    [blit endEncoding]; [cb commit]; [cb waitUntilCompleted];
                    if (cb.status != MTLCommandBufferStatusCompleted) { printf("GG_K1_ORACLE_COMMAND_FAIL\n"); continue; }
                    unsigned correct = 0;
                    const uint8_t *bytes = b.contents;
                    for (unsigned y = 0; y < 16; ++y) for (unsigned x = 0; x < 16; ++x) {
                        const uint8_t *px = bytes + y * 256 + x * 4;
                        if (!a) {
                            const int v[4] = {32 + 16 * n, 64 + 8 * n, 96 + 4 * n, 128 + 2 * n};
                            BOOL ok = YES; for (unsigned k = 0; k < 4; ++k) if (abs((int)px[k] - v[k]) > 1) ok = NO;
                            correct += ok;
                        } else {
                            const uint16_t expected0 = n == 1 ? 0x3200 : 0x3600;
                            const uint16_t expected1 = n == 1 ? 0x3480 : 0x3600;
                            uint16_t r, g; memcpy(&r, px, 2); memcpy(&g, px + 2, 2);
                            correct += (r == expected0 && g == expected1);
                        }
                    }
                    printf("GG_K1_PIXEL device=%s attachment=%u draws=%u correct=%u/256\n", d.name.UTF8String, a, n, correct);
                    good += (correct == 256);
                } @catch (NSException *x) {
                    printf("GG_K1_ORACLE_EXCEPTION attachment=%u %s %.200s\n", a, x.name.UTF8String, x.reason.UTF8String);
                }
            }
        }
        return good;
    }
}

int gg_k1_archive(id<MTLDevice> d) {
    @autoreleasepool {
        int r = 0;
        NSError *error = nil;
        MTLBinaryArchiveDescriptor *nilDesc = [MTLBinaryArchiveDescriptor new];
        id<MTLBinaryArchive> a = [d newBinaryArchiveWithDescriptor:nilDesc error:&error];
        printf("GG_K1_ARCHIVE_NIL device=%s object=%d\n", d.name.UTF8String, a != nil);
        if (!a) r |= 1;
        MTLBinaryArchiveDescriptor *fileDesc = [MTLBinaryArchiveDescriptor new];
        fileDesc.url = [NSURL fileURLWithPath:@"/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib"];
        error = nil;
        id<MTLBinaryArchive> f = [d newBinaryArchiveWithDescriptor:fileDesc error:&error];
        printf("GG_K1_ARCHIVE_RENDERBOX device=%s object=%d error=%d\n", d.name.UTF8String, f != nil, error != nil);
        if (f || !error) r |= 2;
        return r;
    }
}

// Who owns the pipeline-creation IMPs of each device class (Intel must stay with its driver), and which
// image defines FBState / GGK1FBState (no duplicate class name with the candidate).
#include <dlfcn.h>
#include <objc/runtime.h>
static const char *gg_k1_owner(Class c, SEL s) {
    if (!c) return "class-absent";
    IMP imp = class_getMethodImplementation(c, s);
    Dl_info i = {0};
    if (!imp || !dladdr((const void *)imp, &i) || !i.dli_fname) return "?";
    const char *b = strrchr(i.dli_fname, '/');
    return b ? b + 1 : i.dli_fname;
}
void gg_k1_owners(void) {
    const char *cls[2] = {"MTLIGAccelDevice", "NVMTLDevice"};
    SEL sels[3] = {@selector(newRenderPipelineStateWithDescriptor:error:), @selector(newRenderPipelineStateWithDescriptor:options:reflection:error:), @selector(newCommandQueue)};
    for (int k = 0; k < 2; k++) {
        Class c = objc_lookUpClass(cls[k]);
        printf("GG_K1_OWNER class=%s pipeline=%s pipeline_options=%s queue=%s\n", cls[k], gg_k1_owner(c, sels[0]), gg_k1_owner(c, sels[1]), gg_k1_owner(c, sels[2]));
    }
    const char *names[2] = {"FBState", "GGK1FBState"};
    for (int k = 0; k < 2; k++) {
        Class c = objc_lookUpClass(names[k]);
        const char *img = c ? class_getImageName(c) : NULL;
        const char *b = img ? strrchr(img, '/') : NULL;
        printf("GG_K1_CLASS name=%s image=%s\n", names[k], c ? (b ? b + 1 : img) : "absent");
    }
}
