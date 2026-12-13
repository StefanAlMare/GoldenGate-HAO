# upd_s9z54.py — 13.12 03:53: GG-S12-Sonda16 r1b (comanda 19) PASS, analizată: punctul exact al eșecului GG-ISS-034 și calea gărzii.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 03:53 MECANISM DOVEDIT ÎN COD (GG-S12-Sonda16 r1b 5f32fdbf = comanda 19, rulată de proprietar 03:46:09–03:46:27, rapoarte/Sonda16-20261213-034609.txt + dosar; doar citire, fără sudo; programul temporar șters de pe MacBook; S12 3DA267B4, L10 752866dd; PASS 7/0). '
    'AVConference x86_64 UUID 5A49C29B-C5DC-35FA-AA2C-F699DA0E84BC: 72 clase, 2599 metode, 12480 selectori; dezasamblate (adnotate cu selectorii): -[VCMediaNegotiatorV2 processRemoteNegotiationData:] +0xad5c, setupStreamGroupsWithRemoteMediaBlob: +0xee43 (c24@0:8@16), negotiateStreamGroupConfig:remoteInviteBlob: +0xdf16 (c32@0:8@16@24). '
    'LANȚUL: processRemoteNegotiationData: decodează blobul celuilalt aparat (+newUnserializedMediaBlob:, obiect temporar, eliberat la final) → setupNegotiatedResults… → setupStreamGroupsWithRemoteMediaBlob:, care parcurge streamGroups ale blobului; pentru fiecare grup cere configurația (getStreamGroupConfig:) și apelează negotiateStreamGroupConfig:remoteInviteBlob:. Aceasta elimină configurațiile de flux al căror codec nu se decodează local ([VCHardwareSettings supportsHEVCDecoding] = NU pe acest procesor ⇒ codecType HEVC eliminat, removeStreamConfigs:) și întoarce NU dacă nu mai rămâne nimic. '
    'La primul NU, bucla se oprește (grupurile următoare nu se mai negociază), lista grupurilor negociate se golește (removeAllObjects) și metoda întoarce NU ⇒ „Failed to negotiate stream groups” ⇒ participantul respins, inclusiv sunetul. Apple omite deja grupuri în aceeași buclă: necunoscute (0x80450010), ftxt, bdat și cam2 pentru o anumită clasă de aparat (deviceClass 6). '
    'GARDA PROIECTATĂ (generică, după verdictul negociatorului nativ, fără HEVC scris în cod): învelitoare peste setupStreamGroupsWithRemoteMediaBlob: + martor peste negotiateStreamGroupConfig:remoteInviteBlob:; dacă negocierea eșuează pentru un grup video golit de codecuri (configurații >0 → 0) și mai rămân alte grupuri, grupul respectiv se scoate din blobul temporar și negocierea nativă se reia; altfel comportament nativ neschimbat; comutator de oprire; jurnal ro.goldengate.hao/avc-groupguard. '
    'ÎNCĂRCARE: avconferenced (/usr/libexec, LaunchAgent com.apple.videoconference.camera) e semnat Apple (CodeDirectory flags 0x0, 155 drepturi, între ele com.apple.private.tcc.allow Microfon/Cameră/ScreenCapture și com.apple.developer.hardened-process); felia x86_64 are 72 B liberi după comenzile de încărcare (destul pentru un LC_LOAD_DYLIB de ≤ 64 B); precedentul rețetei nr. 12 (corespotlightd: ad hoc, 84 drepturi păstrate, funcțional); boot-args boot-policy-value-redacted boot-policy-value-redacted. RISC de verificat: accesul la microfon/cameră (TCC) al avconferenced resemnat ad hoc. Urmează: sursa gărzii, compilarea de probă, simularea, calificarea pe MacBook fără a atinge avconferenced, apoi GO.'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'Sonda16 r1 (03:41) a eșuat din vina sondei (clang fără SDK pe iMac, nimic rulat pe MacBook), r1b corectată și redată.'
assert t.count(old) == 1
t = t.replace(old, 'Sonda16 r1 (03:41) a eșuat din vina sondei (clang fără SDK pe iMac, nimic rulat pe MacBook); r1b (03:46) PASS: în AVConference, primul grup rămas fără codec decodabil oprește negocierea tuturor grupurilor și respinge participantul; garda va omite doar grupul respectiv și va relua negocierea nativă (avconferenced semnat Apple, 72 B liberi pentru încărcare; de verificat accesul la microfon și cameră după resemnare).')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
