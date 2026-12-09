# HANDOVER — GOLDEN GATE BUILD E · R5 FAZA 1 + FAZA 2 · de la 08.12 02:25 până la 08.12 17:05 (ora României)
Claude, execuție → ChatGPT, coordonare strategică. Continuă `GG-E-Handover-ChatGPT-20261208-R4-instalat.md` (inclus în arhivă). Pentru acest document nu s-a rulat nimic pe MacBook sau pe discul E.

Arhiva: `GG-Handover-20261208-R5-faza2-ChatGPT.tar.gz` (+ `.sha256`), cu `MANIFEST-SHA256.txt` înăuntru. Conține registrul și profilul curente (08.12 16:53), planul R5, scripturile fazelor 1–3, comanda de după faza 2, predările G5/GLPIN/Vremea și raportul crash-ului Vremii de la 15:42.

## 0. STAREA REALĂ ACUM (17:05) — CITEȘTE ÎNTÂI
**R5 NU e acceptat. După faza 2, Alex raportează o REGRESIE PUTERNICĂ, încă nediagnosticată.** Alex e foarte supărat („poate prima oară”). Cuvintele lui (17:02):
- Safari → Configurări **tot crapă** (ținta fazei 2 nu e atinsă);
- **imaginea widgeturilor nu se mai vede**;
- în bara de meniu **au dispărut iconițele Bluetooth, Wi-Fi, bateria și „însemnele”**;
- are senzația că a pornit **un snapshot vechi** („am restaurat un backup din trecut”);
- cere: check-up la ce s-a stricat, să meargă din nou, plus toate celelalte reparații rămase.

Ce NU știm încă (firul R5 investighează acum):
1. Pe ce snapshot a pornit efectiv MacBook-ul: 9C25E00B (faza 2), AC9DC9AB (faza 1), 0EAC206B (R4) sau altul. Senzația lui Alex de „snapshot vechi” trebuie verificată, nu presupusă.
2. Dacă `GG-R5-Dupa-Faza2.command` (d9c663c0) a rulat și ce raport a scris. Nu avem încă raportul în proiect.
3. Dacă adaptorul G5 (rootul nou `/usr/lib/hao/libGGMetalABI.dylib`, ef4b6ba1 / UUID D7513343) se încarcă și dacă, ca root peste cache-ul development, a schimbat ceva pentru procesele de interfață (ControlCenter, widgeturi, MenuBar extras). Ipoteză de lucru, **nedovedită**: rootul G5 ocolește sau înlocuiește adaptorul din cache pentru procese pe care faza 2 nu ar fi trebuit să le afecteze. Alternativă: MacBook-ul a pornit pe alt snapshot decât cel selectat.

Plan sigur, cum a fost propus firului R5: (a) aflat ce snapshot a pornit (o întrebare scurtă lui Alex sau citire prin SSH); (b) dacă e 9C25E00B și regresia vine din rootul G5 → revenire la faza 1 cu `GG-SNAPSHOT-R5F2 --rollback --approve 560f969022` (disc la iMac) **doar cu aprobarea lui Alex**; (c) dacă a pornit alt snapshot → reselectarea corectă. Nimic distructiv fără GO-ul lui.

