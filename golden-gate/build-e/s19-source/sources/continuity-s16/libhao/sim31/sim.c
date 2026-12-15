#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include <pthread.h>
#include "hao/aot.h"
#define WX_PAGE 4096u
typedef struct { uintptr_t x, map, len; } hao_wx_win;
typedef struct hao_image { uint64_t base; } hao_image;
static uint64_t st_aot_blocks, st_aot_lazy_bytes, st_aot_lazy_bursts;
#include "extracted.c"

static uint64_t rs = 88172645463325252ull;
static uint64_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static unsigned R(unsigned n) { return (unsigned)(rnd() % n); }

static aot_lazy Z, *z = &Z;
static hao_aot_ent *ents; static hao_aot_link *links; static uint8_t *code;
static uint8_t *prediv;   /* pages diverged before any write */
static hao_image IM = {0x7ff812340000ull};
static uint64_t fails;
#define FAIL(...) do { fprintf(stderr, __VA_ARGS__); fputc('\n', stderr); if (++fails > 20) exit(1); } while (0)

static uint32_t blk_at(uint64_t off) { return lazy_block_at(z, off); }

static void gen(uint32_t nb)
{
    ents = calloc(nb, sizeof *ents);
    links = calloc(nb * 6 + 8, sizeof *links);
    uint64_t off = 8 + 16 * R(4);
    for (uint32_t j = 0; j < nb; j++) {
        ents[j].guest_off = j * 4;
        ents[j].code_off = (uint32_t)off;
        unsigned sz = R(10) == 0 ? 2000 + R(20000) : 5 + R(700);
        off += sz;
        if (R(4)) off = (off + 15) & ~15ull;   /* mostly 16-aligned starts */
    }
    uint64_t cs = off + R(64);
    code = malloc(cs);
    for (uint64_t i = 0; i < cs; i++) code[i] = 1 + R(255);
    uint32_t nl = 0;
    uint64_t last = 0;
    for (uint32_t j = 0; j < nb; j++) {
        uint64_t a = ents[j].code_off, e = j + 1 < nb ? ents[j + 1].code_off : cs;
        unsigned k = R(5);
        for (unsigned q = 0; q < k; q++) {
            uint64_t s = a + R((unsigned)(e - a));
            if (R(3)) s &= ~3ull;              /* mostly aligned sites */
            if (R(40) == 0) s = ((a + 4095) & ~4095ull) - 1 - R(3);   /* try a page-straddling site */
            if (s < a || s >= e || s + 4 > cs || (nl && s < last + 4)) continue;
            links[nl].site = (uint32_t)s;
            links[nl].target = R(8) ? R(nb) : j;
            last = s;
            nl++;
        }
    }
    uint32_t np = (uint32_t)((cs + 4095) / 4096);
    *z = (aot_lazy){&IM, rx, cs, code, cs, {NULL, ents, links, code}, nb, nl, np, NULL, calloc(nb, 1), calloc(np, 1)};
}

static bool link_bytes(uint64_t b, uint32_t *which)
{   /* is byte b inside a link site; which link */
    uint32_t lo = 0, hi = z->nl;
    while (lo < hi) { uint32_t m = (lo + hi) / 2; if ((uint64_t)links[m].site + 3 < b) lo = m + 1; else hi = m; }
    if (lo < z->nl && links[lo].site <= b && b <= (uint64_t)links[lo].site + 3) { *which = lo; return true; }
    return false;
}

static void check(const char *op)
{
    for (uint32_t j = 0; j < z->nb; j++) {
        uint32_t a, e, l;
        uint64_t wend = lazy_block(z, j, &a, &e, &l);
        bool ready = true, touchdiv = false;
        for (uint32_t p = a / 4096; p <= (wend - 1) / 4096; p++) {
            if (z->page[p] != LZ_DONE) ready = false;
            if (prediv[p]) touchdiv = true;
        }
        if (!!z->filled[j] != ready) FAIL("%s: block %u filled=%d ready=%d", op, j, z->filled[j], ready);
        if (!z->filled[j]) continue;
        if (touchdiv) FAIL("%s: block %u filled on a page diverged before its write", op, j);
        for (uint64_t b = a; b < wend; b++) {
            uint32_t k;
            if (link_bytes(b, &k)) continue;
            if (b >= e) continue;
            if (rx[b] != code[b]) { FAIL("%s: block %u byte %llu rx %02x file %02x", op, j, (unsigned long long)b, rx[b], code[b]); break; }
        }
        for (uint32_t k = l; k < z->nl && links[k].site < e; k++) {
            uint64_t s = links[k].site;
            int32_t got, want;
            memcpy(&got, rx + s, 4); memcpy(&want, code + s, 4);
            bool straddle = s / 4096 != (s + 3) / 4096;
            if (got == 0) continue;
            if (straddle) { FAIL("%s: straddling site %llu of block %u not cut (%08x)", op, (unsigned long long)s, j, got); continue; }
            if (got != want) { FAIL("%s: site %llu of block %u neither cut nor the file's", op, (unsigned long long)s, j); continue; }
            if (links[k].target != j && !z->filled[links[k].target]) FAIL("%s: block %u links to block %u not filled", op, j, links[k].target);
        }
    }
    int64_t base; memcpy(&base, rx, 8);
    if (z->page[0] == LZ_DONE && (uint64_t)base != IM.base) FAIL("%s: base slot", op);
}

