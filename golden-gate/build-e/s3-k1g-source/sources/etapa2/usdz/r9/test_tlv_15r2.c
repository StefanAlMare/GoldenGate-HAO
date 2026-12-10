/* GG-CORE-DSC-TLV-TEMPLATE r2: verificarea offline a buclei din hao_tlv_setup (textul exact din patch, loop.inc)
 * pe octeții reali din cache-ul 26B131: libusd_ms (30 clasici) și CoreUSDEdit (16 optimizați cu conținut inițial),
 * din extragerea r8, plus primul descriptor respins de r1 din fiecare din cele 54 de imagini ale recensământului R9
 * (optimizați fără conținut inițial: distanța 0). Controale negative: fără șablon (starea de dinainte de 15), mărime
 * greșită, distanță 0 cu conținut inițial, variabilă în afara șablonului, început greșit. */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
#include <setjmp.h>
typedef struct { uint64_t thunk, key, offset; } tlv_desc;
typedef struct { const char *path; uint64_t tlv_desc, tlv_desc_count, tlv_init_start, tlv_init_size, tlv_total_size; } hao_image;
#define HAO_LOG(l, ...) do { if ((l) == 0 && verbose) fprintf(stderr, __VA_ARGS__); } while (0)
static int verbose = 1;
static jmp_buf jb; static int aborted;
#define abort() do { aborted = 1; longjmp(jb, 1); } while (0)
static void setup(hao_image *img) {
    tlv_desc *d = (tlv_desc *)(uintptr_t)img->tlv_desc;
#include "loop.inc"
}
static int run_bin(const char *name, const char *bin, uint64_t base, uint64_t desc, uint64_t n, uint64_t lo, uint64_t total, uint64_t init, int expect_abort, const uint64_t *want) {
    FILE *f = fopen(bin, "rb"); if (!f) { printf("%s: lipsește %s\n", name, bin); return 0; }
    fseek(f, 0, SEEK_END); long sz = ftell(f); rewind(f);
    uint8_t *buf = malloc(sz); if (fread(buf, 1, sz, f) != (size_t)sz) return 0; fclose(f);
    hao_image img = { name, (uint64_t)(uintptr_t)(buf + (desc - base)), n, (uint64_t)(uintptr_t)(buf + (lo - base)), init, total };
    aborted = 0;
    if (!setjmp(jb)) setup(&img);
    tlv_desc *d = (tlv_desc *)(uintptr_t)img.tlv_desc;
    int ok = aborted == expect_abort;
    if (!aborted) for (uint64_t k = 0; k < n; k++) ok &= d[k].offset < total && (!want || d[k].offset == want[k]);
    printf("%-44s %s (oprit=%d)\n", name, ok ? "PASS" : "FAIL", aborted);
    free(buf); return ok;
}
struct cs { const char *name; uint64_t desc, key, off, lo, total, init; };
static const struct cs C[] = {
#include "cases.inc"
};
/* un descriptor real la adresa lui reală relativă la șablon */
static int run_case(const struct cs *c, uint64_t total, uint64_t init, uint64_t key, int expect_abort, const char *tag) {
    uint64_t lo = c->desc < c->lo ? c->desc : c->lo, hi = c->desc + 24 > c->lo + c->total ? c->desc + 24 : c->lo + c->total;
    uint8_t *buf = calloc(1, hi - lo + 64);
    tlv_desc *d = (tlv_desc *)(buf + (c->desc - lo));
    d->thunk = 0x180467b08; d->key = key; d->offset = c->off;
    hao_image img = { c->name, (uint64_t)(uintptr_t)d, 1, (uint64_t)(uintptr_t)(buf + (c->lo - lo)), init, total };
    aborted = 0;
    if (!setjmp(jb)) setup(&img);
    int ok = aborted == expect_abort && (aborted || (d->offset == key >> 32 && d->offset < total));
    if (!ok) printf("  FAIL %s %s: oprit=%d offset=%#llx\n", tag, c->name, aborted, (unsigned long long)d->offset);
    free(buf); return ok;
}
int main(void) {
    int ok = 1, n = sizeof C / sizeof C[0], pos = 0, neg = 0;
    uint64_t cue_want[16] = {0x38,0x70,0x40,0x88,0x18,0xa8,0x20,0x98,0x28,0x0,0xc0,0x30,0x48,0x50,0x58,0x60};
    ok &= run_bin("libusd_ms clasic (30)", "r8/usd.AUTH.bin", 0x2e432ea80, 0x2e4338680, 30, 0x2e4338950, 0x44158, 0x4, 0, NULL);
    ok &= run_bin("CoreUSDEdit optimizat cu conținut (16)", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0xe0, 0x1, 0, cue_want);
    ok &= run_bin("NEG libusd_ms fără șablon (înainte de 15)", "r8/usd.AUTH.bin", 0x2e432ea80, 0x2e4338680, 30, 0x2e4338950, 0, 0, 1, NULL);
    ok &= run_bin("NEG CoreUSDEdit fără șablon", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0, 0, 1, NULL);
    ok &= run_bin("NEG CoreUSDEdit început greșit", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb200, 0xe0, 0x1, 1, NULL);
    ok &= run_bin("NEG CoreUSDEdit mărime greșită", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0xd0, 0x1, 1, NULL);
    verbose = 0;
    for (int i = 0; i < n; i++) {
        pos += run_case(&C[i], C[i].total, C[i].init, C[i].key, 0, "POZ");
        /* negative pe același descriptor real */
        neg += run_case(&C[i], 0, 0, C[i].key, 1, "NEG fără șablon");
        neg += run_case(&C[i], C[i].total + 8, C[i].init, C[i].key, 1, "NEG mărime");
        neg += run_case(&C[i], C[i].total, 1, C[i].key, 1, "NEG distanță 0 cu conținut");
        neg += run_case(&C[i], C[i].total, C[i].init, (C[i].total << 32) | (C[i].key & 0xffffffff), 1, "NEG variabilă în afară");
    }
    printf("cele %d imagini optimizate fără conținut inițial (respinse de r1): %d/%d admise corect; controale negative %d/%d\n", n, pos, n, neg, 4 * n);
    ok &= pos == n && neg == 4 * n;
    printf("VERDICT=%s\n", ok ? "PASS" : "FAIL");
    return !ok;
}
