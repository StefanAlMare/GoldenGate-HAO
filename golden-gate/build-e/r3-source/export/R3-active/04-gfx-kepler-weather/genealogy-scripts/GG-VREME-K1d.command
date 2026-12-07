#!/bin/bash
# GG-VREME-K1d — construiește K1d (libGGKeplerFramebuffer.dylib cu adaptorul ColorRamps al Vremii) OFFLINE pe iMac,
#   apoi îl probează PRIVAT pe MacBook (P8). Nimic instalat, nimic modificat în sistem, nicio parolă.
# K1d = K1c (5010f742, instalat acum în /usr/lib/hao) + WeatherRamp.m + 2 rânduri în KeplerHAO.m (apelul, o dată pe proces, după secvența K1c).
#   Poartă: doar executabilul Vremii; doar driverele GeForce 8eca20a6… și Intel d5ce0008… (UUID exact).
#   pas 0 (≤30 s) verificări: MacBook liber, Xcode, sursele K1c neschimbate
#   pas 1 (≤120 s, pe iMac) construire: K1c refăcut (trebuie să iasă 5010f742), K1d, programul de probă
#   pas 2 (≤60 s, pe MacBook) inventar: ce aplicații au căzut cu același selector · P8: K1d încărcat într-un program de test,
#     metoda cerută ca VFX pe ambele GPU-uri, vederea citită în shader; poarta refuză alte procese
# Rezultat păstrat pentru snapshotul comun: ~/Desktop/Golden/GG-VREME-R1/K1d/ (bibliotecă, surse, SHA256). ZERO LEFTOVERS pe MacBook și în /tmp.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D"
C="$HOME/Desktop/Golden/GG-METAL-KEPLER-R1-Candidat"; K="$D/K1d"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-K1d-$STAMP.txt"; EV="$D/Dovezi-VREME-K1d-$STAMP.tgz"
CP="/tmp/gg-vp8-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-k1d.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
cat > "$L/WeatherRamp.m" <<'K1DEND'
// GG-VREME K1d — fundalul animat al Vremii (VFX ColorRamps) pe E, în biblioteca HAO libGGKeplerFramebuffer.dylib.
// Portat din C (patches/metalold-selectors, „Weather color ramp v1”), dovedit pe E de GG-VREME-P5/P6/P7 (06.12):
//   GeForce (NVMTLTexture, GeForceMTLDriver 8eca20a6…) nu are newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:
//   → VFX cade cu „unrecognized selector”. Intel (MTLIGAccelTexture, d5ce0008…) are metoda, dar întoarce nil.
// Ce face: doar în procesul Vremii (calea executabilului), doar pe aceste două drivere (UUID exact):
//   GeForce: adaugă metoda clasei de textură care nu o are; Intel: păstrează metoda driverului și, numai când ea întoarce nil,
//   face vederea cu 4 argumente. Amândouă acceptă DOAR cererea ColorRamps (swizzle identitate, RGBA16Float, vedere 1D dintr-un
//   1DArray cu același format, nivel 0, o felie validă); orice altă cerere: nil, ca înainte (fără excepție).
// Nimic nu rulează la încărcare: gg_hao_kepler_arm() (KeplerHAO.m) cheamă gg_hao_weather_ramp_install(0) o dată pe proces, la final
// (după preîncărcarea Intel și lowererul K1c, neschimbate). Driverele se încarcă aici ca în K1c (dlopen pe calea lor, aceeași imagine
// pe care Metal o încarcă la enumerarea dispozitivelor) și se modifică direct, fără callback-uri de încărcare.
// Compilat FĂRĂ ARC: selectorul e din familia „new”, deci fiecare drum întoarce +1, exact ca metoda driverului.
#include <mach-o/loader.h>
#include <mach-o/dyld.h>
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <dlfcn.h>
#include <limits.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
#define GG_PUBLIC __attribute__((visibility("default")))
#define GG_WEATHER_EXEC "/System/Applications/Weather.app/Contents/MacOS/Weather"
static const uint8_t kGeForce[16] = {0x8e,0xca,0x20,0xa6,0xe8,0xbc,0x35,0x89,0xa3,0x28,0xdc,0x87,0xb4,0x62,0xf4,0xbc};
static const uint8_t kIntel[16]   = {0xd5,0xce,0x00,0x08,0xca,0xe6,0x34,0xe9,0x90,0xe3,0x7f,0x28,0xf9,0x89,0xa2,0xcb};
static const char *kTypes = "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64";

