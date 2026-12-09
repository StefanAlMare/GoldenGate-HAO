/*
 * GG-C2 CPU probe R2 (CORE2) — read-only.
 * 1) Dumps raw CPUID leaves straight from the hardware instruction
 *    (user-space CPUID is not affected by OpenCore's kernel-side CPUID emulation).
 * 2) Executes each instruction of interest in a forked child: OK / SIGILL / other,
 *    and times the OK ones (a trap-and-emulate path such as MouSSE is ~100-1000x slower).
 * 3) Semantic checks for LZCNT/TZCNT (they silently decode as BSR/BSF on CPUs without them).
 * Writes nothing to disk. Build: clang -arch x86_64 -march=core2 -O1.
 */
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <signal.h>
#include <unistd.h>
#include <sys/wait.h>
#include <mach/mach_time.h>
#include <mach/mach.h>

/* R2: children report SIGILL themselves; no Mach exception reaches ReportCrash, so no .ips is written. */
static void on_sig(int s) { _exit(100 + s); }

static void cpuid(uint32_t leaf, uint32_t sub, uint32_t r[4]) {
    __asm__ volatile("cpuid" : "=a"(r[0]), "=b"(r[1]), "=c"(r[2]), "=d"(r[3]) : "a"(leaf), "c"(sub));
}

#define N 20000
static __attribute__((aligned(16))) uint64_t m16[2];

#define PROBE(name, ...)                                                   \
    static void name(void) { for (int i = 0; i < N; i++) { __VA_ARGS__; } }

PROBE(p_sse3,   __asm__ volatile("haddps %%xmm0,%%xmm0" ::: "xmm0"))
PROBE(p_ssse3,  __asm__ volatile("pshufb %%xmm1,%%xmm0" ::: "xmm0","xmm1"))
PROBE(p_sse41,  __asm__ volatile("pminsd %%xmm1,%%xmm0; ptest %%xmm0,%%xmm0" ::: "xmm0","xmm1","cc"))
PROBE(p_sse42_crc32, { uint32_t a = (uint32_t)i; __asm__ volatile("crc32l %0,%0" : "+r"(a)); })
PROBE(p_sse42_pcmpgtq, __asm__ volatile("pcmpgtq %%xmm1,%%xmm0" ::: "xmm0","xmm1"))
PROBE(p_sse42_pcmpestri, __asm__ volatile("mov $4,%%eax; mov $4,%%edx; pcmpestri $0,%%xmm1,%%xmm0" ::: "eax","edx","ecx","xmm0","cc"))
PROBE(p_popcnt, { uint64_t a = (uint64_t)i; __asm__ volatile("popcnt %0,%0" : "+r"(a) :: "cc"); })
PROBE(p_cx16,   { __asm__ volatile("xor %%eax,%%eax; xor %%edx,%%edx; xor %%ebx,%%ebx; xor %%ecx,%%ecx; lock cmpxchg16b %0" : "+m"(m16) :: "rax","rbx","rcx","rdx","cc","memory"); })
PROBE(p_lahf,   __asm__ volatile("lahf; sahf" ::: "rax","cc"))
PROBE(p_movbe,  { uint32_t a = 1, b; __asm__ volatile("movbe %1,%0" : "=r"(b) : "m"(a)); })
PROBE(p_xgetbv, __asm__ volatile("xor %%ecx,%%ecx; xgetbv" ::: "eax","ecx","edx"))
PROBE(p_avx,    __asm__ volatile("vxorps %%ymm0,%%ymm0,%%ymm0" ::: "xmm0"))
PROBE(p_avx2,   __asm__ volatile("vpaddd %%ymm0,%%ymm0,%%ymm0" ::: "xmm0"))
PROBE(p_fma,    __asm__ volatile("vfmadd231ps %%xmm0,%%xmm0,%%xmm0" ::: "xmm0"))
PROBE(p_f16c,   __asm__ volatile("vcvtph2ps %%xmm0,%%xmm0" ::: "xmm0"))
PROBE(p_bmi1,   { uint64_t a = 3, b = 5, c; __asm__ volatile("andn %2,%1,%0" : "=r"(c) : "r"(a), "r"(b) : "cc"); })
PROBE(p_bmi2,   { uint64_t a = 3, b = 5, c; __asm__ volatile("pdep %2,%1,%0" : "=r"(c) : "r"(a), "r"(b)); })
PROBE(p_aes,    __asm__ volatile("aesenc %%xmm1,%%xmm0" ::: "xmm0","xmm1"))
PROBE(p_pclmul, __asm__ volatile("pclmulqdq $0,%%xmm1,%%xmm0" ::: "xmm0","xmm1"))
PROBE(p_rdtscp, __asm__ volatile("rdtscp" ::: "eax","ecx","edx"))
PROBE(p_rdrand, { uint64_t a; __asm__ volatile("rdrand %0" : "=r"(a) :: "cc"); })
PROBE(p_mfence, __asm__ volatile("mfence; lfence; sfence" ::: "memory"))
PROBE(p_pause,  __asm__ volatile("pause"))
PROBE(p_ud2,    __asm__ volatile("ud2"))

