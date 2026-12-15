// GG-METAL-KEPLER-R1 — HAO-owned ingress of libGGKeplerFramebuffer.dylib. K1m (11.12, GG-ISS-070): + gg_hao_menuguard_install(). K1n (11.12, GG-ISS-069): + gg_hao_air_i16_install(). K1o (14.12, GG-ISS-079): + gg_hao_archguard_install().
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
extern int gg_hao_weather_ramp_install(int force); // K1d (GG-VREME): WeatherRamp.m
extern int gg_hao_texguard_install(void); // K1f (GG-R4): TexGuard.m, garda de descriptori (GG-ISS-033)
extern int gg_bufcoh_install(void); // K1f (GG-R4): BufCoherence.m, coerența bufferelor Managed pe GPU fără memorie unificată (GG-ISS-035)
extern int gg_hao_dsguard_install(void); // K1f-ds (GG-VREME-R2): DSGuard.m, adâncime/stencil separate → combinat pe GPU fără familia Apple (GG-ISS-033)
extern int gg_hao_cpuguard_install(void); // K1f-ds4 (GG-VREME-R3): CpuGuard.m, accesul CPU la texturi fără mapare CPU (Private/purgeable golite) pe GPU fără memorie unificată
extern int gg_hao_air_i16_install(void); // K1n (GG-ISS-069): AirI16.mm r1 (GG-KEPLER-AIR-I16, calificat pe Core 2 K1j), coordonatele ushort ale texturilor legalizate pentru Kepler
extern int gg_hao_archguard_install(void); // K1o (GG-ISS-079): ArchiveGuard.m, garda G6 a arhivelor Metal: drumurile spre +[MTLLoader sliceIDForDevice:…] pe care G5 nu le acoperă (doar predicatul abortului)
extern int gg_hao_menuguard_install(void); // K1m (GG-ISS-070): MenuGuard.m, sesiunea de meniu fără fereastră pe ecran se închide (toate procesele AppKit armate)
extern unsigned gg_probe_bindings(void);
extern unsigned gg_probe_pipelines(void);

