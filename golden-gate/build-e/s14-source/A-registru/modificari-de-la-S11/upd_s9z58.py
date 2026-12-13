# upd_s9z58.py — 13.12 04:30: calificarea r2 (comanda 21) PASS 16/0; tranzacția S13 finalizată și copiată pe iMac; se cere GO-ul lui proprietar.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 04:30 CALIFICAREA r2 PASS (comanda 21, 04:27:41, rulată de proprietar în paralel cu instalarea Core 2; raport GardaAVC-Calificare-20261213-042741.txt 7b63623c): REZULTAT 16/0. '
    'Garda pe MacBook: sim 13/0, real 9/0 (instalată pe VCMediaNegotiatorV2 real, omite cam2 dintr-un blob real); jurnalul gărzii vizibil (12 mesaje: INSTALLED 2, OMIT 3 — reparația zsh/„log” confirmată); '
    'candidatul avconferenced 0761d373 (identic cu r1, determinist, verify, identificator, 86 drepturi identice octet cu octet cu tcc.allow Camera/MediaLibrary/Microphone/ScreenCapture, doar LC_LOAD_DYLIB nou în x86_64, arm64e neschimbat), garda 3ca93b44 UUID E5BD6321; '
    'precedentul TCC: corespotlightd rulează ad hoc cu tcc.allow. Tranzacția S13 finalizată: mk13.py e7a08795 → GG-SNAPSHOT-S13 52f85594 (GG-SNAPSHOT-S13/), GG-S13-Instalare 447610e8 (precondiția fixată pe raportul 7b63623c; testată pe raportul real: PRECOND_OK), GG-S13-Dupa 0c199797 (GG-ETAPA2/). '
    'Neaplicată; se cere GO-ul lui proprietar (comanda 22 = GG-S13-Instalare, cu MacBook-ul oprit și discul E la iMac; apoi comanda 23 = GG-S13-Dupa).'))
s = '\n'.join(lines)
a = '; tranzacția S13 (motor 52f85594, acceptanța GG-S13-Dupa) pregătită, simulată, neaplicată'
assert s.count(a) == 1
s = s.replace(a, '; calificarea r2 (comanda 21, 04:27) PASS 16/0 pe garda 3ca93b44 și candidatul 0761d373; tranzacția S13 (motor 52f85594, GG-S13-Instalare 447610e8, acceptanța GG-S13-Dupa 0c199797) gata, neaplicată, în așteptarea GO-ului lui proprietar')
a2 = 'calificare GG-S12-GardaAVC-Calificare.command r2 a1e3c0b4, r1 fae15324 retrasă)'
assert s.count(a2) == 1
s = s.replace(a2, 'calificare GG-S12-GardaAVC-Calificare.command r2 a1e3c0b4 PASS 16/0 13.12 04:27, r1 fae15324 retrasă; tranzacție GG-SNAPSHOT-S13 52f85594)')
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = ' 04:26: tranzacția S13 (garda + avconferenced, peste S12 3DA267B4) și acceptanța ei pregătite, neaplicate.'
assert t.count(old) == 1
t = t.replace(old, old + ' 04:30: calificarea r2 PASS 16/0 pe MacBook (garda în AVConference-ul real, jurnal vizibil, drepturi identice); S13 gata, se așteaptă GO-ul.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
