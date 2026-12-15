/* ggntfs_core.h · GoldenGate GG-DATA-NTFS-DA-GUARD r1 (GG-ISS-037) · cod comun gg-ntfsd r3 și ggntfs.util
 * C pur, fără framework-uri: recunoaștere NTFS după sectorul de boot, eticheta volumului ($Volume, atribut 0x60)
 * și un UUID stabil din numărul de serie NTFS. Citiri aliniate la mărimea blocului dispozitivului (512, 4Kn, 2K),
 * deci merge și pe discurile USB cu sectoare logice de 4096 B. Doar citire.
 */
#ifndef GGNTFS_CORE_H
#define GGNTFS_CORE_H
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#ifdef __APPLE__
#include <sys/disk.h>
#endif

#define GGN_MAXBS 65536u

static uint32_t ggn_blocksize(int fd) {
    uint32_t bs = 0;
#ifdef DKIOCGETBLOCKSIZE
    if (ioctl(fd, DKIOCGETBLOCKSIZE, &bs) != 0) bs = 0;
#else
    (void)fd;
#endif
#ifdef GGN_TEST
    if (getenv("GGN_BS")) bs = (uint32_t)atoi(getenv("GGN_BS"));
#endif
    if (bs < 512 || bs > GGN_MAXBS || (bs & (bs - 1))) bs = 512;
    return bs;
}

/* citește len octeți de la off, prin fereastra aliniată la bs (dispozitivele raw cer aliniere) */
static int ggn_read(int fd, uint32_t bs, uint64_t off, void *dst, size_t len) {
    uint64_t a = off - (off % bs), e = off + len;
    uint64_t span = ((e - a + bs - 1) / bs) * bs;
    if (span > (8u << 20)) return -1;
    unsigned char *w = malloc((size_t)span); if (!w) return -1;
#ifdef GGN_TEST
    if (a % bs || span % bs) { fprintf(stderr, "NEALINIAT off=%llu len=%llu bs=%u\n", (unsigned long long)a, (unsigned long long)span, bs); abort(); }
    if (getenv("GGN_LOG")) fprintf(stderr, "pread off=%llu len=%llu\n", (unsigned long long)a, (unsigned long long)span);
#endif
    ssize_t n = pread(fd, w, (size_t)span, (off_t)a);
    int ok = (n >= 0 && (uint64_t)n >= (off - a) + len);
    if (ok) memcpy(dst, w + (off - a), len);
    free(w);
    return ok ? 0 : -1;
}

static uint16_t le16(const unsigned char *p) { return (uint16_t)(p[0] | p[1] << 8); }
static uint32_t le32(const unsigned char *p) { return (uint32_t)le16(p) | (uint32_t)le16(p + 2) << 16; }
static uint64_t le64(const unsigned char *p) { return (uint64_t)le32(p) | (uint64_t)le32(p + 4) << 32; }

typedef struct { uint32_t bps, cluster, recsz; uint64_t mft, serial; } ggn_geom;

/* 1 = sector de boot NTFS valid (semnătura „NTFS    ” la 3 + geometrie plauzibilă) */
static int ggn_parse_boot(const unsigned char *b, ggn_geom *g) {
    if (memcmp(b + 3, "NTFS    ", 8) != 0) return 0;
    uint32_t bps = le16(b + 0x0B); uint8_t spc = b[0x0D];
    if (bps < 256 || bps > 4096 || (bps & (bps - 1))) return 0;
    uint32_t sc = spc <= 0x80 ? spc : (spc >= 0xF4 ? (1u << (256 - spc)) : 0);
    if (!sc) return 0;
    uint64_t cl = (uint64_t)bps * sc; if (cl > (2u << 20)) return 0;
    int8_t c = (int8_t)b[0x40];
    uint64_t rs = c > 0 ? (uint64_t)c * cl : (c < 0 && c > -31 ? (1ull << (-c)) : 0);
    if (rs < 256 || rs > 65536) return 0;
    if (g) { g->bps = bps; g->cluster = (uint32_t)cl; g->recsz = (uint32_t)rs; g->mft = le64(b + 0x30); g->serial = le64(b + 0x48); }
    return 1;
}

/* deschide /dev/r<bsd> (sau calea dată, dacă începe cu „/”) doar pentru citire */
static int ggn_open(const char *bsd) {
    char p[256];
    if (bsd[0] == '/') snprintf(p, sizeof p, "%s", bsd); else snprintf(p, sizeof p, "/dev/r%s", bsd);
    return open(p, O_RDONLY);
}

