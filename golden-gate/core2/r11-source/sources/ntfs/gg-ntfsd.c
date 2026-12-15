/* gg-ntfsd r5 · GoldenGate NTFS daemon (GG-ISS-040 / GG-ISS-037, GG-DATA-NTFS-DA-GUARD r1)
 * r5 (15.12.2026, CORE2, GG-C2-ISS-098): la oprire (SIGTERM de la launchd) demontează volumele montate prin ntfs-3g, ca
 *   ntfs-3g să închidă volumul curat (jurnalul NTFS, volumul marcat curat) și să iasă singur. Până acum ntfs-3g (detașat,
 *   proces al lui launchd) rămânea blocat în citirea canalului macFUSE până la SIGKILL-ul final al opririi: în rapoartele
 *   shutdown stall de pe P5Q (15.12 09:45 și 12:26) era printre procesele încă vii. Întâi demontare normală; dacă volumul e
 *   ocupat, demontare forțată, cum face oricum nucleul la oprire. Restul e r4 neschimbat (N3G = ntfs-3g din MacPorts).
 * r3 (08.12): garda DA devine sistemică pentru orice NTFS, inclusiv discurile conectate ulterior:
 *   - recunoaștere = tipul dat de DA (ggntfs/ntfs) SAU semnătura sectorului de boot, citită aliniat la blocul
 *     dispozitivului (r2 citea 512 B fix și rata discurile USB 4Kn → DA ajungea la FSKit/lifs);
 *   - și volumele NTFS pe disc întreg, fără tabelă de partiții (r2 le sărea);
 *   - partițiile Windows Recovery primesc și ele refuzul DA (r2 le lăsa pe drumul FSKit); doar nu se montează;
 *   - lucrează împreună cu /Library/Filesystems/ggntfs.fs, care revendică NTFS la sondare (fără FSKit) și cu
 *     autodiskmount=false, deci protecția nu mai depinde de momentul în care pornește acest daemon.
 * Montează automat, read-write, prin ntfs-3g (macFUSE) orice volum NTFS: la boot și la conectare (USB).
 * Gardă Disk Arbitration: refuză (dissent) montarea DA a volumelor NTFS, care pe R3 trece prin
 * FSKit/lifs și blochează coada DA; în locul ei montează ntfs-3g. Butonul Mount din Disk Utility
 * și Eject din Finder funcționează în continuare. Volumele hibernate/murdare: ntfs-3g refuză
 * scrierea singur (le montează read-only); se jurnalizează motivul. Nu atinge /etc/fstab.
 * Exclus: partițiile Windows Recovery (GPT DE94BBA4…, MBR 0x27).
 * Construire: clang -O2 -framework DiskArbitration -framework CoreFoundation -o gg-ntfsd gg-ntfsd.c  (cu ggntfs_core.h alături)
 * Moduri: gg-ntfsd (daemon) | gg-ntfsd --selftest
 */
#include <CoreFoundation/CoreFoundation.h>
#include <DiskArbitration/DiskArbitration.h>
#include <dispatch/dispatch.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <spawn.h>
#include <signal.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <dirent.h>
#include "ggntfs_core.h"

extern char **environ;
#define N3G "/opt/local/bin/ntfs-3g"
#define KEXT "io.macfuse.filesystems.macfuse.25"
#define LOGF "/private/var/log/goldengate-ntfsd.log"
#define MAXMP 64
#define BUNDLE "/Library/Filesystems/ggntfs.fs"
enum { NOT_NTFS = 0, NTFS_MOUNT = 1, NTFS_NOMOUNT = 2 };

static dispatch_queue_t workq;
static char created[MAXMP][MAXPATHLEN];
static int ncreated = 0;

static void logm(const char *fmt, ...) {
    FILE *f = fopen(LOGF, "a"); if (!f) f = stderr;
    time_t t = time(NULL); char ts[32]; strftime(ts, sizeof ts, "%F %T", localtime(&t));
    fprintf(f, "%s ", ts);
    va_list ap; va_start(ap, fmt); vfprintf(f, fmt, ap); va_end(ap);
    fputc('\n', f); if (f != stderr) fclose(f);
}