## 1. Cronologia 08.12 (ora României)
1. **02:26** Decizia Alex (card): „R5 acum, Metal doar dacă e ieftin”. Reparația Metal (ISS-045) iese din R5.
2. **04:33** Proba OCCPLIST-R3 terminată pe MacBook (firul Open Core Configurator; MacBook eliberat). **09:51** proba AirDrop terminată.
3. **14:46 Preflight R5 faza 1: PASS** (TOKEN 265c7163e8). Discul = R4 0EAC206B, OCLP/PSP și Cryptex neschimbate. EFI avea alt hash (b4eddef2 vs 9db61d24 la R4): **modificare a lui Alex (SafeView)**, notată ca GG-ISS-047.
4. **15:07** Prima aplicare refuzată: EFI se schimbase din nou (a8fa9036), MacBook pornit între preflight și aplicare. Nimic scris.
5. **15:10 Decizia Alex: EFI e treaba lui.** EFI a fost scos din token, din blocaje și din verificări, în ambele faze. Acum e doar informație.
6. **15:13–15:16 Faza 1 aplicată: PASS** (TOKEN fb56a63b46). Snapshot **AC9DC9AB**: K1f-ds3 710d3a9b (= K1f-bc + DSGUARD r3) și identitatea r5c 37017ef0. OCLP 157/157, Cryptex nemodificat, 23 snapshoturi păstrate.
7. **15:18** Prima pornire. IP-ul MacBook-ului s-a schimbat (DHCP) 192.0.2.138 → .142, deci SSH-ul cu IP fix a eșuat. Am creat `GG-RETEA/gg-macbook.sh` r1 (9e8f75c1), care găsește MacBook-ul după cheia SSH, fără IP fix.
8. **15:29–15:53 Dupa-R5 complet: PASS 71 / FAIL 0, dar cu un PASS FALS.** De fapt:
   - **Vremea cade** la a doua trecere prin harta mare (15:42, `Weather-…-154200.ips`, firul MapKit.MKTileOverlay.Operation, EXC_BAD_ACCESS la 0x0, prin CpuSwizzleBlt / libGGKeplerFramebuffer wRep6). Testul a ignorat răspunsul „x” și a dat PASS, defect corectat. Raportul e în `GG-R5-ACCEPTANTA/Vremea-crash-20261208-154200.md`.
   - **Safari → Configurări cade** (15:54 și 15:55), pe aceeași rută sliceIDForDevice. Era așteptat: reparația e în faza 2.
   - Camera rămâne în bară după Photo Booth (ISS-043), neschimbat.
   - **Nou: ISS-048** (icoanele noi de pe desktop se pun peste OneDrive) și **ISS-049** (pop-out-urile Xcode cu semn de interzis).
   - Alex s-a plâns, pe bună dreptate, că Dupa-R5 repeta tot R4 și i-a pierdut timpul.
9. **16:01–16:05** Alex: fără alte teste, direct la reparații, în ordinea Vremea, Safari, Configurări, camera, icoanele, Xcode. Coordonatorul a pornit fire paralele pentru Vremea, cameră, icoane și Xcode.
10. **Reguli noi ale lui Alex (16:20–16:43), ferme:**
    - timpul lui contează: fără teste sau verificări care nu acoperă un risc real și nou;
    - cât mai puține comenzi, verificare automată prin SSH;
    - pașii moșteniți fără risc se taie (de exemplu hash-ul integral Cryptex de 29,5 GB);
    - **când e dubiu dacă s-a umblat la un fișier sau disc, îl întrebi pe el primul**, înainte de verificări grele.
11. **16:12–16:40 Faza 2, prima aplicare: oprită în siguranță, nimic scris.** iMac-ul (Spotlight) ținea ocupat volumul „GoldenGate-E-R6 - Data”. Motorul a fost reparat (c4579d59): demontare Data la început, cu reîncercare 60 s, și forțat doar dacă îl țin procese de indexare. Cryptex e verificat doar după mărime și mtime, iar EFI nu mai e citit.
12. **16:50–16:52 Faza 2 aplicată: PASS** (Snap-R5F2--apply-20261208-165002). Snapshot **9C25E00B-CA21-4269-A9FC-003C63B84F50**, cu un singur fișier nou: adaptorul G5 ef4b6ba1 ca root `/usr/lib/hao/libGGMetalABI.dylib` (ruta A, peste cache-ul development). Restul e identic cu faza 1. OCLP/PSP 157 identice, Cryptex cu 18 fișiere mici identice și os.dmg/os.clone.dmg cu aceeași mărime și mtime, EFI neatins. 24 de snapshoturi.
13. **~17:00** Pornire pe MacBook, apoi **17:02 raportul de regresie al lui Alex** (§0).

## 2. Starea fizică a discului E (din rapoartele tranzacțiilor, nu dedusă)
- **Selectat pentru pornire:** 9C25E00B (faza 2). Pornirea efectivă **NECONFIRMATĂ** (§0).
- **Lanț de rollback** (toate cu discul la iMac):
  - 9C25E00B → AC9DC9AB: `GG-SNAPSHOT-R5F2 --rollback --approve 560f969022`;
  - AC9DC9AB → 0EAC206B (R4): `GG-SNAPSHOT-R5 --rollback --approve d46e021caa`. Refuză cât timp rootul G5 e pe volum, deci întâi se scoate faza 2;
  - mai departe 3E52E2F0 (R3, RTOKEN 588713a6ce), 90FEAB55, BE08ECE5.
