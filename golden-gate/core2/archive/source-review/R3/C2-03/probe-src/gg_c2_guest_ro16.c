/* GG-C2 guest ro16 (arm64): aligned LDP and LDXP of two X registers from memory this process may not write.
 * On Core 2 hao reads 16 bytes atomically with lock cmpxchg16b, which writes; these reads must still work:
 *  (1) a constant table in __TEXT (maximum protection without write),
 *  (2) an anonymous page made read-only with mprotect (maximum protection still allows write),
 *  (3) LDXP + CLREX on the same pages,
 *  (4) a read of a PROT_NONE page must still fault (SIGSEGV/SIGBUS caught here) and nothing else must.
 * Prints one line ending in PASS or FAIL. */
#include <setjmp.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

__attribute__((aligned(16))) static const uint64_t table[64] = {
    0x0101010101010101ull, 0x0202020202020202ull, 0x0303030303030303ull, 0x0404040404040404ull,
    0x1111111111111111ull, 0x2222222222222222ull, 0x3333333333333333ull, 0x4444444444444444ull,
};

static inline void ldp(const void *p, uint64_t *a, uint64_t *b)
{
    uint64_t x, y;
    __asm__ volatile("ldp %0, %1, [%2]" : "=&r"(x), "=&r"(y) : "r"(p) : "memory");
    *a = x; *b = y;
}
static inline void ldxp(const void *p, uint64_t *a, uint64_t *b)
{
    uint64_t x, y;
    __asm__ volatile("ldxp %0, %1, [%2]\n\tclrex" : "=&r"(x), "=&r"(y) : "r"(p) : "memory");
    *a = x; *b = y;
}

static sigjmp_buf jb;
static volatile int faults;
static void on_sig(int s) { (void)s; faults++; siglongjmp(jb, 1); }

int main(void)
{
    int bad = 0;
    uint64_t a, b, sum = 0, msum = 0;
    /* (1) __TEXT constants, many times (the second and later reads of a page take the remembered path) */
    for (int r = 0; r < 1000; r++)
        for (int k = 0; k < 8; k += 2) {
            ldp(&table[k], &a, &b);
            if (a != table[k] || b != table[k + 1]) bad++;
            sum += a ^ b;
        }
    /* (2) anonymous page, read-only by mprotect */
    long pg = getpagesize();
    uint64_t *m = mmap(NULL, (size_t)pg, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    if (m == MAP_FAILED) { puts("mmap FAIL"); return 1; }
    for (int k = 0; k < 8; k++) m[k] = 0xA5A5000000000000ull | (uint64_t)k;
    mprotect(m, (size_t)pg, PROT_READ);
    for (int r = 0; r < 100; r++) {
        ldp(&m[2], &a, &b);
        if (a != m[2] || b != m[3]) bad++;
        msum += a + b;
    }
    /* (3) LDXP on both */
    ldxp(&table[4], &a, &b); if (a != table[4] || b != table[5]) bad++;
    ldxp(&m[6], &a, &b); if (a != m[6] || b != m[7]) bad++;
    /* (4) PROT_NONE must fault, once */
    signal(SIGSEGV, on_sig); signal(SIGBUS, on_sig);
    mprotect(m, (size_t)pg, PROT_NONE);
    if (!sigsetjmp(jb, 1)) { ldp(&m[0], &a, &b); bad++; }
    signal(SIGSEGV, SIG_DFL); signal(SIGBUS, SIG_DFL);
    printf("ro16 const=%#llx mprotect=%#llx faults=%d bad=%d %s\n", (unsigned long long)sum, (unsigned long long)msum, faults, bad,
           bad == 0 && faults == 1 ? "PASS" : "FAIL");
    return 0;
}
