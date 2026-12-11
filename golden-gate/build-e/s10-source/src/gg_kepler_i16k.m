// gg_kepler_i16k.m — GG-S10 (K1n): ca gg_kepler_i16.m, plus încărcarea bibliotecii probate din GG_K1N și armarea AIR-I16 în proces.
// gg_kepler_i16.m — GG-ISS-069: proba automată pe fiecare GPU (doar în memoria procesului, nu scrie nimic pe disc).
// Teste: w32 (scriere cu coordonate uint, martor), w16 (scriere cu coordonate ushort = air.write_texture_2d.i16),
// r16 (citire cu coordonate ushort = air.read_texture_2d.i16), mpsb / mpsl (MPSImageBilinearScale / MPSImageLanczosScale 8x8 → 16x16).
// Folosire: gg-kepler-i16 list | gg-kepler-i16 TEST INDEX_GPU. Fiecare test rulează în proces separat (o cădere nu le oprește pe celelalte).
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>

static NSString *const kSrc =
@"#include <metal_stdlib>\nusing namespace metal;\n"
 "kernel void w32(texture2d<float, access::write> t [[texture(0)]], uint2 g [[thread_position_in_grid]]) { t.write(float4(0.25, 0.5, 0.75, 1.0), g); }\n"
 "kernel void w16(texture2d<float, access::write> t [[texture(0)]], ushort2 g [[thread_position_in_grid]]) { t.write(float4(0.25, 0.5, 0.75, 1.0), g); }\n"
 "kernel void r16(texture2d<float, access::read> s [[texture(0)]], texture2d<float, access::write> t [[texture(1)]], ushort2 g [[thread_position_in_grid]]) { t.write(s.read(g), uint2(g)); }\n";

static id<MTLTexture> tex(id<MTLDevice> d, NSUInteger n, uint8_t r, uint8_t g, uint8_t b, uint8_t a)
{
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:n height:n mipmapped:NO];
    td.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    td.storageMode = MTLStorageModeManaged;
    id<MTLTexture> t = [d newTextureWithDescriptor:td];
    if (!t) return nil;
    uint8_t *px = malloc(n * n * 4);
    for (NSUInteger i = 0; i < n * n; i++) { px[4*i] = r; px[4*i+1] = g; px[4*i+2] = b; px[4*i+3] = a; }
    [t replaceRegion:MTLRegionMake2D(0, 0, n, n) mipmapLevel:0 withBytes:px bytesPerRow:n * 4];
    free(px);
    return t;
}

static int check(const char *name, id<MTLCommandBuffer> cb, id<MTLTexture> out, NSUInteger n, int r, int g, int b, int a)
{
    id<MTLBlitCommandEncoder> bl = [cb blitCommandEncoder];
    [bl synchronizeResource:out];
    [bl endEncoding];
    [cb commit];
    [cb waitUntilCompleted];
    if (cb.status != MTLCommandBufferStatusCompleted) {
        printf("REZULTAT %s EROARE_GPU status=%ld %s\n", name, (long)cb.status, cb.error ? cb.error.localizedDescription.UTF8String : "");
        return 2;
    }
    uint8_t *px = calloc(n * n, 4);
    [out getBytes:px bytesPerRow:n * 4 fromRegion:MTLRegionMake2D(0, 0, n, n) mipmapLevel:0];
    NSUInteger ok = 0, untouched = 0;
    for (NSUInteger i = 0; i < n * n; i++) {
        const uint8_t *p = px + 4 * i;
        if (abs(p[0] - r) <= 3 && abs(p[1] - g) <= 3 && abs(p[2] - b) <= 3 && abs(p[3] - a) <= 3) ok++;
        if (p[0] == 0x11 && p[1] == 0x11 && p[2] == 0x11 && p[3] == 0x11) untouched++;
    }
    printf("REZULTAT %s %s corecți=%lu/%lu neatinși=%lu primul=(%u,%u,%u,%u) așteptat=(%d,%d,%d,%d)\n", name,
           ok == n * n ? "PASS" : (untouched == n * n ? "GOL" : "GREȘIT"), (unsigned long)ok, (unsigned long)(n * n),
           (unsigned long)untouched, px[0], px[1], px[2], px[3], r, g, b, a);
    free(px);
    return ok == n * n ? 0 : 1;
}

