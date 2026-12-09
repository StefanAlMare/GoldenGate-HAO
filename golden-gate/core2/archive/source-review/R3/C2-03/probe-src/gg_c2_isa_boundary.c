/*
 * CORE2 P7/P8: x86-64 instruction census of native code, for the boundary between HAO and the native
 * foundation on a Core 2 (Penryn) machine. Read-only: it maps files or reads the dyld shared cache
 * already mapped in its own process, and writes only to stdout.
 *
 *   gg_c2_isa_boundary [-list FILE] -cache          every x86_64 image of the live dyld shared cache;
 *                                                   images named in FILE (one path a line) are the
 *                                                   boundary: loaded here, and their flagged functions
 *                                                   listed by name
 *   gg_c2_isa_boundary -files PATH...               Mach-O files (the x86_64 or x86_64h slice)
 *   gg_c2_isa_boundary -trace PATH                  instruction start offsets of __TEXT,__text (checking)
 *
 * Classes (what Q9300 lacks): sse42 (crc32, pcmpgtq, pcmp[ei]str[im]: MouSSE traps and emulates),
 * popcnt (MouSSE), lztz (lzcnt/tzcnt: run as bsr/bsf on Penryn, silently different; split from P8 into
 * lzcnt and tzcnt, the last two columns), avx (any VEX but
 * BMI), bmi (VEX BMI1/BMI2), evex (AVX-512), aes (AES-NI, PCLMULQDQ, SHA), movbe, rdrand (rdrand,
 * rdseed), xstate (xgetbv, xsetbv, xsave family, rdtscp), adx. Static presence only: code behind a
 * CPU dispatch is counted too.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdbool.h>
#include <fcntl.h>
#include <unistd.h>
#include <dlfcn.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <mach-o/loader.h>
#include <mach-o/fat.h>
#include <libkern/OSByteOrder.h>
#include <uuid/uuid.h>
#include <pthread.h>
#include <sys/sysctl.h>

/* lzcnt and tzcnt (P8) split lztz, which stays their union: F3 0F BD runs as BSR on Penryn (a different
 * result for every input), F3 0F BC as BSF (the same result for every nonzero input: the "rep bsf" that
 * compilers emit for a count of trailing zeros undefined at zero). */
enum { C_SSE42, C_POPCNT, C_LZTZ, C_AVX, C_BMI, C_EVEX, C_AES, C_MOVBE, C_RDRAND, C_XSTATE, C_ADX, C_LZCNT, C_TZCNT, NC };
static const char *cname[NC] = {"sse42", "popcnt", "lztz", "avx", "bmi", "evex", "aes", "movbe", "rdrand", "xstate", "adx", "lzcnt", "tzcnt"};

static int mlen(const uint8_t *p)
{
    int mod = p[0] >> 6, rm = p[0] & 7, n = 1;
    if (mod == 3) return 1;
    if (rm == 4) { int sib = p[n++]; if ((sib & 7) == 5 && mod == 0) n += 4; }
    else if (rm == 5 && mod == 0) n += 4;
    if (mod == 1) n += 1; else if (mod == 2) n += 4;
    return n;
}

