/* GG-LEGACY-METAL-AIR-AMPLIFICATION r1 (Build E, candidat S4, 10.12.2026) — GG-ISS-060. Included by adapter.m after compiler_guard.h.
 *
 * Why: macOS 27 shaders (VFX, CoreRE, SceneKit, Compositor... 18 system libraries on MacBookPro9,1) declare vertex/fragment
 * inputs with the AIR kinds air.amplification_id / air.amplification_count (vertex amplification). The legacy GPU backends
 * restored by OCLP (GeForceAIRPlugin_real for Kepler; same plugin ABI for the HD 4000) predate vertex amplification and refuse
 * the whole pipeline: CompilerError 2 "Unhandled metadata type: air.amplification_id". Weather's dynamic background (VFX
 * particle_quad_vert, custom_mesh_vert) never compiles and VFX retries forever.
 * What: a legacy GPU has no vertex amplification, so every pipeline runs with amplification count 1: the id is always 0 and the
 * count always 1. In MTLCompilerService only, between OCLP's serialized-bitcode adapter and the real backend entry
 * MTLCompilerBuildRequestWithOptions (which receives an LLVM 3802 Module*), the module is cloned, each such argument is replaced
 * by its constant, removed from the function signature and from the stage metadata (later argument indices renumbered),
 * the clone is verified and passed on; the caller's module is never edited. The edited text is parsed in a context of its own
 * (in the caller's context every named type, e.g. struct._texture_2d_t, would come back renamed .0); module and context are
 * released together after the backend returns (gg_amp_release). Any refusal leaves the original module (the backend
 * then answers exactly as today). Same mechanism as the upstream compiler-entry translation (producer cache/metallib compat.c):
 * the real entry is obtained through dlsym by the plugin adapter, so dlsym is redirected only in the GOT of the legacy plugin
 * images loaded in MTLCompilerService (no file on disk is changed, no Apple or OCLP binary is modified).
 * Kill switch: GG_AIR_AMP_DISABLE. Reached through the trie, this image may run without initializers: lazy state only. */
#ifndef GG_AIR_AMPLIFICATION_H
#define GG_AIR_AMPLIFICATION_H
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include "diag.h"

#ifndef GG_AMP_STEP   /* the private test traces the steps; nothing in the adapter */
#define GG_AMP_STEP(s) ((void)0)
#endif
#define GG_AMP_LLVM "/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/3802/Libraries/libLLVM.dylib"
#define GG_AMP_ENTRY "MTLCompilerBuildRequestWithOptions"
#define GG_AMP_MAXARG 64

typedef void *GGRef;
#define GG_AMP_APIS(X) \
 X(GGRef,GetModuleContext,(GGRef)) X(GGRef,CloneModule,(GGRef)) X(void,DisposeModule,(GGRef)) \
 X(GGRef,ContextCreate,(void)) X(void,ContextDispose,(GGRef)) X(const char *,GetModuleIdentifier,(GGRef,size_t *)) \
 X(void,SetModuleIdentifier,(GGRef,const char *,size_t)) \
 X(char *,PrintModuleToString,(GGRef)) X(void,DisposeMessage,(char *)) X(int,ParseIRInContext,(GGRef,GGRef,GGRef *,char **)) \
 X(GGRef,CreateMemoryBufferWithMemoryRangeCopy,(const char *,size_t,const char *)) X(int,VerifyModule,(GGRef,int,char **)) \
 X(unsigned,GetNamedMetadataNumOperands,(GGRef,const char *)) X(void,GetNamedMetadataOperands,(GGRef,const char *,GGRef *)) \
 X(void,AddNamedMetadataOperand,(GGRef,const char *,GGRef)) X(unsigned,GetMDNodeNumOperands,(GGRef)) \
 X(void,GetMDNodeOperands,(GGRef,GGRef *)) X(const char *,GetMDString,(GGRef,unsigned *)) \
 X(GGRef,MDNodeInContext,(GGRef,GGRef *,unsigned)) X(GGRef,IsAMDNode,(GGRef)) X(GGRef,IsAFunction,(GGRef)) \
 X(GGRef,IsAConstantInt,(GGRef)) X(unsigned long long,ConstIntGetZExtValue,(GGRef)) X(GGRef,ConstInt,(GGRef,unsigned long long,int)) \
 X(GGRef,TypeOf,(GGRef)) X(int,GetTypeKind,(GGRef)) X(GGRef,Int32TypeInContext,(GGRef)) X(GGRef,GetElementType,(GGRef)) \
 X(GGRef,GetReturnType,(GGRef)) X(unsigned,CountParamTypes,(GGRef)) X(void,GetParamTypes,(GGRef,GGRef *)) \
 X(int,IsFunctionVarArg,(GGRef)) X(GGRef,FunctionType,(GGRef,GGRef *,unsigned,int)) X(GGRef,PointerType,(GGRef,unsigned)) \
 X(unsigned,GetPointerAddressSpace,(GGRef)) X(char *,PrintTypeToString,(GGRef)) \
 X(GGRef,GetParam,(GGRef,unsigned)) X(unsigned,CountParams,(GGRef)) X(GGRef,GetFirstBasicBlock,(GGRef)) \
 X(void,ReplaceAllUsesWith,(GGRef,GGRef)) X(const char *,GetValueName,(GGRef)) X(void,SetValueName,(GGRef,const char *)) \
 X(GGRef,GetFirstFunction,(GGRef)) X(GGRef,GetNextFunction,(GGRef))
