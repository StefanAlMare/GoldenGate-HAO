# upd_s9z35.py — 13.12 00:05: GG-S11-Sonda12 r1 oprită la pasul 1 (defect al probei), r1b 822de8e5; verificarea scripturilor trece pe lint_bash32.py.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 00:05 DEFECT DE PROBĂ (al meu): GG-S11-Sonda12 r1 62de5f3a s-a oprit la 23:56:16 în pasul 1 (rapoarte/Sonda12-20261212-235604.txt): „line 108: MBCN?: unbound variable” — în bash 3.2 de pe macOS, „$MBCN” urmat direct de ghilimeaua ” (octet non-ASCII) e citit ca alt nume de variabilă; nimic schimbat pe vreo mașină (doar citire). '
    'Reparat în r1b 822de8e5 („${MBCN}”). Cauza sistemică: verificarea mea cu grep -P rula în container printr-un grep înlocuit (ugrep cu --encoding=UTF-8), care nu vedea octeții non-ASCII ⇒ verificarea era ineficientă. '
    'Înlocuită cu GG-MBP91-CHECKPOINT/lint_bash32.py (Python, pe octeți), rulat pe toate scripturile GG-ETAPA2/*.command, GG-MBP91-CHECKPOINT/*.command și GG-S11/diferential/*.command: 0 cazuri după reparație.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
