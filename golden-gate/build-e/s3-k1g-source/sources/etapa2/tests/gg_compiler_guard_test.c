/* GG-METAL-COMPILER-GUARD r1 — self-test (S3 qualification, MacBook, native x86_64). Builds the SAME gate code
 * (adapter-s3/compiler_guard.h) into a test program and drives gg_cg_call() directly with test originals:
 *   pass      guard on, restore off: the original runs once with the caller's exact arguments; no reply from the gate
 *   legacy    restore on: a 0xEDA type-1 request reaches the original as a copy with 0x34 = 0 (caller's bytes untouched);
 *             any other request passes unchanged (libMTLRestore buildLegacyAIR, reproduced)
 *   contain   the original switches to its own stack (as MTLCompiler split_stack_call) and faults on a non-canonical
 *             address (the GPF of GG-ISS-052): one error reply, status 1, through the request's block; a second request
 *             started after the fault is not run and not answered; the process ends with status 0 about 1 s later
 *   chain     a fault outside the gate goes to the handler installed before the guard (handled there, process lives)
 *   unarmed   a fault outside the gate with no previous handler ends the process by the signal, as without the guard
 *   missing   no original: error reply ORIG_MISSING
 *   quiet P   GG-METAL-ABI-DIAG-QUIET on the SHIPPED adapter P (dlopen by path): its gate, called outside the compiler service
 *             with no MTLCompiler loaded, logs ARMED + ORIG_MISSING; the lines reach stderr only with GG_DIAG_STDERR=1
 * Output lines: T <event>; the qualification script reads them. */
#define _DARWIN_C_SOURCE 1
#include <stdio.h>
#include "compiler_guard.h"

struct gg_t_block { void *isa; int flags, reserved; void (*invoke)(void *, int, const void *, size_t, const char *); void *descriptor; };
static volatile int gg_t_replies, gg_t_calls, gg_t_second;
static void gg_t_invoke(void *b, int status, const void *data, size_t size, const char *msg) {
    (void)b; gg_t_replies++;
    printf("T reply status=%d data=%p size=%zu msg=%s\n", status, data, size, msg ? msg : "(null)"); fflush(stdout);
}
static struct gg_t_block gg_t_blk = {0, 0, 0, gg_t_invoke, 0};
static void *gg_t_svc = (void *)0x5eed;
static const void *gg_t_seen_req; static int gg_t_seen_type, gg_t_seen_a2; static size_t gg_t_seen_size; static void *gg_t_seen_svc, *gg_t_seen_reply;
static unsigned char gg_t_seen_bytes[0x100];