static int run(char *const argv[]) {
    pid_t pid; posix_spawn_file_actions_t fa; posix_spawn_file_actions_init(&fa);
    posix_spawn_file_actions_addopen(&fa, 1, LOGF, O_WRONLY | O_APPEND | O_CREAT, 0644);
    posix_spawn_file_actions_adddup2(&fa, 1, 2);
    int rc = posix_spawn(&pid, argv[0], &fa, NULL, argv, environ);
    posix_spawn_file_actions_destroy(&fa);
    if (rc) return -1;
    int st; if (waitpid(pid, &st, 0) < 0) return -1;
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}

/* semnătura „NTFS    ” la offset 3 în sectorul de boot, citire aliniată la blocul dispozitivului (512/4Kn) */
static int is_ntfs_dev(const char *bsd, char *label, size_t ln) {
    if (label && ln) label[0] = 0;
    int fd = ggn_open(bsd); if (fd < 0) return 0;
    ggn_geom g; int r = ggn_is_ntfs_fd(fd, &g);
    if (r && label) ggn_label_fd(fd, &g, label, ln);
    close(fd); return r;
}

static int mounted_at(const char *bsd, char *mp, size_t mpn, int *ro) {
    struct statfs *m; int n = getmntinfo(&m, MNT_NOWAIT); char dev[64];
    snprintf(dev, sizeof dev, "/dev/%s", bsd);
    for (int i = 0; i < n; i++) if (strcmp(m[i].f_mntfromname, dev) == 0) {
        if (mp) strlcpy(mp, m[i].f_mntonname, mpn);
        if (ro) *ro = (m[i].f_flags & MNT_RDONLY) != 0;
        return 1;
    }
    return 0;
}

static int is_mountpoint(const char *path) {
    struct statfs *m; int n = getmntinfo(&m, MNT_NOWAIT);
    for (int i = 0; i < n; i++) if (strcmp(m[i].f_mntonname, path) == 0) return 1;
    return 0;
}

static void sweep(void) { /* șterge punctele de montare create de noi, rămase goale după Eject */
    for (int i = 0; i < ncreated; i++) {
        if (!created[i][0] || is_mountpoint(created[i])) continue;
        if (rmdir(created[i]) == 0 || access(created[i], F_OK) != 0) {
            logm("curățat %s", created[i]); created[i][0] = 0;
        }
    }
}

/* r5: volumele montate de ntfs-3g = sisteme de fișiere macFUSE pe un dispozitiv /dev/disk… (sshfs & co. nu au dispozitiv);
 * fără numărătoare maximă: lista nucleului se parcurge direct (getmntinfo nu e chemat din nou în buclă) */
static void unmount_all(const char *why) {
    struct statfs *m; int n = getmntinfo(&m, MNT_NOWAIT), k = 0;
    for (int i = 0; i < n; i++) {
        if (!strstr(m[i].f_fstypename, "fuse") || strncmp(m[i].f_mntfromname, "/dev/disk", 9) != 0) continue;
        k++;
        int f = 0, e = 0, rc = unmount(m[i].f_mntonname, 0);
        if (rc != 0) { e = errno; f = 1; rc = unmount(m[i].f_mntonname, MNT_FORCE); }
        logm("%s: %s → %s demontat %s%s%s", why, m[i].f_mntfromname, m[i].f_mntonname,
             rc == 0 ? (f ? "forțat" : "curat") : "EȘUAT", f ? " (normal: " : "", f ? strerror(e) : "");
        if (f) logm("%s: %s%s", why, rc == 0 ? "demontarea forțată a reușit" : "demontarea forțată a eșuat: ", rc == 0 ? "" : strerror(errno));
    }
    logm("%s: %d volume ntfs-3g", why, k);
    sweep();
}

