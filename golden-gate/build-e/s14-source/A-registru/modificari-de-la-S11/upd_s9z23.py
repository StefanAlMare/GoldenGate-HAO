# upd_s9z23.py — 12.12 20:30: GG-S11-Restart r2 aee38bec: ISS-071 confirmat după restart, ISS-066 închis (observație), ISS-057 parțial, ISS-063 fără legătură cu 28, AirDrop după conținut PASS.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
R = 'GG-S11-Restart r2 aee38bec (20:22–20:26, rapoarte/S11-Restart-20261212-202215.txt + dosar; doar citire; a doua pornire S11 41290CA7 19:41:40, libhao L9 666f6f2a; PASS 19 / FAIL 1 / NOT_VERIFIED 0)'
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-071', P('12.12 20:30 ÎNCHIS — CONFIRMAT DUPĂ RESTART: ' + R + ': log stream viu 12 s (rc 142 = oprit de ceas, 1807 mesaje reale), 0 rapoarte de cădere log de la pornire. Reparația MAINSTACK-KEEP r1 (27) se conservă; S11 în ansamblu NU e acceptat (GG-ISS-068 deschis).'))
upd('GG-ISS-066', P('12.12 20:30 ÎNCHIS ca observație fără defect actual (urmărit; se redeschide la o panică nouă): ' + R + ' pas 4: 0 panici noi de la S5 (11.12 01:49) până acum, prin mai multe porniri. CORECTURĂ: pe disc sunt 3 panici IOHIDFamily cu aceeași semnătură (page fault, trap la …640): 08.12 03:42, 08.12 16:56 și 11.12 00:26 (cea consemnată), toate înainte de S5; plus 2 fără IOHIDFamily (05.12 initproc, 08.12 pmap_recycle_page). Fără patch (mandatul GG-MBP91-S11-CONTINUATION-R1). Lista: S11-Restart-20261212-202215/panici.txt.'))
upd('GG-ISS-057', P('12.12 20:30 ' + R + ' pas 3: cache-ul montat 72C64D87 (S4); fișierul de șiruri instalat = cel generat de GG-S4-Construire (sha 5543606e…, 187 221 282 B, root:wheel 0644); mesajele adaptorului GG din cache decodate: 452 de la pornire, 0 ilizibile; semnătura inițială „compose failure [shared UUID]”: 0. '
    'FAIL-ul probei: 551 din 269 970 de mesaje în 10 minute (0,2%) au ALTĂ semnătură: „compose failure [missing precomposed log]”. Rămâne DESCHIS până la atribuirea lor (ce procese/imagini; comparație cu iMac-ul nativ), doar citire, fără patch preventiv.'))
upd('GG-ISS-063', P('12.12 20:30 ' + R + ' pas 5: logd_reporter 0 căderi de la a doua pornire S11; 1 în S11 (17:30:48, prima pornire). Corelarea cu runtime-ul: raportul are libhao FC8BC121 (L9); cadre objc_retain ← hao_native_call ← native_call ← native_step ← hao_eh_guard ← hao_native_fused ← cod oaspete ← run_loop (puntea HAO nativ ↔ oaspete, ca la 10.12 pe K1g); 0 linii GG-HAO-XPC-USERSESSION în logd_reporter (28 r2 nu a atins procesul); 27 privește doar stiva firului principal, căderea e pe firul de activitate XPC. Concluzie provizorie: nu ține de 27/28; urmărit, fără patch.'))
upd('GG-ISS-068', P('12.12 20:30 ' + R + ': pas 1 (măsurare) bluetoothd după restart: login 19:46:05, „RPIdentity: fetch failed” 4 (3 după login), „cannot update auth tag” 4, 0 redirecționări (nativ) → DESCHIS. XPC-USERSESSION în tot sistemul: 6 linii (FindMyDeviceSharedConfigurationXPCService → com.apple.ndoagent 4; mediaremoted → com.apple.tccd 1 și → com.apple.CompanionLink 1). '
    'Pas 1b AirDrop, instrumentul corectat (după conținut și digest, orice nume): iMac → MacBook PASS (SHA-256 e2e16412…, 3 145 728 B), MacBook → iMac PASS (3f4206c9…). Transferurile sunt păstrate.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
