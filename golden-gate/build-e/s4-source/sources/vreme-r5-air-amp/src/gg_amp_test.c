/* GG-AIR-AMP-Test r1 — private test of GG-LEGACY-METAL-AIR-AMPLIFICATION r1 against the MacBook's own LLVM 3802 (copy).
 * usage: gg_amp_test <libLLVM.dylib 3802> <output dir> [default.metallib]   Final line: GG_AIR_AMP_TEST=PASS|FAIL n/m
 * With a metallib, every AIR module in it is also read by the same LLVM and passed through the rewrite: modules that declare
 * amplification inputs must come back rewritten and verified, all the others untouched. */
#include <sys/stat.h>
#define GG_AIR_AMP_NO_HOOK 1
#include <signal.h>
#include <execinfo.h>
#include <unistd.h>
static const char *volatile gg_step = "start";
#define GG_AMP_STEP(s) (gg_step = (s))
#include "air_amplification.h"
static void on_crash(int sig) {   /* the step and the native stack go to the report: one run says where 3802 differs */
    char m[256]; int l = snprintf(m, sizeof m, "\n  CRASH signal %d at step: %s\n", sig, gg_step);
    if (write(1, m, (size_t)l) < 0) {} void *bt[48]; int n = backtrace(bt, 48); backtrace_symbols_fd(bt, n, 1);
    l = snprintf(m, sizeof m, "GG_AIR_AMP_TEST=FAIL crash at step: %s\n", gg_step); if (write(1, m, (size_t)l) < 0) {} _exit(3);
}
static GGRef (*T_ContextCreate)(void); static void (*T_ContextDispose)(GGRef);
static GGRef (*T_WriteBitcodeToMemoryBuffer)(GGRef); static int (*T_ParseBitcodeInContext)(GGRef, GGRef, GGRef *, char **);
static const char *(*T_GetBufferStart)(GGRef); static size_t (*T_GetBufferSize)(GGRef);
static GGRef (*T_GetNamedFunction)(GGRef, const char *); static void (*T_DisposeMemoryBuffer)(GGRef);
static int pass, total; static const char *outdir;
static void check(int ok, const char *what) { total++; pass += ok != 0; printf("  %s %s\n", ok ? "PASS" : "FAIL", what); }
static GGRef parse(GGRef ctx, const char *ir) {
    GGRef m = 0; char *e = 0; GGRef b = gg_LCreateMemoryBufferWithMemoryRangeCopy(ir, strlen(ir), "test");
    if (gg_LParseIRInContext(ctx, b, &m, &e)) { printf("  parse: %s\n", e ? e : "?"); return 0; }
    return m;
}
static void save(GGRef m, const char *name) {
    char p[2048]; snprintf(p, sizeof p, "%s/%s", outdir, name); char *t = gg_LPrintModuleToString(m);
    FILE *f = fopen(p, "w"); if (f && t) fputs(t, f); if (f) fclose(f); if (t) gg_LDisposeMessage(t);
}
static const char *HEAD =
 "target datalayout = \"e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32\"\n"
 "target triple = \"air64-apple-macosx10.15.0\"\n"
 "%struct.Out = type { <4 x float>, <2 x float> }\n%struct._texture_2d_t = type opaque\n"
 "@views = internal addrspace(2) constant [2 x <4 x float>] [<4 x float> <float 1.0, float 1.0, float 1.0, float 1.0>, <4 x float> zeroinitializer], align 16\n";
