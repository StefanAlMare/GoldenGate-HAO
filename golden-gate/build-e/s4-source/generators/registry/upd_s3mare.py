import ast
p='data.py'; s=open(p,encoding='utf-8').read()
lines=s.split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return i
    raise SystemExit(iid)

upd('GG-ISS-032','R15 10.12 01:01–01:09 (usdz/r15-20261210-010154/raport.txt): C = L1+18 (fără 19–21) CADE după 56 s cu SIGABRT „pointer being freed was not allocated”, dealloc CoreRE nepatch-uit 1, 300/20412 selectoare nepatch-uite (cifrele lui C, fără reparație) ⇒ defectul reprodus exact. F = C+19+20+21 NU A PORNIT (rc=126 în 6 s, 0/0): scriptul a copiat libhao F PESTE fișierul lui C deja încărcat (același inode); kernelul a păstrat semnătura de cod a lui C ⇒ „no W^X mapping”, „CS_REQUIRE_LV: Invalid argument”, refuz la pornire. DEFECT AL PROBEI, nu al patch-urilor. REGULĂ SISTEMICĂ NOUĂ (toate scripturile): un binar semnat se înlocuiește doar ca fișier NOU (inode nou: cp sursă dest.nou && mv -f dest.nou dest), niciodată cu cp peste un fișier încărcat. Verificarea lui F se face în GG-L1-Calificare r2 (29e25c3d, pasul 6: Preview + cubul 120 s pe candidatul L1 = 06..21, cu inode nou; PASS = fără refuz, dealloc nepatch-uit 0, fără eliberare greșită, viu la 120 s), pornită de Alex 10.12 01:27. || ')
upd('GG-ISS-032','GG-L1 06..21 (19–21 în L1 prin decizia Alex 10.12 01:09 „S3 mare”; calificare L1 r2 în curs) || ',col=5)

upd('GG-ISS-052','CAUZĂ ȘI REPARAȚIE PREGĂTITĂ 10.12 01:45 (inspecția cache-ului S2 + dezasamblare): lanțul căderii = MTLCompilerService compileRequestMain → libMTLRestore request32023 → buildLegacyAIR → MTLCompiler 32023 MTLCodeGenServiceBuildRequest → split_stack_call → … → GeForceAIRPlugin → libLLVM 3802 parseBitcodeFile+0x5a (GPF pe adresă non-canonică). libMTLRestore (PSP) învelește prin dlsym doar numele MTLCodeGenServiceBuildRequest în MTLCompiler 32023/32024 și face copia „legacy AIR” (+0x34=0) a cererilor 0xEDA. Bitcode-ul invalid ajunge nevalidat la parser; serviciul cade, Vremea retrimite (11 căderi în 18 s). Nu se atinge PSP/OCLP/macOS. REPARAȚIA SISTEMICĂ (decizia Alex 10.12 01:09 „S3 mare, cu adaptor nou”): GG-METAL-COMPILER-GUARD r1 în adaptorul S3 — trie-ul MTLCompiler 32023 și 32024 din cache redirecționează _MTLCodeGenServiceBuildRequest spre adaptor (_gg_mtlc_build_request_32023/_32024) și adaugă _gg_mtlc_build_request_orig = valoarea veche (+0x9da9d / +0x9e009); garda reproduce copia legacy a lui libMTLRestore când acesta e încărcat și, DOAR în procesele numite MTLCompilerService, rulează cererea sub un cadru sigsetjmp per fir: la SIGSEGV/SIGBUS în cerere → răspuns de eroare prin blocul cererii, proces marcat otrăvit, ieșire curată 0 după 1 s (launchd repornește serviciul, fără raport de cădere, fără bucla de retrimitere); restul semnalelor se înlănțuie la handlerul anterior. Fără TLV și fără inițializatori (GG-ISS-051). Captura cerută (ce cerere provoacă GPF-ul) e integrată în linia GG_E_COMPILER_GUARD CONTAINED (pc, adresă, tip, mărime, câmpurile +0x30/+0x34/+0xe0, amprenta FNV) ⇒ fără zi separată de captură. Pregătit: GG-S3-Adaptor (f19f5b9f; autotest gg_compiler_guard_test.c 10d6bac5), unelte gg_s3r2_* (dry-run PASS pe cache-ul S2: trie-uri relocate în coada LINKEDIT), GG-S3-Construire r2 (626abf8d), GG-S3-Calificare r2 (3b33ebe0; proba gg_s3_mtlc.c 85f14305 pe cache-ul S3 mapat privat: redirecționare + original + conținerea GPF-ului sub numele MTLCompilerService, martor sub alt nume). Acceptanța: Vremea după instalare cu 0 rapoarte MTLCompilerService. || ')
upd('GG-ISS-052','GG-METAL-COMPILER-GUARD r1 (CANDIDAT 10.12, adaptorul S3 + exporturile GG-S3-EXPORTS r2; neinstalat) || ',col=5)

