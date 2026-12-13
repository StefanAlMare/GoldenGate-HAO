# upd_s9z26.py — 12.12 21:40: GG-S11-Sonda9 r1 030be9e8 PREGĂTITĂ (doar citire): verificarea sistemică a ipotezei sandbox Tahoe pentru ISS-068.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('12.12 21:40 PROBĂ PREGĂTITĂ (nerulată): GG-ETAPA2/GG-S11-Sonda9.command r1 030be9e8 (doar citire, fără sudo, pe MacBook și iMac; simulată în container PASS 9/0). '
    'Verifică SISTEMIC ipoteza sandbox Tahoe (pentru toți demonii, nu doar bluetoothd): K versiunea kernelului, kexturile încărcate față de Info.plist de pe disc (Sandbox, AMFI, Quarantine și numărul total cu altă versiune), colecțiile de kernel (doar ls), sysctl security.mac; '
    'S recensământul refuzurilor (kernel „Sandbox: … deny”, launchd denied/failed lookup) pe proces și țintă, pornire+15 min și ultimele 30 min, ce apare doar pe MacBook; B bluetoothd: chei sandbox din entitlement, plist-ul launchd, profilurile .sb, mesajele controllerInfo/-71148; '
    'R cine publică com.apple.rapport în plist-urile launchd. Fără patch; releul cu privilegii rămâne SUSPENDAT. Corecție la rezumatul din chat: serviciul negăsit e com.apple.rapport, nu com.apple.tccd (tccd cade doar la pornire, pe ambele Mac-uri).'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
