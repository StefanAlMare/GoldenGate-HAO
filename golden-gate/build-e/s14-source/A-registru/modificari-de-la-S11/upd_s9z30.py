# upd_s9z30.py — 12.12 22:05: CORECȚIE ISS-068 din analiza statică (doar citire) a WPDaemon/Rapport x86_64 din cache-ul dyld Golden run-s4.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
E = ('ANALIZĂ STATICĂ (doar citire, pe iMac): GG-ETAPA2/run-s4-20261210-213909/family/dyld_shared_cache_x86_64 (+ .01–.08), imaginea /System/Library/PrivateFrameworks/WPDaemon.framework (antet 0x7ffb252d9000, __oslogstring 0x7ffb2534f620, __objc_selrefs 0x7ffb42b1c4d0) și Rapport.framework (0x7ff90ae57000). '
     'Componenta RPIdentity din WPDaemon servește NUMAI reclamele BLE Hey Siri (arbitrajul Siri între dispozitive): șirurile ei sunt „RPIdentity: injected auth tag into HeySiri advertisement”, „RPIdentity: refreshed auth tag in active HeySiri advertisement”, „HeySiri needsIdentity but no cached auth tag available”, „RPIdentity: resolved identity for HeySiri peer”, selectorii refreshHeySiriAuthTagInActiveRequests, heySiriAdvertActive:, setIdentitySelf:, getIdentitiesWithFlags:completion:. '
     'WPDaemon nu folosește deloc setTargetUserSession: / _setTargetUserIdentifier: (le are doar Rapport: selrefs 0x7ff940aa16f0, 0x7ff940a9fa78) ⇒ în bluetoothd (root) căutarea com.apple.rapport în domeniul sistem e comportamentul codului Apple, nu un efect al platformei. Hey Siri nu există pe un MacBook Pro 2012.')
upd('GG-ISS-068', lambda t: t.__setitem__(3, 'CORECȚIE 12.12 22:05: lanțul „RPIdentity → fără auth tag → dublura AirDrop” de mai jos e GREȘIT. ' + E + ' Eșecul RPIdentity e real, dar privește doar Hey Siri ⇒ NU e cauza dublurii din AirDrop. Cauza dublurii e din nou NEDOVEDITĂ. || ' + t[3]))
upd('GG-ISS-068', lambda t: t.__setitem__(4, '12.12 22:05 CORECȚIE (vezi cauza): RPIdentity din WPDaemon = Hey Siri, nu AirDrop; eșecul com.apple.rapport din bluetoothd se reclasifică drept comportament nativ fără efect pe acest Mac (fără patch); pista sandbox închisă (Sonda10). Dublura AirDrop rămâne DESCHISĂ, P0. PASUL URMĂTOR (doar citire): descoperirea AirDrop — ce noduri vede iMac-ul pentru MacBook (sharingd: nod, interfață, identitate validată sau nu; dns-sd _airdrop._tcp) și ce publică sharingd pe MacBook (pe ce interfețe, cu ce identitate), cu fereastra AirDrop deschisă pe iMac. Patch 28 GG-HAO-XPC-USERSESSION r2 rămâne (decizia proprietar 19:40, beneficiul Find My → ndoagent), nelegat de ISS-068. || ' + t[4]))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
