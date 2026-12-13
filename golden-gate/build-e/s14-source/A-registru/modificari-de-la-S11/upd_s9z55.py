# upd_s9z55.py — 13.12 04:06: GG-HAO-AVC-GROUPGUARD r1 (GG-ISS-034) scris, simulat; comanda de calificare pregătită; întrebarea lui proprietar 03:57 (cam2 în H264).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 04:06 GARDA CANDIDATĂ GG-HAO-AVC-GROUPGUARD r1 (vezi registrul patch-urilor): GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657 → /usr/lib/hao/libGGAVCGuard.dylib, testul gg_avc_guard_test.c d35eeb16; simulare în container cu runtime-ul GNU Objective-C: 13/0, curată sub ASan/UBSan (doar simulare). '
    'Comanda de calificare GG-S12-GardaAVC-Calificare r1 fae15324 (GG-ETAPA2/ și GG-S12/garda-avc/; nu instalează, fără sudo; testele sim/real pe MacBook din /tmp/gg-avcq, șterse; precedentul TCC doar citit; candidatul avconferenced construit pe iMac): simulare PASS 16/0, inclusiv add_load_dylib real pe antetul avconferenced reconstruit din Sonda16 (LC_LOAD_DYLIB de 64 B, rămân 8 B). '
    'Sonda TCC cu binar ad hoc purtând com.apple.private.tcc.allow RENUNȚATĂ înainte de rulare (ar fi extins privilegii, contra mandatului S11-CONTINUATION); înlocuită cu citirea precedentului (daemonii deja resemnați ad hoc). '
    'proprietar 03:57: „Nu poți să convingi cam-doiul să accepte H264…?” Răspuns: cam2 îl codează iPhone-ul și îl oferă doar HEVC (nu are variantă H264); imaginea H264 vine pe came/camw, pe care garda le păstrează; rezervă: a declara decodarea HEVC software (VideoToolbox) ca să fie acceptat și cam2, cu cost mare de procesor. Comanda 20 se dă când proprietar termină Core 2.'))
s = '\n'.join(lines)
anchor = 'rec(id="GG-HAO-USERSERVICE-RELAY"'
assert s.count(anchor) == 1
new = '''rec(id="GG-HAO-AVC-GROUPGUARD", rev="r1 (13.12 04:06: GG-S12/garda-avc/src/gg_avc_groupguard.c c7654657; test gg_avc_guard_test.c d35eeb16; calificare GG-S12-GardaAVC-Calificare.command fae15324)", strat="MODUL SISTEM (în afara libhao; încărcat în daemonul nativ x86_64 avconferenced, rețeta Build E nr. 12)", modul="avconference (negocierea media FaceTime / GFT din AVConference; independent de hardware: verdictul de decodare e al negociatorului Apple)",
    stare="CANDIDAT (13.12 04:06): scris și simulat (container, runtime GNU objc: 13/0, ASan curat); calificarea pe MacBook (comanda 20, fără instalare) pregătită, simulată PASS 16/0; neinstalat; se instalează doar cu GO-ul lui proprietar, printr-o tranzacție GG-SNAPSHOT cu revenire; se contabilizează doar după acceptanța fizică (apel inițiat audio și video care se conectează)", contabilizat=False,
    titlu="Grupul de fluxuri pe care negociatorul AVConference îl declară nedecodabil local se omite, în loc să respingă tot participantul (GG-ISS-034: cam2 doar HEVC pe un Mac fără decodare HEVC hardware)",
    fisiere=[("libGGAVCGuard.dylib (x86_64, ad hoc) + avconferenced cu LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib în felia x86_64 (resemnat ad hoc, identificator și 155 drepturi păstrate)", "/usr/lib/hao/libGGAVCGuard.dylib (nou); /usr/libexec/avconferenced (înlocuit)", "avconferenced original Apple 3c6e0c08 (din snapshotul S12 3DA267B4)")],
    sursa="gg_avc_groupguard.c: la încărcarea AVConference verifică exact tipurile dovedite (-[VCMediaNegotiatorV2 setupStreamGroupsWithRemoteMediaBlob:] c24@0:8@16, negotiateStreamGroupConfig:remoteInviteBlob: c32@0:8@16@24 și accesorii streamGroups/setStreamGroups:/streamGroup/groupID/mediaType/streamConfigs), altfel REFUSED; învelitoare peste setupStreamGroups… + martor pe fir peste negotiateStreamGroupConfig… (numărul configurațiilor înainte/după); dacă metoda nativă întoarce NU din cauza unui grup 'vide' golit de configurații (>0 → 0) și blobul temporar mai are alte grupuri, grupul se scoate (mutableCopy + setStreamGroups:) și negocierea nativă se reia (lista negociată e deja golită de calea nativă de eșec); altfel rezultatul nativ neschimbat; comutator GG_AVC_GUARD_DISABLE / com.apple.conference GGAVCGroupGuardOff; jurnal ro.goldengate.hao/avc-groupguard",
    dependente=["AVConference x86_64 UUID 5A49C29B (cache-ul S12)", "boot-args boot-policy-value-redacted boot-policy-value-redacted (precedentul corespotlightd/symptomsd)", "add_load_dylib.py a068fc13 (GG-SPOTLIGHT-R1)"],
    dovezi="Sonda14 (cauza: cam2 doar HEVC, „Failed to negotiate stream groups” → participant respins); Sonda16 r1b (metadate + dezasamblarea celor 3 metode; avconferenced semnat Apple, 72 B liberi); simulare 13/0 + 16/0 (doar simulare)",
    aplicabilitate="SISTEMIC pe calea de cod: toate negocierile AVConference din avconferenced (FaceTime audio/video, GFT, SharePlay), orice grup video și orice codec pe care Mac-ul nu-l poate decoda; nu atinge apelurile care negociază deja",
    rollback="comutatorul (fără repornire); tranzacția de instalare cu revenire (snapshot nou cu avconferenced original și fără bibliotecă)", inlocuieste="—",
    note="Risc de verificat la acceptanță: accesul la microfon și cameră al avconferenced resemnat ad hoc (com.apple.private.tcc.allow); calificarea citește doar precedentul. Rezervă discutată cu proprietar 03:57: declararea decodării HEVC software ca să fie acceptat și cam2 (cost de procesor)."),
'''
s = s.replace(anchor, new + anchor, 1)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'garda va omite doar grupul respectiv și va relua negocierea nativă (avconferenced semnat Apple, 72 B liberi pentru încărcare; de verificat accesul la microfon și cameră după resemnare).'
assert t.count(old) == 1
t = t.replace(old, old + ' 04:06: garda GG-HAO-AVC-GROUPGUARD r1 scrisă și simulată (13/0), calificarea fără instalare pregătită (simulare 16/0), neinstalată.')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
