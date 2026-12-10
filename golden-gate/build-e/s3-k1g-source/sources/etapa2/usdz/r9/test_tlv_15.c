#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <setjmp.h>
typedef struct { uint64_t thunk, key, offset; } tlv_desc;
typedef struct { const char *path; uint64_t tlv_desc, tlv_desc_count, tlv_init_start, tlv_init_size, tlv_total_size; } hao_image;
#define HAO_LOG(l, ...) fprintf(stderr, __VA_ARGS__)
static jmp_buf jb; static int aborted;
#define abort() do { aborted = 1; longjmp(jb, 1); } while (0)
static void setup(hao_image *img) {
    tlv_desc *d = (tlv_desc *)(uintptr_t)img->tlv_desc;
#include "loop.inc"
}
static int run(const char *name, const char *bin, uint64_t base, uint64_t desc, uint64_t n, uint64_t lo, uint64_t total, uint64_t init, int expect_abort, uint64_t *want) {
    FILE *f = fopen(bin, "rb"); fseek(f, 0, SEEK_END); long sz = ftell(f); rewind(f);
    uint8_t *buf = malloc(sz); fread(buf, 1, sz, f); fclose(f);
    hao_image img = { name, (uint64_t)(uintptr_t)(buf + (desc - base)), n, (uint64_t)(uintptr_t)(buf + (lo - base)), init, total };
    aborted = 0;
    if (!setjmp(jb)) setup(&img);
    tlv_desc *d = (tlv_desc *)(uintptr_t)img.tlv_desc;
    int ok = aborted == expect_abort;
    if (!aborted && want) for (uint64_t k = 0; k < n; k++) ok &= d[k].offset == want[k];
    if (!aborted) for (uint64_t k = 0; k < n; k++) ok &= d[k].offset < total;
    printf("%s: %s (aborted=%d)\n", name, ok ? "PASS" : "FAIL", aborted);
    if (!aborted && !want) { printf("  offsets:"); for (uint64_t k = 0; k < n; k++) printf(" %#llx", (unsigned long long)d[k].offset); printf("\n"); }
    free(buf); return ok;
}
int main(void) {
    int ok = 1;
    uint64_t cue_want[16] = {0x38,0x70,0x40,0x88,0x18,0xa8,0x20,0x98,0x28,0x0,0xc0,0x30,0x48,0x50,0x58,0x60};
    ok &= run("libusd_ms classic", "r8/usd.AUTH.bin", 0x2e432ea80, 0x2e4338680, 30, 0x2e4338950, 0x44158, 0x4, 0, NULL);
    ok &= run("CoreUSDEdit packed", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0xe0, 0x1, 0, cue_want);
    /* negative controls: the pre-15 state (no template read) must stop, as must a wrong template */
    ok &= run("libusd_ms without template (pre-15)", "r8/usd.AUTH.bin", 0x2e432ea80, 0x2e4338680, 30, 0x2e4338950, 0, 0, 1, NULL);
    ok &= run("CoreUSDEdit without template (pre-15)", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0, 0, 1, NULL);
    ok &= run("CoreUSDEdit wrong template start", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb200, 0xe0, 0x1, 1, NULL);
    ok &= run("CoreUSDEdit wrong template size", "r8/cue.AUTH.bin", 0x2e3bf7b50, 0x2e3bfb070, 16, 0x2e3bfb1f0, 0xd0, 0x1, 1, NULL);
    printf("VERDICT=%s\n", ok ? "PASS" : "FAIL");
    return !ok;
}
