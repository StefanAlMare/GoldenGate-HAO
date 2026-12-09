/* GG-C2 guest bench (arm64), runtime revision 2 timings: fib(27) (calls: STP/LDP of X pairs on SP), a loop of
 * LDP/STP through a register base (GG-C2-ISS-016) and a loop of CMGT .2D (GG-C2-ISS-019). Prints a checksum
 * line on stdout and the milliseconds of each part on stderr.   gg_c2_guest_bench [REPS] */
#include <arm_neon.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e3 + ts.tv_nsec / 1e6; }
__attribute__((noinline)) static long fib(long n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
__attribute__((noinline)) static void pcopy(uint64_t *d, const uint64_t *s, long n)
{
    for (long i = 0; i < n; i += 2) {
        uint64_t a, b;
        __asm__ volatile("ldp %0, %1, [%2]" : "=r"(a), "=r"(b) : "r"(s + i) : "memory");
        __asm__ volatile("stp %0, %1, [%2]" :: "r"(a + 1), "r"(b), "r"(d + i) : "memory");
    }
}
__attribute__((noinline)) static uint64_t vcmp(const int64_t *a, const int64_t *b, long n)
{
    uint64x2_t acc = vdupq_n_u64(0);
    for (long i = 0; i < n; i += 2) acc = vsubq_u64(acc, vcgtq_s64(vld1q_s64(a + i), vld1q_s64(b + i)));
    return vgetq_lane_u64(acc, 0) + vgetq_lane_u64(acc, 1);
}
int main(int argc, char **argv)
{
    int reps = argc > 1 ? atoi(argv[1]) : 1;
    double t0 = now(); long f = 0; for (int r = 0; r < reps; r++) f += fib(27); double t1 = now();
    long n = 1 << 16; uint64_t *s = aligned_alloc(16, n * 8), *d = aligned_alloc(16, n * 8);
    for (long i = 0; i < n; i++) s[i] = (uint64_t)i * 0x9E3779B97F4A7C15ull;
    for (int r = 0; r < 20 * reps; r++) pcopy(d, s, n);
    double t2 = now();
    int64_t *a = (int64_t *)s, *b = (int64_t *)d; uint64_t c = 0;
    for (int r = 0; r < 50 * reps; r++) c += vcmp(a, b + 2, n - 2);   /* s[i] against s[i+2]+1: about half true */
    double t3 = now();
    uint64_t x = 0; for (long i = 0; i < n; i++) x ^= d[i];
    printf("fib=%ld copy=%llx cmp=%llu\n", f, (unsigned long long)x, (unsigned long long)c);
    fprintf(stderr, "ms fib %.1f pair %.1f cmgt2d %.1f\n", t1 - t0, t2 - t1, t3 - t2);
    return 0;
}
