#!/usr/bin/env python3
# GG-XCRUN-R1 (3): inlocuieste trap_dyld_versions din patch-ul R1 (header NULL / nativ -> raspunde dyld nativ, nu libxcrun).
# Argument: src/interpose.c (deja cu patch R1: sha daa6a530...). Idempotent.
import sys, hashlib
p = sys.argv[1]
src = open(p, encoding="utf-8").read()
if "GG-XCRUN-R1-versions-v2" in src:
    print("deja aplicat (v2)"); sys.exit(0)
h = hashlib.sha256(src.encode()).hexdigest()
if h != "daa6a530853af0790b9615e5a246968c9680671ccd152faa0333442b6c26dfbb":
    print("STOP: interpose.c nu e cel cu patch R1 (%s)" % h); sys.exit(2)
a = src.index("/* GG-XCRUN-R1-versions: dyld_get_image_versions")
b = src.index("/* libmacho's implicit-main-executable functions")
NEW = r'''/* GG-XCRUN-R1-versions-v2: dyld_get_image_versions(mh, ^(platform, sdk, minos)) from translated code.
 * xcrun asks it (dispatch_once block, entered by native libdispatch through hao_callback) for the versions of the
 * image that made the call, to learn the host OS version: natively that is libdispatch, whose minos/sdk are the
 * OS's. In translated code that caller's address is hao's return sentinel, no image, so the header query
 * answers NULL and dyld dereferences it. Guest images are not registered with dyld either.
 *  - MH a guest image: its own load commands (LC_BUILD_VERSION, LC_VERSION_MIN_*), like dyld reads them;
 *  - MH NULL (the caller was native, not a guest image): the host's system image, libdispatch, as the native
 *    caller of such a block is, answered by dyld itself;
 *  - any other MH is a native image: dyld answers.
 * dyld's answers are collected with a native block and handed to the guest's block one at a time. The guest
 * block's invoke is a guest function (a native thunk is mapped back to it). */
extern void dyld_get_image_versions(const struct mach_header *mh, void (^cb)(uint32_t platform, uint32_t sdk, uint32_t minos));
extern void dispatch_once_f(void *pred, void *ctx, void (*fn)(void *));
typedef struct { uint32_t n, platform[16], sdk[16], minos[16]; } ver_rec;
static void ver_add(ver_rec *r, uint32_t platform, uint32_t sdk, uint32_t minos)
{
    if (r->n >= 16) return;
    r->platform[r->n] = platform; r->sdk[r->n] = sdk; r->minos[r->n] = minos; r->n++;
}
static void trap_dyld_versions(hao_thread *t, uint64_t a)
{
    (void)a;
    hao_cpu *c = &t->cpu;
    uint64_t mh = c->x[0], blk = c->x[1];
    if (!blk) return;
    uint64_t inv = a64_xpac(*(uint64_t *)(uintptr_t)(blk + 16), false);
    uint64_t g = hao_guest_of_entry(inv);
    if (g) inv = g;
    if (!inv) return;
    ver_rec rec = {0};
    ver_rec *r = &rec;
    hao_image *im = mh ? hao_image_for_addr(mh) : NULL;
    if (im && im->base == mh) {
        const struct mach_header_64 *h = (const struct mach_header_64 *)(uintptr_t)mh;
        if (h->magic != MH_MAGIC_64) return;
        const struct load_command *lc = (const void *)(h + 1);
        for (uint32_t i = 0; i < h->ncmds && lc->cmdsize; i++, lc = (const void *)((const char *)lc + lc->cmdsize)) {
            if (lc->cmd == LC_BUILD_VERSION && lc->cmdsize >= sizeof(struct build_version_command)) {
                const struct build_version_command *b = (const void *)lc;
                ver_add(r, b->platform, b->sdk, b->minos);
            } else if ((lc->cmd == LC_VERSION_MIN_MACOSX || lc->cmd == LC_VERSION_MIN_IPHONEOS ||
                        lc->cmd == LC_VERSION_MIN_TVOS || lc->cmd == LC_VERSION_MIN_WATCHOS) &&
                       lc->cmdsize >= sizeof(struct version_min_command)) {
                const struct version_min_command *v = (const void *)lc;
                ver_add(r, lc->cmd == LC_VERSION_MIN_MACOSX ? 1 : lc->cmd == LC_VERSION_MIN_IPHONEOS ? 2 :
                           lc->cmd == LC_VERSION_MIN_TVOS ? 3 : 4, v->sdk, v->version);
            }
        }
    } else {
        const struct mach_header *nmh = mh ? (const struct mach_header *)(uintptr_t)mh
                                           : dyld_image_header_containing_address((const void *)dispatch_once_f);
        if (!nmh) return;
        dyld_get_image_versions(nmh, ^(uint32_t platform, uint32_t sdk, uint32_t minos) { ver_add(r, platform, sdk, minos); });
    }
    for (uint32_t k = 0; k < rec.n; k++) {
        uint64_t args[4] = {blk, rec.platform[k], rec.sdk[k], rec.minos[k]};
        hao_call_guest(t, inv, args, 4);
    }
}

'''
src = src[:a] + NEW + src[b:]
open(p, "w", encoding="utf-8").write(src)
print("aplicat v2: trap_dyld_versions inlocuit")
