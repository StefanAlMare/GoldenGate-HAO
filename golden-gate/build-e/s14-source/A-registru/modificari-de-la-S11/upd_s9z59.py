# upd_s9z59.py — 13.12 05:28: S13 instalat (comanda 22) și acceptanța FAIL (comanda 23): garda r1 nu găsea grupul; diagnoza apelurilor
# (mobil prin iPhone, FaceTime); garda r2 + calificarea r3 cu măsurarea întârzierii (comanda 24); GG-ISS-076 nou (întârzierea apelurilor).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
def f034(t):
    t[1] = 'FaceTime: apelurile cu telefonul (iPhone) se conectează, dar fără sunet și imagine (participantul e respins la negocierea media); apelurile de mobil prin aplicația Telefon merg [canonic: încă fără corespondent]'
    t[3] = ('DOVEDIT (Sonda14, Sonda16 r1b, apelul real din 13.12 04:53:35 sub S13): -[VCMediaNegotiatorV2 setupStreamGroupsWithRemoteMediaBlob:] respinge tot participantul '
            '(inclusiv sunetul) când grupul cam2, oferit de iPhone doar în HEVC, rămâne fără configurații decodabile pe acest Mac; „Failed to negotiate stream groups” → callservicesd „Failed to add participant” 32016. '
            'Reparația: GG-HAO-AVC-GROUPGUARD (r1 instalată în S13 nu a găsit grupul; r2 în calificare, comanda 24). Ipotezele inițiale: ' + t[3])
    t[5] = 'GG-HAO-AVC-GROUPGUARD (CANDIDAT r2; r1 instalată în S13 la 04:37, acceptanța FAIL, necontabilizată)'
    t[4] = ('13.12 05:28 S13 INSTALAT, ACCEPTANȚA FAIL, GARDA r2: comanda 22 (04:33–04:37) GG_S13_INSTALARE=PASS (selftest, preflight, apply; garda 3ca93b44 și avconferenced 0761d373 scrise, restricted refăcut; snapshot nou 0B3BFE8B-BA2A-483B-9D04-17C16886CD20, RTOKEN REDACTED). '
            'Comanda 23 GG-S13-Dupa (04:49): pas 0 PASS (pornit din S13, toate modulele la sha-urile așteptate), camera în FaceTime PASS, cele 4 întrebări de apel FAIL; garda INSTALLED 04:43:19 în avconferenced[655], dar la 04:53:35 KEEP cam2 → „Failed to negotiate stream groups” → participant respins (ca înainte). '
            'CAUZA (defect al gărzii r1, al meu): grupul din blob se căuta comparând -[VCMediaNegotiationBlobV2StreamGroup streamGroup] (valoarea protobuf) direct cu FourCC-ul „cam2”; AVConference le convertește cu +streamGroupIDFromStreamGroup: (I20@0:8I16), folosită chiar în setupStreamGroups… (dezasamblarea Sonda16). Testul real r1 construia blobul cu aceeași codificare greșită, deci se autoconfirma. '
            'Scriptul GG-S13-Dupa s-a oprit la linia 116 („NI?: unbound variable”): bash 3.2 din macOS ia octeții UTF-8 de după „$NI” drept parte din nume; reparat sistemic: unealta GG-S12/garda-avc/tools/gg_lint_bash32.py ff8c9c61, rulată pe toate cele 16 scripturi curente (doar GG-S13-Dupa avea 4 locuri, corectate cu acolade: c2e40f4b). '
            'proprietar 05:10: apelurile „audio care mergeau” (07.12) erau, foarte probabil, prin aplicația Telefon (mobil prin iPhone), nu FaceTime ⇒ pe macOS 27 FaceTime nu a mers nici audio, nici video, conform respingerii întregului participant. proprietar 05:13 și 05:21: MacBook→telefonul soției și telefonul soției→MacBook prin FaceTime se conectează, dar fără sunet și imagine (sonerie în continuare). '
            'GARDA r2: src 512c2e68 (potrivire prin conversia Apple; fără ea REFUSED; jurnal KEEP/OMIT cu lista grupurilor), test 99e5cdc4 (sim cu valori protobuf ≠ FourCC + conversii: 14/0; simrefuz 3/0; ASan curat; aceeași simulare pică garda r1 pe S1 și S5, exact ca apelul real; real: tabelul conversiei Apple + blob real codificat de Apple; lant: configurație → grup Apple → configurație → omitere). '
            'Calificarea r3 GG-S12-GardaAVC-Calificare.command f6151e82 (comanda 24, dată 05:27; simulare PASS 15/0 + 9 cazuri negative, doar simulare): întâi măsurarea întârzierii apelurilor (GG-ISS-076), apoi testele gărzii, apoi avconferenced S13 neschimbat și compatibilitatea comenzii LC_LOAD_DYLIB. În S14 se va schimba doar garda.')
