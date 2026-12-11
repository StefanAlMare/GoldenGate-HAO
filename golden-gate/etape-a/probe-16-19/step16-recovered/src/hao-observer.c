/* Golden Gate pre-login observer. Reads process identity and delegates observation
 * to Apple's sample and ioreg. Does not signal or modify observed processes. */
#include <libproc.h>
#include <sys/proc_info.h>
#include <sys/stat.h>
#include <sys/sysctl.h>
#include <sys/wait.h>
#include <spawn.h>
#include <ctype.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <signal.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

extern char **environ;
#define BASE "/private/var/log/hao-bootdiag16"
#define BIN "/Library/Application Support/HAO-BootDiag16/bin/"
#define N_TARGETS 6
#define N_JOBS (N_TARGETS + 3)

static const char *const target_names[N_TARGETS] = {
    "SetupAssistantSpringboard", "loginwindow", "WindowServer", "Setup Assistant",
    "mbsystemadministration", "opendirectoryd"
};
static const char *const file_names[N_TARGETS] = {
    "SetupAssistantSpringboard", "loginwindow", "WindowServer", "SetupAssistant",
    "mbsystemadministration", "opendirectoryd"
};
static const char *const gpu_classes[] = {"IOFramebuffer", "IOAccelerator", "AppleMuxControl"};
static FILE *journal;
static char session[PATH_MAX];
static bool testing;
static pid_t test_children[2];
static const char *sample_tool = BIN "sample";

static void format(char *dst, size_t capacity, const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    int length = vsnprintf(dst, capacity, fmt, ap);
    va_end(ap);
    if (length < 0 || (size_t)length >= capacity) {
        fputs("Observer path too long\n", stderr);
        exit(73);
    }
}

static double monotime(void) {
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    return (double)now.tv_sec + (double)now.tv_nsec / 1e9;
}

static void event(const char *fmt, ...) {
    struct timespec now;
    clock_gettime(CLOCK_REALTIME, &now);
    fprintf(journal, "%lld.%03ld ", (long long)now.tv_sec, now.tv_nsec / 1000000);
    va_list ap;
    va_start(ap, fmt);
    vfprintf(journal, fmt, ap);
    va_end(ap);
    fputc('\n', journal);
    fflush(journal);
}

static void mark(const char *name, const char *message) {
    char path[PATH_MAX];
    format(path, sizeof path, "%s/%s", session, name);
    int fd = open(path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW, 0600);
    if (fd < 0 || dprintf(fd, "%s\n", message) < 0) {
        perror(path);
        exit(73);
    }
    (void)fsync(fd);
    close(fd);
}

static void kernel_string(const char *key, char *dst, size_t capacity) {
    size_t size = capacity;
    if (sysctlbyname(key, dst, &size, NULL, 0) != 0 || size < 2) {
        strlcpy(dst, "unknown", capacity);
    }
    dst[capacity - 1] = 0;
}

static void start_session(const char *base) {
    struct stat st;
    if (lstat(base, &st) != 0 || !S_ISDIR(st.st_mode) ||
        (!testing && (st.st_uid != 0 || (st.st_mode & 077) != 0))) {
        fprintf(stderr, "Observer log directory missing or insecure: %s\n", base);
        exit(73);
    }
    char uuid[64] = "self-test";
    if (!testing) {
        kernel_string("kern.bootsessionuuid", uuid, sizeof uuid);
        for (const char *s = uuid; *s; ++s) {
            if (!isxdigit((unsigned char)*s) && *s != '-') {
                strcpy(uuid, "unknown");
                break;
            }
        }
    }
    format(session, sizeof session, "%s/native-%s-XXXXXX", base, uuid);
    if (!mkdtemp(session)) { perror("mkdtemp"); exit(73); }
    mark("STARTED.txt", "Native observer entered main and created this boot session.");
    char path[PATH_MAX], build[64] = "self-test";
    format(path, sizeof path, "%s/events.log", session);
    int fd = open(path, O_CREAT | O_EXCL | O_WRONLY | O_CLOEXEC, 0600);
    if (fd < 0 || !(journal = fdopen(fd, "w"))) { perror(path); exit(73); }
    if (!testing) kernel_string("kern.osversion", build, sizeof build);
    event("started build=%s observer-pid=%d", build, getpid());
}

static int target_index(const char *path) {
    const char *name = strrchr(path, '/');
    name = name ? name + 1 : path;
    for (int i = 0; i < N_TARGETS; ++i)
        if (!strcmp(name, target_names[i])) return i;
    return -1;
}

/* Hao can appear as the executable while the guest binary is in argv. Examine
 * only recognized Hao runtimes, never environment strings or unrelated argv. */
