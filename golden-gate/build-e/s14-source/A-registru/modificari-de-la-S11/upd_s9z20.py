# upd_s9z20.py — 12.12 19:15: GG-Audit-28 r1 NECLAR (eroare de probă), r2 dat; GG-S11-Restart r2 pregătit (ISS-063, AirDrop după conținut).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
E68 = ('12.12 19:15 GG-Audit-28 r1 6fa5e9f8 (19:03–19:09, rapoarte/Audit-28-20261212-190300.txt + analiza.txt, doar citire): PASS 3 / FAIL 0, GG_AUDIT28=NECLAR din EROARE DE PROBĂ '
       '(a luat drept pornire S10 linia kernelului pornirii curente, 16:50:51, cu 1 s înaintea S11 → fereastra S10 goală). Date valide: patch 28 r2 acționează într-UN SINGUR proces de la pornire: '
       'FindMyDeviceSharedConfigurationXPCService[423] → com.apple.ndoagent (LaunchAgent), 15 redirecționări spre sesiunea 501 (prima 16:56:55, după login 16:55:44); cele 7 căutări eșuate („No such process”) ale procesului sunt toate la 16:54:55, înainte de login. '
       'Beneficiul posibil (Find My → ndoagent) se decide cu GG-Audit-28 r2 731e8f7d (S10 = ultima pornire cu ≥5 min înaintea S11; cronologia eșecurilor față de prima redirecționare). Dacă există beneficiu, 28 r2 nu se scoate fără acordul lui proprietar. || ')
upd('GG-ISS-068', lambda t: t.__setitem__(4, E68 + t[4]))
E63 = ('12.12 19:15 GG-S11-Restart r2 aee38bec (generat de GG-S11/tranzactie/mk_restart_r2.py din r1 b7d9143d; verificat doar sintactic, iar parserul .ips testat pe raportul real 17:30:48: EXC_BAD_ACCESS/SIGSEGV, libhao FC8BC121 = L9, cadre objc_retain ← hao_native_call ← native_call ← native_step ← hao_eh_guard ← hao_native_fused ← cod oaspete ← run_loop) '
       'copiază rapoartele logd_reporter de la pornire și din S11 și le corelează cu runtime-ul (UUID libhao, cadre, liniile XPC-USERSESSION ale logd_reporter: 28 r2 interpune xpc_connection_*, iar căderea e într-un handler de activitate XPC). Fără patch preventiv (mandatul GG-MBP91-S11-CONTINUATION-R1). || ')
upd('GG-ISS-063', lambda t: t.__setitem__(4, E63 + t[4]))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
