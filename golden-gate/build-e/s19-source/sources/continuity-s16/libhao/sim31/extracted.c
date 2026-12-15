typedef struct {
    hao_image *im;
    uint8_t *dst;              /* the blob's reserved place in the code cache: whole pages of its own */
    uint64_t cs;
    const uint8_t *file;       /* the mapped file, kept */
    uint64_t file_size;
    hao_aot_view v;
    uint32_t nb, nl, np;
    uint32_t *by_guest;        /* block indices by guest_off */
    uint8_t *filled;           /* per block: copied in (atomic: hao_jit_locate reads it) */
    uint8_t *page;             /* per page of the blob: LZ_EMPTY, LZ_DONE or LZ_SPLIT (jit_lock) */
} aot_lazy;
/* A page of a lazy blob: not written; written and read back; or refused (hao_wx_same): never written
 * again, its blocks run from the JIT */
enum { LZ_EMPTY, LZ_DONE, LZ_SPLIT };

#define AOT_LAZY_MAX 16
static aot_lazy *lazy_recs[AOT_LAZY_MAX];
static uint32_t lazy_n;
#include "mock_wx.h"

/* Block J's code [*a, *e) in the blob, the end of its writes (its link sites
 * reach past the code: each within the blob, aot_lazy_ok) and its first link. */
static uint64_t lazy_block(const aot_lazy *z, uint32_t j, uint32_t *a, uint32_t *e, uint32_t *link)
{
    *a = z->v.ents[j].code_off;
    *e = j + 1 < z->nb ? z->v.ents[j + 1].code_off : (uint32_t)z->cs;
    uint32_t lo = 0, hi = z->nl;
    while (lo < hi) {
        uint32_t m = lo + (hi - lo) / 2;
        if (z->v.links[m].site < *a) lo = m + 1; else hi = m;
    }
    *link = lo;
    uint64_t wend = *e;
    for (uint32_t k = lo; k < z->nl && z->v.links[k].site < *e; k++)
        if ((uint64_t)z->v.links[k].site + 4 > wend) wend = (uint64_t)z->v.links[k].site + 4;
    return wend;
}

static uint32_t lz_page(uint64_t off) { return (uint32_t)(off / WX_PAGE); }

/* The block holding blob offset off: the last that starts at or before it (0 before the first). */
static uint32_t lazy_block_at(const aot_lazy *z, uint64_t off)
{
    uint32_t lo = 0, hi = z->nb;
    while (hi - lo > 1) {
        uint32_t m = lo + (hi - lo) / 2;
        if (z->v.ents[m].code_off <= off) lo = m; else hi = m;
    }
    return lo;
}

/* Whether all the pages of block J's writes (lazy_block) are written; empty pages in [p0, p1) count as
 * written (lazy_write, about to write them). */
static bool lazy_ready(const aot_lazy *z, uint32_t j, uint32_t p0, uint32_t p1)
{
    uint32_t a, e, link;
    uint64_t wend = lazy_block(z, j, &a, &e, &link);
    for (uint32_t p = lz_page(a); p <= lz_page(wend - 1); p++)
        if (z->page[p] != LZ_DONE && !(p >= p0 && p < p1 && z->page[p] == LZ_EMPTY)) return false;
    return true;
}

/* Mark copied in, in order, each block with a byte in pages [p0, p1) whose pages are all written. A
 * block's writes reach at most 3 bytes past its code, so the first that can is the one holding the
 * byte 3 before. */
static void lazy_complete(aot_lazy *z, uint32_t p0, uint32_t p1)
{
    uint64_t lo = (uint64_t)p0 * WX_PAGE, hi = (uint64_t)p1 * WX_PAGE;
    for (uint32_t j = lazy_block_at(z, lo >= 3 ? lo - 3 : 0); j < z->nb && z->v.ents[j].code_off < hi; j++)
        if (!z->filled[j] && lazy_ready(z, j, 0, 0)) {
            __atomic_store_n(&z->filled[j], 1, __ATOMIC_RELEASE);
            st_aot_blocks++;
        }
}

