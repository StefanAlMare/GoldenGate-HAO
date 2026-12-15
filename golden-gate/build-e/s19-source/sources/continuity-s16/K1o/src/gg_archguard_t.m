// gg_archguard_t.m — GG-ISS-079 (K1o, garda G6): proba pe fiecare GPU, câte un proces pe test (un abort nu le oprește pe celelalte).
// Folosire: t list | t TEST INDEX_GPU. Cu GG_K1O=<cale> încarcă biblioteca probată și instalează garda G6 (de două ori: idempotentă);
// fără GG_K1O rulează martorul (garda absentă). Scrie doar în dosarul curent (fișierele de probă și ieșirile serializărilor).
// Pentru fiecare test tipărește: REZULTAT test=<t> verdict=<PASS|FAIL|NA|MARTOR> ret=<…> err=<domeniu>:<cod> g6=<refuzuri G6 în test> desc=<…>
// Predicatul gărzii se citește și aici (arch=nil|set): pe un GPU cu arhitectură garda nu trebuie să intervină niciodată.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int (*g6install)(void);
static unsigned (*g6refusals)(void);
static bool armed;

static unsigned refusals(void) { return g6refusals ? g6refusals() : 0; }

static NSString *errs(NSError *e) {
    if (!e) return @"nil";
    return [NSString stringWithFormat:@"%@:%ld", e.domain, (long)e.code];
}
static NSString *descs(NSError *e) {
    if (!e) return @"-";
    NSString *d = e.localizedDescription ?: @"-";
    return [[d stringByReplacingOccurrencesOfString:@"\n" withString:@" "] substringToIndex:MIN(d.length, (NSUInteger)140)];
}
static bool ours(NSError *e) {
    return e && [e.localizedDescription containsString:@"no target device architecture"];
}
static void report(const char *t, const char *verdict, NSString *ret, NSError *e, unsigned g6) {
    printf("REZULTAT test=%s verdict=%s ret=%s err=%s g6=%u desc=%s\n", t, verdict, ret.UTF8String, errs(e).UTF8String, g6,
           descs(e).UTF8String);
}
static const char *v(bool armedPass) { return armed ? (armedPass ? "PASS" : "FAIL") : "MARTOR"; }

static bool noarch(id<MTLDevice> d) {
    SEL s = sel_registerName("targetDeviceArchitecture");
    if (![(id)d respondsToSelector:s]) return true;
    return ((id (*)(id, SEL))objc_msgSend)(d, s) == nil;
}

static NSURL *fixture(NSString *name, NSUInteger size) {
    NSString *p = [[[NSFileManager defaultManager] currentDirectoryPath] stringByAppendingPathComponent:name];
    if (size != NSNotFound) {
        NSMutableData *m = [NSMutableData dataWithLength:size];
        uint8_t *b = m.mutableBytes;
        for (NSUInteger i = 0; i < size; i++) b[i] = (uint8_t)(i * 131u + 7u);
        [m writeToFile:p atomically:NO];
    }
    return [NSURL fileURLWithPath:p];
}

