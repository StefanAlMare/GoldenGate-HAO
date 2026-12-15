// ArchiveGuard.m — GG-LEGACY-METAL-ARCHIVE-GUARD G6 r1 (GG-ISS-079), modul al libGGKeplerFramebuffer
// (K1o = K1n a9e66d03 + acest fișier + un apel în KeplerHAO.m). Compilat FĂRĂ ARC.
//
// Defectul: pe GPU-urile fără arhitectură țintă (driverele legacy HD 4000 și GT 650M), +[MTLLoader sliceIDForDevice:
//   legacyDriverVersion:airntDriverVersion:] găsește -[device targetDeviceArchitecture] = nil și cheamă MTLReportFailure
//   → __assert_rtn → abort. Raportul MTLAssetUpgraderD (14.12): +[_MTLBinaryArchive archiveTypeAtURL:device:error:]
//   → +deserializeBinaryArchiveHeader:fileData:linkResolver:device: → sliceID → abort.
// Harta (dezasamblarea Metal x86_64 26B131, doar pe VM): sliceID e funcție directă (nu se poate înlocui prin runtime-ul
//   ObjC), cu 10 apelanți în Metal și niciunul în altă imagine a cache-ului. Acoperirea lor:
//     1 +[_MTLBinaryArchive deserializeBinaryArchiveHeader:fileData:linkResolver:device:]  → G6 (cârligul 1, NO)
//     2 +[_MTLBinaryArchive archiveTypeAtURL:device:error:] (apel direct)  → doar după ce 1 reușește → G6 (cârligul 1)
//     3 -[_MTLBinaryArchive loadFromURL:error:] (apel direct, necondiționat după 1)  → singurul apelant viu e
//       -initWithOptions:device:url:error:, deja acoperit de G5 (adaptorul comun); celălalt e un bloc din 4
//     4 blocul din -[_MTLBinaryArchive materializeAirNTAllForSlice:entryList:]  → cod mort: selectorul are o singură
//       referință în tot cache-ul (recursia din propriul bloc); fără cârlig (argumentul C++ shared_ptr nu are contract de eșec)
//     5 -[_MTLBinaryArchive legacySerializeToURL:options:error:]  → G6 (cârligul 2, NO + eroare)
//     6 -[MTLDynamicLibraryContainer initWithURL:device:options:error:]  → singurul apelant e -[_MTLDynamicLibrary
//       initWithURL:device:options:error:] (și prin el -[_MTLDevice newDynamicLibraryWithURL:…]) → G6 (cârligul 4)
//     7 -[MTLDynamicLibraryContainer serializeToURL:options:error:]  → apelanții: -[_MTLDynamicLibrary serializeToURL:error:]
//       și -serializeToURL:options:error: → G6 (cârligele 5 și 6)
//     8 +[_MTLDynamicLibrary dynamicLibraryTypeAtURL:device:error:] (apel direct, necondiționat)  → G6 (cârligul 3)
//     9,10 -[_MTL4Archive loadFromURL:error:]  → clasa se creează doar în -[_MTLDevice newArchiveWithURL:error:], după
//       -validateMetal4SupportWithError: (Metal 4 nu există pe GPU-urile Intel/NVIDIA) → fără cârlig; verificat în probă
// Predicatul (singurul): dispozitivul există și -targetDeviceArchitecture întoarce nil — exact condiția în care Metal ar
//   face abort. Fără UUID-uri, fără nume de GPU sau de model: pe orice Mac al cărui driver dă o arhitectură, garda nu
//   intervine; după un update macOS rămâne validă cât timp metodele au aceeași formă (verificată la instalare).
// Rezultatul: eșecul propriu al Metal pentru operația cerută (NO / nil / 0), cu NSError în domeniul Metal al operației
//   (MTLBinaryArchiveDomain 1, ca G5 și ca erorile proprii ale serializării; MTLDynamicLibraryDomain
//   MTLDynamicLibraryErrorUnsupported). Niciodată un succes inventat, o arhitectură sau un slice inventat.
// Instalarea (o dată pe proces, din gg_hao_kepler_arm, sau direct în probă): fiecare metodă e acceptată doar dacă e a clasei
//   (nu moștenită), are exact forma așteptată a argumentelor (registre întregi/pointer) și implementarea curentă e în aceeași
//   imagine cu clasa (adică a Metal, nu cârligul altcuiva: fără patch peste patch). Altfel metoda rămâne neatinsă.
// Jurnal: „GG_E_ARCHGUARD …” în jurnalul unificat (public, maximum 16 linii pe proces). GG_ARCHGUARD_DISABLE=1 o oprește
//   (doar probe); GG_ARCHGUARD_STDERR=1 copiază liniile și pe stderr, iar GG_ARCHGUARD_VERBOSE=1 adaugă codificările
//   metodelor (doar probe).
// Origine: proiectul GoldenGate (GG); rulează în runtime-ul HAO al lui lythka (hao-runtime), lângă celelalte gărzi K1.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <dlfcn.h>
#include <fcntl.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <os/log.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define GG_PUBLIC __attribute__((visibility("default")))
#define AG_REVISION "r1"
#define AG_LOG_MAX 16
#define AG_REFUSAL_LOG_MAX 6

