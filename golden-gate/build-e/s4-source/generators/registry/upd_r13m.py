import ast
p='data.py'; s=open(p,encoding='utf-8').read()
o='stare="CANDIDAT r1 — compilat în container fără avertismente noi, neinstalat; de rulat GG-USDZ-R13-Martor 6b10cbaa'
n='stare="CALIFICAT PRIN MARTOR DIFERENȚIAL 09.12 23:08 (GG-USDZ-R13-Martor 6b10cbaa, usdz/r13-20261209-225916, nimic instalat, ZERO LEFTOVERS): dlsym-dep nativ PASS / D FAIL / E PASS (dlsym(libgga) și gradul 2 libggc găsesc gg_dep_fn în libggb ca nativul; RTLD_FIRST rămâne doar imaginea; nume absent → NULL); dlsym-real nativ PASS / D FAIL (0x0) / E PASS (_USDLib_PostPluginLoadCallback prin USDKit 0x25c642480); alias R12 pe E PASS (ModelIO, SceneKit, CoreUSDEdit: aceeași copie pe 6 căi, 0 copii native). În Preview sub E: callback-ul găsit („found in a guest dependency (dyld order)”), „post-load callback not found” 0 și „No renderer plugins found!” 0 (R12: 1 și 1), refuzuri 0. libhao E păstrat: usdz/r13-20261209-225916/keep/libhao-S2fT15-16r2-18.dylib. Intră în candidatul unificat L1. Preview tot cade, dar mai departe (frontiera următoare, vezi GG-ISS-032). || CANDIDAT r1 — compilat în container fără avertismente noi, neinstalat; de rulat GG-USDZ-R13-Martor 6b10cbaa'
assert s.count(o)==1; s=s.replace(o,n)
lines=s.split('\n')
def upd(iid, log_pre):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]=log_pre+t[4]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-032','R13 MARTOR 09.12 22:59–23:09 (GG-USDZ-R13-Martor 6b10cbaa, usdz/r13-20261209-225916, pe S2 F237AE10, nimic instalat, ZERO LEFTOVERS): GG_USDZ_R13=PASS — patch 18 închide frontiera dlsym (dlsym-dep și dlsym-real: D=FAIL, E=PASS ca nativul; alias pe E PASS). Preview sub E (S2fT+15 r2+16 r2+18): pluginul hdRealityKit se încarcă și callback-ul post-load e găsit; „No renderer plugins found!” dispare; 57 dlopen-uri oaspete (55/55 module CoreUSDEdit), refuzuri 0, „[libArch]”/„TfDiagnosticType” 0. FRONTIERA NOUĂ: Preview cade după 66 s, SIGABRT (hao-r-2026-12-09-230925.ips): abort ← malloc_vreport ← malloc_report ← hao_native_call, în prima desenare a vederii 3D (-[MTKView draw] → apel oaspete → _dispatch_once_callout → swift_once din RealityFoundation+0x1bbd8c → cod CoreRE); ultimele apeluri oaspete: eliberări ObjC în CoreRE (+0x180add4…+0x180ae9c, mai multe rezultate nil), apoi objc_release(0x7f8f46cfa648), adresă aliniată la 8, nu la 16; fără mesajul malloc (stderr redirecționat la fișier, asi doar „abort() called”). Cele 25 de semnături „malformed or too large; not marshalled” (tipuri SIMD) NU au fost apelate (refuzurile HAO = 0; HAO oprește explicit la apel). IPOTEZE de departajat: (a) CoreRE primește nil la crearea obiectelor Metal pe GPU-ul legacy și eliberează greșit pe drumul de eroare; (b) o diferență ABI la granița oaspete/nativ în inițializarea RealityFoundation. Următorul pas: diagnostic țintit pe libhao E păstrat (mesajul malloc pe stderr, validarea Metal, GPU-ul folosit). || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='construirea S3 amânată 22:55 la cererea lui Alex)'
assert t.count(o)==1; t=t.replace(o,'construirea S3 amânată 22:55 la cererea lui Alex; USDZ R13 Martor 23:09 PASS: patch 18 calificat, Preview cade mai departe, în desenarea 3D)'); open(q,'w',encoding='utf-8').write(t)
print('ok')
