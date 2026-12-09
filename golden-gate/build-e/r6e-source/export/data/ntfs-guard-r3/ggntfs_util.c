/* ggntfs.util / mount_ggntfs · GoldenGate GG-DATA-NTFS-DA-GUARD r1 (GG-ISS-037)
 * Utilitarul clasic al pachetului /Library/Filesystems/ggntfs.fs. Disk Arbitration îl rulează ca root la sondare:
 *   ggntfs.util -p diskXsY removable readonly   → eticheta pe stdout, ieșire FSUR_RECOGNIZED / FSUR_UNRECOGNIZED
 *   ggntfs.util -k diskXsY                      → UUID stabil pe stdout, ieșire FSUR_IO_SUCCESS
 * Astfel DA revendică volumul NTFS ÎNAINTEA modulului FSKit ntfs (care pe R3 blochează DA în lifs), cu autodiskmount=false.
 * Apelat ca mount_ggntfs (de /sbin/mount -t ggntfs): montarea NTFS o face gg-ntfsd (ntfs-3g); aici doar refuz rapid,
 * ca să nu existe niciun drum care să ajungă la FSKit/lifs sau să țină DA. Doar citire; nu scrie pe niciun disc.
 * Construire: clang -O2 -Wall -o ggntfs.util ggntfs_util.c
 */
#include "ggntfs_core.h"
#ifdef __APPLE__
#include <sys/loadable_fs.h>
#else
#define FSUR_RECOGNIZED (-1)
#define FSUR_UNRECOGNIZED (-2)
#define FSUR_IO_SUCCESS (-3)
#define FSUR_IO_FAIL (-4)
#define FSUR_INVAL (-6)
#endif

int main(int argc, char **argv) {
    const char *me = strrchr(argv[0], '/'); me = me ? me + 1 : argv[0];
    if (strncmp(me, "mount_", 6) == 0) {
        fprintf(stderr, "GoldenGate: volumele NTFS se montează prin gg-ntfsd (ntfs-3g), nu prin mount -t ggntfs. "
                        "Verifică: sudo launchctl print system/com.goldengate.ntfsd\n");
        return 1;   /* refuz imediat: DA primește eroare, nu așteaptă */
    }
    if (argc < 3) { fprintf(stderr, "folosire: %s -p|-k diskXsY [removable readonly]\n", me); return FSUR_INVAL; }
    int fd = ggn_open(argv[2]);
    if (fd < 0) return strcmp(argv[1], "-p") == 0 ? FSUR_UNRECOGNIZED : FSUR_IO_FAIL;
    ggn_geom g; int ntfs = ggn_is_ntfs_fd(fd, &g);
    if (strcmp(argv[1], "-p") == 0) {
        if (!ntfs) { close(fd); return FSUR_UNRECOGNIZED; }
        char lab[512]; ggn_label_fd(fd, &g, lab, sizeof lab); close(fd);
        fputs(lab, stdout);            /* gol = DA folosește numele implicit */
        return FSUR_RECOGNIZED;
    }
    if (strcmp(argv[1], "-k") == 0) {
        close(fd);
        if (!ntfs) return FSUR_IO_FAIL;
        char u[40]; ggn_uuid(g.serial, u, sizeof u); fputs(u, stdout);
        return FSUR_IO_SUCCESS;
    }
    close(fd);
    return FSUR_INVAL;
}
