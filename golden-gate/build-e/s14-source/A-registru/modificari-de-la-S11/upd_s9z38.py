# upd_s9z38.py — 13.12 00:35: pregătirea GG-S11-Sonda13 r1 e5ac5f7e (doar citire) pentru ISS-068.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 00:35 PREGĂTIT GG-S11-Sonda13 r1 e5ac5f7e (GG-ETAPA2/ și sursa în GG-S11/diferential/; comanda 13 dată lui proprietar; doar citire, fără sudo, fără pași pentru proprietar în afară de parola SSH): '
    '(1) rapportd de utilizator de pe MacBook rulează tradus (lsof: /usr/lib/hao/libhao.dylib); (2) /usr/libexec/rapportd de pe MacBook citit prin SSH în /tmp/gg-s13-rapportd.bin pe iMac (șters la final, nu rămâne în Golden): '
    'recordurile __TEXT,__swift5_acfuncs din felia arm64e, ținta startPairVerify… și biții Flags (bitul 1 = accesor cu izolare, 11 argumente); martor: rapportd nativ al iMac-ului; '
    '(3) UUID-ul cache-ului dyld x86_64 instalat pe MacBook față de cel analizat static (72c64d87…, S4 26B131). '
    'Verificat înainte: bash -n, lint bash 3.2 (lint_bash32.py) curat, parserul Mach-O testat pe un fișier sintetic (fat x86_64 + arm64e), interpretarea liniilor ps/lsof testată pe date simulate (verificare doar prin simulare, nu pe MacBook).'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
