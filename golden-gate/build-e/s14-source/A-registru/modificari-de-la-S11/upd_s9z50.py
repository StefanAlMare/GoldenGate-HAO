# upd_s9z50.py — 13.12 03:22: decizia lui proprietar pentru garda FaceTime (03:14) și GG-S12-Sonda15 r1 pregătită (comanda 18).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 03:14 DECIZIA proprietar (card): „Construiește garda” — se construiește garda sistemică „grupul nedecodabil se omite” în negocierea AVConference; ordinea: studiul codului de negociere din cache-ul actual S4 și al mecanismului HAO pentru procesele native x86_64, candidatul, simularea, apoi instalarea DOAR cu GO-ul lui proprietar. Decizia R4 (limitare acceptată) e înlocuită pentru apelurile inițiate. Nimic construit sau instalat încă.'))
upd('GG-ISS-075', P('13.12 03:22 PREGĂTIT (nerulat) GG-ETAPA2/GG-S12-Sonda15.command r1 39979d84 = comanda 18 (sursa în GG-S12/diferential/; doar citire, fără sudo): (1) inventarul sistemic al joburilor deblocării (sharingd, rapportd utilizator și sistem, bluetoothd, loginwindow, coreauthd, authd, wifip2pd/airportd, identityservicesd, nearbyd) și starea de traducere HAO/nativ a binarelor; (2) capabilitățile Wi-Fi (Auto Unlock, AirDrop) și Bluetooth pe MacBook și pe iMac, dosarul ~/Library/Sharing/AutoUnlock doar ca nume/mărimi/date, numele cheilor sharingd legate de deblocare, starea rapportd de sistem înainte și după; (3) jurnalul AutoUnlock din ultimele 3 ore; (4) 3 teste ghidate în ferestre marcate: A ecran blocat, B somn, C opțional (debifarea și rebifarea opțiunii Apple Watch, acțiunea lui proprietar, reversibilă); (5) jurnalele ferestrelor, rapoartele .ips noi și analiza. Întrebările trec prin ieșirea normală și scriptul așteaptă să apară pe ecran înainte de citire (lecția Sonda14). Verificat doar prin simulare în container, sub numele real (pty cu răspunsuri; ssh/launchctl/ps/log/system_profiler/defaults falși; pgrep cu excluderea strămoșilor ca pe macOS): PASS 10/0, ramura „sare testul” verificată, adresele hardware și e-mailurile mascate în analiză, codurile de eroare păstrate.'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