static int load(void) {
    const char *kp = getenv("GG_K1O");
    if (!kp || !*kp) { printf("K1O absent: martor (garda G6 lipsește din proces)\n"); return 0; }
    void *h = dlopen(kp, RTLD_NOW | RTLD_LOCAL);
    if (!h) { printf("K1O dlopen EȘUAT %s\n", dlerror()); return 9; }
    g6install = (int (*)(void))dlsym(h, "gg_hao_archguard_install");
    g6refusals = (unsigned (*)(void))dlsym(h, "gg_hao_archguard_refusals");
    if (!g6install || !g6refusals) { printf("K1O fără simbolurile gărzii G6\n"); return 9; }
    int a = g6install(), b = g6install();
    printf("K1O încărcat; ARCHGUARD install=%d repetat=%d\n", a, b);
    armed = a > 0;
    return 0;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        NSArray<id<MTLDevice>> *devs = MTLCopyAllDevices();
        if (argc >= 2 && !strcmp(argv[1], "list")) {
            for (NSUInteger i = 0; i < devs.count; i++)
                printf("GPU %lu %s lowPower=%d arch=%s\n", (unsigned long)i, devs[i].name.UTF8String, devs[i].isLowPower,
                       noarch(devs[i]) ? "nil" : "set");
            return 0;
        }
        if (argc < 3) { fprintf(stderr, "folosire: t list | t TEST INDEX_GPU\n"); return 2; }
        const char *t = argv[1];
        NSUInteger gi = (NSUInteger)strtoul(argv[2], NULL, 10);
        if (gi >= devs.count) { printf("GPU %lu absent\n", (unsigned long)gi); return 3; }
        id<MTLDevice> dev = devs[gi];
        int lr = load(); if (lr) return lr;
        printf("GPU %lu %s arch=%s\n", (unsigned long)gi, dev.name.UTF8String, noarch(dev) ? "nil" : "set");
        fflush(stdout);
        NSURL *blob = fixture(@"blob.bin", 4096), *empty = fixture(@"empty.bin", 0), *missing = fixture(@"nu-exista.bin", NSNotFound);
        [[NSFileManager defaultManager] removeItemAtURL:missing error:nil];
        NSURL *out = fixture([NSString stringWithFormat:@"out-%s-%lu.bin", t, (unsigned long)gi], NSNotFound);
        [[NSFileManager defaultManager] removeItemAtURL:out error:nil];
        Class BA = NSClassFromString(@"_MTLBinaryArchive"), DL = NSClassFromString(@"_MTLDynamicLibrary");
        NSError * __autoreleasing e = nil;
        unsigned r0 = refusals();

        if (!strcmp(t, "atype") || !strcmp(t, "atypemiss")) {
            // Drumul căderii din MTLAssetUpgraderD: +archiveTypeAtURL:device:error: → deserializare → sliceID.
            SEL s = sel_registerName("archiveTypeAtURL:device:error:");
            if (!BA || ![BA respondsToSelector:s]) { report(t, "NA", @"metoda-absenta", nil, 0); return 0; }
            NSURL *u = !strcmp(t, "atype") ? blob : missing;
            unsigned long long r = ((unsigned long long (*)(id, SEL, id, id, NSError * __autoreleasing *))objc_msgSend)(BA, s, u, dev, &e);
            unsigned g = refusals() - r0;
            bool pass = !strcmp(t, "atype") ? (r == 0 && g >= 1) : (g == 0 && !ours(e));
            report(t, v(pass), [NSString stringWithFormat:@"%llu", r], e, g);
        } else if (!strcmp(t, "dtype")) {
            SEL s = sel_registerName("dynamicLibraryTypeAtURL:device:error:");
            if (!DL || ![DL respondsToSelector:s]) { report(t, "NA", @"metoda-absenta", nil, 0); return 0; }
            unsigned long long r = ((unsigned long long (*)(id, SEL, id, id, NSError * __autoreleasing *))objc_msgSend)(DL, s, blob, dev, &e);
            unsigned g = refusals() - r0;
            bool pass = r == 0 && g >= 1 && [e.domain isEqualToString:MTLDynamicLibraryDomain] && e.code == MTLDynamicLibraryErrorUnsupported;
            report(t, v(pass), [NSString stringWithFormat:@"%llu", r], e, g);
        } else if (!strcmp(t, "dlib") || !strcmp(t, "dlibmiss") || !strcmp(t, "dlibempty")) {
            NSURL *u = !strcmp(t, "dlib") ? blob : !strcmp(t, "dlibmiss") ? missing : empty;
            id<MTLDynamicLibrary> l = [dev newDynamicLibraryWithURL:u error:&e];
            unsigned g = refusals() - r0;
            // dlib: dacă garda a intervenit, eșecul trebuie să fie exact al ei; dacă nu (Metal a refuzat URL-ul înainte de sliceID),
            // rezultatul e al Metal, iar lipsa căderii e suficientă. dlibmiss/dlibempty: garda nu are voie să intervină.
            bool pass = !strcmp(t, "dlib")
                ? (g >= 1 ? (l == nil && [e.domain isEqualToString:MTLDynamicLibraryDomain] && e.code == MTLDynamicLibraryErrorUnsupported) : !ours(e))
                : (g == 0 && !ours(e));
            report(t, v(pass), l ? @"obiect" : @"nil", e, g);
        } else if (!strcmp(t, "dser") || !strcmp(t, "dsero")) {
            MTLCompileOptions *o = [MTLCompileOptions new];
            o.libraryType = MTLLibraryTypeDynamic;
            o.installName = @"@executable_path/gg-archguard-dyn.metallib";
            id<MTLLibrary> lib = [dev newLibraryWithSource:@"#include <metal_stdlib>\nusing namespace metal;\nint gg_g6(int x) { return x + 1; }\n"
                                                   options:o error:&e];
            if (!lib) { report(t, armed ? "NA" : "MARTOR", @"biblioteca-dinamica-refuzata-de-Metal", e, refusals() - r0); return 0; }
            e = nil;
            id<MTLDynamicLibrary> dl = [dev newDynamicLibrary:lib error:&e];
            if (!dl) { report(t, armed ? "NA" : "MARTOR", @"newDynamicLibrary-refuzat-de-Metal", e, refusals() - r0); return 0; }
            e = nil;
            BOOL ok;
            if (!strcmp(t, "dser")) ok = [dl serializeToURL:out error:&e];
            else {
                SEL s = sel_registerName("serializeToURL:options:error:");
                if (![(id)dl respondsToSelector:s]) { report(t, "NA", @"metoda-absenta", nil, 0); return 0; }
                ok = ((BOOL (*)(id, SEL, id, unsigned long long, NSError * __autoreleasing *))objc_msgSend)(dl, s, out, 0xfULL, &e);
            }
            unsigned g = refusals() - r0;
            bool pass = g >= 1 ? (!ok && [e.domain isEqualToString:MTLDynamicLibraryDomain] && e.code == MTLDynamicLibraryErrorUnsupported) : !ours(e);
            report(t, v(pass), ok ? @"YES" : @"NO", e, g);
        } else if (!strcmp(t, "bser")) {
            MTLBinaryArchiveDescriptor *d = [MTLBinaryArchiveDescriptor new];
            id<MTLBinaryArchive> a = [dev newBinaryArchiveWithDescriptor:d error:&e];
            if (!a) { report(t, armed ? "NA" : "MARTOR", @"arhiva-goala-refuzata-de-Metal", e, refusals() - r0); return 0; }
            e = nil;
            BOOL ok = [a serializeToURL:out error:&e];
            unsigned g = refusals() - r0;
            // Ramura legacy cere sliceID (garda: NO + MTLBinaryArchiveDomain 1); ramura AIR-NT nu îl cere (rezultatul Metal, g6=0).
            bool pass = g >= 1 ? (!ok && [e.domain isEqualToString:MTLBinaryArchiveDomain] && e.code == 1) : !ours(e);
            report(t, v(pass), ok ? @"YES" : @"NO", e, g);
        } else if (!strcmp(t, "bload")) {
            // Martorul gărzii G5 (adaptorul instalat): o arhivă de la un fișier nevid → nil + MTLBinaryArchiveDomain 1, fără G6.
            MTLBinaryArchiveDescriptor *d = [MTLBinaryArchiveDescriptor new];
            d.url = blob;
            id<MTLBinaryArchive> a = [dev newBinaryArchiveWithDescriptor:d error:&e];
            unsigned g = refusals() - r0;
            bool pass = a == nil && g == 0 && [e.domain isEqualToString:MTLBinaryArchiveDomain];
            report(t, v(pass), a ? @"obiect" : @"nil", e, g);
        } else if (!strcmp(t, "m4")) {
            // Metal 4: -newArchiveWithURL:error: (singurul creator al _MTL4Archive) trebuie refuzat de Metal însuși.
            SEL s = sel_registerName("newArchiveWithURL:error:");
            if (![(id)dev respondsToSelector:s]) { report(t, armed ? "NA" : "MARTOR", @"metoda-absenta", nil, 0); return 0; }
            id a = ((id (*)(id, SEL, id, NSError * __autoreleasing *))objc_msgSend)(dev, s, blob, &e);
            unsigned g = refusals() - r0;
            bool pass = a == nil && g == 0;
            report(t, v(pass), a ? @"obiect" : @"nil", e, g);
        } else {
            fprintf(stderr, "test necunoscut: %s\n", t); return 2;
        }
        [[NSFileManager defaultManager] removeItemAtURL:out error:nil];
    }
    return 0;
}
