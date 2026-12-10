#ifndef GG_CACHE_PROVIDER_H
#define GG_CACHE_PROVIDER_H
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include <stdatomic.h>
#include <mach-o/loader.h>
#ifndef GG_CACHE_TEST
#ifndef GG_CACHE_PATH /* r5b: overridable only for the private qualification build */
#define GG_CACHE_PATH "/usr/lib/hao/libGGMetalABI.dylib"
#endif
/* G5 / identitate r5 (GG-ISS-024): two admitted adapter builds.
 *   variant 1 = BAC8CC00 (R7R2R3, no archive guard; kept for rollback) -> the identity keeps its own guard copy.
 *   variant 2 = D7513343 (G5 = R7R2R3 + archive guard in gg_metal_abi_prepare) -> the adapter owns the guard;
 *               the identity must NOT install a second copy. Any other UUID: not admitted (unchanged). */
static _Atomic int gg_cache_variant;
static bool gg_cache_uuid(const void *p) {
    static const unsigned char expected[16]={0xba,0xc8,0xcc,0x00,0xa7,0x17,0x30,0x2d,0xbe,0x12,0x80,0xdc,0xc1,0x52,0x4b,0x96};
    static const unsigned char expected_g5[16]={0xd7,0x51,0x33,0x43,0x8e,0xe1,0x3f,0xab,0x8f,0xd5,0x51,0x02,0xed,0x90,0x40,0x6b};
    static const unsigned char expected_g5_glpin[16]={0xec,0xa7,0xa4,0xa4,0xce,0xf7,0x39,0x69,0x87,0x75,0x50,0x6b,0x73,0x75,0xd0,0xce}; /* r5d: G5 + GLPIN r2, aceeași gardă de arhivă */
    static const unsigned char expected_r6c[16]={0x41,0x54,0x9e,0x3b,0x08,0x27,0x3d,0xef,0x97,0xd0,0xd3,0x4d,0xd7,0xca,0x1f,0x39}; /* r5e: R6C = G5 + GLPIN r2 + NATIVE-EXPORTS + KEPLER-NATIVE-ADMIT */
    static const unsigned char expected_s2[16]={0x17,0xb4,0xa9,0xe9,0xcf,0x23,0x3f,0x07,0xa5,0x48,0xc5,0xb6,0x75,0x6b,0x91,0x46}; /* r5f: S2 = R6C + GLPIN r4 (GG-LEGACY-GL-TSD-GUARD r4, doar trie) */
    static const unsigned char expected_s3[16]={0xf6,0x8f,0x36,0xc2,0xac,0xb3,0x36,0x58,0xaf,0xa3,0xa0,0x1b,0x65,0x2a,0x2b,0xda}; /* r5g: S3 = S2 + GG-METAL-COMPILER-GUARD r1 + GG-METAL-ABI-DIAG-QUIET r1 */
    static const unsigned char expected_s4[16]={0x4d,0xef,0x39,0x49,0xbe,0xf5,0x30,0x69,0x9b,0xe1,0x4c,0xaf,0x83,0xc9,0x57,0x37}; /* r5h: S4 = S3 + GG-LEGACY-METAL-AIR-AMPLIFICATION r1 */
    const struct mach_header_64 *h=p;
    if (!h || h->magic!=MH_MAGIC_64 || h->cputype!=CPU_TYPE_X86_64 || h->sizeofcmds>1u<<20 || h->ncmds>h->sizeofcmds/8) return false;
    const unsigned char *q=(const unsigned char *)(h+1), *end=q+h->sizeofcmds;
    for (uint32_t k=0;k<h->ncmds;k++) {
        if (end-q<8) return false;
        const struct load_command *lc=(const void*)q;
        if (lc->cmdsize<8 || lc->cmdsize>(size_t)(end-q)) return false;
        if (lc->cmd==LC_UUID) {
            if (lc->cmdsize!=sizeof(struct uuid_command)) return false;
            const uint8_t *u=((const struct uuid_command*)lc)->uuid;
            if (!memcmp(u,expected,16)) {atomic_store(&gg_cache_variant,1);return true;}
            if (!memcmp(u,expected_g5,16) || !memcmp(u,expected_g5_glpin,16) || !memcmp(u,expected_r6c,16) || !memcmp(u,expected_s2,16) || !memcmp(u,expected_s3,16) || !memcmp(u,expected_s4,16)) {atomic_store(&gg_cache_variant,2);return true;}
            return false;
        }
        q+=lc->cmdsize;
    }
    return false;
}
#else
static _Atomic int gg_cache_variant;
static bool gg_cache_uuid(const void *p) {return p!=NULL;}
#endif
static bool gg_cache_functions(void *h,int (**status)(void),int (**prepare)(void)) {
    if (!h) return false;
    *status=(int(*)(void))dlsym(h,"gg_metal_abi_status");
    *prepare=(int(*)(void))dlsym(h,"gg_metal_abi_prepare");
    Dl_info a,b;
    return *status && *prepare && dladdr((void*)*status,&a) && dladdr((void*)*prepare,&b) &&
        a.dli_fbase==b.dli_fbase && a.dli_fname && !strcmp(a.dli_fname,GG_CACHE_PATH) && gg_cache_uuid(a.dli_fbase);
}
static void *gg_cache_open(void) {
    int (*status)(void),(*prepare)(void);
    /* The caller has already successfully opened a graphics provider. */
    void *h=dlopen(GG_CACHE_PATH,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if (!h) {(void)dlerror();return NULL;}
    if (!gg_cache_functions(h,&status,&prepare)) {dlclose(h);(void)dlerror();return NULL;}
    return h; /* Keep exactly one owning handle while swizzles may be installed. */
}
static bool gg_cache_admit(void *h) {
    int (*status)(void),(*prepare)(void);
    if (!gg_cache_functions(h,&status,&prepare)) {(void)dlerror();return false;}
    return status()==1 || (prepare()==1 && status()==1);
}
#endif
