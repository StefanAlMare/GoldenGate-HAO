# upd_s9z43.py — 13.12 01:28: tranzacția S12 pregătită (comanda 15, nerulată): GG-SNAPSHOT-S12 + GG-S12-Instalare + GG-S12-Dupa, generate de mk12.py din S11 r2.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 01:28 PREGĂTIT (nerulat) tranzacția S12 = comanda 15: GG-SNAPSHOT-S12/GG-SNAPSHOT-S12.command r1 c9a61e53 (motorul S8–S11, același mecanism), '
    'GG-ETAPA2/GG-S12-Instalare.command r1 7729ef25 și GG-ETAPA2/GG-S12-Dupa.command r1 bfa5ca3c, generate de GG-S12/tranzactie/mk12.py af5f9a6b din cele S11 r2 (reproduse identic în VM din fișierele de pe iMac). '
    'S12 = snapshot nou peste S11 41290CA7 (referința; RootTo), doar calea L: libhao L9 666f6f2a -> L10 752866dd (UUID 0B960629, exporturi identice); K1n, r5i, Cryptex, Data, KC, EFI, OCLP, PSP neatinse; niciun snapshot șters (41290CA7, 84C69357 = S10 acceptat, … BE08ECE5). '
    'Precondiții fixate prin sha: raportul GG-L10-Construire 950068ff (PASS 65/0, ACFUNCS PASS), build/L10-candidat.txt 4196ee0b (arborele c29c81e2, exporturi identice), copia fixată libhao-L10-752866dd; baza exporturilor = copia L9 666f6f2a. '
    'Revenire: GG-S12-Instalare --revenire (snapshot nou cu conținutul S11); S10 rămâne prin GG-S11-Instalare --revenire. '
    'GG-S12-Dupa: criteriul tehnic ISS-068 schimbat (ipoteza bluetoothd/RPIdentity a căzut): în fereastra AirDrop, PairVerify pe iMac fără ExecuteDistributedTargetError și rapportd pe MacBook fără „threw error”/„not codable” de la pornire; '
    'acceptanța rămâne vizuală (proprietar: o singură intrare pe iMac, pe iPhone și după redeschidere) + transferurile cu SHA-256. Verificat doar prin simulare: bash -n, lint bash 3.2, comparația cu S11.'))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-SWIFT-ACFUNCS"'); j = s.index('stare="', k) + len('stare="'); e = s.index('", contabilizat=', j)
cur = s[j:e]; assert cur.startswith('CANDIDAT (13.12 01:22)')
s = s[:j] + cur + '; 13.12 01:28: tranzacția S12 pregătită (GG-S12-Instalare 7729ef25, motor c9a61e53), nerulată' + s[e:]
open(p, 'w', encoding='utf-8').write(s); print('ok data')
