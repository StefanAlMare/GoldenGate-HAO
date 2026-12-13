# upd_s9z61.py — 13.12 19:45: comanda 28 (GG-S14-Dupa, 19:07–19:22) FAIL doar pe GG-ISS-076; garda r2 acceptată în apeluri reale
# (GG-ISS-034: FaceTime video în ambele sensuri, cu imagine și sunet); cache-urile citite de procesele cu sandbox (0 refuzuri), dar pornirea
# Telefon/FaceTime mai lentă decât în S13 ⇒ comanda 29 (GG-ISS076-Sonda2 28f3ee92): cu cache față de fără cache și costul încărcării.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
REP = 'GG-ETAPA2/rapoarte/Dupa-S14-20261213-190743.txt (+ S14-diag-20261213-190743/)'
def f034(t):
    t[3] = ('REZOLVAT FUNCȚIONAL ÎN S14 (comanda 28, 13.12 19:16–19:21): cu garda r2 83589c26, FaceTime video telefonul soției → MacBook și MacBook → telefon se conectează, cu imagine și sunet în ambele sensuri; '
            'apelul de mobil prin MacBook merge, cu sunet. Jurnalul gărzii: INSTALLED r2 1× în avconferenced, REFUSED 0, OMIT 4, RESULT OK 4 (cele 2 „Failed to negotiate stream groups” din probe sunt urmate de reluarea fără grupul golit). '
            'proprietar 19:23: „cu toate că nu are HEVC, calitatea imaginii e remarcabilă” — de păstrat neschimbat. || ' + t[3])
    t[4] = '13.12 19:22 comanda 28: GG-ISS-034 trece în apeluri reale (proprietar: da / da / da); verdictul S14-Dupa e FAIL doar din cauza GG-ISS-076. || ' + t[4]
    t[5] = 'GG-HAO-AVC-GROUPGUARD r2 83589c26 (ACTIV în S14, acceptat în apeluri reale 13.12 19:16–19:21)'
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-034', f034)
def f076(t):
    t[3] = ('S14 NU A REZOLVAT; MAI LENT (comanda 28, 19:16 și 19:18): FaceTime pe ecran +15.0 s (înainte +10.7 s), mobil +30.2 s (înainte +15.0 s). Fapte din jurnal: '
            '(1) mobil: invitația 19:18:41.76; 2.0 s „Timed out waiting for ICFCallProviderShouldAllowIncomingGroupCall()” (filtrul de apeluri); Telefon lansat 19:18:43.8 (CHECKEDIN 45.1); firul principal construiește fereastra (contacte, avatare, sonerii, lista recente) și prezintă apelul abia la 19:19:00.05 (NotificationServiceManagerProtocol: Presenting); '
            'FaceTimeNotificationService → ViewBridge → Extension → NotificationCenter prezintă bannerul la 19:19:08.57, butoanele active la 19:19:11.54 („remote session requested key view”), proprietar 19:19:12. '
            '(2) față de S13 (comanda 24, fără cache în aplicațiile cu sandbox): Telefon lansare → NotificationService 16.6 s (S13: 7.1 s); NotificationService → NotificationCenter 8.5 s (S13: 2.6 s); FaceTime lansare → NotificationService 8.9 s (S13: 5.6 s). '
            '(3) în aceeași pornire, a doua lansare FaceTime a ajuns la fereastră în 5 s, prima în 17 s ⇒ costul e la prima citire. '
            'IPOTEZĂ (în verificare, comanda 29): încărcarea cache-urilor AOT costă mai mult decât câștigă la pornire, fiindcă hao_aot_load citește și verifică tot fișierul (hao_aot_file_hash pe întreg, validarea tuturor blocurilor și legăturilor, index qsort) la fiecare pornire de proces, pentru fiecare imagine; acum o plătesc și aplicațiile și extensiile cu sandbox. '
            'Observațiile lui proprietar explicate de jurnal: „celelalte device-uri s-au oprit din sunat” = alegerea Apple a unui singur dispozitiv care sună (SFCoordinatedAlertRequest bestIsMe: 1 pentru MacBook, 19:18:43.83), comportament nativ; „pop-up-ul rapid” = bannerul prezentat înainte ca vederea extensiei să fie gata (ipoteză). || ' + t[3])
    t[4] = ('13.12 19:45 comanda 28 GG_S14_DUPA=FAIL (PASS 44 / FAIL 2: doar cele 2 măsurători GG-ISS-076); comanda 29 GG-ISS076-Sonda2 r1 28f3ee92 (simulare PASS + 2 cazuri negative, doar simulare): 10 lansări Telefon/FaceTime prin open --env, '
            'A cu cache / N cu HAO_NO_AOT=1 (A N A N), V cu HAO_DIAG_TIME=1 + HAO_VERBOSE=1 (durata fazei „aot” pe imagine, CPU, octeți citiți), HAO_AOT_USE=1 (starea cache-ului pe imagine); nimic persistent. || ' + t[4])
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-076', f076)
def f073(t):
    t[3] = ('ACCESUL REZOLVAT ÎN S14 (comanda 28): de la pornirea S14 (18:59) 0 refuzuri sandbox pe /private/var/db/hao și 0 pe /usr/lib/hao; FaceTime și Telefon nu mai sunt refuzate; usr/lib/hao/aot = exact cele 958 cache-uri din manifest (sha256 fiecare). '
            'Efectul asupra vitezei e în verificare (GG-ISS-076, comanda 29): pornirea aplicațiilor cu sandbox a devenit mai lentă. || ' + t[3])
    t[4] = '13.12 19:45 comanda 28: acces confirmat, efect de viteză negativ la pornire (în verificare). || ' + t[4]
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-073', f073)
s = '\n'.join(lines)
a = 'stare="CANDIDAT r2 ÎN S14 (13.12 seara; necontabilizat până la acceptanța GG-S14-Dupa): '
assert s.count(a) == 1
s = s.replace(a, 'stare="ACTIV în S14 60BE1E0E (ACCEPTAT ÎN APELURI REALE 13.12 19:16–19:21, comanda 28: FaceTime video în ambele sensuri cu imagine și sunet, INSTALLED r2 1, REFUSED 0, OMIT 4, RESULT OK 4). || CANDIDAT r2 ÎN S14 (13.12 seara; necontabilizat până la acceptanța GG-S14-Dupa): ')
i = s.index('rec(id="GG-HAO-AVC-GROUPGUARD"'); j = s.index('rec(id=', i + 10)
blk = s[i:j]
assert blk.count('contabilizat=False') <= 1
if 'contabilizat=False' in blk: blk2 = blk.replace('contabilizat=False', 'contabilizat=True')
else:
    assert 'contabilizat=True' not in blk
    blk2 = blk.replace(' stare="ACTIV în S14', ' contabilizat=True, stare="ACTIV în S14', 1)
