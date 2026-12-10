#include "demand.h"
extern int gg_metal_abi_status(void);
extern int gg_metal_abi_prepare(void);
/* Explicit strong two-level imports, bound to the SDK Metal framework.
 * Cache-only candidate: Metal is now an ordinary LC_LOAD_DYLIB dependency.
 * Do not install on disk; cold-load behaviour must be independently tested. */
extern void *MTLCreateSystemDefaultDevice(void);
extern void *MTLCopyAllDevices(void);
/* GG-ISS042 (GG-METAL-ABI-NATIVE-EXPORTS): the third public device entry. Same gate as gg_demand: admission before
 * the first device, once more after a real result if Metal classes were not ready; the original's result, observer
 * and errno pass through unchanged; fork children and re-entry go straight to the original. */
extern void *MTLCopyAllDevicesWithObserver(void **observer, void *handler);
#define GG_PUBLIC __attribute__((visibility("default")))
GG_PUBLIC void *gg_native_default_device(void) {
    return gg_demand(MTLCreateSystemDefaultDevice, gg_metal_abi_status, gg_metal_abi_prepare);
}
GG_PUBLIC void *gg_native_copy_devices(void) {
    return gg_metal_abi_route_devices(gg_demand(MTLCopyAllDevices, gg_metal_abi_status, gg_metal_abi_prepare));
}
static __thread void **gg_observer_out;
static __thread void *gg_observer_handler;
static void *gg_observer_call(void) { return MTLCopyAllDevicesWithObserver(gg_observer_out, gg_observer_handler); }
GG_PUBLIC void *gg_native_copy_devices_observer(void **observer, void *handler) {
    void **saved_out = gg_observer_out; void *saved_handler = gg_observer_handler;
    gg_observer_out = observer; gg_observer_handler = handler;
    void *result = gg_demand(gg_observer_call, gg_metal_abi_status, gg_metal_abi_prepare);
    gg_observer_out = saved_out; gg_observer_handler = saved_handler;
    return gg_metal_abi_route_devices(result);
}
__attribute__((used,section("__DATA,__interpose")))
static const struct { const void *replacement, *original; } gg_native_pairs[] = {
    {(const void *)gg_native_default_device, (const void *)MTLCreateSystemDefaultDevice},
    {(const void *)gg_native_copy_devices, (const void *)MTLCopyAllDevices},
    {(const void *)gg_native_copy_devices_observer, (const void *)MTLCopyAllDevicesWithObserver},
};