static int exact_guest(const char *path) {
    static const char *const paths[N_TARGETS] = {
        "/System/Library/CoreServices/Setup Assistant.app/Contents/SharedSupport/SetupAssistantSpringboard",
        "/System/Library/CoreServices/loginwindow.app/Contents/MacOS/loginwindow",
        "/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer",
        "/System/Library/CoreServices/Setup Assistant.app/Contents/MacOS/Setup Assistant",
        "/System/Library/CoreServices/Setup Assistant.app/Contents/Resources/mbsystemadministration",
        "/usr/libexec/opendirectoryd"
    };
    for (int i = 0; i < N_TARGETS; ++i) if (!strcmp(paths[i], path)) return i;
    return !strcmp("/System/Library/PrivateFrameworks/SkyLight.framework/Resources/WindowServer", path)
        ? 2 : -1;
}

static int translated_target(pid_t pid) {
    static char buffer[1 << 20];
    int mib[] = {CTL_KERN, KERN_PROCARGS2, pid}, argc = 0;
    size_t size = sizeof buffer;
    if (sysctl(mib, 3, buffer, &size, NULL, 0) || size < sizeof argc) return -1;
    memcpy(&argc, buffer, sizeof argc);
    char *end = buffer + size, *p = memchr(buffer + sizeof argc, 0, size - sizeof argc);
    if (!p || argc < 1) return -1;
    while (p < end && !*p) ++p;
    /* In the long-lived HAO stage 2, argv[0] is exactly the guest program.
     * Do not confuse a filename in later arguments with a running guest. */
    if (p >= end || !memchr(p, 0, (size_t)(end - p))) return -1;
    return exact_guest(p);
}

static void lookup(pid_t found[N_TARGETS]) {
    memset(found, 0, sizeof(pid_t) * N_TARGETS);
    if (testing) {
        found[0] = test_children[0];
        found[1] = test_children[1];
        return;
    }
    int count = proc_listallpids(NULL, 0);
    if (count < 1 || count > 1000000) {
        event("proc-list unavailable count=%d errno=%d", count, errno);
        return;
    }
    size_t capacity = (size_t)count + 128;
    pid_t *pids = calloc(capacity, sizeof *pids);
    if (!pids) return;
    int total = proc_listallpids(pids, (int)(capacity * sizeof *pids));
    if (total < 0) event("proc-list failed errno=%d", errno);
    for (int n = 0; n < total && (size_t)n < capacity; ++n) {
        pid_t pid = pids[n];
        if (pid <= 1) continue;
        char path[PROC_PIDPATHINFO_MAXSIZE] = {0};
        if (proc_pidpath(pid, path, sizeof path) <= 0 &&
            proc_name(pid, path, sizeof path) <= 0) continue;
        int index = target_index(path);
        const char *base = strrchr(path, '/');
        base = base ? base + 1 : path;
        if (index < 0 && (!strcmp(base, "hao") || !strcmp(base, "hao-runtime")))
            index = translated_target(pid);
        if (index >= 0 && pid > found[index]) found[index] = pid;
    }
    free(pids);
}

struct Job {
    const char *name;
    pid_t observer_child, target_pid;
    bool stack, timed_out;
    char result[PATH_MAX];
};

static bool launch_job(struct Job *job, const char *tool, char *const argv[], const char *out) {
    posix_spawn_file_actions_t io;
    int err = posix_spawn_file_actions_init(&io);
    if (!err) {
        err = posix_spawn_file_actions_addopen(&io, STDOUT_FILENO, out, O_WRONLY | O_CREAT | O_EXCL, 0600);
        if (!err) err = posix_spawn_file_actions_adddup2(&io, STDOUT_FILENO, STDERR_FILENO);
        if (!err) err = posix_spawn_file_actions_addopen(&io, STDIN_FILENO, "/dev/null", O_RDONLY, 0);
        if (!err) err = posix_spawn(&job->observer_child, tool, &io, NULL, argv, environ);
        posix_spawn_file_actions_destroy(&io);
    }
    if (err) {
        job->observer_child = 0;
        event("spawn-failed %s pid=%d tool=%s error=%s", job->name, job->target_pid, tool, strerror(err));
        return false;
    }
    event("spawned %s pid=%d observer-child=%d tool=%s", job->name, job->target_pid, job->observer_child, tool);
    return true;
}

static int complete_jobs(struct Job jobs[N_JOBS]) {
    double start = monotime();
    int successes = 0;
    for (;;) {
        int pending = 0;
        for (int i = 0; i < N_JOBS; ++i) {
            struct Job *job = &jobs[i];
            if (job->observer_child <= 0) continue;
            int status = 0;
            pid_t result = waitpid(job->observer_child, &status, WNOHANG);
            if (result == 0) {
                ++pending;
                if (!job->timed_out && monotime() - start > 45) {
                    /* Only our unreaped subprocess, never the observed target. */
                    kill(job->observer_child, SIGKILL);
                    job->timed_out = true;
                    event("observer-timeout %s pid=%d", job->name, job->target_pid);
                }
                continue;
            }
            if (result < 0 && errno == EINTR) { ++pending; continue; }
            int rc = result < 0 ? -1 : WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
            struct stat st;
            bool output = !stat(job->result, &st) && S_ISREG(st.st_mode) && st.st_size > 0;
            if (job->stack && rc == 0 && output && !job->timed_out) {
                ++successes;
                event("sample-ok %s pid=%d bytes=%lld", job->name, job->target_pid, (long long)st.st_size);
            } else {
                event("%s %s pid=%d rc=%d output=%s", job->stack ? "sample-failed" : "ioreg-end",
                      job->name, job->target_pid, rc, output ? "present" : "empty");
            }
            job->observer_child = 0;
        }
        if (!pending) return successes;
        usleep(100000);
    }
}

