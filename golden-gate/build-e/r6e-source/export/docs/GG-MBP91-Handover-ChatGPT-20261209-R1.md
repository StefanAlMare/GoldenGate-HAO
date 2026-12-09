# HANDOVER MBP91 · GOLDEN GATE BUILD E · de la 08.12 17:05 până la 09.12 16:52 (ora României)

Claude (execuție) → ChatGPT (coordonare strategică). Etichetă: **MBP91** (MacBookPro9,1). **Core 2 continuă separat și NU e acoperit aici.**
Continuă `GG-E-Handover-ChatGPT-20261208-R5-faza2.md` (08.12 17:05), inclus în `golden-gate-mbp91/docs/anterior/`.
Pentru acest document nu s-a rulat nimic pe MacBook. Toate orele sunt ora României (UTC+2).

Pachetul de lângă acest fișier:
- `golden-gate-mbp91/` = depozit pregătit pentru GitHub (surse, patch-uri, scripturi, unelte, teste, rapoarte-cheie, registrul și profilul), cu README în fiecare folder. **Nu a fost publicat nicăieri.**
- `GG-HANDOVER-MBP91-R1-github.zip` = același depozit, arhivat (+ `.sha256`).
- `registru-curent/` = registrul și profilul exact cum sunt în proiect, octet cu octet (în depozit sunt aceleași fișiere, cu adresele LAN mascate).

---

## 0. STAREA REALĂ ACUM (09.12 16:52) — CITEȘTE ÎNTÂI

**Alex a oprit tot lucrul pe MacBook Pro la 16:52** („Vreau să se oprească în momentul de față munca pentru MacBook Pro. Vreau să-mi faci un handover complet […] fiindcă vreau să vedem ce spune și ChatGPT.”). De atunci nu s-a mai rulat nicio probă și nu s-a construit nimic.

1. **MacBook-ul e stabil pe 46C43500 + Cryptex R6E.** Față de handover-ul precedent (regresia fazei 2 R5, nediagnosticată), au fost reparate și ACCEPTATE FIZIC de Alex: Safari → Configurări (ISS-024), iconițele și widgeturile din bară (ISS-050), harta mare a Vremii cu straturi (ISS-033), Spotlight (ISS-046), fundalul și camera după regresia R6C (ISS-051), iconițele pop-out din Xcode (ISS-049, plus stratul root).
2. **Etapa 2 (camera, ISS-028/043) e CALIFICATĂ, dar NECONSTRUITĂ.** Calificarea r2 a trecut la 13:24 (garda GL r4). Cryptex-ul etapei 2 nu s-a construit: `GG-S2-Construire.command` (6a519948) e gata și nerulat, iar `GG-S2-Instalare` nu e scris. Construirea a așteptat decizia lui Alex de a termina întâi USDZ.
3. **USDZ (ISS-032) e tot deschis.** Au fost 7 probe (r1–r7) și 7 reparații libhao noi (patch-urile 08–14), toate doar în probe, **nimic instalat**. Fiecare probă a găsit și a reparat o cauză reală, dar Preview încă moare. Ultima probă (r7, 16:46–16:51) cade în codul oaspete `libusd_ms` (semnal 11, adresa 0xd8, după 46 s). Reparația 13 (anunțarea imaginilor oaspete către dyld) **nu a fost exersată deloc** (0 înregistrări), deci nu știm dacă OpenUSD oaspete a fost inițializat.
4. **„Rețea” lipsește din bara laterală Finder (ISS-054, nou).** Cauza nu e găsită. O afirmație a mea că ar fi „NetworkBrowser failed to load” a fost **greșită** și a fost corectată (§6). Proba următoare, doar citire, e pregătită, dar nerulată.
5. **Registrul și profilul sunt la zi** (09.12 16:55). Antetul registrului arăta încă snapshotul R3, iar câmpul `SNAP` arăta R5B. Le-am corectat acum, la scrierea handover-ului (§3).

**Ce îi cerem lui ChatGPT:** (a) o părere independentă dacă drumul USDZ („OpenUSD oaspete pentru cod oaspete”) e viabil sau trebuie schimbată arhitectura (§5); (b) ordinea pașilor următori (§9), în special dacă etapa 2 (camera) se construiește acum, separat de USDZ; (c) ce verificare lipsește pentru „Rețea” (§6).

---

## 1. Cronologia (08.12 17:05 → 09.12 16:52)

