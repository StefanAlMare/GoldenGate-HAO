# upd_s9z19.py — 12.12 19:00: mandatul GG-MBP91-S11-CONTINUATION-R1; proba releului suspendată (fără extinderea privilegiilor).
import ast, re
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
E = ('12.12 19:00 MANDAT GG-MBP91-S11-CONTINUATION-R1 (proiectantul șef, prin proprietar; predarea S11-R1 recepționată integral): ISS-068 rămâne DESCHIS; '
     'investigația continuă FĂRĂ extinderea privilegiilor sau relaxarea autorizării; 28 r2 se retrage numai după verificarea diferențială a celorlalte procese (GG-Audit-28, doar citire, înaintea restartului); '
     'instrumentul AirDrop se corectează: transferul se confirmă după conținut și digest, independent de nume. Proba GG-ISS068-Releu-Proba r1 a24847f4 SUSPENDATĂ (nerulată): releul ar fi un serviciu root nou, cu un drept privat Apple (com.apple.rapport.Client) pus de noi prin semnare ad hoc = extindere de privilegii, contrar mandatului. || ')
upd('GG-ISS-068', lambda t: t.__setitem__(4, E + t[4]))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-USERSERVICE-RELAY"'); j = s.index('stare="', k) + len('stare="')
s = s[:j] + 'SUSPENDAT 12.12 19:00 (mandatul GG-MBP91-S11-CONTINUATION-R1: fără extinderea privilegiilor sau relaxarea autorizării; releul cere un drept privat Apple semnat ad hoc), proba nerulată || ' + s[j:]
open(p, 'w', encoding='utf-8').write(s); print('ok')
