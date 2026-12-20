/* GG-HAO-CODE-BUDGET r2, after-stop lines (budget_after): the kernel's own
 * split of phys_footprint, by ledger entry name; an index is -1 when this
 * kernel's ledger has no such entry. Set with budget_ix (jit_lock), read
 * after budget_stop_t (release/acquire). */
static const char *const budget_led_names[] = {"phys_footprint", "internal", "internal_compressed", "page_table",
                                               "iokit_mapped", "alternate_accounting", "purgeable_nonvolatile", "tagged_footprint"};
#define BUDGET_LED_N (sizeof budget_led_names / sizeof *budget_led_names)
#define BUDGET_LED_MAX 160           /* budget_ledger's NMAX */
typedef struct { int64_t balance, credit, debit; uint64_t limit, refill_period, last_refill; } budget_led_ent;
static int budget_led_ix[BUDGET_LED_N];
static uint64_t budget_stop_t;       /* atomic: mach_absolute_time() | 1 when the budget stopped new code; 0 before */

/* GG-HAO-CODE-BUDGET r2, diagnostic only (nothing is decided from it): what
 * grows after the stop. Outside tools cannot say: on the MacBookPro9,1 the
 * process passes its 15 MB limit 0.1-0.6 s after the stop and footprint(1)
 * needs 0.7-2 s a reading, and its readings after the stop fail
 * (mach_vm_page_range_query) as the map changes. On the interpreter's miss
 * path (hao_jit_run_block), at most every BUDGET_DIAG_MS and one thread at a
 * time, the ledger entries budget_led_names and hao's own memory (its maps,
 * old copies included, hao_gmap_totals; the code written) go to the log:
 * the first line at the first miss after the stop, then each time the
 * footprint grew BUDGET_DIAG_STEP_KB, at most BUDGET_DIAG_LINES a process.
 * No lock is taken and nothing is allocated; the ledger buffer is static. */
#define BUDGET_DIAG_MS 100u
#define BUDGET_DIAG_STEP_KB 256u
#define BUDGET_DIAG_LINES 24
static uint64_t budget_diag_next;    /* atomic: no line before this mach_absolute_time() */
static uint64_t budget_diag_fp;      /* budget_diag_busy: the footprint at the last line */
static int budget_diag_busy;         /* atomic: one thread in budget_after */
static int budget_diag_lines;        /* atomic: lines written (BUDGET_DIAG_LINES: no more) */

static uint64_t budget_ticks_per_ms(void)
{
    static mach_timebase_info_data_t tb;   /* budget_diag_busy */
    if (!tb.denom && mach_timebase_info(&tb) != KERN_SUCCESS) return 0;
    uint64_t t = 1000000ull * tb.denom / (tb.numer ? tb.numer : 1);
    return t ? t : 1;
}

static void budget_after(void)
{
    uint64_t t0 = __atomic_load_n(&budget_stop_t, __ATOMIC_ACQUIRE);
    if (!t0 || __atomic_load_n(&budget_diag_lines, __ATOMIC_RELAXED) >= BUDGET_DIAG_LINES) return;
    uint64_t now = mach_absolute_time();
    if (now < __atomic_load_n(&budget_diag_next, __ATOMIC_RELAXED)) return;
    if (__atomic_exchange_n(&budget_diag_busy, 1, __ATOMIC_ACQUIRE)) return;
    static budget_led_ent ent[BUDGET_LED_MAX];   /* budget_diag_busy */
    uint64_t tpm = budget_ticks_per_ms();
    int ne = BUDGET_LED_MAX, n = __atomic_load_n(&budget_diag_lines, __ATOMIC_RELAXED);
    if (!tpm || budget_ix < 0 || ledger(1 /* LEDGER_ENTRY_INFO */, (caddr_t)(intptr_t)getpid(), (caddr_t)ent, (caddr_t)&ne) != 0 || ne <= budget_ix) {
        __atomic_store_n(&budget_diag_lines, BUDGET_DIAG_LINES, __ATOMIC_RELAXED);   /* unreadable: no more tries */
    } else {
        __atomic_store_n(&budget_diag_next, now + BUDGET_DIAG_MS * tpm, __ATOMIC_RELAXED);
        long long kb[BUDGET_LED_N];
        for (unsigned j = 0; j < BUDGET_LED_N; j++) {
            int k = budget_led_ix[j];
            kb[j] = k >= 0 && k < ne && ent[k].balance >= 0 ? (long long)(ent[k].balance >> 10) : -1;
        }
        uint64_t fp = (uint64_t)ent[budget_ix].balance;
        if (!n || fp >= budget_diag_fp + ((uint64_t)BUDGET_DIAG_STEP_KB << 10)) {
            uint64_t maps;
            uint32_t grows;
            hao_gmap_totals(&maps, &grows);
            budget_diag_fp = fp;
            __atomic_store_n(&budget_diag_lines, n + 1, __ATOMIC_RELAXED);
            os_log(OS_LOG_DEFAULT, "GG_HAO_CODE_BUDGET r2 after ms=%llu footprint_kb=%llu internal_kb=%lld compressed_kb=%lld page_table_kb=%lld "
                   "iokit_kb=%lld alternate_kb=%lld purgeable_kb=%lld tagged_kb=%lld hao_maps_kb=%llu hao_map_grows=%u memo_refused=%u code_kb=%llu blocks=%u",
                   (unsigned long long)((now - t0) / tpm), (unsigned long long)(fp >> 10), kb[1], kb[2], kb[3], kb[4], kb[5], kb[6], kb[7],
                   (unsigned long long)(maps >> 10), grows, hao_gmap_memo_refused(),
                   (unsigned long long)(((uintptr_t)__atomic_load_n(&cache_ptr, __ATOMIC_RELAXED) - (uintptr_t)cache) >> 10),
                   __atomic_load_n(&table_used, __ATOMIC_RELAXED));
        }
    }
    __atomic_store_n(&budget_diag_busy, 0, __ATOMIC_RELEASE);
}