/* Length of the instruction at p (at most avail bytes), its class in *cls (-1: none); -1 if invalid. */
static int decode(const uint8_t *p, size_t avail, int *cls)
{
    size_t i = 0;
    int p66 = 0, pf2 = 0, pf3 = 0, p67 = 0, rex = 0, z;
    *cls = -1;
    for (;; i++) {
        if (i >= 14 || i >= avail) return -1;
        uint8_t b = p[i];
        if (b == 0x66) p66 = 1;
        else if (b == 0x67) p67 = 1;
        else if (b == 0xf2) pf2 = 1, pf3 = 0;
        else if (b == 0xf3) pf3 = 1, pf2 = 0;
        else if (b == 0xf0 || b == 0x2e || b == 0x36 || b == 0x3e || b == 0x26 || b == 0x64 || b == 0x65) ;
        else break;
    }
    if ((p[i] & 0xf0) == 0x40) rex = p[i++];
    uint8_t op = p[i++];
    z = p66 ? 2 : 4;
    if (op == 0xc5 || op == 0xc4 || op == 0x62 || (op == 0x8f && (p[i] & 0x1f) >= 8)) {
        if (rex || p66 || pf2 || pf3) return -1;
        int map, xop = op == 0x8f;
        if (op == 0xc5) map = 1, i += 1;
        else if (op == 0xc4 || xop) map = p[i] & 0x1f, i += 2;
        else map = p[i] & 7, i += 3;
        if (!xop && op != 0x62 && (map < 1 || map > 3)) return -1;
        if (op == 0x62 && (map == 0 || map == 4 || map == 7)) return -1;
        if (xop && (map < 8 || map > 10)) return -1;
        uint8_t o = p[i++];
        int imm = 0;
        bool modrm = !(map == 1 && o == 0x77 && !xop);
        if (xop) imm = map == 8 ? 1 : map == 10 ? 4 : 0;
        else if (map == 3) imm = 1;
        else if (map == 1 && ((o >= 0x70 && o <= 0x73) || o == 0xc2 || o == 0xc4 || o == 0xc5 || o == 0xc6)) imm = 1;
        if (modrm) i += mlen(p + i);
        i += imm;
        if (op == 0x62) *cls = C_EVEX;
        else if (op == 0xc4 && ((map == 2 && o >= 0xf2 && o <= 0xf7) || (map == 3 && o == 0xf0))) *cls = C_BMI;
        else *cls = C_AVX;
        return i <= avail ? (int)i : -1;
    }
    if (op == 0x0f) {
        uint8_t o = p[i++];
        if (o == 0x38) {
            uint8_t o3 = p[i++];
            int mr = p[i];
            i += mlen(p + i);
            if ((o3 == 0xf0 || o3 == 0xf1) && pf2) *cls = C_SSE42;
            else if (o3 == 0xf0 || o3 == 0xf1) *cls = C_MOVBE;
            else if (o3 == 0x37 && p66) *cls = C_SSE42;
            else if (o3 >= 0xdb && o3 <= 0xdf && p66) *cls = C_AES;
            else if (o3 >= 0xc8 && o3 <= 0xcd && !p66 && !pf2 && !pf3) *cls = C_AES;
            else if (o3 == 0xf6 && (p66 || pf3)) *cls = C_ADX;
            (void)mr;
        } else if (o == 0x3a) {
            uint8_t o3 = p[i++];
            i += mlen(p + i) + 1;
            if (o3 >= 0x60 && o3 <= 0x63 && p66) *cls = C_SSE42;
            else if ((o3 == 0x44 || o3 == 0xdf) && p66) *cls = C_AES;
            else if (o3 == 0xcc && !p66) *cls = C_AES;
        } else if (o == 0x0f) {
            i += mlen(p + i) + 1;                                   /* 3DNow! */
        } else if (o == 0x05 || o == 0x06 || o == 0x07 || o == 0x08 || o == 0x09 || o == 0x0b || o == 0x0e ||
                   (o >= 0x30 && o <= 0x37) || o == 0x77 || o == 0xa0 || o == 0xa1 || o == 0xa2 || o == 0xa8 ||
                   o == 0xa9 || o == 0xaa || (o >= 0xc8 && o <= 0xcf)) {
            ;
        } else if (o >= 0x80 && o <= 0x8f) {
            i += 4;
        } else {
            int mr = p[i], mod = mr >> 6, reg = (mr >> 3) & 7;
            i += mlen(p + i);
            if ((o >= 0x70 && o <= 0x73) || o == 0xa4 || o == 0xac || o == 0xba || o == 0xc2 || o == 0xc4 ||
                o == 0xc5 || o == 0xc6) i += 1;
            if (o == 0xb8 && pf3) *cls = C_POPCNT;
            else if (o == 0xbd && pf3) *cls = C_LZCNT;
            else if (o == 0xbc && pf3) *cls = C_TZCNT;
            else if (o == 0xc7 && mod == 3 && (reg == 6 || reg == 7)) *cls = C_RDRAND;
            else if (o == 0xc7 && mod != 3 && reg >= 3 && reg <= 5) *cls = C_XSTATE;
            else if (o == 0x01 && (mr == 0xd0 || mr == 0xd1 || mr == 0xf9)) *cls = C_XSTATE;
            else if (o == 0xae && mod != 3 && (reg == 4 || reg == 5 || reg == 6) && !p66 && !pf3) *cls = C_XSTATE;
        }
        return i <= avail ? (int)i : -1;
    }
    switch (op) {   /* invalid in 64-bit mode */
    case 0x06: case 0x07: case 0x0e: case 0x16: case 0x17: case 0x1e: case 0x1f: case 0x27: case 0x2f:
    case 0x37: case 0x3f: case 0x60: case 0x61: case 0x82: case 0x9a: case 0xce: case 0xd4: case 0xd5:
    case 0xd6: case 0xea:
        return -1;
    }
    bool modrm = (op < 0x40 && (op & 7) < 4) || op == 0x63 || op == 0x69 || op == 0x6b ||
                 (op >= 0x80 && op <= 0x8f) || op == 0xc0 || op == 0xc1 || op == 0xc6 || op == 0xc7 ||
                 (op >= 0xd0 && op <= 0xd3) || (op >= 0xd8 && op <= 0xdf) || op == 0xf6 || op == 0xf7 ||
                 op == 0xfe || op == 0xff;
    int imm = 0, reg = (p[i] >> 3) & 7;
    if (op < 0x40 && (op & 7) == 4) imm = 1;
    else if (op < 0x40 && (op & 7) == 5) imm = z;
    else if (op == 0x68 || op == 0x69 || op == 0x81 || op == 0xa9 || op == 0xc7) imm = z;
    else if (op == 0x6a || op == 0x6b || (op >= 0x70 && op <= 0x7f) || op == 0x80 || op == 0x83 || op == 0xa8 ||
             (op >= 0xb0 && op <= 0xb7) || op == 0xc0 || op == 0xc1 || op == 0xc6 || op == 0xcd ||
             (op >= 0xe0 && op <= 0xe7) || op == 0xeb) imm = 1;
    else if (op >= 0xa0 && op <= 0xa3) imm = p67 ? 4 : 8;
    else if (op >= 0xb8 && op <= 0xbf) imm = (rex & 8) ? 8 : z;
    else if (op == 0xc2 || op == 0xca) imm = 2;
    else if (op == 0xc8) imm = 3;
    else if (op == 0xe8 || op == 0xe9) imm = 4;
    else if (op == 0xf6 && reg < 2) imm = 1;
    else if (op == 0xf7 && reg < 2) imm = z;
    if (modrm) i += mlen(p + i);
    i += imm;
    return i <= avail ? (int)i : -1;
}

