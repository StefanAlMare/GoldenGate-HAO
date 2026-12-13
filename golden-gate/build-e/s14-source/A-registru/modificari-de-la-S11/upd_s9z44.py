# upd_s9z44.py — 13.12 02:27: S12 instalat (GG-S12-Instalare r2 01:33–01:37 PASS, snapshot 3DA267B4) și acceptat fizic (GG-S12-Dupa 01:44–02:22: 81/0/0).
# GG-ISS-068 REZOLVAT; GG-HAO-SWIFT-ACFUNCS r1 ACTIV (contabilizat); S12 = referința acceptată (proprietar 02:25, card). Plus: defectul meu din GG-S12-Instalare r1 (01:31, nimic scris) și r2.
import ast, json
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
I = ('GG-S12-Instalare r2 0a4c8bdb (01:33:26–01:37:49, rapoarte/Instalare-S12-20261213-013326.txt dcd49f8e; motorul GG-SNAPSHOT-S12 c9a61e53: SELFTEST, PREFLIGHT, APLICARE PASS; '
     'snapshot nou 3DA267B4-0905-4FF0-8D53-01AF23D44D0F peste S11 41290CA7, doar calea L: libhao 666f6f2a -> 752866dd; RTOKEN REDACTED; nimic șters)')
D = ('GG-S12-Dupa r1 bfa5ca3c (01:44:44–02:22:56, rapoarte/Dupa-S12-20261213-014444.txt 2949d62d, S12-diag-20261213-014444/; snapshot 3DA267B4, libhao L10 752866dd, K1n a9e66d03, r5i 68cacc08): '
     'PASS 81 / FAIL 0 / NOT_VERIFIED 0, GG_S12_DUPA=PASS')
upd('GG-ISS-068', lambda t: (t.__setitem__(3, 'REZOLVAT 13.12 02:22 (S12 3DA267B4, libhao L10 752866dd, GG-HAO-SWIFT-ACFUNCS r1): cauza = golul __swift5_acfuncs din HAO (țintele actorilor Swift distributed din cod oaspete '
    'nu erau găsite de runtime-ul nativ ⇒ PairVerify Rapport eșua cu ExecuteDistributedTargetError ⇒ MacBook-ul nelegat de contul proprietarului ⇒ a doua intrare AirDrop). Acceptat fizic de proprietar: o singură intrare pe iMac, pe iPhone și după redeschidere. '
    'Istoric: lanțul RPIdentity/bluetoothd (12.12) a fost greșit, corectat 12.12 21:52 și 13.12 00:28. || ' + t[3]),
    t.__setitem__(5, 'GG-HAO-SWIFT-ACFUNCS r1 (ACTIV în S12 3DA267B4, libhao L10 752866dd). GG-HAO-XPC-USERSESSION r2 rămâne instalat pentru Găsire (decizia lui proprietar 12.12 19:40), nu pentru GG-ISS-068; releul RETRAS, neinstalat. || ' + t[5])))
upd('GG-ISS-068', P('13.12 02:25 REZOLVAT. %s. %s. GG-ISS-068: AirDrop pe iMac după pornire o singură dată, pe iPhone o singură dată, după redeschiderea ferestrei tot o dată (proprietar, 02:08–02:09); '
    'în fereastra AirDrop 02:08:11–02:09:57 iMac-ul a făcut PairVerify reușit de 2 ori, 0 ExecuteDistributedTargetError, 0 alte erori; pe MacBook rapportd a executat 9 apeluri distribuite de la pornire (01:38:53), 0 „threw error”, 0 „not codable”; '
    'AirDrop iMac → MacBook și MacBook → iMac: fișiere de 3 MB cu SHA-256 identic (d81f3ef7…, 495b5021…). Anunțul NearbyInfo: 401d/410d/411d/4c1d/4d1d (fără tiparul 4d1d/461d al dublurii din 12.12). '
    'DEFECT AL MEU, fără efect: GG-S12-Instalare r1 7729ef25 (01:31:40) s-a oprit la precondiții, înainte de parolă și de disc, pentru că cerea în raportul L10 linia GG_L10_CONSTRUIRE=PASS, scrisă doar pe ecran (după tee); '
    'r2 0a4c8bdb verifică VERDICT PASS + ACF PASS + linia de sfârșit din raportul fixat 950068ff (verificat pe fișierele iMac înainte de predare). Lecție sistemică: scripturile L*-Construire viitoare scriu linia finală și în raport.' % (I, D)))
upd('GG-ISS-069', P('13.12 02:25 Regresie verificată pe S12 (%s): pas 2b, cu K1n-ul instalat, toate 10 probe PASS (Intel HD 4000 și GT 650M: w32, w16, r16, MPS Bilinear, MPS Lanczos, 256/256); AIR-I16 armat în 43 procese, 6 legalizate, 0 refuzate.' % D))
upd('GG-ISS-070', P('13.12 02:25 Verificat pe S12 (%s): garda de meniuri armată în 29 procese și în Finder; defectul a apărut o dată și garda l-a închis (0 în pasul 2), 0 sesiuni rămase agățate, 0 „Failed to trigger”; dovezile în S12-diag-20261213-014444/garda-meniuri.txt.' % D))
upd('GG-ISS-071', P('13.12 02:25 Rămâne închis pe S12 (%s): log stream viu 12 s (2420 linii, rc=142), 0 rapoarte de cădere log de la pornire.' % D))
upd('GG-ISS-053', P('13.12 02:25 %s, pas 3 (informativ): findmylocateagent oprit de kernel o dată în fereastra de după AOT (27,7 MB; AOT gata 02:05:12, 958 cache-uri), 13 de la pornire (12 înainte de sfârșitul AOT, fără cache); '
    'modelmanagerd 0. RĂMÂNE DESCHIS (mandatul P2: memoria HAO, sistemic, fără jetsam); mai bine decât pe S11 (8 după AOT), dar nedovedit că e efectul lui L10.' % D))
