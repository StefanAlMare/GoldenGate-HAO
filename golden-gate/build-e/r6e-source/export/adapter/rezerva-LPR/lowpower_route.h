#ifndef GG_LOWPOWER_ROUTE_H
#define GG_LOWPOWER_ROUTE_H
/* GG-METAL-LOWPOWER-ROUTE r1 (GG-ISS-045) — candidate, NOT in R6C.
 * Cause (OCCPLIST R1–R3): system frameworks that enumerate devices (RenderBox, WebCore, CoreImage, QuartzCore,
 * AppKit import MTLCopyAllDevices[WithObserver]) pick the low-power GPU on a dual-GPU Mac. On MacBookPro9,1 that is
 * the HD 4000, whose PSP compiler (libIGIL-Metal, pass IGILair_ldst_handling) is quadratic on the large Tahoe
 * RenderBox pipeline: ~180 s per new app (and once in the WebKit GPU process), while the GT 650M (main display) and
 * its compiler stay idle. Same machine, same shaders on NVIDIA through HAO/Kepler: max ~1 s.
 * Route: in the common adapter's enumeration exports (native + cache slots, all callers), when the list holds both
 * a low-power and a high-power device, the low-power device is left out, so the frameworks use the GT 650M.
 * Depends on GG-KEPLER-NATIVE-ADMIT (R6C): without the Kepler lowerer, NVIDIA rejects RenderBox shaders.
 * Unchanged: MTLCreateSystemDefaultDevice (already the GT 650M), MTLCreateDeviceWithRegistryID, display devices
 * (CGDirectDisplayCopyCurrentMetalDevice), the observer's later notifications, PSP/Apple files.
 * Excluded processes: WindowServer, VideoToolbox XPC services (Intel media engine).
 * Kill switches: env GG_LOWPOWER_ROUTE_DISABLE, or the file /var/db/GoldenGate/lowpower-route.off (no rebuild). */
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static _Atomic int gg_lpr_state; /* 0 unknown, 1 active, -1 off for this process */

static int gg_lpr_decide(void) {
    int s = atomic_load(&gg_lpr_state);
    if (s) return s;
    const char *prog = getprogname();
    const char *why = NULL;
    if (getenv("GG_LOWPOWER_ROUTE_DISABLE")) why = "env";
    else if (access("/var/db/GoldenGate/lowpower-route.off", F_OK) == 0) why = "file";
    else if (prog && (!strcmp(prog, "WindowServer") || !strcmp(prog, "VTDecoderXPCService") ||
                      !strcmp(prog, "VTEncoderXPCService"))) why = "excluded";
    s = why ? -1 : 1;
    int expected = 0;
    if (atomic_compare_exchange_strong(&gg_lpr_state, &expected, s)) {
        if (why) gg_diag("GG_E_LPR OFF reason=%s process=%s", why, prog ? prog : "?");
    }
    return atomic_load(&gg_lpr_state);
}

/* Takes the +1 array returned by MTLCopyAllDevices*; returns a +1 array (the same one when nothing changes). */
__attribute__((visibility("hidden"))) void *gg_metal_abi_route_devices(void *array) {
    if (!array || gg_lpr_decide() != 1) return array;
    SEL sCount = sel_registerName("count"), sAt = sel_registerName("objectAtIndex:"),
        sLow = sel_registerName("isLowPower"), sRem = sel_registerName("isRemovable"),
        sHead = sel_registerName("isHeadless");
    id arr = (id)array;
    unsigned long n = ((unsigned long (*)(id, SEL))objc_msgSend)(arr, sCount);
    if (n < 2 || n > 16) return array;
    id keep[16]; unsigned long k = 0; unsigned long low = 0, high = 0;
    for (unsigned long i = 0; i < n; i++) {
        id d = ((id (*)(id, SEL, unsigned long))objc_msgSend)(arr, sAt, i);
        if (!d || !class_respondsToSelector(object_getClass(d), sLow)) return array;
        bool isLow = ((BOOL (*)(id, SEL))objc_msgSend)(d, sLow);
        bool other = (class_respondsToSelector(object_getClass(d), sRem) && ((BOOL (*)(id, SEL))objc_msgSend)(d, sRem)) ||
                     (class_respondsToSelector(object_getClass(d), sHead) && ((BOOL (*)(id, SEL))objc_msgSend)(d, sHead));
        if (isLow) { low++; continue; }
        if (!other) high++;
        keep[k++] = d;
    }
    if (!low || !high || !k) return array;
    Class cArray = objc_getClass("NSArray");
    if (!cArray) return array;
    id alloc = ((id (*)(id, SEL))objc_msgSend)((id)cArray, sel_registerName("alloc"));
    id out = ((id (*)(id, SEL, const id *, unsigned long))objc_msgSend)(alloc, sel_registerName("initWithObjects:count:"), keep, k);
    if (!out) return array;
    static _Atomic int logged;
    if (!atomic_exchange(&logged, 1)) {
        const char *prog = getprogname();
        gg_diag("GG_E_LPR ROUTED devices=%lu kept=%lu lowpower_left_out=%lu process=%s", n, k, low, prog ? prog : "?");
    }
    ((void (*)(id, SEL))objc_msgSend)(arr, sel_registerName("release"));
    return (void *)out;
}
#endif