/* ---- images */

typedef struct {
    uint64_t c[NC], insns, bytes, bad, funcs, ffuncs[NC];
} tally;

typedef struct { uint64_t off, end; } range;

static uint64_t uleb(const uint8_t **pp, const uint8_t *end)
{
    uint64_t v = 0; int s = 0;
    while (*pp < end) { uint8_t b = *(*pp)++; v |= (uint64_t)(b & 0x7f) << s; s += 7; if (!(b & 0x80)) break; }
    return v;
}

static int cmp64(const void *a, const void *b)
{
    uint64_t x = *(const uint64_t *)a, y = *(const uint64_t *)b;
    return x < y ? -1 : x > y;
}

static int trace_mode;
typedef struct { FILE *out; int name_funcs; const char *img_short; } sctx;   /* name_funcs: a boundary image */

static int cmprange(const void *a, const void *b)
{
    uint64_t x = ((const range *)a)->off, y = ((const range *)b)->off;
    return x < y ? -1 : x > y;
}

static void func_note(sctx *sc, uint64_t addr, const uint8_t *ptr, const uint64_t fc[NC])
{
    if (!sc->name_funcs) return;
    char buf[256]; int n = 0;
    for (int k = 0; k < NC; k++) if (fc[k]) n += snprintf(buf + n, sizeof buf - n, " %s=%llu", cname[k], (unsigned long long)fc[k]);
    if (!n) return;
    Dl_info d;
    const char *nm = (dladdr(ptr, &d) && d.dli_sname && d.dli_saddr == ptr) ? d.dli_sname : NULL;
    fprintf(sc->out, "F\t%s\t%#llx\t%s\t%s\n", sc->img_short, (unsigned long long)addr, nm ? nm : "?", buf + 1);
}