static const char *AMP =
 "define %struct.Out @particle_quad_vert(<4 x float> addrspace(1)* noalias nocapture readonly %pos, i32 %amp, i32 %vid) #0 {\n"
 "entry:\n  %p = getelementptr inbounds <4 x float>, <4 x float> addrspace(1)* %pos, i32 %vid\n"
 "  %v = load <4 x float>, <4 x float> addrspace(1)* %p, align 16\n  %a = zext i32 %amp to i64\n"
 "  %m = getelementptr inbounds [2 x <4 x float>], [2 x <4 x float>] addrspace(2)* @views, i64 0, i64 %a\n"
 "  %w = load <4 x float>, <4 x float> addrspace(2)* %m, align 16\n  %c = icmp eq i32 %amp, 0\n  br i1 %c, label %one, label %two\n"
 "one:\n  %r = fmul <4 x float> %v, %w\n  br label %exit\n"
 "two:\n  br label %exit\n"
 "exit:\n  %x = phi <4 x float> [ %r, %one ], [ %v, %two ]\n  %o = insertvalue %struct.Out undef, <4 x float> %x, 0\n  ret %struct.Out %o\n}\n"
 "@fc_amp = internal addrspace(2) global i8 0, align 1\n"
 "define <4 x float> @custom_frag(<4 x float> %c, i32 %count, %struct._texture_2d_t addrspace(1)* nocapture readonly %tex, i16 zeroext %aid) #0 {\n"
 "entry:\n  %f = uitofp i32 %count to float\n  %g = uitofp i16 %aid to float\n  %h = fadd float %f, %g\n  %s = insertelement <4 x float> %c, float %h, i32 3\n  ret <4 x float> %s\n}\n"
 "define %struct.Out @plain_vert(i32 %vid) #0 {\nentry:\n  ret %struct.Out zeroinitializer\n}\n"
 "attributes #0 = { nounwind }\n"
 "!air.vertex = !{!0, !20}\n!air.fragment = !{!10}\n!air.version = !{!30}\n"
 "!0 = !{%struct.Out (<4 x float> addrspace(1)*, i32, i32)* @particle_quad_vert, !1, !4}\n"
 "!1 = !{!2, !3}\n!2 = !{!\"air.position\", !\"air.arg_type_name\", !\"float4\", !\"air.arg_name\", !\"position\"}\n"
 "!3 = !{!\"air.vertex_output\", !\"generated(uv)\", !\"air.arg_type_name\", !\"float2\", !\"air.arg_name\", !\"uv\"}\n"
 "!4 = !{!5, !6, !7}\n"
 "!5 = !{i32 0, !\"air.buffer\", !\"air.location_index\", i32 0, i32 1, !\"air.read\", !\"air.address_space\", i32 1, !\"air.arg_type_size\", i32 16, !\"air.arg_type_align_size\", i32 16, !\"air.arg_type_name\", !\"float4\", !\"air.arg_name\", !\"pos\"}\n"
 "!6 = !{i32 1, !\"air.amplification_id\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"amp\"}\n"
 "!7 = !{i32 2, !\"air.vertex_id\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"vid\"}\n"
 "!10 = !{<4 x float> (<4 x float>, i32, %struct._texture_2d_t addrspace(1)*, i16)* @custom_frag, !11, !13}\n!11 = !{!12}\n"
 "!12 = !{!\"air.render_target\", i32 0, i32 0, !\"air.arg_type_name\", !\"float4\"}\n"
 "!13 = !{!14, !15, !17, !16}\n"
 "!14 = !{i32 0, !\"air.fragment_input\", !\"user(locn0)\", !\"air.center\", !\"air.perspective\", !\"air.arg_type_name\", !\"float4\", !\"air.arg_name\", !\"c\"}\n"
 "!15 = !{i32 1, !\"air.amplification_count\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"count\"}\n"
 "!17 = !{i32 2, !\"air.texture\", !\"air.location_index\", i32 0, i32 1, !\"air.sample\", !\"air.arg_type_name\", !\"texture2d<float, sample>\", !\"air.arg_name\", !\"tex\"}\n"
 "!16 = !{i32 3, !\"air.function_constant\", !18, !\"air.amplification_id\", !\"air.arg_type_name\", !\"ushort\", !\"air.arg_name\", !\"aid\"}\n"
 "!18 = !{i8 addrspace(2)* @fc_amp, !\"bool\", !\"enable_vertex_amplification\"}\n"
 "!20 = !{%struct.Out (i32)* @plain_vert, !1, !21}\n!21 = !{!22}\n"
 "!22 = !{i32 0, !\"air.vertex_id\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"vid\"}\n"
 "!30 = !{i32 2, i32 3, i32 0}\n";
