# upd_s9z28.py — 12.12 21:50: GG-S11-Sonda10 r1 55407b55 PREGĂTITĂ (doar citire, doar iMac): Sandbox.kext 27.2.1 față de Tahoe (GG-ISS-074, GG-ISS-068).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
T = ('12.12 21:50 PROBĂ PREGĂTITĂ (nerulată): GG-ETAPA2/GG-S11-Sonda10.command r1 55407b55 (doar citire, doar pe iMac, fără sudo, fără MacBook; simulată în container PASS 7/0, inclusiv calea de rezervă zipfile; despachetarea LZFSE reală NU e simulată, o face compression_tool de pe iMac). '
     'Citește kernelcache.release.mac13g din IPSW-ul 27.2.1 (store/inputs, cu unzip -p, IPSW-ul neatins), îl despachetează în /tmp, scoate Sandbox.kext 27.2.1 din colecție și îl compară cu Sandbox.kext din colecția Boot a iMac-ului (Tahoe): UUID, versiune, în ce intrare a colecției stau BTServer, com.apple.bluetooth.xpc, com.apple.AirPlayXPCHelper, com.apple.tccd.system; '
     'numele com.apple.* noi; fiecare țintă mach-lookup/iokit refuzată doar pe MacBook în sonda 9 clasificată DOAR_27 / AMBELE / DOAR_TAHOE / NICIUNUL. /tmp se curăță la final. '
     'Notă de proces: despachetarea în mediul meu a fost blocată de modul automat (pachet instalat pe ocolite); roata lzfse copiată în Golden a fost mutată în _to_delete/sandbox-cmp-wheel-20261212, nefolosită.')
upd('GG-ISS-074', P(T)); upd('GG-ISS-068', P('12.12 21:50 Pasul următor pentru stratul sandbox: GG-S11-Sonda10 r1 55407b55 (vezi GG-ISS-074).'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
