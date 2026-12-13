# upd_s9z52.py — 13.12 03:41: martorul pentru GG-ISS-075 confirmat de proprietar (deblocarea cu ceasul merge pe iMac și pe celelalte aparate).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-075', P('13.12 03:40 proprietar: „Deblocarea pe iMac merge și pe alte dispozitive. Nu e nevoie să o mai faci.” ⇒ contul, ceasul și iCloud sunt în regulă (martori nativi funcționali); defectul e limitat la MacBook. Citire aleasă: nu se mai verifică iMac-ul/celelalte aparate; lucrul continuă doar pe MacBook (întrebat proprietar dacă voia de fapt renunțarea la temă). Pregătită GG-S12-Sonda17 r1 8ebba2a0 (doar citire, fără sudo, fără întrebări; cloudpaird, Octagon/CKKS, cheile Bluetooth de nivel 1, jurnalul de 3 ore; simulare PASS 8/0), de dat după Sonda16.'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