/* jit_lock held. Write the empty pages of [p0, p1) of the blob, each whole, through one alias: the
 * file's bytes, the base slot on page 0, and each link with a byte there cut back to its exit stub
 * (rel32 0) unless its target's pages are all written once these are, or it is a link to its own
 * block. A site across two pages is always cut, in each page as it is written: it is not 4-aligned,
 * so it is never chained in place, and a cut decided once holds for both halves. The pages are read
 * back through the executable mapping before the alias is closed: then they are written and the
 * blocks they complete are copied in, or, if any page differs, all of them are refused (LZ_SPLIT)
 * and none of their blocks is ever entered. False when frozen. */
static bool lazy_write(aot_lazy *z, uint32_t p0, uint32_t p1)
{
    uint64_t lo = (uint64_t)p0 * WX_PAGE, hi = (uint64_t)p1 * WX_PAGE;
    hao_wx_win win;
    uint8_t *w = hao_wx_begin(z->dst + lo, (size_t)(hi - lo), &win);
    if (!w) return false;
#define LZ_NEW(p) ((p) >= p0 && (p) < p1 && z->page[p] == LZ_EMPTY)
    uint64_t bytes = 0;
    for (uint32_t p = p0; p < p1; p++) {
        if (!LZ_NEW(p)) continue;
        uint64_t o = (uint64_t)p * WX_PAGE, e = o + WX_PAGE < z->cs ? o + WX_PAGE : z->cs;
        memcpy(w + (o - lo), z->v.code + o, (size_t)(e - o));
        if (!p) memcpy(w, &z->im->base, 8);   /* the base slot */
        bytes += e - o;
    }
    uint64_t from = lo >= 3 ? lo - 3 : 0;   /* the first link with a byte at lo or later */
    uint32_t k = 0, top = z->nl;
    while (k < top) {
        uint32_t m = k + (top - k) / 2;
        if (z->v.links[m].site < from) k = m + 1; else top = m;
    }
    for (; k < z->nl && z->v.links[k].site < hi; k++) {
        const hao_aot_link *l = &z->v.links[k];
        uint32_t ps = lz_page(l->site), pl = lz_page((uint64_t)l->site + 3);
        if (!LZ_NEW(ps) && !LZ_NEW(pl)) continue;
        if (ps == pl && (l->target == lazy_block_at(z, l->site) || lazy_ready(z, l->target, p0, p1))) continue;
        for (uint64_t s = l->site; s < (uint64_t)l->site + 4; s++)
            if (LZ_NEW(lz_page(s))) w[s - lo] = 0;
    }
    bool same = true;   /* read back: the pages written now only */
    for (uint32_t p = p0; p < p1 && same; p++) {
        if (!LZ_NEW(p)) continue;
        uint64_t o = (uint64_t)p * WX_PAGE, e = o + WX_PAGE < z->cs ? o + WX_PAGE : z->cs;
        same = hao_wx_same(&win, z->dst + o, (size_t)(e - o));
    }
    hao_wx_end(&win, (size_t)(hi - lo));
    for (uint32_t p = p0; p < p1; p++)
        if (LZ_NEW(p)) z->page[p] = same ? LZ_DONE : LZ_SPLIT;
#undef LZ_NEW
    /* copied in only now: a fork child that sees a block filled gets it whole, its links cut */
    if (same) lazy_complete(z, p0, p1);
    st_aot_lazy_bytes += bytes;
    st_aot_lazy_bursts++;
    return true;
}

/* Each write to executable memory maps and unmaps a write alias (hao_wx_begin,
 * hao_wx_end): two mach_vm_map calls, slow on an Intel kernel, and a launch
 * copies in thousands of blocks one by one (most of a cold app launch on a
 * MacBookPro9,2). So block I comes in with every page not yet written of
 * I's AOT_LAZY_BURST-aligned stretch of the blob (and of I's own pages past
 * it), through one alias (lazy_write). This bounds speculative copying to one
 * stretch beyond the requested block, without allocating an index. The alias
 * is closed before this returns, so no code it wrote runs while it is open.
 * jit_lock held. True when I is copied in; false when frozen, or when a page
 * of I was refused (I then runs from the JIT). */