upd('GG-ISS-056', P('13.12 02:25 Rămâne reparat pe S12 (%s): AirDrop în ambele sensuri, SHA-256 identic.' % D))
upd('GG-ISS-034', P('13.12 02:25 DE REVERIFICAT după GG-ISS-068: împerecherea Rapport (PairVerify) a MacBook-ului cu dispozitivele proprietarului merge acum (S12); FaceTime/Continuity cu iPhone poate depinde de ea. Nimic presupus; de testat cu proprietar.'))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-SWIFT-ACFUNCS"')
j = s.index('stare="', k) + len('stare="'); e = s.index('", contabilizat=False', j)
s = s[:j] + ('ACTIV (13.12 02:22): instalat în S12 3DA267B4 (GG-S12-Instalare r2 01:33–01:37 PASS; libhao L10 752866dd) și acceptat fizic (GG-S12-Dupa 81/0/0: o singură intrare AirDrop pe iMac, iPhone și după redeschidere; PairVerify 2 reușite, 0 ExecuteDistributedTargetError; '
             'rapportd 9 apeluri distribuite, 0 erori; transferuri SHA-256 identice; nicio regresie) || ' + s[j:e]) + '", contabilizat=True' + s[e + len('", contabilizat=False'):]
a = 'fisiere=[("src/swift.c d87a09ca","libhao L10 (de construit)","libhao L9 666f6f2a (S11)")]'
assert s.count(a) == 1
s = s.replace(a, 'fisiere=[("src/swift.c d87a09ca","/usr/lib/hao/libhao.dylib = libhao L10 752866dd (UUID 0B960629; S12 3DA267B4)","libhao L9 666f6f2a (S11 41290CA7)")]')
a2 = 'rollback="snapshotul S11 41290CA7 (libhao L9) / S10 84C69357 (L6)"'
if s.count(a2) == 1:
    s = s.replace(a2, 'rollback="GG-S12-Instalare --revenire (RTOKEN REDACTED: snapshot nou cu conținutul S11 41290CA7, libhao L9); apoi GG-S11-Instalare --revenire (S10 84C69357, L6)"')
else: print('rollback ACFUNCS: forma veche negăsită, neschimbat')
a3 = 'SNAP = "84C69357-6EE3-4BC4-9DD6-770570F78DB8"   # S10'
assert s.count(a3) == 1
s = s.replace(a3, 'SNAP = "3DA267B4-0905-4FF0-8D53-01AF23D44D0F"   # S12 13.12 01:37 (S11 + libhao L10 752866dd = L9 + GG-HAO-SWIFT-ACFUNCS r1; GG-ISS-068 rezolvat), acceptat fizic GG-S12-Dupa 02:22 (81/0/0) și ACCEPTAT ca referință nouă de proprietar 02:25 (card de decizie). ÎNAINTE: 41290CA7-AA27-416A-A77B-EAB55C3806CB   # S11 12.12 16:47 (libhao L9 666f6f2a), GG-S11-Dupa 74/5/0 (FAIL = GG-ISS-068), neacceptat. ÎNAINTE: 84C69357-6EE3-4BC4-9DD6-770570F78DB8   # S10')
open(p, 'w', encoding='utf-8').write(s); print('ok data')

q = 'profile.py'; t = open(q, encoding='utf-8').read()
anchor = '   "snapshot_pornire": '
i = t.index(anchor); j = t.index('\n', i)
val = json.loads(t[i:j][len(anchor):].rstrip(','))
val = ('3DA267B4-0905-4FF0-8D53-01AF23D44D0F (S12, 13.12 01:37: S11 + libhao L10 752866dd = L9 + GG-HAO-SWIFT-ACFUNCS r1; K1n a9e66d03, r5i 68cacc08, Cryptex S4 72C64D87, Data neatinse; '
       'GG-S12-Dupa 02:22: 81/0/0, GG-ISS-068 rezolvat; ACCEPTAT ca referință nouă, în locul S10, de proprietar 13.12 02:25 (card de decizie); revenire GG-S12-Instalare --revenire, RTOKEN REDACTED). '
       'ÎNAINTE: 41290CA7-AA27-416A-A77B-EAB55C3806CB (S11, 12.12 16:47: S10 + libhao L9 666f6f2a; GG-S11-Dupa 74/5/0, cele 5 FAIL = GG-ISS-068; neacceptat; revenire la S10: GG-S11-Instalare --revenire, RTOKEN REDACTED). ÎNAINTE: ' + val)
t = t[:i] + anchor + json.dumps(val, ensure_ascii=False) + ',' + t[j:]
anchor = '   "airdrop_descoperire": '
i = t.index(anchor); j = t.index('\n', i)
val = json.loads(t[i:j][len(anchor):].rstrip(','))
val = val + (' || 13.12 02:22 (GG-S12-Dupa, S12 3DA267B4, libhao L10): AirDrop în modul „Toată lumea” arată MacBook-ul o singură dată pe iMac și pe iPhone (ca Mac-urile native ale proprietarului); '
       'PairVerify Rapport reușește (iMac: 2 reușite, 0 ExecuteDistributedTargetError); transferuri în ambele sensuri cu SHA-256 identic. Reparația e în HAO (mecanism independent de hardware); niciun fișier Apple, EFI, OCLP sau PSP atins.')
t = t[:i] + anchor + json.dumps(val, ensure_ascii=False) + ',' + t[j:]
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
