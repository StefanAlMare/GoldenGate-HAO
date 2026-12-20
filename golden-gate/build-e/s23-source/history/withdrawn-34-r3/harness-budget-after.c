/* Linux harness for budget_after (jit.c, GG-HAO-CODE-BUDGET r2 diag): stubs for ledger, os_log, mach time. */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>
#include <pthread.h>
#include <stdlib.h>
typedef char *caddr_t_;
#define caddr_t caddr_t_
typedef struct { uint32_t numer, denom; } mach_timebase_info_data_t;
#define KERN_SUCCESS 0
static uint64_t fake_now; static int fake_ledger_fail; static int64_t fake_fp, fake_internal;
static int tb_calls;
static uint64_t mach_absolute_time(void) { return __atomic_load_n(&fake_now, __ATOMIC_RELAXED); }
static int mach_timebase_info(mach_timebase_info_data_t *t) { tb_calls++; t->numer = 1; t->denom = 1; return 0; }
static int budget_ix = 3;
static uint8_t cachebuf[1 << 20]; static uint8_t *cache = cachebuf, *cache_ptr = cachebuf + 700 * 1024;
static uint32_t table_used = 5468;
static void hao_gmap_totals(uint64_t *m, uint32_t *g) { *m = 1234 << 10; *g = 17; }
static uint32_t hao_gmap_memo_refused(void) { return 99; }
static int lines_out; static char last[1024];
#define os_log(h, ...) do { snprintf(last, sizeof last, __VA_ARGS__); lines_out++; printf("LOG %s\n", last); } while (0)
#define OS_LOG_DEFAULT 0
int ledger(int cmd, caddr_t a1, caddr_t a2, caddr_t a3);
#include "extract.inc"
int ledger(int cmd, caddr_t a1, caddr_t a2, caddr_t a3)
{
    (void)a1; (void)a3; if (cmd != 1 || fake_ledger_fail) return -1;
    budget_led_ent *e = (budget_led_ent *)a2; int *ne = (int *)a3; (void)ne;
    memset(e, 0, sizeof(budget_led_ent) * 20);
    e[3].balance = __atomic_load_n(&fake_fp, __ATOMIC_RELAXED); e[0].balance = fake_internal; e[5].balance = 0; e[7].balance = 4096;
    *(int *)a3 = 20; return 0;
}
static int stop_thr;
static void *thr(void *x) { (void)x; while (!__atomic_load_n(&stop_thr, __ATOMIC_RELAXED)) budget_after(); return NULL; }
int main(void)
{
    int fails = 0;
    /* indices: phys_footprint=3 internal=0 internal_compressed=-1(absent) page_table=5 iokit=-1 alternate=-1 purgeable=-1 tagged=7 */
    int ix[] = {3, 0, -1, 5, -1, -1, -1, 7}; memcpy(budget_led_ix, ix, sizeof ix);
    fake_now = 1000; budget_after(); if (lines_out) { puts("FAIL line before stop"); fails++; }
    budget_stop_t = 5000000 | 1; fake_now = 5000001; __atomic_store_n(&fake_fp, 13600 << 10, __ATOMIC_RELAXED); fake_internal = 9000 << 10;
    budget_after(); if (lines_out != 1 || !strstr(last, "ms=0 footprint_kb=13600 internal_kb=9000 compressed_kb=-1 page_table_kb=0") || !strstr(last, "hao_maps_kb=1234 hao_map_grows=17 memo_refused=99 code_kb=700 blocks=5468")) { puts("FAIL first line"); fails++; }
    fake_now += 50 * 1000000ull; fake_fp += 1 << 20; budget_after(); if (lines_out != 1) { puts("FAIL rate limit (50 ms)"); fails++; }
    fake_now += 60 * 1000000ull; fake_fp = (13600 + 100) << 10; budget_after(); if (lines_out != 1) { puts("FAIL step (100 KB < 256)"); fails++; }
    fake_now += 110 * 1000000ull; fake_fp = (13600 + 300) << 10; budget_after(); if (lines_out != 2 || !strstr(last, "ms=220 footprint_kb=13900")) { puts("FAIL second line"); fails++; }
    for (int i = 0; i < 100; i++) { fake_now += 200 * 1000000ull; fake_fp += 300 << 10; budget_after(); }
    if (lines_out != 24) { printf("FAIL cap: %d lines\n", lines_out); fails++; }
    /* concurrency: fresh state, 4 threads, time advancing */
    budget_diag_lines = 0; budget_diag_next = 0; budget_diag_fp = 0; lines_out = 0;
    pthread_t t[4]; for (int i = 0; i < 4; i++) pthread_create(&t[i], NULL, thr, NULL);
    for (int i = 0; i < 2000; i++) { __atomic_add_fetch(&fake_now, 1000000ull, __ATOMIC_RELAXED); __atomic_add_fetch(&fake_fp, 64 << 10, __ATOMIC_RELAXED); usleep(50); }
    __atomic_store_n(&stop_thr, 1, __ATOMIC_RELAXED);
    for (int i = 0; i < 4; i++) pthread_join(t[i], NULL);
    printf("concurrent: %d lines (cap 24)\n", lines_out); if (lines_out < 15 || lines_out > 24) { puts("FAIL concurrent cap"); fails++; }
    /* unreadable ledger: no line, no more tries */
    budget_diag_lines = 0; budget_diag_next = 0; lines_out = 0; fake_ledger_fail = 1; budget_after(); if (lines_out || budget_diag_lines != 24) { puts("FAIL unreadable"); fails++; }
    printf("RESULT %s (%d)\n", fails ? "FAIL" : "PASS", fails); return fails != 0;
}