// Diagnostics of the encoder (its fprintf(stderr,…) lines, see kepler_log.h) keep going to stderr, as in
// the probe; the first 24 lines of a process are also written to the unified log, public, so that a
// physical run can be read with `log show`. No file, no allocation beyond the line buffer.
static _Atomic unsigned ggKeplerLogLines;
GG_PUBLIC int gg_kepler_fprintf(FILE *stream,const char *fmt,...) {
    char line[256];
    va_list ap; va_start(ap,fmt); int n=vsnprintf(line,sizeof line,fmt,ap); va_end(ap);
    if (stream) fputs(line,stream);
    if (atomic_fetch_add_explicit(&ggKeplerLogLines,1,memory_order_relaxed)<24) {
        size_t len=strlen(line); if (len && line[len-1]=='\n') line[len-1]=0;
        os_log_with_type(OS_LOG_DEFAULT,OS_LOG_TYPE_DEFAULT,"GG_E_KEPLER %{public}s",line);
    }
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

// K1c (GG-ICON-PERSISTENCE-R1). History: K1 refused to arm when MTLIGAccelDevice was already loaded (result 6);
// K1b armed but put back every MTLIGAccelDevice method the D lowerer replaced. Physical evidence (Proba-K1b
// 03:25, Diagnostic-Icoane 04:04): the Intel oracle is 0/4 in every arm, g2 included, with no compiler error —
// HD 4000 compiles framebuffer-fetch pipelines and draws them wrong — and after a restart iconservicesagent
// arms with intel_present=0 and then builds its pipelines on AppleIntelHD4000GraphicsMTLDriver. The D lowerer's
// load-time initializer (_install, disassembled) is the Intel half of the validated design: under objc_sync on
// MTLIGAccelDevice and an associated-object guard it hooks the pipeline-creation methods (which chain its encoder,
// command and buffer hooks); NSClassFromString is its only lookup, so when Intel is not loaded yet it installs
// nothing, ever. K1c therefore (a) loads the HD 4000 Metal driver image first when its class is not yet present
// — the same image Metal loads at device enumeration, the order the probe reproduces with GG_K1_PRELOAD_INTEL —
// and (b) leaves the lowerer's Intel hooks in place. Encoder.m keeps NVMTLDevice only. Methods are only counted
// (intel_hooked / intel_added), never changed by this file. GG_KEPLER_NO_INTEL_PRELOAD=1 (probe only) skips (a).
#define GG_INTEL_DRIVER "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"
typedef struct { SEL sel; IMP imp; } GGSaved;
typedef struct { Class cls; GGSaved *m; unsigned n; } GGSnapshot;
static void ggSnap(Class c,GGSnapshot *s) {
    s->cls=c; s->m=NULL; s->n=0; if (!c) return;
    unsigned n=0; Method *l=class_copyMethodList(c,&n);
    if (n) { s->m=calloc(n,sizeof(GGSaved)); if (s->m) { for (unsigned i=0;i<n;i++) { s->m[i].sel=method_getName(l[i]); s->m[i].imp=method_getImplementation(l[i]); } s->n=n; } }
    free(l);
}
// Counts what the lowerer changed (hooked) or added since the snapshot. Read only.
static void ggCount(const GGSnapshot *s,unsigned *hooked,unsigned *added) {
    if (!s->cls) return;
    unsigned n=0; Method *l=class_copyMethodList(s->cls,&n);
    for (unsigned i=0;i<n;i++) {
        SEL sel=method_getName(l[i]); bool found=false;
        for (unsigned j=0;j<s->n;j++) if (s->m[j].sel==sel) { found=true; if (s->m[j].imp!=method_getImplementation(l[i])) (*hooked)++; break; }
        if (!found) (*added)++;
    }
    free(l);
}

static _Atomic int ggArmState; // 0 none, 1 busy, 2 armed, <0 refused
GG_PUBLIC int gg_hao_kepler_arm(const char *dir) {
    int expected=0;
    if (!atomic_compare_exchange_strong(&ggArmState,&expected,1)) return atomic_load(&ggArmState)==2 ? 0 : 1;
    int result=0; unsigned hooked=0,added=0; int intel=0,preloaded=0;
    @autoreleasepool {
        char path[PATH_MAX]; struct stat st;
        if (!dir || snprintf(path,sizeof path,"%s/libmetal-framebuffer.dylib",dir)>=(int)sizeof path || !fileOK(path,&st)) {
            result=2;
        } else {
            Class ic=objc_lookUpClass("MTLIGAccelDevice");
            if (!ic && !getenv("GG_KEPLER_NO_INTEL_PRELOAD") && access(GG_INTEL_DRIVER,R_OK)==0) {
                preloaded=dlopen(GG_INTEL_DRIVER,RTLD_NOW|RTLD_GLOBAL)!=NULL;
                ic=objc_lookUpClass("MTLIGAccelDevice");
            }
            intel=ic!=Nil;
            GGSnapshot si={0},sc={0}; ggSnap(ic,&si); ggSnap(ic ? object_getClass((id)ic) : Nil,&sc);
            void *h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
            ggCount(&si,&hooked,&added); ggCount(&sc,&hooked,&added);
            free(si.m); free(sc.m);
            void *frag=h ? dlsym(h,"FBFramebufferFunction") : NULL, *vert=h ? dlsym(h,"FBFramebufferVertexFunction") : NULL;
            if (!h) { gg_kepler_fprintf(stderr,"GG_KEPLER_LOWERER_OPEN_FAILED %s\n",dlerror()); result=3; }
            else if (!fromFile(frag,&st) || !fromFile(vert,&st)) result=4;
            else {
                fragmentFn=(GGFragmentFn)frag; vertexFn=(GGVertexFn)vert;
                if (!gg_register_lifecycle()) result=5;
            }
        }
    }
    gg_kepler_fprintf(stderr,"GG_KEPLER_ARM result=%d lowerer=%d lifecycle=%d ready=%d intel_present=%d intel_preloaded=%d intel_hooked=%u intel_added=%u\n",
                      result,fragmentFn!=NULL,result==0,gg_kepler_ready(),intel,preloaded,hooked,added);
    gg_hao_weather_ramp_install(2); // K1g: toate procesele armate (vederile K1g-a, ASTC K1g-b), doar pe UUID-urile exacte ale driverelor; după K1c
    gg_hao_texguard_install(); // K1f: toate procesele armate, doar pe ruta refuzată de driver, după K1e neschimbat
    gg_bufcoh_install(); // K1f: toate procesele armate, doar pe GPU fără memorie unificată; dacă modulul e deja în altă imagine (ingress), deleagă
    gg_hao_dsguard_install(); // K1f-ds: toate procesele armate, doar descriptorii pe care Metal i-ar refuza pe GPU fără familia Apple
    gg_hao_cpuguard_install(); // K1f-ds4: toate procesele armate, doar replaceRegion/getBytes pe texturi fără mapare CPU (altfel scriere/citire la adresa 0 în driver)
    gg_hao_menuguard_install(); // K1m: toate procesele armate; doar AppKit; nu atinge niciodată un meniu vizibil
    gg_hao_air_i16_install(); // K1n: toate procesele armate, doar NVMTLDevice, doar funcțiile cu intrinseci .i16 de textură (altfel neschimbate)
    gg_hao_archguard_install(); // K1o: toate procesele armate, doar dispozitivele fără arhitectură țintă (exact condiția abortului din Metal), altfel neschimbat
    atomic_store(&ggArmState,result==0 ? 2 : -result);
    return result;
}
GG_PUBLIC int gg_hao_kepler_state(void) { return atomic_load(&ggArmState); }
GG_PUBLIC unsigned gg_hao_kepler_pipelines(void) { return gg_probe_pipelines(); }
GG_PUBLIC unsigned gg_hao_kepler_bindings(void) { return gg_probe_bindings(); }
GG_PUBLIC int gg_hao_kepler_ready(void) { return gg_kepler_ready(); }
