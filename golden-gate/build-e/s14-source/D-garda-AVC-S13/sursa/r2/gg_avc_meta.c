/* gg_avc_meta.c — GG-S12-Sonda16 (DOAR CITIRE): metadatele Objective-C ale negocierii AVConference din felia x86_64
 * încărcată pe MacBook (cache-ul GG), plus octeții metodelor-cheie și harta selectorilor/claselor, pentru studiul gărzii
 * „grupul nedecodabil se omite” (GG-ISS-034). Nu creează obiecte, nu trimite mesaje, nu atinge niciun daemon.
 * Build (iMac): $(xcrun --find clang) -arch x86_64 -isysroot $(xcrun --sdk macosx --show-sdk-path) -mmacosx-version-min=13.0 -O1 -Wall -Werror gg_avc_meta.c -lobjc -o gg_avc_meta */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>

#ifndef __APPLE__
extern const char **objc_copyClassNamesForImage(const char *image, unsigned int *outCount);
#endif

static const char *AVC = "/System/Library/PrivateFrameworks/AVConference.framework/Versions/A/AVConference";
static const char *PAT[] = {"Negotiat", "MediaBlob", "StreamGroup", "VCSessionParticipantRemote", "VCHardwareSettingsMac", "VCSessionMediaNegotiator", 0};
static const char *BYTES[] = {"setupStreamGroupsWithRemoteMediaBlob:", "negotiateStreamGroupConfig:remoteInviteBlob:", "processRemoteNegotiationData:", 0};
static uintptr_t base;

static int want(const char *n) { for (int i = 0; PAT[i]; i++) if (strstr(n, PAT[i])) return 1; return 0; }
static int wantb(const char *s) { for (int i = 0; BYTES[i]; i++) if (!strcmp(s, BYTES[i])) return 1; return 0; }

static void dump_methods(Class c, const char *kind, const char *cn) {
    unsigned int n = 0; Method *m = class_copyMethodList(c, &n);
    for (unsigned int i = 0; i < n; i++) {
        const char *s = sel_getName(method_getName(m[i])); const char *t = method_getTypeEncoding(m[i]);
        uintptr_t imp = (uintptr_t)method_getImplementation(m[i]);
        printf("M %s %s %s imp=+0x%lx tip=%s\n", kind, cn, s, (unsigned long)(imp - base), t ? t : "?");
        if (wantb(s)) {
            printf("B %s %s vma=0x%lx len=8192\n", cn, s, (unsigned long)imp);
            const unsigned char *p = (const unsigned char *)imp;
            for (int k = 0; k < 8192; k += 32) { printf("H %lx ", (unsigned long)(imp + k)); for (int j = 0; j < 32; j++) printf("%02x", p[k + j]); printf("\n"); }
        }
    }
    free(m);
}

static void dump_class(const char *cn) {
    Class c = objc_getClass(cn); if (!c) { printf("C %s LIPSA\n", cn); return; }
    Class sc = class_getSuperclass(c);
    printf("C %s super=%s size=%zu\n", cn, sc ? class_getName(sc) : "-", class_getInstanceSize(c));
    unsigned int n = 0; Ivar *iv = class_copyIvarList(c, &n);
    for (unsigned int i = 0; i < n; i++) printf("I %s %s off=%td tip=%s\n", cn, ivar_getName(iv[i]), ivar_getOffset(iv[i]), ivar_getTypeEncoding(iv[i]) ? ivar_getTypeEncoding(iv[i]) : "?");
    free(iv);
    objc_property_t *pr = class_copyPropertyList(c, &n);
    for (unsigned int i = 0; i < n; i++) printf("P %s %s %s\n", cn, property_getName(pr[i]), property_getAttributes(pr[i]));
    free(pr);
    dump_methods(c, "-", cn); dump_methods(object_getClass((id)c), "+", cn);
}

int main(void) {
    void *h = dlopen(AVC, RTLD_LAZY | RTLD_LOCAL);
    if (!h) { printf("EROARE dlopen %s: %s\n", AVC, dlerror()); return 2; }
    const struct mach_header_64 *mh = 0; const char *path = 0;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *nm = _dyld_get_image_name(i);
        if (nm && strstr(nm, "/AVConference.framework/")) { mh = (const struct mach_header_64 *)_dyld_get_image_header(i); path = nm; break; }
    }
    if (!mh) { printf("EROARE imaginea AVConference nu e în lista dyld\n"); return 3; }
    base = (uintptr_t)mh;
    printf("IMG %s baza=0x%lx cputype=0x%x\n", path, (unsigned long)base, (unsigned)mh->cputype);
    /* UUID-ul imaginii */
    const struct load_command *lc = (const struct load_command *)(mh + 1);
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid; printf("UUID "); for (int j = 0; j < 16; j++) printf("%02X", u[j]); printf("\n"); }
        lc = (const struct load_command *)((const char *)lc + lc->cmdsize);
    }
    unsigned int n = 0; const char **names = objc_copyClassNamesForImage(path, &n);
    printf("CLASE %u în imagine\n", n);
    int k = 0;
    for (unsigned int i = 0; i < n; i++) if (want(names[i])) { dump_class(names[i]); k++; }
    printf("CLASE-POTRIVITE %d\n", k);
    free(names);
    /* harta selectorilor și a claselor referite (adresă din imagine → nume), pentru adnotarea dezasamblării */
    unsigned long sz = 0; uint8_t *sr = getsectiondata(mh, "__DATA", "__objc_selrefs", &sz);
    if (!sr) sr = getsectiondata(mh, "__DATA_CONST", "__objc_selrefs", &sz);
    if (!sr) sr = getsectiondata(mh, "__AUTH_CONST", "__objc_selrefs", &sz);
    printf("SELREFS %lu\n", sz / 8);
    for (unsigned long i = 0; sr && i < sz / 8; i++) { SEL s = ((SEL *)sr)[i]; printf("S %lx %s\n", (unsigned long)(sr + 8 * i), s ? sel_getName(s) : "?"); }
    uint8_t *cr = getsectiondata(mh, "__DATA", "__objc_classrefs", &sz);
    if (!cr) cr = getsectiondata(mh, "__DATA_CONST", "__objc_classrefs", &sz);
    if (!cr) cr = getsectiondata(mh, "__AUTH_CONST", "__objc_classrefs", &sz);
    printf("CLASSREFS %lu\n", cr ? sz / 8 : 0);
    for (unsigned long i = 0; cr && i < sz / 8; i++) { Class c = ((Class *)cr)[i]; printf("R %lx %s\n", (unsigned long)(cr + 8 * i), c ? class_getName(c) : "?"); }
    uint8_t *ir = getsectiondata(mh, "__DATA", "__objc_ivar", &sz);
    printf("IVARREFS %lu\n", ir ? sz / 8 : 0);
    printf("GATA\n");
    return 0;
}
