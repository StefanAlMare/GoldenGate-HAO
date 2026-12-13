# upd_s9z45.py — 13.12 02:33: testul FaceTime al lui proprietar pe S12 (02:31), ISS-034 redeschis pentru reverificare; Sonda14 în pregătire.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 02:31 TEST FIZIC proprietar pe S12 3DA267B4 (libhao L10): (a) cu aplicația FaceTime ÎNCHISĂ, apelul primit NU sună pe MacBook, în timp ce celelalte calculatoare și iPhone-ul sună — SIMPTOM NOU, defect (un Mac nativ sună și cu aplicația închisă); '
    '(b) cu FaceTime deschis, apelul primit apare și se acceptă, dar fără sunet și fără imagine; (c) apel inițiat de pe MacBook: apare „conectat”, fără sunet și fără imagine (pe 07.12, R16, MacBook-ul rămânea „sună”; acum trece în „conectat”). '
    'Interpretare provizorie, nedovedită: (b) și (c) se potrivesc cu limitarea HEVC din R4 dacă apelurile au fost video (avconferenced abandonează toată negocierea, deci și sunetul); cerut lui proprietar testul DOAR AUDIO (pe 07.12 20:15 mergea). '
    'De reverificat (corectura 00:37): R14 a declarat avconferenced/callservicesd/identityservicesd „nativi” după criteriul greșit; dacă rulează traduși de HAO, verdictul R19 „proces Apple nativ, în afara HAO” trebuie refăcut. '
    'PASUL URMĂTOR: GG-S12-Sonda14 (doar citire, comanda 17): apelul cu aplicația închisă + apel audio + apel video, jurnalele callservicesd/identityservicesd/avconferenced/apsd/FaceTime pe ferestre marcate și starea de traducere a tuturor daemonilor FaceTime/Continuity.'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'GG-ISS-034 (video FaceTime cu iPhone-ul) = LIMITARE ACCEPTATĂ, fără patch (reevaluat 08.12: nicio cale în reguli).'
assert t.count(old) == 1
t = t.replace(old, old + ' 13.12 02:31 (S12, test proprietar): cu FaceTime închis apelul nu sună pe MacBook (nou); apelurile primite și inițiate se conectează fără sunet și imagine; de reverificat cu apel doar audio și GG-S12-Sonda14 (starea de traducere HAO a daemonilor FaceTime).')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