static int ggn_is_ntfs_fd(int fd, ggn_geom *g) {
    unsigned char b[512]; uint32_t bs = ggn_blocksize(fd);
    if (ggn_read(fd, bs, 0, b, sizeof b) != 0) return 0;
    return ggn_parse_boot(b, g);
}

/* eticheta din înregistrarea MFT 3 ($Volume), atributul 0x60 (rezident, UTF-16LE) → UTF-8. 1 = găsită */
static int ggn_label_fd(int fd, const ggn_geom *g, char *out, size_t outn) {
    if (outn) out[0] = 0;
    uint32_t bs = ggn_blocksize(fd), rs = g->recsz;
    if (g->mft > (UINT64_MAX / g->cluster) / 2) return 0;
    unsigned char *r = malloc(rs); if (!r) return 0;
    int ok = 0;
    if (ggn_read(fd, bs, g->mft * g->cluster + 3ull * rs, r, rs) != 0 || memcmp(r, "FILE", 4) != 0) goto done;
    uint16_t uo = le16(r + 4), uc = le16(r + 6);
    if (uc < 1 || (uint32_t)uo + 2u * uc > rs || (uint32_t)(uc - 1) * 512u > rs) goto done;
    for (uint16_t i = 1; i < uc; i++) {           /* „update sequence”: pasul e mereu 512 B (NTFS_BLOCK_SIZE), oricare ar fi sectorul */
        unsigned char *t = r + (uint32_t)i * 512u - 2;
        if (memcmp(t, r + uo, 2) != 0) goto done;
        memcpy(t, r + uo + 2u * i, 2);
    }
    uint32_t a = le16(r + 0x14);
    while (a + 16 <= rs) {
        uint32_t ty = le32(r + a), len = le32(r + a + 4);
        if (ty == 0xFFFFFFFFu || len < 16 || a + len > rs) break;
        if (ty == 0x60 && r[a + 8] == 0) {
            uint32_t vl = le32(r + a + 0x10), vo = le16(r + a + 0x14);
            if (vo + vl > len) break;
            const unsigned char *u = r + a + vo; size_t o = 0;
            for (uint32_t i = 0; i + 1 < vl && o + 4 < outn; i += 2) {   /* UTF-16LE → UTF-8 (cu perechi surogat) */
                uint32_t cp = le16(u + i);
                if (cp >= 0xD800 && cp < 0xDC00 && i + 3 < vl) { uint32_t lo = le16(u + i + 2); if (lo >= 0xDC00 && lo < 0xE000) { cp = 0x10000 + ((cp - 0xD800) << 10) + (lo - 0xDC00); i += 2; } }
                if (cp < 0x80) out[o++] = (char)cp;
                else if (cp < 0x800) { out[o++] = (char)(0xC0 | cp >> 6); out[o++] = (char)(0x80 | (cp & 0x3F)); }
                else if (cp < 0x10000) { out[o++] = (char)(0xE0 | cp >> 12); out[o++] = (char)(0x80 | ((cp >> 6) & 0x3F)); out[o++] = (char)(0x80 | (cp & 0x3F)); }
                else { out[o++] = (char)(0xF0 | cp >> 18); out[o++] = (char)(0x80 | ((cp >> 12) & 0x3F)); out[o++] = (char)(0x80 | ((cp >> 6) & 0x3F)); out[o++] = (char)(0x80 | (cp & 0x3F)); }
            }
            if (outn) out[o < outn ? o : outn - 1] = 0;
            ok = 1; break;
        }
        a += len;
    }
done:
    free(r);
    return ok;
}

/* UUID stabil (versiunea 8, RFC 9562) din numărul de serie NTFS: 47474E54-4653-8000-8xxx-xxxxxxxxxxxx */
static void ggn_uuid(uint64_t serial, char *out, size_t n) {
    unsigned char u[16] = { 'G','G','N','T','F','S', 0x80, 0x00 };
    for (int i = 0; i < 8; i++) u[8 + i] = (unsigned char)(serial >> (56 - 8 * i));
    u[8] = (unsigned char)((u[8] & 0x3F) | 0x80);
    snprintf(out, n, "%02X%02X%02X%02X-%02X%02X-%02X%02X-%02X%02X-%02X%02X%02X%02X%02X%02X",
             u[0],u[1],u[2],u[3],u[4],u[5],u[6],u[7],u[8],u[9],u[10],u[11],u[12],u[13],u[14],u[15]);
}
#endif
