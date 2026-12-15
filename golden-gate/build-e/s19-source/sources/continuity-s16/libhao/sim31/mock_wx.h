/* mock W^X for the lazy page-fill simulation: obj = what aliases write (the memory entry's object),
 * rx = what the executable mapping shows. A page shares obj unless it is diverged (div_[p]): then rx
 * keeps what it had (the GG-ISS-080 hypothesis). */
#define REG (16u << 20)
static uint8_t *rx, *obj;
static uint8_t div_[REG / 4096];
static uint64_t n_same_fail, n_begin;
static int win_open, wx_frozen;
static uint64_t st_links;
static pthread_mutex_t jit_lock = PTHREAD_MUTEX_INITIALIZER;
static uintptr_t split_pg[1024]; static uint32_t split_n;
static void sync_pages(uintptr_t lo, uintptr_t hi)
{
    for (uintptr_t p = lo; p < hi; p += 4096) {
        size_t i = (p - (uintptr_t)rx) / 4096;
        if (!div_[i]) memcpy(rx + (p - (uintptr_t)rx), obj + (p - (uintptr_t)rx), 4096);
    }
}
static void *hao_wx_begin(void *x, size_t n, hao_wx_win *win)
{
    if (wx_frozen) return NULL;
    uintptr_t a = (uintptr_t)x;
    if (a < (uintptr_t)rx || a + n > (uintptr_t)rx + REG) { fprintf(stderr, "write outside\n"); abort(); }
    uintptr_t lo = a & ~(uintptr_t)4095, hi = (a + n + 4095) & ~(uintptr_t)4095;
    if (hi - lo > (8u << 20)) { fprintf(stderr, "write larger than a slot\n"); abort(); }
    if (win_open) { fprintf(stderr, "nested write\n"); abort(); }
    win_open = 1;
    n_begin++;
    *win = (hao_wx_win){a, (uintptr_t)(obj + (lo - (uintptr_t)rx)), hi - lo};
    return obj + (a - (uintptr_t)rx);
}
static bool hao_wx_same(const hao_wx_win *win, const void *x, size_t n)
{
    uintptr_t a = (uintptr_t)x, lo = win->x & ~(uintptr_t)4095;
    if (a < lo || a + n > lo + win->len) { fprintf(stderr, "read back outside the window\n"); abort(); }
    sync_pages(lo, lo + win->len);
    if (!n || !memcmp(x, (const void *)(win->map + (a - lo)), n)) return true;
    n_same_fail++;
    return false;
}
static void hao_wx_end(hao_wx_win *win, size_t written)
{
    (void)written;
    uintptr_t lo = win->x & ~(uintptr_t)4095;
    sync_pages(lo, lo + win->len);
    win_open = 0;
}
static bool wx_split_at(uintptr_t a)
{
    for (uint32_t i = 0; i < split_n; i++) if (split_pg[i] == (a & ~(uintptr_t)4095)) return true;
    return false;
}
static void cache_refused(const void *a, size_t n)
{
    for (uintptr_t p = (uintptr_t)a & ~(uintptr_t)4095; p < (uintptr_t)a + n; p += 4096)
        if (!wx_split_at(p) && split_n < 1024) split_pg[split_n++] = p;
}
