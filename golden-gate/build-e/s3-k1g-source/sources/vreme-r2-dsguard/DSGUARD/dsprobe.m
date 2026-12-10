// GG-VREME-R2 P3/P4 — proba privată DSGUARD r2 (pipeline + render pass); P4 adaugă cazurile f_* (focus.inc) (fără instalare). Un caz pe proces:
//   dsprobe <intel|nvidia> <caz>
//   ctl     : fără gardă, pipeline Depth32Float + Stencil8 → așteptat: aserția Metal din Vremea (abort)
//   pipe    : cu gardă, pipeline-ul pe toate cele 4 căi (sync opt, sync err, async, async opt) + desen cu texturi SEPARATE D32F și S8
//   comb    : cu gardă, pipeline cerut separat, desen cu o singură textură combinată D32F_S8 pe ambele atașamente (ce ar face o gardă de pass)
//   msaa    : ca pipe, dar 4 eșantioane (ca Vremea: Stencil8 samples=4) cu rezolvarea culorii
//   msaac   : ca comb, cu 4 eșantioane
//   load    : ca pipe, în DOUĂ pass-uri (al doilea face Load pe adâncime/stencil); loadm = la fel cu 4 eșantioane
//   par     : ca pipe, prin parallelRenderCommandEncoder
//   neatins : cu gardă, pipeline-uri doar adâncime, doar stencil, combinat identic, fără adâncime/stencil → garda nu atinge nimic
// Mediu: GG_DS_LIB = candidatul (dylib); GG_DS_K1F = 1 → armează întâi K1f INSTALAT (libmetal-framebuffer, TEXGUARD, BUFCOH), ca în Vremea.
// Desenul: stânga roșu cu stencil=1 (z .5), apoi verde peste tot cu stencil==1 (z .3), apoi alb peste tot cu adâncime (z .6).
//   Corect: stânga VERDE, dreapta ALB. Stencil ignorat → dreapta verde; adâncime ignorată → stânga albă.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef int (*IFn)(void); typedef int (*ArmFn)(const char *); typedef void (*SFn)(unsigned *, unsigned *, unsigned *);
static SFn stats, pstats;
static void st(const char *w) { unsigned f = 0, s = 0, d = 0, pf = 0, ps = 0, pc = 0; if (stats) stats(&f, &s, &d); if (pstats) pstats(&pf, &ps, &pc);
    printf("DS STAT %s fixed=%u seen=%u devices=%u pass_combined=%u pass_skip=%u commandbuffers=%u\n", w, f, s, d, pf, ps, pc); fflush(stdout); }
static NSString *src = @"#include <metal_stdlib>\nusing namespace metal;\nstruct V { float4 p [[position]]; };\n"
  "vertex V vs(uint vid [[vertex_id]], constant float4 *q [[buffer(0)]]) { V o; o.p = q[vid]; return o; }\n"
  "fragment float4 fs(constant float4 &c [[buffer(0)]]) { return c; }\n";