static void gg_t_record(void *s, int a2, int type, const void *req, size_t size, void *reply) {
    gg_t_calls++; gg_t_seen_svc = s; gg_t_seen_a2 = a2; gg_t_seen_type = type; gg_t_seen_req = req; gg_t_seen_size = size; gg_t_seen_reply = reply;
    if (req && size <= sizeof gg_t_seen_bytes) memcpy(gg_t_seen_bytes, req, size);
}
static void gg_t_second_orig(void *s, int a2, int type, const void *req, size_t size, void *reply) {
    (void)s; (void)a2; (void)type; (void)req; (void)size; (void)reply; gg_t_second = 1;
    printf("T second-called\n"); fflush(stdout);
}
__attribute__((noinline)) static void gg_t_fault(void) {
    volatile uint64_t *p = (volatile uint64_t *)0x3000000000000000ULL;   /* non-canonical: GPF, like parseBitcodeFile+0x5a */
    *p = 1;
}
static void gg_t_on_stack(void *top, void (*f)(void)) {
    __asm__ volatile("movq %%rsp, %%rbx\n\tmovq %0, %%rsp\n\tcallq *%1\n\tmovq %%rbx, %%rsp\n\t"
                     : : "r"(top), "r"(f)
                     : "rbx", "rax", "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11", "memory", "cc",
                       "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7",
                       "xmm8", "xmm9", "xmm10", "xmm11", "xmm12", "xmm13", "xmm14", "xmm15");
}
static void gg_t_faulting_orig(void *s, int a2, int type, const void *req, size_t size, void *reply) {
    gg_t_record(s, a2, type, req, size, reply);
    static unsigned char stack[256 * 1024] __attribute__((aligned(16)));
    printf("T split-stack fault\n"); fflush(stdout);
    gg_t_on_stack(stack + sizeof stack, gg_t_fault);
    printf("T NOT-REACHED after fault\n"); fflush(stdout);
}
static void gg_t_setup(void) {
    gg_cg_key_ok = pthread_key_create(&gg_cg_key, 0) == 0;
    gg_cg_install_handlers();
    printf("T setup key=%d handlers=%d\n", gg_cg_key_ok, gg_cg_handlers); fflush(stdout);
}
static void *gg_t_contain_thread(void *arg) {
    static unsigned char req[0x100];
    (void)arg;
    memset(req, 0xA5, sizeof req);
    gg_cg_call(0, gg_t_faulting_orig, 1, 1, gg_t_svc, 7, 1, req, sizeof req, &gg_t_blk);
    printf("T gate-returned replies=%d poisoned=%d\n", gg_t_replies, gg_cg_poisoned); fflush(stdout);
    return 0;
}
static void *gg_t_second_thread(void *arg) {
    static unsigned char req[0x40];
    (void)arg;
    gg_cg_call(0, gg_t_second_orig, 1, 1, gg_t_svc, 7, 1, req, sizeof req, &gg_t_blk);
    printf("T NOT-REACHED second returned\n"); fflush(stdout);
    return 0;
}
static gg_cg_build_fn gg_t_real_fn;
static void *gg_t_real_call(void *arg) {
    (void)arg;
    printf("T real call service=0x3000000000000000\n"); fflush(stdout);
    gg_cg_call(0, gg_t_real_fn, 0, 1, (void *)0x3000000000000000ULL, 0, 1, 0, 0, &gg_t_blk);
    printf("T real gate-returned replies=%d poisoned=%d\n", gg_t_replies, gg_cg_poisoned); fflush(stdout);
    return 0;
}
static sigjmp_buf gg_t_prev_jb;
static void gg_t_prev_handler(int sig, siginfo_t *si, void *uc) {
    (void)si; (void)uc;
    printf("T previous-handler sig=%d\n", sig); fflush(stdout);
    siglongjmp(gg_t_prev_jb, 1);
}