- **Instalat față de R4:**
  - libGGKeplerFramebuffer K1f-ds3 710d3a9b (DSGUARD r3);
  - libhao_identity r5c 37017ef0 (95.136 B, 22 exporturi, admite BAC8CC00 și D7513343);
  - adaptorul G5 ef4b6ba1 / D7513343 (doar în 9C25E00B).
- **Neschimbate:** libhao d8a7b8c5, ingress c79544cf, definițiile 26B131-4 577094c7, AOT, OCLP/PSP, Cryptex. EFI e al proprietarului și nu se mai verifică.

## 3. Problemele urmărite (registrul: 50 de probleme)
| ID | Problemă | Stare la 17:05 |
|---|---|---|
| **NOU, de înregistrat** | Regresie după faza 2: widgeturi fără imagine, bara de meniu fără Bluetooth, Wi-Fi, baterie și însemne | DESCHIS, PRIORITATE MAXIMĂ, nediagnosticat (firul R5). Încă nu are număr ISS în registru. |
| ISS-024 | Safari → Configurări (sliceIDForDevice) | Faza 2 APLICATĂ, dar **Alex: tot crapă**. Nu se știe încă dacă G5 se încarcă în Safari. Ruta B (Cryptex) e pregătită ca plan de rezervă doar dacă A eșuează, cu aprobare separată. |
| ISS-033 | Vremea, harta mare | Cauza nouă e dovedită (16:45): driverul Intel scrie dala MapKit cu replaceRegion într-o textură fără mapare CPU, iar wRep6 doar trece apelul. Reparația sistemică **GG-LEGACY-METAL-CPUGUARD r1** în **K1f-ds4** (= K1f-ds3 + CPUGUARD; +3 exporturi, deci 24 + 4 + 3 = 31). Scriptul de construire și verificare `GG-VREME-R3-K1f-ds4.command` (7c40b699), fără întrebări, cu verdict automat. NECONSTRUIT pe iMac, neinstalat. |
| ISS-028 / 043 | Pictograma camerei rămâne în bară | REDESCHIS la 16:01 la cererea lui Alex. Reparația sistemică **GG-LEGACY-GL-TSD-PIN r1b**: driverele GL/CL legacy marcate RTLD_NODELETE din adaptorul G5. Domeniul e îngustat: fără drivere Metal și fără AIR. Calificarea `GG-GLPIN-R2-Calificare.command` (edbf1c53) construiește adaptorul G5+GLPIN și identitatea **r5d**, cu verdict automat. NECONSTRUIT, neinstalat. |
| ISS-045 | Pauză Metal de ~3 min la prima folosire a aplicațiilor noi | LIMITARE DOCUMENTATĂ: compilatorul Intel din PSP (libIGIL-Metal) e în afara HAO. Ruta 2 a fost exclusă de Alex. |
| ISS-046 | Spotlight cade în buclă (hybridsearchd, corespotlightd) | DESCHIS, nestudiat. Separat: Spotlight-ul iMac-ului a blocat demontarea volumului Data la faza 2. |
| ISS-047 | Hash-ul EFI diferit | EFI al proprietarului. Scos din toate verificările R5 (decizia Alex 15:10). Fără patch. |
| ISS-048 | Icoanele noi de pe desktop se pun peste OneDrive | **ÎNCHIS 16:26: defect Apple al Finder, fără patch.** Alex șterge manual ~/Desktop/.DS_Store. Ocolișul automat GG-DESKTOP-DSSTORE r1 a fost **respins** (pierde pozițiile icoanelor și e în afara HAO). |
| ISS-049 | Pop-out-urile Xcode cu semnul de interzis | ÎN STUDIU. Cauză dedusă: LaunchServices marchează programele doar-arm64, iar lansatorul din 05.12 a reparat doar iconița principală. Candidat sistemic **GG-HAO-ARM64-LS-SLICE** (felie x86_64 prin `hao-embed`), neconstruit. Proba separată a fost retrasă (regula lui Alex). Intră în R6, cu verificare automată. |
| ISS-042, 044, 039/036, 023, 034, 041 | NVIDIA pipeline intern, hub Elgato, AirDrop/sharingd, SecurityAgent, FaceTime, rezervele Installer | Fără schimbare față de handover-ul R4. Rezerva (3) a fost acoperită pentru faza 2 (Cryptex după mărime și mtime, ruta A nu-l atinge). |

