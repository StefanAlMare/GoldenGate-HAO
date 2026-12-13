# upd_s9z64.py — 13.12 20:45: comanda 31 (GG-ISS076-Sonda4 5e6bc705, 20:17–20:19) PASS 5/0: timpul pornirii e în cod nativ macOS
# (fonturi, layout, SwiftUI), 0 eșantioane în HAO; un fir AttributeGraph al Telefon stă 12/12 eșantioane în swift_conformsToProtocol
# ⇒ GG-ISS-077 nou (scanare liniară a conformanțelor Swift, sistemic); comanda 32 (GG-ISS076-Sonda5 371f7a36): frecvența și alimentarea.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
REP = 'GG-ETAPA2/rapoarte/ISS076-Sonda4-20261213-201737.txt (+ dosar)'
def f076(t):
    t[3] = ('COMANDA 31 (GG-ISS076-Sonda4 5e6bc705, PASS 5/0, încărcare 1.5 / 1.9 / 2.5): sample pornit la 0.7 s după lansare, 12 s. LIMITĂ: sample-ul a reușit doar ~1 eșantion pe secundă '
            '(proces cu 1353 de imagini, lista lor se schimbă în timpul pornirii): 12 eșantioane pe fir la Telefon, 27 la FaceTime; concluziile sunt calitative. '
            'Fapte: 0 eșantioane în HAO (libhao) și 0 în cod oaspete tradus, la ambele aplicații. Firul principal al Telefon: 12/12 eșantioane de calcul, toate în aceeași tranzacție CoreAnimation '
            '(layout → SwiftUI → DetailsScrollView/HeaderBodyLayout din CommunicationDetails → UICollectionView creează și dimensionează celule); frunzele: CoreText/libFontParser 5/12 '
            '(potrivirea descriptorilor de font, contururi de glife, tabele de font), decodare CALayer 2/12, SwiftUI/AttributeGraph, UIKit; zero așteptare după alte procese. '
            'Telefon, celelalte fire: un fir AttributeGraph (TypeDescriptorCache::drain_queue, coada utility) 12/12 eșantioane în swift_conformsToProtocol, în bucla de scanare '
            '(ConformanceCandidate::getMatchingType, equalContexts) ⇒ GG-ISS-077. FaceTime, firul principal: inițializarea aplicației (NSApplication init, FBSWorkspace, CoreUI, CFPreferences, '
            'LaunchServices), cu așteptări IPC scurte (cfprefsd, SkyLight, launchservicesd). CPU Telefon: 15.3 s la 11 s (~1.4 nuclee, cu sample-ul atașat). '
            'Concluzia: întârzierea e calcul nativ obișnuit pe firul principal, nu HAO; rămâne de aflat dacă procesorul e frânat. Comanda 32 (GG-ISS076-Sonda5 371f7a36, doar citire, ~2 min): '
            'powermetrics cpu_power+smc (frecvență, temperatură, Plimit, prochot) în repaus și sub sarcină pe un nucleu, md5 nativ pe 3 GB pe MacBook și pe iMac (calibrare), pmset (Low Power Mode, limite termice), '
            'bateria (ioreg, system_profiler). Simulare Linux: PASS 6/0; caz frânat ⇒ „PROCESOR FRÂNAT” corect. || ' + t[3])
    t[4] = '13.12 20:45 comanda 31 PASS: timpul e în cod nativ (fonturi, layout, SwiftUI), nu în HAO; GG-ISS-077 deschis; comanda 32 dată. || ' + t[4]
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-076', f076)
assert not any(l.strip().startswith("('GG-ISS-077',") for l in lines)
i76 = [i for i, l in enumerate(lines) if l.strip().startswith("('GG-ISS-076',")][0]
new = ('GG-ISS-077',
       'Runtime-ul Swift caută conformanțele prin scanare liniară a tuturor bibliotecilor încărcate: tabela precalculată din cache-ul partajat e ocolită pentru că unele biblioteci din cache sunt înlocuite pe disc [canonic: încă fără corespondent]',
       'Comanda 31 (13.12 20:17): în aplicația Telefon, firul AttributeGraph TypeDescriptorCache a stat 12/12 eșantioane (12 s) în swift_conformsToProtocol, în bucla de scanare a candidaților. '
       'Efect sistemic: orice proces Swift/SwiftUI (Telefon, FaceTime, NotificationCenter, extensiile de notificare, Setări etc.) plătește o scanare completă la fiecare căutare nouă (tip, protocol).',
       'DOVEDIT (mecanismul) / CANTITATIV NEMĂSURAT. Sursa runtime-ului Swift (ProtocolConformance.cpp, addImageProtocolConformanceBlockCallbackUnsafe): dacă dyld_shared_cache_some_image_overridden() '
       'e adevărat, secțiunile __swift5_proto ale tuturor imaginilor din cache se înscriu pentru scanare liniară în loc să fie lăsate tabelei precalculate a lui dyld. Pe MacBook: some_image_overridden=DA '
       '(registrul, garda S2 din 09.12: /usr/lib/system/libsystem_kernel, libsystem_platform, libsystem_pthread pe disc, încărcate de pe disc); în Telefon se încarcă de pe disc și CoreWiFi și AppleGVA '
       '(imagini din cache, înlocuite de rădăcinile OCLP: Wi-Fi vechi, video Ivy Bridge/Kepler); antetul sample-ului spune „Roots Present”. Cache-ul x86_64 are tabela Swift (build S4 din 10.12: '
       'swiftOptsOffset 0xac000, 0x68 octeți; 3946 imagini, printre ele CoreWiFi, CoreWLAN, IO80211, CoreWLANKit, AppleGVA, AppleGVACore și cele 3 din /usr/lib/system). Telefon încarcă 1353 de imagini. '
       'Reparația sistemică candidată, în HAO (în studiu, nimic schimbat): runtime-ul să folosească tabela precalculată și când imaginile înlocuite nu pot schimba rezultatul. Condiția de corectitudine, '
       'de verificat static pe cache și pe fișierele de pe disc: imaginile înlocuite nu definesc tipuri, protocoale sau conformanțe Swift, iar nicio conformanță din cache nu are drept subiect o clasă ObjC '
       'definită într-o imagine înlocuită (altfel dyld nu o găsește după adresa clasei de pe disc). OCLP și macOS rămân originale.',
       'DESCHIS 13.12 20:45: descoperit de comanda 31; reparația în studiu; prioritatea după rezultatul comenzii 32 (frecvența procesorului).',
       '—',
       REP + '; swiftlang/swift stdlib/public/runtime/ProtocolConformance.cpp (ConformanceState, addImageProtocolConformanceBlockCallbackUnsafe); registrul GG-ISS-068/S2-garda 09.12 (some_image_overridden=DA); '
       'GG-ETAPA2/run-s4-20261210-213909/family/dyld_shared_cache_x86_64 (antet, lista imaginilor)')
lines.insert(i76 + 1, '    ' + repr(new) + ',')
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'comanda 31 eșantionează exact pornirea. '
assert t.count(old) == 1
t = t.replace(old, 'comanda 31: pornirea e calcul nativ macOS pe firul principal (fonturi, layout, SwiftUI), 0 în HAO; în plus, runtime-ul Swift scanează liniar conformanțele (GG-ISS-077, din cauza bibliotecilor înlocuite pe disc); comanda 32 verifică frecvența procesorului și alimentarea. ')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