/* One image: mh is its mach header as mapped; ptr_vm maps a vmaddr to a pointer; le_ptr maps a
 * __LINKEDIT file offset to a pointer. */
typedef const uint8_t *(*vm2ptr)(uint64_t vm, void *ctx);

static void scan_image(sctx *sc, const struct mach_header_64 *mh, vm2ptr vp, vm2ptr lp, void *ctx, tally *t)
{
    const uint8_t *lc = (const uint8_t *)(mh + 1);
    uint64_t text_vm = 0;
    const struct linkedit_data_command *fs = NULL, *dic = NULL;
    const struct section_64 *secs[64]; int ns = 0;
    for (uint32_t k = 0; k < mh->ncmds; k++, lc += ((const struct load_command *)lc)->cmdsize) {
        const struct load_command *l = (const void *)lc;
        if (l->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const void *)lc;
            if (!strncmp(sg->segname, "__TEXT", 16)) text_vm = sg->vmaddr;
            const struct section_64 *s = (const void *)(sg + 1);
            for (uint32_t j = 0; j < sg->nsects && ns < 64; j++)
                if ((s[j].flags & (S_ATTR_PURE_INSTRUCTIONS | S_ATTR_SOME_INSTRUCTIONS)) && s[j].size) secs[ns++] = &s[j];
        } else if (l->cmd == LC_FUNCTION_STARTS) fs = (const void *)lc;
        else if (l->cmd == LC_DATA_IN_CODE) dic = (const void *)lc;
    }
    uint64_t *st = NULL; size_t nst = 0, cap = 0;
    if (fs && fs->datasize) {
        const uint8_t *p = lp(fs->dataoff, ctx), *e = p + fs->datasize;
        uint64_t a = text_vm;
        while (p < e) {
            uint64_t d = uleb(&p, e);
            if (!d) break;
            a += d;
            if (nst == cap) { cap = cap ? cap * 2 : 1024; st = realloc(st, cap * sizeof *st); }
            st[nst++] = a;
        }
    }
    range *dr = NULL; size_t ndr = 0;
    if (dic && dic->datasize) {
        const struct data_in_code_entry *e = (const void *)lp(dic->dataoff, ctx);
        ndr = dic->datasize / sizeof *e;
        dr = malloc((ndr + 1) * sizeof *dr);
        for (size_t k = 0; k < ndr; k++) dr[k].off = text_vm + e[k].offset, dr[k].end = dr[k].off + e[k].length;
        qsort(dr, ndr, sizeof *dr, cmprange);
    }
    for (int s = 0; s < ns; s++) {
        uint64_t lo = secs[s]->addr, hi = lo + secs[s]->size;
        const uint8_t *base = vp(lo, ctx);
        if (!base) continue;
        t->bytes += secs[s]->size;
        /* starts inside this section, plus the section start */
        size_t m = 0;
        uint64_t *ss = malloc((nst + 1) * sizeof *ss);
        ss[m++] = lo;
        for (size_t k = 0; k < nst; k++) if (st[k] > lo && st[k] < hi) ss[m++] = st[k];
        qsort(ss, m, sizeof *ss, cmp64);
        for (size_t f = 0; f < m; f++) {
            uint64_t a = ss[f], e = f + 1 < m ? ss[f + 1] : hi, fc[NC] = {0};
            if (f && a == ss[f - 1]) continue;
            t->funcs++;
            size_t k = 0;
            while (k < ndr && dr[k].end <= a) k++;
            while (a < e) {
                while (k < ndr && dr[k].end <= a) k++;
                if (k < ndr && a >= dr[k].off) { a = dr[k].end; continue; }
                int cls, n = decode(base + (a - lo), (size_t)(hi - a), &cls);
                if (n <= 0) { t->bad++; break; }
                if (trace_mode && !strcmp(secs[s]->sectname, "__text"))
                    printf(trace_mode > 1 ? "%llx %d\n" : "%llx\n", (unsigned long long)(a - lo), cls);
                t->insns++;
                if (cls >= 0) t->c[cls]++, fc[cls]++;
                if (cls == C_LZCNT || cls == C_TZCNT) t->c[C_LZTZ]++, fc[C_LZTZ]++;
                a += n;
            }
            for (int k = 0; k < NC; k++) if (fc[k]) t->ffuncs[k]++;
            func_note(sc, ss[f] - text_vm, base + (ss[f] - lo), fc);
        }
        free(ss);
    }
    free(st);
    free(dr);
}

