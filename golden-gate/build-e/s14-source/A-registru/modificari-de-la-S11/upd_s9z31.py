# upd_s9z31.py — 12.12 22:15: GG-S11-Sonda11 r1 cfeb0413 PREGĂTITĂ (doar citire): descoperirea AirDrop pentru dublura ISS-068.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('12.12 22:15 PROBĂ PREGĂTITĂ (nerulată): GG-ETAPA2/GG-S11-Sonda11.command r1 cfeb0413 (doar citire, fără sudo, iMac + MacBook; simulată în container PASS 7/0). '
    'Cu fereastra AirDrop deschisă pe iMac (60 s): dns-sd -B/-L _airdrop._tcp pe iMac (instanțe, interfață, TXT, care se rezolvă la MacBook), jurnalul sharingd pe ambele mașini în aceeași fereastră, numele și modul de descoperire AirDrop (doar citire), interfețele awdl0/en0/en1, și câte icoane MacBook vede proprietar în acel moment.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