upd('GG-ISS-058','IMPLEMENTAT 10.12 01:45 în adaptorul S3 (adapter-s3/diag.h 508f1f46, 6 rânduri): stderr doar cu GG_DIAG_STDERR=1; os_log și __crash_info neschimbate; probele de calificare setează variabila; GG-S3-Adaptor verifică 0 linii fără variabilă și ≥2 cu ea (brațul „quiet” al autotestului, dlopen pe adaptorul livrat). || ')
upd('GG-ISS-058','GG-METAL-ABI-DIAG-QUIET r1 (CANDIDAT 10.12, adaptorul S3; neinstalat) || ',col=5)

upd('GG-ISS-028','S3 DEBLOCAT 10.12 01:09 (decizia Alex „S3 mare, cu adaptor nou”): o singură construire a cache-ului S3 (GLPIN r5 prin libSystem.B + garda compilatorului ISS-052 + DIAG-QUIET ISS-058 + fișierul de șiruri) și o singură instalare cu libhao L1 (06..21) și identitatea r5g; scripturile GG-S3-Adaptor → Construire r2 → Calificare r2 puse pe iMac 10.12 01:41, de rulat după L1. || ')

anc=[i for i,l in enumerate(lines) if l.startswith('rec(id="GG-ADAPTER-NO-TLV"')][0]
new=r'''rec(id="GG-METAL-COMPILER-GUARD", rev="r1 (10.12 01:30: adapter-s3/compiler_guard.h caa8cdbd, inclus din adapter.m 23a8c287)", strat="MODUL HARDWARE", modul="gfx-legacy-metal — adaptorul comun libGGMetalABI din cache-ul Cryptex S3 (GT 650M / HD4000, compilatorul Metal legacy prin libMTLRestore)", stare="CANDIDAT r1 — scris și verificat sintactic, neconstruit; calificare: GG-S3-Adaptor (autotest) + GG-S3-Calificare r2 (cache S3 privat); instalare doar cu GO în tranzacția S3", contabilizat=False,
    titlu="Garda compilatorului Metal pentru tot sistemul: MTLCodeGenServiceBuildRequest (MTLCompiler 32023/32024) trece prin adaptor; în MTLCompilerService o cădere SIGSEGV/SIGBUS în compilare devine răspuns de eroare + ieșire curată, nu buclă de căderi",
    fisiere=[("/usr/lib/hao/libGGMetalABI.dylib în cache-ul S3 (de construit)","—","adaptorul S2 3ad4bd55 / 17B4A9E9")],
    sursa="GG-ETAPA2/adapter-s3/compiler_guard.h: gg_mtlc_build_request_32023/_32024 (exportate), originalul prin _gg_mtlc_build_request_orig din trie-ul aceleiași imagini MTLCompiler; copia legacy (tip 1, mărime ≥ 0xe4, +0xe0 = 0xEDA, +0x30 = 2, +0x34 ≠ 0 → copie cu +0x34 = 0) doar când libMTLRestore e încărcat; garda doar dacă getprogname() = MTLCompilerService: cadru sigsetjmp per fir (cheie pthread), handlere SIGSEGV/SIGBUS instalate leneș, înlănțuite; la conținere: fir detașat usleep 1 s + _exit(0), marcaj otrăvit, răspuns de eroare prin invoke@0x10 al blocului, linia GG_E_COMPILER_GUARD CONTAINED; cererile sosite după otrăvire așteaptă ieșirea. Fără __thread, fără inițializatori.",
    dependente=["GG-S3-EXPORTS r2 (redirecționarea în trie-urile MTLCompiler 32023/32024)", "identitatea r5g (admite UUID-ul adaptorului S3)", "GG-METAL-ABI-DIAG-QUIET r1 (același adaptor)"],
    dovezi="GG-ISS-052: 10 căderi pe R6E, 11 pe S2 (Harta-052 23:32), toate GPF în parseBitcodeFile+0x5a; lanțul prin libMTLRestore buildLegacyAIR → MTLCompiler 32023 confirmat în cache-ul S2.",
    aplicabilitate="SISTEMIC: orice aplicație care compilează shadere Metal pe calea legacy (Vremea, Hărți, widget-uri, aplicații terțe), nu doar Vremea; procesele care nu se numesc MTLCompilerService trec direct (fără gardă)",
    rollback="Cryptex-ul anterior (S2) prin GG-S3-Instalare --revenire-cryptex", inlocuieste="—",
    note="Nu repară bitcode-ul invalid (cauza din PSP/driver rămâne), ci oprește bucla de căderi și raportează cererea vinovată (captura). Dacă un GPF apare în afara cererii, comportamentul e cel nativ.")
rec(id="GG-METAL-ABI-DIAG-QUIET", rev="r1 (10.12 01:30: adapter-s3/diag.h 508f1f46)", strat="MODUL HARDWARE", modul="gfx-legacy-metal — adaptorul comun libGGMetalABI din cache-ul S3", stare="CANDIDAT r1 — scris, neconstruit; verificat de GG-S3-Adaptor (0 linii fără variabilă, ≥2 cu GG_DIAG_STDERR=1)", contabilizat=False,
    titlu="Diagnosticul adaptorului (GG_E_*) nu mai scrie în stderr-ul proceselor; doar cu GG_DIAG_STDERR=1; os_log și __crash_info rămân",
    fisiere=[("/usr/lib/hao/libGGMetalABI.dylib în cache-ul S3 (de construit)","—","adaptorul S2 3ad4bd55")],
    sursa="diag.h: #include <stdlib.h>; gg_diag_stderr() = getenv(\"GG_DIAG_STDERR\") este exact \"1\"; fprintf(stderr, …) doar atunci.",
    dependente=["același adaptor ca GG-METAL-COMPILER-GUARD r1"],
    dovezi="GG-ISS-058: linii GG_E_GLPIN / GG_E_R4_ABI / GG_E_KEPLER_NATIVE în ieșirea unor unelte și aplicații care încarcă Metal.",
    aplicabilitate="SISTEMIC: toate procesele care încarcă adaptorul",
    rollback="Cryptex-ul anterior (S2)", inlocuieste="—",
    note="Toate probele de calificare setează GG_DIAG_STDERR=1 ca să vadă liniile GG_E.")
rec(id="GG-S3-EXPORTS", rev="r2 (10.12 01:20: tools/gg_s3r2_exports.py 89b30a61, gg_s3r2_make.py 3887ee7f, gg_s3r2_readback.py 39ebe70b; peste S3 r1 a9fc7116)", strat="CONSTRUIREA CACHE-ULUI (unealtă)", modul="cache-ul dyld Cryptex S3", stare="CANDIDAT r2 — dry-run PASS pe cache-ul S2 (13 editări în principal, .06, .05, .03); se rulează în GG-S3-Construire r2", contabilizat=False,
    titlu="Etapa de exporturi S3 r2: libSystem.B (GLPIN r5) + MTLCompiler 32023/32024 (_MTLCodeGenServiceBuildRequest → adaptor, plus _gg_mtlc_build_request_orig), trie-uri relocate în coada LINKEDIT",
    fisiere=[("GG-ETAPA2/tools/gg_s3r2_*.py","89b30a61 / 3887ee7f / 39ebe70b","gg_s3_exports a9fc7116")],
    sursa="Alocare comună la coada LINKEDIT nulă: libSystem.B 520→576 B, MTLCompiler 32023 520→552 B (0x7ffd90be0010), 32024 520→552 B (0x7ffb8b3d4b60); valorile spre adaptor negative mod 2^64 (adaptorul e la 0x7ff828048000, înaintea imaginilor). Readback: kind_revision „r2 (MTLCompiler 32023/32024)”.",
    dependente=["adaptorul S3 (GG-S3-Adaptor PASS)"],
    dovezi="Inspecția cache-ului S2: valori 0x9da9d / 0x9e009, trie-uri de 520 B fără spațiu liber după ele.",
    aplicabilitate="mecanismul de redirecționare pentru garda compilatorului; unealtă de construire, nu patch activ",
    rollback="—", inlocuieste="GG-S3-EXPORTS r1 (doar libSystem.B)",
    note="Necontabilizat: unealtă de construire a cache-ului.")
rec(id="GG-HAO-IDENTITY-ADMIT", rev="r5g (10.12: r5f a0a3a1af + expected_s3 + condiția memcmp, 3 rânduri în gg_cache_provider.h; construit de GG-S3-Adaptor pasul 0b)", strat="NUCLEU HAO (libhao_identity)", modul="identitatea HAO", stare="CANDIDAT r5g — neconstruit; intră în tranzacția S3 (modulul I: r5f a0a3a1af → r5g)", contabilizat=False,
    titlu="Identitatea admite și UUID-ul adaptorului S3, pe lângă cele admise de r5f (inclusiv 17b4a9e9)",
    fisiere=[("/usr/lib/hao/libhao_identity.dylib (de construit)","—","r5f a0a3a1af")],
    sursa="build/r5g/gg_cache_provider.h = r5f c6129e09 + expected_s3 + memcmp; GG-S3-Adaptor pasul 2 verifică: r5f reprodus = instalat a0a3a1af, exporturi egale, UUID-urile admise.",
    dependente=["adaptorul S3"],
    dovezi="Fără admitere, adaptorul nou ar fi refuzat de identitate (ca la R6C/r5e).",
    aplicabilitate="toate procesele HAO",
    rollback="identitatea r5f din snapshotul de referință", inlocuieste="r5f a0a3a1af (la instalare)",
    note="Revizie de identitate, nu patch nou de comportament.")
'''
lines[anc:anc]=new.rstrip('\n').split('\n')
open(p,'w',encoding='utf-8').write('\n'.join(lines))

q='profile.py'; t=open(q,encoding='utf-8').read()
o='sudo pe MacBook doar prin stdin (ISS-059))'
assert t.count(o)==1
t=t.replace(o,'sudo pe MacBook doar prin stdin (ISS-059); 10.12 01:09 Alex: „S3 mare, cu adaptor nou”; R15: C reproduce căderea Preview, F nepornit din cauza probei (inode reutilizat; regulă: binarele semnate se înlocuiesc ca fișier nou); L1 r2 cu Preview în curs; garda compilatorului (ISS-052) și DIAG-QUIET (ISS-058) pregătite în adaptorul S3, identitatea r5g candidată; lanțul GG-S3-Adaptor → Construire r2 → Calificare r2 pe iMac, nimic instalat)')
open(q,'w',encoding='utf-8').write(t)
print('ok')
