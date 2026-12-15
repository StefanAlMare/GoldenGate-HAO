#include "mock.h"
#include USD_INC
static uint64_t rng;
static uint64_t rnd(void) { rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17; return rng; }
static char pathbuf[20000][48];
static int npaths;
static const char *mkpath(const char *fmt, int k) { snprintf(pathbuf[npaths], 48, fmt, k); return pathbuf[npaths++]; }
static const uint32_t KINDS[5] = {LC_LOAD_DYLIB, LC_REEXPORT_DYLIB, LC_LOAD_WEAK_DYLIB, LC_LAZY_LOAD_DYLIB, LC_LOAD_UPWARD_DYLIB};
/* a header with ndeps load commands naming deps[] */
static size_t mkhdr(uint8_t *out, const char **deps, int ndeps) {
    struct mach_header_64 *h = (void *)out; memset(h, 0, sizeof *h); h->magic = MH_MAGIC_64;
    uint8_t *q = out + sizeof *h;
    for (int i = 0; i < ndeps; i++) {
        size_t sl = strlen(deps[i]) + 1, cs = (sizeof(struct dylib_command) + sl + 7) & ~7ul;
        struct dylib_command *c = (void *)q; memset(q, 0, cs);
        c->cmd = KINDS[rnd() % 5]; c->cmdsize = (uint32_t)cs; c->dylib.name.offset = sizeof *c; memcpy(q + sizeof *c, deps[i], sl); q += cs;
    }
    h->ncmds = (uint32_t)ndeps; h->sizeofcmds = (uint32_t)(q - out - sizeof *h);
    return (size_t)(q - out);
}
static unsigned gmask;
static bool guest_only(const char *p) { return ((strlen(p) * 31u + (unsigned char)p[strlen(p) - 1]) & 3) != (gmask & 3); }
int main(int argc, char **argv) {
    unsigned seed = argc > 1 ? (unsigned)atoi(argv[1]) : 1;
    rng = 0x9E3779B97F4A7C15ull * (seed + 1);
    int nreal = 40 + (int)(rnd() % 400), nusd = 1 + (int)(rnd() % 4), nnatonly = (int)(rnd() % 30);
    /* arm64e images (some aliases), usd roots among them */
    const char *real[600]; int isusd[600];
    for (int k = 0; k < nreal; k++) { isusd[k] = k < nusd; real[k] = isusd[k] ? mkpath("/usr/lib/usd/libusd%d.dylib", k) : mkpath("/S/L/F/f%d", k); }
    const char *natonly[40]; for (int k = 0; k < nnatonly; k++) natonly[k] = (rnd() % 7 == 0) ? mkpath("/usr/lib/usd/native%d.dylib", k) : mkpath("/S/L/N/n%d", k);
    const char *ghost[20]; for (int k = 0; k < 20; k++) ghost[k] = mkpath("/nowhere/g%d", k);
    D.images = calloc(nreal * 2, sizeof *D.images); arm_mh = calloc(nreal * 2, sizeof *arm_mh);
    const char *alias[600] = {0};
    for (int k = 0; k < nreal; k++) {
        const char *deps[12]; int nd = (int)(rnd() % 6);
        for (int i = 0; i < nd; i++) { uint64_t r = rnd() % 10; deps[i] = r < 6 ? real[rnd() % nreal] : r < 8 ? (nnatonly ? natonly[rnd() % nnatonly] : real[0]) : ghost[rnd() % 20]; }
        uint8_t *buf = calloc(1, 4096); mkhdr(buf, deps, nd);
        uint64_t addr = 0x180000000ull + 0x10000ull * k;
        D.images[D.nimages].path = real[k]; D.images[D.nimages].addr = addr; arm_mh[D.nimages++] = (void *)buf;
        if (rnd() % 8 == 0) { alias[k] = mkpath("/S/L/F/alias%d", k); D.images[D.nimages].path = alias[k]; D.images[D.nimages].addr = addr; arm_mh[D.nimages++] = (void *)buf; }
    }
    /* the native cache: most real images (by path, sometimes the alias), and the native-only ones */
    nat_len = 1 << 22; nat_base = aligned_alloc(4096, nat_len); memset(nat_base, 0, nat_len);
    memcpy(nat_base, "dyld_v1   x86_64", 16);
    uint32_t moff = 0x200; memcpy(nat_base + 0x10, &moff, 4); uint32_t one = 1; memcpy(nat_base + 0x14, &one, 4);
    uint64_t first = 0x7ff800000000ull, fsz = nat_len; memcpy(nat_base + moff, &first, 8); memcpy(nat_base + moff + 8, &fsz, 8);
    uint32_t io = 0x1000, ic = 0; size_t sp = 0x40000, hp = 0x80000;
    for (int k = 0; k < nreal + nnatonly; k++) {
        if (k < nreal && rnd() % 6 == 0) continue;   /* no native copy */
        const char *p = k < nreal ? (alias[k] && rnd() % 2 ? alias[k] : real[k]) : natonly[k - nreal];
        size_t l = strlen(p) + 1; memcpy(nat_base + sp, p, l); uint32_t po = (uint32_t)sp; sp += l;
        const char *deps[12]; int nd = (int)(rnd() % 6);
        for (int i = 0; i < nd; i++) { uint64_t r = rnd() % 10; deps[i] = r < 6 ? real[rnd() % nreal] : r < 8 ? (nnatonly ? natonly[rnd() % nnatonly] : real[0]) : ghost[rnd() % 20]; }
        hp = (hp + 7) & ~7ul; size_t hl = mkhdr(nat_base + hp, deps, nd);
        uint64_t a = first + hp; hp += hl;
        uint8_t *e = nat_base + io + 32ull * ic; memcpy(e, &a, 8); memcpy(e + 24, &po, 4); ic++;
        if (k < nreal && rnd() % 5 == 0) {   /* a second native entry (alias) for the same header */
            const char *p2 = mkpath("/S/L/F/natalias%d", k); size_t l2 = strlen(p2) + 1; memcpy(nat_base + sp, p2, l2); uint32_t po2 = (uint32_t)sp; sp += l2;
            e = nat_base + io + 32ull * ic; memcpy(e, &a, 8); memcpy(e + 24, &po2, 4); ic++;
        }
    }
    memcpy(nat_base + 0x1c0, &io, 4); memcpy(nat_base + 0x1c4, &ic, 4);
    /* the queries, in the runtime's order: the world, then the closure (a world-on process), the members, again */
    const char *roots[16]; int nr = 1 + (int)(rnd() % 8);
    for (int i = 0; i < nr; i++) roots[i] = rnd() % 5 ? real[rnd() % nreal] : ghost[rnd() % 20];
    gmask = (unsigned)rnd();
    const char *why = NULL;
    int w = hao_dsc_usd_world(roots, nr, guest_only, &why);
    printf("world %d %s\n", w, why ? why : "-");
#ifdef NEW
    if (maps_live != 0 || usd_ix) { printf("NEW-FAIL tables live after the world decision: %d mappings\n", maps_live); }
#endif
    for (int k = 0; k < nreal; k++) printf("closure %s %d\n", real[k], hao_dsc_usd_closure(real[k]));
    for (int k = 0; k < nreal; k++) if (alias[k]) printf("closure %s %d\n", alias[k], hao_dsc_usd_closure(alias[k]));
    for (int k = 0; k < 20; k++) printf("closure %s %d\n", ghost[k], hao_dsc_usd_closure(ghost[k]));
    const char **mem = NULL; int nm = hao_dsc_usd_members(&mem);
    printf("members %d\n", nm); for (int i = 0; i < nm; i++) printf("  %s\n", mem[i]);
    free(mem);
    /* the world once more with other roots (not done by the runtime, but must stay right after a release) */
    for (int i = 0; i < nr; i++) roots[i] = real[rnd() % nreal];
    w = hao_dsc_usd_world(roots, nr, guest_only, &why);
    printf("world2 %d %s\n", w, why ? why : "-");
    printf("closure-after %d\n", hao_dsc_usd_closure(real[nreal - 1]));
    return 0;
}