struct probe { const char *name; void (*fn)(void); };
static const struct probe probes[] = {
    {"SSE3.haddps", p_sse3}, {"SSSE3.pshufb", p_ssse3}, {"SSE4.1.pminsd+ptest", p_sse41},
    {"SSE4.2.crc32", p_sse42_crc32}, {"SSE4.2.pcmpgtq", p_sse42_pcmpgtq},
    {"SSE4.2.pcmpestri", p_sse42_pcmpestri}, {"POPCNT", p_popcnt},
    {"CMPXCHG16B", p_cx16}, {"LAHF/SAHF64", p_lahf}, {"MOVBE", p_movbe},
    {"XGETBV", p_xgetbv}, {"AVX.ymm", p_avx}, {"AVX2", p_avx2}, {"FMA3", p_fma},
    {"F16C", p_f16c}, {"BMI1.andn", p_bmi1}, {"BMI2.pdep", p_bmi2}, {"AES-NI", p_aes},
    {"PCLMULQDQ", p_pclmul}, {"RDTSCP", p_rdtscp}, {"RDRAND", p_rdrand},
    {"MFENCE/LFENCE/SFENCE", p_mfence}, {"PAUSE", p_pause}, {"UD2 (control negativ)", p_ud2},
};

static double ns_per(uint64_t t0, uint64_t t1) {
    mach_timebase_info_data_t tb; mach_timebase_info(&tb);
    return (double)(t1 - t0) * tb.numer / tb.denom / N;
}

static void run_probe(const struct probe *p) {
    int fds[2]; if (pipe(fds) != 0) { printf("PROBE %-22s ERROR pipe\n", p->name); return; }
    pid_t pid = fork();
    if (pid == 0) {
        close(fds[0]); alarm(5);
        task_set_exception_ports(mach_task_self(), EXC_MASK_BAD_INSTRUCTION | EXC_MASK_BAD_ACCESS | EXC_MASK_ARITHMETIC,
                                 MACH_PORT_NULL, EXCEPTION_DEFAULT, THREAD_STATE_NONE);
        signal(SIGILL, on_sig); signal(SIGSEGV, on_sig); signal(SIGBUS, on_sig); signal(SIGFPE, on_sig); signal(SIGALRM, on_sig);
        p->fn(); /* warm */
        uint64_t t0 = mach_absolute_time(); p->fn(); uint64_t t1 = mach_absolute_time();
        double ns = ns_per(t0, t1);
        (void)write(fds[1], &ns, sizeof ns); _exit(0);
    }
    close(fds[1]);
    int st = 0; double ns = -1; ssize_t got = read(fds[0], &ns, sizeof ns); close(fds[0]);
    waitpid(pid, &st, 0);
    if (WIFEXITED(st) && WEXITSTATUS(st) == 0 && got == (ssize_t)sizeof ns)
        printf("PROBE %-22s OK      %10.2f ns/op%s\n", p->name, ns, (ns > 200.0 && strcmp(p->name, "RDRAND")) ? "  <-- SLOW: possible trap-and-emulate" : "");
    else if (WIFSIGNALED(st))
        printf("PROBE %-22s %s\n", p->name, WTERMSIG(st) == SIGILL ? "SIGILL" : WTERMSIG(st) == SIGALRM ? "TIMEOUT" : strsignal(WTERMSIG(st)));
    else if (WIFEXITED(st) && WEXITSTATUS(st) > 100)
        printf("PROBE %-22s %s\n", p->name, WEXITSTATUS(st) - 100 == SIGILL ? "SIGILL" : WEXITSTATUS(st) - 100 == SIGALRM ? "TIMEOUT" : strsignal(WEXITSTATUS(st) - 100));
    else
        printf("PROBE %-22s EXIT %d\n", p->name, WEXITSTATUS(st));
    fflush(stdout);
}

