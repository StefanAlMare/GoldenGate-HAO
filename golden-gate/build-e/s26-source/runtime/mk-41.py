# MBP91 ISS-063: 41 GG-HAO-SEL-BOUNDARY-TYPED r1, editările peste arborele L17+40 (L18b).
# Înlocuiește ghicitul pe valori din GG-CORE-OBJC-SEL-BOUNDARY r1 (orice x0-x7 al oricărei chemări native)
# cu înlocuirea doar în registrele al căror tip e SEL. Fără resturi: vechea semnătură hao_dsc_sel_args dispare.
import sys
from pathlib import Path
R = Path(sys.argv[1])
def ed(f, pairs):
    p = R / f; s = p.read_text()
    for a, b in pairs:
        assert s.count(a) == 1, (f, s.count(a), a[:90]); s = s.replace(a, b)
    p.write_text(s)

ed('src/dsc.c', [
('''#include "hao/runtime.h"
#include "near_map.h"
#include <fcntl.h>
''', '''#include "hao/runtime.h"
#include "hao/bridge.h"
#include "near_map.h"
#include <dlfcn.h>
#include <fcntl.h>
'''),
(''' * unpatched are counted and named (-v, HAO_BRIDGE_CHECK); objc_msgSend maps
 * a selector string of the cache that still reaches it (hao_dsc_sel_*), and
 * so does every native call or trap in x0-x7 (hao_dsc_sel_args). */''',
''' * unpatched are counted and named (-v, HAO_BRIDGE_CHECK); objc_msgSend maps
 * a selector string of the cache that still reaches it (hao_dsc_sel_*), and
 * so does a native call or trap in its SEL-typed registers (hao_dsc_sel_args,
 * GG-HAO-SEL-BOUNDARY-TYPED). */'''),
('''/* GG-CORE-OBJC-SEL-BOUNDARY r1: the same selector strings in the argument
 * registers of every native call and trap, not only in objc_msgSend's x1.
 * The native runtime knows a selector by its native address alone, so a
 * string hao could not patch reaching class_addMethod, class_replaceMethod,
 * class_getInstanceMethod, sel_isEqual, a native IMP's SEL argument, ...
 * names a selector nothing else uses: CoreRE adds _REArcObject's -dealloc
 * under such a `dealloc` (dsc: "not patched: a reader that is no selector
 * load"), the native release then finds NSObject's -dealloc, which frees
 * the object CoreRE built inside its C++ owner ("pointer being freed was
 * not allocated", GG-ISS-032). Only a register holding the start of a
 * string of the range (the byte before it a terminator) is mapped; stack
 * arguments and selectors stored in memory keep their value. */
uint64_t hao_dsc_sels_mapped_args;

void hao_dsc_sel_args(uint64_t *x, uint64_t pc)
{
    for (int k = 0; k < 8; k++) {
        uint64_t a = x[k], off = a - hao_dsc_sel_lo;
        if (off >= hao_dsc_sel_span) continue;
        const char *str = (const char *)(uintptr_t)a;
        if (!str[0] || (off && str[-1])) continue;   /* not the start of a selector string */
        uint64_t left = hao_dsc_sel_span - off, lim = left < 4096 ? left : 4096;
        if (strnlen(str, lim) == lim) continue;
        x[k] = (uint64_t)(uintptr_t)sel_registerName(str);
        __atomic_fetch_add(&hao_dsc_sels_mapped_args, 1, __ATOMIC_RELAXED);
        if (hao_opt.bridge_check) {
            hao_diag_prefix(HAO_DIAG);
            fprintf(HAO_DIAG, "dsc: x%d of the native call or trap %#llx: the arm64e cache's selector string %s at %#llx "
                    "mapped to the native selector\\n", k, (unsigned long long)pc, str, (unsigned long long)a);
        }
    }
}
''', '''/* GG-HAO-SEL-BOUNDARY-TYPED r1 (replaces the value guess of GG-CORE-OBJC-SEL-BOUNDARY r1): the same
 * selector strings in the argument registers of a native call or trap, not only in objc_msgSend's x1,
 * but only in a register whose type is SEL. The native runtime knows a selector by its native address
 * alone, so a string hao could not patch reaching class_addMethod, class_replaceMethod,
 * class_getInstanceMethod, sel_isEqual, a native IMP's SEL argument, ... names a selector nothing else
 * uses: CoreRE adds _REArcObject's -dealloc under such a `dealloc` (dsc: "not patched: a reader that is
 * no selector load"), the native release then finds NSObject's -dealloc, which frees the object CoreRE
 * built inside its C++ owner ("pointer being freed was not allocated", GG-ISS-032).
 * r1 mapped any of x0-x7 that held the start of a string of the range, whatever its type: a value is no
 * address, and a tagged pointer or an integer equal to such an address was replaced by a selector.
 * NSNumber 32960760 is 0x1f6f0f837, where the 27.2 cache's "_invalidatePath" starts: logd_reporter
 * passed it to objc_claimAutoreleasedReturnValue and objc_retain met a selector (GG-ISS-063). The
 * registers that are SEL by type: x1 and each ':' argument of the native method whose IMP is called
 * (its encoding, hao_objc_imp_types: the call's receiver and selector), each ':' argument of a native
 * block's signature, and the SEL parameters of the C functions in sel_params (libobjc's and
 * Foundation's, as their headers declare them). Stack arguments and selectors stored in memory keep
 * their value; a register of another type keeps it too (counted in hao_dsc_sels_untyped). */
uint64_t hao_dsc_sels_mapped_args, hao_dsc_sels_untyped;

/* the C functions with SEL parameters: bit k is argument k (objc/runtime.h, objc/message.h,
 * Foundation/NSObjCRuntime.h); a name that starts with `prefix` and ends there or at '_' counts too */
static const struct { const char *name; uint8_t mask, prefix; } sel_params[] = {
    {"sel_getName", 1, 0}, {"sel_isMapped", 1, 0}, {"sel_isEqual", 3, 0}, {"NSStringFromSelector", 1, 0},
    {"class_getInstanceMethod", 2, 0}, {"class_getClassMethod", 2, 0}, {"class_getMethodImplementation", 2, 0},
    {"class_getMethodImplementation_stret", 2, 0}, {"class_respondsToSelector", 2, 0}, {"class_addMethod", 2, 0},
    {"class_replaceMethod", 2, 0}, {"class_lookupMethod", 2, 0}, {"class_respondsToMethod", 2, 0},
    {"protocol_getMethodDescription", 2, 0}, {"objc_getAssociatedObject", 2, 0}, {"objc_setAssociatedObject", 2, 0},
    {"objc_opt_respondsToSelector", 2, 0}, {"objc_msgSend", 2, 1}, {"objc_msgSendSuper", 2, 1},
    {"objc_msgSendSuper2", 2, 1}, {"objc_msgLookup", 2, 1}, {"objc_msgLookupSuper2", 2, 1},
    {"_objc_msgForward", 2, 1},
};

static unsigned sel_mask_name(const char *name)
{
    if (!name) return 0;
    for (size_t k = 0; k < sizeof sel_params / sizeof *sel_params; k++) {
        size_t n = strlen(sel_params[k].name);
        if (!strncmp(name, sel_params[k].name, n) && (!name[n] || (sel_params[k].prefix && name[n] == '_')))
            return sel_params[k].mask;
    }
    return 0;
}

/* one type of an ObjC type encoding and its frame offset; NULL at a malformed end */
static const char *enc_skip(const char *s)
{
    while (*s && strchr("rnNoORVAj!", *s)) s++;
    char open = *s, close = open == '{' ? '}' : open == '(' ? ')' : open == '[' ? ']' : 0;
    if (!open) return NULL;
    if (close) {
        int depth = 0;
        do {
            if (!*s) return NULL;
            if (*s == open) depth++;
            else if (*s == close) depth--;
            else if (*s == '"') { const char *q = strchr(s + 1, '"'); if (!q) return NULL; s = q; }
            s++;
        } while (depth);
    } else if (open == '^') {
        if (!(s = enc_skip(s + 1))) return NULL;
        return s;   /* the pointee's skip took the offset */
    } else if (open == '@') {
        s++;
        if (*s == '"') { const char *q = strchr(s + 1, '"'); if (!q) return NULL; s = q + 1; }
        else if (*s == '?') { s++; if (*s == '<') { const char *q = strchr(s, '>'); if (!q) return NULL; s = q + 1; } }
    } else if (open == 'b') {
        s++;
        while (*s >= '0' && *s <= '9') s++;
        return s;
    } else s++;
    if (*s == '-') s++;
    while (*s >= '0' && *s <= '9') s++;
    return s;
}

/* bit k: argument register xk holds a SEL by the encoding (the result first, then the arguments). An
 * aggregate's placement is the ABI's, not counted here: the mask stops before it. */
static unsigned sel_mask_types(const char *enc)
{
    unsigned mask = 0, gp = 0;
    const char *s = enc ? enc_skip(enc) : NULL;
    while (s && *s && gp < 8) {
        const char *q = s;
        while (*q && strchr("rnNoORVAj!", *q)) q++;
        if (*q == '{' || *q == '(' || *q == '[') break;
        if (*q == ':') mask |= 1u << gp;
        if (*q != 'f' && *q != 'd' && *q != 'D') gp++;
        s = enc_skip(s);
    }
    return mask;
}

/* the start of a selector string of the cache in x, or NULL */
static const char *sel_string_at(uint64_t a)
{
    uint64_t off = a - hao_dsc_sel_lo;
    if (off >= hao_dsc_sel_span) return NULL;
    const char *str = (const char *)(uintptr_t)a;
    if (!str[0] || (off && str[-1])) return NULL;   /* not the start of a selector string */
    uint64_t left = hao_dsc_sel_span - off, lim = left < 4096 ? left : 4096;
    return strnlen(str, lim) == lim ? NULL : str;
}

/* x[0..7] of the native call or trap at pc, in place. `trap`: the trap's import name (NULL for a native
 * call); `code`: the native code the call reaches (pc, or the trap's argument), whose method or block
 * types it. */
void hao_dsc_sel_args(uint64_t *x, uint64_t pc, const char *trap, uint64_t code)
{
    const char *str[8];
    unsigned cand = 0;
    for (int k = 0; k < 8; k++)
        if ((str[k] = sel_string_at(x[k]))) cand |= 1u << k;
    if (!cand) return;
    unsigned typed = 0;
    if (trap) typed = sel_mask_name(trap[0] == '_' ? trap + 1 : trap);
    if (!typed && code) {
        uint64_t sel = cand & 2 ? (uint64_t)(uintptr_t)sel_registerName(str[1]) : x[1];
        const char *enc = hao_objc_imp_types(x[0], sel, code);
        if (enc) typed = 2 | sel_mask_types(enc);
        else if ((enc = hao_native_block_sig(x[0], code))) typed = sel_mask_types(enc);
        else if (!trap) {
            Dl_info i;
            if (dladdr((const void *)(uintptr_t)code, &i) && i.dli_sname && (uint64_t)(uintptr_t)i.dli_saddr == code)
                typed = sel_mask_name(i.dli_sname);
        }
    }
    for (int k = 0; k < 8; k++) {
        if (!(cand >> k & 1)) continue;
        bool map = typed >> k & 1;
        if (map) x[k] = (uint64_t)(uintptr_t)sel_registerName(str[k]);
        __atomic_fetch_add(map ? &hao_dsc_sels_mapped_args : &hao_dsc_sels_untyped, 1, __ATOMIC_RELAXED);
        if (hao_opt.bridge_check) {
            hao_diag_prefix(HAO_DIAG);
            fprintf(HAO_DIAG, "dsc: x%d of the native call or trap %#llx%s%s: the arm64e cache's selector string %s at %#llx %s\\n",
                    k, (unsigned long long)pc, trap ? " " : "", trap ? trap : "", str[k], (unsigned long long)(uintptr_t)str[k],
                    map ? "mapped to the native selector" : "kept: the register is no SEL by type");
        }
    }
}
'''),
('''        /* not silently wrong: objc_msgSend maps such a selector in x1 (hao_dsc_sel_map), every native call
         * and trap in x0-x7 (hao_dsc_sel_args, GG-CORE-OBJC-SEL-BOUNDARY) */''',
'''        /* not silently wrong: objc_msgSend maps such a selector in x1 (hao_dsc_sel_map), a native call
         * or trap in its SEL-typed registers (hao_dsc_sel_args, GG-HAO-SEL-BOUNDARY-TYPED) */'''),
])

