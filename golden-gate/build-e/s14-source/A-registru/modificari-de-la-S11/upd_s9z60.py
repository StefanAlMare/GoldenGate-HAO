# upd_s9z60.py — 13.12 (seara): GG-ISS-076 cauză dovedită (comenzile 24, 25) și legată de GG-ISS-073; decizia R5 schimbată: cache-urile AOT
# în /usr/lib/hao/aot (sistemic, fără excepții sandbox); garda r2 compat 1.0.0 (83589c26); comanda 26 PASS 21/0; tranzacția S14 (comanda 27);
# regula de întreținere „aot = exact manifestul generației, fără resturi”; GG-S14-Dupa (comanda 28) pregătită.
import ast, sys
R27 = open(sys.argv[1], encoding='utf-8').read().strip() if len(sys.argv) > 1 else 'comanda 27 (GG-S14-Instalare) dată 18:40; rezultatul se înregistrează la sosire.'
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
MAN = 'GG-S14/aot/GG-S14-AOT-manifest-20261213-182053.txt (sha256 791127ab…; 958 fișiere, 3862394407 B; generația libhao 0b960629…; doar hash-uri, fără binare Apple)'
def f076(t):
    t[3] = ('CAUZĂ DOVEDITĂ (comenzile 24 și 25), REPARAȚIA ÎN S14. Apelul ajunge la MacBook la timp (invitația înainte ca proprietar să vadă soneria iPhone-ului: mobil −2.1 s); se pierd 11–15 s în porniri la rece în serie: '
            'aplicația FaceTime sau Telefon (5.6–7.1 s în interiorul aplicației), apoi ajutoarele de notificare, apoi NotificationCenter. FaceTime și Telefon au sandbox și sunt REFUZATE la citirea /private/var/db/hao/*.aot (GG-ISS-073), deci rulează fără cache AOT (totul prin JIT la fiecare pornire). '
            'Comanda 24 (GardaAVC-Calificare r3, 05:32–05:37, pas 2): FaceTime pe ecran +10.7 s; mobil cu Telefon închisă +15.0 s (răspuns cu sunet); cu Telefon deschisă apelul nu a apărut pe ecran. '
            'Comanda 25 (GG-ISS076-Sonda1, 17:59–18:00, PASS 7/0, doar citire): în fereastra probelor FaceTime: REFUZAT, Phone: REFUZAT; FaceTimeNotificationService/ViewBridgeService/Extension, NotificationCenter, usernoted: fără refuz; 10 porniri de procese în cele 3 probe; '
            'FaceTime, Phone, FaceTimeNotificationExtension, NotificationCenter cu sandbox, usernoted fără. Reparația sistemică: cache-urile HAO în /usr/lib/hao/aot (vezi GG-ISS-073, GG-HAO-AOT-SISTEM). '
            'Limite spuse lui proprietar: ajutoarele de notificare (3–7 s) rulează nativ și nu câștigă; câștigul nu e măsurat dinainte, îl măsoară GG-S14-Dupa (comanda 28) cu aceleași probe la rece. || ' + t[3])
    t[4] = ('13.12 seara: cauza dovedită (comenzile 24, 25), reparația = modulul O din S14 (cache-urile în /usr/lib/hao/aot); ' + R27 +
            ' Acceptanța: GG-S14-Dupa.command r1 feed1f14 (comanda 28; simulare PASS 46/0 + 8 cazuri negative corecte, doar simulare): FaceTime și mobil la rece față de +10.7 s / +15.0 s. || ' + t[4])
    t[5] = 'GG-HAO-AOT-SISTEM (S14 modulul O; necontabilizat: cache-uri)'
    t[6] = t[6] + '; GG-ETAPA2/rapoarte/GardaAVC-Calificare-20261213-053207.txt; GG-ETAPA2/rapoarte/ISS076-Sonda1-20261213-175952.txt (+ dosar analiza.txt); ' + MAN
