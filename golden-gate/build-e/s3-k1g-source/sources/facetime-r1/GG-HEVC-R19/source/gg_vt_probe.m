// GG-HEVC-R19 — probă privată DOAR CITIRE: ce raportează VideoToolbox pe acest Mac despre H264/HEVC (hardware/software, encoder/decoder).
#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <CoreMedia/CoreMedia.h>
#import <AVFoundation/AVFoundation.h>
#include <stdarg.h>
#include <stdio.h>

static void say(const char *fmt, ...) { va_list ap; va_start(ap, fmt); vfprintf(stderr, fmt, ap); va_end(ap); fflush(stderr); }
static NSString *fourcc(uint32_t c) { char b[5] = { (char)(c >> 24), (char)(c >> 16), (char)(c >> 8), (char)c, 0 }; return [NSString stringWithUTF8String:b]; }

static void try_enc(CMVideoCodecType t, const char *n, BOOL requireHW) {
    NSDictionary *spec = requireHW ? @{ (id)kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder: @YES } : nil;
    VTCompressionSessionRef cs = NULL;
    OSStatus st = VTCompressionSessionCreate(NULL, 1280, 720, t, (__bridge CFDictionaryRef)spec, NULL, NULL, NULL, NULL, &cs);
    CFBooleanRef hw = NULL;
    if (!st && cs) VTSessionCopyProperty(cs, kVTCompressionPropertyKey_UsingHardwareAcceleratedVideoEncoder, NULL, (void *)&hw);
    say("  encoder %s %s: status=%d sesiune=%d hardware=%s\n", n, requireHW ? "(cere HW)" : "(implicit)", (int)st, cs != NULL, hw ? (CFBooleanGetValue(hw) ? "da" : "nu") : "?");
    if (hw) CFRelease(hw);
    if (cs) { VTCompressionSessionInvalidate(cs); CFRelease(cs); }
}

static void try_dec(CMVideoCodecType t, const char *n, BOOL requireHW) {
    CMVideoFormatDescriptionRef fd = NULL;
    OSStatus s0 = CMVideoFormatDescriptionCreate(NULL, t, 1280, 720, NULL, &fd);
    if (s0 || !fd) { say("  decoder %s: formatDescription status=%d\n", n, (int)s0); return; }
    NSDictionary *spec = requireHW ? @{ (id)kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder: @YES } : nil;
    VTDecompressionSessionRef ds = NULL;
    OSStatus st = VTDecompressionSessionCreate(NULL, fd, (__bridge CFDictionaryRef)spec, NULL, NULL, &ds);
    say("  decoder %s %s: status=%d sesiune=%d\n", n, requireHW ? "(cere HW)" : "(implicit)", (int)st, ds != NULL);
    if (ds) { VTDecompressionSessionInvalidate(ds); CFRelease(ds); }
    CFRelease(fd);
}

int main(void) {
    @autoreleasepool {
        say("VTIsHardwareDecodeSupported: H264=%d HEVC=%d\n", (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_H264), (int)VTIsHardwareDecodeSupported(kCMVideoCodecType_HEVC));
        CFArrayRef list = NULL;
        OSStatus s = VTCopyVideoEncoderList(NULL, &list);
        say("VTCopyVideoEncoderList status=%d, %ld encodere\n", (int)s, list ? (long)CFArrayGetCount(list) : 0L);
        for (NSDictionary *d in (__bridge NSArray *)list) {
            NSNumber *ct = d[(id)kVTVideoEncoderList_CodecType];
            say("  enc %s | %s | id=%s | hw=%s\n", fourcc(ct.unsignedIntValue).UTF8String, [d[(id)kVTVideoEncoderList_CodecName] description].UTF8String,
                [d[(id)kVTVideoEncoderList_EncoderID] description].UTF8String, [d[(id)kVTVideoEncoderList_IsHardwareAccelerated] description].UTF8String);
        }
        if (list) CFRelease(list);
        try_enc(kCMVideoCodecType_H264, "H264", NO);
        try_enc(kCMVideoCodecType_H264, "H264", YES);
        try_enc(kCMVideoCodecType_HEVC, "HEVC", NO);
        try_enc(kCMVideoCodecType_HEVC, "HEVC", YES);
        try_dec(kCMVideoCodecType_H264, "H264", NO);
        try_dec(kCMVideoCodecType_H264, "H264", YES);
        try_dec(kCMVideoCodecType_HEVC, "HEVC", NO);
        try_dec(kCMVideoCodecType_HEVC, "HEVC", YES);
        NSMutableArray *hv = [NSMutableArray array];
        for (NSString *p in [AVAssetExportSession allExportPresets]) if ([p containsString:@"HEVC"]) [hv addObject:p];
        say("AVAssetExportSession presets HEVC: %lu %s\n", (unsigned long)hv.count, hv.count ? [hv.firstObject UTF8String] : "");
    }
    return 0;
}