### 08.12, seara
1. **17:10–17:24 ISS-050 (regresia fazei 2): cauza găsită.** Rootul G5 pus pe disc (`/usr/lib/hao/libGGMetalABI.dylib`) înlocuia, pentru procesele de interfață, adaptorul din cache. S-a revenit la faza 1 (`GG-SNAPSHOT-R5F2 --rollback`, PASS 17:24, snapshot 224990E0, identic cu AC9DC9AB).
2. **17:55 ISS-034 (video FaceTime ↔ iPhone) reevaluat, doar citire.** Nimic nu s-a schimbat din ce decide (AVConference nativ, HEVC, Ivy Bridge). Rămâne LIMITARE ACCEPTATĂ, fără patch.
3. **18:03 ISS-046 (Spotlight în buclă): cauza dovedită.** Getter ObjC lipsă în felia x86_64. Reparația GG-HAO-X86-OBJC-GAP r0 (d8c87c04) e cod în `/usr/lib/hao`. Alex a ales calea de încărcare la 18:08 (card): LC_LOAD_DYLIB doar în felia x86_64 a corespotlightd și managedcorespotlightd. La 18:14 Alex a aprobat și GG-LAUNCHD-ASONLY-OFF r0 (pe Data, necontabilizat ca HAO). hybridsearchd a fost dezactivat la 19:31 (gui/501, reversibil cu `launchctl enable`), ca limitare acceptată.
4. **18:05 Garda NTFS DA r3 pregătită** (GG-FSKIT-R2/NTFS-GUARD-R3, studiu inclus). A fost instalată pe Data la 21:13 (PASS 5/0) și aprobată de Alex la 21:03.
5. **18:54–19:13 R5B (ruta B), instalat.**
   - G5 a intrat în cache-ul Cryptex (os.dmg 1c47f2ca, cache 8e3bffdd), cu o singură instanță D7513343 și fără root pe disc.
   - GG-SNAPSHOT-R5F3r2 a creat snapshotul **473967BD** = K1f-ds4 a2a23150 (DSGUARD r3 + CPUGUARD r1) + OBJC-GAP.
6. **19:24–19:33 Acceptarea R5B: PASS 36 / FAIL 4 / NV 5.** Cele 4 FAIL țin de probă: gg_g5_probe e un binar de pe disc și nu trece prin sloturile cache-ului. **Alex a acceptat fizic** Safari → Configurări (plus stres YouTube), iconițele și widgeturile, harta Vremii (de 2 ori, cu straturi) și Spotlight. S-au închis ISS-024, 033, 046 și 050.
7. **19:33 Alex: „dă-i drumul la toate celelalte reparații”** ⇒ tranșa R6C.
8. **19:47–19:54 LS-SLICE r1/r1c aplicat** (felia x86_64 pentru 15 unelte Xcode).
9. **20:24–20:37 Adaptorul R6C calificat:** ea40049d / UUID 41549E3B = G5 + GLPIN r2 + NATIVE-EXPORTS + KEPLER-NATIVE-ADMIT r1. Reevaluarea a dat PASS 16/0. Identitatea r5e e 208e1ed1 / 78949B91.
10. **20:37–21:09 GG-R6C-Construire: PASS** (os.dmg 9328096a, cache 392981e9).
11. **Probe private, 21:05–21:24:**
    - AirDrop GENRES rev. 4: PASS 34/0/7, cu candidatul 06 GENRES-BARE.
    - GENRES-R1b (06+07): FAIL la pasul 1, din cauza digestului; nimic compilat ⇒ 07 nu intră în R6C.
    - GG-R49: xcodebuild H3 infirmat, X97D RETRAS. Tot aici s-a găsit cauza căderii Preview la USDZ: apelurile C++ cu std::string între ABI-urile arm64 și x86_64.
    - ISS-045 pe R5B: INCONCLUSIV.
12. **21:32–21:50 GG-R6C-Instalare: PASS.**
    - Snapshot nou **46C43500** = r5e + libhao 17cf46cb (R3 + 06) + Cryptex R6C.
    - 9C25E00B a fost șters.
13. **22:00 Prima pornire: REGRESIE ISS-051.**
    - Simptome: fundal gri, Photo Booth „fără cameră”, FaceTime repornește.
    - Cauza dovedită: `_tlv_bootstrap_error` în învelișul `_MTLCopyAllDevicesWithObserver` al adaptorului, prin VideoToolbox.
14. **22:35 Alex: „scoatem ceea ce provoacă problemele, nu scoatem toate”** ⇒ R6D, care refăcea doar Cryptex-ul fără redirecționarea WithObserver.
    - Construit la 23:24 (d8cd2a9b) și instalat la 23:53.
    - **FĂRĂ EFECT** (00:22): interpunerea WithObserver rămăsese în 4 sloturi GOT ale cache-ului.

### 09.12
15. **00:30–01:16 R6E construit și instalat.**
    - Cârligul de interpunere a fost scos; au rămas exact cele 24 de sloturi R7R4.
    - os.dmg a7708f62, cache 65aaf8bc; snapshotul 46C43500 e neschimbat.
16. **~01:30–02:00 Alex confirmă fizic R6E:** fundalul, Photo Booth și FaceTime au cameră, fără repornire. ISS-051 e închis.
17. **01:35 AirDrop pică din nou** (ISS-036/039, sharingd objc_retain(0x2)).
    - Cauza exactă, din dezasamblare: nil-ul exterior al lui `(any Error)??`, scris nativ = 2, e citit de codul ARM ca eroare vie.
    - Candidat sistemic: **08-ERRBOX-XI r1** (597a63fb), în firul AirDrop.
    - Prima rulare a probei (02:09) s-a oprit la fixture, din eroarea mea; nimic construit.
18. **02:14–02:21 GG-R6C-Acceptare: PASS 46 / FAIL 6 / NV 6.**
    - 3 FAIL sunt criterii greșite. Unul: adaptorul nu apare „în procesul nativ” pe R6E, unde merge prin cache.
    - 3 FAIL sunt căderi reale: cmio (ISS-028), sharingd (ISS-036) și WallpaperAgent (ISS-053).
    - SecurityAgent (ISS-023) a rămas NOT_VERIFIED.