typedef id (*GGView4)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange);
typedef id (*GGView5)(id, SEL, MTLPixelFormat, MTLTextureType, NSRange, NSRange, MTLTextureSwizzleChannels);
static SEL s4, s5, sSwizzle;
static _Atomic unsigned ggAdded, ggWrapped, ggUsed, ggRefused;
static __thread int ggDepth;

static BOOL identity(MTLTextureSwizzleChannels c) {
    return c.red == MTLTextureSwizzleRed && c.green == MTLTextureSwizzleGreen && c.blue == MTLTextureSwizzleBlue && c.alpha == MTLTextureSwizzleAlpha;
}
static BOOL rampRequest(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    if (!identity(c) || f != MTLPixelFormatRGBA16Float || t != MTLTextureType1D || l.location != 0 || l.length != 1 || s.length != 1) return NO;
    id<MTLTexture> x = src;
    if (x.textureType != MTLTextureType1DArray || x.pixelFormat != f || s.location >= x.arrayLength) return NO;
    if ([src respondsToSelector:sSwizzle] && !identity(((MTLTextureSwizzleChannels (*)(id, SEL))objc_msgSend)(src, sSwizzle))) return NO;
    return YES;
}
static id refuse(id src, MTLPixelFormat f, MTLTextureType t) {
    if (atomic_fetch_add(&ggRefused, 1) < 3)
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP refused class=%s format=%lu type=%lu\n", object_getClassName(src), (unsigned long)f, (unsigned long)t);
    return nil;
}
static id rampView(id src, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s) {
    if (ggDepth) return nil;
    ggDepth++;
    id v = ((GGView4)objc_msgSend)(src, s4, f, t, l, s);   // +1 (familia „new”)
    ggDepth--;
    if (atomic_fetch_add(&ggUsed, 1) < 3)
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP view class=%s slice=%lu ok=%d\n", object_getClassName(src), (unsigned long)s.location, v != nil);
    return v;
}
// GeForce: metoda adăugată.
static id ggAdded5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    return rampRequest(self, f, t, l, s, c) ? rampView(self, f, t, l, s) : refuse(self, f, t);
}
// Intel: metoda driverului, apoi rezerva doar pentru ColorRamps.
typedef struct { Class cls; IMP imp; } GGOrig;
static GGOrig ggOrig[8];
static _Atomic unsigned ggOrigN;
static IMP origFor(id self) {
    unsigned n = atomic_load(&ggOrigN);
    for (Class k = object_getClass(self); k; k = class_getSuperclass(k))
        for (unsigned i = 0; i < n; i++) if (ggOrig[i].cls == k) return ggOrig[i].imp;
    return NULL;
}
static id ggWrapped5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
    IMP o = origFor(self);
    id v = o ? ((GGView5)o)(self, _cmd, f, t, l, s, c) : nil;
    if (v || !rampRequest(self, f, t, l, s, c)) return v;
    return rampView(self, f, t, l, s);
}

