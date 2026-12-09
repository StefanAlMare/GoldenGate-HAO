/* GG-C2 guest pair16 (arm64), runtime revision 2: what the Penryn JIT now translates inline instead of
 * sending to the interpreter (GG-C2-ISS-016 X-register LDP/STP with lock cmpxchg16b, GG-C2-ISS-019 CMGT .2D
 * without pcmpgtq). Deterministic output; every section prints one line ending in PASS or FAIL.
 *  atom: one thread stores {k, k} pairs (STP with a register base, and with SP into its own frame) while
 *        another loads them (LDP, register base); no load may see two different halves.
 *  wb:   LDP/STP with pre- and post-index writeback, aligned and not, and LDP whose base is its own target.
 *  ro:   LDP from read-only memory inside a guest signal handler and with SIGSEGV/SIGBUS blocked (those
 *        reads must not fault), STP to a read-only page (the guest gets SIGSEGV/SIGBUS at that address),
 *        LDP from a PROT_NONE page (faults once).
 *  cmp:  signed and unsigned 64-bit lane compares (CMGT/CMHI/CMGE/CMHS/CMLT #0 .2D) over edge values. */
#include <arm_neon.h>
#include <pthread.h>
#include <setjmp.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

static inline void ldp(const void *p, uint64_t *a, uint64_t *b)
{
    uint64_t x, y;
    __asm__ volatile("ldp %0, %1, [%2]" : "=&r"(x), "=&r"(y) : "r"(p) : "memory");
    *a = x; *b = y;
}

/* ---------------------------------------------------------------- atom */
static uint64_t cell[4] __attribute__((aligned(64)));
static _Atomic(uint64_t *) stack_cell;
static atomic_int stop, ready;
static atomic_long wstores;

static void *writer(void *arg)
{
    int sp = (int)(intptr_t)arg;
    uint64_t frame[4] __attribute__((aligned(16))) = {0, 0, 0, 0};
    if (sp) atomic_store(&stack_cell, frame);
    atomic_store(&ready, 1);
    for (uint64_t k = 1; !atomic_load_explicit(&stop, memory_order_relaxed); k++) {
        uint64_t v = k * 0x0101010101010101ull;
        if (sp) {
            /* frame is 16-byte aligned on this thread's stack: store it through SP */
            __asm__ volatile("mov x10, sp\n\t"
                             "mov sp, %1\n\t"
                             "stp %0, %0, [sp]\n\t"
                             "mov sp, x10" :: "r"(v), "r"(frame) : "x10", "memory");
        } else
            __asm__ volatile("stp %0, %0, [%1]" :: "r"(v), "r"(cell) : "memory");
        atomic_store_explicit(&wstores, (long)k, memory_order_relaxed);
    }
    return NULL;
}

static int atom(int sp, long loads)
{
    pthread_t t;
    atomic_store(&stop, 0); atomic_store(&ready, 0); atomic_store(&wstores, 0); atomic_store(&stack_cell, NULL);
    memset(cell, 0, sizeof cell);
    pthread_create(&t, NULL, writer, (void *)(intptr_t)sp);
    while (!atomic_load(&ready)) sched_yield();
    const uint64_t *p = sp ? atomic_load(&stack_cell) : cell;
    long torn = 0, w0 = atomic_load(&wstores);
    for (long k = 0; k < loads; k++) {
        uint64_t a, b;
        ldp(p, &a, &b);
        if (a != b) torn++;
    }
    long overlap = atomic_load(&wstores) - w0;
    atomic_store(&stop, 1);
    pthread_join(t, NULL);
    int ok = torn == 0 && overlap > 1000;
    printf("atom %-10s torn=%ld concurrent_stores=%s %s\n", sp ? "stp-sp" : "stp-reg", torn, overlap > 1000 ? ">1000" : "few", ok ? "PASS" : "FAIL");
    return !ok;
}