19. **02:21 GG-R49b:** ISS-012 a fost închis fără patch (0 căderi MenuBarAgent în 7 zile).
20. **02:39 LS-SLICE r2 aplicat** (Xcode-27.2 și proiecția lansatorului). Alex a confirmat vizual la ~02:47. **03:00 r2b, stratul root** (4 aplicații): verify-root PASS 5/0 ⇒ ISS-049 e reparat complet.
21. **02:41 GG-R6E-Diag** a găsit ISS-052 (MTLCompilerService cade când Vremea compilează) și ISS-053 (WallpaperAgent și findmylocateagent cad în cod oaspete).
22. **03:00–03:05 Datele etapei 2a** (`Date2A-20261209-030033`): AppendUserPluginPaths e metodă membru și primește `const vector<string>&`; cache-ul x86_64 are 12.408 exporturi C++ cu std::string.
23. **03:04 ISS-045 pe R6E: NEREPRODUS.** LOWPOWER-ROUTE rămâne în rezervă.
24. **03:25 Patch-ul 08 CXXSTR-VEC r1 scris** (rolul „V”).
25. **12:49 GG-S2-Calificare (garda GLPIN r3): FAIL 15/3.**
    - Garda trie e validă în condiția camerei.
    - Simularea de test se reapela singură, ceea ce era un defect al testului.
    - r2 din cache nu poate scrie pe R6E.
26. **12:54–12:57 Preview cu USDZ, candidat S2** (libhao a5198e0a): cade cu semnal 11.
27. **13:18–13:24 GG-S2-Calificare-r2 (9ef4e734): PASS, glpin=r4.**
    - Adaptor S2 3ad4bd55 / 17B4A9E9 (108.624 B).
    - Identitate r5f a0a3a1af / DC1F1E3B.
    - Tot aici s-a găsit cauza căderii USDZ: type_info arm64 cu bitul 63 pus, pe care codul x86_64 face strlen.
28. **13:28 Alex (card): „Terminăm întâi USDZ”** ⇒ tranzacția etapei 2 așteaptă USDZ.
29. **13:33–16:51 Ramura USDZ: 7 probe** (detalii în §5).
    - 14:47 și 15:32: Alex alege „Continuăm USDZ”.
    - 15:58: cardul „Amânăm USDZ” a fost apăsat din greșeală. La 16:00 Alex a scris: „nu amânăm. Să investigheze în continuare, că nu vreau să mai o luăm de la capăt încă o dată.”
30. **16:08–16:10 Alex raportează „Rețea” lipsă în Finder (ISS-054).**
    - 16:18 GG-Retea-Date, 16:27 GG-Retea-Comparare, 16:34 GG-Retea-Cauza.
    - 16:38 GG-Retea-Finder pregătit, nerulat.
    - 16:50 corecția cauzei, detaliată în §6.
31. **16:30 Patch-urile 12, 13, 14 scrise; 16:45 proba r7 gata; 16:46–16:51 r7: CADE.**
32. **16:52 Alex oprește lucrul pe MBP91 și cere acest handover.** La 16:54 a cerut ca handover-ul să conțină toate fișierele relevante pentru GitHub, cu explicații.

---

## 2. Starea fizică: ce e INSTALAT vs. ce e doar ARTEFACT

### 2.1 Instalat pe MacBook (din rapoartele tranzacțiilor, nu dedus)
- **macOS** 27.2.1 (26B131), volumul GoldenGate-E-R6.
- **Snapshot de pornire: 46C43500-3C25-4BA6-BC7B-3854F0517665.** E creat de GG-SNAPSHOT-R5F3r3 din 473967BD, la 08.12 21:50.
- **Cryptex R6E**: os.dmg `a7708f623227570d8aafabbb899f4b8500aa02faae1f0e46bc720a2919e28836`, cache UUID 65aaf8bc.
  - Conține adaptorul R6C ea40049d / 41549E3B (G5 + GLPIN r2 + NATIVE-EXPORTS cu 2 redirecționări + KEPLER-NATIVE-ADMIT r1).
  - `_MTLCopyAllDevicesWithObserver` NU e nici redirecționat, nici interpus.
- **/usr/lib/hao:**
  - libhao **17cf46cb** = R3 full (arbore c8fca352, imagine d8a7b8c5) + 06 GENRES-BARE r1;
  - libhao_identity **r5e 208e1ed1**;
  - libGGKeplerFramebuffer **K1f-ds4 a2a23150** (K1e + TexGuard + BUFCOH + DSGUARD r3 + CPUGUARD r1);
  - libGGMetalABIIngress c79544cf (WSG r2 + BUFCOH);
  - libGGX86ObjCGap **d8c87c04** / FF10E822;
  - lowerer-ul libmetal-framebuffer 50d01dad;
  - unitățile `if/` Control Center și WeatherKit.
- **Pe Data:**
  - definițiile 26B131-4 577094c7;
  - LS-SLICE r1c + r2 (cfe8ce60) + r2b root (d6d62be4, gg_root_install.sh 03abb5c7);
  - garda NTFS r3 (gg-ntfsd b32050d4);
  - lansatorul Xcode (TOOLCHAIN-DATA r2);
  - hybridsearchd dezactivat (gui/501);
  - macFUSE și ntfs-3g (componente terțe ale lui Alex, necontabilizate).
