// GG-GLPIN-R2 (din GG-CMIO-R14, aceeași logică) — fixture privat (proces propriu, nesemnat): exersează GL / CoreImage / Metal pe un worker GCD sau pe un fir propriu,
// apoi așteaptă ieșirea workerului. Spionul TSD (DYLD_INSERT_LIBRARIES) arată ce destructor se înregistrează și ce imagine se descarcă.
// Utilizare: gg_glpin_probe <cgl|ci|cigl|mtl|unload> [secunde_asteptare] [own]
// GG_MTL_FIRST=1: cere întâi dispozitivele Metal (MTLCopyAllDevices), ca un proces real care folosește Metal → adaptorul (prin __interpose) instalează garda GLPIN.
#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>
#import <Metal/Metal.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <stdlib.h>

static void say(const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
    fflush(stderr);
}

static const CGLPixelFormatAttribute kAttrs[] = {
    kCGLPFAAccelerated, kCGLPFAAllowOfflineRenderers, kCGLPFAColorSize, (CGLPixelFormatAttribute)24, (CGLPixelFormatAttribute)0
};

static void do_cgl(void) {
    CGLPixelFormatObj pf = NULL;
    GLint nv = 0;
    CGLError e = CGLChoosePixelFormat(kAttrs, &pf, &nv);
    say("CGLChoosePixelFormat err=%d ecrane_virtuale=%d\n", (int)e, (int)nv);
    if (e || !pf) return;
    CGLContextObj cx = NULL;
    e = CGLCreateContext(pf, NULL, &cx);
    say("CGLCreateContext err=%d\n", (int)e);
    if (!e && cx) {
        for (GLint v = 0; v < nv; v++) {
            GLint rid = 0;
            CGLDescribePixelFormat(pf, v, kCGLPFARendererID, &rid);
            CGLError e2 = CGLSetVirtualScreen(cx, v);
            CGLSetCurrentContext(cx);
            const GLubyte *r = glGetString(GL_RENDERER);
            say("  ecran virtual %d renderer 0x%x set=%d GL_RENDERER=%s\n", (int)v, (int)rid, (int)e2, r ? (const char *)r : "(null)");
            glFinish();
        }
        CGLSetCurrentContext(NULL);
        CGLDestroyContext(cx);
        say("CGL: context distrus\n");
    }
    CGLDestroyPixelFormat(pf);
}

static void ci_render(CIContext *c, const char *tag) {
    if (!c) { say("CI(%s): context nul\n", tag); return; }
    CIImage *im = [[CIImage imageWithColor:[CIColor colorWithRed:0.2 green:0.4 blue:0.6]] imageByCroppingToRect:CGRectMake(0, 0, 640, 480)];
    CIFilter *f = [CIFilter filterWithName:@"CIGaussianBlur" keysAndValues:kCIInputImageKey, im, kCIInputRadiusKey, @4.0, nil];
    CIImage *out = [f.outputImage imageByCroppingToRect:CGRectMake(0, 0, 640, 480)];
    CGImageRef cg = [c createCGImage:out fromRect:CGRectMake(0, 0, 640, 480)];
    say("CI(%s): createCGImage=%p\n", tag, (void *)cg);
    if (cg) CGImageRelease(cg);
}

static void do_ci(void) {
    @autoreleasepool {
        CIContext *c = [CIContext context];
        ci_render(c, "implicit");
    }
}

static void do_cigl(void) {
    CGLPixelFormatObj pf = NULL;
    CGLContextObj cx = NULL;
    GLint nv = 0;
    CGLError e = CGLChoosePixelFormat(kAttrs, &pf, &nv);
    if (!e && pf) e = CGLCreateContext(pf, NULL, &cx);
    say("CI-GL: CGL err=%d\n", (int)e);
    if (!e && cx) {
        @autoreleasepool {
            CIContext *c = [CIContext contextWithCGLContext:cx pixelFormat:pf colorSpace:nil options:nil];
            ci_render(c, "cgl");
        }
        CGLSetCurrentContext(NULL);
        CGLDestroyContext(cx);
    }
    if (pf) CGLDestroyPixelFormat(pf);
}