#define GG_AMP_DECL(ret,name,args) static ret (*gg_L##name)args;
GG_AMP_APIS(GG_AMP_DECL)
#undef GG_AMP_DECL

static int gg_amp_int_kind = -1;
#define GG_AMP_NSTAGE 4   /* every stage list whose inputs may carry the kinds; mesh/object are rewritten the same way */
static const char *const gg_amp_stage[GG_AMP_NSTAGE] = {"air.vertex", "air.fragment", "air.mesh", "air.object"};

/* Resolves the C API from the LLVM image that built the module. 1 = ready. */
static int gg_amp_resolve(void *handle) {
    if (!handle) return 0;
#define GG_AMP_LOAD(ret,name,args) gg_L##name = (ret (*)args)dlsym(handle, "LLVM" #name); \
    if (!gg_L##name) { gg_diag("GG_E_AIR_AMP REFUSED reason=missing_api LLVM%s", #name); return 0; }
    GG_AMP_APIS(GG_AMP_LOAD)
#undef GG_AMP_LOAD
    return 1;
}

/* One amplification input of a stage function, as found in the stage metadata. */
struct gg_amp_hit {
    GGRef fn, top; unsigned named, pos, inputs_op, nparams;
    unsigned char drop[GG_AMP_MAXARG]; unsigned long long value[GG_AMP_MAXARG];
    char ref[520], *oldty, *newty;   /* "@name" as printed; the function's pointer type before and after */
};

static int gg_amp_is(GGRef s, const char *what) {
    unsigned n = 0; const char *k = s ? gg_LGetMDString(s, &n) : 0;
    return k && n == strlen(what) && !memcmp(k, what, n);
}
/* An input entry is {i32 index, kind, ...} or, when the input exists only under a function constant,
 * {i32 index, "air.function_constant", !{predicate}, kind, ...} (macOS 27 VFX: enable_vertex_amplification, ushort amp_id). */
static int gg_amp_kind(GGRef *eops, unsigned eo, unsigned long long *value) {
    unsigned at = (eo > 3 && gg_amp_is(eops[1], "air.function_constant")) ? 3 : 1;
    if (at >= eo) return 0;
    unsigned n = 0; const char *k = eops[at] ? gg_LGetMDString(eops[at], &n) : 0;
    if (!k) return 0;
    if (n == 20 && !memcmp(k, "air.amplification_id", 20)) { *value = 0; return 1; }
    if (n == 23 && !memcmp(k, "air.amplification_count", 23)) { *value = 1; return 1; }
    return 0;
}

/* Fills hits (at most max) with the stage functions that declare amplification inputs. Returns their number, -1 = refuse. */
static int gg_amp_scan(GGRef m, struct gg_amp_hit *hits, int max) {
    int found = 0;
    for (unsigned s = 0; s < GG_AMP_NSTAGE; s++) {
        unsigned n = gg_LGetNamedMetadataNumOperands(m, gg_amp_stage[s]);
        if (!n) continue;
        GGRef *tops = calloc(n, sizeof *tops); if (!tops) return -1;
        gg_LGetNamedMetadataOperands(m, gg_amp_stage[s], tops);
        for (unsigned t = 0; t < n; t++) {
            unsigned c = tops[t] ? gg_LGetMDNodeNumOperands(tops[t]) : 0;
            if (c < 2 || c > 16) continue;
            GGRef ops[16]; gg_LGetMDNodeOperands(tops[t], ops);
            if (!ops[0] || !gg_LIsAFunction(ops[0])) continue;
            for (unsigned j = 1; j < c; j++) {
                if (!ops[j] || !gg_LIsAMDNode(ops[j])) continue;
                unsigned ne = gg_LGetMDNodeNumOperands(ops[j]);
                if (!ne || ne > 4096) continue;
                GGRef *ents = calloc(ne, sizeof *ents); if (!ents) { free(tops); return -1; }
                gg_LGetMDNodeOperands(ops[j], ents);
                for (unsigned e = 0; e < ne; e++) {
                    if (!ents[e] || !gg_LIsAMDNode(ents[e]) || gg_LGetMDNodeNumOperands(ents[e]) < 2) continue;
                    unsigned eo = gg_LGetMDNodeNumOperands(ents[e]);
                    GGRef *eops = calloc(eo, sizeof *eops); if (!eops) { free(ents); free(tops); return -1; }
                    gg_LGetMDNodeOperands(ents[e], eops);
                    unsigned long long v;
                    if (eops[0] && gg_LIsAConstantInt(eops[0]) && gg_amp_kind(eops, eo, &v)) {
                        unsigned long long idx = gg_LConstIntGetZExtValue(eops[0]);
                        unsigned np = gg_LCountParams(ops[0]);
                        if (idx >= np || np > GG_AMP_MAXARG || found >= max) { free(eops); free(ents); free(tops); return -1; }
                        int h = -1;
                        for (int q = 0; q < found; q++) if (hits[q].fn == ops[0] && hits[q].named == s && hits[q].pos == t) h = q;
                        if (h < 0) {
                            h = found++; memset(&hits[h], 0, sizeof hits[h]);
                            hits[h].fn = ops[0]; hits[h].top = tops[t]; hits[h].named = s; hits[h].pos = t; hits[h].inputs_op = j; hits[h].nparams = np;
                        } else if (hits[h].inputs_op != j) { free(eops); free(ents); free(tops); return -1; }
                        hits[h].drop[idx] = 1; hits[h].value[idx] = v;
                    }
                    free(eops);
                }
                free(ents);
            }
        }
        free(tops);
    }
    return found;
}

/* Rewrites one hit in the clone c. The function keeps its identity, body and attributes: each amplification argument
 * gets its constant (all uses), is named gg.amp.drop.N (its unnamed-value number goes away with it) and leaves the
 * signature in the printed text (gg_amp_text). Only this LLVM C API is used: no function is created, moved or deleted,
 * no attribute is read or written (LLVM 3802 differs from later releases there). Returns the new top node, 0 = refuse. */
static GGRef gg_amp_rewrite(GGRef ctx, struct gg_amp_hit *h) {
    GG_AMP_STEP("rewrite: types");
    GGRef f = h->fn, pty = gg_LTypeOf(f), ft = gg_LGetElementType(pty);
    unsigned np = h->nparams, nn = 0;
    if (!ft || gg_LCountParamTypes(ft) != np || gg_LCountParams(f) != np || !gg_LGetFirstBasicBlock(f)) return 0;
    GGRef pt[GG_AMP_MAXARG], nt[GG_AMP_MAXARG]; gg_LGetParamTypes(ft, pt);
    for (unsigned i = 0; i < np; i++) {
        if (h->drop[i]) { if (gg_LGetTypeKind(pt[i]) != gg_amp_int_kind) return 0; }
        else nt[nn++] = pt[i];
    }
    const char *on = gg_LGetValueName(f);
    if (!on || !*on || strlen(on) > 500) return 0;
    int plain = !(on[0] >= '0' && on[0] <= '9');
    for (const char *q = on; *q; q++) {
        if (*q == '"' || *q == '\\' || (unsigned char)*q < 0x20 || (unsigned char)*q >= 0x7f) return 0;
        if (!((*q >= 'a' && *q <= 'z') || (*q >= 'A' && *q <= 'Z') || (*q >= '0' && *q <= '9') || *q == '.' || *q == '_' || *q == '$' || *q == '-')) plain = 0;
    }
    snprintf(h->ref, sizeof h->ref, plain ? "@%s" : "@\"%s\"", on);
    GG_AMP_STEP("rewrite: types to text");
    GGRef nft = gg_LFunctionType(gg_LGetReturnType(ft), nt, nn, gg_LIsFunctionVarArg(ft));
    char *o = gg_LPrintTypeToString(pty), *n = gg_LPrintTypeToString(gg_LPointerType(nft, gg_LGetPointerAddressSpace(pty)));
    h->oldty = o ? strdup(o) : 0; h->newty = n ? strdup(n) : 0;
    if (o) gg_LDisposeMessage(o);
    if (n) gg_LDisposeMessage(n);
    if (!h->oldty || !h->newty) return 0;
    GG_AMP_STEP("rewrite: arguments");
    unsigned c_top = gg_LGetMDNodeNumOperands(h->top); GGRef top[16]; gg_LGetMDNodeOperands(h->top, top);
    unsigned ne = gg_LGetMDNodeNumOperands(top[h->inputs_op]);
    for (unsigned i = 0; i < np; i++) {
        if (!h->drop[i]) continue;
        GGRef p = gg_LGetParam(f, i); char nm[32]; snprintf(nm, sizeof nm, "gg.amp.drop.%u", i);
        gg_LReplaceAllUsesWith(p, gg_LConstInt(pt[i], h->value[i], 0));
        gg_LSetValueName(p, nm);
    }
    GG_AMP_STEP("rewrite: metadata");
    GGRef *ents = calloc(ne + 1, sizeof *ents), *keep = calloc(ne + 1, sizeof *keep);
    if (!ents || !keep) { free(ents); free(keep); return 0; }
    gg_LGetMDNodeOperands(top[h->inputs_op], ents);
    /* the input list without the amplification entries, later indices renumbered */
    unsigned nk = 0;
    for (unsigned e = 0; e < ne; e++) {
        GGRef x = ents[e];
        if (x && gg_LIsAMDNode(x) && gg_LGetMDNodeNumOperands(x) >= 2 && gg_LGetMDNodeNumOperands(x) <= 64) {
            unsigned eo = gg_LGetMDNodeNumOperands(x); GGRef eops[64]; gg_LGetMDNodeOperands(x, eops);
            if (eops[0] && gg_LIsAConstantInt(eops[0])) {
                unsigned long long idx = gg_LConstIntGetZExtValue(eops[0]);
                if (idx < np && h->drop[idx]) continue;
                unsigned long long below = 0;
                for (unsigned long long b = 0; b < idx && b < np; b++) below += h->drop[b];
                if (below) { eops[0] = gg_LConstInt(gg_LTypeOf(eops[0]), idx - below, 0); x = gg_LMDNodeInContext(ctx, eops, eo); }
            }
        }
        keep[nk++] = x;
    }
    top[h->inputs_op] = gg_LMDNodeInContext(ctx, keep, nk);
    free(ents); free(keep);
    return gg_LMDNodeInContext(ctx, top, c_top);
}

/* s with every "<from><ref>" not followed by a name character replaced by "<to><ref>"; *count = replacements. */
static char *gg_amp_retype(const char *s, const char *from, const char *to, const char *ref, int *count) {
    size_t fl = strlen(from), tl = strlen(to), rl = strlen(ref), sl = strlen(s), cap = sl + 1, w = 0;
    char *pat = malloc(fl + 1 + rl + 1); if (!pat) return 0;
    snprintf(pat, fl + 1 + rl + 1, "%s %s", from, ref);
    const char *p = s, *q; *count = 0;
    while ((q = strstr(p, pat))) { char x = q[fl + 1 + rl]; if (!((x >= 'a' && x <= 'z') || (x >= 'A' && x <= 'Z') || (x >= '0' && x <= '9') || x == '.' || x == '_' || x == '$' || x == '-')) ++*count; p = q + 1; }
    if (tl > fl) cap += (size_t)*count * (tl - fl);
    char *out = malloc(cap); if (!out) { free(pat); return 0; }
    p = s;
    while ((q = strstr(p, pat))) {
        char x = q[fl + 1 + rl];
        size_t pre = (size_t)(q - p); memcpy(out + w, p, pre); w += pre;
        if (!((x >= 'a' && x <= 'z') || (x >= 'A' && x <= 'Z') || (x >= '0' && x <= '9') || x == '.' || x == '_' || x == '$' || x == '-')) {
            memcpy(out + w, to, tl); w += tl; out[w++] = ' '; memcpy(out + w, ref, rl); w += rl;
        } else { memcpy(out + w, q, fl + 1 + rl); w += fl + 1 + rl; }
        p = q + fl + 1 + rl;
    }
    memcpy(out + w, p, strlen(p) + 1);
    free(pat);
    return out;
}

/* The define line of h's function without its gg.amp.drop.N parameters. Returns the new text (s freed), 0 = refuse. */
static char *gg_amp_signature(char *s, const struct gg_amp_hit *h) {
    unsigned want = 0; for (unsigned i = 0; i < h->nparams; i++) want += h->drop[i];
    char key[530]; snprintf(key, sizeof key, " %s(", h->ref);
    char *at = 0;
    for (char *q = strstr(s, key); q; q = strstr(q + 1, key)) {
        char *ls = q; while (ls > s && ls[-1] != '\n') ls--;
        if (!strncmp(ls, "define ", 7)) { if (at) return 0; at = q; }   /* exactly one definition */
    }
    if (!at) return 0;
    char *open = at + strlen(key) - 1, *p = open + 1, *close = 0;
    int depth = 0, str = 0;
    for (; *p && *p != '\n'; p++) {
        if (str) { if (*p == '"') str = 0; continue; }
        if (*p == '"') str = 1;
        else if (*p == '(' || *p == '[' || *p == '{' || *p == '<') depth++;
        else if (*p == ')' || *p == ']' || *p == '}' || *p == '>') { if (!depth && *p == ')') { close = p; break; } depth--; }
    }
    if (!close) return 0;
    size_t sl = strlen(s); char *out = malloc(sl + 1); if (!out) return 0;
    size_t w = (size_t)(open + 1 - s); memcpy(out, s, w);
    unsigned removed = 0, kept = 0; char *b = open + 1; depth = 0; str = 0;
    for (p = open + 1; p <= close; p++) {
        int end = p == close;
        if (!end) {
            if (str) { if (*p == '"') str = 0; continue; }
            if (*p == '"') { str = 1; continue; }
            if (*p == '(' || *p == '[' || *p == '{' || *p == '<') { depth++; continue; }
            if (*p == ')' || *p == ']' || *p == '}' || *p == '>') { depth--; continue; }
            if (*p != ',' || depth) continue;
        }
        char *t0 = b, *t1 = p; while (t0 < t1 && *t0 == ' ') t0++; while (t1 > t0 && t1[-1] == ' ') t1--;
        const char *mark = 0; for (char *m = t0; m + 13 <= t1; m++) if (!memcmp(m, "%gg.amp.drop.", 13)) mark = m;
        int drop = 0;
        if (mark) { const char *d = mark + 13; while (d < t1 && *d >= '0' && *d <= '9') d++; drop = d == t1 && d > mark + 13; }
        if (drop) removed++;
        else if (t1 > t0) { if (kept++) { memcpy(out + w, ", ", 2); w += 2; } memcpy(out + w, t0, (size_t)(t1 - t0)); w += (size_t)(t1 - t0); }
        b = p + 1;
    }
    if (removed != want) { free(out); return 0; }
    memcpy(out + w, close, sl - (size_t)(close - s) + 1);
    free(s);
    return out;
}

/* Items of a printed named-metadata line "!name = !{!a, !b}": start/end offsets of each item inside text. */
static int gg_amp_items(const char *text, const char *name, size_t *ls, size_t *le, size_t *is, size_t *ie, int max) {
    char key[64]; snprintf(key, sizeof key, "\n!%s = !{", name);
    const char *p = strstr(text, key); if (!p) return -1;
    *ls = (size_t)(p + 1 - text); p += strlen(key);
    const char *end = strchr(p, '}'); if (!end) return -1;
    const char *eol = strchr(end, '\n'); *le = (size_t)((eol ? eol : end + 1) - text);
    int n = 0;
    while (p < end && n < max) {
        while (*p == ' ' || *p == ',') p++;
        const char *q = p; while (q < end && *q != ',') q++;
        const char *r = q; while (r > p && r[-1] == ' ') r--;
        is[n] = (size_t)(p - text); ie[n] = (size_t)(r - text); n++; p = q;
    }
    return n;
}

/* The clone with every amplification input removed, or the original (any doubt = the original, unchanged). */
static void gg_amp_free_hits(struct gg_amp_hit *hits, int n) {
    if (hits) for (int i = 0; i < n; i++) { free(hits[i].oldty); free(hits[i].newty); }
    free(hits);
}
static GGRef gg_amp_prepare(GGRef original, int *nfunc) {
    enum { MAXH = 64 };
    struct gg_amp_hit *hits = calloc(MAXH, sizeof *hits);
    if (nfunc) *nfunc = 0;
    if (!hits) return original;
    GG_AMP_STEP("scan original");
    int n = gg_amp_scan(original, hits, MAXH);
    if (n <= 0) { if (n < 0) gg_diag("GG_E_AIR_AMP REFUSED reason=scan"); gg_amp_free_hits(hits, MAXH); return original; }
    GGRef ctx = gg_LGetModuleContext(original);
    if (gg_amp_int_kind < 0) gg_amp_int_kind = gg_LGetTypeKind(gg_LInt32TypeInContext(ctx));
    GG_AMP_STEP("clone");
    GGRef c = gg_LCloneModule(original);
    if (!c) { gg_amp_free_hits(hits, MAXH); return original; }
    GG_AMP_STEP("scan clone");
    if (gg_amp_scan(c, hits, MAXH) != n) { gg_LDisposeModule(c); gg_amp_free_hits(hits, MAXH); return original; }
    for (int i = 0; i < n; i++) {
        GGRef top = gg_amp_rewrite(ctx, &hits[i]);
        if (!top) { gg_diag("GG_E_AIR_AMP REFUSED reason=rewrite function=%d", i); gg_LDisposeModule(c); gg_amp_free_hits(hits, MAXH); return original; }
        gg_LAddNamedMetadataOperand(c, "gg.air.amp.new", top);
    }
    GG_AMP_STEP("print clone");
    char *text = gg_LPrintModuleToString(c);
    GG_AMP_STEP("dispose clone");
    gg_LDisposeModule(c);
    if (!text) { gg_amp_free_hits(hits, MAXH); return original; }
    /* the stage lists point to the new top nodes; the temporary list goes away */
    size_t tl = strlen(text), ls, le, nls, nle;
    size_t nis[MAXH], nie[MAXH];
    GG_AMP_STEP("edit text");
    int nn = gg_amp_items(text, "gg.air.amp.new", &nls, &nle, nis, nie, MAXH);
    char *out = (nn == n) ? malloc(tl + 1) : 0;
    int ok = out != 0;
    if (ok) memcpy(out, text, tl + 1);
    GG_AMP_STEP("edit text: signatures");
    for (int i = 0; i < n && ok; i++) {   /* each rewritten function: its definition and every typed reference to it */
        char *o2 = gg_amp_signature(out, &hits[i]);
        if (!o2) { gg_diag("GG_E_AIR_AMP REFUSED reason=signature function=%d", i); ok = 0; break; }
        out = o2;
        int cnt = 0; o2 = gg_amp_retype(out, hits[i].oldty, hits[i].newty, hits[i].ref, &cnt);
        if (!o2 || !cnt) { free(o2); gg_diag("GG_E_AIR_AMP REFUSED reason=retype function=%d", i); ok = 0; break; }
        free(out); out = o2;
    }
    GG_AMP_STEP("edit text: stage lists");
    if (ok) {
        for (unsigned s = 0; s < GG_AMP_NSTAGE && ok; s++) {
            size_t is[1024], ie[1024];
            int k = gg_amp_items(out, gg_amp_stage[s], &ls, &le, is, ie, 1024);
            int any = 0; for (int i = 0; i < n; i++) any |= hits[i].named == s;
            if (!any) continue;
            if (k <= 0) { ok = 0; break; }
            /* rebuild the line: "!name = !{" items "}" */
            size_t cap = (le - ls) + (size_t)n * 32 + 64; char *line = malloc(cap); if (!line) { ok = 0; break; }
            int w = snprintf(line, cap, "!%s = !{", gg_amp_stage[s]);
            for (int it = 0; it < k; it++) {
                const char *src = out + is[it]; size_t sl = ie[it] - is[it];
                for (int i = 0; i < n; i++) if (hits[i].named == s && hits[i].pos == (unsigned)it) { src = text + nis[i]; sl = nie[i] - nis[i]; }
                if ((size_t)w + sl + 4 >= cap) { ok = 0; break; }
                w += snprintf(line + w, cap - (size_t)w, "%s%.*s", it ? ", " : "", (int)sl, src);
            }
            if (ok) {
                w += snprintf(line + w, cap - (size_t)w, "}");
                size_t ol = strlen(out); char *o2 = malloc(ol - (le - ls) + (size_t)w + 1);
                if (!o2) ok = 0;
                else { memcpy(o2, out, ls); memcpy(o2 + ls, line, (size_t)w); memcpy(o2 + ls + w, out + le, ol - le + 1); free(out); out = o2; }
            }
            free(line);
        }
        if (ok) {  /* drop the temporary named list */
            size_t a, b, ti[MAXH], te[MAXH];
            if (gg_amp_items(out, "gg.air.amp.new", &a, &b, ti, te, MAXH) == n) {
                size_t ol = strlen(out); if (b < ol && out[b] == '\n') b++;
                memmove(out + a, out + b, ol - b + 1);
            } else ok = 0;
        }
    }
    gg_LDisposeMessage(text);
    GGRef m2 = 0, ctx2 = 0; char *err = 0;
    if (ok) {  /* a context of its own: named types keep their exact names */
        size_t idl = 0; const char *id = gg_LGetModuleIdentifier(original, &idl);
        GG_AMP_STEP("reparse");
        ctx2 = gg_LContextCreate();
        GGRef buf = ctx2 ? gg_LCreateMemoryBufferWithMemoryRangeCopy(out, strlen(out), "gg-air-amp") : 0;
        if (!buf || gg_LParseIRInContext(ctx2, buf, &m2, &err)) { gg_diag("GG_E_AIR_AMP REFUSED reason=reparse %.160s", err ? err : "?"); ok = 0; m2 = 0; }
        else gg_LSetModuleIdentifier(m2, id ? id : "", id ? idl : 0);
        if (err) { gg_LDisposeMessage(err); err = 0; }
    }
    free(out);
    GG_AMP_STEP("verify");
    if (ok && gg_LVerifyModule(m2, 2, &err)) { gg_diag("GG_E_AIR_AMP REFUSED reason=verify %.160s", err ? err : "?"); ok = 0; }
    if (err) gg_LDisposeMessage(err);
    if (ok) { struct gg_amp_hit *again = calloc(MAXH, sizeof *again); ok = again && gg_amp_scan(m2, again, MAXH) == 0; free(again); if (!ok) gg_diag("GG_E_AIR_AMP REFUSED reason=residual"); }
    if (!ok) { if (m2) gg_LDisposeModule(m2); if (ctx2) gg_LContextDispose(ctx2); gg_amp_free_hits(hits, MAXH); return original; }
    if (nfunc) *nfunc = n;
    gg_amp_free_hits(hits, MAXH);
    return m2;
}

/* Releases a clone returned by gg_amp_prepare (never the caller's module): the module, then its own context. */
static void gg_amp_release(GGRef m) { GGRef c = gg_LGetModuleContext(m); gg_LDisposeModule(m); gg_LContextDispose(c); }

#ifndef GG_AIR_AMP_NO_HOOK
/* ---- the hook: MTLCompilerService only ---------------------------------------------------------------------------------- */
typedef int (*gg_amp_entry_fn)(uint64_t, uint64_t, uint64_t, uint64_t, void *, uint64_t, uint64_t, uint64_t, uint64_t, uint64_t, uint64_t, uint64_t);
#define GG_AMP_SLOTS 4
static void *gg_amp_real[GG_AMP_SLOTS];
static pthread_mutex_t gg_amp_lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_once_t gg_amp_api_once = PTHREAD_ONCE_INIT;
static int gg_amp_api_ok, gg_amp_disabled, gg_amp_calls, gg_amp_rewritten;

static void gg_amp_api_init(void) {
    gg_amp_disabled = getenv("GG_AIR_AMP_DISABLE") != 0;
    gg_amp_api_ok = !gg_amp_disabled && gg_amp_resolve(dlopen(GG_AMP_LLVM, RTLD_LAZY | RTLD_NOLOAD));
}

static int gg_amp_call(int i, uint64_t a0, uint64_t a1, uint64_t a2, uint64_t a3, void *module, uint64_t a5, uint64_t a6,
                       uint64_t a7, uint64_t a8, uint64_t a9, uint64_t a10, uint64_t a11) {
    gg_amp_entry_fn real = (gg_amp_entry_fn)__atomic_load_n(&gg_amp_real[i], __ATOMIC_ACQUIRE);
    (void)pthread_once(&gg_amp_api_once, gg_amp_api_init);
    void *use = module; int nf = 0;
    if (gg_amp_api_ok && module) use = gg_amp_prepare(module, &nf);
    if (use != module) {
        int c = __atomic_add_fetch(&gg_amp_rewritten, 1, __ATOMIC_RELAXED);
        if (c <= 8) gg_diag("GG_E_AIR_AMP REWRITTEN functions=%d count=%d", nf, c);
    }
    int r = real(a0, a1, a2, a3, use, a5, a6, a7, a8, a9, a10, a11);
    if (use != module) gg_amp_release(use);
    return r;
}
#define GG_AMP_W(i) static int gg_amp_w##i(uint64_t a0, uint64_t a1, uint64_t a2, uint64_t a3, void *m, uint64_t a5, uint64_t a6, \
    uint64_t a7, uint64_t a8, uint64_t a9, uint64_t a10, uint64_t a11) { return gg_amp_call(i, a0, a1, a2, a3, m, a5, a6, a7, a8, a9, a10, a11); }
