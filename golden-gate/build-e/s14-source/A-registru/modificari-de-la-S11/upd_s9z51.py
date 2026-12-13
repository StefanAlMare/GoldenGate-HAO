# upd_s9z51.py — 13.12 03:32: GG-S12-Sonda15 r1 (comanda 18) analizată (GG-ISS-075); GG-S12-Sonda16 r1 dată (comanda 19, GG-ISS-034).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-075', P('13.12 03:32 LOCALIZAT (GG-S12-Sonda15 r1 39979d84 = comanda 18, rulată de proprietar 03:23:31–03:29:14, rapoarte/Sonda15-20261213-032331.txt + dosar; doar citire, fără sudo; S12 3DA267B4, L10 752866dd; PASS; 0 .ips). '
    'TRADUCERE: HAO = sharingd, rapportd (utilizator și sistem), identityservicesd, loginwindow, wifip2pd, bluetoothuserd, bluetoothaudiod, BluetoothUIServer, RapportUIAgent; NATIV x86_64 = bluetoothd, airportd, coreauthd, ctkd, ctkahp, authd, SecurityAgent, userauthd, nearbyd, companiond, mediasharingd, ContinuityCaptureAgent, mediacontinuityd. '
    'CAPABILITĂȚI: MacBook Wi-Fi AirPort Extreme (0x14E4, 0x133) 802.11ac, AirDrop Supported, Auto Unlock Supported; Bluetooth BCM_20703A1 On (LEA, GATT); iMac la fel Supported. Dosarul ~/Library/Sharing/AutoUnlock: ltk.plist (07.12 19:51), pairing-records.plist (13.12 03:04), subdosarele A/C/D. Chei sharingd prezente (valorile necitite): AutoUnlockDevicesMissingSessionKey, AutoUnlockPeerRetries (RetryDate/RetryMultiplier), AutoUnlockPresentedBluetoothError, AutoUnlockPresentedWiFiError, AutoUnlockWatchCurrentlyInList, AutoUnlockSuggestedPeers. rapportd de sistem (AuthenticationHintsProvider) runs 0 înainte și după. '
    'TESTE: A (ecran blocat) și B (somn): niciun mesaj Apple Watch, nu s-a deblocat, ceasul n-a reacționat; C (debifare + rebifare): bifată fără eroare. '
    'MECANISM: la trezire loginwindow activează furnizorul de indicii, sharingd pornește încercarea (Starting attempt, BLE scan), găsește ceasul (bluetoothd: Watch7,5) și abandonează în ~15 ms: „Found Device” → „Failed to get peer state” → „Peer not available” → SFAutoUnlockErrorDomain 128; apoi „Error sending AWDL info -6745” (SFAutoUnlockErrorDomain 103 „AWDL info exchange failed”). '
    'Cauza din amonte în jurnal: „IDS device not cloud paired” (418× în 3 ore, de la 00:28 la 03:13; 22× în A, 44× în B): ceasul NU e împerecheat prin cloud (cloudpaird / iCloud) cu MacBook-ul. Secundar: „Local attested LTK missing” 17×, „Could not get ltkInfoForDeviceID localAttestedLTK” 23×, „Failed to sign remote key” 44×, „Failed to get peer state” 130×. La C, rebifarea dă MetricEvent AutoUnlock.Setup success true, dar starea nu se schimbă („Device not enabled but can create session …”). La 03:04:37 panoul Touch ID și parolă a cerut „repair cloud pairing” fără efect vizibil. '
    'Nu e radioul și nu e placa (ambele Supported); nu e GG-ISS-034. IPOTEZE de dovedit: (1) cloudpaird (stare de traducere neinventariată) nu finalizează împerecherea prin cloud cu ceasul; (2) sincronizarea iCloud Keychain („view syncing”) nu funcționează pe MacBook sub HAO; (3) cheia locală atestată cere o atestare pe care un Intel fără Secure Enclave nu o poate da (sharingd rulează doar codul arm64e, felia x86_64 e stub HAO). '
    'PASUL URMĂTOR: o sondă doar de citire pe cloudpaird, starea iCloud Keychain (octagon/CKKS) și lista de aparate împerecheate prin cloud; întrebat proprietar dacă deblocarea cu ceasul merge pe iMac (martor).'))
upd('GG-ISS-034', P('13.12 03:32 DATĂ comanda 19 = GG-ETAPA2/GG-S12-Sonda16.command r1 60dc0f14 (sursa GG-S12/diferential/; programul GG-S12/garda-avc/src/gg_avc_meta.c 2da745e1; doar citire, fără sudo): compilează pe iMac gg_avc_meta (x86_64), îl rulează pe MacBook din /tmp și îl șterge; scoate metadatele Objective-C ale negocierii AVConference din felia x86_64 încărcată (clase, ivari, proprietăți, metode cu adrese și tipuri), octeții metodelor setupStreamGroupsWithRemoteMediaBlob:, negotiateStreamGroupConfig:remoteInviteBlob:, processRemoteNegotiationData: și harta selectorilor/claselor; plus semnătura, drepturile și comenzile de încărcare ale avconferenced, precedentul ad hoc corespotlightd (rețeta Build E nr. 12) și boot-args. Verificat doar prin simulare în container (clang/codesign/plutil/sysctl falși): PASS 7/0; sursa C verificată sintactic cu antete Mach-O de probă (compilarea reală se face pe iMac).'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'GG-ISS-075: deblocarea cu Apple Watch nu merge (sharingd tradus de HAO), deschis, Sonda15 în pregătire.'
assert t.count(old) == 1
t = t.replace(old, 'GG-ISS-075: deblocarea cu Apple Watch nu merge; Sonda15 (03:29): placa Wi-Fi și Bluetooth raportează Auto Unlock Supported, încercarea pornește și se oprește în ~15 ms pentru că ceasul nu e împerecheat prin cloud cu MacBook-ul („IDS device not cloud paired”, plus „Local attested LTK missing”); de studiat cloudpaird și iCloud Keychain.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
