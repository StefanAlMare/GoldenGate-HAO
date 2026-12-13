# upd_s9z46.py — 13.12 02:46: testul FaceTime audio al lui proprietar (02:38) și GG-S12-Sonda14 r1 pregătită (comanda 17, nerulată).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-034', P('13.12 02:46 PREGĂTIT (nerulat) GG-ETAPA2/GG-S12-Sonda14.command r1 4ab530c0 = comanda 17 (sursa în GG-S12/diferential/; doar citire, fără sudo): '
    '(1) inventarul sistemic al joburilor launchd FaceTime/Continuity/audio/cameră din gui/UID și system (stare, pid, rulări, ultima ieșire/semnal) și, pentru fiecare binar, felia x86_64: HAO dacă încarcă /usr/lib/hao/* (sau, marcat *, stub mic lângă arm64e mare), altfel NATIV; '
    '(2) 4 apeluri ghidate în ferestre marcate, oricare se poate sări: A primit cu FaceTime închis (sună MacBook-ul? iMac-ul?), B primit AUDIO cu FaceTime deschis (buton de răspuns? fereastra care se închide singură? sunet?), C AUDIO inițiat (conectat? sunet în ambele sensuri? fereastra de video rămasă?), D VIDEO inițiat (conectat? sunet? imagine?); '
    '(3) jurnalul fiecărei ferestre: FaceTime, callservicesd, avconferenced, identityservicesd, IDSRemoteURLConnectionAgent, imagent, apsd, usernoted, NotificationCenter, coreaudiod, VDC/AppleCamera/UVCAssistant, rapportd, CommCenter, ScreenTimeAgent, ReportCrash, runningboardd/launchd (terminări, lansări), kernel (Sandbox deny, memorystatus); iMac martor nativ la A; '
    '(4) procesele pornite/oprite în ferestre și rapoartele .ips noi. Verificat doar prin simulare în container (pty cu răspunsuri, ssh/launchctl/ps/log falși, Mach-O sintetice: stub HAO, stub doar după mărime, nativ x86_64, doar arm64e; .ips sintetic): bash -n, lint bash 3.2 curat. '
    '|| 13.12 02:38 TEST AUDIO proprietar: apelul FaceTime AUDIO inițiat de pe MacBook sună, dar fereastra rămâne cu interfața de video (nu se închide; doar butoanele închidere, FaceTime, video; niciun buton de pornire); când persoana răspunde, apare în dreapta ca și cum ar fi sunat chiar el (dacă se aude nu a spus); '
    'la apelul AUDIO primit din afară apar contactele, dar se deschide o iconiță/fereastră care se închide imediat. Comportamentul ferestrei de apel e defect și pe audio, deci nu se reduce la limitarea HEVC (care privea doar video).'))
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