static BOOL uuidIs(const struct mach_header *mh, const uint8_t want[16]) {
    if (mh->magic != MH_MAGIC_64) return NO;
    const uint8_t *c = (const uint8_t *)((const struct mach_header_64 *)mh + 1);
    for (uint32_t k = 0; k < mh->ncmds; k++) {
        const struct load_command *lc = (const struct load_command *)c;
        if (lc->cmd == LC_UUID) return memcmp(((const struct uuid_command *)lc)->uuid, want, 16) == 0;
        if (!lc->cmdsize) break;
        c += lc->cmdsize;
    }
    return NO;
}
#define GG_GEFORCE_DRIVER "/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver"
#define GG_INTEL_DRIVER_R "/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver"
// Încarcă driverul (dacă nu e deja), verifică UUID-ul exact și modifică doar clasele lui de textură. Întoarce câte clase a schimbat.
static unsigned patchDriver(const char *path, const uint8_t want[16], BOOL nv) {
    if (access(path, R_OK) != 0 || !dlopen(path, RTLD_NOW | RTLD_GLOBAL)) { gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP driver_missing %s\n", nv ? "GeForce" : "Intel"); return 0; }
    // Imaginea driverului se află prin clasa lui de textură (dovedită în P5), cu dladdr: pentru adrese native, răspunsul lui dyld.
    Class anchor = objc_getClass(nv ? "NVMTLTexture" : "MTLIGAccelTexture");
    Dl_info di = {0};
    const char *tail = strrchr(path, '/');
    if (!anchor || !dladdr((const void *)anchor, &di) || !di.dli_fname || !di.dli_fbase || !tail ||
        strlen(di.dli_fname) < strlen(tail) || strcmp(di.dli_fname + strlen(di.dli_fname) - strlen(tail), tail) != 0 ||
        !uuidIs((const struct mach_header *)di.dli_fbase, want)) {
        gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP driver_uuid_differs %s (nimic schimbat)\n", nv ? "GeForce" : "Intel"); return 0;
    }
    const char *image = di.dli_fname;
    unsigned n = 0, changed = 0;
    const char **names = objc_copyClassNamesForImage(image, &n);
    for (unsigned i = 0; i < n; i++) {
        if (!strstr(names[i], "Texture")) continue;
        Class k = objc_getClass(names[i]);
        if (!k || !class_getInstanceMethod(k, s4)) continue;
        if (nv) {
            if (!class_getInstanceMethod(k, s5) && class_addMethod(k, s5, (IMP)ggAdded5, kTypes)) {
                atomic_fetch_add(&ggAdded, 1); changed++;
                gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP added class=%s driver=GeForce\n", names[i]);
            }
        } else {
            Method m = class_getInstanceMethod(k, s5); Class sup = class_getSuperclass(k);
            unsigned j = atomic_load(&ggOrigN);
            if (m && !(sup && class_getInstanceMethod(sup, s5)) && method_getImplementation(m) != (IMP)ggWrapped5 && j < 8) {
                ggOrig[j].cls = k; ggOrig[j].imp = method_getImplementation(m); atomic_store(&ggOrigN, j + 1);
                method_setImplementation(m, (IMP)ggWrapped5);
                atomic_fetch_add(&ggWrapped, 1); changed++;
                gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP wrapped class=%s driver=Intel\n", names[i]);
            }
        }
    }
    free(names);
    return changed;
}

static _Atomic int ggRampState;   // 0 neînarmat, 1 în lucru, 2 înarmat
// force=0: doar procesul Vremii (răspunde 3 altfel și rămâne neînarmat). force=1: numai pentru proba privată.
GG_PUBLIC int gg_hao_weather_ramp_install(int force) {
    if (!force) {
        char p[PATH_MAX], rp[PATH_MAX], rw[PATH_MAX]; uint32_t sz = sizeof p;
        if (_NSGetExecutablePath(p, &sz) != 0) return 3;
        const char *a = realpath(p, rp) ? rp : p, *b = realpath(GG_WEATHER_EXEC, rw) ? rw : GG_WEATHER_EXEC;
        if (strcmp(a, b) != 0) return 3;
    }
    int e = 0;
    if (!atomic_compare_exchange_strong(&ggRampState, &e, 1)) return 2;
    s4 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:);
    s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
    sSwizzle = @selector(swizzle);
    unsigned nv = patchDriver(GG_GEFORCE_DRIVER, kGeForce, YES), ig = patchDriver(GG_INTEL_DRIVER_R, kIntel, NO);
    gg_kepler_fprintf(stderr, "GG_WEATHER_RAMP armed force=%d geforce=%u intel=%u\n", force, nv, ig);
    atomic_store(&ggRampState, 2);
    return 2;
}
GG_PUBLIC void gg_hao_weather_ramp_stats(unsigned *added, unsigned *wrapped, unsigned *used, unsigned *refused) {
    if (added) *added = atomic_load(&ggAdded);
    if (wrapped) *wrapped = atomic_load(&ggWrapped);
    if (used) *used = atomic_load(&ggUsed);
    if (refused) *refused = atomic_load(&ggRefused);
}
K1DEND
cat > "$L/KeplerHAO.m" <<'K1DEND'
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
    gg_hao_weather_ramp_install(0); // K1d: doar în procesul Vremii, după secvența K1c neschimbată
    atomic_store(&ggArmState,result==0 ? 2 : -result);
    return result;
}
GG_PUBLIC int gg_hao_kepler_state(void) { return atomic_load(&ggArmState); }
GG_PUBLIC unsigned gg_hao_kepler_pipelines(void) { return gg_probe_pipelines(); }
GG_PUBLIC unsigned gg_hao_kepler_bindings(void) { return gg_probe_bindings(); }
GG_PUBLIC int gg_hao_kepler_ready(void) { return gg_kepler_ready(); }
K1DEND
cat > "$L/k1dtest.m" <<'K1DEND'
// GG-VREME-P8: proba privată a bibliotecii K1d construite (libGGKeplerFramebuffer.dylib), încărcată în acest proces de test.
// Cere metoda cu 5 argumente exact ca VFX (ColorRamps) pe fiecare GPU și citește vederea în shader (read și sample).
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "kernel void rd(texture1d<half, access::read> t [[texture(0)]], device half4 *o [[buffer(0)]], uint i [[thread_position_in_grid]]) { o[i] = t.read(i); }\n"
  "kernel void sm(texture1d<half> t [[texture(0)]], device half4 *o [[buffer(0)]], uint i [[thread_position_in_grid]]) {\n"
  "  constexpr sampler s(filter::nearest, address::clamp_to_edge); o[i] = t.sample(s, (float(i) + 0.5f) / 256.0f); }\n";
