#ifndef GG_NATIVE_DEMAND_H
#define GG_NATIVE_DEMAND_H
#include <errno.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <sys/types.h>
#include <unistd.h>
typedef void *(*gg_device_fn)(void);
typedef int (*gg_admission_fn)(void);
/* GG-KEPLER-NATIVE-ADMIT r1 (R6C): Kepler admission after prepare(), before the first enumeration (adapter.m). */
extern void gg_metal_abi_kepler_admit(void);
/* GG-METAL-LOWPOWER-ROUTE r1 (GG-ISS-045): enumeration result without the low-power GPU (adapter.m, lowpower_route.h). */
extern void *gg_metal_abi_route_devices(void *array);
/* This gate does not run at image load, does not open a graphics provider,
 * and does not change policy, ownership, or the result of the original API.
 * It runs only when a caller actually asks for a Metal device. */
static pthread_once_t gg_key_once = PTHREAD_ONCE_INIT;
static pthread_key_t gg_key;
static int gg_key_valid;
static _Atomic(pid_t) gg_owner;
static void gg_key_init(void) { gg_key_valid = pthread_key_create(&gg_key, 0) == 0; }
static void *gg_demand(gg_device_fn original, gg_admission_fn status, gg_admission_fn prepare) {
    int incoming_errno = errno;
    if (!original) return 0; /* Refuse missing original; never fabricate a device. */
    pid_t zero=0, pid=getpid();
    (void)atomic_compare_exchange_strong(&gg_owner,&zero,pid);
    /* In a fork child, never acquire inherited adapter or gate locks. */
    if (atomic_load(&gg_owner)!=pid) { errno=incoming_errno; return original(); }
    if (pthread_once(&gg_key_once, gg_key_init) || !gg_key_valid || pthread_getspecific(gg_key) || pthread_setspecific(gg_key,(void *)1)) {
        errno = incoming_errno;
        return original();
    }
    if (status() != 1) (void)prepare();
    gg_metal_abi_kepler_admit();
    errno = incoming_errno;
    void *result = original();
    int outgoing_errno = errno;
    /* If Metal classes were not registered at entry, retry once after a real
     * device was returned. Existing adapter serializes and owns admission. */
    if (result && status() != 1) (void)prepare();
    (void)pthread_setspecific(gg_key, 0);
    errno = outgoing_errno;
    return result;
}
#endif