**Notă cinstită despre registru:** stările per problemă (ISS-024, 033, 043, 047–049) și profilul (`snapshot_pornire` = 9C25E00B) sunt la zi la 16:53. Rezumatul §1 din registru („19 patch-uri active”, G5 „candidat”) **a rămas în urmă** față de faza 1 și faza 2, deci trebuie regenerat. Regresia de la 17:02 **nu e încă înregistrată**: o înregistrează firul R5 odată cu diagnosticul. Ca număr de lucru: 19 patch-uri GG active la R4, plus DSGUARD r3, identitatea r5c și adaptorul G5 instalate în R5. Toate rămân **neacceptate fizic**.

## 4. Lecții, cinstit
- Dupa-R5 a dat un PASS fals la Vremea și nu a verificat Safari, ținta R5. Testele de după aplicare trebuie să verifice **doar ce s-a schimbat**, plus controale critice, și să citească corect răspunsul lui Alex.
- Faza 2 a fost declarată „doar un fișier nou”, dar Dupa-Faza2 nu avea un control automat pentru bara de meniu și widgeturi. Regresia a fost descoperită de Alex, nu de noi.
- S-au pierdut ore pe pași moșteniți (hash Cryptex de 29,5 GB, EFI în token) și pe un IP fix. Toate trei sunt reparate.

## 5. Reguli permanente (neschimbate + noi)
- EFI e sub controlul proprietarului: nicio verificare sau blocare legată de EFI. Adaptările Build E se fac doar în HAO.
- Apple, PSP și OCLP nu se ating fără aprobarea lui Alex și fără lista exactă de kexturi și patch-uri.
- Fără snapshot cât timp există erori urmărite deschise. Reparații sistemice, nu punctuale.
- Fiecare intervenție se trece în ambele registre. Iconița Ethernet/Wi-Fi e comportament Apple, fără patch.
- Comenzile pentru Alex se dau una câte una, numerotate. Fără teste inutile, cât mai puține comenzi, verificare automată.
- Când e dubiu dacă s-a umblat la un fișier sau disc, îl întrebi pe Alex primul.

## 6. Pașii următori, în ordine
1. **Diagnosticul regresiei de după faza 2** (firul R5): snapshotul pornit, raportul Dupa-Faza2, prezența și încărcarea rootului G5, ce procese de interfață (ControlCenter, widgeturi, extra-urile barei) au căzut sau au alt adaptor. O singură întrebare scurtă lui Alex, dacă e nevoie.
2. **Decizia lui Alex:** reparație sigură peste 9C25E00B **sau** rollback la AC9DC9AB (`--rollback --approve 560f969022`, disc la iMac). Recomandarea va veni cu dovezi.
3. **Safari:** dacă G5 nu se încarcă în Safari, ruta A a eșuat, iar ruta B (Cryptex, rollback os.dmg f6812d1a) se propune separat, cu aprobare.
4. **Faza 3** (după ce regresia e închisă): o singură aplicare cu K1f-ds4 (Vremea), adaptorul G5+GLPIN și identitatea r5d (camera), doar ce iese PASS automat din `GG-R5-Dupa-Faza2.command` (rulează K1f-ds4 și GLPIN-R2 pe MacBook). Scriptul e pregătit: `GG-SNAPSHOT-R5F3/GG-R5F3-Aplica.command`.
5. **R6:** Xcode GG-HAO-ARM64-LS-SLICE (ISS-049), apoi studiul Spotlight (ISS-046), ISS-042 și hub-ul Elgato.
6. **Regenerarea registrului** (§1 rezumat + problema nouă a regresiei) și includerea lui în următorul handover.
