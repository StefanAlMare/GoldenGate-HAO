# upd_s9z53.py — 13.12 03:45: GG-S12-Sonda16 r1 (comanda 19) FAIL = defect al sondei (clang fără SDK), corectată în r1b; comanda 19 redată.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 03:45 SONDA16 r1 FAIL = DEFECT AL SONDEI, NU DOVADĂ (rulată de proprietar 03:41:39, rapoarte/Sonda16-20261213-034139.txt): compilarea gg_avc_meta pe iMac a eșuat („fatal error: stdio.h file not found”) pentru că r1 chema clang fără SDK-ul macOS (-isysroot); oprirea a venit înainte de orice pas pe MacBook (nimic copiat, rulat sau citit acolo). '
    'CORECTAT: GG-S12-Sonda16 r1b 5f32fdbf (xcrun --find clang + xcrun --sdk macosx --show-sdk-path + -isysroot, ca la R19; oprire curată dacă lipsesc); gg_avc_meta.c e385f965 (declarația objc_copyClassNamesForImage sub #ifndef __APPLE__, cast cputype; logica neschimbată). Simulare PASS 7/0 (doar simulare; compilarea reală se verifică la rulare). '
    'Copiate în GG-ETAPA2/ și GG-S12/diferential/ (+x, sha verificat). Comanda 19 redată lui proprietar, de rulat după ce termină pașii Core 2 (nu în paralel).'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'garda sistemică „grupul nedecodabil se omite” propusă, la decizia lui proprietar.'
assert t.count(old) == 1
t = t.replace(old, 'garda sistemică „grupul nedecodabil se omite” aprobată de proprietar (03:14), în construcție; Sonda16 r1 (03:41) a eșuat din vina sondei (clang fără SDK pe iMac, nimic rulat pe MacBook), r1b corectată și redată.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
