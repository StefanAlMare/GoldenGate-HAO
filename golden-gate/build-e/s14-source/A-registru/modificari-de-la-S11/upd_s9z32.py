# upd_s9z32.py — 12.12 22:20: rezultatele GG-S11-Sonda11 r1 cfeb0413 (21:59–22:10:44, doar citire): ISS-068 + profil airdrop_descoperire.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
R = 'GG-S11-Sonda11 r1 cfeb0413 (21:59–22:10:44, rapoarte/Sonda11-20261212-215908.txt + dosar; doar citire, fără sudo; MacBook S11 41290CA7, L9 666f6f2a; fereastra AirDrop deschisă pe iMac la 22:09:06; PASS 7 / FAIL 0)'
upd('GG-ISS-068', P('12.12 22:20 ' + R + ': proprietar vede 2 icoane MacBook (22:10:38). '
    'REZULTAT: sharingd pe iMac (browserul Network „app_svc: com.apple.sharingd.AirDrop”, adică descoperirea AirDrop prin Rapport) primește MacBook-ul DE DOUĂ ORI, la 132 ms distanță: '
    '(1) 22:10:26.634 service_id A711A8B5-4629-44F5-B41D-472D88659DBC, id:b6ee14ca, name „2012 - <PROPRIETAR>”, model:MacBookPro9,1; id-ul e același ca la iPhone, iPad și Apple Watch (dispozitiv al aceluiași cont ⇒ icoana de calculator); '
    '(2) 22:10:26.766 service_id B5855411-D6F5-4CEA-97F7-A081C54581EB, doar name „2012 - <PROPRIETAR>”, FĂRĂ id și FĂRĂ model ⇒ intrarea generică (icoana de persoană); urmează „Missing ContactID From Endpoints” (22:10:26.767; mesajul apare și la 22:09:51, deci nu e dovadă în sine). '
    'iPhone, iPad și Watch apar o singură dată, fiecare cu id și model. Calea Bonjour/AWDL veche e eliminată de iMac („Dropping legacy endpoint … since the device supports PIN pair, so it should be discovered over Rapport”, 22:10:26.634) ⇒ dublura NU vine din AWDL/Bonjour. '
    'CONCLUZIE (dovedită pe partea iMac): MacBook-ul e publicat prin Rapport ca două servicii AirDrop distincte, unul cu identitatea contului și modelul, al doilea fără identitate. '
    'NEDOVEDIT: ce proces sau ce instanță de pe MacBook publică al doilea serviciu (rapportd de utilizator sau de sistem, altă cale; de verificat și cele două interfețe ale MacBook-ului active în aceeași rețea, en0 Ethernet și en1 Wi-Fi). Eșecul bluetoothd → com.apple.rapport (domeniu 3) se re-verifică în sonda următoare, fără să fie presupus cauză. '
    'DEFECT DE PROBĂ (al meu, nu al sistemului): partea dns-sd nu a prins nimic (imac/browse.txt gol, nici antetul „Browsing for”): ieșirea dns-sd redirecționată în fișier s-a pierdut la oprire; nu afectează concluzia, care vine din jurnalul sharingd. '
    'PASUL URMĂTOR (doar citire, după checkpointul C1): sonda 12 pe MacBook și iMac: procesele rapportd (system/gui) și cine publică serviciul AirDrop app_svc, jurnalul rapportd în fereastra AirDrop, legat de cele două service_id; dns-sd prin pty (script -q).'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
anchor = '   "kernel_si_sandbox": '
assert t.count(anchor) == 1 and '"airdrop_descoperire"' not in t
val = ('12.12 22:20 (GG-S11-Sonda11 r1 cfeb0413, pe S11 41290CA7, doar citire): pe macOS 26.7.3 (iMac) AirDrop descoperă dispozitivele prin Rapport '
       '(Network app_svc com.apple.sharingd.AirDrop); calea Bonjour/AWDL veche e eliminată pentru dispozitivele cu PIN pair. MacBook-ul (nume „2012 - <PROPRIETAR>”, AirDrop „Everyone”, '
       'awdl0 activ, en0 Ethernet și en1 Wi-Fi active, ambele în aceeași rețea locală) apare în iMac de două ori: cu id de cont + model MacBookPro9,1 și fără id/model (GG-ISS-068).')
import json
t = t.replace(anchor, '   "airdrop_descoperire": ' + json.dumps(val, ensure_ascii=False) + ',\n' + anchor, 1)
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