ed('include/hao/runtime.h', [
('''/* hao_dsc_sel_args: the same for x[0..7] of a native call or trap at pc, in place (counted in
 * hao_dsc_sels_mapped_args); only a register holding the start of such a string. */
extern uint64_t hao_dsc_sels_mapped_args;
void hao_dsc_sel_args(uint64_t *x, uint64_t pc);''',
'''/* hao_dsc_sel_args: the same for x[0..7] of a native call or trap at pc, in place, in the registers
 * whose type is SEL (GG-HAO-SEL-BOUNDARY-TYPED): `trap` its import name or NULL, `code` the native
 * code it reaches. Counted in hao_dsc_sels_mapped_args; a register of another type that holds the
 * start of such a string keeps its value (hao_dsc_sels_untyped). */
extern uint64_t hao_dsc_sels_mapped_args, hao_dsc_sels_untyped;
void hao_dsc_sel_args(uint64_t *x, uint64_t pc, const char *trap, uint64_t code);'''),
])

ed('src/runtime.c', [
('''    {   /* GG-CORE-OBJC-SEL-BOUNDARY: an arm64e cache selector string in x0-x7 becomes the native selector
         * (dsc.c hao_dsc_sel_args), for traps (class_addMethod, ...) and native functions alike */
        uint64_t lo = hao_dsc_sel_lo, span = hao_dsc_sel_span;
        if (__builtin_expect((c->x[0] - lo < span) | (c->x[1] - lo < span) | (c->x[2] - lo < span) | (c->x[3] - lo < span) |
                             (c->x[4] - lo < span) | (c->x[5] - lo < span) | (c->x[6] - lo < span) | (c->x[7] - lo < span), 0))
            hao_dsc_sel_args(c->x, pc);
    }''',
'''    {   /* GG-HAO-SEL-BOUNDARY-TYPED: an arm64e cache selector string in a SEL-typed register becomes the
         * native selector (dsc.c hao_dsc_sel_args), for traps (class_addMethod, ...) and native functions alike */
        uint64_t lo = hao_dsc_sel_lo, span = hao_dsc_sel_span;
        if (__builtin_expect((c->x[0] - lo < span) | (c->x[1] - lo < span) | (c->x[2] - lo < span) | (c->x[3] - lo < span) |
                             (c->x[4] - lo < span) | (c->x[5] - lo < span) | (c->x[6] - lo < span) | (c->x[7] - lo < span), 0))
            sel_args(c, pc);
    }'''),
('''bool hao_is_trap(uint64_t pc)
{
    return trap_base && pc >= (uint64_t)(uintptr_t)trap_base && pc < (uint64_t)(uintptr_t)trap_base + TRAP_SLOTS * 16;
}
''', '''bool hao_is_trap(uint64_t pc)
{
    return trap_base && pc >= (uint64_t)(uintptr_t)trap_base && pc < (uint64_t)(uintptr_t)trap_base + TRAP_SLOTS * 16;
}

/* GG-HAO-SEL-BOUNDARY-TYPED: a trap is typed by its import name and the code its argument names, a
 * native call by its own code (dsc.c hao_dsc_sel_args) */
__attribute__((noinline, cold)) static void sel_args(hao_cpu *c, uint64_t pc)
{
    if (hao_is_trap(pc)) {
        int k = (int)((pc - (uint64_t)(uintptr_t)trap_base) / 16);
        hao_dsc_sel_args(c->x, pc, traps[k].name ? traps[k].name : "(trap)", traps[k].arg);
    } else hao_dsc_sel_args(c->x, pc, NULL, pc);
}
'''),
])