/* clasificare: NOT_NTFS / NTFS_MOUNT / NTFS_NOMOUNT (Windows Recovery: refuz DA, dar fără montare) */
static int classify(DADiskRef d, char *bsd, size_t bn, char *name, size_t nn) {
    const char *b = DADiskGetBSDName(d); if (!b) return NOT_NTFS;
    strlcpy(bsd, b, bn); name[0] = 0;
    int kind_ntfs = 0, recovery = 0;
    CFDictionaryRef desc = DADiskCopyDescription(d);
    if (desc) {
        CFStringRef ct = CFDictionaryGetValue(desc, kDADiskDescriptionMediaContentKey);
        if (ct && (CFStringCompare(ct, CFSTR("DE94BBA4-06D1-4D40-A16A-BFD50179D6AC"), kCFCompareCaseInsensitive) == 0  /* GPT Windows Recovery */
                   || CFStringCompare(ct, CFSTR("0x27"), kCFCompareCaseInsensitive) == 0))                           /* MBR Windows RE */
            recovery = 1;
        CFStringRef vk = CFDictionaryGetValue(desc, kDADiskDescriptionVolumeKindKey);
        if (vk && (CFStringCompare(vk, CFSTR("ggntfs"), 0) == 0 || CFStringHasPrefix(vk, CFSTR("ntfs"))))   /* ntfs / ntfs_fskit */
            kind_ntfs = 1;
        CFStringRef vn = CFDictionaryGetValue(desc, kDADiskDescriptionVolumeNameKey);
        if (vn) CFStringGetCString(vn, name, nn, kCFStringEncodingUTF8);
        CFRelease(desc);
    }
    char lab[256];
    int sig = is_ntfs_dev(bsd, lab, sizeof lab);   /* disc întreg sau partiție: decide semnătura, nu tabela */
    if (!sig && !kind_ntfs) return NOT_NTFS;
    if (!name[0]) strlcpy(name, lab, nn);
    for (char *c = name; *c; c++) if (*c == '/' || *c == ':' || *c == ',') *c = '-';   /* „,” ar rupe -o volname= */
    if (!name[0]) snprintf(name, nn, "NTFS-%s", bsd);
    return recovery ? NTFS_NOMOUNT : NTFS_MOUNT;
}

static void do_mount(const char *bsd, const char *name) {
    if (mounted_at(bsd, NULL, 0, NULL)) return;
    char mp[MAXPATHLEN]; snprintf(mp, sizeof mp, "/Volumes/%s", name);
    if (access(mp, F_OK) == 0) {
        DIR *dd = opendir(mp); int empty = 1; struct dirent *e;
        if (dd) { while ((e = readdir(dd))) if (strcmp(e->d_name, ".") && strcmp(e->d_name, "..")) { empty = 0; break; } closedir(dd); }
        if (is_mountpoint(mp) || !empty) snprintf(mp, sizeof mp, "/Volumes/%s %s", name, bsd);
    }
    int made = (mkdir(mp, 0755) == 0);
    char dev[64]; snprintf(dev, sizeof dev, "/dev/%s", bsd);
    char opt[MAXPATHLEN + 64]; snprintf(opt, sizeof opt, "local,allow_other,auto_xattr,volname=%s", name);
    char *argv[] = { N3G, dev, mp, "-o", opt, NULL };
    int rc = run(argv);
    int ro = 0, ok = 0;
    /* ntfs-3g se detașează (daemon FUSE); montarea apare în tabel cu întârziere: așteptăm până la 15 s */
    for (int i = 0; i < 30 && !(ok = mounted_at(bsd, NULL, 0, &ro)); i++) usleep(500000);
    if (ok) {
        logm("%s → %s montat %s", dev, mp, ro ? "READ-ONLY (Windows hibernat / volum murdar; ntfs-3g a refuzat scrierea)" : "read-write");
        if (made && ncreated < MAXMP) strlcpy(created[ncreated++], mp, MAXPATHLEN);
    } else {
        if (made) rmdir(mp);
        logm("%s NU s-a montat (ntfs-3g rc=%d)", dev, rc);
    }
}

static void enqueue(DADiskRef d) {
    char bsd[64], name[256];
    if (classify(d, bsd, sizeof bsd, name, sizeof name) != NTFS_MOUNT) return;
    char *b = strdup(bsd), *n = strdup(name);
    dispatch_async(workq, ^{ do_mount(b, n); free(b); free(n); });
}

static void appeared(DADiskRef d, void *ctx) { (void)ctx; enqueue(d); }
static void disappeared(DADiskRef d, void *ctx) { (void)d; (void)ctx; dispatch_async(workq, ^{ sweep(); }); }
static void changed(DADiskRef d, CFArrayRef k, void *ctx) { (void)d; (void)k; (void)ctx; dispatch_async(workq, ^{ sweep(); }); }