static id<MTLDevice> pick(const char *g) {
    for (id<MTLDevice> d in MTLCopyAllDevices()) {
        BOOL intel = [d.name rangeOfString:@"Intel"].location != NSNotFound;
        if ((!strcmp(g, "intel") && intel) || (!strcmp(g, "nvidia") && !intel)) return d;
    }
    return nil;
}
static MTLRenderPipelineDescriptor *desc(id<MTLLibrary> lib, MTLPixelFormat dp, MTLPixelFormat sp, NSUInteger samples) {
    MTLRenderPipelineDescriptor *d = [MTLRenderPipelineDescriptor new];
    d.vertexFunction = [lib newFunctionWithName:@"vs"]; d.fragmentFunction = [lib newFunctionWithName:@"fs"];
    d.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm; d.depthAttachmentPixelFormat = dp; d.stencilAttachmentPixelFormat = sp;
    d.rasterSampleCount = samples; d.label = @"gg-dsprobe";
    return d;
}
static id<MTLDepthStencilState> dss(id<MTLDevice> dev, MTLCompareFunction sc, MTLStencilOperation op) {
    MTLDepthStencilDescriptor *d = [MTLDepthStencilDescriptor new];
    d.depthCompareFunction = MTLCompareFunctionLess; d.depthWriteEnabled = YES;
    MTLStencilDescriptor *s = [MTLStencilDescriptor new]; s.stencilCompareFunction = sc; s.depthStencilPassOperation = op;
    d.frontFaceStencil = s; d.backFaceStencil = s;
    return [dev newDepthStencilStateWithDescriptor:d];
}
static id<MTLTexture> tex(id<MTLDevice> dev, MTLPixelFormat f, NSUInteger samples, MTLTextureUsage u) {
    MTLTextureDescriptor *t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:64 height:64 mipmapped:NO];
    t.storageMode = MTLStorageModePrivate; t.usage = u; t.sampleCount = samples; if (samples > 1) t.textureType = MTLTextureType2DMultisample;
    return [dev newTextureWithDescriptor:t];
}
static void quad(id<MTLRenderCommandEncoder> e, float x0, float x1, float z, float r, float g, float b) {
    float q[16] = { x0,-1,z,1, x1,-1,z,1, x0,1,z,1, x1,1,z,1 }; float c[4] = { r, g, b, 1 };
    [e setVertexBytes:q length:sizeof q atIndex:0]; [e setFragmentBytes:c length:sizeof c atIndex:0];
    [e drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4];
}
static int draw(id<MTLDevice> dev, id<MTLRenderPipelineState> ps, BOOL combined, NSUInteger samples, BOOL twopass, BOOL parallel) {
    id<MTLTexture> color = tex(dev, MTLPixelFormatRGBA8Unorm, samples, MTLTextureUsageRenderTarget);
    id<MTLTexture> resolve = samples > 1 ? tex(dev, MTLPixelFormatRGBA8Unorm, 1, MTLTextureUsageRenderTarget) : nil;
    id<MTLTexture> depth = tex(dev, combined ? MTLPixelFormatDepth32Float_Stencil8 : MTLPixelFormatDepth32Float, samples, MTLTextureUsageRenderTarget);
    id<MTLTexture> sten = combined ? depth : tex(dev, MTLPixelFormatStencil8, samples, MTLTextureUsageRenderTarget);
    if (!color || !depth || !sten || (samples > 1 && !resolve)) { printf("DS DESEN texturi lipsă\n"); return 1; }
    MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
    p.colorAttachments[0].texture = color; p.colorAttachments[0].loadAction = MTLLoadActionClear; p.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 1, 1);
    if (resolve) { p.colorAttachments[0].resolveTexture = resolve; p.colorAttachments[0].storeAction = MTLStoreActionMultisampleResolve; }
    else p.colorAttachments[0].storeAction = MTLStoreActionStore;
    p.depthAttachment.texture = depth; p.depthAttachment.loadAction = MTLLoadActionClear; p.depthAttachment.clearDepth = 1; p.depthAttachment.storeAction = MTLStoreActionDontCare;
    p.stencilAttachment.texture = sten; p.stencilAttachment.loadAction = MTLLoadActionClear; p.stencilAttachment.clearStencil = 0; p.stencilAttachment.storeAction = MTLStoreActionDontCare;
    id<MTLCommandQueue> q = [dev newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
    id<MTLParallelRenderCommandEncoder> pe = nil; id<MTLRenderCommandEncoder> e = nil;
    if (twopass) { p.depthAttachment.storeAction = MTLStoreActionStore; p.stencilAttachment.storeAction = MTLStoreActionStore;
        if (!resolve) p.colorAttachments[0].storeAction = MTLStoreActionStore; else p.colorAttachments[0].storeAction = MTLStoreActionStoreAndMultisampleResolve; }
    if (parallel) { pe = [cb parallelRenderCommandEncoderWithDescriptor:p]; e = [pe renderCommandEncoder]; } else e = [cb renderCommandEncoderWithDescriptor:p];
    if (!e) { printf("DS DESEN encoder nil\n"); return 1; }
    [e setRenderPipelineState:ps];
    [e setDepthStencilState:dss(dev, MTLCompareFunctionAlways, MTLStencilOperationReplace)]; [e setStencilReferenceValue:1]; quad(e, -1, 0, .5, 1, 0, 0);
    if (twopass) {   // al doilea pass: Load pe culoare, adâncime și stencil (o textură nouă de descriptor, aceleași texturi)
        [e endEncoding];
        MTLRenderPassDescriptor *p2 = [p copy];
        p2.colorAttachments[0].loadAction = MTLLoadActionLoad; p2.depthAttachment.loadAction = MTLLoadActionLoad; p2.stencilAttachment.loadAction = MTLLoadActionLoad;
        p2.colorAttachments[0].storeAction = resolve ? MTLStoreActionMultisampleResolve : MTLStoreActionStore;
        p2.depthAttachment.storeAction = MTLStoreActionDontCare; p2.stencilAttachment.storeAction = MTLStoreActionDontCare;
        e = [cb renderCommandEncoderWithDescriptor:p2];
        if (!e) { printf("DS DESEN encoder 2 nil\n"); return 1; }
        [e setRenderPipelineState:ps]; [e setStencilReferenceValue:1];
    }
    [e setDepthStencilState:dss(dev, MTLCompareFunctionEqual, MTLStencilOperationKeep)]; quad(e, -1, 1, .3, 0, 1, 0);
    [e setDepthStencilState:dss(dev, MTLCompareFunctionAlways, MTLStencilOperationKeep)]; quad(e, -1, 1, .6, 1, 1, 1);
    [e endEncoding]; if (pe && !twopass) [pe endEncoding];
    id<MTLBuffer> out = [dev newBufferWithLength:64 * 64 * 4 options:MTLResourceStorageModeShared];
    id<MTLBlitCommandEncoder> b = [cb blitCommandEncoder];
    [b copyFromTexture:(resolve ?: color) sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(64, 64, 1)
              toBuffer:out destinationOffset:0 destinationBytesPerRow:256 destinationBytesPerImage:256 * 64];
    [b endEncoding]; [cb commit]; [cb waitUntilCompleted];
    if (cb.error) { printf("DS DESEN eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return 1; }
    const uint8_t *px = out.contents, *l = px + 32 * 256 + 16 * 4, *r = px + 32 * 256 + 48 * 4;
    int okL = l[0] < 30 && l[1] > 225 && l[2] < 30, okR = r[0] > 225 && r[1] > 225 && r[2] > 225;
    printf("DS DESEN %s%s%s samples=%lu stânga=%u,%u,%u (verde) dreapta=%u,%u,%u (alb) → %s\n", combined ? "combinat" : "separat", twopass ? " 2pass" : "", parallel ? " paralel" : "", (unsigned long)samples,
           l[0], l[1], l[2], r[0], r[1], r[2], okL && okR ? "CORECT" : (!okR && r[1] > 225 && r[0] < 30 ? "GREȘIT: stencil ignorat" : (!okL && l[0] > 225 ? "GREȘIT: adâncime ignorată" : "GREȘIT")));
    return okL && okR ? 0 : 1;
}
#include "focus.inc"
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (argc < 3) { printf("folosire: dsprobe intel|nvidia caz\n"); return 2; }
    const char *g = argv[1], *c = argv[2];
    void *k = NULL;
    if (getenv("GG_DS_K1F")) {
        const char *kp = getenv("GG_DS_K1F_PATH") ? getenv("GG_DS_K1F_PATH") : "/usr/lib/hao/libGGKeplerFramebuffer.dylib";
        k = dlopen(kp, RTLD_NOW | RTLD_LOCAL); printf("DS K1F cale: %s\n", kp); ArmFn arm = k ? (ArmFn)dlsym(k, "gg_hao_kepler_arm") : NULL;
        printf("DS K1F instalat: %s\n", arm ? "armare..." : dlerror()); if (arm) printf("DS K1F gg_hao_kepler_arm=%d\n", arm("/usr/lib/hao"));
    }
    if (strcmp(c, "ctl")) {
        const char *p = getenv("GG_DS_LIB"); void *h = p ? dlopen(p, RTLD_NOW | RTLD_LOCAL) : k;   // fără GG_DS_LIB: garda integrată în K1f
        IFn inst = h ? (IFn)dlsym(h, "gg_hao_dsguard_install") : NULL; stats = h ? (SFn)dlsym(h, "gg_hao_dsguard_stats") : NULL; pstats = h ? (SFn)dlsym(h, "gg_hao_dsguard_pass_stats") : NULL;
        if (!inst) { printf("DS REZ EȘUAT: candidatul nu se încarcă (%s)\n", h ? "fără gg_hao_dsguard_install" : dlerror()); return 3; }
        printf("DS gardă gg_hao_dsguard_install=%d\n", inst());
    }
    id<MTLDevice> dev = pick(g);
    if (!dev) { printf("DS REZ SĂRIT: fără GPU %s\n", g); return 0; }
    printf("DS GPU %s (%s) apple=%d\n", dev.name.UTF8String, object_getClassName(dev), [dev supportsFamily:MTLGPUFamilyApple1]);
    NSError *err = nil; id<MTLLibrary> lib = [dev newLibraryWithSource:src options:nil error:&err];
    if (!lib) { printf("DS REZ EȘUAT: biblioteca de shadere: %s\n", err.localizedDescription.UTF8String); return 1; }
    if (!strncmp(c, "f_", 2)) return focus(dev, lib, c);
    NSUInteger samples = (!strcmp(c, "msaa") || !strcmp(c, "msaac") || !strcmp(c, "loadm")) ? 4 : 1;
    MTLRenderPipelineDescriptor *sep = desc(lib, MTLPixelFormatDepth32Float, MTLPixelFormatStencil8, samples);
    if (!strcmp(c, "ctl")) {
        printf("DS control: cer pipeline-ul separat fără gardă (așteptat: aserția Metal)\n");
        id ps = [dev newRenderPipelineStateWithDescriptor:sep error:&err];
        printf("DS REZ %s: pipeline=%s err=%s\n", ps ? "NEAȘTEPTAT (n-a căzut)" : "EROARE FĂRĂ ABORT", ps ? "da" : "nu", err ? err.localizedDescription.UTF8String : "-");
        return 1;
    }
    if (!strcmp(c, "neatins")) {
        MTLPixelFormat F[4][2] = { { MTLPixelFormatDepth32Float, MTLPixelFormatInvalid }, { MTLPixelFormatInvalid, MTLPixelFormatStencil8 },
                                   { MTLPixelFormatDepth32Float_Stencil8, MTLPixelFormatDepth32Float_Stencil8 }, { MTLPixelFormatInvalid, MTLPixelFormatInvalid } };
        int bad = 0; st("înainte");
        for (int i = 0; i < 4; i++) { id ps = [dev newRenderPipelineStateWithDescriptor:desc(lib, F[i][0], F[i][1], 1) error:&err];
            printf("DS neatins depth=%lu stencil=%lu → %s\n", (unsigned long)F[i][0], (unsigned long)F[i][1], ps ? "creat" : err.localizedDescription.UTF8String); bad |= !ps; }
        unsigned f = 0; if (stats) stats(&f, NULL, NULL); st("după");
        printf("DS REZ %s\n", !bad && f == 0 ? "PASS (nimic convertit, toate create)" : "FAIL"); return !bad && f == 0 ? 0 : 1;
    }
    st("înainte");
    __block id a3 = nil, a4 = nil; dispatch_semaphore_t sem = dispatch_semaphore_create(0);
    id p1 = [dev newRenderPipelineStateWithDescriptor:sep options:MTLPipelineOptionNone reflection:nil error:&err];
    id p2 = [dev newRenderPipelineStateWithDescriptor:sep error:&err];
    [dev newRenderPipelineStateWithDescriptor:sep completionHandler:^(id<MTLRenderPipelineState> s, NSError *e) { a3 = s; dispatch_semaphore_signal(sem); }];
    dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC));
    [dev newRenderPipelineStateWithDescriptor:sep options:MTLPipelineOptionNone completionHandler:^(id<MTLRenderPipelineState> s, MTLRenderPipelineReflection *r, NSError *e) { a4 = s; dispatch_semaphore_signal(sem); }];
    dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC));
    printf("DS căi: sync_opt=%d sync_err=%d async=%d async_opt=%d; descriptorul aplicației după: depth=%lu stencil=%lu (neschimbat = 252/253)\n",
           p1 != nil, p2 != nil, a3 != nil, a4 != nil, (unsigned long)sep.depthAttachmentPixelFormat, (unsigned long)sep.stencilAttachmentPixelFormat);
    st("după căi");
    if (!p1 || !p2 || !a3 || !a4) { printf("DS REZ FAIL: o cale n-a creat pipeline-ul (%s)\n", err ? err.localizedDescription.UTF8String : "-"); return 1; }
    int r = draw(dev, p1, !strcmp(c, "comb") || !strcmp(c, "msaac"), samples, !strncmp(c, "load", 4), !strcmp(c, "par"));
    st("după desen");
    printf("DS REZ %s\n", r == 0 ? "PASS" : "FAIL"); return r;
}}