typedef id (*New5)(id,SEL,MTLPixelFormat,MTLTextureType,NSRange,NSRange,MTLTextureSwizzleChannels) __attribute__((ns_returns_retained));

static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint16_t *want) {
  if (!t) return -1; if (!p) return -3;
  id<MTLBuffer> b = [d newBufferWithLength:256*8 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, 256*8);
  id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(256/32,1,1) threadsPerThreadgroup:MTLSizeMake(32,1,1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("K1D       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  const uint16_t *g = b.contents; int ok = 0; for (int i = 0; i < 1024; i++) ok += g[i] == want[i]; return ok;
}
static const char *v(int n) { return n == 1024 ? "PASS" : "FAIL"; }

int main(int argc, char **argv) { @autoreleasepool {
  if (argc < 2) return 2;
  void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
  if (!h) { printf("K1D nu pot încărca biblioteca: %s\n", dlerror()); printf("K1D REZULTAT FAIL\n"); return 1; }
  int (*inst)(int) = (int (*)(int))dlsym(h, "gg_hao_weather_ramp_install");
  void (*stats)(unsigned *, unsigned *, unsigned *, unsigned *) = (void (*)(unsigned *, unsigned *, unsigned *, unsigned *))dlsym(h, "gg_hao_weather_ramp_stats");
  if (!inst || !stats) { printf("K1D lipsesc exporturile K1d\nK1D REZULTAT FAIL\n"); return 1; }
  int fails = 0;
  int g0 = inst(0); printf("K1D poarta în alt proces decât Vremea: %d (așteptat 3 = neînarmat) %s\n", g0, g0 == 3 ? "PASS" : "FAIL"); fails += g0 != 3;
  int g1 = inst(1); printf("K1D armare forțată (doar proba): %d (așteptat 2) %s\n", g1, g1 == 2 ? "PASS" : "FAIL"); fails += g1 != 2;
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  static uint16_t px[2][1024];
  for (int sl = 0; sl < 2; sl++) for (int i = 0; i < 1024; i++) px[sl][i] = (uint16_t)(0x3C00 + sl*0x400 + (i & 0x3FF));
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices(); BOOL anyIntel = NO, anyNV = NO;
  for (id<MTLDevice> d in all) {
    BOOL intel = [d.name rangeOfString:@"Intel"].location != NSNotFound; anyIntel |= intel; anyNV |= !intel;
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLComputePipelineState> pr = lib ? [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"rd"] error:&err] : nil;
    id<MTLComputePipelineState> ps = lib ? [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"sm"] error:&err] : nil;
    MTLTextureDescriptor *td = [MTLTextureDescriptor new];
    td.textureType = MTLTextureType1DArray; td.pixelFormat = MTLPixelFormatRGBA16Float; td.width = 256; td.arrayLength = 2;
    td.storageMode = MTLStorageModeManaged; td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> tex = [d newTextureWithDescriptor:td];
    for (int sl = 0; sl < 2; sl++) [tex replaceRegion:MTLRegionMake1D(0,256) mipmapLevel:0 slice:sl withBytes:px[sl] bytesPerRow:256*8 bytesPerImage:256*8];
    BOOL r5 = [tex respondsToSelector:s5];
    printf("K1D %s: clasa %s; metoda cu 5 argumente: %s\n", d.name.UTF8String, object_getClassName(tex), r5 ? "da" : "NU");
    if (!r5) { printf("K1D   STOP: metoda lipsește și după K1d (aici Vremea ar cădea)\n"); fails++; continue; }
    id<MTLTexture> v1 = ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault);
    id<MTLTexture> v0 = ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(0,1), MTLTextureSwizzleChannelsDefault);
    int a = viaShader(d, pr, v1, px[1]), b = viaShader(d, ps, v1, px[1]), c = viaShader(d, pr, v0, px[0]);
    printf("K1D   ColorRamps felia 1: read %s (%d), sample %s (%d) | felia 0: read %s (%d)\n", v(a), a, v(b), b, v(c), c);
    fails += (a != 1024) + (b != 1024) + (c != 1024);
    MTLTextureSwizzleChannels bgra = MTLTextureSwizzleChannelsMake(MTLTextureSwizzleBlue, MTLTextureSwizzleGreen, MTLTextureSwizzleRed, MTLTextureSwizzleAlpha);
    id<MTLTexture> vr = ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), bgra);
    printf("K1D   cerere cu swizzle real (în afara ColorRamps): %s, fără excepție\n", vr ? "obiect (de la driver)" : "nil");
    if (!intel && vr) fails++;   // pe GeForce K1d trebuie să refuze
  }
  unsigned ad = 0, wr = 0, us = 0, rf = 0; stats(&ad, &wr, &us, &rf);
  printf("K1D statistici: adăugate %u (GeForce), învelite %u (Intel), vederi ColorRamps %u, refuzate %u\n", ad, wr, us, rf);
  if (anyNV && ad < 1) fails++;
  if (anyIntel && wr < 1) fails++;
  printf("K1D REZULTAT %s\n", fails ? "FAIL" : "PASS");
  return fails ? 1 : 0;
}}
K1DEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P8"
echo "VIATA_VP8 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP8_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f k1d.out k1d.err inventar.txt dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p8-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p8-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP8_REMOTE_END; exit 0; }
echo "=== pas 2: pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: libGGKeplerFramebuffer $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
echo "--- inventar: rapoarte de crash cu același selector (orice aplicație)"
t 30 grep -l -a -r 'slices:swizzle:\]: unrecognized selector' "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports 2>/dev/null > inventar.txt
if [ -s inventar.txt ]; then
  while IFS= read -r f; do head -c 400 "$f" | grep -a -o '"app_name":"[^"]*"' | head -1 | cut -d'"' -f4; done < inventar.txt | sort | uniq -c | sed 's/^/  /'
  echo "  (total $(wc -l < inventar.txt | tr -d ' ') rapoarte)"