static DADissenterRef approve(DADiskRef d, void *ctx) {
    (void)ctx; char bsd[64], name[256];
    int c = classify(d, bsd, sizeof bsd, name, sizeof name);
    if (c == NOT_NTFS) return NULL;                 /* nu e NTFS: DA continuă normal */
    if (c == NTFS_MOUNT) enqueue(d);
    else logm("/dev/%s (Windows Recovery) refuzat de garda DA, nemontat", bsd);
    return DADissenterCreate(kCFAllocatorDefault, kDAReturnNotPermitted,
                             c == NTFS_MOUNT ? CFSTR("GoldenGate: NTFS se montează prin ntfs-3g")
                                             : CFSTR("GoldenGate: partiția Windows Recovery nu se montează"));
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--selftest") == 0) {
        DASessionRef s = DASessionCreate(kCFAllocatorDefault);
        printf("DASession: %s\n", s ? "OK" : "EȘEC");
        printf("ntfs-3g: %s\n", access(N3G, X_OK) == 0 ? "OK" : "LIPSĂ");
        printf("pachet ggntfs.fs: %s\n", access(BUNDLE "/Contents/Resources/ggntfs.util", X_OK) == 0 ? "PREZENT" : "ABSENT");
        DIR *dd = opendir("/dev"); struct dirent *e;
        while (dd && (e = readdir(dd))) if (!strncmp(e->d_name, "disk", 4) && e->d_name[4] >= '0' && e->d_name[4] <= '9') {
            char lab[256];
            if (is_ntfs_dev(e->d_name, lab, sizeof lab)) {
                char mp[MAXPATHLEN] = ""; int ro = 0; int m = mounted_at(e->d_name, mp, sizeof mp, &ro);
                char b[64], nm[256], kind[64] = "?"; int c = NOT_NTFS;
                DADiskRef dk = DADiskCreateFromBSDName(kCFAllocatorDefault, s, e->d_name);
                if (dk) {
                    c = classify(dk, b, sizeof b, nm, sizeof nm);
                    CFDictionaryRef ds = DADiskCopyDescription(dk);
                    CFStringRef vk = ds ? CFDictionaryGetValue(ds, kDADiskDescriptionVolumeKindKey) : NULL;
                    if (vk) CFStringGetCString(vk, kind, sizeof kind, kCFStringEncodingUTF8);
                    if (ds) CFRelease(ds); CFRelease(dk);
                }
                printf("NTFS: %s eticheta=\"%s\" tipDA=%s %s%s %s\n", e->d_name, lab, kind, m ? mp : "(nemontat)",
                       m ? (ro ? " [read-only]" : " [read-write]") : "",
                       c == NTFS_MOUNT ? "→ gestionat" : c == NTFS_NOMOUNT ? "→ refuz DA, nemontat (Windows Recovery)" : "→ ?");
            }
        }
        if (dd) closedir(dd);
        return s ? 0 : 1;
    }
    char *kl[] = { "/usr/bin/kmutil", "load", "-b", KEXT, NULL };
    logm("gg-ntfsd r5 pornit; macFUSE kmutil load rc=%d", run(kl));
    workq = dispatch_queue_create("goldengate.ntfsd", DISPATCH_QUEUE_SERIAL);
    /* r5: SIGTERM (oprirea sistemului, launchctl bootout) pe coada montărilor: o montare în curs se termină întâi */
    signal(SIGTERM, SIG_IGN);
    dispatch_source_t term = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGTERM, 0, workq);
    dispatch_source_set_event_handler(term, ^{ unmount_all("SIGTERM"); logm("gg-ntfsd r5 oprit"); exit(0); });
    dispatch_resume(term);
    DASessionRef s = DASessionCreate(kCFAllocatorDefault);
    if (!s) { logm("DASessionCreate eșuat"); return 1; }
    DASessionSetDispatchQueue(s, dispatch_get_main_queue());
    DARegisterDiskAppearedCallback(s, NULL, appeared, NULL);  /* orice disc, orice interfață; filtrul = semnătura NTFS */
    DARegisterDiskDisappearedCallback(s, NULL, disappeared, NULL);
    DARegisterDiskDescriptionChangedCallback(s, NULL, kDADiskDescriptionWatchVolumePath, changed, NULL);
    DARegisterDiskMountApprovalCallback(s, NULL, approve, NULL);
    dispatch_main();
}