static _Atomic unsigned agLogLines, agRefusals;

static void ag_diag(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
static void ag_diag(const char *fmt, ...) {
    if (atomic_fetch_add_explicit(&agLogLines, 1, memory_order_relaxed) >= AG_LOG_MAX) return;
    char line[512];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT, "GG_E_ARCHGUARD %{public}s", line);
    const char *e = getenv("GG_ARCHGUARD_STDERR");
    if (e && e[0] == '1') fprintf(stderr, "GG_E_ARCHGUARD %s\n", line);
}

// ---------- predicatul și ajutoarele (nimic nu rulează la încărcare) ----------

// Exact condiția abortului: Metal trimite -targetDeviceArchitecture dispozitivului și face abort dacă primește nil.
// Clasa de bază _MTLDevice o implementează (întoarce nil); driverele moderne o suprascriu.
static bool ag_noarch(id device) {
    if (!device) return false;
    SEL s = sel_registerName("targetDeviceArchitecture");
    if (!class_respondsToSelector(object_getClass(device), s)) return false;
    return ((id (*)(id, SEL))objc_msgSend)(device, s) == nil;
}

// Dispozitivul unui obiect Metal prin getter-ul public -device (protocoalele MTLBinaryArchive și MTLDynamicLibrary).
static id ag_device_of(id object) {
    SEL s = sel_registerName("device");
    if (!object || !class_respondsToSelector(object_getClass(object), s)) return nil;
    return ((id (*)(id, SEL))objc_msgSend)(object, s);
}

// Unde Metal ar citi efectiv biblioteca (și abia apoi ar ajunge la sliceID): fișier obișnuit, citibil, nevid, la un URL
// de fișier. URL absent, cale inexistentă/necitibilă sau fișier gol păstrează eroarea proprie a Metal (aceeași regulă ca G5).
static bool ag_readable_file(id url) {
    if (!url) return false;
    SEL isf = sel_registerName("isFileURL"), fsr = sel_registerName("fileSystemRepresentation");
    Class c = object_getClass(url);
    if (!class_respondsToSelector(c, isf) || !class_respondsToSelector(c, fsr)) return false;
    if (!((BOOL (*)(id, SEL))objc_msgSend)(url, isf)) return false;
    const char *path = ((const char *(*)(id, SEL))objc_msgSend)(url, fsr);
    if (!path) return false;
    int fd = open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) return false;
    struct stat st;
    bool ok = fstat(fd, &st) == 0 && S_ISREG(st.st_mode) && st.st_size > 0;
    close(fd);
    return ok;
}

// NSError autoeliberat (convenția publică a parametrului NSError **): toți apelanții metodelor păzite îl primesc așa
// (metodele publice sau apelurile de coadă din ele). Fără domeniu, garda nu intervine.
static bool ag_error(id *error, NSErrorDomain domain, NSInteger code, NSString *what) {
    if (!error) return true;
    if (!domain) return false;
    NSDictionary *info = what ? [NSDictionary dictionaryWithObject:what forKey:NSLocalizedDescriptionKey] : nil;
    NSError *e = [NSError errorWithDomain:domain code:code userInfo:info];
    if (!e) return false;
    *error = e;
    return true;
}

static void ag_mark(const char *route) {
    if (atomic_fetch_add_explicit(&agRefusals, 1, memory_order_relaxed) < AG_REFUSAL_LOG_MAX)
        ag_diag("UNSUPPORTED_LEGACY " AG_REVISION " route=%s (device without target architecture; Metal failure returned instead of abort)", route);
}