int main(void) {
    uint32_t r[4], max, maxe;
    cpuid(0, 0, r); max = r[0];
    char vendor[13]; memcpy(vendor, &r[1], 4); memcpy(vendor + 4, &r[3], 4); memcpy(vendor + 8, &r[2], 4); vendor[12] = 0;
    cpuid(0x80000000, 0, r); maxe = r[0];
    char brand[49] = {0};
    if (maxe >= 0x80000004) for (int i = 0; i < 3; i++) { cpuid(0x80000002 + i, 0, r); memcpy(brand + 16 * i, r, 16); }
    printf("GG-C2-CPUPROBE R2\nVENDOR %s\nBRAND %s\nMAXLEAF 0x%x MAXEXT 0x%x\n", vendor, brand, max, maxe);

    static const uint32_t leaves[] = {0, 1, 2, 5, 6, 7, 0xa, 0xd};
    for (unsigned i = 0; i < sizeof leaves / sizeof *leaves; i++) {
        if (leaves[i] > max) continue;
        cpuid(leaves[i], 0, r);
        printf("CPUID %08x.0 eax=%08x ebx=%08x ecx=%08x edx=%08x\n", leaves[i], r[0], r[1], r[2], r[3]);
    }
    if (max >= 4) for (uint32_t s = 0; s < 8; s++) {
        cpuid(4, s, r); if ((r[0] & 0x1f) == 0) break;
        printf("CPUID 00000004.%u eax=%08x ebx=%08x ecx=%08x edx=%08x\n", s, r[0], r[1], r[2], r[3]);
    }
    for (uint32_t l = 0x80000000; l <= maxe && l <= 0x80000008; l++) {
        cpuid(l, 0, r);
        printf("CPUID %08x.0 eax=%08x ebx=%08x ecx=%08x edx=%08x\n", l, r[0], r[1], r[2], r[3]);
    }

    cpuid(1, 0, r);
    uint32_t a = r[0], c = r[2], d = r[3];
    uint32_t fam = (a >> 8) & 0xf, mod = (a >> 4) & 0xf, step = a & 0xf;
    if (fam == 0xf) fam += (a >> 20) & 0xff;
    if (fam == 6 || fam == 0xf) mod |= ((a >> 16) & 0xf) << 4;
    printf("DECODE family=0x%x model=0x%x stepping=0x%x\n", fam, mod, step);
    uint32_t c7b = 0, c7c = 0; if (max >= 7) { cpuid(7, 0, r); c7b = r[1]; c7c = r[2]; }
    uint32_t e1c = 0, e1d = 0; if (maxe >= 0x80000001) { cpuid(0x80000001, 0, r); e1c = r[2]; e1d = r[3]; }
#define F(nm, reg, bit) printf("CPUIDBIT %-12s %d\n", nm, (int)(((reg) >> (bit)) & 1))
    F("SSE", d, 25); F("SSE2", d, 26); F("SSE3", c, 0); F("PCLMULQDQ", c, 1); F("MONITOR", c, 3);
    F("SSSE3", c, 9); F("FMA", c, 12); F("CX16", c, 13); F("SSE4.1", c, 19); F("SSE4.2", c, 20);
    F("MOVBE", c, 22); F("POPCNT", c, 23); F("TSC-DEADLINE", c, 24); F("AES", c, 25);
    F("XSAVE", c, 26); F("OSXSAVE", c, 27); F("AVX", c, 28); F("F16C", c, 29); F("RDRAND", c, 30);
    F("HYPERVISOR", c, 31); F("TSC", d, 4); F("CX8", d, 8); F("CMOV", d, 15);
    F("BMI1", c7b, 3); F("AVX2", c7b, 5); F("BMI2", c7b, 8); F("ERMS", c7b, 9);
    F("LAHF-LM", e1c, 0); F("ABM/LZCNT", e1c, 5); F("SYSCALL", e1d, 11); F("NX", e1d, 20);
    F("RDTSCP", e1d, 27); F("LM", e1d, 29); (void)c7c;
    if (maxe >= 0x80000007) { cpuid(0x80000007, 0, r); F("INVARIANT-TSC", r[3], 8); }

    for (unsigned i = 0; i < sizeof probes / sizeof *probes; i++) run_probe(&probes[i]);

    /* LZCNT/TZCNT silently execute as BSR/BSF on CPUs without ABM/BMI1. */
    uint32_t one = 1, lz = 0, tz = 0, eight = 8;
    __asm__ volatile("lzcnt %1,%0" : "=r"(lz) : "r"(one) : "cc");
    __asm__ volatile("tzcnt %1,%0" : "=r"(tz) : "r"(eight) : "cc");
    printf("SEMANTIC LZCNT(1)=%u (%s)\n", lz, lz == 31 ? "real LZCNT" : lz == 0 ? "decoded as BSR: LZCNT absent" : "unexpected");
    printf("SEMANTIC TZCNT(8)=%u (both TZCNT and BSF give 3; not distinguishable this way)\n", tz);

    /* Multi-thread sanity for CMPXCHG16B is done in C2-01 tests, not here. */
    printf("END\n");
    return 0;
}