- **EFI**: al proprietarului; nu a fost citit și nu a fost atins.
- **OCLP/PSP**: originale.
- **Rollback (disc la iMac):**
  - R6E → R5B: `gg_r6c_cryptex.py --rollback` (1c47f2ca) + `GG-SNAPSHOT-R5F3r3 --rollback --approve 186670baaf`;
  - mai vechi: 224990E0, AC9DC9AB, 0EAC206B (R4), 3E52E2F0 (R3), 90FEAB55, BE08ECE5. Lanțul complet e în profil, la `snapshot_rollback`.

### 2.2 Doar artefacte, NEINSTALATE (iMac `~/Desktop/Golden/GG-ETAPA2/build/`, binare excluse din depozit)
| Fișier | sha256 (8) | Ce e |
|---|---|---|
| libGGMetalABI-S2.dylib | 3ad4bd55 | adaptorul etapei 2 (garda GL r4 doar ca trie), UUID 17B4A9E9, **calificat 13:24** |
| libhao_identity-r5f.dylib | a0a3a1af | identitatea care admite UUID-ul S2 (DC1F1E3B) |
| libhao-S2.dylib | a5198e0a | R3 + 06 + 07 + 08 (arbore 79f636f1), calificarea S2 |
| libhao-S2b.dylib | 25dce136 | + 09 (f677e2f2), USDZ r2 |
| libhao-S2c.dylib | c38b4ff8 | + 10 r2 (b9c2f2d0), USDZ r4 |
| libhao-S2d.dylib | dd60a378 | + 10 r3 + 11 (3de48f8c), USDZ r5 |
| libhao-S2eT.dylib | 6a8d93d4 | + 10 r4 + 11 + T-GUEST-STIVA (S2e d49a6880, S2eT 1269bb53), USDZ r6 |
| libhao-S2fT.dylib | 6d185d85 | S2e + 12 + 13 + 14 + T (S2f 498bb74b, S2fT ca8333e9), USDZ r7, UUID F2D65FBE |

**Cryptex-ul etapei 2 NU a fost construit.** `GG-S2-Construire.command` 6a519948 e gata și nerulat; `GG-S2-Instalare` nu e scris. Prima versiune a construirii (f9bd4a07) e în `arhiva/`.

---

## 3. Registrul și profilul (incluse, la zi 09.12 16:55)
- `GG-PATCH-REGISTRY-R1.md/.json`, `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md/.json`, `GG-MANIFEST-MBP91-R1.md/.json` și generatorul (`data.py`, `gen.py`, `profile.py`, `manifest.py`, `canon.py`). Generatorul afișează „24 4 55”: 24 de patch-uri contabilizate, 4 candidați, 55 de probleme.
- **Intervenții înregistrate de la ultimul handover**, în ambele registre:
  - R5B: G5 în cache, K1f-ds4, OBJC-GAP;
  - R6C, R6D și R6E;
  - LS-SLICE r1c, r2 și r2b;
  - garda NTFS r3;
  - GENRES-BARE r1, instalat dar insuficient;
  - candidații ERRBOX-XI r1, STUB-BINDER-QUIET r1 (07), LOWPOWER-ROUTE r1, ADAPTER-NO-TLV (propus);
  - GLPIN r3 (retras) și r4 (calificat);
  - ramura USDZ: CXXSTR-VEC (08), CXX-TYPEINFO (09), USD-GUEST r1–r4 (10, r1–r3 retrase), SWIFT-LAYOUT-STATE (11), OBJC-DATA-MASK (12), DYLD-IMAGE-NOTIFY (13), OBJC-BATCH-PREPARE (14);
  - problemele noi ISS-050 … ISS-054.
- **Corecție făcută acum:** câmpul `SNAP` din `data.py` arăta 473967BD (R5B), iar antetul MD arăta 3E52E2F0 (R3). Pornirea reală e 46C43500 + R6E din 08.12 21:50 / 09.12 01:16. Am corectat `SNAP`, am adăugat un paragraf „STARE CURENTĂ” în antet și nota `nota_20261209` în JSON. Paragraful istoric și §1 („Pe scurt”) din MD au rămas cum erau și sunt marcate ca istorice. Copiile de siguranță: `data.py.bak-handover` și `gen.py.bak-handover` (în container, nu în proiect).
- Nu sunt contabilizate ca patch-uri active: variantele retrase, testele (T-REFUZ-LISTA, T-GUEST-STIVA), markerii, cache-urile, componentele Apple/OCLP/PSP și EFI. Iconița Ethernet/Wi-Fi = comportament nativ Apple, fără patch.

---

## 4. Problemele, după prioritate (stare la 16:52)

