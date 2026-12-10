// GG-VREME-R3 — verificarea automată a CPUGUARD r1 integrat în K1f-ds4 (fără instalare, fără Vremea). Un caz pe proces:
//   cpuprobe <intel|nvidia> <caz>     mediu: GG_CG_K1F_PATH = biblioteca probată (armată prin gg_hao_kepler_arm, ca în procesele HAO)
//   ctl_priv  : garda OPRITĂ (GG_CPUGUARD_DISABLE=1): replaceRegion pe textură Private → driverul scrie fără mapare CPU (informativ)
//   ctl_empty : garda OPRITĂ: replaceRegion pe textură purgeable golită (Empty) (informativ)
//   priv4     : replaceRegion 4 arg. pe Private RGBA8 → datele exacte (verificate prin blit propriu)
//   priv6     : replaceRegion 6 arg. pe Private 2DArray, felia 1 → exact
//   privr8    : Private R8 61×37, rând de 67 octeți (nealiniat) → exact
//   privget   : getBytes 4 și 6 arg. din Private → exact
//   empty     : Managed golită (Empty): replaceRegion și getBytes → fără cădere, sărite (2)
//   volatile  : Managed Volatile: încărcare + citire corecte, starea rămâne Volatile
//   normal    : Managed NonVolatile: drumul original, neatins (contoarele gărzii 0), date exacte
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef int (*ArmFn)(const char *); typedef void (*CFn)(unsigned *, unsigned *, unsigned *, unsigned *, unsigned *, unsigned *);
static CFn cst;
static void stat_(unsigned v[6]) { memset(v, 0, 6 * sizeof *v); if (cst) cst(&v[0], &v[1], &v[2], &v[3], &v[4], &v[5]); }
static id<MTLDevice> pick(const char *g) {
    for (id<MTLDevice> d in MTLCopyAllDevices()) {
        BOOL intel = [d.name rangeOfString:@"Intel"].location != NSNotFound;
        if ((!strcmp(g, "intel") && intel) || (!strcmp(g, "nvidia") && !intel)) return d;
    }
    return nil;
}
static id<MTLTexture> tex(id<MTLDevice> d, MTLPixelFormat f, NSUInteger w, NSUInteger h, MTLStorageMode m, MTLTextureType t, NSUInteger slices) {
    MTLTextureDescriptor *x = [MTLTextureDescriptor new]; x.textureType = t; x.pixelFormat = f; x.width = w; x.height = h;
    x.arrayLength = slices; x.storageMode = m; x.usage = MTLTextureUsageShaderRead; return [d newTextureWithDescriptor:x];
}
static void fill(uint8_t *p, size_t n, unsigned seed) { for (size_t i = 0; i < n; i++) p[i] = (uint8_t)(i * 131u + seed * 17u + (i >> 7)); }
// citire independentă de gardă: blit textură → buffer Shared
static NSData *readBack(id<MTLDevice> d, id<MTLTexture> t, NSUInteger slice, NSUInteger w, NSUInteger h, NSUInteger bpp) {
    NSUInteger bpr = (w * bpp + 255) / 256 * 256; id<MTLBuffer> b = [d newBufferWithLength:bpr * h options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
    [e copyFromTexture:t sourceSlice:slice sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(w, h, 1) toBuffer:b
     destinationOffset:0 destinationBytesPerRow:bpr destinationBytesPerImage:bpr * h];
    [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
    if (cb.error) { printf("CG eroare GPU la citirea de control: %s\n", cb.error.localizedDescription.UTF8String); return nil; }
    NSMutableData *o = [NSMutableData dataWithLength:w * bpp * h]; const uint8_t *s = b.contents;
    for (NSUInteger y = 0; y < h; y++) memcpy((uint8_t *)o.mutableBytes + y * w * bpp, s + y * bpr, w * bpp);
    return o;
}
static int same(const uint8_t *a, NSUInteger abpr, const uint8_t *b, NSUInteger w, NSUInteger h, NSUInteger bpp, const char *what) {
    for (NSUInteger y = 0; y < h; y++) if (memcmp(a + y * abpr, b + y * w * bpp, w * bpp)) {
        printf("CG %s: DIFERIT la rândul %lu\n", what, (unsigned long)y); return 0; }
    printf("CG %s: date exacte (%lux%lu)\n", what, (unsigned long)w, (unsigned long)h); return 1;
}
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (argc < 3) { printf("folosire: cpuprobe intel|nvidia caz\n"); return 2; }
    const char *g = argv[1], *c = argv[2], *kp = getenv("GG_CG_K1F_PATH");
    void *k = kp ? dlopen(kp, RTLD_NOW | RTLD_LOCAL) : NULL; ArmFn arm = k ? (ArmFn)dlsym(k, "gg_hao_kepler_arm") : NULL;
    if (!arm) { printf("CG REZ EȘUAT: biblioteca nu se încarcă (%s)\n", k ? "fără gg_hao_kepler_arm" : dlerror()); return 3; }
    printf("CG K1F %s gg_hao_kepler_arm=%d\n", kp, arm("/usr/lib/hao"));
    cst = (CFn)dlsym(k, "gg_hao_cpuguard_stats"); int (*state)(void) = (int (*)(void))dlsym(k, "gg_hao_cpuguard_state");
    printf("CG gardă stare=%d\n", state ? state() : -9);
    id<MTLDevice> d = pick(g);
    if (!d) { printf("CG REZ SĂRIT: fără GPU %s\n", g); return 0; }
    printf("CG GPU %s (%s)\n", d.name.UTF8String, object_getClassName(d));
    unsigned v[6]; int ok = 0;
    if (!strcmp(c, "ctl_priv") || !strcmp(c, "priv4")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 64, 64, MTLStorageModePrivate, MTLTextureType2D, 1);
        uint8_t src[64 * 4 * 64]; fill(src, sizeof src, 1);
        printf("CG replaceRegion pe Private %s…\n", object_getClassName(t));
        [t replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 withBytes:src bytesPerRow:256];
        if (!strcmp(c, "ctl_priv")) { printf("CG REZ INFO: fără gardă, replaceRegion pe Private NU a căzut\n"); return 0; }
        NSData *o = readBack(d, t, 0, 64, 64, 4); stat_(v);
        ok = o && same(src, 256, o.bytes, 64, 64, 4, "priv4") && v[0] == 1;
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "priv6")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 32, 32, MTLStorageModePrivate, MTLTextureType2DArray, 2);
        uint8_t src[32 * 4 * 32]; fill(src, sizeof src, 2);
        [t replaceRegion:MTLRegionMake2D(0, 0, 32, 32) mipmapLevel:0 slice:1 withBytes:src bytesPerRow:128 bytesPerImage:128 * 32];
        NSData *o = readBack(d, t, 1, 32, 32, 4); stat_(v);
        ok = o && same(src, 128, o.bytes, 32, 32, 4, "priv6 felia 1") && v[0] == 1;
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "privr8")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatR8Unorm, 61, 37, MTLStorageModePrivate, MTLTextureType2D, 1);
        uint8_t *src = malloc(67 * 36 + 61); fill(src, 67 * 36 + 61, 3);       // ultimul rând: doar 61 de octeți, ca în memoria aplicației
        [t replaceRegion:MTLRegionMake2D(0, 0, 61, 37) mipmapLevel:0 withBytes:src bytesPerRow:67];
        NSData *o = readBack(d, t, 0, 61, 37, 1); stat_(v);
        ok = o && same(src, 67, o.bytes, 61, 37, 1, "privr8 rând nealiniat") && v[0] == 1; free(src);
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "privget")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 48, 40, MTLStorageModePrivate, MTLTextureType2D, 1);
        uint8_t src[48 * 4 * 40]; fill(src, sizeof src, 4);
        id<MTLBuffer> b = [d newBufferWithBytes:src length:sizeof src options:MTLResourceStorageModeShared];
        id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
        [e copyFromBuffer:b sourceOffset:0 sourceBytesPerRow:192 sourceBytesPerImage:192 * 40 sourceSize:MTLSizeMake(48, 40, 1) toTexture:t
         destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
        [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
        uint8_t o4[200 * 40], o6[200 * 40]; memset(o4, 0, sizeof o4); memset(o6, 0, sizeof o6);
        [t getBytes:o4 bytesPerRow:200 fromRegion:MTLRegionMake2D(0, 0, 48, 40) mipmapLevel:0];
        [t getBytes:o6 bytesPerRow:200 bytesPerImage:200 * 40 fromRegion:MTLRegionMake2D(0, 0, 48, 40) mipmapLevel:0 slice:0];
        stat_(v);
        uint8_t a4[192 * 40], a6[192 * 40];
        for (int y = 0; y < 40; y++) { memcpy(a4 + y * 192, o4 + y * 200, 192); memcpy(a6 + y * 192, o6 + y * 200, 192); }
        ok = same(src, 192, a4, 48, 40, 4, "getBytes 4 arg.") & same(src, 192, a6, 48, 40, 4, "getBytes 6 arg."); ok = ok && v[1] == 2;
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "ctl_empty") || !strcmp(c, "empty")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 64, 64, MTLStorageModeManaged, MTLTextureType2D, 1);
        [t setPurgeableState:MTLPurgeableStateEmpty];
        printf("CG stare purgeable după Empty: %lu (4 = Empty)\n", (unsigned long)[t setPurgeableState:MTLPurgeableStateKeepCurrent]);
        uint8_t src[64 * 4 * 64]; fill(src, sizeof src, 5);
        [t replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 withBytes:src bytesPerRow:256];
        [t getBytes:src bytesPerRow:256 fromRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0];
        if (!strcmp(c, "ctl_empty")) { printf("CG REZ INFO: fără gardă, Empty NU a căzut\n"); return 0; }
        stat_(v); ok = v[3] == 2;
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "volatile")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 64, 64, MTLStorageModeManaged, MTLTextureType2D, 1);
        [t setPurgeableState:MTLPurgeableStateVolatile];
        uint8_t src[64 * 4 * 64], o[64 * 4 * 64]; fill(src, sizeof src, 6); memset(o, 0, sizeof o);
        [t replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 withBytes:src bytesPerRow:256];
        [t getBytes:o bytesPerRow:256 fromRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0];
        MTLPurgeableState s = [t setPurgeableState:MTLPurgeableStateKeepCurrent]; stat_(v);
        printf("CG stare la final: %lu (3 = Volatile)\n", (unsigned long)s);
        ok = same(src, 256, o, 64, 64, 4, "volatile") && s == MTLPurgeableStateVolatile && v[2] >= 2;
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else if (!strcmp(c, "normal")) {
        id<MTLTexture> t = tex(d, MTLPixelFormatRGBA8Unorm, 64, 64, MTLStorageModeManaged, MTLTextureType2D, 1);
        uint8_t src[64 * 4 * 64], o[64 * 4 * 64]; fill(src, sizeof src, 7); memset(o, 0, sizeof o);
        [t replaceRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0 withBytes:src bytesPerRow:256];
        [t getBytes:o bytesPerRow:256 fromRegion:MTLRegionMake2D(0, 0, 64, 64) mipmapLevel:0]; stat_(v);
        ok = same(src, 256, o, 64, 64, 4, "normal") && !v[0] && !v[1] && !v[2] && !v[3] && !v[4];
        printf("CG STAT up=%u down=%u volatile=%u sărite=%u eșuate=%u clase=%u\n", v[0], v[1], v[2], v[3], v[4], v[5]);
    } else { printf("CG REZ EȘUAT: caz necunoscut %s\n", c); return 2; }
    printf("CG REZ %s\n", ok ? "PASS" : "FAIL"); return ok ? 0 : 1;
} }
