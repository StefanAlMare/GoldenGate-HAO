# upd_s9z40.py — 13.12 01:05: GG-HAO-SWIFT-ACFUNCS r1 scris (STUDIU, necontabilizat) + ISS-068.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 01:05 REPARAȚIA SCRISĂ (STUDIU, neinstalată): GG-HAO-SWIFT-ACFUNCS r1 = GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch 4a50cf88 (doar src/swift.c); '
    'arborele L9 reconstruit în VM exact (R3 full c8fca352 → 06..21, 26, 27, 28 r2 = 4195ee07); 29 se aplică fără fuzz ⇒ L10 c29c81e2, swift.c d87a09ca. Verificat doar sintactic (gcc -fsyntax-only cu antete Mach simulate), nu compilat pentru macOS și netestat. '
    'Slotul de legat: mapare cache __DATA_CONST max RW / init R (0x7ff940000000–0x7ff943c3c000, fișierul .01), deci mprotect e permis. Accesorul: puntea simplă din runtime.c (plain_callback_args) potrivește exact semnătura cu 9 argumente (rdi..r9 → x0..x5, stiva[0..1] → x6/x7, stiva[2] → stiva oaspete, r14 → x22). '
    'PASUL URMĂTOR: construire L10 + test privat pe MacBook (fără sudo, fără instalare): un actor distributed oaspete executat prin executeDistributedTarget nativ; martor: HAO instalat (L9) trebuie să reproducă ExecuteDistributedTargetError; L10 (JIT și interpretor) trebuie să dea rezultatul oracolului x86_64; plus regresiile Swift din L9.'))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-USERSERVICE-RELAY"')
REC = '''rec(id="GG-HAO-SWIFT-ACFUNCS", rev="r1 (13.12 01:05: GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch 4a50cf88; L9 4195ee07 + 29 = L10 c29c81e2, src/swift.c d87a09ca)", strat="NUCLEU HAO", modul="core (libhao: metadatele Swift oaspete predate runtime-ului nativ, independent de hardware)",
    stare="STUDIU (13.12 01:05): scris, se aplică fără fuzz pe L9; verificat doar sintactic; urmează construirea L10 și testul privat pe MacBook; neinstalat", contabilizat=False,
    titlu="Țintele actorilor Swift distributed din cod oaspete (__swift5_acfuncs) vizibile pentru runtime-ul Swift nativ (GG-ISS-068: PairVerify Rapport, AirDrop dublură)",
    fisiere=[("src/swift.c d87a09ca","libhao L10 (de construit)","libhao L9 666f6f2a (S11)")],
    sursa="src/swift.c: index doar-adăugare al secțiunilor __TEXT,__swift5_acfuncs oaspete (acf_register, din hao_swift_register_image, înaintea predării celorlalte recorduri); slotul de import swift_findAccessibleFunction al lui libswiftDistributed (stub x86_64 ff 25; în cache slot GOT unificat) legat o dată pe proces la hao_find_accessible: căutarea nativă întâi, apoi indexul oaspete, cu comparația makeSymbolicMangledNameStringRef; mprotect/mach_vm_protect pe pagina slotului și protecția refăcută",
    dependente=["libhao L9 4195ee07 (L8 + 28 r2)", "swiftmeta.c K_DISTRIBUTED (insula accesorului) și puntea simplă runtime.c plain_callback_args", "libswiftDistributed nativ din cache-ul x86_64 72c64d87"],
    dovezi="Sonda12 (00:09:43: ExecuteDistributedTargetError la 1 ms după rezolvarea actorului; martor nativ reușit 00:09:57); Sonda13 (13 ținte distributed în rapportd, fără izolare; cache 72c64d87); trie-ul de exporturi libswiftCore (fără înregistrare acfuncs); ImageInspectionMachO.cpp / AccessibleFunction.cpp / DistributedActor.cpp (swift main)",
    aplicabilitate="SISTEMIC: toate procesele traduse cu actori Swift distributed în cod oaspete executați de un sistem de actori nativ (Network Distributed, XPCDistributed etc.), nu doar rapportd",
    rollback="snapshotul S11 41290CA7 (libhao L9) / S10 84C69357 (L6)", inlocuieste="—",
    note="Acceptanța: test privat PASS (oaspete = oracol, martorul L9 reproduce eroarea), apoi după instalare: o singură intrare a MacBook-ului în AirDrop pe iMac în modul „Oricine”, transfer cu SHA-256 identic, fără ExecuteDistributedTargetError în jurnalul rapportd. Se contabilizează doar după instalare și acceptanță."),
'''
s = s[:k] + REC + s[k:]
open(p, 'w', encoding='utf-8').write(s); print('ok data')
