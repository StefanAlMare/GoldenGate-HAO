#define _GNU_SOURCE
/* patch 35 sim: writer layout (extracted), hao_aot_check (extracted), lazy lookup (extracted) */
#include "ext-check.c"
#include <stdlib.h>
static int fails, checks;
#define CHECK(c, ...) do { checks++; if (!(c)) { fails++; printf("FAIL: "); printf(__VA_ARGS__); printf("\n"); } } while (0)
static uint64_t rng = 88172645463325252ull;
static uint64_t rnd(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return rng; }
static int cmp_u64(const void *a, const void *b) { uint64_t x = *(const uint64_t *)a, y = *(const uint64_t *)b; return x < y ? -1 : x > y; }
static int cmp_guest_old(const void *a, const void *b, void *ents) {   /* L12 aot_cmp_guest, glibc arg order */
    const hao_aot_ent *e = ents; uint32_t x = e[*(const uint32_t *)a].guest_off, y = e[*(const uint32_t *)b].guest_off; return x < y ? -1 : x > y; }
static uint8_t gen[16] = {9}, uuid[16] = {7};
static uint64_t rlo[1] = {0x1000}, rhi[1];
static uint8_t cid[HAO_AOT_ID_LEN] = {1, 2, 3};
typedef struct { const uint32_t *by_guest; uint32_t nb; hao_aot_view v; } zz;
static long take(const zz *z, uint64_t base, uint64_t pc) {   /* returns block index or -1 */
    struct { uint64_t base; } imv = {base}, *im = &imv;
#define return_NULL return -1
#define NULL_ -1
    if (!z || pc < im->base || pc - im->base > UINT32_MAX) return -1;
    uint32_t go = (uint32_t)(pc - im->base), lo = 0, hi = z->nb;
    while (lo < hi) { uint32_t m = lo + (hi - lo) / 2; if (z->v.ents[z->by_guest[m]].guest_off < go) lo = m + 1; else hi = m; }
    if (lo == z->nb || z->v.ents[z->by_guest[lo]].guest_off != go) return -1;
    uint32_t i = z->by_guest[lo];
    return i;
}
/* build a cache of nents blocks with the extracted writer code; returns file, size */
static uint8_t *build(size_t nents, size_t *outsz, hao_aot_expect *x, hao_aot_ent **oents) {
    uint64_t vmsize = 0x1000 + 4 * (nents * 8 + 64);
    rhi[0] = vmsize;
    hao_aot_ent *ents = malloc((nents ? nents : 1) * sizeof *ents);
    uint8_t *seen = calloc(vmsize / 4, 1);
    /* unique guest offsets in random order (depth-first emission is not guest-sorted), code offsets increasing by 16..64 */
    uint32_t co = 16;
    for (size_t e = 0; e < nents; e++) {
        uint32_t g; do g = 0x1000 + 4 * (uint32_t)(rnd() % ((vmsize - 0x1000) / 4)); while (seen[g / 4]); seen[g / 4] = 1;
        ents[e].guest_off = g; ents[e].code_off = co; co += 16 * (1 + rnd() % 4);
    }
    uint64_t code_size = co + 16;
    uint8_t *buf = malloc(code_size); memset(buf, 0x90, code_size);
    size_t nl = nents ? nents / 3 : 0;
    hao_aot_link *links = malloc((nl ? nl : 1) * sizeof *links);
    for (size_t k = 0; k < nl; k++) {   /* site inside block k*3 (+4), increasing */
        uint32_t site = ents[k * 3].code_off + 4, tg = (uint32_t)(rnd() % nents);
        int32_t rel = (int32_t)ents[tg].code_off - (int32_t)(site + 4); memcpy(buf + site, &rel, 4);
        links[k] = (hao_aot_link){site, tg};
    }
    uint64_t *sorted = malloc((nents ? nents : 1) * 8);
    for (size_t e = 0; e < nents; e++) sorted[e] = (uint64_t)ents[e].guest_off << 32 | e;
    qsort(sorted, nents, 8, cmp_u64);
    hao_aot_hdr h; memset(&h, 0, sizeof h);
    memcpy(h.magic, HAO_AOT_MAGIC, 8); h.version = HAO_AOT_VERSION; h.hdr_size = sizeof h;
    memcpy(h.uuid, uuid, 16); memcpy(h.gen, gen, 16); h.vmsize = vmsize; h.guest_id = 0x55;
    h.id_kind = HAO_AOT_ID_CDHASH; h.id_hash = 2; memcpy(h.code_id, cid, sizeof cid);
    h.nblocks = (uint32_t)nents; h.nlinks = (uint32_t)nl; h.code_size = code_size;
    uint8_t *file = NULL;
#include "ext-writer.inc"
    memset(q, 0, 8);
    memcpy(file, &h, sizeof h);
    h.payload_hash = hao_aot_file_hash(file, h.file_size);
    memcpy(file, &h, sizeof h);
    *x = (hao_aot_expect){uuid, gen, vmsize, 0x55, rlo, rhi, 1, HAO_AOT_ID_CDHASH, 2, cid, 0};
    *outsz = (size_t)h.file_size; *oents = ents;
    free(seen); free(buf); free(links); free(sorted);
    return file;
oom: return NULL;
}
static void rehash(uint8_t *f, size_t n) { hao_aot_hdr *h = (hao_aot_hdr *)f; h->payload_hash = hao_aot_file_hash(f, n); }
int main(void) {
    char why[512];
    size_t sizes[] = {0, 1, 2, 3, 7, 8, 1000, 1001, 218003};
    for (unsigned si = 0; si < sizeof sizes / sizeof *sizes; si++) {
        size_t nb = sizes[si], n; hao_aot_expect x; hao_aot_ent *ents;
        uint8_t *f0 = build(nb, &n, &x, &ents);
        uint8_t *f = aligned_alloc(16, (n + 15) & ~(size_t)15); memcpy(f, f0, n);
        hao_aot_view v;
        int r = hao_aot_check(f, n, &x, &v, why, sizeof why);
        CHECK(r == 0 || (nb == 0), "nb=%zu valid cache accepted (%s)", nb, why);
        if (nb == 0) { printf("nb=0: %s (%s)\n", r == 0 ? "accepted" : "rejected", r ? why : "-"); free(f); free(f0); free(ents); continue; }
        CHECK(n == sizeof(hao_aot_hdr) + 8 * nb + HAO_AOT_GIDX_SIZE(nb) + 8 * (nb / 3) + v.hdr->code_size, "nb=%zu size", nb);
        CHECK((uintptr_t)v.links % 8 == 0 && (const uint8_t *)v.gidx == (const uint8_t *)v.ents + 8 * nb, "nb=%zu layout/alignment", nb);
        /* the file's index equals what L12 built at every launch (malloc + qsort_r) */
        uint32_t *by = malloc(nb * 4); for (uint32_t k = 0; k < nb; k++) by[k] = k;
        qsort_r(by, nb, 4, cmp_guest_old, (void *)v.ents);
        CHECK(memcmp(by, v.gidx, nb * 4) == 0, "nb=%zu gidx == L12 by[]", nb);
        /* lazy lookup through the file's index: every block found, misses return -1 */
        zz z = {v.gidx, (uint32_t)nb, v}; uint64_t base = 0x100000000ull; size_t bad = 0, miss = 0;
        for (uint32_t k = 0; k < nb; k++) if (take(&z, base, base + v.ents[k].guest_off) != (long)k) bad++;
        for (int t = 0; t < 2000; t++) { uint32_t g = (uint32_t)(rnd() % (x.vmsize + 64)); int is = 0;
            for (uint32_t k = 0; k < nb && !is; k++) is = v.ents[k].guest_off == g; if (!is && take(&z, base, base + g) != -1) miss++; }
        CHECK(bad == 0 && miss == 0, "nb=%zu lookup: %zu wrong, %zu false hits", nb, bad, miss);
        CHECK(take(&z, base, base - 4) == -1 && take(&z, base, base + 0x100000000ull) == -1, "nb=%zu out of range", nb);
        free(by);
        uint32_t *gi = (uint32_t *)((uint8_t *)f + sizeof(hao_aot_hdr) + 8 * nb);
#define MUT(what, stmt, needle) do { memcpy(f, f0, n); stmt; rehash(f, n); int r_ = hao_aot_check(f, n, &x, &v, why, sizeof why); \
        CHECK(r_ != 0 && strstr(why, needle), "nb=%zu %s rejected (%s)", nb, what, r_ ? why : "accepted"); } while (0)
        MUT("index entry out of range", gi[nb / 2] = (uint32_t)nb, "guest index");
        MUT("index entry huge", gi[0] = 0xffffffffu, "guest index");
        if (nb >= 2) {
            MUT("two index entries swapped", { uint32_t t = gi[0]; gi[0] = gi[nb - 1]; gi[nb - 1] = t; }, "not increasing");
            MUT("duplicate index entry", gi[1] = gi[0], "not increasing");
            MUT("duplicate guest offset", { hao_aot_ent *e = (hao_aot_ent *)(f + sizeof(hao_aot_hdr)); e[gi[1]].guest_off = e[gi[0]].guest_off; }, "not increasing");
        }
        if (nb & 1) MUT("index pad not zero", ((uint8_t *)gi)[4 * nb + 3] = 1, "padding");
        MUT("version 10 (no index), rehashed", ((hao_aot_hdr *)f)->version = 10, "format version");
        /* the v10 layout (no index) under a v11 header: sizes no longer add up */
        { size_t gsz = HAO_AOT_GIDX_SIZE(nb), m = n - gsz; uint8_t *g = aligned_alloc(16, (m + 15) & ~(size_t)15);
          memcpy(g, f0, sizeof(hao_aot_hdr) + 8 * nb); memcpy(g + sizeof(hao_aot_hdr) + 8 * nb, f0 + sizeof(hao_aot_hdr) + 8 * nb + gsz, m - sizeof(hao_aot_hdr) - 8 * nb);
          ((hao_aot_hdr *)g)->file_size = m; rehash(g, m);
          int r2 = hao_aot_check(g, m, &x, &v, why, sizeof why); CHECK(r2 != 0 && strstr(why, "sizes do not add up"), "nb=%zu v10 layout rejected (%s)", nb, r2 ? why : "accepted"); free(g); }
        /* an unrehashed index change is caught by the payload hash */
        memcpy(f, f0, n); gi[0] ^= 1; r = hao_aot_check(f, n, &x, &v, why, sizeof why); CHECK(r != 0 && strstr(why, "payload hash"), "nb=%zu index change not rehashed (%s)", nb, r ? why : "accepted");
        printf("nb=%zu file=%zu bytes (index %llu bytes, file-backed) ok\n", nb, n, (unsigned long long)HAO_AOT_GIDX_SIZE(nb));
        free(f); free(f0); free(ents);
    }
    printf("%s %d/%d\n", fails ? "SIM FAIL" : "SIM PASS", checks - fails, checks);
    return fails != 0;
}