static NSString *const agArchiveWhat = @"Binary archives are not supported on this device (no target device architecture)";
static NSString *const agLibraryWhat = @"Dynamic libraries are not supported on this device (no target device architecture)";

// ---------- cârligele ----------

static _Atomic(IMP) agDeserOrig, agLSerOrig, agDTypeOrig, agDInitOrig, agDSerOrig, agDSerOptOrig;

// 1. +[_MTLBinaryArchive deserializeBinaryArchiveHeader:fileData:linkResolver:device:] — fără parametru de eroare.
//    NO = antet nedeserializabil, eșecul propriu al Metal: +archiveTypeAtURL:device:error: întoarce atunci 0, fără eroare.
static BOOL ag_deser(id self, SEL cmd, void *header, uintptr_t data, uintptr_t resolver, id device) {
    if (ag_noarch(device)) { ag_mark("archive-deserialize"); return NO; }
    IMP o = atomic_load_explicit(&agDeserOrig, memory_order_acquire);
    return ((BOOL (*)(id, SEL, void *, uintptr_t, uintptr_t, id))o)(self, cmd, header, data, resolver, device);
}

// 2. -[_MTLBinaryArchive legacySerializeToURL:options:error:] — ramura serializării care cere sliceID.
static BOOL ag_lser(id self, SEL cmd, uintptr_t url, uintptr_t options, id *error) {
    if (ag_noarch(ag_device_of(self)) && ag_error(error, MTLBinaryArchiveDomain, MTLBinaryArchiveErrorInvalidFile, agArchiveWhat)) {
        ag_mark("archive-legacySerialize"); return NO;
    }
    IMP o = atomic_load_explicit(&agLSerOrig, memory_order_acquire);
    return ((BOOL (*)(id, SEL, uintptr_t, uintptr_t, id *))o)(self, cmd, url, options, error);
}

// 3. +[_MTLDynamicLibrary dynamicLibraryTypeAtURL:device:error:] — sliceID e chemat necondiționat (orice URL).
static uint64_t ag_dtype(id self, SEL cmd, uintptr_t url, id device, id *error) {
    if (ag_noarch(device) && ag_error(error, MTLDynamicLibraryDomain, MTLDynamicLibraryErrorUnsupported, agLibraryWhat)) {
        ag_mark("dylib-typeAtURL"); return 0;
    }
    IMP o = atomic_load_explicit(&agDTypeOrig, memory_order_acquire);
    return ((uint64_t (*)(id, SEL, uintptr_t, id, id *))o)(self, cmd, url, device, error);
}

// 4. -[_MTLDynamicLibrary initWithURL:device:options:error:] — un init care eșuează eliberează receptorul.
static id ag_dinit(id self, SEL cmd, id url, id device, uintptr_t options, id *error) {
    if (ag_readable_file(url) && ag_noarch(device) &&
        ag_error(error, MTLDynamicLibraryDomain, MTLDynamicLibraryErrorUnsupported, agLibraryWhat)) {
        ag_mark("dylib-initWithURL");
        ((void (*)(id, SEL))objc_msgSend)(self, sel_registerName("release"));
        return nil;
    }
    IMP o = atomic_load_explicit(&agDInitOrig, memory_order_acquire);
    return ((id (*)(id, SEL, id, id, uintptr_t, id *))o)(self, cmd, url, device, options, error);
}

// 5. și 6. -[_MTLDynamicLibrary serializeToURL:error:] și -serializeToURL:options:error: — ambele trimit direct
//    containerului, care cheamă sliceID.
static BOOL ag_dser(id self, SEL cmd, uintptr_t url, id *error) {
    if (ag_noarch(ag_device_of(self)) && ag_error(error, MTLDynamicLibraryDomain, MTLDynamicLibraryErrorUnsupported, agLibraryWhat)) {
        ag_mark("dylib-serialize"); return NO;
    }
    IMP o = atomic_load_explicit(&agDSerOrig, memory_order_acquire);
    return ((BOOL (*)(id, SEL, uintptr_t, id *))o)(self, cmd, url, error);
}
static BOOL ag_dsero(id self, SEL cmd, uintptr_t url, uintptr_t options, id *error) {
    if (ag_noarch(ag_device_of(self)) && ag_error(error, MTLDynamicLibraryDomain, MTLDynamicLibraryErrorUnsupported, agLibraryWhat)) {
        ag_mark("dylib-serializeOptions"); return NO;
    }
    IMP o = atomic_load_explicit(&agDSerOptOrig, memory_order_acquire);
    return ((BOOL (*)(id, SEL, uintptr_t, uintptr_t, id *))o)(self, cmd, url, options, error);
}