upd('GG-ISS-076', f076)
def f073(t):
    t[3] = ('REPARAȚIE ÎN S14 (decizie 13.12, proprietar 18:05: „Da, toate cele 958 (3,7 GB)”): cache-urile AOT curente se pun pe volumul de sistem în /usr/lib/hao/aot, locul pe care HAO îl caută deja ÎNAINTEA /private/var/db/hao '
            '(HAO_AOT_SYS_RO_DIR, aot_policy.c; deschiderea hao_aot_open_trusted cere fișierul și toți strămoșii root, fără scriere pentru grup/alții, fără ACL de scriere, fără legături simbolice, fișier obișnuit). '
            'Nicio modificare de cod HAO, nicio excepție sandbox, nicio extindere de privilegii: profilul system.sb dă deja citire pe (subpath "/usr/lib") (liniile 39 și 55). Dovada (comanda 26, GG-S14-Pregatire, 18:20–18:24, PASS 21/0): '
            '0 refuzuri pe /usr/lib/hao în 3 h, deși cele 9 unități de interfață din /usr/lib/hao/if se deschid la fel (open + mmap) de procese cu sandbox; martorul: 4 refuzuri pe /private/var/db/hao (MailCacheDelete, MusicCacheExtension, TVCacheExtension, contactsdonationagent). '
            'SISTEMIC: ajută toate procesele cu sandbox (FaceTime, Telefon, Mail, Music, TV, Contacts, widgeturi, extensii), nu doar apelurile. || ' + t[3])
    t[4] = ('13.12 seara: decizia R5 schimbată (cache-urile erau excluse din volumul de sistem): S14 modulul O scrie în usr/lib/hao/aot exact setul manifestului ' + MAN + ', root:wheel 644, fără xattr/ACL/flags; '
            'REGULA DE ÎNTREȚINERE: fiecare tranzacție libhao readuce usr/lib/hao/aot exact la manifestul generației curente și șterge orice altceva, fără resturi; după o actualizare libhao cache-urile noi se refac în Data și ajung în sistem abia la tranzacția următoare. '
            'Copia din Data (/private/var/db/hao, 3.7 GB) rămâne cât timp S13 e punctul de revenire; se șterge doar cu GO-ul lui proprietar, după acceptarea S14. ' + R27 + ' || ' + t[4])
    t[5] = 'GG-HAO-AOT-SISTEM (S14 modulul O; necontabilizat: cache-uri)'
    t[6] = t[6] + '; GG-ETAPA2/rapoarte/S14-Pregatire-20261213-182053.txt (6da8a4af…); ' + MAN
upd('GG-ISS-073', f073)
def f034(t):
    t[5] = 'GG-HAO-AVC-GROUPGUARD (r2 83589c26 compat 1.0.0, în S14; necontabilizat până la acceptanță)'
    t[4] = ('13.12 seara GARDA r2: comanda 24 (05:32–05:37) a picat DOAR pe compatibilitate: biblioteca b79f20ac era construită cu compat 0.0.0, iar LC_LOAD_DYLIB din avconferenced 0761d373 cere 1.0.0 (dyld ar fi refuzat încărcarea); '
            'testele gărzii au trecut (sim 14/0, simrefuz 3/0, real 12/0, lant 3/0). Reparat: reconstruită cu -compatibility_version 1.0.0 → 83589c2603617a0f… UUID 00A9B8D4-A5E2-304A-A3A0-99AA68280700; '
            'comanda 26 (GG-S14-Pregatire) PASS 21/0 (sim 14/0, simrefuz 3/0, real 12/0, lant 3/0, compat 1.0.0 = LC_LOAD_DYLIB). ' + R27 + ' || ' + t[4])