int main(int argc, char **argv) {
    const char *arm = argc > 1 ? argv[1] : "";
    setvbuf(stdout, 0, _IOLBF, 0);
    if (!strcmp(arm, "pass")) {
        gg_t_setup();
        unsigned char req[0x100]; memset(req, 0x11, sizeof req);
        gg_cg_call(0, gg_t_record, 0, 1, gg_t_svc, 3, 1, req, sizeof req, &gg_t_blk);
        int same = gg_t_calls == 1 && gg_t_seen_svc == gg_t_svc && gg_t_seen_a2 == 3 && gg_t_seen_type == 1 &&
                   gg_t_seen_req == req && gg_t_seen_size == sizeof req && gg_t_seen_reply == &gg_t_blk;
        printf("T pass calls=%d same=%d replies=%d poisoned=%d\n", gg_t_calls, same, gg_t_replies, gg_cg_poisoned);
        return !(same && !gg_t_replies && !gg_cg_poisoned);
    }
    if (!strcmp(arm, "legacy")) {
        gg_t_setup();
        unsigned char req[0xe4]; memset(req, 0x22, sizeof req);
        uint32_t tag = 0xEDA, two = 2, seven = 7;
        memcpy(req + 0xe0, &tag, 4); memcpy(req + 0x30, &two, 4); memcpy(req + 0x34, &seven, 4);
        unsigned char keep[sizeof req]; memcpy(keep, req, sizeof req);
        gg_cg_call(0, gg_t_record, 1, 1, gg_t_svc, 3, 1, req, sizeof req, &gg_t_blk);
        uint32_t w34; memcpy(&w34, gg_t_seen_bytes + 0x34, 4);
        unsigned char expect[sizeof req]; memcpy(expect, keep, sizeof req); memset(expect + 0x34, 0, 4);
        int copy_ok = gg_t_calls == 1 && gg_t_seen_req != req && gg_t_seen_type == 1 && w34 == 0 &&
                      !memcmp(gg_t_seen_bytes, expect, sizeof req) && !memcmp(req, keep, sizeof req);
        gg_cg_call(0, gg_t_record, 1, 1, gg_t_svc, 3, 2, req, sizeof req, &gg_t_blk);
        int other_ok = gg_t_calls == 2 && gg_t_seen_req == req && gg_t_seen_type == 2;
        gg_cg_call(0, gg_t_record, 0, 1, gg_t_svc, 3, 1, req, sizeof req, &gg_t_blk);
        int norestore_ok = gg_t_calls == 3 && gg_t_seen_req == req && gg_t_seen_type == 1;
        printf("T legacy copy=%d other=%d norestore=%d replies=%d\n", copy_ok, other_ok, norestore_ok, gg_t_replies);
        return !(copy_ok && other_ok && norestore_ok && !gg_t_replies);
    }
    if (!strcmp(arm, "contain")) {
        gg_t_setup();
        pthread_t a, b;
        if (pthread_create(&a, 0, gg_t_contain_thread, 0)) return 2;
        pthread_join(a, 0);
        if (pthread_create(&b, 0, gg_t_second_thread, 0)) return 2;
        for (;;) pause();   /* the guard ends the process with status 0 */
    }
    if (!strcmp(arm, "chain")) {
        struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_sigaction = gg_t_prev_handler; sa.sa_flags = SA_SIGINFO; sigemptyset(&sa.sa_mask);
        sigaction(SIGSEGV, &sa, 0); sigaction(SIGBUS, &sa, 0);
        gg_t_setup();
        if (sigsetjmp(gg_t_prev_jb, 1) == 0) { gg_t_fault(); printf("T NOT-REACHED\n"); return 1; }
        printf("T chain survived poisoned=%d replies=%d\n", gg_cg_poisoned, gg_t_replies);
        return gg_cg_poisoned || gg_t_replies;
    }
    if (!strcmp(arm, "unarmed")) {
        gg_t_setup();
        printf("T unarmed fault now\n"); fflush(stdout);
        gg_t_fault();
        printf("T NOT-REACHED\n");
        return 0;
    }
    if (!strcmp(arm, "missing")) {
        gg_t_setup();
        gg_cg_call(1, 0, 1, 1, gg_t_svc, 3, 1, 0, 0, &gg_t_blk);
        printf("T missing replies=%d\n", gg_t_replies);
        return gg_t_replies != 1;
    }
    if (!strcmp(arm, "quiet") && argc > 2) {
        void *h = dlopen(argv[2], RTLD_NOW | RTLD_LOCAL);
        if (!h) { printf("T quiet dlopen failed: %s\n", dlerror()); return 3; }
        gg_cg_build_fn g = (gg_cg_build_fn)dlsym(h, "gg_mtlc_build_request_32023");
        Dl_info d; memset(&d, 0, sizeof d);
        if (g) (void)dladdr((const void *)g, &d);
        printf("T quiet gate=%s\n", d.dli_fname ? d.dli_fname : "(none)");
        if (!g) return 4;
        g(0, 0, 1, 0, 0, 0);
        printf("T quiet called\n");
        return 0;
    }
    /* real / realthread <MTLCompiler>: the gate around the REAL MTLCodeGenServiceBuildRequest of the installed cache
     * (no redirect needed: the original is passed directly), with a non-canonical service, on the main thread or on a
     * second thread (as the service runs requests). Shows what the contained path does after a fault inside Apple code. */
    if ((!strcmp(arm, "real") || !strcmp(arm, "realthread")) && argc > 2) {
        void *h = dlopen(argv[2], RTLD_NOW | RTLD_LOCAL);
        if (!h) { printf("T real dlopen failed: %s\n", dlerror()); return 3; }
        gg_t_real_fn = (gg_cg_build_fn)dlsym(h, "MTLCodeGenServiceBuildRequest");
        Dl_info d; memset(&d, 0, sizeof d);
        if (gg_t_real_fn) (void)dladdr((const void *)gg_t_real_fn, &d);
        printf("T real fn=%s+0x%lx\n", d.dli_fname ? d.dli_fname : "(none)",
               gg_t_real_fn ? (unsigned long)((uintptr_t)gg_t_real_fn - (uintptr_t)d.dli_fbase) : 0UL);
        if (!gg_t_real_fn) return 4;
        gg_t_setup();
        if (!strcmp(arm, "real")) { gg_t_real_call(0); for (;;) pause(); }
        pthread_t a;
        if (pthread_create(&a, 0, gg_t_real_call, 0)) return 2;
        for (;;) pause();   /* the guard ends the process with status 0 */
    }
    fprintf(stderr, "usage: %s pass|legacy|contain|chain|unarmed|missing|quiet <adapter>|real <MTLCompiler>|realthread <MTLCompiler>\n", argv[0]);
    return 64;
}
