/* GG-HAO-IDENTITY-AKS57 r2 (r5j, 14.12.2026) — Apple Watch Unlock (GG-ISS-075): AppleKeyStore selector 57 ABI compatibility.
 *
 * Diagnosis and the first physical unlock: KGP / HAO-X299 (github.com/kgp-macPro/HAO-X299 @ 5f82c2ee,
 * patches/0004-hao-applekeystore-selector57-26B131.patch, docs/DECEMBER-11-APPLE-WATCH-UNLOCK.md).
 * HAO Runtime and HAO Patcher: lythka and contributors. This is the Golden Gate adaptation, not a copy of patch 0004.
 *
 * Golden Gate 27.2's x86_64 AppleKeyStore.framework sends two scalar inputs for selector 57 even on the legacy
 * aks_remote_peer_get_state path (the second scalar is 0). The Intel AppleKeyStore.kext from Tahoe 26.7.3 that runs
 * under HAO accepts exactly one and answers kIOReturnBadArgument before it reads the request; sharingd then logs
 * "Failed to get peer state" and Auto Unlock stops with SFAutoUnlockErrorDomain 128. Measured on MacBookPro9,1
 * (command 44: 311 of 311 failures; command 45: the local kext answers 0xe00002c2 to 2 scalars and reads 1).
 *
 * Systemic, by design (Golden Gate rule): the condition is the request and the AppleKeyStore client, never the process
 * name, so every process that HAO runs and that asks AppleKeyStore for a peer's state gets the same exact translation.
 *   Translated: selector 57, exactly two scalars, second scalar 0, input and output structures present, the immediate
 *   caller is Apple's AppleKeyStore client library (AppleKeyStore.framework), and the connection is not known to be
 *   another service. r2: the AppleKeyStore user client does not report its service (IOConnectGetService answers
 *   kIOReturnUnsupported, measured by command 45), so r1's service-only check never matched; the client library is the
 *   identification, and the service still narrows it wherever the kernel reports one. Only the scalar count changes
 *   (2 -> 1). Scalar 0, both structures and the kernel's answer pass untouched.
 *   Untouched: the v2 request (second scalar != 0), every other selector, every other caller and service, natives.
 *   Sentinel: any other AppleKeyStore call that the kernel answers with kIOReturnBadArgument is noted once per selector
 *   and process (selector 50, "remote have:10 want:9", is expected here: a content version, deliberately not adapted).
 * Lines carry numbers only (selector, count, kernel status, pid), never key material. The kernel still checks the peer,
 * the keys and the policy: nothing is answered on its behalf and no authorization is relaxed. */
#ifndef GG_AKS57_H
#define GG_AKS57_H
#include <IOKit/IOKitLib.h>
#include <IOKit/IOReturn.h>
#include <dlfcn.h>
#include <os/log.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define GG_AKS57_SELECTOR 57u

/* The whole decision, pure: the scalar count to send for this request (the connection is checked separately). */
static inline uint32_t gg_aks57_scalar_count(uint32_t selector, const uint64_t *input, uint32_t inputCnt,
                                             const void *inputStruct, size_t inputStructCnt,
                                             const void *outputStruct, const size_t *outputStructCnt)
{
    if (selector == GG_AKS57_SELECTOR && inputCnt == 2 && input && input[1] == 0 &&
        inputStruct && inputStructCnt > 0 && outputStruct && outputStructCnt)
        return 1;
    return inputCnt;
}

static _Atomic unsigned gg_aks_lines;
static void gg_aks_note(const char *fmt, ...)
{
    if (atomic_fetch_add_explicit(&gg_aks_lines, 1, memory_order_relaxed) >= 8) return;
    char line[160];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT, "%{public}s", line);
}

/* The service behind a connection, where the kernel reports one: 1 AppleKeyStore, 0 another service or not a
 * connection, -1 not reported (kIOReturnUnsupported: the AppleKeyStore user client, measured). No IOConnectCallMethod. */
static int gg_aks_service_kind(mach_port_t connection)
{
    io_service_t service = IO_OBJECT_NULL;
    kern_return_t k = IOConnectGetService(connection, &service);
    if (k == kIOReturnUnsupported) return -1;
    if (k != KERN_SUCCESS || service == IO_OBJECT_NULL) return 0;
    int aks = IOObjectConformsTo(service, "AppleKeyStore") != 0;
    IOObjectRelease(service);
    return aks;
}

/* True when the code at address ra belongs to Apple's AppleKeyStore client library. */
static bool gg_aks_caller(const void *ra)
{
    Dl_info di;
    if (!ra || !dladdr(ra, &di) || !di.dli_fname) return false;
    return strstr(di.dli_fname, "/AppleKeyStore.framework/") != NULL;
}

/* An AppleKeyStore request: made by the AppleKeyStore client library, on a connection not known to be another service. */
static bool gg_aks_target(mach_port_t connection, const void *ra)
{
    return gg_aks_caller(ra) && gg_aks_service_kind(connection) != 0;
}

static _Atomic uint64_t gg_aks_badarg_seen[4];
static void gg_aks_sentinel(uint32_t selector, uint32_t count, kern_return_t kr)
{
    unsigned b = selector < 255u ? selector : 255u;
    uint64_t bit = 1ull << (b & 63u);
    if (atomic_fetch_or_explicit(&gg_aks_badarg_seen[b >> 6], bit, memory_order_relaxed) & bit) return;
    gg_aks_note("GG_E_AKS_BADARG selector=%u scalars=%u kernel=0x%08x pid=%d", selector, count, (unsigned)kr, (int)getpid());
}

__attribute__((noinline)) static kern_return_t gg_aks_IOConnectCallMethod(mach_port_t connection, uint32_t selector,
                                                const uint64_t *input, uint32_t inputCnt,
                                                const void *inputStruct, size_t inputStructCnt,
                                                uint64_t *output, uint32_t *outputCnt,
                                                void *outputStruct, size_t *outputStructCnt)
{
    const void *ra = __builtin_return_address(0);   /* the caller's code: identifies the AppleKeyStore client library */
    uint32_t sent = gg_aks57_scalar_count(selector, input, inputCnt, inputStruct, inputStructCnt, outputStruct, outputStructCnt);
    if (sent != inputCnt && !gg_aks_target(connection, ra)) sent = inputCnt;
    kern_return_t kr = IOConnectCallMethod(connection, selector, input, sent, inputStruct, inputStructCnt,
                                           output, outputCnt, outputStruct, outputStructCnt);
    if (sent != inputCnt) {
        static _Atomic bool noted;
        if (!atomic_exchange_explicit(&noted, true, memory_order_relaxed))
            gg_aks_note("GG_E_AKS57 legacy peer-state request: scalars 2 -> 1, kernel=0x%08x pid=%d", (unsigned)kr, (int)getpid());
        if (kr == kIOReturnBadArgument) gg_aks_sentinel(selector, sent, kr);   /* translated and still refused: show it */
    } else if (kr == kIOReturnBadArgument && gg_aks_target(connection, ra)) {
        gg_aks_sentinel(selector, inputCnt, kr);
    }
    return kr;
}
#endif