| Prio | ID | Problemă | Stare | Următorul pas recomandat |
|---|---|---|---|---|
| 1 | ISS-028 / 043 | Serviciul camerei cmio cade; pictograma camerei rămâne în bară | DESCHIS pe R6E; garda GL r4 CALIFICATĂ 13:24 | Construirea Cryptex-ului S2 (6a519948) + scrierea GG-S2-Instalare; **nu depinde de USDZ** (vezi §9) |
| 2 | ISS-032 | USDZ în Preview (CoreUSDEdit / OpenUSD) | DESCHIS; 7 probe, ultima cade în libusd_ms oaspete; nimic instalat | Decizie de arhitectură (§5.4) înainte de o probă nouă |
| 3 | ISS-036 / 039 | AirDrop: sharingd objc_retain(0x2) | REDESCHIS 01:35; candidat 08-ERRBOX-XI r1 | În firul AirDrop (proba ERRBOX rularea 2) |
| 4 | ISS-054 | „Rețea” lipsă în bara laterală Finder | Cauză NEGĂSITĂ; date strânse | GG-Retea-Finder (doar citire) + cele 2 întrebări către Alex (§6) |
| 5 | ISS-053 | WallpaperAgent și findmylocateagent cad în cod oaspete (job Swift Concurrency) | DESCHIS; 43 de rapoarte | Jurnalul de diagnostic HAO cu sudo sau HAO_DIAG_DIR privat |
| 6 | ISS-052 | MTLCompilerService cade când Vremea compilează shadere | DESCHIS | Citirea cererii de compilare a Vremii; candidat: garda GG de compilare pentru tot sistemul |
| 7 | ISS-023 | SecurityAgent: compilare Metal pe GT 650M | KEPLER-NATIVE-ADMIT instalat în R6E; acceptanța NOT_VERIFIED | Verificare la următoarea acceptanță (dialog de autentificare) |
| 8 | ISS-042 | NVIDIA: pipeline intern GeForce → `-[_MTLFunctionInternal layouts]` | NATIVE-EXPORTS cu 2 redirecționări în R6E; WithObserver retras | Acceptanță; ADAPTER-NO-TLV rămâne propus |
| 9 | ISS-030 | Mesajul „unresolved import dyld_stub_binder” în python | Candidat 07 (44704b34), neinstalat | Intră cu libhao-ul etapei 2 |
| 10 | ISS-045 | Blocaj de ~3 min la prima pornire a aplicațiilor noi | NEREPRODUS pe R6E | Rămâne în rezervă (LOWPOWER-ROUTE r1) |
| 11 | ISS-009 / 020 | xcodebuild `unableToFind(swift)`; ⌘B cade | Limitare documentată; X97D retras | Pista comună: registrul de platforme/toolchain (SWBBuildService) |
| 12 | ISS-037 | FAT/exFAT/NTFS | Garda NTFS r3 instalată, acceptanța deschisă | În firul NTFS (gg-ntfsd se atinge doar acolo) |
| — | ISS-034 | Video FaceTime ↔ iPhone | LIMITARE ACCEPTATĂ (Alex 07.12) | — |
| — | ISS-044 | Hub Thunderbolt Elgato | OPRIT de Alex (08.12 03:03) | — |
| — | ISS-047 | Hash-ul partiției EFI | EFI al proprietarului, neblocant | — |

**Închise sau acceptate în această perioadă:** ISS-012 (fără patch), 024, 033, 046 (A), 049, 050 și 051.

---

## 5. USDZ (ISS-032): probele r1–r7 și cauzele reale

**Context.** Preview (arm64 sub HAO) încarcă leneș `CoreUSDEdit`. Acesta, împreună cu `_SpatialPreview_USDKit`, USDKit și USDSync, există doar în cache-ul arm64e. Ele cheamă API-ul C++ OpenUSD din `/usr/lib/usd/libusd_ms.dylib`, care e nativ x86_64, doar în cache. Layoutul libc++ diferă între arm64 și x86_64 (std::string, type_info), deci HAO refuză apelul și oprește procesul. **Calea nativă nu există:** felia x86_64 a lui Preview încarcă tot CoreUSDEdit ca oaspete (USDZ-Date 13:33).