else echo "  niciun raport cu acest selector"; fi
echo "--- P8: K1d într-un program de test (≤60 s)"
[ -x k1dtest ] && [ -f libGGKeplerFramebuffer.dylib ] || { echo "STOP: lipsesc fișierele probei"; fin; }
s=$(date +%s); t 60 ./k1dtest "$W/libGGKeplerFramebuffer.dylib" > k1d.out 2> k1d.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^K1D' k1d.out | sed 's/^K1D /  /' | cut -c1-240
grep -a '^GG_WEATHER_RAMP' k1d.err | head -8 | sed 's/^/  jurnal: /' | cut -c1-200
grep -a -i -E 'unrecognized|exception|abort' k1d.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "REZULTAT P8: $(grep '^K1D REZULTAT' k1d.out | sed 's/^K1D REZULTAT //')"
fin
EOF
{
echo "GG_VREME_K1D start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
ok=1
for w in "kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "kepler/KeplerHAO.m e2eb3a13515185662f6e35cc460747eb24e07bc337bc99352d76490674c9dd7c" \
         "kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" "kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f"; do
  set -- $w; [ -f "$C/$1" ] && [ "$(sha "$C/$1")" = "$2" ] && echo "sursa K1c neschimbată: $1" || { echo "STOP: $C/$1 lipsește sau diferă de K1c"; ok=0; }
done
[ $ok = 1 ] || exit 1
dk=$(diff "$C/kepler/KeplerHAO.m" "$L/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 2 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1d = K1c + 2 rânduri (apelul adaptorului), nimic șters" || { echo "STOP: KeplerHAO.m K1d nu e K1c + 2 rânduri"; exit 1; }
[ "$(sha "$L/WeatherRamp.m")" = 31722a1a83090783bc89e76493c6532e40d03848128df69380beb399996420c8 ] || { echo "STOP: WeatherRamp.m nu are hash-ul așteptat"; exit 1; }
echo "=== pas 1: construire pe iMac (≤120 s)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
mkdir -p "$L/k1c" "$L/k1d"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$C/kepler/KeplerHAO.m" -o "$L/kh-k1c.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1c.o" -framework Foundation -framework Metal -lobjc -o "$L/k1c/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1c nu se reconstruiește:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1c/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
k1c=$(sha "$L/k1c/libGGKeplerFramebuffer.dylib")
[ "$k1c" = 5010f7426be5405fd3adc54cd4b499c928ca990d4b9963b57db906a36e308248 ] && echo "[$(date +%T)] K1c refăcut = 5010f7426be5 (identic cu cel instalat): construirea e reproductibilă" || echo "[$(date +%T)] ATENȚIE: K1c refăcut = ${k1c:0:12}, nu 5010f7426be5 (toolchain diferit?); K1d se compară doar ca surse"
cb "${KF[@]}" -c "$L/KeplerHAO.m" -o "$L/kh-k1d.o" && cb "${KF[@]/-fobjc-arc/-fno-objc-arc}" -Wall -Wextra -Wno-unused-parameter -c "$L/WeatherRamp.m" -o "$L/wr.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1d.o" "$L/wr.o" -framework Foundation -framework Metal -lobjc -o "$L/k1d/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1d nu se construiește:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1d/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/k1d/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1d"; exit 1; }
k1d=$(sha "$L/k1d/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1d construit: ${k1d:0:12} ($(stat -f %z "$L/k1d/libGGKeplerFramebuffer.dylib") octeți); avertismente: $(grep -c 'warning:' "$L/cc.log")"
ex=$("$nmx" -gU "$L/k1d/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_hao_' | tr '\n' ' ')
echo "exporturi K1d: $ex"
case "$ex" in *_gg_hao_weather_ramp_install*) ;; *) echo "STOP: lipsește exportul adaptorului"; exit 1;; esac
ci=$(otool -l "$L/k1d/libGGKeplerFramebuffer.dylib" | grep -c 'sectname __mod_init_func\|sectname __init_offsets'); echo "constructori statici în K1d: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1d are constructori"; exit 1; }
d1=$(otool -L "$L/k1c/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); d2=$(otool -L "$L/k1d/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d1" = "$d2" ] && echo "dependențe K1d = K1c (aceleași $(printf '%s\n' "$d2" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1d are alte dependențe decât K1c"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fobjc-arc -Wall -Wno-deprecated-declarations "$L/k1dtest.m" -framework Foundation -framework Metal -o "$L/k1dtest" >> "$L/cc.log" 2>&1 || { echo "STOP: programul de probă nu se construiește:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1dtest" >/dev/null 2>&1
mkdir -p "$K"; cp -f "$L/k1d/libGGKeplerFramebuffer.dylib" "$L/WeatherRamp.m" "$L/KeplerHAO.m" "$K/"
( cd "$K" && shasum -a 256 libGGKeplerFramebuffer.dylib WeatherRamp.m KeplerHAO.m > SHA256SUMS.txt; echo "rollback: /usr/lib/hao/libGGKeplerFramebuffer.dylib K1c 5010f7426be5405fd3adc54cd4b499c928ca990d4b9963b57db906a36e308248" >> SHA256SUMS.txt )
echo "[$(date +%T)] păstrat pentru snapshot: $K (bibliotecă, surse, SHA256SUMS.txt)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P8" /tmp/gg-vreme-p8.txt /tmp/gg-vreme-p8-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P8"' 2>&1
scp -q -o ControlPath="$CP" "$L/k1d/libGGKeplerFramebuffer.dylib" "$L/k1dtest" "$TARGET:Developer/GG-VREME-P8/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P8"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P8/p8.sh"; nohup bash "$HOME/Developer/GG-VREME-P8/p8.sh" > /tmp/gg-vreme-p8.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP8" /tmp/gg-vreme-p8.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p8.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P8 /tmp/gg-vreme-p8.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_K1D_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p8.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP8_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p8.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP8_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p8.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p8-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p8.txt /tmp/gg-vreme-p8-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P8" /tmp/gg-vreme-p8.txt /tmp/gg-vreme-p8-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_K1D_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