static void print_tally(FILE *out, const char *tag, const char *path, const tally *t)
{
    if (trace_mode) return;
    fprintf(out, "%s\t%s\t%llu\t%llu\t%llu\t%llu", tag, path, (unsigned long long)t->bytes, (unsigned long long)t->insns,
           (unsigned long long)t->funcs, (unsigned long long)t->bad);
    for (int k = 0; k < NC; k++) fprintf(out, "\t%llu/%llu", (unsigned long long)t->c[k], (unsigned long long)t->ffuncs[k]);
    fprintf(out, "\n");
}

/* ---- files */

typedef struct { const uint8_t *slice; const struct mach_header_64 *mh; } filectx;

static const uint8_t *file_vm(uint64_t vm, void *c)
{
    filectx *f = c;
    const uint8_t *lc = (const uint8_t *)(f->mh + 1);
    for (uint32_t k = 0; k < f->mh->ncmds; k++, lc += ((const struct load_command *)lc)->cmdsize) {
        const struct segment_command_64 *sg = (const void *)lc;
        if (sg->cmd == LC_SEGMENT_64 && vm >= sg->vmaddr && vm < sg->vmaddr + sg->filesize)
            return f->slice + sg->fileoff + (vm - sg->vmaddr);
    }
    return NULL;
}
static const uint8_t *file_le(uint64_t off, void *c) { return ((filectx *)c)->slice + off; }

static int scan_file(const char *path, tally *tot)
{
    int fd = open(path, O_RDONLY);
    if (fd < 0) { printf("E\t%s\topen\n", path); return 1; }
    struct stat sb;
    fstat(fd, &sb);
    const uint8_t *m = mmap(NULL, sb.st_size, PROT_READ, MAP_PRIVATE, fd, 0);
    close(fd);
    if (m == MAP_FAILED) { printf("E\t%s\tmmap\n", path); return 1; }
    const uint8_t *slice = NULL;
    uint32_t magic = *(const uint32_t *)m;
    if (magic == FAT_CIGAM || magic == FAT_MAGIC) {
        const struct fat_header *fh = (const void *)m;
        const struct fat_arch *fa = (const void *)(fh + 1);
        uint32_t n = OSSwapBigToHostInt32(fh->nfat_arch);
        for (uint32_t k = 0; k < n; k++)
            if ((cpu_type_t)OSSwapBigToHostInt32(fa[k].cputype) == CPU_TYPE_X86_64 && (!slice ||
                (OSSwapBigToHostInt32(fa[k].cpusubtype) & ~CPU_SUBTYPE_MASK) == CPU_SUBTYPE_X86_64_ALL))
                slice = m + OSSwapBigToHostInt32(fa[k].offset);
    } else if (magic == MH_MAGIC_64) slice = m;
    if (!slice || ((const struct mach_header_64 *)slice)->cputype != CPU_TYPE_X86_64) {
        printf("E\t%s\tno x86_64 slice\n", path);
        munmap((void *)m, sb.st_size);
        return 1;
    }
    filectx f = {slice, (const void *)slice};
    tally t = {0};
    const char *b = strrchr(path, '/');
    sctx sc = {stdout, 0, b ? b + 1 : path};
    scan_image(&sc, f.mh, file_vm, file_le, &f, &t);
    print_tally(stdout, "I", path, &t);
    for (int k = 0; k < NC; k++) tot->c[k] += t.c[k], tot->ffuncs[k] += t.ffuncs[k];
    tot->insns += t.insns, tot->bytes += t.bytes, tot->bad += t.bad, tot->funcs += t.funcs;
    munmap((void *)m, sb.st_size);
    return 0;
}

