#ifndef GG_SCHEDULER_H
#define GG_SCHEDULER_H

#include <stdlib.h>
#include <pthread.h>

/* Metal 26B131 reads this ordinary process setting just once and saves its
 * character pointer. Darwin putenv uses the caller's storage. Keep it alive
 * for the whole process while removing the variable before returning. */
typedef enum {
    GG_SCHEDULER_PRESET, GG_SCHEDULER_UNAVAILABLE, GG_SCHEDULER_CLASSIC,
    GG_SCHEDULER_ALREADY_NEW, GG_SCHEDULER_MULTITHREADED, GG_SCHEDULER_ENV_CHANGED, GG_SCHEDULER_CLEANUP_ERROR
} gg_scheduler_result;

static gg_scheduler_result gg_select_scheduler(int (*select_native)(void)) {
    static const char name[] = "MTL_COMPILER_SCHEDULER_VERSION";
    static char setting[] = "MTL_COMPILER_SCHEDULER_VERSION=0";
    char *value = setting + sizeof(name);
    if (!select_native) return GG_SCHEDULER_UNAVAILABLE;
    if (getenv(name)) return GG_SCHEDULER_PRESET;
    if (!pthread_main_np() || pthread_is_threaded_np()) return GG_SCHEDULER_MULTITHREADED;
    if (putenv(setting) != 0) return GG_SCHEDULER_UNAVAILABLE;
    /* Do not remove a value supplied by another user of the environment. */
    if (getenv(name) != value) return GG_SCHEDULER_ENV_CHANGED;
    (void)select_native();
    if (getenv(name) != value) return GG_SCHEDULER_ENV_CHANGED;
    if (unsetenv(name) != 0) return GG_SCHEDULER_CLEANUP_ERROR;
    return select_native() ? GG_SCHEDULER_ALREADY_NEW : GG_SCHEDULER_CLASSIC;
}
#endif
