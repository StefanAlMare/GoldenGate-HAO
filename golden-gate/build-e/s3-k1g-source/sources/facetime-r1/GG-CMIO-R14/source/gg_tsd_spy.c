/* GG-CMIO-R14 — spion TSD. DOAR proba privată (DYLD_INSERT_LIBRARIES în procesul de probă); nu se instalează nicăieri.
 * Înregistrează fiecare pthread_key_create cu destructor (imaginea și offsetul destructorului) și semnalează
 * descărcarea unei imagini cât cheia ei e încă vie (GG-ISS-028: destructor TSD într-o imagine descărcată).
 * Notificările dyld nu apelează API dyld: citesc doar antetul Mach-O din memorie. */
#include <dlfcn.h>
#include <fcntl.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define MAXR 1024
typedef struct { pthread_key_t key; const void *base; uintptr_t off; int live; char img[200]; } rec_t;
static rec_t R[MAXR];
static int NR;
static pthread_mutex_t M = PTHREAD_MUTEX_INITIALIZER;
static int LOGFD = 2;
static volatile int ARMED;

static void lg(const char *fmt, ...) {
    char b[700];
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(b, sizeof b, fmt, ap);
    va_end(ap);
    if (n <= 0) return;
    if (n >= (int)sizeof b) n = (int)sizeof b - 1;
    ssize_t w = write(LOGFD, b, (size_t)n);
    (void)w;
}

static void idinfo(const struct mach_header *mh, char *out, size_t n) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)mh;
    if (h->magic != MH_MAGIC_64) { snprintf(out, n, "magic=%x", h->magic); return; }
    char id[200] = "-", uu[40] = "-";
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmd == LC_ID_DYLIB) {
            const struct dylib_command *d = (const struct dylib_command *)p;
            snprintf(id, sizeof id, "%s", (const char *)p + d->dylib.name.offset);
        } else if (lc->cmd == LC_UUID) {
            const struct uuid_command *u = (const struct uuid_command *)p;
            snprintf(uu, sizeof uu, "%02X%02X%02X%02X", u->uuid[0], u->uuid[1], u->uuid[2], u->uuid[3]);
        }
        p += lc->cmdsize;
    }
    snprintf(out, n, "type=%u uuid=%s id=%s", h->filetype, uu, id);
}

static int gg_key_create(pthread_key_t *k, void (*d)(void *)) {
    int r = pthread_key_create(k, d);
    if (r == 0 && d) {
        Dl_info i;
        memset(&i, 0, sizeof i);
        int ok = dladdr((const void *)d, &i);
        pthread_mutex_lock(&M);
        if (NR < MAXR) {
            rec_t *x = &R[NR++];
            x->key = *k;
            x->base = ok ? i.dli_fbase : NULL;
            x->off = ok ? (uintptr_t)d - (uintptr_t)i.dli_fbase : (uintptr_t)d;
            x->live = 1;
            snprintf(x->img, sizeof x->img, "%s", (ok && i.dli_fname) ? i.dli_fname : "?");
            lg("KEY %lu dtor=%p %s+0x%lx\n", (unsigned long)x->key, (void *)d, x->img, (unsigned long)x->off);
        }
        pthread_mutex_unlock(&M);
    }
    return r;
}

static int gg_key_delete(pthread_key_t k) {
    pthread_mutex_lock(&M);
    for (int i = 0; i < NR; i++)
        if (R[i].live && R[i].key == k) R[i].live = 0;
    pthread_mutex_unlock(&M);
    return pthread_key_delete(k);
}

static void on_add(const struct mach_header *mh, intptr_t sl) {
    (void)sl;
    if (!ARMED) return;
    char b[400];
    idinfo(mh, b, sizeof b);
    lg("ADD    %p %s\n", (const void *)mh, b);
}

static void on_rm(const struct mach_header *mh, intptr_t sl) {
    (void)sl;
    char b[400];
    idinfo(mh, b, sizeof b);
    lg("REMOVE %p %s\n", (const void *)mh, b);
    pthread_mutex_lock(&M);
    for (int i = 0; i < NR; i++)
        if (R[i].live && R[i].base == (const void *)mh)
            lg("  >>> DANGLING: cheia %lu, destructor %s+0x%lx, imaginea se descarcă cu cheia vie\n",
               (unsigned long)R[i].key, R[i].img, (unsigned long)R[i].off);
    pthread_mutex_unlock(&M);
}

struct gg_interpose { const void *replacement; const void *replacee; };
__attribute__((used)) static const struct gg_interpose gg_tuples[] __attribute__((section("__DATA,__interpose"))) = {
    { (const void *)(uintptr_t)gg_key_create, (const void *)(uintptr_t)pthread_key_create },
    { (const void *)(uintptr_t)gg_key_delete, (const void *)(uintptr_t)pthread_key_delete },
};

__attribute__((constructor)) static void spy_init(void) {
    const char *p = getenv("GG_SPY_LOG");
    if (p) {
        int fd = open(p, O_WRONLY | O_CREAT | O_APPEND, 0600);
        if (fd >= 0) LOGFD = fd;
    }
    _dyld_register_func_for_add_image(on_add);
    _dyld_register_func_for_remove_image(on_rm);
    ARMED = 1;
    lg("SPY armat pid=%d\n", (int)getpid());
}
