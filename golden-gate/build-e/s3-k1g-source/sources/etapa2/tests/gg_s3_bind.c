/* GG-S3-Calificare (09.12.2026, GG-ISS-028/043) — program de măsură r2 = gg_garda_bind.c c1c4748d (GG-S2-Garda r1) + UUID-ul
 * cache-ului mapat (_dyld_get_shared_cache_uuid), ca să se vadă dacă procesul rulează pe cache-ul candidat S3 încărcat privat
 * (DYLD_SHARED_REGION=private, DYLD_SHARED_CACHE_DIR) sau pe cel instalat. DOAR CITIRE (nu creează nicio cheie, nu scrie nimic).
 * Textul original r1:
 * Întrebarea: în sistemul instalat (S2), unde ajunge legarea lui pthread_key_create a unei imagini din afara cache-ului
 * (cum e driverul GL GeForceGLDriver, care o importă din libSystem)? Garda GG-LEGACY-GL-TSD-GUARD r4 presupune că ajunge
 * prin trie-ul lui libsystem_pthread DIN CACHE la adaptorul S2. Raportul cmio din 22:10:12 arată însă libsystem_pthread
 * încărcat la 0x10cd44000, în afara cache-ului (0x7ff80db4d000…): atunci trie-ul din cache nu e consultat deloc.
 * Tipărește: 1) imaginile încărcate din afara cache-ului (cale, UUID), 2) unde se leagă importurile pthread_key_create /
 * pthread_key_delete / pthread_self ale acestui program și ce dau dlsym pe libSystem.B, libsystem_pthread și RTLD_DEFAULT,
 * 3) martorul: după dlopen(Metal), unde duce dlsym(Metal, MTLCreateSystemDefaultDevice) (redirecționarea R6E/S2 a lui Metal,
 * cu ținta tot în cache). Adresele din cache se dau și nealunecate (ca în dyld_shared_cache_x86_64.map).
 * Același cod se compilează de două ori: chained fixups (macOS 13+) și legarea clasică prin opcode-uri (ca driverele PSP). */
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <uuid/uuid.h>

/* privat (mach-o/dyld_priv.h), exportat de libdyld; nu e declarat în SDK-ul public */
extern bool _dyld_get_shared_cache_uuid(uuid_t uuid);

typedef int (*kc_t)(pthread_key_t *, void (*)(void *));
typedef int (*kd_t)(pthread_key_t);
typedef pthread_t (*ps_t)(void);
static uintptr_t CB, SLIDE;
static size_t CL;

static int in_cache(uintptr_t p) { return CL && p >= CB && p < CB + CL; }

static void uuid_of(const struct mach_header *mh, char *out, size_t n) {
    snprintf(out, n, "?");
    if (!mh || mh->magic != MH_MAGIC_64) return;
    const uint8_t *c = (const uint8_t *)mh + sizeof(struct mach_header_64);
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)c;
        if (lc->cmd == LC_UUID) {
            const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
            snprintf(out, n, "%02X%02X%02X%02X-%02X%02X-%02X%02X-%02X%02X-%02X%02X%02X%02X%02X%02X", u[0], u[1], u[2], u[3],
                     u[4], u[5], u[6], u[7], u[8], u[9], u[10], u[11], u[12], u[13], u[14], u[15]);
            return;
        }
        c += lc->cmdsize;
    }
}

static void where(const char *what, const void *p) {
    Dl_info d;
    memset(&d, 0, sizeof d);
    uintptr_t a = (uintptr_t)p;
    int ok = p && dladdr(p, &d);
    char loc[64];
    if (!p) snprintf(loc, sizeof loc, "NULL");
    else if (in_cache(a)) snprintf(loc, sizeof loc, "în cache, nealunecat %#lx", (unsigned long)(a - SLIDE));
    else snprintf(loc, sizeof loc, "ÎN AFARA cache-ului");
    printf("GG_BW %-46s %#14lx | %s | %s+%#lx | %s\n", what, (unsigned long)a, ok && d.dli_fname ? d.dli_fname : "?",
           ok && d.dli_sname ? d.dli_sname : "?", ok && d.dli_fbase ? (unsigned long)(a - (uintptr_t)d.dli_fbase) : 0UL, loc);
}

static void images(const char *when) {
    uint32_t n = _dyld_image_count();
    int out = 0;
    for (uint32_t i = 0; i < n; i++) {
        const struct mach_header *mh = _dyld_get_image_header(i);
        if (!mh) continue;
        if ((mh->flags & 0x80000000u /* MH_DYLIB_IN_CACHE */) || in_cache((uintptr_t)mh)) continue;
        char u[40];
        uuid_of(mh, u, sizeof u);
        printf("GG_BW_IMG %s | %#14lx | %s | %s\n", when, (unsigned long)(uintptr_t)mh, _dyld_get_image_name(i), u);
        out++;
    }
    printf("GG_BW_IMGS %s: %u imagini încărcate, %d din afara cache-ului\n", when, n, out);
}