static void do_mtl(void) {
    @autoreleasepool {
        NSArray<id<MTLDevice>> *ds = MTLCopyAllDevices();
        say("Metal: %lu dispozitive\n", (unsigned long)ds.count);
        for (id<MTLDevice> d in ds) {
            NSError *er = nil;
            NSString *src = @"#include <metal_stdlib>\nusing namespace metal;\nkernel void k(device float *a [[buffer(0)]], uint i [[thread_position_in_grid]]) { a[i] = a[i] * 2.0; }";
            id<MTLLibrary> lib = [d newLibraryWithSource:src options:nil error:&er];
            id<MTLFunction> fn = lib ? [lib newFunctionWithName:@"k"] : nil;
            id<MTLComputePipelineState> ps = fn ? [d newComputePipelineStateWithFunction:fn error:&er] : nil;
            say("  %s: biblioteca=%d functie=%d pipeline=%d %s\n", d.name.UTF8String, lib != nil, fn != nil, ps != nil,
                er ? er.localizedDescription.UTF8String : "");
        }
    }
}

static void do_unload(void) {
    do_cgl();
    const char *path = "/System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/GeForceGLDriver";
    int n = 0;
    for (; n < 40; n++) {
        void *h = dlopen(path, RTLD_NOLOAD);
        if (!h) break;
        dlclose(h);
        dlclose(h);
    }
    say("unload: GeForceGLDriver %s dupa %d iteratii dlclose\n", dlopen(path, RTLD_NOLOAD) ? "INCA INCARCAT" : "DESCARCAT", n);
}

static void run(const char *sc) {
    if (!strcmp(sc, "cgl")) do_cgl();
    else if (!strcmp(sc, "ci")) do_ci();
    else if (!strcmp(sc, "cigl")) do_cigl();
    else if (!strcmp(sc, "mtl")) do_mtl();
    else if (!strcmp(sc, "unload")) do_unload();
    else say("scenariu necunoscut: %s\n", sc);
}

static void *thr(void *a) { run((const char *)a); return NULL; }

int main(int argc, char **argv) {
    const char *sc = argc > 1 ? argv[1] : "cgl";
    int idle = argc > 2 ? atoi(argv[2]) : 20;
    int own = argc > 3 && !strcmp(argv[3], "own");
    say("PROBA %s asteptare=%d fir=%s pid=%d\n", sc, idle, own ? "propriu" : "worker GCD", (int)getpid());
    if (getenv("GG_MTL_FIRST")) {
        @autoreleasepool { NSArray *ds = MTLCopyAllDevices(); say("MTL_FIRST: %lu dispozitive\n", (unsigned long)ds.count); }
        usleep(300000); /* coada GLPIN e asincronă */
    }
    if (own) {
        pthread_t t;
        pthread_create(&t, NULL, thr, (void *)sc);
        pthread_join(t, NULL);
        say("firul propriu a ieșit\n");
    } else {
        dispatch_semaphore_t s = dispatch_semaphore_create(0);
        dispatch_async(dispatch_get_global_queue(0, 0), ^{ run(sc); dispatch_semaphore_signal(s); });
        dispatch_semaphore_wait(s, DISPATCH_TIME_FOREVER);
        say("scenariu terminat; astept %d s (ieșirea workerului GCD)\n", idle);
    }
    sleep((unsigned)idle);
    say("GL_DRIVER_LA_FINAL %s\n", dlopen("/System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS/GeForceGLDriver", RTLD_NOLOAD) ? "INCARCAT" : "DESCARCAT");
    say("SUPRAVIETUIT (fara cadere)\n");
    return 0;
}
