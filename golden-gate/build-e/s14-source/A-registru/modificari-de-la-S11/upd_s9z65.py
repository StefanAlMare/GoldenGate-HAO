# upd_s9z65.py — 13.12 20:55: comanda 32 (GG-ISS076-Sonda5 371f7a36, 20:37–20:39) PASS 6/0: procesorul merge la viteza lui (3.1 GHz sub sarcină,
# fără frână termică sau de alimentare; md5 MacBook/iMac 1.7×, normal); GG-ISS-077: analiza statică a cache-ului x86_64 (852 827 descriptori, ca la GG)
# arată că libsystem_kernel/platform/pthread sunt neutre, dar CoreWiFi/CoreWLAN (OCLP) au 4 clase ObjC subiect al conformanțelor WiFiSettingsKit.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
REP = 'GG-ETAPA2/rapoarte/ISS076-Sonda5-20261213-203709.txt (+ dosar)'
def f076(t):
    t[3] = ('COMANDA 32 (GG-ISS076-Sonda5 371f7a36, PASS 6/0, doar citire): procesorul NU e frânat. powermetrics: în repaus 2.4–2.9 GHz, sub sarcină pe un nucleu 3095 MHz în medie '
            '(maxim 3112, adică turbo-ul nominal al i7-3615QM); fără Low Power Mode, CPU_Speed_Limit=100; alimentator 85 W, baterie 95%, 1130 cicluri, 4706/6900 mAh, PermanentFailureStatus 0. '
            'md5 nativ pe 3 GB: MacBook 415 MB/s, iMac 688 MB/s, raport 1.7× (normal pentru Ivy Bridge față de Coffee Lake). Liniile SMC (temperatură) nu s-au putut citi din ieșire: temperatura rămâne „-”. '
            'Concluzia ISS-076 până acum: întârzierea = pornirea la rece a aplicației de apel (~10 s calcul nativ pe firul principal pe procesorul din 2012) + lanțul notificării '
            '(pornirea la rece a extensiei ~6–7 s, NotificationCenter ~3 s) + pauza ICF de 2 s. Pârghii: (1) GG-ISS-077 (scanarea conformanțelor Swift, sistemic); (2) aplicațiile de apel ținute calde '
            '(de investigat: la comanda 24, cu Telefon deja deschis, apelul nu a apărut). || ' + t[3])
    t[4] = '13.12 20:55 comanda 32 PASS: procesorul la viteza nominală, fără frână; cauza = pornirea la rece (cod nativ) + lanțul notificării; pârghii: GG-ISS-077, aplicații calde. || ' + t[4]
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-076', f076)
REP7 = 'analiză statică pe VM (doar citire din fișierele iMac): conf_index.py, classnames.py (copii în predarea MBP91-S14)'
def f077(t):
    t[3] = ('ANALIZĂ STATICĂ 13.12 (doar citire, fără nicio schimbare pe MacBook): indexul tuturor conformanțelor din cache-ul x86_64 build S4 (72c64d87…, 9 fișiere, 3946 imagini) '
            'dă 852 827 descriptori și 3 tipuri slabe, exact cât raportează optimizations.json al GG (parserul e validat). Imaginile încărcate de pe disc: '
            'libsystem_kernel, libsystem_platform, libsystem_pthread = fără secțiuni Swift, fără clase ObjC, fără referințe din alte imagini ⇒ neutre. '
            'CoreWiFi (OCLP): are secțiuni Swift și 129 de clase ObjC; 0 referințe externe la protocoale/tipuri/pointeri de clasă, DAR 3 clase sunt subiect prin NUME al conformanțelor din WiFiSettingsKit '
            '(CWFInterface, CWFNetworkProfile, CWFScanResult); CoreWLAN: 51 de clase, CWInterface e subiect prin nume din WiFiSettingsKit; CoreWLANKit 0, AppleGVA 1 clasă, 0 referințe; IO80211, AppleGVACore fără intrări. '
            'Consecință: un „nicio imagine înlocuită” general ar fi GREȘIT pentru acele 4 conformanțe (WiFiSettingsKit, folosit de Setări → Wi-Fi). Reparația corectă cere fie înregistrarea țintită '
            'a acelor înregistrări, fie o rezervă care reînscrie toate secțiunile când se încarcă o imagine înlocuită neverificată. De confirmat: UUID-ul cache-ului instalat pe MacBook = 72c64d87…. || ' + t[3])
    t[4] = '13.12 20:55 analiza statică: trio-ul libsystem neutru; CoreWiFi/CoreWLAN au 4 clase subiect de conformanțe ⇒ reparația are nevoie de rezervă/înregistrare țintită; nimic schimbat. || ' + t[4]
    t[6] = t[6] + '; ' + REP7
upd('GG-ISS-077', f077)
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'comanda 32 verifică frecvența procesorului și alimentarea. '
assert t.count(old) == 1
t = t.replace(old, 'comanda 32: procesorul merge la viteza nominală (3.1 GHz sub sarcină, fără frână termică sau de alimentare), deci întârzierea vine din pornirea la rece a aplicației de apel și din lanțul notificării; GG-ISS-077: analiza statică arată 4 clase din CoreWiFi/CoreWLAN (OCLP) subiect de conformanțe, deci reparația are nevoie de rezervă. ')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