static void lib(const char *path) {
    void *h = dlopen(path, RTLD_NOW | RTLD_NOLOAD);
    const struct mach_header *mh = NULL;
    for (uint32_t i = 0; h && i < _dyld_image_count(); i++)
        if (!strcmp(_dyld_get_image_name(i), path)) { mh = _dyld_get_image_header(i); break; }
    char u[40];
    uuid_of(mh, u, sizeof u);
    printf("GG_BW_LIB %-46s %s | %#14lx | uuid %s\n", path, !h ? "neîncărcată" : !mh ? "încărcată, antet negăsit"
           : in_cache((uintptr_t)mh) ? "DIN CACHE" : "DE PE DISC (în afara cache-ului)", (unsigned long)(uintptr_t)mh, u);
}

int main(int argc, char **argv) {
    const void *(*range)(size_t *) = (const void *(*)(size_t *))dlsym(RTLD_DEFAULT, "_dyld_get_shared_cache_range");
    const char *(*cpath)(void) = (const char *(*)(void))dlsym(RTLD_DEFAULT, "dyld_shared_cache_file_path");
    bool (*ovr)(void) = (bool (*)(void))dlsym(RTLD_DEFAULT, "dyld_shared_cache_some_image_overridden");
    CB = range ? (uintptr_t)range(&CL) : 0;
    if (CB) { /* alunecarea = baza reală − adresa primei mapări din antet */
        uint32_t mo = *(const uint32_t *)(CB + 16);
        SLIDE = CB - (uintptr_t)*(const uint64_t *)(CB + mo);
    }
    printf("GG_BW cache %#lx..%#lx alunecare %#lx | fișier %s | some_image_overridden %s\n", (unsigned long)CB,
           (unsigned long)(CB + CL), (unsigned long)SLIDE, cpath && cpath() ? cpath() : "?", ovr ? (ovr() ? "DA" : "nu") : "?");
    uuid_t cu;
    memset(cu, 0, sizeof cu);
    if (_dyld_get_shared_cache_uuid(cu))
        printf("GG_BW_CACHE_UUID %02X%02X%02X%02X-%02X%02X-%02X%02X-%02X%02X-%02X%02X%02X%02X%02X%02X\n", cu[0], cu[1], cu[2], cu[3],
               cu[4], cu[5], cu[6], cu[7], cu[8], cu[9], cu[10], cu[11], cu[12], cu[13], cu[14], cu[15]);
    else
        printf("GG_BW_CACHE_UUID niciunul\n");
    lib("/usr/lib/libSystem.B.dylib");
    lib("/usr/lib/system/libsystem_pthread.dylib");
    lib("/usr/lib/system/libsystem_kernel.dylib");
    lib("/usr/lib/system/libsystem_platform.dylib");
    lib("/usr/lib/system/libsystem_c.dylib");
    volatile kc_t kc = pthread_key_create; /* adresa legată pentru importul acestei imagini (prin libSystem) */
    volatile kd_t kd = pthread_key_delete;
    volatile ps_t ps = pthread_self;
    where("import pthread_key_create (legarea programului)", (const void *)kc);
    where("import pthread_key_delete (legarea programului)", (const void *)kd);
    where("import pthread_self (martor, neredirecționat)", (const void *)ps);
    void *hs = dlopen("/usr/lib/libSystem.B.dylib", RTLD_NOW | RTLD_NOLOAD);
    void *hp = dlopen("/usr/lib/system/libsystem_pthread.dylib", RTLD_NOW | RTLD_NOLOAD);
    where("dlsym(libSystem.B, pthread_key_create)", hs ? dlsym(hs, "pthread_key_create") : NULL);
    where("dlsym(libsystem_pthread, pthread_key_create)", hp ? dlsym(hp, "pthread_key_create") : NULL);
    where("dlsym(RTLD_DEFAULT, pthread_key_create)", dlsym(RTLD_DEFAULT, "pthread_key_create"));
    where("dlsym(RTLD_DEFAULT, gg_glpin_pthread_key_create)", dlsym(RTLD_DEFAULT, "gg_glpin_pthread_key_create"));
    images("start");
    if (argc > 1 && !strcmp(argv[1], "gl")) {
        void *m = dlopen("/System/Library/Frameworks/Metal.framework/Metal", RTLD_NOW);
        void *g = dlopen("/System/Library/Frameworks/OpenGL.framework/OpenGL", RTLD_NOW);
        where("martor: dlsym(Metal, MTLCreateSystemDefaultDevice)", m ? dlsym(m, "MTLCreateSystemDefaultDevice") : NULL);
        where("martor: dlsym(Metal, MTLCopyAllDevices)", m ? dlsym(m, "MTLCopyAllDevices") : NULL);
        where("martor: dlsym(Metal, MTLCopyAllDevicesWithObserver)", m ? dlsym(m, "MTLCopyAllDevicesWithObserver") : NULL);
        printf("GG_BW OpenGL %s\n", g ? "încărcat" : dlerror());
        lib("/System/Library/Frameworks/Metal.framework/Versions/A/Metal");
        lib("/System/Library/Frameworks/OpenGL.framework/Versions/A/OpenGL");
        images("după Metal+OpenGL");
    }
    printf("GG_BW_END\n");
    return 0;
}
