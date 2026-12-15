// GG-C2 K1za (CORE2, 15.12.2026) — K1z (KeplerHAO-z.m) fără OVLTRACE r1: diagnosticul hărții mici (OvlTrace.m) și-a făcut treaba
//   (R7: harta mică dinamică din Vremea merge, GG-C2-ISS-061 închis), deci nu mai e legat și nu mai e chemat; eticheta variant=K1za.
//   Restul e K1z neschimbat (CPUGUARD r6 MANAGED-SYNC din CpuGuard-z.m).
// GG-C2 K1z (CORE2, 15.12.2026) — K1y (KeplerHAO-y.m) + o singură schimbare: eticheta variant=K1z. Reparația e în CpuGuard-z.m
//   (CPUGUARD r6 MANAGED-SYNC, GG-C2-ISS-061), legată în locul CpuGuard-c2.m; OVLTRACE r1 rămâne pentru confirmarea reparației.
// GG-C2 K1y (CORE2, 15.12.2026) — K1x (KeplerHAO-x.m) + două schimbări, nimic altceva:
//   1. gg_ovltrace_install() (OvlTrace.m, OVLTRACE r1, diagnostic doar în Weather, doar citire) chemată după gg_hao_cpuguard_install();
//   2. eticheta variant=K1y. Captura pcq fără funcții legate / biblioteci dinamice e în Encoder-y.m (GG-C2-ISS-096).
// GG-C2 K1x (CORE2, 15.12.2026) — K1w (KeplerHAO-w.m a0679ed4) + două schimbări, nimic altceva:
//   1. jurnalul: gg_kepler_fprintf trimitea în jurnalul unificat doar primele 24 de linii ale unui proces (limită fără date măsurate,
//      regula Alex 14.12 22:02; în Vremea au apărut exact 25 de linii, deci armarea CPUGUARD și liniile ASTC ale hărții mici lipseau).
//      K1x scrie fiecare mesaj distinct o dată pe proces; o repetare identică (același text) nu se mai scrie. Tabelul ține doar
//      amprentele de 64 de biți ale mesajelor deja scrise și crește cât e nevoie (nicio limită de număr).
//   2. eticheta variant=K1x. Captura de precompilare pentru procesele din sandbox e în Encoder-x.m.
// GG-C2 K1w (CORE2, 14.12.2026) — K1v (KeplerHAO-v.m 3fc6ba0e) + gărzile hărții mari a Vremii (GG-C2-ISS-093 = MBP91 GG-ISS-033) +
//   captura de precompilare pcq3 (GG-C2-ISS-054, în Encoder-w.m). Singurele schimbări față de K1v: după gg_legacy_astc_install() se cheamă
//   gg_hao_texguard_install() (TexGuard.m K1m a5a9f537: textura adâncime/stencil/multisample cerută Shared/Managed → Private, altfel
//   validarea Metal oprește Vremea la schimbarea stratului), gg_hao_dsguard_install() (DSGuard.m K1m 4a878d2a, DSGUARD r4: adâncime și
//   stencil separate → combinat, umbra pass-ului, sincronizarea măștii) și gg_hao_cpuguard_install() (CpuGuard-c2.m, CPUGUARD r3: scrierile
//   CPU în texturi fără mapare CPU și în măștile multisample), ordinea din K1j; eticheta variant=K1w. Toate trei doar NVIDIA, fără Intel.
// GG-C2 K1v (CORE2, UPSTREAM-R1) — K1u (KeplerHAO-u.m 1bc5b65b) + GGLegacyAstc.m (GG-C2-ISS-079: Vremea, VFX nativ, sistemic).
//   Singura schimbare față de K1u: după gg_legacy_texture_install() se cheamă gg_legacy_astc_install(), care face texturile ASTC
//   (RGBA8 decodat de libate la urcare) pe dispozitivul, heap-ul și encoderele blit din imaginea GeForceMTLDriver.
// GG-C2 K1u (CORE2, UPSTREAM-R1) — K1nb (KeplerHAO-nb.m d80f3fad) + GGLegacyTexture.m (GG-C2-ISS-079, sistemic).
//   Singura schimbare față de K1nb: după gg_bufcoh_install() se cheamă gg_legacy_texture_install(), care completează pe clasele de
//   textură GeForce vederea cu swizzle (identitate ⇒ vederea cu 4 argumente; altfel nil) și getterul swizzle, doar unde lipsesc.
// GG-C2N K1nb (CORE2) — K1n (KeplerHAO-n.m 1c88f4c7) + BUFCOH, trecerea R2 aprobată de Alex 13.12 06:26 (GG-C2-ISS-073).
//   Singura schimbare față de K1n: după GG_KEPLER_ARM se cheamă gg_bufcoh_install() din BufCoherence.m (K1f-bc f7029790, neschimbat),
//   exact ca în K1f-bc KeplerHAO.m (a06d0514); dacă modulul e deja instalat de ingress (WindowServer), deleagă acolo.
//   Fără Vremea, TexGuard și fără vreo ramură Intel (ca K1n).
// GG-C2N K1n (CORE2) — derivat din GG-R4 K1f-bc KeplerHAO.m (a06d0514), doar NVIDIA, minimul pentru login:
//   fără preîncărcarea și numărarea driverului grafic integrat al MacBook Pro 9,1, fără Vremea (WeatherRamp/ASTC), TexGuard și BUFCOH
//   (acestea revin numai ca patch punctual, unul câte unul, dacă lipsesc după prima pornire, decizia Alex 18:24).
//   Lowererul de lângă bibliotecă este varianta C2N fără constructor (doar exporturile de framebuffer).
// GG-METAL-KEPLER-R1 — HAO-owned ingress of libGGKeplerFramebuffer.dylib.
// The encoder half (Encoder.m) is the validated R12/E source, byte for byte; it is compiled with the same
// flags as in the E A/B probe of 04.12 (FBFramebuffer* -> GGFramebuffer*). This file only replaces the
// probe's private resolver (ProbeInputs.m): the lowerer is the same D binary (sha256 50d01dad…), opened from
// the directory of this library, and its two exports are accepted only if they come from that exact file.
// Nothing runs at load time. gg_hao_kepler_arm() is called once per process by the identity's graphics
// boundary, before the first device enumeration.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <limits.h>
#include <os/log.h>
#include <os/lock.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define GG_PUBLIC __attribute__((visibility("default")))