#define AOT_LAZY_BURST (64u << 10)
static bool aot_lazy_fill(aot_lazy *z, uint32_t i)
{
    uint32_t a, e, link;
    uint64_t wend = lazy_block(z, i, &a, &e, &link);
    uint32_t pa = lz_page(a), pe = lz_page(wend - 1) + 1;
    for (uint32_t p = pa; p < pe; p++)
        if (z->page[p] == LZ_SPLIT) return false;
    uint32_t p0 = lz_page(a & ~(uint64_t)(AOT_LAZY_BURST - 1)), p1 = p0 + AOT_LAZY_BURST / WX_PAGE;
    if (p1 > z->np) p1 = z->np;
    if (p1 < pe) p1 = pe;
    while (p0 < pa && z->page[p0] != LZ_EMPTY) p0++;   /* the alias spans only as far as there is to write */
    while (p1 > pe && z->page[p1 - 1] != LZ_EMPTY) p1--;
    bool any = false;
    for (uint32_t p = p0; p < p1 && !any; p++) any = z->page[p] == LZ_EMPTY;
    if (any) {
        if (!lazy_write(z, p0, p1)) return false;
    } else
        lazy_complete(z, pa, pe);
    return __atomic_load_n(&z->filled[i], __ATOMIC_ACQUIRE);
}


/* A cut exit can become ready long after its source burst was copied. On
 * that exit, repair all ready cut links in the same bounded source stretch.
 * No reverse-link index or pending queue is needed. jit_lock serializes this
 * scan with fills; executing threads see only aligned, atomic rel32 stores.
 * Return false for an exit not described by this cache (ordinary JIT path).
 * Caller holds hao_crit so a fork cannot inherit a partially written burst. */
__attribute__((noinline)) static bool aot_lazy_chain(uint64_t site, void *next)
{
    aot_lazy *z = NULL;
    uint32_t nr = __atomic_load_n(&lazy_n, __ATOMIC_ACQUIRE);
    for (uint32_t r = 0; r < nr; r++) {
        aot_lazy *candidate = lazy_recs[r];
        uint64_t base = (uint64_t)(uintptr_t)candidate->dst;
        if (site >= base && site - base + 4 <= candidate->cs) { z = candidate; break; }
    }
    if (!z) return false;
    bool handled = false;
    pthread_mutex_lock(&jit_lock);
    do {
        uint64_t base = (uint64_t)(uintptr_t)z->dst;
        uint32_t off = (uint32_t)(site - base), k = 0, top = z->nl;
        while (k < top) {
            uint32_t m = k + (top - k) / 2;
            if (z->v.links[m].site < off) k = m + 1; else top = m;
        }
        if (k == z->nl || z->v.links[k].site != off ||
            z->dst + z->v.ents[z->v.links[k].target].code_off != next) break;
        handled = true;
        if (wx_frozen || __atomic_load_n((int32_t *)(uintptr_t)site, __ATOMIC_ACQUIRE)) break;
        uint64_t lo = off & ~(uint64_t)(AOT_LAZY_BURST - 1), hi = lo + AOT_LAZY_BURST;
        if (hi > z->cs) hi = z->cs;
        uint32_t a, e, first;
        /* Locate the block covering lo (possibly only its tail). */
        uint32_t j = 0;
        top = z->nb;
        while (j < top) {
            uint32_t m = j + (top - j) / 2;
            if (z->v.ents[m].code_off <= lo) j = m + 1; else top = m;
        }
        if (j) j--;
        (void)lazy_block(z, j, &a, &e, &first);
        hao_wx_win win;
        uint8_t *w = hao_wx_begin(z->dst + lo, hi - lo, &win);
        if (!w) break;
        for (k = first; k < z->nl && (uint64_t)z->v.links[k].site + 4 <= hi; k++) {
            const hao_aot_link *l = &z->v.links[k];
            if (l->site < lo || ((base + l->site) & 3)) continue;
            while (j + 1 < z->nb && z->v.ents[j + 1].code_off <= l->site) j++;
            if (!z->filled[j] || !z->filled[l->target] || wx_split_at(base + l->site)) continue;
            int32_t *dst = (int32_t *)(void *)(w + l->site - lo);
            if (__atomic_load_n(dst, __ATOMIC_ACQUIRE)) continue;
            int32_t rel;
            memcpy(&rel, z->v.code + l->site, 4);
            __atomic_store_n(dst, rel, __ATOMIC_RELEASE);
            if (hao_wx_same(&win, z->dst + l->site, 4)) __atomic_fetch_add(&st_links, 1, __ATOMIC_RELAXED);
            else cache_refused(z->dst + l->site, 4);   /* left unchained; its page is not written again */
        }
        hao_wx_end(&win, hi - lo);
    } while (0);
    pthread_mutex_unlock(&jit_lock);
    return handled;
}

