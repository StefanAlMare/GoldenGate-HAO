/* GG-C2U (CORE2) gg_timeout: the subset of timeout(1) the hao test suite uses, for a macOS host
 * that has no /usr/bin/timeout (macOS 26). Usage: timeout [-s SIG] [-k DUR] [--foreground]
 * [--preserve-status] [-v] DUR CMD [ARG...]. DUR: a number with an optional s/m/h/d suffix.
 * The command runs in its own process group (unless --foreground); on expiry SIG (default TERM)
 * goes to that group, and KILL after -k DUR if it still runs. Exit status: the command's, or 124
 * when it timed out (without --preserve-status), 125 on a usage error, 126/127 when CMD cannot run. */
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <unistd.h>

static volatile sig_atomic_t expired;
static void on_alarm(int s) { (void)s; expired = 1; }

static double dur(const char *s) {
    char *e; double v = strtod(s, &e);
    if (e == s || v < 0) return -1;
    if (*e == 0 || !strcmp(e, "s")) return v;
    if (!strcmp(e, "m")) return v * 60;
    if (!strcmp(e, "h")) return v * 3600;
    if (!strcmp(e, "d")) return v * 86400;
    return -1;
}
static int sig(const char *s) {
    static const struct { const char *n; int v; } t[] = {
        {"HUP", SIGHUP}, {"INT", SIGINT}, {"QUIT", SIGQUIT}, {"KILL", SIGKILL}, {"USR1", SIGUSR1},
        {"USR2", SIGUSR2}, {"ALRM", SIGALRM}, {"TERM", SIGTERM}, {"ABRT", SIGABRT}};
    if (!strncasecmp(s, "SIG", 3)) s += 3;
    char *e; long v = strtol(s, &e, 10);
    if (*s && !*e) return (v > 0 && v < NSIG) ? (int)v : -1;
    for (size_t i = 0; i < sizeof t / sizeof *t; i++) if (!strcasecmp(s, t[i].n)) return t[i].v;
    return -1;
}
static void arm(double s) {
    struct itimerval it = {{0, 0}, {(time_t)s, (suseconds_t)((s - (time_t)s) * 1e6)}};
    if (s > 0 && !it.it_value.tv_sec && !it.it_value.tv_usec) it.it_value.tv_usec = 1;
    setitimer(ITIMER_REAL, &it, NULL);
}
int main(int argc, char **argv) {
    int s = SIGTERM, fg = 0, keep = 0, i = 1; double k = 0;
    for (; i < argc && argv[i][0] == '-' && argv[i][1]; i++) {
        const char *a = argv[i];
        if (!strcmp(a, "--")) { i++; break; }
        if (!strcmp(a, "--foreground")) fg = 1;
        else if (!strcmp(a, "--preserve-status")) keep = 1;
        else if (!strcmp(a, "-v") || !strcmp(a, "--verbose")) ;
        else if (!strcmp(a, "-s") && i + 1 < argc) s = sig(argv[++i]);
        else if (!strncmp(a, "-s", 2)) s = sig(a + 2);
        else if (!strncmp(a, "--signal=", 9)) s = sig(a + 9);
        else if (!strcmp(a, "-k") && i + 1 < argc) k = dur(argv[++i]);
        else if (!strncmp(a, "-k", 2)) k = dur(a + 2);
        else if (!strncmp(a, "--kill-after=", 13)) k = dur(a + 13);
        else break;   /* a negative number is not a duration: let dur() refuse it below */
        if (s < 0 || k < 0) { fprintf(stderr, "timeout: invalid option %s\n", a); return 125; }
    }
    if (argc - i < 2) { fprintf(stderr, "usage: timeout [-s SIG] [-k DUR] DUR CMD [ARG...]\n"); return 125; }
    double d = dur(argv[i]);
    if (d < 0) { fprintf(stderr, "timeout: invalid duration %s\n", argv[i]); return 125; }
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_handler = on_alarm; sigaction(SIGALRM, &sa, NULL);
    pid_t c = fork();
    if (c < 0) { perror("timeout: fork"); return 125; }
    if (c == 0) {
        if (!fg) setpgid(0, 0);
        signal(SIGALRM, SIG_DFL);
        execvp(argv[i + 1], argv + i + 1);
        int e = errno; fprintf(stderr, "timeout: %s: %s\n", argv[i + 1], strerror(e));
        _exit(e == ENOENT ? 127 : 126);
    }
    if (!fg) setpgid(c, c);
    if (d > 0) arm(d);
    int st = 0, timed = 0, killed = 0;
    for (;;) {
        pid_t r = waitpid(c, &st, 0);
        if (r == c) break;
        if (r < 0 && errno != EINTR) { perror("timeout: waitpid"); return 125; }
        if (expired) {
            expired = 0;
            if (!timed) { timed = 1; fg ? kill(c, s) : kill(-c, s); if (s != SIGKILL && k > 0) arm(k); }
            else if (!killed) { killed = 1; fg ? kill(c, SIGKILL) : kill(-c, SIGKILL); }
        }
    }
    if (timed && !keep) return 124;
    if (WIFEXITED(st)) return WEXITSTATUS(st);
    if (WIFSIGNALED(st)) return 128 + WTERMSIG(st);
    return 125;
}