upd('GG-ISS-034', f034)
i75 = upd('GG-ISS-075', lambda t: None)
new = ('GG-ISS-076', 'Apelurile apar târziu pe MacBook (mobil prin iPhone și FaceTime); cu aplicația Telefon închisă, apelul de mobil nu a putut fi preluat la timp, iar macOS a afișat fals „preluat pe iPhone” [canonic: încă fără corespondent]',
       'proprietar 13.12 05:02–05:22: „Calculatorul trebuie să răspundă și dacă este FaceTime și dacă este mobile.” „…a fost fals că iPhone-ul a luat apelul.” „Primul lucru care trebuie făcut este ca să nu mai existe delay-ul ăsta între telefon și laptop.”',
       'ÎN MĂSURARE (comanda 24). Fapte din jurnalul MacBook-ului (S13-diag-20261213-044916/apeluri.txt): 04:54:45.49 invitația de la iPhone (apel de mobil, furnizor com.apple.mobilephone, Continuity), MacBook ales să sune (bestIsMe: 1); aplicația Telefon pornită abia atunci (TCC 04:54:46); '
       'nicio acțiune de răspuns pe MacBook; 04:55:13 iPhone-ul a anulat invitația fără motiv ⇒ callservicesd scrie din oficiu „Assuming the invitation was answered elsewhere” (sesiunea: „remote hangup reason 5”), iar apelul a continuat pe iPhone până la 04:55:23 (CallDisconnected) ⇒ nimeni nu l-a preluat. '
       'Nicio invitație FaceTime directă în 04:50–04:55 (atunci apelul soției era prin WhatsApp/mobil, a precizat proprietar 05:21). Setările FaceTime ale MacBook-ului au numărul și e-mailul bifate (proprietar 05:08). Cu aplicația Telefon deschisă, apelurile de mobil merg în ambele sensuri (proprietar 05:11, 05:12). '
       'FaceTime de la soție ajunge la MacBook, dar cu întârziere (proprietar 05:21). Ipoteze de măsurat: (1) pornirea la rece a aplicației Telefon/FaceTime pe acest Mac; (2) sosirea mesajului push/IDS. Comanda 24: proprietar marchează cu Enter momentul în care sună iPhone-ul și momentul în care apare apelul pe MacBook; jurnalul apsd/identityservicesd/callservicesd/runningboardd/Telefon/FaceTime împarte întârzierea.',
       '13.12 05:28 deschis după diagnoza apelului de la 04:54 și testele lui proprietar; nicio modificare încă (doar măsurare).',
       '—',
       'mesajele lui proprietar 13.12 05:02–05:22; GG-ETAPA2/rapoarte/S13-diag-20261213-044916/apeluri.txt; comanda 24 (GG-S12-GardaAVC-Calificare.command r3 f6151e82, pas 2)')
ind = lines[i75][:len(lines[i75]) - len(lines[i75].lstrip())]
assert not any(l.strip().startswith("('GG-ISS-076',") for l in lines)
lines.insert(i75 + 1, ind + repr(new) + ',')
s = '\n'.join(lines)
a = 'rev="r1 (13.12 04:06: GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657;'
assert s.count(a) == 1
s = s.replace(a, 'rev="r2 (13.12 05:20: GG-S12/garda-avc/src/gg_avc_groupguard.c 512c2e68, test 99e5cdc4, calificare r3 f6151e82 = comanda 24; r1 păstrată în src/r1/) ← r1 (13.12 04:06: GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657;')
a = 'stare="CANDIDAT (13.12 04:16): '
assert s.count(a) == 1
s = s.replace(a, 'stare="CANDIDAT r2 (13.12 05:28; necontabilizat): r1 (lib 3ca93b44) e INSTALATĂ în S13 (04:37, snapshot 0B3BFE8B), dar acceptanța GG-S13-Dupa a picat: în apelul real KEEP cam2, fiindcă valoarea protobuf a grupului se compara cu FourCC-ul; '
    'r2 identifică grupul prin +streamGroupIDFromStreamGroup:, simulată 14/0 + 3/0, calificarea r3 = comanda 24; S14 va înlocui doar garda (avconferenced 0761d373 rămâne). || CANDIDAT (13.12 04:16): ')
a = 'sursa="gg_avc_groupguard.c: '
assert s.count(a) == 1
s = s.replace(a, 'sursa="gg_avc_groupguard.c r2: grupul din blob se identifică exact ca în AVConference, prin +[VCMediaNegotiationBlobV2StreamGroup streamGroupIDFromStreamGroup:] (metodă de clasă, I20@0:8I16, verificată la instalare, altfel REFUSED); KEEP/OMIT scriu lista grupurilor blobului. ')
a = 'dovezi="Sonda14 (cauza: cam2 doar HEVC, „Failed to negotiate stream groups” → participant respins);'
assert s.count(a) == 1
s = s.replace(a, a + ' apelul real sub S13 (13.12 04:53:35: INSTALLED, KEEP cam2 — defectul r1); simularea r2 cu codificare protobuf realistă pică r1 identic;')
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = ' 04:30: calificarea r2 PASS 16/0 pe MacBook (garda în AVConference-ul real, jurnal vizibil, drepturi identice); S13 gata, se așteaptă GO-ul.'
assert t.count(old) == 1
t = t.replace(old, old + ' 04:37: S13 instalat (snapshot 0B3BFE8B). 04:49: acceptanța FAIL — garda r1 nu a găsit grupul cam2 (valoare protobuf comparată cu FourCC), apelurile FaceTime tot fără sunet și imagine; apelurile de mobil prin aplicația Telefon merg când aplicația e deschisă. '
    '05:27: garda r2 (conversia Apple) și comanda 24: întâi măsurarea întârzierii apelurilor pe MacBook (GG-ISS-076), apoi calificarea gărzii r2.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