| Probă | libhao (arbore) | Rezultat | Cauza reală găsită | Reparația |
|---|---|---|---|---|
| Calificarea S2, pas 3 (12:57 / 13:22) | S2 a5198e0a (79f636f1, cu 08) | SIGSEGV la 6–11 s | type_info arm64 cu bitul 63 (RTTI ne-unic) → strlen nativ în `TfType::_DefineImpl` | **09 CXX-TYPEINFO r1** (d5cf2fdd): la legarea oricărei imagini oaspete, type_info primește pointerul unic al procesului |
| r1 (13:55) | — | oprită la compilare | eroare de script | corectat (r2 f4dedd33) |
| r2 (13:58–14:01) | S2b 25dce136 (f677e2f2) | 09 FUNCȚIONEAZĂ; SIGABRT la 11 s | 206 importuri C++ refuzate din libusd_ms (104 MaterialX, 90 OpenUSD, 12 OpenVDB); OpenUSD ține std::string în propriile obiecte (TfToken, VtValue…), citite inline ⇒ o punte apel-cu-apel nu poate închide familia | **10 USD-GUEST r1**: OpenUSD și dependenții lui din cache rulează ca oaspete pentru codul oaspete |
| r3 (14:22) | S2c r1 (53ff5c65) | BLOCAT 120 s | închiderea USD recalcula ciclurile ⇒ timp exponențial (eroarea mea în r1) | **10 r2** (Tarjan iterativ, testat pe 400 de grafuri) |
| r4 (14:35) | S2c c38b4ff8 (b9c2f2d0) | SIGILL la 21 s | (a) închiderea are 400 de imagini, prea largă; (b) ciclu de metadate Swift: HAO cerea metadate complete în timpul inițializării tipului | **11 SWIFT-LAYOUT-STATE r1** (56a6c236) + **10 r3** (lumea USD doar în procesele care ajung la OpenUSD prin programul principal) |
| r5 (15:12–15:17) | S2d dd60a378 (3de48f8c) | 11 FUNCȚIONEAZĂ; SIGSEGV la 21 s în vsnprintf(fmt=NULL) | **două copii** (nativă și oaspete) ale SceneKit, ModelIO și OpenUSD: 336 de clase ObjC duble. Cadrele native din afara închiderii aduc copiile prin legături slabe/upward și dlopen. r4 raportase greșit 0 dubluri (eroarea mea) | **10 r4** (1e4488cd): închiderea cuprinde și cadrele native care aduc SceneKit/ModelIO/libusd_ms; o pază raportează copiile native încărcate după decizie |
| r6 (15:51–15:55) | S2eT 6a8d93d4 (1269bb53) | dublurile scad de la 336 la 3 (ReplayKit); **DAR** 63 de cadre ale lui Preview (QuickLookUI, Quartz, ImageKit, MarkupUI, VisionKitCore…) rulează ca oaspete chiar la lansare; SIGSEGV la 32 s în `prepare_class` | (A) libhao citea datele clasei ObjC cu masca `~7`, fără să șteargă bitul 63 (clasă deja realizată); (B) HAO pregătea clasele imagine cu imagine, nu tot lotul ca `map_images`; (C) OpenUSD își pornește constructorii (`__DATA,pxrctor`) dintr-un apel `_dyld_register_func_for_add_image`, pe care HAO nu îl anunța pentru imaginile oaspete | **12 OBJC-DATA-MASK r1** (cedcc836), **14 OBJC-BATCH-PREPARE r1** (063f1b6f), **13 DYLD-IMAGE-NOTIFY r1** (4a451966) |
| r7 (16:46–16:51) | S2fT 6d185d85 (ca8333e9) | **CADE**, semnal 11 după 46 s | căderea r6 NU mai apare: Preview pornește, încarcă CoreUSDEdit și 83 de imagini USD ca oaspete. Cade în cod oaspete `libusd_ms+0x1223ae8`, addr 0xd8, lanț de ~20 de cadre libusd_ms (recursiv prin +0x12261e4) ← CoreUSDEdit+0x628a54/+0x3523a0 ← Preview+0xf9998. **13 NU a fost exersat: 0 funcții oaspete înregistrate la dyld** | — (oprit) |

### 5.1 Ce e dovedit
- 09, 11, 12 și 14 își fac treaba, fiecare dovedit de proba următoare.
- 10 r4 dă o singură copie a stării OpenUSD, cu 3 clase ReplayKit duble rămase.
- Toate patch-urile se aplică curat în ordine peste R3 + 06 + 07. Compilarea dă 0 avertismente noi, cu clang SDK 14.5, ținta x86_64-apple-macos13.0.

### 5.2 Ce NU e dovedit (ipoteze pentru r8, nedovedite)
1. **OpenUSD oaspete e neinițializat.** Registrele TfType/Plug sunt goale pentru că 13 nu a prins nicio înregistrare. E posibil ca libusd_ms din macOS 27 să nu folosească `_dyld_register_func_for_add_image` pentru constructori, să înregistreze apelul înainte ca HAO să-l intercepteze, sau să ruleze constructorii prin alt drum (`__mod_init_func` normal).
2. **Simbolizarea lipsește.** Nu există `dyld_shared_cache_arm64e.symbols`, deci cadrele libusd_ms nu au nume. `gg_dsc_sym.py` (459023f0) poate lucra din tabelele de exporturi; trebuie rulat pe adresele din r7.
3. **62 de copii native** au fost încărcate după decizie prin dlopen-ul nativ al AppKit (WritingToolsUI, libswiftModelIO, libswiftMetalKit…), conform pazei 10 r4 (`paza-usd.txt` din r7).

### 5.3 Riscul principal, nerezolvat
**10 r4 mută stiva de interfață a lui Preview (63 de cadre) pe cod oaspete la FIECARE pornire a lui Preview**, chiar și pentru PDF-uri și imagini. Asta e inacceptabil pentru instalare fără o probă dedicată pe PDF și imagini. Lanțul nativ QuickLookUI/VFX/Portrait → SceneKit → ModelIO → libusd_ms se încarcă oricum la pornirea lui Preview, deci **nu există o regulă îngustă cu o singură copie**.

### 5.4 Întrebarea pentru ChatGPT
Merităm să continuăm „lumea USD oaspete” sau trebuie o altă arhitectură? Variante de comparat:
- **(a)** continuarea r8: simbolizare, apoi verificarea inițializării OpenUSD;
- **(b)** o punte C++ pe familii, generată pentru libusd_ms (12.408 exporturi cu std::string, generator pe ambele felii);
- **(c)** decuplarea: Preview fără vizualizare 3D a USDZ (cum e azi), USDZ deschis printr-o aplicație nativă x86_64.

Alex a decis explicit că **USDZ nu se amână** și că **nu vrea „să o luăm de la capăt încă o dată”**, așa că orice recomandare trebuie să păstreze munca 08–14 sau să explice de ce nu.

---