GG_AMP_W(0) GG_AMP_W(1) GG_AMP_W(2) GG_AMP_W(3)
static void *const gg_amp_wrapper[GG_AMP_SLOTS] = {(void *)gg_amp_w0, (void *)gg_amp_w1, (void *)gg_amp_w2, (void *)gg_amp_w3};

static int gg_amp_links_llvm(const void *addr) {   /* the real entry's image links the 3802 LLVM the module comes from */
    Dl_info d; if (!dladdr(addr, &d) || !d.dli_fbase) return 0;
    const struct mach_header_64 *mh = d.dli_fbase; if (mh->magic != MH_MAGIC_64) return 0;
    const struct load_command *lc = (const void *)(mh + 1);
    for (uint32_t i = 0; i < mh->ncmds; i++, lc = (const void *)((const char *)lc + lc->cmdsize)) {
        if (lc->cmd != LC_LOAD_DYLIB && lc->cmd != LC_REEXPORT_DYLIB && lc->cmd != LC_LOAD_WEAK_DYLIB) continue;
        const struct dylib_command *dc = (const void *)lc;
        if (!strcmp((const char *)lc + dc->dylib.name.offset, GG_AMP_LLVM)) return 1;
    }
    return 0;
}

static void *gg_amp_dlsym(void *handle, const char *name) {
    void *r = dlsym(handle, name);
    if (!r || !name || strcmp(name, GG_AMP_ENTRY) || !gg_amp_links_llvm(r)) return r;
    pthread_mutex_lock(&gg_amp_lock);
    int slot = -1;
    for (int i = 0; i < GG_AMP_SLOTS && slot < 0; i++) if (gg_amp_real[i] == r) slot = i;
    for (int i = 0; i < GG_AMP_SLOTS && slot < 0; i++) if (!gg_amp_real[i]) { __atomic_store_n(&gg_amp_real[i], r, __ATOMIC_RELEASE); slot = i; }
    pthread_mutex_unlock(&gg_amp_lock);
    Dl_info d; memset(&d, 0, sizeof d); (void)dladdr(r, &d);
    const char *img = d.dli_fname ? (strrchr(d.dli_fname, '/') ? strrchr(d.dli_fname, '/') + 1 : d.dli_fname) : "?";
    gg_diag("GG_E_AIR_AMP ENTRY %s image=%s slot=%d", slot >= 0 ? "wrapped" : "FULL", img, slot);
    return slot >= 0 ? gg_amp_wrapper[slot] : r;
}