// ---------- forma metodelor (codificarea ObjC), fără UUID-uri ----------

static const char *ag_unqual(const char *p) {
    if (!p) return "";
    while (*p && strchr("rnNoORV", *p)) ++p;
    return p;
}
static bool ag_end(const char *p) {           // sufixe zecimale opționale (offset-uri), niciun al doilea tip
    while (*p >= '0' && *p <= '9') ++p;
    return *p == '\0';
}
static bool ag_obj(const char *t) {           // obiect ObjC (@ sau @"Clasă"), nu bloc (@?)
    const char *p = ag_unqual(t);
    if (*p++ != '@') return false;
    if (*p == '"') {
        ++p;
        while (*p && *p != '"') ++p;
        if (*p != '"') return false;
        ++p;
    }
    return ag_end(p);
}
static bool ag_errp(const char *t) {          // NSError ** (^@)
    const char *p = ag_unqual(t);
    return *p == '^' && ag_obj(p + 1);
}
static bool ag_int(const char *t) {           // întreg ≤ 64 de biți, într-un registru întreg
    const char *p = ag_unqual(t);
    return *p && strchr("cCsSiIlLqQB", *p) && ag_end(p + 1);
}
static bool ag_bool(const char *t) {
    const char *p = ag_unqual(t);
    return (*p == 'c' || *p == 'B') && ag_end(p + 1);
}
// Argument transmis neschimbat: orice valoare dintr-un registru întreg (obiect, pointer, șir C, clasă, selector, întreg).
// Exclus: float/double (registre XMM), structuri/uniuni/tablouri prin valoare, long double, bloc, vector.
static bool ag_word(const char *t) {
    const char *p = ag_unqual(t);
    if (ag_obj(p) || ag_int(p)) return true;
    if (*p == '^') return true;               // pointer la orice tip
    if ((*p == '*' || *p == '#' || *p == ':') && ag_end(p + 1)) return true;
    return false;
}

typedef bool (*AGCheck)(const char *);
typedef struct {
    const char *name, *cls, *sel;
    bool meta;
    unsigned nargs;                           // cu self și _cmd
    AGCheck ret, args[4];
    IMP hook;
    _Atomic(IMP) *orig;
} AGHook;

static AGHook agHooks[] = {
    { "deser",  "_MTLBinaryArchive",  "deserializeBinaryArchiveHeader:fileData:linkResolver:device:", true,  6, ag_bool, { ag_word, ag_word, ag_word, ag_obj }, (IMP)ag_deser,  &agDeserOrig },
    { "lser",   "_MTLBinaryArchive",  "legacySerializeToURL:options:error:",                         false, 5, ag_bool, { ag_word, ag_word, ag_errp, NULL },   (IMP)ag_lser,   &agLSerOrig },
    { "dtype",  "_MTLDynamicLibrary", "dynamicLibraryTypeAtURL:device:error:",                       true,  5, ag_int,  { ag_word, ag_obj, ag_errp, NULL },    (IMP)ag_dtype,  &agDTypeOrig },
    { "dinit",  "_MTLDynamicLibrary", "initWithURL:device:options:error:",                           false, 6, ag_obj,  { ag_obj, ag_obj, ag_word, ag_errp },  (IMP)ag_dinit,  &agDInitOrig },
    { "dser",   "_MTLDynamicLibrary", "serializeToURL:error:",                                       false, 4, ag_bool, { ag_word, ag_errp, NULL, NULL },      (IMP)ag_dser,   &agDSerOrig },
    { "dsero",  "_MTLDynamicLibrary", "serializeToURL:options:error:",                               false, 5, ag_bool, { ag_word, ag_word, ag_errp, NULL },   (IMP)ag_dsero,  &agDSerOptOrig },
};
#define AG_NHOOKS (sizeof agHooks / sizeof agHooks[0])

