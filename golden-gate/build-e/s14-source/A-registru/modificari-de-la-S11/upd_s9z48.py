# upd_s9z48.py — 13.12 02:50: GG-S12-Sonda14 r1 oprită singură în pasul 0 (defect de probă), reparată în r1b ef53ffbd.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 02:50 DEFECT DE PROBĂ (al meu): GG-S12-Sonda14 r1 4ab530c0 (comanda 17, rulată de proprietar 02:49:20, rapoarte/Sonda14-20261213-024920.txt) s-a oprit în pasul 0: verificarea „altă probă rulează” folosea modelul pgrep „GG-S1[12]-…Sonda[0-9]+\\.command”, care se potrivea cu propriul proces (pid 88240, 88242); nicio conexiune la MacBook, nimic schimbat. '
    'Reparat în r1b ef53ffbd (modelul exclude Sonda14). Cauza sistemică a scăpării: simularea rula scriptul sub alt nume (sim.command); de acum simularea rulează scriptul sub numele lui real, în aceeași structură de dosare (refăcută: pasul 0 trece). Aceeași comandă 17 redată lui proprietar.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
