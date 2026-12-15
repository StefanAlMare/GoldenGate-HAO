#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
#include <stdint.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/file.h>
#include <sys/wait.h>
#include <time.h>
#include <errno.h>
#include "hao/aot.h"
typedef struct { uint8_t uuid[16]; uint64_t base, slice_size, gid; } hao_image;
static uint64_t cur_gid;
uint64_t hao_aot_guest_id(const void *mh, uint64_t avail, uint64_t ss) { (void)mh; (void)avail; (void)ss; return cur_gid; }
static uint64_t aot_hdr_avail(const hao_image *im) { cur_gid = im->gid; return 4096; }
#ifndef ROUNDS
#define ROUNDS 300
#endif
#include "ext37.inc"
static int fails, checks;
#define CHECK(c, ...) do { checks++; if (!(c)) { fails++; printf("FAIL: "); printf(__VA_ARGS__); printf("\n"); } } while (0)
static int dfd;
static void gen_write(hao_image *im, const uint8_t *gen, bool mapped, char *outname) {
    char name[64]; aot_name_for_output(im, dfd, gen, name, sizeof name, mapped);
    hao_aot_hdr h; memset(&h, 0, sizeof h); memcpy(h.magic, HAO_AOT_MAGIC, 8); h.version = HAO_AOT_VERSION; memcpy(h.uuid, im->uuid, 16); memcpy(h.gen, gen, 16); h.guest_id = im->gid;
    int fd = openat(dfd, ".tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644); if (write(fd, &h, sizeof h) != sizeof h) abort(); close(fd); renameat(dfd, ".tmp", dfd, name);
    strcpy(outname, name);
}
/* the loader's order: own name, then the UUID name; valid = this gen and this guest_id */
static int load(hao_image *im, const uint8_t *gen, char *where) {
    char names[2][64]; aot_name_guest(im, names[0], 64, "aot"); aot_name(im, names[1], 64, "aot");
    for (int nk = 0; nk < 2; nk++) {
        int fd = openat(dfd, names[nk], O_RDONLY); if (fd < 0) continue;
        hao_aot_hdr h; ssize_t r = pread(fd, &h, sizeof h, 0); close(fd);
        if (r == sizeof h && !memcmp(h.gen, gen, 16) && h.guest_id == im->gid && !memcmp(h.uuid, im->uuid, 16)) { strcpy(where, names[nk]); return 1; }
    }
    return 0;
}
int main(void) {
    char d[] = "/tmp/sim37XXXXXX"; if (!mkdtemp(d)) return 2; dfd = open(d, O_RDONLY | O_DIRECTORY);
    hao_image A = {{0xd9, 0x17, 0x48, 0xa9}, 0, 0, 0x1111}, B = A, C = {{0x12}, 0, 0, 0x3333}; B.gid = 0x2222;
    uint8_t g1[16] = {1}, g2[16] = {2}; char n[64], w[64];
    gen_write(&A, g1, false, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000.aot"), "A first -> UUID name (%s)", n);
    gen_write(&B, g1, false, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000-0000000000002222.aot"), "B after A (same gen) -> own name (%s)", n);
    gen_write(&C, g1, false, n); CHECK(!strcmp(n, "12000000000000000000000000000000.aot"), "C unique -> UUID name (%s)", n);
    CHECK(load(&A, g1, w) && !strcmp(w, "d91748a9000000000000000000000000.aot"), "A loads the UUID name");
    CHECK(load(&B, g1, w) && !strcmp(w, "d91748a9000000000000000000000000-0000000000002222.aot"), "B loads its own name");
    CHECK(load(&C, g1, w), "C loads");
    /* the next build (gen 2), other order: B keeps its own name, A overwrites the stale UUID file */
    gen_write(&B, g2, false, n); CHECK(strstr(n, "-0000000000002222.aot") != NULL, "gen2: B regenerated in place (%s)", n);
    gen_write(&A, g2, false, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000.aot"), "gen2: A over the stale UUID file (%s)", n);
    CHECK(load(&A, g2, w) && load(&B, g2, w), "gen2: both load");
    /* a fresh directory, B first: B takes the UUID name, A (same gen) then its own */
    char d2[] = "/tmp/sim37bXXXXXX"; if (!mkdtemp(d2)) return 2; close(dfd); dfd = open(d2, O_RDONLY | O_DIRECTORY);
    gen_write(&B, g1, false, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000.aot"), "B first -> UUID name");
    gen_write(&A, g1, false, n); CHECK(strstr(n, "-0000000000001111.aot") != NULL, "A after B -> own name (%s)", n);
    CHECK(load(&A, g1, w) && load(&B, g1, w), "B-first order: both load");
    /* only the stale UUID file of the other program (old gen): overwritten, no split */
    char d3[] = "/tmp/sim37cXXXXXX"; if (!mkdtemp(d3)) return 2; close(dfd); dfd = open(d3, O_RDONLY | O_DIRECTORY);
    gen_write(&B, g1, false, n); gen_write(&A, g2, false, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000.aot"), "other program's stale file: overwritten");
    CHECK(load(&A, g2, w) && !load(&B, g2, w), "then A loads, B is stale until regenerated");
    gen_write(&B, g2, false, n); CHECK(strstr(n, "-0000000000002222.aot") != NULL, "B regenerated -> own name");
    CHECK(load(&A, g2, w) && load(&B, g2, w), "both load");
    /* mapped output and name lengths */
    gen_write(&B, g2, true, n); CHECK(!strcmp(n, "d91748a9000000000000000000000000.aot9.unsigned"), "mapped keeps the UUID name (%s)", n);
    char big[64]; aot_name_guest(&B, big, sizeof big, "aot9.unsigned"); CHECK(strlen(big) == 63, "longest name fits name[64] (%zu)", strlen(big));

    /* concurrent generators of one LC_UUID (hao --aot runs up to 4 at a time): each chooses its name at the
     * start, writes its temporary file, then puts it in place. With aot_put_file (the lock and the second
     * choice) both caches must survive every round; the control (plain renameat with the first choice) shows
     * that the race is real, so a PASS is owed to the lock (rule I). */
    int lost_lock = 0, lost_ctl = 0, rounds = ROUNDS;
    for (int ctl = 0; ctl < 2; ctl++)
        for (int it = 0; it < rounds; it++) {
            char dd[] = "/tmp/sim37dXXXXXX"; if (!mkdtemp(dd)) return 2;
            int p[2]; if (pipe(p)) return 2;
            pid_t kids[2];
            for (int c = 0; c < 2; c++) {
                if (!(kids[c] = fork())) {
                    hao_image *me = c ? &B : &A; char nm[64], tmpn[96], b;
                    int df = open(dd, O_RDONLY | O_DIRECTORY);
                    close(p[1]); if (read(p[0], &b, 1) < 0) _exit(3);
                    aot_name_for_output(me, df, g1, nm, sizeof nm, false);           /* the choice at the start */
                    snprintf(tmpn, sizeof tmpn, ".%s.%d", nm, (int)getpid());
                    hao_aot_hdr h; memset(&h, 0, sizeof h); memcpy(h.magic, HAO_AOT_MAGIC, 8); h.version = HAO_AOT_VERSION;
                    memcpy(h.uuid, me->uuid, 16); memcpy(h.gen, g1, 16); h.guest_id = me->gid;
                    int fd = openat(df, tmpn, O_WRONLY | O_CREAT | O_EXCL, 0644); if (fd < 0 || write(fd, &h, sizeof h) != sizeof h) _exit(4); close(fd);
                    nanosleep(&(struct timespec){0, (long)(arc4random_uniform(400)) * 1000}, NULL);   /* translation time */
                    int r = ctl ? renameat(df, tmpn, df, nm) : aot_put_file(me, df, g1, tmpn, nm, sizeof nm, false);
                    _exit(r ? 5 : 0);
                }
            }
            close(p[0]); close(p[1]);   /* both start together */
            int bad = 0; for (int c = 0; c < 2; c++) { int st; waitpid(kids[c], &st, 0); if (!WIFEXITED(st) || WEXITSTATUS(st)) bad = 1; }
            close(dfd); dfd = open(dd, O_RDONLY | O_DIRECTORY);
            int both = load(&A, g1, w) && load(&B, g1, w);
            if (bad || !both) { if (ctl) lost_ctl++; else lost_lock++; }
        }
    CHECK(lost_lock == 0, "concurrent, with aot_put_file: %d of %d rounds lost a cache", lost_lock, rounds);
    printf("INFO control (no lock, first choice only): %d of %d rounds lost a cache\n", lost_ctl, rounds);
    CHECK(lost_ctl > 0, "the control loses caches (the race exists; the lock is what prevents it): %d", lost_ctl);
    printf("%s %d/%d\n", fails ? "SIM FAIL" : "SIM PASS", checks - fails, checks);
    return fails != 0;
}