/* ---------------------------------------------------------------- wb */
static int wb(void)
{
    uint64_t buf[16] __attribute__((aligned(16)));
    for (int k = 0; k < 16; k++) buf[k] = 0x1000 + (uint64_t)k;
    int bad = 0;
    for (int mis = 0; mis < 2; mis++) {
        uint64_t *p = buf + mis, *q, a, b;
        /* pre-index load */
        q = p;
        __asm__ volatile("ldp %0, %1, [%2, #16]!" : "=&r"(a), "=&r"(b), "+r"(q) :: "memory");
        if (a != p[2] || b != p[3] || q != p + 2) bad++;
        /* post-index load */
        q = p;
        __asm__ volatile("ldp %0, %1, [%2], #32" : "=&r"(a), "=&r"(b), "+r"(q) :: "memory");
        if (a != p[0] || b != p[1] || q != p + 4) bad++;
        /* pre-index store */
        q = p;
        __asm__ volatile("stp %1, %2, [%0, #48]!" : "+r"(q) : "r"(0xAAull + (uint64_t)mis), "r"(0xBBull) : "memory");
        if (p[6] != 0xAAull + (uint64_t)mis || p[7] != 0xBB || q != p + 6) bad++;
        /* post-index store */
        q = p + 8;
        __asm__ volatile("stp %1, %2, [%0], #-16" : "+r"(q) : "r"(0xCCull), "r"(0xDDull) : "memory");
        if (p[8] != 0xCC || p[9] != 0xDD || q != p + 6) bad++;
        /* base is a target: ldp x, y, [x] */
        uint64_t r = (uint64_t)(uintptr_t)(p + 2), s;
        __asm__ volatile("ldp %0, %1, [%0]" : "+r"(r), "=&r"(s) :: "memory");
        if (r != p[2] || s != p[3]) bad++;
    }
    printf("wb pre/post-index aligned+misaligned bad=%d %s\n", bad, bad ? "FAIL" : "PASS");
    return bad != 0;
}

/* ---------------------------------------------------------------- ro */
static uint64_t *rom;
static volatile int h_bad, h_done;
static sigjmp_buf jb;
static volatile int faults;
static volatile uintptr_t fault_addr;

static void on_usr1(int s)
{
    (void)s;
    uint64_t a, b;
    for (int k = 0; k < 8; k += 2) { ldp(&rom[k], &a, &b); if (a != rom[k] || b != rom[k + 1]) h_bad++; }
    h_done = 1;
}
static void on_fault(int s, siginfo_t *si, void *uc)
{
    (void)s; (void)uc;
    faults++;
    fault_addr = (uintptr_t)si->si_addr;
    siglongjmp(jb, 1);
}