/* ---- the live dyld shared cache */

typedef struct {
    uint64_t version, loadAddressUnslid, textSegmentSize;
    uuid_t dylibUuid;
    const char *path;
    uint64_t textSegmentOffset;
} dsc_text_info;
extern int dyld_shared_cache_iterate_text(const uuid_t cacheUuid, void (^callback)(const dsc_text_info *info));
extern bool _dyld_get_shared_cache_uuid(uuid_t uuid);
extern const void *_dyld_get_shared_cache_range(size_t *length);

typedef struct { intptr_t slide; uint64_t le_vm, le_off; } memctx;
static const uint8_t *mem_vm(uint64_t vm, void *c) { return (const uint8_t *)(uintptr_t)(vm + ((memctx *)c)->slide); }
static const uint8_t *mem_le(uint64_t off, void *c)
{
    memctx *m = c;
    return (const uint8_t *)(uintptr_t)(m->le_vm + m->slide + (off - m->le_off));
}

static char **blist; static size_t nblist;

static bool in_list(const char *p)
{
    for (size_t k = 0; k < nblist; k++) if (!strcmp(blist[k], p)) return true;
    return false;
}

typedef struct { const char *path; const struct mach_header_64 *mh; char *buf; size_t len; tally t; bool b; } job;
static job *jobs; static size_t njobs, next_job;
static pthread_mutex_t job_lock = PTHREAD_MUTEX_INITIALIZER;

static void *worker(void *arg)
{
    (void)arg;
    for (;;) {
        pthread_mutex_lock(&job_lock);
        size_t n = next_job++;
        pthread_mutex_unlock(&job_lock);
        if (n >= njobs) return NULL;
        job *j = &jobs[n];
        const struct mach_header_64 *mh = j->mh;
        memctx m = {0};
        const uint8_t *lc = (const uint8_t *)(mh + 1);
        uint64_t text_vm = 0;
        for (uint32_t k = 0; k < mh->ncmds; k++, lc += ((const struct load_command *)lc)->cmdsize) {
            const struct segment_command_64 *sg = (const void *)lc;
            if (sg->cmd != LC_SEGMENT_64) continue;
            if (!strncmp(sg->segname, "__TEXT", 16)) text_vm = sg->vmaddr;
            if (!strncmp(sg->segname, "__LINKEDIT", 16)) m.le_vm = sg->vmaddr, m.le_off = sg->fileoff;
        }
        m.slide = (intptr_t)((uint64_t)(uintptr_t)mh - text_vm);
        FILE *o = open_memstream(&j->buf, &j->len);
        const char *s = strrchr(j->path, '/');
        sctx sc = {o, j->b, s ? s + 1 : j->path};
        scan_image(&sc, mh, mem_vm, mem_le, &m, &j->t);
        bool flag = false;
        for (int k = 0; k < NC; k++) flag |= j->t.c[k] != 0;
        if (j->b || flag) print_tally(o, j->b ? "B" : "I", j->path, &j->t);
        fclose(o);
    }
}

static void add(tally *a, const tally *t)
{
    for (int k = 0; k < NC; k++) a->c[k] += t->c[k], a->ffuncs[k] += t->ffuncs[k];
    a->insns += t->insns, a->bytes += t->bytes, a->bad += t->bad, a->funcs += t->funcs;
}

