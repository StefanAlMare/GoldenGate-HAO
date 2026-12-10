// GG-HEVC-R20 — probă privată DOAR CITIRE/calcul local: codează 12 cadre sintetice cu encoderul VideoToolbox (software) și le decodează înapoi.
// Întrebare: există pe acest Mac un decodor HEVC (software) real? (R19: „cere HW” = niciun decodor; implicit = inconcludent, date sintetice)
// Control: același circuit pentru H264. Nu scrie fișiere, nu atinge sistemul.
#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#include <stdarg.h>
#include <stdio.h>

static void say(const char *fmt, ...) { va_list ap; va_start(ap, fmt); vfprintf(stderr, fmt, ap); va_end(ap); fflush(stderr); }

static NSMutableArray *g_out;
static void enc_cb(void *r, void *s, OSStatus st, VTEncodeInfoFlags f, CMSampleBufferRef sb) {
    if (!st && sb) [g_out addObject:(__bridge id)sb];
}
static int g_dec_ok, g_dec_err; static OSStatus g_first_err;
static void dec_cb(void *r, void *s, OSStatus st, VTDecodeInfoFlags f, CVImageBufferRef ib, CMTime pts, CMTime dur) {
    if (!st && ib) g_dec_ok++; else { g_dec_err++; if (!g_first_err) g_first_err = st; }
}

static void roundtrip(CMVideoCodecType t, const char *n) {
    say("--- %s\n", n);
    g_out = [NSMutableArray array];
    VTCompressionSessionRef cs = NULL;
    OSStatus st = VTCompressionSessionCreate(NULL, 640, 360, t, NULL, NULL, NULL, enc_cb, NULL, &cs);
    say("  encoder: create=%d\n", (int)st);
    if (st || !cs) return;
    VTSessionSetProperty(cs, kVTCompressionPropertyKey_RealTime, kCFBooleanTrue);
    VTCompressionSessionPrepareToEncodeFrames(cs);
    for (int i = 0; i < 12; i++) {
        CVPixelBufferRef pb = NULL;
        CVPixelBufferCreate(NULL, 640, 360, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, NULL, &pb);
        if (!pb) { say("  pixelbuffer EȘUAT\n"); break; }
        CVPixelBufferLockBaseAddress(pb, 0);
        for (int p = 0; p < 2; p++) {
            uint8_t *b = CVPixelBufferGetBaseAddressOfPlane(pb, p);
            size_t h = CVPixelBufferGetHeightOfPlane(pb, p), bpr = CVPixelBufferGetBytesPerRowOfPlane(pb, p);
            for (size_t y = 0; y < h; y++) for (size_t x = 0; x < bpr; x++) b[y * bpr + x] = (uint8_t)((x + y * 2 + i * 9) & 0xff);
        }
        CVPixelBufferUnlockBaseAddress(pb, 0);
        st = VTCompressionSessionEncodeFrame(cs, pb, CMTimeMake(i, 30), CMTimeMake(1, 30), NULL, NULL, NULL);
        CVPixelBufferRelease(pb);
        if (st) { say("  encode cadru %d: status=%d\n", i, (int)st); break; }
    }
    VTCompressionSessionCompleteFrames(cs, kCMTimeInvalid);
    CFBooleanRef hw = NULL;
    VTSessionCopyProperty(cs, kVTCompressionPropertyKey_UsingHardwareAcceleratedVideoEncoder, NULL, (void *)&hw);
    say("  encoder: %lu cadre codate, hardware=%s\n", (unsigned long)g_out.count, hw ? (CFBooleanGetValue(hw) ? "da" : "nu") : "?");
    if (hw) CFRelease(hw);
    VTCompressionSessionInvalidate(cs); CFRelease(cs);
    if (!g_out.count) return;
    CMFormatDescriptionRef fd = CMSampleBufferGetFormatDescription((__bridge CMSampleBufferRef)g_out[0]);
    CMVideoDimensions d = CMVideoFormatDescriptionGetDimensions(fd);
    say("  format real: %dx%d, extensii=%s\n", d.width, d.height, CMFormatDescriptionGetExtensions(fd) ? "da" : "nu");
    for (int mode = 0; mode < 3; mode++) {
        const char *mn[] = { "implicit", "doar software", "cere HW" };
        NSDictionary *spec = nil;
        if (mode == 1) spec = @{ (id)kVTVideoDecoderSpecification_EnableHardwareAcceleratedVideoDecoder: @NO };
        if (mode == 2) spec = @{ (id)kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder: @YES };
        VTDecompressionOutputCallbackRecord cb = { dec_cb, NULL };
        VTDecompressionSessionRef ds = NULL;
        st = VTDecompressionSessionCreate(NULL, fd, (__bridge CFDictionaryRef)spec, NULL, &cb, &ds);
        if (st || !ds) { say("  decoder %s: create=%d\n", mn[mode], (int)st); continue; }
        CFBooleanRef uh = NULL;
        VTSessionCopyProperty(ds, kVTDecompressionPropertyKey_UsingHardwareAcceleratedVideoDecoder, NULL, (void *)&uh);
        g_dec_ok = g_dec_err = 0; g_first_err = 0;
        for (id o in g_out) {
            OSStatus r = VTDecompressionSessionDecodeFrame(ds, (__bridge CMSampleBufferRef)o, 0, NULL, NULL);
            if (r) { g_dec_err++; if (!g_first_err) g_first_err = r; }
        }
        VTDecompressionSessionWaitForAsynchronousFrames(ds);
        say("  decoder %s: create=0 hardware=%s -> %d cadre decodate, %d erori (prima eroare %d)\n", mn[mode],
            uh ? (CFBooleanGetValue(uh) ? "da" : "nu") : "?", g_dec_ok, g_dec_err, (int)g_first_err);
        if (uh) CFRelease(uh);
        VTDecompressionSessionInvalidate(ds); CFRelease(ds);
    }
}

int main(void) {
    @autoreleasepool {
        say("VTIsHardwareDecodeSupported: H264=%d HEVC=%d\n", (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_H264), (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_HEVC));
        roundtrip(kCMVideoCodecType_H264, "H264 (control)");
        roundtrip(kCMVideoCodecType_HEVC, "HEVC");
    }
    return 0;
}