ed('src/bridge.c', [
('''    fprintf(f, "objc cache selectors mapped=%llu (native call arguments %llu); ",
            (unsigned long long)__atomic_load_n(&hao_dsc_sels_mapped, __ATOMIC_RELAXED),
            (unsigned long long)__atomic_load_n(&hao_dsc_sels_mapped_args, __ATOMIC_RELAXED));''',
'''    fprintf(f, "objc cache selectors mapped=%llu (native call arguments %llu, kept untyped %llu); ",
            (unsigned long long)__atomic_load_n(&hao_dsc_sels_mapped, __ATOMIC_RELAXED),
            (unsigned long long)__atomic_load_n(&hao_dsc_sels_mapped_args, __ATOMIC_RELAXED),
            (unsigned long long)__atomic_load_n(&hao_dsc_sels_untyped, __ATOMIC_RELAXED));'''),
])

ed('tests/host/dscselhoist.c', [
('''    finish("msgSend range fallback and unterminated boundary");
''', '''    finish("msgSend range fallback and unterminated boundary");
    sel_args_typed();
'''),
('''static void setup(bool split)
{''', '''static void setup(bool split);
static void finish(const char *name);

/* GG-HAO-SEL-BOUNDARY-TYPED (GG-ISS-063): a register holding a value equal to the address where a
 * selector string of the range starts is mapped only where its type is SEL. The string sits where a
 * tagged NSNumber's bits point: (v << 8) | 0x37. */
static void sel_args_typed(void)
{
    setup(false);
    hao_dsc_sel_lo = (uint64_t)(uintptr_t)(mem + 0x4000); hao_dsc_sel_span = 0x2000;
    uint64_t at = ((uint64_t)(uintptr_t)(mem + 0x5000) & ~0xffull) + 0x37;
    ((char *)(uintptr_t)at)[-1] = 0;
    strcpy((char *)(uintptr_t)at, "_invalidatePath");
    uint64_t want = (uint64_t)(uintptr_t)sel_registerName("_invalidatePath");
    uint64_t x[8] = {at, 0x1f6f0f8, 0, 0x10, 0x10, 0, 0, 0xc};
    // the call ISS-063 met: objc_claimAutoreleasedReturnValue(tagged NSNumber), a function without SEL
    hao_dsc_sel_args(x, 0x1000, NULL, (uint64_t)(uintptr_t)dlsym(RTLD_DEFAULT, "objc_claimAutoreleasedReturnValue"));
    CHECK(x[0] == at);
    CHECK(hao_dsc_sels_untyped == 1 && hao_dsc_sels_mapped_args == 0);
    // a trap of a function without SEL: kept
    x[0] = at; hao_dsc_sel_args(x, 0x1000, "_objc_retain", 0);
    CHECK(x[0] == at);
    // the same string in the SEL parameters of a trap: class_addMethod x1, sel_isEqual x0 and x1
    x[0] = 0; x[1] = at; hao_dsc_sel_args(x, 0x1000, "_class_addMethod", 0);
    CHECK(x[1] == want);
    x[0] = at; x[1] = at; hao_dsc_sel_args(x, 0x1000, "_sel_isEqual", 0);
    CHECK(x[0] == want && x[1] == want);
    x[0] = 0; x[1] = at; hao_dsc_sel_args(x, 0x1000, "_objc_msgSendSuper2_stret", 0);
    CHECK(x[1] == want);
    x[0] = 0; x[1] = at; hao_dsc_sel_args(x, 0x1000, "_objc_msgSendNot", 0);
    CHECK(x[1] == at);
    // a native function found by its symbol: sel_getName(x0) mapped, x1 of it kept
    x[0] = at; x[1] = at; hao_dsc_sel_args(x, 0x1000, NULL, (uint64_t)(uintptr_t)dlsym(RTLD_DEFAULT, "sel_getName"));
    CHECK(x[0] == want && x[1] == at);
    // a native method's IMP called bare: x1 and the ':' arguments of its encoding, not the others
    Class nso = objc_getClass("NSObject");
    id obj = class_createInstance(nso, 0);
    uint64_t imp = (uint64_t)(uintptr_t)class_getMethodImplementation(nso, sel_registerName("respondsToSelector:"));
    x[0] = (uint64_t)(uintptr_t)obj; x[1] = at; x[2] = at; x[3] = at;
    hao_dsc_sel_args(x, 0x1000, NULL, imp);
    CHECK(x[0] == (uint64_t)(uintptr_t)obj);
    CHECK(x[2] == want && x[3] == at);
    // the encodings the mask reads
    CHECK(sel_mask_types("v24@0:8@16") == 2);
    CHECK(sel_mask_types("B24@0:8:16") == 6);
    CHECK(sel_mask_types("v40@0:8d16:24@32") == 6);
    CHECK(sel_mask_types("v48@0:8{CGPoint=dd}16:32") == 2);
    CHECK(sel_mask_types("@\\"NSString\\"24@0:8^{x=i}16:24") == 10);
    CHECK(sel_mask_types("v16@?0:8") == 2);
    CHECK(sel_mask_name("objc_msgSend") == 2 && sel_mask_name("objc_msgSend_debug") == 2);
    CHECK(sel_mask_name("objc_retain") == 0 && sel_mask_name("class_addMethods") == 0);
    finish("typed selector arguments (ISS-063 tagged NSNumber kept)");
}

static void setup(bool split)
{'''),
])
