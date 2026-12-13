# upd_s9z36.py — 13.12 00:25: rezultatele GG-S11-Sonda12 r1b 822de8e5 (00:03:57–00:12:02, doar citire): ISS-068 mecanismul dublurii + profil.
import ast, json
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
R = 'GG-S11-Sonda12 r1b 822de8e5 (00:03:57–00:12:02, rapoarte/Sonda12-20261213-000357.txt + dosar; doar citire, fără sudo; MacBook S11 41290CA7, L9 666f6f2a; fereastra AirDrop pe iMac 00:10:02–00:11:51; PASS 9 / FAIL 0)'
upd('GG-ISS-068', P('13.12 00:25 ' + R + ': proprietar vede 2 icoane MacBook. '
    'PROCESE: MacBook = un singur rapportd (de utilizator, pid 478, pornit 19:45:24) și sharingd 525; system/com.apple.rapportd pe MacBook „not running, runs = 0” (în 27 are în plus serviciile com.apple.aps.servicediscovery și com.apple.ApplicationService.ServiceDiscovery); iMac = rapportd de utilizator 551 + rapportd --system 63985 (rulează). ⇒ dublura NU vine dintr-un al doilea proces rapportd pe MacBook. '
    'MECANISM (jurnalul rapportd al iMac-ului, 00:09:42–00:09:43): rapportd pe iMac (descoperire cu cflags < BLE Friends SessionPaired AdHocPaired >) găsește MacBook-ul ca DOUĂ dispozitive: '
    '(1) „IDS BBzKvQEh, Nm BBEXmINa, Md …, ADSID …, SF < BLE DuetSync WiFiP2P Owner AirDropUsable >” = dispozitiv al aceluiași cont ⇒ endpoint 29A61A04 cu id și model MacBookPro9,1 (icoana de calculator); '
    '(2) „ID BBRcOYOb, Nm BBEXmINa (același nume), SF < PairingMode AirDropUsable >” = anunțul de împerechere cu cod, fără IDS/cont ⇒ endpoint B5855411 doar cu numele (icoana de persoană); „Did not find match to update existingEndpoint … Removing existing out of date mapping and adding new one” ⇒ iMac-ul nu leagă (2) de (1). '
    'Pe MacBook: sharingd „BLE NearbyInfo airDropUsable 0 -> 1 (discoverableLevel=2)” la 19:46:08.479, apoi rapportd „Starting advertising for pairing session / pre-pairing session with server identity” la 19:46:08.978 ⇒ anunțul (2) e pornit de modul AirDrop „Toată lumea” (discoverableLevel 2). '
    'dns-sd prin pty a mers (3 antete), dar pe infrastructură nu există instanțe _companion-link/_rdlink (MacBook „Bonjour advertise name: no”; descoperirea e prin BLE + AWDL). '
    'NEDOVEDIT: dacă dublura e comportamentul nativ al modului „Toată lumea” (și un Mac nativ apare de două ori) sau un defect al portării (corelarea anunțului de împerechere cu identitatea contului). '
    'PASUL URMĂTOR (observație, fără patch): (a) pe MacBook, câte icoane are iMac-ul nativ (tot „Toată lumea”) în fereastra AirDrop; (b) MacBook pe „Doar contacte” (setare de utilizator, reversibilă, făcută de proprietar) ⇒ câte icoane MacBook vede iMac-ul; apoi revenire la „Toată lumea”.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
anchor = '   "airdrop_descoperire": '
i = t.index(anchor); j = t.index('\n', i)
old = t[i:j]
val = json.loads(old[len(anchor):].rstrip(','))
val = val + (' || 13.12 00:25 (GG-S11-Sonda12 r1b 822de8e5): pe MacBook un singur rapportd (de utilizator); system/com.apple.rapportd nepornit (runs 0). '
       'Cu AirDrop „Toată lumea” (discoverableLevel 2) macOS 27 pornește și anunțul de împerechere cu cod (rapportd „pairing / pre-pairing session”); iMac-ul îl vede ca dispozitiv separat „PairingMode AirDropUsable” fără identitatea contului. '
       'Nu există instanțe _companion-link pe Ethernet/Wi-Fi (descoperire prin BLE + AWDL).')
t = t[:i] + anchor + json.dumps(val, ensure_ascii=False) + ',' + t[j:]
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
