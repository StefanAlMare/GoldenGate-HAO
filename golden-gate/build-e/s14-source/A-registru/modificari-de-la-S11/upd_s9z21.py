# upd_s9z21.py — 12.12 19:40: GG-Audit-28 r3b = BENEFICIU (FindMy → ndoagent); 28 r2 rămâne până la decizia lui proprietar.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
E = ('12.12 19:40 GG-Audit-28 r3b f4e42468 (19:32–19:38, rapoarte/Audit-28-20261212-193222.txt + analiza.txt; doar citire, analiza rulată pe MacBook în fundal): PASS 3 / FAIL 0, GG_AUDIT28=BENEFICIU. '
     'Patch 28 r2 acționează într-un singur proces: FindMyDeviceSharedConfigurationXPCService[423] (root, prin HAO) → com.apple.ndoagent (LaunchAgent, sesiunea 501), 15 redirecționări, prima 16:56:55. '
     'S11 (cu 28, 164 min): 7 căutări eșuate „No such process”, toate 16:54:48–16:54:55 (înainte de login), 0 după prima redirecționare. '
     'S10 (fără 28, pornirea 05:27:01–16:50:52): căutări eșuate repetate toată ziua, după login (05:33, 10:42, 11:43, 14:45, 16:03 …); numărătoarea S10 (31) include greșit și fereastra S11 (--end neaplicat în probă), deci S10 singur ≈ 24. '
     'Concluzie: beneficiu colateral DOVEDIT în jurnal (serviciul de configurare Find My ajunge la ndoagent), efect vizibil pentru utilizator nedovedit. Conform condiției lui proprietar (18:24) 28 r2 NU se scoate fără acordul lui; '
     'nu rezolvă GG-ISS-068 (bluetoothd nativ). Decizia: cerută lui proprietar. Rulările r1 (NECLAR, fereastra S10 greșită), r2 (oprită la conectare) și r3 (cerea cheie SSH în loc de parolă) = erori de probă. || ')
upd('GG-ISS-068', lambda t: t.__setitem__(4, E + t[4]))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-XPC-USERSESSION", rev="r2'); j = s.index('stare="', k) + len('stare="')
s = s[:j] + 'CANDIDAT INSTALAT în S11 — BENEFICIU COLATERAL DOVEDIT 12.12 19:40 (GG-Audit-28 r3b: FindMyDeviceSharedConfigurationXPCService → com.apple.ndoagent, 0 căutări eșuate după redirecționare față de ≈24 în S10 după login): rămâne instalat până la decizia lui proprietar; propunerea de scoatere din 18:35 e suspendată. || ' + s[j:]
open(p, 'w', encoding='utf-8').write(s); print('ok')
