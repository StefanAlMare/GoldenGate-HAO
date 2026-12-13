# upd_s9z29.py — 12.12 21:55: rezultatele GG-S11-Sonda10 r1 55407b55 (21:46:54–21:46:57, doar iMac, doar citire).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
R = 'GG-S11-Sonda10 r1 55407b55 (21:46:54–21:46:57, rapoarte/Sonda10-20261212-214654.txt + dosar; doar citire, doar iMac; PASS 7 / FAIL 0)'
upd('GG-ISS-074', P('12.12 21:55 ' + R + ': Sandbox.kext 27.2.1 (kernelcache mac13g, 342 intrări, arm64e) UUID 3DB87BED-1032-30FA-906F-828B8AD70CA8, 26 074 396 B ≠ Tahoe CF9B601B-A22E-3140-A98B-B0F3CB4BA6C7 (colecția Boot a iMac-ului, 204 intrări), 13 362 666 B = cel încărcat pe MacBook. '
    'Profilurile încorporate NU sunt text simplu în niciunul: BTServer, com.apple.bluetooth.xpc, com.apple.AirPlayXPCHelper, com.apple.tccd.system nu apar nicăieri în cele două colecții; numele com.apple.* găsite (27: 535, Tahoe: 519; doar 27: 21, doar Tahoe: 5) sunt nume de entitlement-uri din codul kextului. Din 124 de ținte refuzate doar pe MacBook: 13 în ambele, 1 doar în 27 (IOAudioEngineUserClient, nerelevant), 110 în niciunul ⇒ comparația pe șiruri NU poate spune ce permite 27. '
    'CONCLUZIE: stratul sandbox e Tahoe (fapt), dar un Sandbox.kext 27 x86_64 nu există (cel din 27 e doar arm64e) și efectul măsurat e mic (în regim stabil MacBook-ul nu are mai multe refuzuri decât iMac-ul) ⇒ fără reparație acum; DOCUMENTAT, se redeschide doar la un simptom funcțional legat de un refuz anume. Nu se reface colecția kernelului pentru asta (GG-ISS-072).'))
upd('GG-ISS-068', P('12.12 21:55 ' + R + ': PISTA SANDBOX NU SUSȚINE REPARAȚIA: nu se poate arăta că profilul 27 i-ar permite lui bluetoothd com.apple.bluetooth.xpc (profilurile nu sunt text simplu), iar eșecul com.apple.rapport e eroare de domeniu (3), apărut și la 19:44:43 și 19:46:07 fără refuz sandbox în apropiere (refuzul bluetooth.xpc precede doar eșecul de la 20:00:14, cu ~1 s) ⇒ NU se schimbă stratul sandbox / colecția kernelului pentru ISS-068. '
    'PASUL URMĂTOR (doar citire, pe iMac, fără MacBook): analiza statică a WPDaemon și Rapport x86_64 din cache-ul dyld Golden (GG-ETAPA2/run-s4-20261210-213909/family, map: WPDaemon linia 10565, Rapport 1935): condiția în care clientul RPIdentity din WirelessProximity pune sesiunea-țintă a utilizatorului (cum fac CBDaemonServer/CBUserController). Dacă depinde de ceva ce platforma poate furniza legitim ⇒ reparație sistemică fără privilegii noi; dacă cere patch în codul Apple sau o punte privilegiată ⇒ propunere către proiectantul șef: limitare acceptată (dublura e cosmetică, transferul AirDrop merge în ambele sensuri).'))
upd('GG-ISS-073', P('12.12 21:55 Independent de versiunea sandbox-ului (GG-ISS-074): profilurile de aplicație nu dau citire în /private/var/db nici pe macOS 26, nici pe 27 ⇒ problema e locul cache-ului AOT ales de HAO; reparația rămâne în HAO (mandat P2, după acceptarea S11), fără excepții sandbox.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