## 6. „Rețea” lipsă în Finder (ISS-054): datele strânse

**Raport Alex (16:08–16:10):** în bara laterală apar aplicații, desktop, documente și drive-uri, dar nu „Rețea”. În Finder → Configurări → Bară laterală, „Computere Bonjour” și „Servere conectate” sunt bifate; singura nebifată e „MBP91-TEST” (numele MacBook-ului, ascuns intenționat). Pe Core 2 rețeaua apare.

**Ce știm (rapoartele `date-20261209-161834`, `comparare-20261209-162754`, `cauza-20261209-163458`):**
- Bonjour merge: dns-sd vede 4 calculatoare SMB. Go → Rețea (⇧⌘K) deschide fereastra.
- Listele barei laterale (`com.apple.LSSharedFileList.FavoriteVolumes/FavoriteItems.sfl4`) și proprietățile lor sunt **identice** pe iMac (Tahoe 26.7.3) și pe MacBook, decodate cu NSKeyedArchiver/plistlib. Fișierele .sfl4 NU sunt în depozit, pentru că conțin lista personală de favorite.
- NetFS, NetFSServer, NetAuth și SharedFileList stau în cache-ul dyld, fără executabil pe disc, **la fel pe ambele**. Nu e o componentă lipsă (coordonatorul a crezut că NetFSServer lipsește; nu lipsește).
- sharedfilelistd are aceeași structură pe ambele.

**Corecție (16:50):** la 16:3x i-am spus lui Alex și am scris în registru că „SharedFileList com.apple.LSSharedFileList.NetworkBrowser failed to load” e cauza. **Era prematur.** Cauza-r1 arată că la aceeași pornire sharedfilelistd scrie identic „failed to load” pentru ~20 de liste (ApplicationRecentDocuments, mail, notes, iCloudItems, TopSidebarSection…), adică cel mai probabil pentru orice listă fără fișier. Nici iMac-ul nu are fișierul NetworkBrowser.

**Ipoteza rămasă:** decizia aparține lui Finder, care pe MacBook rulează prin HAO. Mesajele Finder nu se pot citi (`compose failure`).

**Pregătit, NERULAT:** `GG-Retea-Finder.command` r1 (f052e533, doar citire). Caută refuzurile HAO în Finder/sharingd, compară subsistemele cu erori din Finder cu Finder nativ pe iMac și numără „failed to load” pe iMac în 7 zile.

**Întrebări fără răspuns către Alex:**
1. Apar în Locații calculatoarele Bonjour pe MacBook?
2. Apare „Rețea” pe iMac?

**Partea Core 2 a comparației nu a rulat:** cheia SSH a P5Q s-a schimbat (known_hosts:79). Nu am acceptat-o; o confirmă doar Alex.

---

## 7. Deciziile lui Alex în această perioadă
- **08.12 18:08 (card):** calea de încărcare OBJC-GAP (LC_LOAD_DYLIB în felia x86_64). **18:14:** GG-LAUNCHD-ASONLY-OFF r0 aprobat (Data). hybridsearchd dezactivat la 19:31, ca limitare acceptată.
- **08.12 19:33:** „dă-i drumul la toate celelalte reparații” (tranșa R6C).
- **08.12 21:03:** garda NTFS r3 aprobată.
- **08.12 22:35:** „scoatem ceea ce provoacă problemele, nu scoatem toate” (R6D, apoi R6E).
- **09.12 13:28 (card):** „Terminăm întâi USDZ”; tranzacția etapei 2 așteaptă.
- **09.12 14:47 și 15:32 (carduri):** „Continuăm USDZ”.
- **09.12 15:58:** cardul „Amânăm USDZ” a fost apăsat din greșeală. **16:00:** „nu amânăm. Să investigheze în continuare, că nu vreau să mai o luăm de la capăt încă o dată.”
- **Permanente:** reparații SISTEMICE (după orice reparație punctuală se studiază versiunea pentru tot sistemul și se preferă) și **fără patch peste patch**.
- **09.12 16:52:** oprirea lucrului pe MBP91 și handover-ul către ChatGPT. **Core 2 continuă separat.**
- **09.12 16:54:** handover-ul conține toate fișierele relevante pentru GitHub, cu explicații. **Nu se publică nimic** fără Alex.

---

## 8. Lecții, spuse cinstit
1. **Afirmație prematură (Rețea).** Am dat drept cauză un mesaj de jurnal înainte să verific dacă apare și pentru alte liste. Corectat la Alex și în registru în 15 minute, dar nu trebuia spus. Regula: un mesaj de jurnal devine cauză doar după ce e comparat cu martorul.
2. **Poarta pasului 0 din r6 avea o gaură.** Lista mea de „cadre de bază” (AppKit, Foundation, SwiftUI…) nu cuprindea cadrele lui Preview (QuickLookUI, Quartz, MarkupUI…), deci r6 a mutat 63 de cadre pe oaspete fără să se oprească.
3. **Contorul de dubluri din r4 a raportat greșit 0.** Nu citeam liniile objc. Dublurile (336) au apărut abia în r5.
4. **Testele din calificarea r1 se reapelau singure** (SIGBUS în brațele comutator/WindowServer). Era defect al testului, nu al adaptorului, dar a costat o rundă.
5. **R6C → R6D → R6E.** Am scos redirecționarea WithObserver, dar nu și interpunerea din cele 4 sloturi GOT. Citirea înapoi trebuie să verifice toate drumurile de legare, nu doar unul.
6. **ERRBOX rularea 1:** fixture greșit (`E(1)` fără init neetichetat). Proba s-a oprit corect, fără efecte.
7. **Ritmul USDZ:** 7 probe în ~3 ore. Fiecare a găsit un defect libhao real și sistemic, dar Preview nu merge încă. Fiecare rundă a fost aprobată de Alex. Ce lipsește acum e o decizie de arhitectură, nu încă o probă.
8. **Registrul avea antetul vechi** (R3) și câmpul `SNAP` vechi (R5B), deși problemele și profilul erau la zi. Corectat acum.

