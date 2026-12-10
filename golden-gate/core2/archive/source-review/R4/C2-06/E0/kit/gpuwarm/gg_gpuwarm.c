// gg_gpuwarm · CORE2 · ține procesul GPU al WebKit „în depanare” (P_TRACED) cât timp își compilează shaderele, ca Safari să nu-l omoare
// (WebKit AuxiliaryProcessProxy::mayBecomeUnresponsive: un proces depanat e exceptat). Semnalele se transmit neschimbate; la final PT_DETACH.
// Uz: gg_gpuwarm <pid> <secunde_max>. Iese la detașare (timp scurs sau SIGINT/SIGTERM) ori când procesul moare.
#include <sys/types.h>
#include <sys/ptrace.h>
#include <sys/wait.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <unistd.h>
#include <time.h>
static volatile sig_atomic_t stop_req;
static void on_sig(int s) { (void)s; stop_req = 1; }
int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "uz: %s <pid> <secunde>\n", argv[0]); return 2; }
    pid_t p = (pid_t)atoi(argv[1]); int max = atoi(argv[2]); time_t t0 = time(NULL);
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_handler = on_sig;
    sigaction(SIGINT, &sa, NULL); sigaction(SIGTERM, &sa, NULL); sigaction(SIGALRM, &sa, NULL);
    if (ptrace(PT_ATTACH, p, 0, 0) != 0) { printf("GG_GPUWARM attach %d: %s\n", p, strerror(errno)); return 1; }
    printf("GG_GPUWARM atașat la %d\n", p); fflush(stdout);
    int st, first = 1;
    for (;;) {
        alarm(5);
        pid_t r = waitpid(p, &st, 0);
        alarm(0);
        if (r == p && (WIFEXITED(st) || WIFSIGNALED(st))) { printf("GG_GPUWARM procesul %d s-a terminat după %lds\n", p, (long)(time(NULL)-t0)); return 0; }
        int fwd = 0;
        if (r == p && WIFSTOPPED(st)) { fwd = WSTOPSIG(st); if (first && fwd == SIGSTOP) fwd = 0; first = 0; }
        int timeup = (time(NULL) - t0) >= max;
        if (r == p && WIFSTOPPED(st)) {
            if (stop_req || timeup) { ptrace(PT_DETACH, p, (caddr_t)1, fwd); printf("GG_GPUWARM detașat de %d după %lds\n", p, (long)(time(NULL)-t0)); return 0; }
            ptrace(PT_CONTINUE, p, (caddr_t)1, fwd);
        } else if (stop_req || timeup) {
            // procesul rulează: îl opresc ca să-l pot detașa curat
            kill(p, SIGSTOP); stop_req = 1; first = 1;
        }
    }
}