static int take_round(int number) {
    char dir[PATH_MAX];
    format(dir, sizeof dir, "%s/round-%d", session, number);
    if (mkdir(dir, 0700) != 0) { event("round-create-failed error=%s", strerror(errno)); return 0; }
    event("round %d started", number);
    pid_t pids[N_TARGETS];
    lookup(pids);
    struct Job jobs[N_JOBS] = {0};
    for (int i = 0; i < N_TARGETS; ++i) {
        pid_t pid = pids[i];
        if (!pid) { event("absent %s", target_names[i]); continue; }
        struct Job *job = &jobs[i];
        job->name = file_names[i];
        job->stack = true;
        job->target_pid = pid;
        if (!testing) {
            struct proc_bsdinfo state = {0};
            struct proc_taskinfo task = {0};
            int bs = proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &state, sizeof state);
            int ts = proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &task, sizeof task);
            event("target %s pid=%d ppid=%d status=%d threads=%d", job->name, pid,
                  bs == sizeof state ? (int)state.pbi_ppid : -1, bs == sizeof state ? (int)state.pbi_status : -1,
                  ts == sizeof task ? task.pti_threadnum : -1);
        }
        char id[32], log[PATH_MAX];
        format(id, sizeof id, "%d", pid);
        format(job->result, sizeof job->result, "%s/%s-%d-sample.txt", dir, job->name, pid);
        format(log, sizeof log, "%s/%s-%d-tool.log", dir, job->name, pid);
        char *args[] = {(char *)sample_tool, id, testing ? "1" : "3", "10", "-file", job->result, NULL};
        launch_job(job, sample_tool, args, log);
    }
    if (!testing) {
        const char *ioreg = access(BIN "ioreg", X_OK) == 0 ? BIN "ioreg" : "/usr/sbin/ioreg";
        for (size_t i = 0; i < sizeof gpu_classes / sizeof gpu_classes[0]; ++i) {
            struct Job *job = &jobs[N_TARGETS + i];
            job->name = gpu_classes[i];
            format(job->result, sizeof job->result, "%s/%s.txt", dir, job->name);
            char *args[] = {(char *)ioreg, "-r", "-c", (char *)gpu_classes[i], "-l", "-w", "0", NULL};
            launch_job(job, ioreg, args, job->result);
        }
    }
    int successes = complete_jobs(jobs);
    event("round %d finished valid-samples=%d", number, successes);
    return successes;
}

static void wait_until(double deadline) {
    while (monotime() < deadline) usleep(200000);
}

static void reap_test_children(void) {
    for (size_t i = 0; i < sizeof test_children / sizeof test_children[0]; ++i)
        if (test_children[i] > 0) {
            kill(test_children[i], SIGTERM);
            while (waitpid(test_children[i], NULL, 0) < 0 && errno == EINTR) {}
        }
}

int main(int argc, char **argv) {
    const char *base = BASE;
    if ((argc == 3 || argc == 4) && !strcmp(argv[1], "--self-test") &&
        geteuid() != 0 && getuid() == geteuid()) {
        testing = true;
        base = argv[2];
        sample_tool = argc == 4 ? argv[3] : "/usr/bin/sample";
    } else if (argc != 1 || geteuid() != 0) {
        fprintf(stderr, "Use without arguments as a system daemon, or --self-test DIR [sample-tool] as an ordinary user.\n");
        return 64;
    }
    umask(077);
    start_session(base);
    if (testing) {
        atexit(reap_test_children);
        for (size_t i = 0; i < sizeof test_children / sizeof test_children[0]; ++i) {
            pid_t pid = fork();
            if (pid < 0) { perror("test fork"); return 71; }
            if (!pid) { for (;;) pause(); }
            test_children[i] = pid;
        }
    }
    pid_t found[N_TARGETS];
    const double search_deadline = monotime() + (testing ? 1 : 120);
    do {
        lookup(found);
        if (found[1]) break;
        if (monotime() < search_deadline) sleep(testing ? 1 : 3);
    } while (monotime() < search_deadline);
    event("loginwindow-watch pid=%d %s", found[1], found[1] ? "observed" : "deadline-reached");
    const double anchor = monotime();
    wait_until(anchor + (testing ? 0 : 60));
    int total = take_round(1);
    wait_until(anchor + (testing ? 2 : 180));
    total += take_round(2);
    char note[128];
    format(note, sizeof note, "Two rounds attempted. Valid stack samples: %d", total);
    mark("DONE.txt", note);
    event("done valid-samples=%d", total);
    fclose(journal);
    return total ? 0 : 2;
}