static const char *PLAIN =
 "define %struct.Out @plain_vert(i32 %vid) #0 {\nentry:\n  ret %struct.Out zeroinitializer\n}\nattributes #0 = { nounwind }\n"
 "!air.vertex = !{!20}\n!1 = !{}\n!20 = !{%struct.Out (i32)* @plain_vert, !1, !21}\n!21 = !{!22}\n"
 "!22 = !{i32 0, !\"air.vertex_id\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"vid\"}\n";
static const char *BADTYPE =
 "define %struct.Out @bad_vert(float %amp) #0 {\nentry:\n  ret %struct.Out zeroinitializer\n}\nattributes #0 = { nounwind }\n"
 "!air.vertex = !{!20}\n!1 = !{}\n!20 = !{%struct.Out (float)* @bad_vert, !1, !21}\n!21 = !{!22}\n"
 "!22 = !{i32 0, !\"air.amplification_id\", !\"air.arg_type_name\", !\"uint\", !\"air.arg_name\", !\"amp\"}\n";
static char *cat2(const char *a, const char *b) { size_t x = strlen(a), y = strlen(b); char *r = malloc(x + y + 1); memcpy(r, a, x); memcpy(r + x, b, y + 1); return r; }
static void metallib(const char *path) {
    FILE *f = fopen(path, "rb"); struct stat st;
    if (!f || fstat(fileno(f), &st) || st.st_size < 64) { check(0, "metallib readable"); if (f) fclose(f); return; }
    unsigned char *b = malloc((size_t)st.st_size); size_t len = fread(b, 1, (size_t)st.st_size, f); fclose(f);
    int mods = 0, unread = 0, amp = 0, amp_read = 0, rewritten = 0, verified = 0, roundtrip = 0, clean = 0, plain = 0, plain_kept = 0, saved = 0;
    char first_err[200] = "";
    for (size_t i = 0; i + 20 <= len; i++) {
        if (b[i] != 0xDE || b[i + 1] != 0xC0 || b[i + 2] != 0x17 || b[i + 3] != 0x0B) continue;
        uint32_t off, sz; memcpy(&off, b + i + 8, 4); memcpy(&sz, b + i + 12, 4);
        if (off > len || sz > len || i + off + sz > len || sz < 8 || memcmp(b + i + off, "BC\xC0\xDE", 4)) continue;
        const unsigned char *bc = b + i + off; mods++;
        int has = 0; for (size_t k = 0; k + 20 <= sz && !has; k++) has = bc[k] == 'a' && !memcmp(bc + k, "air.amplification_", 18);
        amp += has;
        GGRef ctx = T_ContextCreate(), buf = gg_LCreateMemoryBufferWithMemoryRangeCopy((const char *)bc, sz, "metallib"), m = 0; char *e = 0;
        if (T_ParseBitcodeInContext(ctx, buf, &m, &e) || !m) {
            unread++; if (!first_err[0] && e) snprintf(first_err, sizeof first_err, "%s", e);
            if (e) { gg_LDisposeMessage(e); } T_DisposeMemoryBuffer(buf); T_ContextDispose(ctx); continue;
        }
        T_DisposeMemoryBuffer(buf);
        int nf = 0; GGRef r = gg_amp_prepare(m, &nf);
        if (!has) { plain++; plain_kept += r == m; if (r != m) gg_amp_release(r); }
        else {
            amp_read++;
            if (r != m) {
                rewritten++; char *ve = 0;
                if (!gg_LVerifyModule(r, 2, &ve)) verified++; else if (ve) printf("    verify: %.200s\n", ve);
                if (ve) gg_LDisposeMessage(ve);
                GGRef wb = T_WriteBitcodeToMemoryBuffer(r), back = 0; char *be = 0; GGRef c3 = T_ContextCreate();
                if (wb && !T_ParseBitcodeInContext(c3, wb, &back, &be) && back) { roundtrip++; int n3 = 0; clean += gg_amp_prepare(back, &n3) == back; gg_LDisposeModule(back); }
                if (be) { gg_LDisposeMessage(be); } if (wb) { T_DisposeMemoryBuffer(wb); } T_ContextDispose(c3);
                for (GGRef fn = gg_LGetFirstFunction(r); fn; fn = gg_LGetNextFunction(fn)) {
                    GGRef o = gg_LGetFirstBasicBlock(fn) ? T_GetNamedFunction(m, gg_LGetValueName(fn)) : 0;
                    if (o && gg_LCountParams(o) != gg_LCountParams(fn))
                        printf("    rewritten: %s (%u → %u arguments)\n", gg_LGetValueName(fn), gg_LCountParams(o), gg_LCountParams(fn));
                }
                if (saved < 2) { char n1[64], n2[64]; snprintf(n1, sizeof n1, "3-metallib-%d-original.ll", saved); snprintf(n2, sizeof n2, "3-metallib-%d-rewritten.ll", saved);
                                 save(m, n1); save(r, n2); saved++; }
                gg_amp_release(r);
            }
        }
        gg_LDisposeModule(m); T_ContextDispose(ctx);
    }
    free(b);
    printf("  metallib: %d AIR modules, %d declare amplification inputs; read by this LLVM: %d (%d with amplification), not readable %d%s%s\n",
           mods, amp, mods - unread, amp_read, unread, first_err[0] ? " — first error: " : "", first_err);
    check(mods > 0, "the metallib holds AIR modules");
    if (amp_read == 0) { printf("  INFO no amplification module is readable directly by this LLVM (OCLP converts the bitcode before the backend); only the synthetic tests count\n"); return; }
    check(rewritten == amp_read, "every readable module with amplification inputs is rewritten");
    check(verified == rewritten && roundtrip == rewritten && clean == rewritten, "every rewritten module verifies, round-trips through bitcode and is clean on a second pass");
    check(plain_kept == plain, "every module without amplification inputs is passed as is");
}
int main(int argc, char **argv) {
    if (argc < 3) { printf("usage: %s libLLVM.dylib outdir\n", argv[0]); return 2; }
    outdir = argv[2];
    setvbuf(stdout, 0, _IONBF, 0); signal(SIGSEGV, on_crash); signal(SIGBUS, on_crash); signal(SIGILL, on_crash); signal(SIGABRT, on_crash); signal(SIGTRAP, on_crash);
    void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    if (!h) { printf("GG_AIR_AMP_TEST=FAIL dlopen %s\n", dlerror()); return 1; }
#define T(n) *(void **)&T_##n = dlsym(h, "LLVM" #n); if (!T_##n) { printf("GG_AIR_AMP_TEST=FAIL missing LLVM%s\n", #n); return 1; }
    T(ContextCreate) T(ContextDispose) T(WriteBitcodeToMemoryBuffer) T(ParseBitcodeInContext) T(GetBufferStart) T(GetBufferSize) T(GetNamedFunction) T(DisposeMemoryBuffer)
    check(gg_amp_resolve(h), "the 3802 LLVM image has every C function the rewrite uses");
    Dl_info d; if (dladdr((void *)gg_LCloneModule, &d)) printf("  LLVM: %s\n", d.dli_fname);
    GGRef ctx = T_ContextCreate();
    { /* only a newer LLVM (cross-check off the Mac) has this: the AIR test IR uses typed pointers, as LLVM 3802 does */
      void (*sop)(GGRef, int); *(void **)&sop = dlsym(h, "LLVMContextSetOpaquePointers"); if (sop) { sop(ctx, 0); printf("  (typed pointers on: cross-check LLVM)\n"); } }
    /* 1. the amplification module */
    char *ir = cat2(HEAD, AMP); GGRef m = parse(ctx, ir); free(ir);
    check(m != 0, "test module (2 stage functions with amplification inputs, 1 without) parses");
    if (!m) goto done;
    save(m, "1-original.ll");
    GG_AMP_STEP("test: print original");
    char *before = gg_LPrintModuleToString(m);
    int nf = 0; GGRef r = gg_amp_prepare(m, &nf);
    char *after_orig = gg_LPrintModuleToString(m);
    check(before && after_orig && !strcmp(before, after_orig), "the caller's module is untouched");
    check(r != m && nf == 2, "a rewritten clone is returned (2 functions)");
    if (r == m) goto done;
    save(r, "2-rewritten.ll");
    char *t = gg_LPrintModuleToString(r);
    check(t && !strstr(t, "amplification"), "no amplification kind remains");
    GG_AMP_STEP("test: inspect clone");
    GGRef v = T_GetNamedFunction(r, "particle_quad_vert"), fr = T_GetNamedFunction(r, "custom_frag"), pv = T_GetNamedFunction(r, "plain_vert");
    check(v && gg_LCountParams(v) == 2 && fr && gg_LCountParams(fr) == 2 && pv && gg_LCountParams(pv) == 1, "signatures: vertex 3→2, fragment 4→2, plain vertex unchanged");
    check(t && strstr(t, "!{i32 1, !\"air.vertex_id\"") != 0 && strstr(t, "!{i32 1, !\"air.texture\"") != 0, "later input indices are renumbered (vid 2 → 1, texture 2 → 1)");
    check(t && !strstr(t, "%struct.Out.") && !strstr(t, "_texture_2d_t.") && strstr(t, "%struct._texture_2d_t addrspace(1)* nocapture readonly %tex") != 0,
          "named types keep their exact names (struct._texture_2d_t), parameter attributes kept");
    { size_t l1 = 0, l2 = 0; const char *i1 = gg_LGetModuleIdentifier(m, &l1), *i2 = gg_LGetModuleIdentifier(r, &l2);
      check(i1 && i2 && l1 == l2 && !memcmp(i1, i2, l1), "the module identifier is kept"); }
    check(t && strstr(t, "zext i32 0 to i64") != 0 && strstr(t, "icmp eq i32 0, 0") != 0 && strstr(t, "uitofp i16 0 to float") != 0, "uses of the amplification id are the constant 0 (also the function-constant ushort form)");
    check(t && strstr(t, "uitofp i32 1 to float") != 0, "uses of the amplification count are the constant 1");
    check(t && !strstr(t, "gg.air.amp") && !strstr(t, "gg.amp.drop"), "no temporary name or list remains");
    char *e = 0; check(!gg_LVerifyModule(r, 2, &e), "the clone passes the LLVM verifier"); if (e) { printf("    %s\n", e); gg_LDisposeMessage(e); }
    GG_AMP_STEP("test: bitcode round-trip");
    GGRef buf = T_WriteBitcodeToMemoryBuffer(r), m3 = 0; char *e3 = 0;
    check(buf && !T_ParseBitcodeInContext(ctx, buf, &m3, &e3) && m3, "the clone serializes to bitcode and parses back");
    int n2 = 0; check(m3 && gg_amp_prepare(m3, &n2) == m3 && n2 == 0, "a second pass finds nothing (idempotent)");
    { unsigned nv = gg_LGetNamedMetadataNumOperands(r, "air.vertex"), nfg = gg_LGetNamedMetadataNumOperands(r, "air.fragment");
      check(nv == 2 && nfg == 1, "stage lists keep their entries (2 vertex, 1 fragment)"); }
    if (t) gg_LDisposeMessage(t);
    gg_amp_release(r);
    /* 2. nothing to do */
    ir = cat2(HEAD, PLAIN); GGRef p = parse(ctx, ir); free(ir);
    check(p && gg_amp_prepare(p, &nf) == p, "a module without amplification is passed as is");
    /* 3. malformed: refused, original kept */
    ir = cat2(HEAD, BADTYPE); GGRef b = parse(ctx, ir); free(ir);
    check(b && gg_amp_prepare(b, &nf) == b, "a malformed amplification input (float) is refused: the original goes on");
    /* 4. the real shaders: every AIR module of a system metallib (VFX: particle_quad_vert, custom_mesh_vert...) */
    GG_AMP_STEP("test: metallib");
    if (argc > 3) metallib(argv[3]);
done:
    printf("GG_AIR_AMP_TEST=%s %d/%d\n", pass == total && total >= 17 ? "PASS" : "FAIL", pass, total);
    return pass == total ? 0 : 1;
}
