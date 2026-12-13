# upd_s9z34.py — 12.12 23:55: reluarea după C1 (GO proiectant-șef 23:43): verificarea C1 + GG-S11-Sonda12 r1 62de5f3a PREGĂTITĂ.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('12.12 23:55 PROBĂ PREGĂTITĂ (nerulată): GG-ETAPA2/GG-S11-Sonda12.command r1 62de5f3a (doar citire, fără sudo, iMac + MacBook; simulată în container PASS 9/0, doar simulare). '
    'Caută cine publică a doua intrare app_svc: procesele rapportd (sistem/utilizator) și sharingd pe ambele mașini, starea launchd și serviciile lor (system/com.apple.rapportd, gui/UID/com.apple.rapportd-user, gui/UID/com.apple.sharingd), scutil --nwi; '
    'pe iMac dns-sd prin pty (repară defectul Sonda 11) pentru _companion-link, _rdlink, _airdrop (și -includep2p dacă există), rezolvarea instanțelor cu cheile TXT rp*; jurnalul rapportd + sharingd în fereastra AirDrop pe ambele mașini; '
    'pe MacBook jurnalul rapportd/sharingd filtrat în ferestrele de pornire ale proceselor (înregistrarea serviciului); câte icoane vede proprietar. Raportul se scrie complet înainte de ieșire (golirea fluxului de raport).'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
s = open('stare_s8.py', encoding='utf-8').read()
assert 'VERIFICARE_C1' not in s
s += '\nVERIFICARE_C1 = ' + repr('12.12 23:41 (VM, doar citire) după fereastra de mentenanță: C1-manifest-reluare.tsv r2 (43f7b513): 1 443 / 1 445 identice; 2 lipsă = BaseSystem-x86_64.dmg 25G342 și IPSW 27.2.1, eliberate în C1 §B.2 și arhivate de Curent Codex (GO proiectant-șef 23:43: „conservate în arhivă”); nu sunt necesare etapei active, nu se restaurează. Spațiu liber 251,0 GiB (proiectant-șef: 250,92 GiB).') + '\n'
open('stare_s8.py', 'w', encoding='utf-8').write(s)
g = open('gen.py', encoding='utf-8').read()
a = 'A("**Starea fizică la checkpointul C1:** " + S8.CHECKPOINT_C1)'
assert g.count(a) == 1 and 'VERIFICARE_C1' not in g
g = g.replace(a, a + '\nA("")\nA("**Verificarea C1 la reluare:** " + S8.VERIFICARE_C1)', 1)
b = '"checkpoint_c1":S8.CHECKPOINT_C1},'
assert g.count(b) == 1
g = g.replace(b, '"checkpoint_c1":S8.CHECKPOINT_C1,"verificare_c1":S8.VERIFICARE_C1},', 1)
open('gen.py', 'w', encoding='utf-8').write(g); print('ok stare/gen')