---

## 9. Pașii următori recomandați (în ordine)
1. **Etapa 2, camera (ISS-028/043), separat de USDZ.** Cryptex-ul S2 conține doar adaptorul și nu depinde de libhao.
   - Construire: `GG-S2-Construire.command` (6a519948, nerulat).
   - Apoi trebuie scris `GG-S2-Instalare`: perechea Cryptex + identitatea r5f, prin motorul GG-SNAPSHOT-R5F3r3.
   - Libhao-ul etapei 2 (R3 + 06 + 07) poate intra în aceeași tranzacție sau într-una ulterioară. Decizia e a lui Alex.
2. **USDZ:** întâi decizia de arhitectură (§5.4). Dacă se continuă pe drumul actual, r8 = simbolizarea r7 și verificarea inițializării OpenUSD, **fără** încă o construire până nu se înțelege de ce 13 a avut 0 înregistrări. Orice instalare USDZ cere întâi o probă PDF/imagini cu stiva de interfață oaspete.
3. **Rețea:** cele 2 întrebări către Alex, apoi `GG-Retea-Finder` (doar citire).
4. **AirDrop:** rezultatul ERRBOX-XI vine din firul AirDrop. Numerotarea trebuie reconciliată, pentru că există două patch-uri „08” (§10).
5. **ISS-053 și ISS-052:** date cu sudo (jurnalul HAO al utilizatorului), apoi reparația în nucleul HAO, respectiv garda de compilare pentru tot sistemul.
6. **Acceptanța amânată:** SecurityAgent (ISS-023), NVIDIA (ISS-042) și garda NTFS (ISS-037), la următoarea pornire cu teste ale lui Alex. Fără teste care nu acoperă un risc nou.
7. **Fără snapshot** până nu se închid erorile urmărite. Mutarea Golden pe discul intern e planificată după etapa 2.

---

## 10. Depozitul `golden-gate-mbp91/` (pregătit pentru GitHub, NEPUBLICAT)
Structura e descrisă în `golden-gate-mbp91/README.md`; fiecare folder are propriul README.md cu explicații.
- `docs/`: acest handover, handover-ul anterior (R5-faza2), studiile și predările din perioadă.
- `registry/`: registrul, profilul, manifestul și generatorul.
- `libhao/`:
  - seria R3 (01–05) și patch-ul instalat 06;
  - candidații 07 și ERRBOX-XI;
  - ramura USDZ 08–14;
  - testele T-*;
  - variantele retrase (10 r1–r3).
  - **Atenție, coliziune de numerotare:** `08-ERRBOX-XI-r1.patch` (ramura AirDrop, arbore R3+06+07+08 = 759582b0) și `08-CXXSTR-VEC-r1.patch` (ramura USDZ, arbore 79f636f1) au același număr 08 și sunt ramuri paralele peste R3 + 06 + 07. La combinare trebuie renumerotate și recalificate împreună.
- `adapter/`: R6C (instalat în R6E), S2 (calificat) și rezerva LPR; identitatea și OBJC-GAP.
- `scripts/`: scripturile .command finale, pe tranșe (R5B, R6C/D/E, etapa 2, USDZ, rețea, Xcode, Spotlight, GLPIN, AirDrop, NTFS, ISS-045, R49).
- `tools/`: uneltele Python și shell (construire/citire Cryptex, inventare, cache).
- `tests/`: testele unitare și fixture-urile.
- `reports/`: rapoartele-cheie text (USDZ r2–r7, rețea, calificarea S2, R6C/R6D/R6E, R5B, R49, ISS-045, LS-SLICE).
- **Exclus:**
  - toate binarele (dylib, metallib, dmg), `.ips` (în afară de r6 și r7, cu cheia raportorului mascată), `.tgz`, PNG-uri, fișierele .sfl4 și jurnalele mari;
  - arhiva upstream `hao-runtime-e0422273.tar.gz` (sha256 be131f4c…, MIT, în GG-R3-SOURCE-EXPORT și pe iMac);
  - parolele și cheile (nu apar în fișiere, doar textul „cere parola”).
- **Mascat în copia din depozit:** calea contului local (`/Users/<cont>` → `/Users/USER`), loginul SSH (`<cont>@` → `user@`), adresele LAN 192.168.x.y → 192.0.2.y (adrese de documentație), identificatorii aparatului din .ips (crashReporterKey, sleepWakeUUID) și amprenta cheii SSH a P5Q. Originalele rămân neschimbate pe iMac; sha256 al fiecărui original e în `PROVENIENTA.tsv`.