typedef id<MTLFunction> (*GGFragmentFn)(id<MTLFunction>,NSUInteger,NSError **);
typedef id<MTLFunction> (*GGVertexFn)(id<MTLFunction>,NSError **);
static GGFragmentFn fragmentFn;
static GGVertexFn vertexFn;

// Same contract as ProbeInputs.m of the validated probe. The encoder is never registered without both.
id<MTLFunction> GGFramebufferFunction(id<MTLFunction> f,NSUInteger n,NSError **e) { return fragmentFn(f,n,e); }
id<MTLFunction> GGFramebufferVertexFunction(id<MTLFunction> f,NSError **e) { return vertexFn(f,e); }

extern int gg_register_lifecycle(void);
extern int gg_kepler_ready(void);
extern unsigned gg_probe_bindings(void);
extern unsigned gg_probe_pipelines(void);
extern int gg_legacy_texture_install(void); // K1u: GGLegacyTexture.m (GG-C2-ISS-079)
extern int gg_legacy_astc_install(void); // K1v: GGLegacyAstc.m (GG-C2-ISS-079, texturi ASTC pe Kepler)
extern int gg_bufcoh_install(void); // K1f-bc: BufCoherence.m, coerența bufferelor Managed pe GPU fără memorie unificată (GG-C2-ISS-073)
extern int gg_hao_texguard_install(void); // K1w: TexGuard.m, descriptorii de textură refuzați de driver (GG-C2-ISS-093)
extern int gg_hao_dsguard_install(void); // K1w: DSGuard.m, adâncime/stencil separate → combinat pe GPU fără familia Apple (GG-C2-ISS-093)
extern int gg_hao_cpuguard_install(void); // K1w: CpuGuard-c2.m, accesul CPU la texturi fără mapare CPU și la măștile multisample (GG-C2-ISS-093)

// Diagnostics of the encoder (its fprintf(stderr,…) lines, see kepler_log.h) keep going to stderr, as in
// the probe; the first 24 lines of a process are also written to the unified log, public, so that a
// physical run can be read with `log show`. No file, no allocation beyond the line buffer.
// K1x: fiecare mesaj distinct o dată (amprenta FNV-1a a textului), tabel cu adresare deschisă, dublat la jumătate plin.
static os_unfair_lock ggLogLock=OS_UNFAIR_LOCK_INIT;
static uint64_t *ggLogSeen; static size_t ggLogCap, ggLogCount;
static int gg_log_first(const char *line) {
    uint64_t h=1469598103934665603ULL;
    for (const unsigned char *p=(const unsigned char *)line; *p; p++) { h^=*p; h*=1099511628211ULL; }
    if (!h) h=1;                                        // 0 marchează locul liber
    int first=1;
    os_unfair_lock_lock(&ggLogLock);
    if (ggLogCount*2>=ggLogCap) {
        size_t nc=ggLogCap ? ggLogCap*2 : 256; uint64_t *n=calloc(nc,sizeof *n);
        if (n) {
            for (size_t i=0;i<ggLogCap;i++) if (ggLogSeen[i]) { size_t j=ggLogSeen[i]&(nc-1); while (n[j]) j=(j+1)&(nc-1); n[j]=ggLogSeen[i]; }
            free(ggLogSeen); ggLogSeen=n; ggLogCap=nc;
        }
    }
    if (ggLogCount<ggLogCap) {                          // fără memorie pentru tabel: mesajul se scrie (nu se pierde nimic)
        size_t j=h&(ggLogCap-1);
        while (ggLogSeen[j] && ggLogSeen[j]!=h) j=(j+1)&(ggLogCap-1);
        if (ggLogSeen[j]) first=0; else { ggLogSeen[j]=h; ggLogCount++; }
    }
    os_unfair_lock_unlock(&ggLogLock);
    return first;
}
GG_PUBLIC int gg_kepler_fprintf(FILE *stream,const char *fmt,...) {
    char line[256];
    va_list ap; va_start(ap,fmt); int n=vsnprintf(line,sizeof line,fmt,ap); va_end(ap);
    if (stream) fputs(line,stream);
    size_t len=strlen(line); if (len && line[len-1]=='\n') line[len-1]=0;
    if (gg_log_first(line)) os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"GG_E_KEPLER %{public}s",line);   // K1x
    return n;
}

