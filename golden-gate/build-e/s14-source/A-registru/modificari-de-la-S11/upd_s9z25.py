# upd_s9z25.py — 12.12 21:35: GG-S11-Sonda8 r1 86f1d875 (doar citire): ISS-068 — căutarea exactă care cade; ISS-057 — punctul kernel atribuit.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
R = 'GG-S11-Sonda8 r1 86f1d875 (21:15–21:17, rapoarte/Sonda8-20261212-211513.txt + dosar; doar citire, fără sudo; MacBook S11 41290CA7, L9 666f6f2a, bluetoothd pid 173 pornit 19:44:08; iMac 26.7.3, bluetoothd pornit 15:46:18; PASS 7 / FAIL 0)'
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('12.12 21:35 ' + R + ': MECANISM EXACT: fiecare „RPIdentity: fetch failed” al WirelessProximity coincide la milisecundă cu „launchd [system:] failed lookup: name = com.apple.rapport, requestor = bluetoothd[173], error = 3: No such process” (19:44:43.918/.965, 19:46:07.407, 19:46:07.774, 20:00:14.855; 4 din 4). com.apple.rapport există doar în sesiunea ta (gui/501, rapportd-user); componentele CB folosesc ținta sesiunii (TargetUserSession, vezi 12.12 02:50) și reușesc, WirelessProximity caută în domeniul sistem. La 19:45:21 (înainte de login) bluetoothd a căutat în user/501 com.apple.rapport, BTServer.cloudpairing, BluetoothCloudServices: toate „No such process”. '
    'Separat, doar pe MacBook: launchd refuză 37× de la pornire „denied lookup: name = com.apple.bluetooth.xpc, requestor = bluetoothd, error = 159: Sandbox restriction” (propriul serviciu al bluetoothd, cerut de clientul CoreBluetooth intern al WirelessProximity → „Failed to get controllerInfo … -71148”). iMac 26.7: 0 căutări com.apple.rapport, 0 refuzuri sandbox, RPIdentity 53 linii/0 eșecuri, dar WirelessProximity nu pornește deloc monitorizarea identității (doar CBDaemonServer) ⇒ drumul nu se poate compara 1:1. '
    'IPOTEZĂ de verificat (doar citire): profilurile sandbox ale demonilor vin din Sandbox.kext din BootKC, care e Tahoe (registrul: kexturi Tahoe în BootKC, kpi 25.6.0) ⇒ profil bluetoothd de macOS 26 pentru un bluetoothd de macOS 27. Fără patch; releul cu privilegii rămâne SUSPENDAT.'))
upd('GG-ISS-057', P('12.12 21:35 ' + R + ': PUNCTUL ATRIBUIT: kernelul pornit = 037E7B86-0AC8-3C67-AFB8-7C2C86435E9A (sursa), uuidtext-ul lui e PREZENT (983 768 B, 12.12 19:40). În 3 min: 264 ilizibile din 3 964 mesaje kernel, același traceID 0x125c700080004, pe 178 de fire; 135 au, pe același fir în ±20 ms, mesajul lizibil al kernelului „process_is_plugin_host: running binary \"X\" in keys-off mode due to entitlement/identity …” (xpcproxy 64, seputil 17, log 10, zsh 9, sshd* 28, perl 3, bash 1) ⇒ mesajul ilizibil însoțește FIECARE lansare de program (exec), ~1/s. '
    'Concluzie: mesaj de telemetrie al kernelului Apple, fără efect funcțional, fără legătură cu libhao/27/28 sau cu cache-ul Cryptex. Propunere: ISS-057 rezidual se închide ca explicat (fără patch), cu acordul proiectantului șef.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