static int ro(void)
{
    long pg = getpagesize();
    int bad = 0;
    rom = mmap(NULL, (size_t)pg, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    for (int k = 0; k < 16; k++) rom[k] = 0x5A5A000000000000ull | (uint64_t)k;
    mprotect(rom, (size_t)pg, PROT_READ);
    /* inside a signal handler */
    signal(SIGUSR1, on_usr1);
    raise(SIGUSR1);
    if (!h_done || h_bad) bad++;
    /* with SIGSEGV and SIGBUS blocked */
    sigset_t m, old;
    sigemptyset(&m); sigaddset(&m, SIGSEGV); sigaddset(&m, SIGBUS);
    pthread_sigmask(SIG_BLOCK, &m, &old);
    uint64_t a, b;
    for (int k = 0; k < 16; k += 2) { ldp(&rom[k], &a, &b); if (a != rom[k] || b != rom[k + 1]) bad++; }
    pthread_sigmask(SIG_SETMASK, &old, NULL);
    /* STP to a read-only page: the guest's fault, at that address */
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_sigaction = on_fault;
    sa.sa_flags = SA_SIGINFO;
    sigaction(SIGSEGV, &sa, NULL); sigaction(SIGBUS, &sa, NULL);
    if (!sigsetjmp(jb, 1)) { __asm__ volatile("stp %0, %0, [%1]" :: "r"(1ull), "r"(&rom[4]) : "memory"); bad++; }
    int stp_fault = faults == 1 && fault_addr == (uintptr_t)&rom[4] && rom[4] == (0x5A5A000000000000ull | 4);
    /* PROT_NONE: LDP faults */
    mprotect(rom, (size_t)pg, PROT_NONE);
    if (!sigsetjmp(jb, 1)) { ldp(&rom[2], &a, &b); bad++; }
    int none_fault = faults == 2 && fault_addr == (uintptr_t)&rom[2];
    signal(SIGSEGV, SIG_DFL); signal(SIGBUS, SIG_DFL);
    munmap(rom, (size_t)pg);
    int ok = !bad && stp_fault && none_fault;
    printf("ro handler=%s masked=%s stp-fault=%s none-fault=%s %s\n", h_done && !h_bad ? "ok" : "bad", bad ? "bad" : "ok",
           stp_fault ? "ok" : "bad", none_fault ? "ok" : "bad", ok ? "PASS" : "FAIL");
    return !ok;
}

/* ---------------------------------------------------------------- cmp */
__attribute__((noinline)) static uint64x2_t gt(int64x2_t a, int64x2_t b) { return vcgtq_s64(a, b); }
__attribute__((noinline)) static uint64x2_t ge(int64x2_t a, int64x2_t b) { return vcgeq_s64(a, b); }
__attribute__((noinline)) static uint64x2_t hi(uint64x2_t a, uint64x2_t b) { return vcgtq_u64(a, b); }
__attribute__((noinline)) static uint64x2_t hs(uint64x2_t a, uint64x2_t b) { return vcgeq_u64(a, b); }
__attribute__((noinline)) static uint64x2_t ltz(int64x2_t a) { return vcltzq_s64(a); }
__attribute__((noinline)) static uint64x2_t gtz(int64x2_t a) { return vcgtzq_s64(a); }

static int cmp(void)
{
    static const int64_t e[] = {INT64_MIN, INT64_MIN + 1, -0x100000000ll, -0xFFFFFFFFll, -2, -1, 0, 1, 2,
                                0x7FFFFFFF, 0x80000000ll, 0xFFFFFFFFll, 0x100000000ll, INT64_MAX - 1, INT64_MAX};
    int n = (int)(sizeof e / sizeof *e), bad = 0;
    uint64_t sig = 0, x = 0x9E3779B97F4A7C15ull;
    for (int i = 0; i < n + 200; i++)
        for (int j = 0; j < n + 200; j++) {
            int64_t a0, b0, a1, b1;
            if (i < n) a0 = e[i]; else { x ^= x << 13; x ^= x >> 7; x ^= x << 17; a0 = (int64_t)x; }
            if (j < n) b0 = e[j]; else { x ^= x << 13; x ^= x >> 7; x ^= x << 17; b0 = (int64_t)x; }
            a1 = b0; b1 = a0;
            int64x2_t A = {a0, a1}, B = {b0, b1};
            uint64x2_t r = gt(A, B), s = ge(A, B), u = hi(vreinterpretq_u64_s64(A), vreinterpretq_u64_s64(B)),
                       w = hs(vreinterpretq_u64_s64(A), vreinterpretq_u64_s64(B)), l = ltz(A), g = gtz(A);
            if (r[0] != (a0 > b0 ? ~0ull : 0) || r[1] != (a1 > b1 ? ~0ull : 0)) bad++;
            if (s[0] != (a0 >= b0 ? ~0ull : 0) || s[1] != (a1 >= b1 ? ~0ull : 0)) bad++;
            if (u[0] != ((uint64_t)a0 > (uint64_t)b0 ? ~0ull : 0) || u[1] != ((uint64_t)a1 > (uint64_t)b1 ? ~0ull : 0)) bad++;
            if (w[0] != ((uint64_t)a0 >= (uint64_t)b0 ? ~0ull : 0) || w[1] != ((uint64_t)a1 >= (uint64_t)b1 ? ~0ull : 0)) bad++;
            if (l[0] != (a0 < 0 ? ~0ull : 0) || l[1] != (a1 < 0 ? ~0ull : 0)) bad++;
            if (g[0] != (a0 > 0 ? ~0ull : 0) || g[1] != (a1 > 0 ? ~0ull : 0)) bad++;
            sig = sig * 31 + (r[0] & 1) + 2 * (u[1] & 1) + 4 * (l[0] & 1);
        }
    printf("cmp .2d cases=%d signature=%#llx bad=%d %s\n", (n + 200) * (n + 200), (unsigned long long)sig, bad, bad ? "FAIL" : "PASS");
    return bad != 0;
}

int main(int argc, char **argv)
{
    long loads = argc > 1 ? atol(argv[1]) : 2000000;
    int f = 0;
    f += atom(0, loads);
    f += atom(1, loads);
    f += wb();
    f += ro();
    f += cmp();
    printf("pair16 %s\n", f ? "FAIL" : "PASS");
    return f != 0;
}