int main(int argc, char **argv)
{
    @autoreleasepool {
        const char *kp = getenv("GG_K1N");
        if (kp) {
            void *h = dlopen(kp, RTLD_NOW | RTLD_LOCAL);
            if (!h) { printf("K1N dlopen EȘUAT %s\n", dlerror()); return 9; }
            int (*inst)(void) = (int (*)(void))dlsym(h, "gg_hao_air_i16_install");
            printf("K1N încărcat; AIR-I16 install=%d\n", inst ? inst() : -99);
        }
        NSArray<id<MTLDevice>> *devs = MTLCopyAllDevices();
        if (argc < 2 || !strcmp(argv[1], "list")) {
            for (NSUInteger i = 0; i < devs.count; i++)
                printf("GPU %lu %s lowPower=%d removable=%d mps=%d\n", (unsigned long)i, devs[i].name.UTF8String, devs[i].lowPower,
                       devs[i].removable, MPSSupportsMTLDevice(devs[i]));
            return devs.count ? 0 : 3;
        }
        if (argc < 3) return 64;
        NSUInteger idx = (NSUInteger)atoi(argv[2]);
        if (idx >= devs.count) { printf("REZULTAT %s FĂRĂ_GPU %lu\n", argv[1], (unsigned long)idx); return 3; }
        id<MTLDevice> d = devs[idx];
        id<MTLCommandQueue> q = [d newCommandQueue];
        const char *t = argv[1];
        if (!strcmp(t, "mpsb") || !strcmp(t, "mpsl")) {
            if (!MPSSupportsMTLDevice(d)) { printf("REZULTAT %s MPS_NESUPORTAT\n", t); return 4; }
            id<MTLTexture> src = tex(d, 8, 64, 128, 191, 255), dst = tex(d, 16, 0x11, 0x11, 0x11, 0x11);
            MPSImageScale *k = !strcmp(t, "mpsb") ? [[MPSImageBilinearScale alloc] initWithDevice:d] : [[MPSImageLanczosScale alloc] initWithDevice:d];
            if (!k || !src || !dst) { printf("REZULTAT %s NU_SE_CREEAZĂ\n", t); return 5; }
            k.edgeMode = MPSImageEdgeModeClamp; // margini prin repetare: ieșirea constantă e corectă peste tot (în proba de închidere marginile cădeau la zero)
            id<MTLCommandBuffer> cb = [q commandBuffer];
            [k encodeToCommandBuffer:cb sourceTexture:src destinationTexture:dst];
            return check(t, cb, dst, 16, 64, 128, 191, 255);
        }
        NSError *e = nil;
        id<MTLLibrary> lib = [d newLibraryWithSource:kSrc options:nil error:&e];
        if (!lib) { printf("REZULTAT %s BIBLIOTECA_EȘUEAZĂ %s\n", t, e.localizedDescription.UTF8String); return 6; }
        id<MTLFunction> f = [lib newFunctionWithName:@(t)];
        if (!f) { printf("REZULTAT %s FĂRĂ_FUNCȚIE\n", t); return 7; }
        e = nil;
        id<MTLComputePipelineState> ps = [d newComputePipelineStateWithFunction:f error:&e];
        if (!ps) { printf("REZULTAT %s COMPILAREA_EȘUEAZĂ %s\n", t, e.localizedDescription.UTF8String); return 8; }
        id<MTLTexture> src = tex(d, 16, 10, 20, 30, 255), dst = tex(d, 16, 0x11, 0x11, 0x11, 0x11);
        id<MTLCommandBuffer> cb = [q commandBuffer];
        id<MTLComputeCommandEncoder> ce = [cb computeCommandEncoder];
        [ce setComputePipelineState:ps];
        if (!strcmp(t, "r16")) { [ce setTexture:src atIndex:0]; [ce setTexture:dst atIndex:1]; }
        else [ce setTexture:dst atIndex:0];
        [ce dispatchThreadgroups:MTLSizeMake(2, 2, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
        [ce endEncoding];
        if (!strcmp(t, "r16")) return check(t, cb, dst, 16, 10, 20, 30, 255);
        return check(t, cb, dst, 16, 64, 128, 191, 255);
    }
}