static bool fileOK(const char *path,struct stat *out) {
    struct stat st;
    if (lstat(path,&st)!=0 || !S_ISREG(st.st_mode) || (st.st_mode & 022)!=0 ||
        !(st.st_uid==0 || st.st_uid==geteuid()) || st.st_size<=0 || st.st_size>8*1024*1024) return false;
    if (out) *out=st;
    return true;
}
static bool fromFile(const void *sym,const struct stat *expected) {
    Dl_info info={0}; struct stat actual;
    return sym && dladdr(sym,&info) && info.dli_fname && stat(info.dli_fname,&actual)==0 &&
           actual.st_dev==expected->st_dev && actual.st_ino==expected->st_ino;
}

static _Atomic int ggArmState; // 0 none, 1 busy, 2 armed, <0 refused
GG_PUBLIC int gg_hao_kepler_arm(const char *dir) {
    int expected=0;
    if (!atomic_compare_exchange_strong(&ggArmState,&expected,1)) return atomic_load(&ggArmState)==2 ? 0 : 1;
    int result=0;
    @autoreleasepool {
        char path[PATH_MAX]; struct stat st;
        if (!dir || snprintf(path,sizeof path,"%s/libmetal-framebuffer.dylib",dir)>=(int)sizeof path || !fileOK(path,&st)) {
            result=2;
        } else {
            void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
            void *frag=h ? dlsym(h,"FBFramebufferFunction") : NULL, *vert=h ? dlsym(h,"FBFramebufferVertexFunction") : NULL;
            if (!h) { gg_kepler_fprintf(stderr,"GG_KEPLER_LOWERER_OPEN_FAILED %s\n",dlerror()); result=3; }
            else if (!fromFile(frag,&st) || !fromFile(vert,&st)) result=4;
            else {
                fragmentFn=(GGFragmentFn)frag; vertexFn=(GGVertexFn)vert;
                if (!gg_register_lifecycle()) result=5;
            }
        }
    }
    gg_kepler_fprintf(stderr,"GG_KEPLER_ARM result=%d lowerer=%d lifecycle=%d ready=%d variant=K1za\n",
                      result,fragmentFn!=NULL,result==0,gg_kepler_ready());
    gg_bufcoh_install(); // K1f-bc: toate procesele armate, doar pe GPU fără memorie unificată; deleagă dacă modulul e deja în ingress
    gg_legacy_texture_install(); // K1u: vederile de textură cu swizzle pe driverul Kepler (GG-C2-ISS-079), toate procesele armate
    gg_legacy_astc_install(); // K1v: texturile ASTC pe driverul Kepler (GG-C2-ISS-079), toate procesele armate, după vederile K1u
    gg_hao_texguard_install(); // K1w: toate procesele armate, doar descriptorii pe care driverul i-ar refuza (după ASTC, ca în K1j)
    gg_hao_dsguard_install(); // K1w: toate procesele armate, doar adâncime/stencil separate pe GPU fără familia Apple
    gg_hao_cpuguard_install(); // K1w: toate procesele armate, doar replaceRegion/getBytes pe texturi fără mapare CPU sau multisample
    atomic_store(&ggArmState,result==0 ? 2 : -result);
    return result;
}
GG_PUBLIC int gg_hao_kepler_state(void) { return atomic_load(&ggArmState); }
GG_PUBLIC unsigned gg_hao_kepler_pipelines(void) { return gg_probe_pipelines(); }
GG_PUBLIC unsigned gg_hao_kepler_bindings(void) { return gg_probe_bindings(); }
GG_PUBLIC int gg_hao_kepler_ready(void) { return gg_kepler_ready(); }
