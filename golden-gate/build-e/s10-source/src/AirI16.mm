// GG-C2 · CORE2 · K1j · AirI16.mm = GG-KEPLER-AIR-I16 r1 (11.12.2026), GG-C2-ISS-061 (mini-harta Vremii) și orice shader cu coordonate ushort.
//
// De ce: pe GTX 780 Ti (GeForceAIRPlugin restaurat de OCLP) intrinsecile AIR de textură cu coordonate pe 16 biți
// (air.write_texture_2d.i16.*, air.read_texture_2d.i16.*, ...) nu sunt înțelese: scrierea nu produce nimic, iar citirea
// prăbușește compilatorul (GG_E_COMPILER_GUARD CONTAINED sig=11). GG-C2-108: k_u16/k_h16w_u16/k_buf/k_tg GOL, k_hread_u16/k_mps
// cădere de compilator, toate variantele uint CORECTE. Nucleele MPS (lanczos/bilinear scale) scriu cu air.write_texture_2d.i16
// ⇒ instantaneul mini-hărții e gol. GG-C2-109: cu rescrierea de mai jos, MPS Lanczos/Bilinear și cele 24 de nuclee CORECTE pe GTX 780 Ti.
// Ce: în procesul client, la crearea unui pipeline (compute: funcția; render: vertex + fragment) pe NVMTLDevice, AIR-ul funcției
// (bitcodeData; pentru o funcție specializată, deja specializat) e verificat întâi pe octeți (fără ".i16." și "texture" → neschimbat,
// fără LLVM); altfel e citit cu LLVM-ul GPUCompiler 32023 al sistemului, fiecare intrinsecă .i16 de textură devine un înveliș intern
// alwaysinline care extinde argumentele i16 la i32 (coordonate/lod fără semn, offset cu semn) și cheamă intrinseca pe 32 de biți;
// învelișurile se inlinează și se șterg, modulul se verifică și se împachetează ca bibliotecă cu o singură funcție.
// Orice refuz lasă funcția originală (driverul răspunde exact ca înainte). Nimic pe disc, nicio componentă Apple/OCLP schimbată.
// Doar NVMTLDevice. Oprire: GG_KEPLER_AIR_I16_DISABLE=1 (tot), GG_KEPLER_AIR_I16_RENDER_DISABLE=1 (doar render).
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <CommonCrypto/CommonDigest.h>
#include <dlfcn.h>
#include <os/log.h>
#include <atomic>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>
extern "C" int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf,2,3)));
#define GG_PUBLIC extern "C" __attribute__((visibility("default")))

typedef void *Ref;
#define GGI16_LLVM_API(X) \
 X(Ref,ContextCreate,(void)) X(void,ContextDispose,(Ref)) \
 X(Ref,CreateMemoryBufferWithMemoryRangeCopy,(const char *,size_t,const char *)) X(void,DisposeMemoryBuffer,(Ref)) \
 X(int,ParseBitcodeInContext,(Ref,Ref,Ref *,char **)) X(int,ParseIRInContext,(Ref,Ref,Ref *,char **)) \
 X(char *,PrintModuleToString,(Ref)) X(void,DisposeMessage,(char *)) X(void,DisposeModule,(Ref)) \
 X(int,VerifyModule,(Ref,int,char **)) X(Ref,WriteBitcodeToMemoryBuffer,(Ref)) \
 X(const char *,GetBufferStart,(Ref)) X(size_t,GetBufferSize,(Ref)) \
 X(Ref,CreatePassManager,(void)) X(void,AddAlwaysInlinerPass,(Ref)) X(int,RunPassManager,(Ref,Ref)) X(void,DisposePassManager,(Ref)) \
 X(Ref,GetFirstFunction,(Ref)) X(Ref,GetNextFunction,(Ref)) X(const char *,GetValueName,(Ref)) X(Ref,GetFirstUse,(Ref)) \
 X(void,DeleteFunction,(Ref))