int main(int argc, char **argv)
{
    unsigned seed = argc > 1 ? (unsigned)atoi(argv[1]) : 1, mode = argc > 2 ? (unsigned)atoi(argv[2]) : 0;
    rs ^= seed * 0x9E3779B97F4A7C15ull;
    rx = aligned_alloc(4096, REG); obj = aligned_alloc(4096, REG);
    memset(rx, 0, REG); memset(obj, 0, REG);
    gen(300 + R(900));
    prediv = calloc(z->np, 1);
    if (mode >= 1) for (uint32_t p = 1; p < z->np; p++) if (R(30) == 0) { prediv[p] = 1; div_[p] = 1; }
    if (z->cs > REG) { fprintf(stderr, "blob too big\n"); return 2; }
    /* install: page 0 */
    if (!lazy_write(z, 0, 1) || z->page[0] != LZ_DONE) { fprintf(stderr, "page 0 refused\n"); return 2; }
    lazy_recs[0] = z; lazy_n = 1;
    check("install");
    uint8_t *snap = malloc(z->cs + 4096), *pst = malloc(z->np);
    uint64_t fills = 0, falses = 0, chains = 0, chain_ok = 0, postdiv = 0;
    for (int it = 0; it < 1500 && !fails; it++) {
        if (mode >= 2 && R(200) == 0) {   /* a page diverges after the fact */
            uint32_t p = R(z->np); if (!div_[p]) { div_[p] = 1; postdiv++; }
        }
        memcpy(snap, obj, z->np * 4096ull); memcpy(pst, z->page, z->np);
        if (R(4)) {
            uint32_t i = R(z->nb);
            bool was = z->filled[i];
            bool r = was || aot_lazy_fill(z, i);
            fills++;
            if (r != !!z->filled[i]) FAIL("fill %u returned %d, filled %d", i, r, z->filled[i]);
            if (!r) {
                falses++;
                uint32_t a, e, l; uint64_t wend = lazy_block(z, i, &a, &e, &l);
                bool split = false;
                for (uint32_t p = a / 4096; p <= (wend - 1) / 4096; p++) split |= z->page[p] == LZ_SPLIT;
                if (!split) FAIL("fill %u false without a refused page", i);
            }
            for (uint32_t p = 0; p < z->np; p++)
                if (memcmp(snap + p * 4096ull, obj + p * 4096ull, 4096) && pst[p] != LZ_EMPTY) FAIL("fill %u wrote page %u again (state %d)", i, p, pst[p]);
            if (it % 10 == 0) check("fill");
        } else {
            /* a dispatcher exit at a cut, aligned site whose blocks are both in */
            uint32_t k = R(z->nl ? z->nl : 1);
            if (!z->nl) continue;
            uint64_t s = links[k].site; int32_t got; memcpy(&got, rx + s, 4);
            uint32_t j = blk_at(s), t = links[k].target;
            if (got || (s & 3) || !z->filled[j] || !z->filled[t]) continue;
            chains++;
            pthread_mutex_lock(&jit_lock); pthread_mutex_unlock(&jit_lock);
            bool h = aot_lazy_chain((uint64_t)(uintptr_t)(rx + s), rx + ents[t].code_off);
            if (!h) FAIL("chain at %llu not handled", (unsigned long long)s);
            memcpy(&got, rx + s, 4);
            int32_t want; memcpy(&want, code + s, 4);
            if (got == want) chain_ok++;
            else if (!wx_split_at((uintptr_t)(rx + s))) FAIL("chain at %llu not made and not refused", (unsigned long long)s);
            for (uint32_t p = 0; p < z->np; p++)
                for (uint64_t b = p * 4096ull; b < p * 4096ull + 4096; b++)
                    if (snap[b] != obj[b]) {
                        uint32_t w;
                        if (!link_bytes(b, &w) || (links[w].site & 3) || pst[p] != LZ_DONE) { FAIL("chain wrote byte %llu outside a cut aligned site", (unsigned long long)b); break; }
                    }
            if (it % 10 == 0) check("chain");
        }
    }
    check("end");
    uint32_t nd = 0, ns = 0, nf = 0;
    for (uint32_t p = 0; p < z->np; p++) { nd += z->page[p] == LZ_DONE; ns += z->page[p] == LZ_SPLIT; }
    for (uint32_t j = 0; j < z->nb; j++) nf += z->filled[j];
    printf("seed %u mode %u: nb %u nl %u pages %u done %u split %u; fills %llu (false %llu) filled %u; chains %llu ok %llu; refused %llu; postdiv %llu; fails %llu\n",
           seed, mode, z->nb, z->nl, z->np, nd, ns, (unsigned long long)fills, (unsigned long long)falses, nf,
           (unsigned long long)chains, (unsigned long long)chain_ok, (unsigned long long)n_same_fail, (unsigned long long)postdiv, (unsigned long long)fails);
    return fails ? 1 : 0;
}