/* The GOT of a legacy plugin image (not in the shared cache): its dlsym slot goes to gg_amp_dlsym. */
static void gg_amp_add_image(const struct mach_header *mh0, intptr_t slide) {
    (void)slide;
    const struct mach_header_64 *mh = (const void *)mh0;
    if (!mh || mh->magic != MH_MAGIC_64 || (mh->flags & 0x80000000u) || (mh->filetype != MH_DYLIB && mh->filetype != MH_BUNDLE)) return;
    Dl_info d; if (!dladdr(mh, &d) || !d.dli_fname) return;
    const char *p = d.dli_fname;
    if (strncmp(p, "/System/Library/Extensions/", 27) && !strstr(p, "/MTLCompiler.framework/Versions/3802/")) return;
    void *target = (void *)dlsym, *repl = (void *)gg_amp_dlsym; int patched = 0;
    static const char *const seg[3] = {"__DATA_CONST", "__DATA", "__AUTH_CONST"};
    static const char *const sec[3] = {"__got", "__la_symbol_ptr", "__auth_got"};
    /* 4 KiB on every Intel Mac. Not sysconf: reached through the trie, this image calls the cache copy of libsystem_c, whose
     * page-size answer comes from the never-initialized cache copy of libsystem_kernel (GG-LIVE-LIBSYSTEM). */
    const long pg = 4096;
    for (int s = 0; s < 3; s++) for (int t = 0; t < 3; t++) {
        unsigned long size = 0; uint8_t *data = getsectiondata(mh, seg[s], sec[t], &size);
        if (!data || size < 8) continue;
        for (unsigned long o = 0; o + 8 <= size; o += 8) {
            void **slotp = (void **)(data + o);
            if (*slotp != target) continue;
            uintptr_t a = (uintptr_t)slotp & ~(uintptr_t)(pg - 1);
            if (mprotect((void *)a, (size_t)pg, PROT_READ | PROT_WRITE)) continue;
            *slotp = repl; patched++;
            if (s != 1) (void)mprotect((void *)a, (size_t)pg, PROT_READ);
        }
    }
    if (patched) gg_diag("GG_E_AIR_AMP ARMED r1 image=%s slots=%d", strrchr(p, '/') ? strrchr(p, '/') + 1 : p, patched);
}

static pthread_once_t gg_amp_once = PTHREAD_ONCE_INIT;
static void gg_amp_install_once(void) {
    if (getenv("GG_AIR_AMP_DISABLE")) { gg_diag("GG_E_AIR_AMP DISABLED env=GG_AIR_AMP_DISABLE"); return; }
    _dyld_register_func_for_add_image(gg_amp_add_image);
}
/* Called by the compiler gate at the first request, in MTLCompilerService only, before any backend is loaded or called. */
static void gg_amp_install(void) { (void)pthread_once(&gg_amp_once, gg_amp_install_once); }
#endif
#endif