static int scan_cache(int nthreads)
{
    uuid_t u;
    size_t len = 0;
    const uint8_t *base = _dyld_get_shared_cache_range(&len);
    if (!base || !_dyld_get_shared_cache_uuid(u)) { printf("E\tno dyld shared cache\n"); return 1; }
    uint32_t mapoff = *(const uint32_t *)(base + 16);
    uint64_t unslid = *(const uint64_t *)(base + mapoff);
    intptr_t slide = (intptr_t)((uint64_t)(uintptr_t)base - unslid);
    printf("C\t%.16s\t%zu\tthreads=%d\n", (const char *)base, len, nthreads);
    for (size_t k = 0; k < nblist; k++)
        if (!strncmp(blist[k], "/System/", 8) || !strncmp(blist[k], "/usr/lib/", 9)) dlopen(blist[k], RTLD_LAZY | RTLD_LOCAL);
    __block size_t cap = 0;
    __block unsigned nskip = 0;
    dyld_shared_cache_iterate_text(u, ^(const dsc_text_info *in) {
        const struct mach_header_64 *mh = (const void *)(uintptr_t)(in->loadAddressUnslid + slide);
        if ((const uint8_t *)mh < base || (const uint8_t *)mh >= base + len || mh->magic != MH_MAGIC_64 ||
            mh->cputype != CPU_TYPE_X86_64) { nskip++; return; }
        if (njobs == cap) { cap = cap ? cap * 2 : 4096; jobs = realloc(jobs, cap * sizeof *jobs); }
        jobs[njobs] = (job){strdup(in->path), mh, NULL, 0, {{0}}, in_list(in->path)};
        njobs++;
    });
    pthread_t th[16];
    if (nthreads < 1) nthreads = 1;
    if (nthreads > 16) nthreads = 16;
    for (int k = 0; k < nthreads; k++) pthread_create(&th[k], NULL, worker, NULL);
    for (int k = 0; k < nthreads; k++) pthread_join(th[k], NULL);
    tally all = {0}, bnd = {0};
    unsigned nb = 0;
    for (size_t k = 0; k < njobs; k++) {
        fwrite(jobs[k].buf, 1, jobs[k].len, stdout);
        free(jobs[k].buf);
        add(&all, &jobs[k].t);
        if (jobs[k].b) add(&bnd, &jobs[k].t), nb++;
    }
    char tag[96];
    snprintf(tag, sizeof tag, "TOTAL-CACHE images=%zu skipped=%u", njobs, nskip);
    print_tally(stdout, "T", tag, &all);
    snprintf(tag, sizeof tag, "TOTAL-BOUNDARY images=%u of %zu listed", nb, nblist);
    print_tally(stdout, "T", tag, &bnd);
    return 0;
}

int main(int argc, char **argv)
{
    int i = 1;
    if (i + 1 < argc && !strcmp(argv[i], "-list")) {
        FILE *f = fopen(argv[i + 1], "r");
        char line[1100];
        while (f && fgets(line, sizeof line, f)) {
            line[strcspn(line, "\n")] = 0;
            if (!*line) continue;
            blist = realloc(blist, (nblist + 1) * sizeof *blist);
            blist[nblist++] = strdup(line);
        }
        if (f) fclose(f);
        i += 2;
    }
    if (i < argc && !strcmp(argv[i], "-cache")) {
        printf("H\ttag\tpath\tcode_bytes\tinsns\tfuncs\tdesync");
        for (int k = 0; k < NC; k++) printf("\t%s(insns/funcs)", cname[k]);
        printf("\n");
        int nc = 1; size_t sz = sizeof nc;
        sysctlbyname("hw.activecpu", &nc, &sz, NULL, 0);
        return scan_cache(nc);
    }
    if (i + 1 < argc && (!strcmp(argv[i], "-trace") || !strcmp(argv[i], "-tracec"))) { trace_mode = argv[i][6] ? 2 : 1; tally t = {0}; return scan_file(argv[i + 1], &t); }
    if (i < argc && !strcmp(argv[i], "-files")) {
        tally tot = {0};
        int rc = 0;
        for (i++; i < argc; i++) rc |= scan_file(argv[i], &tot);
        print_tally(stdout, "T", "TOTAL-FILES", &tot);
        return rc;
    }
    fprintf(stderr, "usage: %s [-list FILE] -cache | -files PATH... | -trace PATH\n", argv[0]);
    return 2;
}