upd('GG-ISS-034', f034)
s = '\n'.join(lines)
a = 'rec(id="GG-HAO-AVC-GROUPGUARD", rev="r2 (13.12 05:20:'
assert s.count(a) == 1
s = s.replace(a, 'rec(id="GG-HAO-AVC-GROUPGUARD", rev="r2 build 83589c26 (13.12 18:20: aceeași sursă 512c2e68, construită cu compat 1.0.0, UUID 00A9B8D4; build-ul b79f20ac compat 0.0.0 respins de calificarea r3) ← r2 (13.12 05:20:')
a = 'stare="CANDIDAT r2 (13.12 05:28; necontabilizat): '
assert s.count(a) == 1
s = s.replace(a, 'stare="CANDIDAT r2 ÎN S14 (13.12 seara; necontabilizat până la acceptanța GG-S14-Dupa): lib 83589c26 compat 1.0.0, comanda 26 PASS 21/0; tranzacția S14 o pune în locul r1 3ca93b44 (avconferenced 0761d373 rămâne). || CANDIDAT r2 (13.12 05:28; necontabilizat): ')
NEW = '''rec(id="GG-HAO-AOT-SISTEM", rev="r1 (13.12 18:30: GG-S14/tranzactie/mk14.py r2 → GG-SNAPSHOT-S14.command 9b6afb96, GG-S14-Instalare.command 41f34e4a; pregătirea GG-S14-Pregatire.command ba551de0 = comanda 26)", strat="NUCLEU HAO (amplasare cache, fără cod nou)", modul="core (independent de hardware)",
    stare="CANDIDAT ÎN S14 (13.12 seara; necontabilizat: cache-urile nu se contabilizează ca patch-uri). Acceptanța: GG-S14-Dupa (comanda 28)", contabilizat=False,
    titlu="Cache-urile AOT HAO ale generației curente se pun și pe volumul de sistem, în /usr/lib/hao/aot (locul căutat de HAO înaintea /private/var/db/hao), ca procesele cu sandbox să le poată citi (GG-ISS-073, GG-ISS-076)",
    fisiere=[("usr/lib/hao/aot/<hash>.aot × 958 (cache-uri generate de HAO pe acest MacBook; root:wheel 644, fără xattr/ACL/flags)", "exact setul din manifestul 791127ab (sha256 fiecare fișier verificat la scriere, înainte de bless și pe snapshotul nou)", "usr/lib/hao/aot gol (root:wheel 755) în S13")],
    sursa="cod HAO neschimbat: HAO_AOT_SYS_RO_DIR și hao_aot_open_trusted (aot_policy.c, e0422273+L10); tranzacția S14 modulul O: citire din Data montat doar-citire, verificare per fișier, copie pe iMac verificată sha256, Data demontat, scriere temp+mv, ștergerea a tot ce nu e în manifest (aot_put), verificare (aot_check), revenire exactă (aot_restore)",
    dependente=["libhao L10 752866dd, LC_UUID 0B960629 (generația cache-urilor = auto-aot.done)", "profilul sandbox system.sb: (subpath \\"/usr/lib\\") citire", "manifestul GG-S14-AOT-manifest-791127ab.txt (doar hash-uri)"],
    dovezi="comanda 26 PASS 21/0 (0 refuzuri pe /usr/lib/hao în 3 h; martor 4 refuzuri pe Data; toate cache-urile refuzate — FaceTime 7b7f6542…, Telefon 1b109d20…, Mail, Music, TV, Contacts — sunt în manifest); simularea completă a tranzacției (preflight, apply, verify, rollback, verify; Data schimbat după preflight → nimic scris; chown eșuat la mijloc → compensare fără resturi; bless eșuat → referința restaurată; doar simulare pe Linux)",
    aplicabilitate="SISTEMIC: orice proces cu sandbox care rulează cod arm64 prin HAO (aplicații, extensii, widgeturi), nu doar FaceTime și Telefon",
    rollback="GG-S14-Instalare.command --revenire (snapshotul de referință S13 0B3BFE8B, usr/lib/hao/aot gol); copia din Data rămâne până la acceptarea S14", inlocuieste="—",
    note="Regula de întreținere: fiecare tranzacție libhao resincronizează usr/lib/hao/aot exact la manifestul generației curente, fără resturi. Copia din Data se șterge doar cu GO-ul lui proprietar, după acceptarea S14. Ajutoarele de notificare rulează nativ și nu câștigă din cache."),'''
a = 'rec(id="GG-HAO-USERSERVICE-RELAY",'
assert s.count(a) == 1 and 'id="GG-HAO-AOT-SISTEM"' not in s
s = s.replace(a, NEW + '\n' + a)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = ' 05:27: garda r2 (conversia Apple) și comanda 24: întâi măsurarea întârzierii apelurilor pe MacBook (GG-ISS-076), apoi calificarea gărzii r2.'
assert t.count(old) == 1
t = t.replace(old, old + ' Seara: întârzierea apelurilor (11–15 s) vine din pornirea la rece a FaceTime/Telefon fără cache AOT (sandboxul le refuză /private/var/db/hao, GG-ISS-073); '
    'S14 pune cele 958 de cache-uri și în /usr/lib/hao/aot (citit de toate procesele cu sandbox) și garda r2 83589c26 (compat 1.0.0; comanda 26 PASS 21/0). ' + R27)
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
