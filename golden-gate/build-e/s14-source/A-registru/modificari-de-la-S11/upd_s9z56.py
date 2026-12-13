# upd_s9z56.py — 13.12 04:16: comanda 20 (GG-S12-GardaAVC-Calificare r1) FAIL = 2 defecte ale scriptului, garda a trecut; r2 a1e3c0b4.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 04:16 CALIFICAREA r1 (comanda 20, 04:07:48, raport GG-ETAPA2/rapoarte/GardaAVC-Calificare-20261213-040748.txt): PASS 14 / FAIL 2, AMBELE DEFECTE ALE SCRIPTULUI, nu ale gărzii. '
    'Garda pe MacBook-ul real: testul sim 13/0 și testul real 9/0 (se instalează pe VCMediaNegotiatorV2 din AVConference-ul încărcat, ambele metode trec prin gardă, originalul rămâne cel din AVConference; pe un VCMediaNegotiationBlobV2 real [micr,came,cam2,camw] → omit cam2 → [micr,came,camw]; grupul absent și grupul unic nu se omit). '
    'Candidatul avconferenced 0761d373 (determinist, codesign --verify OK, identificator păstrat, singura comandă nouă LC_LOAD_DYLIB în felia x86_64, arm64e neschimbat; semnătura flags=0x2 adhoc) și libGGAVCGuard.dylib 3ca93b44 (UUID E5BD6321) în GG-S12/garda-avc/build-20261213-040748/out (neinstalate). Precedentul TCC citit: corespotlightd rulează resemnat ad hoc cu com.apple.private.tcc.allow (kTCCServiceAddressBook). '
    'DEFECT 1: comanda la distanță rulează în zsh, unde „log” e comandă internă ⇒ jurnalul gol (aceeași capcană ca GG-ISS068-Anunt r1; Sonda14/15/17 folosesc deja /usr/bin/log). DEFECT 2: codesign pe macOS 26 scrie drepturile XML pe o singură linie ⇒ grep -c \'<key>\' = 1; dovezile arată drepturile IDENTICE octet cu octet (sha efe98e46, 86 chei de nivel 1; cifra 155 din notele anterioare era greșită). '
    'REPARAT în r2 a1e3c0b4 (/usr/bin/log --info, erorile lui log păstrate; drepturile numărate și comparate cu plistlib + cmp, plus verificarea com.apple.private.tcc.allow): simularea cu drepturile reale și cu „log” intern emulat reproduce exact FAIL-ul r1 (14/2) și dă r2 PASS 16/0 (doar simulare). '
    'SISTEMIC: verificate toate comenzile active cu jurnal la distanță (Sonda14/15/17) — folosesc /usr/bin/log; regula „pe MacBook, în comenzile prin SSH, mereu căi absolute pentru log” se aplică și tranzacției S13. Comanda 21 = reluarea calificării r2, după Core 2.'))
s = '\n'.join(lines)
for a, b in [('rev="r1 (13.12 04:06: GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657; test gg_avc_guard_test.c d35eeb16; calificare GG-S12-GardaAVC-Calificare.command fae15324)"',
              'rev="r1 (13.12 04:06: GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657; test gg_avc_guard_test.c d35eeb16; calificare GG-S12-GardaAVC-Calificare.command r2 a1e3c0b4, r1 fae15324 retrasă)"'),
             ('stare="CANDIDAT (13.12 04:06): scris și simulat (container, runtime GNU objc: 13/0, ASan curat); calificarea pe MacBook (comanda 20, fără instalare) pregătită, simulată PASS 16/0; neinstalat',
              'stare="CANDIDAT (13.12 04:16): scris și simulat (container, runtime GNU objc: 13/0, ASan curat); calificarea pe MacBook (comanda 20, 04:07): garda a trecut sim 13/0 și real 9/0 pe AVConference-ul real, candidatul avconferenced 0761d373 construit și verificat; cele 2 FAIL au fost ale scriptului (jurnal, numărarea drepturilor), reparate în r2, de reluat (comanda 21); neinstalat'),
             ('identificator și 155 drepturi păstrate', 'identificator și cele 86 de drepturi păstrate octet cu octet')]:
    assert s.count(a) == 1, a[:50]; s = s.replace(a, b)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = '04:06: garda GG-HAO-AVC-GROUPGUARD r1 scrisă și simulată (13/0), calificarea fără instalare pregătită (simulare 16/0), neinstalată.'
assert t.count(old) == 1
t = t.replace(old, old + ' 04:16: calificarea pe MacBook — garda trece sim 13/0 și real 9/0 (se instalează pe clasa reală, omite cam2 dintr-un blob real); FAIL-ul raportului a venit din script (zsh: „log” intern; drepturi XML pe o linie), r2 de reluat.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