#define GGI16_DECL(ret,name,args) static ret (*L##name)args;
GGI16_LLVM_API(GGI16_DECL)
#undef GGI16_DECL
#define GGI16_LLVM "/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/32023/Libraries/libLLVM.dylib"

static std::once_flag gOnce;
static std::string gLoadError;
static std::atomic<unsigned> gChanged{0}, gUnchanged{0}, gRefused{0};
static char gVariantKey;

static void loadLLVM() {
    void *h = dlopen(GGI16_LLVM, RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
    if (!h) { gLoadError = dlerror() ? dlerror() : "dlopen libLLVM"; return; }
#define GGI16_LOAD(ret,name,args) L##name = (ret(*)args)dlsym(h, "LLVM" #name); if (!L##name && gLoadError.empty()) gLoadError = "missing LLVM" #name;
    GGI16_LLVM_API(GGI16_LOAD)
#undef GGI16_LOAD
}

using S = std::string;
static void need(bool ok, const S &why) { if (!ok) throw std::runtime_error(why); }
static S trim(const S &s) { size_t a = s.find_first_not_of(" \t"), b = s.find_last_not_of(" \t"); return a == S::npos ? S() : s.substr(a, b - a + 1); }
// Desparte lista de parametri la virgulele de nivel 0 (în afara (), <>, [], {} și a ghilimelelor).
static std::vector<S> splitTop(const S &t) {
    std::vector<S> out; int depth = 0; bool q = false; size_t st = 0;
    for (size_t i = 0; i < t.size(); i++) {
        char c = t[i];
        if (q) { if (c == '"') q = false; continue; }
        if (c == '"') q = true;
        else if (c == '(' || c == '<' || c == '[' || c == '{') depth++;
        else if (c == ')' || c == '>' || c == ']' || c == '}') depth--;
        else if (c == ',' && depth == 0) { out.push_back(trim(t.substr(st, i - st))); st = i + 1; }
    }
    S tail = trim(t.substr(st)); if (!tail.empty()) out.push_back(tail);
    return out;
}
// Tipul unui parametru de declarație (fără atribute): pointer tipizat până la ultimul '*', vector <..>, altfel primul cuvânt.
static S paramType(const S &p) {
    if (p.empty()) return p;
    if (p[0] == '<') { size_t e = p.find('>'); need(e != S::npos, "vector type"); return p.substr(0, e + 1); }
    size_t star = p.rfind('*');
    if (star != S::npos) return p.substr(0, star + 1);
    size_t sp = p.find(' '); return sp == S::npos ? p : p.substr(0, sp);
}
static bool isI16(const S &t, S &wide) {
    if (t == "i16") { wide = "i32"; return true; }
    if (t.size() > 6 && t[0] == '<' && t.substr(t.size() - 4) == "i16>") { wide = t.substr(0, t.size() - 4) + "i32>"; return true; }
    return false;
}
// Paranteza închisă care corespunde celei deschise la poziția open.
static size_t closing(const S &t, size_t open) {
    int d = 0; for (size_t i = open; i < t.size(); i++) { if (t[i] == '(') d++; else if (t[i] == ')') { if (--d == 0) return i; } }
    throw std::runtime_error("unbalanced");
}
struct Decl { S line, ret, name, wideName, params, rest; std::vector<S> ps; };
static bool lineStarts(const S &t, size_t i, const char *p) { return t.compare(i, strlen(p), p) == 0; }

// Rescrierea textuală. Întoarce textul nou sau "" dacă nu e nimic de schimbat.
static S rewriteI16(const S &ir, unsigned &sites) {
    std::vector<Decl> ds;
    for (size_t i = 0; i < ir.size();) {
        size_t e = ir.find('\n', i); if (e == S::npos) e = ir.size();
        if (lineStarts(ir, i, "declare ")) {
            S line = ir.substr(i, e - i); size_t at = line.find(" @air.");
            if (at != S::npos) {
                size_t lp = line.find('(', at); need(lp != S::npos, "decl");
                S name = line.substr(at + 2, lp - at - 2);
                size_t k = name.find(".i16.");
                if (k != S::npos && name.find("texture") != S::npos && name.find("texture") < k) {
                    Decl d; d.line = line; d.name = name; d.wideName = name.substr(0, k) + name.substr(k + 4);
                    d.ret = trim(line.substr(8, at - 8)); size_t rp = closing(line, lp);
                    d.params = line.substr(lp + 1, rp - lp - 1); d.rest = line.substr(rp + 1); d.ps = splitTop(d.params);
                    ds.push_back(d);
                }
            }
        }
        i = e + 1;
    }
    if (ds.empty()) return S();
    S out = ir, defs, decls;
    for (size_t n = 0; n < ds.size(); n++) {
        const Decl &d = ds[n];
        // Tipurile late; prima pereche i16 = coordonată (fără semn), vectorii i16 următori = offset (cu semn), scalarii = lod/index.
        std::vector<S> types, wides; bool firstVec = true; S wideParams;
        for (size_t j = 0; j < d.ps.size(); j++) {
            S t = paramType(d.ps[j]), w; types.push_back(t);
            if (isI16(t, w)) { wides.push_back(w); S attrs = d.ps[j].substr(t.size()); wideParams += (j ? ", " : "") + w + attrs; }
            else { wides.push_back(""); wideParams += (j ? ", " : "") + d.ps[j]; }
        }
        // Dacă intrinseca lată e deja declarată în modul, trebuie să aibă exact aceleași tipuri.
        S wideAt = "@" + d.wideName + "(";
        size_t ex = out.find("declare " + d.ret + " " + wideAt);
        if (ex != S::npos) {
            size_t lp = out.find('(', ex), rp = closing(out, lp);
            std::vector<S> eps = splitTop(out.substr(lp + 1, rp - lp - 1)); need(eps.size() == types.size(), "wide arity " + d.wideName);
            for (size_t j = 0; j < eps.size(); j++) need(paramType(eps[j]) == (wides[j].empty() ? types[j] : wides[j]), "wide signature " + d.wideName);
        } else decls += "declare " + d.ret + " @" + d.wideName + "(" + wideParams + ")" + d.rest + "\n";
        S inner = "gg.i16." + std::to_string(n);
        S def = "define internal " + d.ret + " @" + inner + "(", body, args;
        for (size_t j = 0; j < types.size(); j++) {
            S a = "%gga" + std::to_string(j);
            def += (j ? ", " : "") + types[j] + " " + a;
            if (!wides[j].empty()) {
                bool vec = types[j][0] == '<'; S op = (vec && !firstVec) ? "sext" : "zext"; if (vec) firstVec = false;
                S c = "%ggc" + std::to_string(j);
                body += "  " + c + " = " + op + " " + types[j] + " " + a + " to " + wides[j] + "\n";
                args += (j ? ", " : "") + wides[j] + " " + c;
            } else args += (j ? ", " : "") + types[j] + " " + a;
        }
        def += ") alwaysinline nounwind {\n" + body;
        if (d.ret == "void") def += "  call void @" + d.wideName + "(" + args + ")\n  ret void\n}\n";
        else def += "  %ggr = call " + d.ret + " @" + d.wideName + "(" + args + ")\n  ret " + d.ret + " %ggr\n}\n";
        defs += def;
        // Scoate declarația veche și redirecționează apelurile spre înveliș.
        size_t p = out.find(d.line + "\n"); need(p != S::npos, "decl line"); out.erase(p, d.line.size() + 1);
        S from = "@" + d.name + "(", to = "@" + inner + "(";
        for (size_t q = out.find(from); q != S::npos; q = out.find(from, q + to.size())) { out.replace(q, from.size(), to); sites++; }
    }
    // Declarațiile și definițiile noi intră înaintea primului bloc de atribute/metadate de la sfârșit.
    size_t ins = out.find("\nattributes #"); if (ins == S::npos) ins = out.find("\n!"); need(ins != S::npos, "insert point");
    out.insert(ins + 1, decls + defs + "\n");
    return out;
}

struct Mod { Ref ctx = nullptr, mod = nullptr; ~Mod() { if (mod) LDisposeModule(mod); if (ctx) LContextDispose(ctx); } };
static S printMod(Ref m) { char *p = LPrintModuleToString(m); need(p, "print"); S t(p); LDisposeMessage(p); return t; }
static void verify(Ref m, const char *why) { char *msg = nullptr; int rc = LVerifyModule(m, 2, &msg); S w = msg ? msg : why; if (msg) LDisposeMessage(msg); need(!rc, w); }

// Versiunea AIR (pentru eticheta VERS a bibliotecii): !air.version = !{!N} → !N = !{i32 a, i32 b, i32 c}.
static void airVersion(const S &ir, const char *key, uint16_t &maj, uint16_t &min) {
    S h = S("\n!") + key + " = !{!"; size_t i = ir.find(h); need(i != S::npos, "air version");
    S ref = "\n!" + ir.substr(i + h.size(), ir.find('}', i) - i - h.size()) + " = !{"; size_t j = ir.find(ref); need(j != S::npos, "air version node");
    S v = ir.substr(j + ref.size(), ir.find('}', j) - j - ref.size()); if (v.rfind("!\"Metal\", ", 0) == 0) v = v.substr(10);
    unsigned a = 0, b = 0; need(sscanf(v.c_str(), "i32 %u, i32 %u", &a, &b) == 2, "air version value"); maj = (uint16_t)a; min = (uint16_t)b;
}
static void put16(NSMutableData *d, uint16_t v) { [d appendBytes:&v length:2]; }
static void put32(NSMutableData *d, uint32_t v) { [d appendBytes:&v length:4]; }
static void put64(NSMutableData *d, uint64_t v) { [d appendBytes:&v length:8]; }
static void putTag(NSMutableData *d, const char *t, NSData *v) { [d appendBytes:t length:4]; put16(d, (uint16_t)v.length); [d appendData:v]; }
// Bibliotecă MTLB cu o singură funcție (antet, listă de funcții, secțiuni publică/privată goale, bitcode).
static NSData *packLibrary(NSData *air, NSString *name, uint8_t type, const S &ir) {
    NSMutableData *entry = [NSMutableData new], *f = [NSMutableData new];
    [f appendData:[name dataUsingEncoding:NSUTF8StringEncoding]]; uint8_t z = 0; [f appendBytes:&z length:1]; putTag(entry, "NAME", f);
    putTag(entry, "TYPE", [NSData dataWithBytes:&type length:1]);
    unsigned char hash[CC_SHA256_DIGEST_LENGTH]; CC_SHA256(air.bytes, (CC_LONG)air.length, hash); putTag(entry, "HASH", [NSData dataWithBytes:hash length:sizeof hash]);
    f = [NSMutableData new]; put64(f, air.length); putTag(entry, "MDSZ", f);
    f = [NSMutableData new]; put64(f, 0); put64(f, 0); put64(f, 0); putTag(entry, "OFFT", f);
    f = [NSMutableData new]; uint16_t a, b; airVersion(ir, "air.version", a, b); put16(f, a); put16(f, b); airVersion(ir, "air.language_version", a, b); put16(f, a); put16(f, b);
    putTag(entry, "VERS", f); [entry appendBytes:"ENDT" length:4];
    NSMutableData *fl = [NSMutableData new]; put32(fl, 1); put32(fl, (uint32_t)entry.length + 4); [fl appendData:entry]; [fl appendBytes:"ENDT" length:4];
    uint64_t pub = 88 + fl.length, priv = pub + 8, bc = priv + 8;
    const unsigned char head[] = {'M','T','L','B', 1, 0x80, 2, 0, 7, 0, 0, 0x81, 13, 0, 0, 0};
    NSMutableData *d = [NSMutableData dataWithBytes:head length:sizeof head];
    for (uint64_t v : {bc + air.length, (uint64_t)88, (uint64_t)entry.length + 4, pub, (uint64_t)8, priv, (uint64_t)8, bc, (uint64_t)air.length}) put64(d, v);
    [d appendData:fl]; put32(d, 4); [d appendBytes:"ENDT" length:4]; put32(d, 4); [d appendBytes:"ENDT" length:4]; [d appendData:air];
    return d;
}

static NSData *prepare(NSData *bc, S &ir2, unsigned &sites) {
    std::call_once(gOnce, loadLLVM); need(gLoadError.empty(), gLoadError); need(bc.length, "no bitcode");
    Mod a; a.ctx = LContextCreate(); Ref buf = LCreateMemoryBufferWithMemoryRangeCopy((const char *)bc.bytes, bc.length, "gg-i16");
    char *msg = nullptr; int st = LParseBitcodeInContext(a.ctx, buf, &a.mod, &msg); LDisposeMemoryBuffer(buf);
    if (st) { S w = msg ? msg : "parse"; if (msg) LDisposeMessage(msg); throw std::runtime_error(w); }
    S ir = printMod(a.mod), t = rewriteI16(ir, sites);
    if (t.empty()) return nil;
    Mod b; b.ctx = LContextCreate(); buf = LCreateMemoryBufferWithMemoryRangeCopy(t.data(), t.size(), "gg-i16");
    msg = nullptr; st = LParseIRInContext(b.ctx, buf, &b.mod, &msg);   // ParseIR preia bufferul
    if (st) { S w = msg ? msg : "assemble"; if (msg) LDisposeMessage(msg); throw std::runtime_error("assemble: " + w); }
    verify(b.mod, "verify");
    Ref pm = LCreatePassManager(); need(pm, "pass manager"); LAddAlwaysInlinerPass(pm); LRunPassManager(pm, b.mod); LDisposePassManager(pm);
    for (Ref fn = LGetFirstFunction(b.mod); fn;) { Ref nx = LGetNextFunction(fn); const char *n = LGetValueName(fn);
        if (n && !strncmp(n, "gg.i16.", 7)) { need(!LGetFirstUse(fn), "wrapper still used"); LDeleteFunction(fn); } fn = nx; }
    verify(b.mod, "verify after inline");
    ir2 = printMod(b.mod);
    for (size_t q = ir2.find(".i16."); q != S::npos; q = ir2.find(".i16.", q + 5)) { size_t ls = ir2.rfind('@', q), sp = ir2.rfind(' ', q);
        need(!(ls != S::npos && (sp == S::npos || ls > sp) && ir2.compare(ls, 5, "@air.") == 0 && ir2.substr(ls, q - ls).find("texture") != S::npos), "i16 texture call left"); }
    Ref out = LWriteBitcodeToMemoryBuffer(b.mod); need(out, "write");
    NSData *air = [NSData dataWithBytes:LGetBufferStart(out) length:LGetBufferSize(out)]; LDisposeMemoryBuffer(out); need(air.length, "empty");
    return air;
}

// Filtrul pe octeți: numele intrinsecilor sunt în tabela de șiruri a bitcode-ului.
static bool mayHaveI16(NSData *bc) { return bc.length && memmem(bc.bytes, bc.length, ".i16.", 5) && memmem(bc.bytes, bc.length, "texture", 7); }
static id<MTLFunction> GGI16Function(id<MTLFunction> function) {
    if (!function) return function;
    SEL sel = sel_registerName("bitcodeData"); if (![(id)function respondsToSelector:sel]) { gUnchanged++; return function; }
    @synchronized((id)function) {
        id cached = objc_getAssociatedObject(function, &gVariantKey); if (cached) return cached == NSNull.null ? function : cached;
        id<MTLFunction> result = function;
        try {
            NSData *bc = ((id(*)(id, SEL))objc_msgSend)(function, sel); S ir2; unsigned sites = 0;
            NSData *air = mayHaveI16(bc) ? prepare(bc, ir2, sites) : nil;
            if (air) {
                uint8_t type = function.functionType == MTLFunctionTypeVertex ? 0 : function.functionType == MTLFunctionTypeFragment ? 1 : 2;
                NSData *lib = packLibrary(air, function.name, type, ir2);
                dispatch_data_t dd = dispatch_data_create(lib.bytes, lib.length, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT);
                NSError *e = nil; id<MTLLibrary> L = [function.device newLibraryWithData:dd error:&e]; need(L, e ? e.localizedDescription.UTF8String : "library");
                result = [L newFunctionWithName:function.name]; need(result, "function missing from new library");
                gChanged++; gg_kepler_fprintf(stderr, "GG_KEPLER_AIR_I16 r1 legalized %s sites=%u\n", function.name.UTF8String, sites);
            } else gUnchanged++;
        } catch (const std::exception &ex) {
            gRefused++; gg_kepler_fprintf(stderr, "GG_KEPLER_AIR_I16 r1 refused %s: %.160s\n", function.name.UTF8String, ex.what());
            result = function;
        }
        objc_setAssociatedObject(function, &gVariantKey, result == function ? (id)NSNull.null : (id)result, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return result;
    }
}

GG_PUBLIC void gg_hao_air_i16_stats(unsigned *c, unsigned *u, unsigned *r) { if (c) *c = gChanged; if (u) *u = gUnchanged; if (r) *r = gRefused; }

static id<MTLFunction> T(id<MTLFunction> f) { return GGI16Function(f); }
static MTLComputePipelineDescriptor *TD(MTLComputePipelineDescriptor *d) {
    if (!d.computeFunction) return d; id<MTLFunction> f = T(d.computeFunction); if (f == d.computeFunction) return d;
    MTLComputePipelineDescriptor *c = [d copy]; c.computeFunction = f; return c;
}
static bool gRender = true;
static MTLRenderPipelineDescriptor *TR(MTLRenderPipelineDescriptor *d) {
    if (!gRender || ![d isKindOfClass:[MTLRenderPipelineDescriptor class]]) return d;
    id<MTLFunction> v = T(d.vertexFunction), f = T(d.fragmentFunction); if (v == d.vertexFunction && f == d.fragmentFunction) return d;
    MTLRenderPipelineDescriptor *c = [d copy]; c.vertexFunction = v; c.fragmentFunction = f; return c;
}
// Ca în Encoder.m: metodele new* întorc +1, deci și tipurile apelurilor originale, și blocurile o declară (fără scurgeri sub ARC).
typedef id (*NewF)(id, SEL, id, NSError **) __attribute__((ns_returns_retained));
typedef id (*NewFO)(id, SEL, id, NSUInteger, id *, NSError **) __attribute__((ns_returns_retained));
#define GGI16_HOOK(cls, name, RET, ARGS, BODY) do { SEL s_ = sel_registerName(name); Method m_ = class_getInstanceMethod(cls, s_); \
    if (m_) { __block IMP o_ = method_getImplementation(m_); method_setImplementation(m_, imp_implementationWithBlock(^RET ARGS BODY)); n++; } } while (0)
#ifndef GGI16_DEVICE_CLASS
#define GGI16_DEVICE_CLASS "NVMTLDevice"   // doar proba de pe iMac îl schimbă (clasa AMD); construcția K1j nu
#endif
static char gHookedKey;
static std::atomic<int> gState{0};   // 0 nimic, 1 în lucru, 2 armată, -1 oprită
static std::atomic<unsigned> gClasses{0};
static void consider(Class D) {
    if (!D || class_isMetaClass(D) || strcmp(class_getName(D), GGI16_DEVICE_CLASS) != 0) return;
    @synchronized([NSObject class]) {
        if (objc_getAssociatedObject(D, &gHookedKey)) return;
        objc_setAssociatedObject(D, &gHookedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        int n = 0;
        GGI16_HOOK(D, "newComputePipelineStateWithFunction:error:", id, (id me, id f, NSError **e) __attribute__((ns_returns_retained)), { return ((NewF)o_)(me, s_, T(f), e); });
        GGI16_HOOK(D, "newComputePipelineStateWithFunction:options:reflection:error:", id, (id me, id f, NSUInteger o, id *r, NSError **e) __attribute__((ns_returns_retained)), { return ((NewFO)o_)(me, s_, T(f), o, r, e); });
        GGI16_HOOK(D, "newComputePipelineStateWithDescriptor:options:reflection:error:", id, (id me, id d, NSUInteger o, id *r, NSError **e) __attribute__((ns_returns_retained)), { return ((NewFO)o_)(me, s_, TD(d), o, r, e); });
        GGI16_HOOK(D, "newComputePipelineStateWithFunction:completionHandler:", void, (id me, id f, id h), { ((void(*)(id,SEL,id,id))o_)(me, s_, T(f), h); });
        GGI16_HOOK(D, "newComputePipelineStateWithFunction:options:completionHandler:", void, (id me, id f, NSUInteger o, id h), { ((void(*)(id,SEL,id,NSUInteger,id))o_)(me, s_, T(f), o, h); });
        GGI16_HOOK(D, "newComputePipelineStateWithDescriptor:options:completionHandler:", void, (id me, id d, NSUInteger o, id h), { ((void(*)(id,SEL,id,NSUInteger,id))o_)(me, s_, TD(d), o, h); });
        int c = n;
        GGI16_HOOK(D, "newRenderPipelineStateWithDescriptor:error:", id, (id me, id d, NSError **e) __attribute__((ns_returns_retained)), { return ((NewF)o_)(me, s_, TR(d), e); });
        GGI16_HOOK(D, "newRenderPipelineStateWithDescriptor:options:reflection:error:", id, (id me, id d, NSUInteger o, id *r, NSError **e) __attribute__((ns_returns_retained)), { return ((NewFO)o_)(me, s_, TR(d), o, r, e); });
        GGI16_HOOK(D, "newRenderPipelineStateWithDescriptor:completionHandler:", void, (id me, id d, id h), { ((void(*)(id,SEL,id,id))o_)(me, s_, TR(d), h); });
        GGI16_HOOK(D, "newRenderPipelineStateWithDescriptor:options:completionHandler:", void, (id me, id d, NSUInteger o, id h), { ((void(*)(id,SEL,id,NSUInteger,id))o_)(me, s_, TR(d), o, h); });
        gClasses++;
        gg_kepler_fprintf(stderr, "GG_KEPLER_AIR_I16 r1 hooked device=%s compute=%d render=%d\n", class_getName(D), c, n - c);
    }
}
static void willInit(void *ctx, Class c) { (void)ctx; consider(c); }
// Chemată o dată pe proces din gg_hao_kepler_arm, ca celelalte module K1. Nimic nu rulează la încărcare.
GG_PUBLIC int gg_hao_air_i16_install(void) {
    int expected = 0; if (!gState.compare_exchange_strong(expected, 1)) return gState.load();
    if (getenv("GG_KEPLER_AIR_I16_DISABLE")) { gState = -1; gg_kepler_fprintf(stderr, "GG_KEPLER_AIR_I16 disabled\n"); return -1; }
    gRender = getenv("GG_KEPLER_AIR_I16_RENDER_DISABLE") == nullptr;
    typedef void (*RegFn)(void (*)(void *, Class), void *);
    RegFn reg = (RegFn)dlsym(RTLD_DEFAULT, "_objc_addWillInitializeClassFunc");
    consider(objc_lookUpClass(GGI16_DEVICE_CLASS));
    if (reg) reg(willInit, nullptr);
    gState = 2;
    gg_kepler_fprintf(stderr, "GG_KEPLER_AIR_I16 armed r1 lifecycle=%d render=%d devices=%u\n", reg != nullptr, gRender, gClasses.load());
    return 2;
}