s = s[:i] + blk2 + s[j:]
a = 'stare="CANDIDAT ÎN S14 (13.12 seara; necontabilizat: cache-urile nu se contabilizează ca patch-uri). Acceptanța: GG-S14-Dupa (comanda 28)"'
assert s.count(a) == 1
s = s.replace(a, 'stare="INSTALAT în S14 60BE1E0E (necontabilizat: cache-uri). Comanda 28: acces confirmat (0 refuzuri sandbox), set = manifestul; DAR pornirea Telefon/FaceTime mai lentă decât în S13 (16.6 s față de 7.1 s până la notificare) ⇒ efect în verificare (comanda 29, GG-ISS076-Sonda2)"')
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'S14 pune cele 958 de cache-uri și în /usr/lib/hao/aot (citit de toate procesele cu sandbox) și garda r2 83589c26 (compat 1.0.0; comanda 26 PASS 21/0). '
assert t.count(old) == 1
i = t.index(old) + len(old); k = t.index('GG-ISS-075:', i)
t = t[:k] + ('19:22 (comanda 28): FaceTime video merge în ambele sensuri, cu imagine și sunet (garda r2 acceptată); cache-urile se citesc (0 refuzuri), dar apelul apare și mai târziu '
             '(FaceTime 15 s, mobil 30 s): pornirea Telefon până la notificare 16.6 s față de 7.1 s în S13; comanda 29 măsoară costul încărcării cache-urilor. ') + t[k:]
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