static bool ag_check_type(char *t, AGCheck check) {
    bool ok = t && check && check(t);
    free(t);
    return ok;
}
static bool ag_signature(Method m, const AGHook *h) {
    if (!m || method_getNumberOfArguments(m) != h->nargs) return false;
    if (!ag_check_type(method_copyReturnType(m), h->ret)) return false;
    if (!ag_check_type(method_copyArgumentType(m, 0), h->meta ? ag_word : ag_obj)) return false;   // self (clasă sau obiect)
    char *c = method_copyArgumentType(m, 1);
    bool cmdOK = c && ag_unqual(c)[0] == ':' && ag_end(ag_unqual(c) + 1);
    free(c);
    if (!cmdOK) return false;
    for (unsigned i = 2; i < h->nargs; ++i)
        if (!ag_check_type(method_copyArgumentType(m, i), h->args[i - 2])) return false;
    return true;
}
static bool ag_own(Class target, Method m) {   // metoda e a clasei, nu moștenită
    unsigned n = 0; Method *list = class_copyMethodList(target, &n); bool found = false;
    for (unsigned i = 0; i < n; ++i) if (list[i] == m) { found = true; break; }
    free(list);
    return found;
}
static bool ag_same_image(IMP imp, Class cls) {  // implementarea curentă e în imaginea clasei (Metal), nu un cârlig străin
    Dl_info a = {0}, b = {0};
    if (!imp || !dladdr((const void *)imp, &a) || !a.dli_fbase) return false;
    if (dladdr((const void *)cls, &b) && b.dli_fbase) return a.dli_fbase == b.dli_fbase;
    const char *img = class_getImageName(cls);   // rezervă: imaginea în care runtime-ul a înregistrat clasa
    return img && a.dli_fname && strcmp(img, a.dli_fname) == 0;
}

// 1 = instalat (sau deja instalat de noi), 0 = metoda lipsește sau are altă formă/proveniență (rămâne neatinsă).
static int ag_install_one(const AGHook *h, bool verbose) {
    Class c = objc_lookUpClass(h->cls);
    if (!c) { if (verbose) ag_diag("ADMISSION %s class %s absent", h->name, h->cls); return 0; }
    Class target = h->meta ? object_getClass((id)c) : c;
    SEL s = sel_registerName(h->sel);
    Method m = h->meta ? class_getClassMethod(c, s) : class_getInstanceMethod(c, s);
    if (verbose) ag_diag("ADMISSION %s %c[%s %s] types=%s", h->name, h->meta ? '+' : '-', h->cls, h->sel,
                         m && method_getTypeEncoding(m) ? method_getTypeEncoding(m) : "(none)");
    if (!m || !ag_own(target, m) || !ag_signature(m, h)) return 0;
    IMP old = method_getImplementation(m);
    if (old == h->hook) return atomic_load_explicit(h->orig, memory_order_acquire) != NULL;
    if (!ag_same_image(old, c)) return 0;
    atomic_store_explicit(h->orig, old, memory_order_release);
    IMP replaced = method_setImplementation(m, h->hook);
    if (replaced != old) {                     // altcineva a schimbat metoda între timp: o lăsăm cum era
        method_setImplementation(m, replaced);
        atomic_store_explicit(h->orig, replaced, memory_order_release);
        return 0;
    }
    return 1;
}

static _Atomic int agState;                    // 0 neinstalată, 1 în lucru, 2 gata; masca în agMask
static _Atomic int agMask;

// Întoarce masca cârligelor instalate (bitul i = agHooks[i]; toate = 63), -1 dacă e oprită, -2 dacă alt fir instalează.
GG_PUBLIC int gg_hao_archguard_install(void) {
    const char *off = getenv("GG_ARCHGUARD_DISABLE");
    if (off && off[0] == '1') { ag_diag("disabled " AG_REVISION); return -1; }
    int expected = 0;
    if (!atomic_compare_exchange_strong(&agState, &expected, 1))
        return atomic_load(&agState) == 2 ? atomic_load(&agMask) : -2;
    const char *v = getenv("GG_ARCHGUARD_VERBOSE");
    bool verbose = v && v[0] == '1';
    int mask = 0;
    @autoreleasepool {
        for (unsigned i = 0; i < AG_NHOOKS; ++i) if (ag_install_one(&agHooks[i], verbose)) mask |= 1 << i;
    }
    ag_diag("ADMISSION " AG_REVISION " mask=0x%02x deser=%d lser=%d dtype=%d dinit=%d dser=%d dsero=%d", mask,
            mask & 1, (mask >> 1) & 1, (mask >> 2) & 1, (mask >> 3) & 1, (mask >> 4) & 1, (mask >> 5) & 1);
    atomic_store(&agMask, mask);
    atomic_store(&agState, 2);
    return mask;
}
GG_PUBLIC unsigned gg_hao_archguard_refusals(void) { return atomic_load(&agRefusals); }
