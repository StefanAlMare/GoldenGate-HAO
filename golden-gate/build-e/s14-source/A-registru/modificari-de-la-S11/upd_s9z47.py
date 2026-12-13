# upd_s9z47.py — 13.12 02:48: al treilea test FaceTime al lui proprietar (02:48): apel AUDIO inițiat, MacBook-ul rămâne la „sună” după răspuns.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 02:48 TEST AUDIO proprietar (2): apel FaceTime AUDIO („normal, fără video”) inițiat de pe MacBook: sună, persoana cealaltă răspunde, dar pe MacBook apelul nu trece în „conectat” și continuă să sune. '
    'Pe 07.12 20:15 apelul doar audio se conecta și mergea perfect ⇒ REGRESIE pe audio față de R4 (nu se explică prin limitarea HEVC, care privea doar video). Același tablou ca la video în R16 (07.12): VCSession rămâne „Starting”. De verificat cu GG-S12-Sonda14 testul C.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
