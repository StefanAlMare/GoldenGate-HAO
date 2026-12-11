# [MBP91] GG-INVENTAR-PATCH R1 · extras doar MBP91 (din documentul comun din 11.12.2026, 17:05; secțiunile CORE2 scoase la cererea lui Alex)


Document de citire și propunere. Nu s-a scos și nu s-a instalat nimic. Orice scoatere trece prin threadul calculatorului respectiv, iar Alex decide la final.

**Surse citite (doar citire):**
- **MBP91:** `GG-PATCH-REGISTRY-R1/GG-PATCH-REGISTRY-R1.json` + `.md` (scrise 11.12 16:23 ora RO; ultima intrare citită 11.12 16:45, „L6 de construit”), `GG-MANIFEST-MBP91-R1` (10.12), `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1` (11.12 16:23). Pornire curentă: **S7 B5383CCA** = S6 45D942CC + libhao **L5 2b148d7e**.
- Regulile proiectului aplicate: nu se numără variantele retrase, testele, markerii, cache-urile, artefactele generate și componentele Apple/OCLP/PSP/EFI. EFI-ul e listat doar informativ. „Fără resturi”: o reparație încercată care n-a mers se scoate.

---


## 1. MBP91 (MacBook Pro 9,1)

Legenda stării: **UTIL** = defect dovedit și reparație acceptată fizic; **NEDOVEDIT** = fără beneficiu dovedit; **REDUNDANT** = acoperit de alt patch; **DE SCOS** = hotărât deja.

### 1.1 libhao (L5 2b148d7e, în S7) — nucleul HAO, independent de hardware

| # | Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|---|
| 01 | GG-CORE-XCRUN-MAIN r1 | ISS-019: xcrun prin HAO | XCRUN-HAO R5, Dupa-R3 16:14 | UTIL | păstrează → unifică cu 01b în „xcrun” |
| 01b | GG-CORE-DYLD-IMAGE-VERSIONS r2 | ISS-019 (aceeași cale) | R29, Dupa-R3 | UTIL | unifică cu 01 |
| 02 | GG-CORE-ROUTED-DYLD r2 (MODA) | ISS-001/002: DYLD_* ca nativ, LTO | MODA-R2 14/0, A-SEC V1/V2/V4 | UTIL | păstrează |
| 03 | GG-CORE-AGGSPI-ORDER r1 | ISS-026: meniul Partajează gol | AGGSPI-R1c 5/0, Dupa-R3 16:19 | UTIL | păstrează |
| 04 | GG-CORE-UNRESOLVED-DATA r1 | ISS-027: nsurlsessiond cădea | NSURL-R2e 14/0; 0 căderi în 96 min | UTIL | păstrează |
| 05 | GG-CORE-SPAWN-ARMPREF r1 | ISS-029: python3 din CLT | PYSPAWN-R2t 15/0; PY-OK | UTIL | păstrează |
| 06 | GG-CORE-GENRES-BARE r1 | ISS-039/036 (AirDrop) | doar analiză; „INSTALAT, DAR INSUFICIENT” (R6E, 09.12); AirDrop reparat de 17 + 24 | **NEDOVEDIT** | **scoate** (reparație încercată care n-a mers; oracolul ERRBOX/AirDrop din calificarea următoarei libhao arată dacă lipsa ei schimbă ceva) |
| 07 | GG-CORE-STUB-BINDER-QUIET r1 | ISS-030: linii „hao: unresolved import” | S3-Inventar: python3 fără linii | UTIL (cosmetic) | păstrează |
| 08 | GG-CORE-CXXSTR-VEC r1 | ISS-032 Preview/USDZ | GG-R49 (crash Preview în libusd_ms) | NEDOVEDIT pentru utilizator | ramura USDZ, vezi §1.8 |
| 09 | GG-CORE-CXX-TYPEINFO r1 | ISS-032 | crash Preview 12:57/13:22 | idem | ramura USDZ |
| 10 | GG-CORE-USD-GUEST r4 | ISS-032 | punte r2–r6 | idem | ramura USDZ |
| 11 | GG-CORE-SWIFT-LAYOUT-STATE r1 | ISS-032 | punte 14:38 | idem | ramura USDZ |
| 12 | GG-CORE-OBJC-DATA-MASK r1 | ISS-032 | punte 15:55 | idem | ramura USDZ |
| 13 | GG-CORE-DYLD-IMAGE-NOTIFY r1 | ISS-032 | punte r5, TSan/ASan | idem | ramura USDZ |
| 14 | GG-CORE-OBJC-BATCH-PREPARE r1 | ISS-032 | punte 15:55, model 2020 grafuri | idem | ramura USDZ |
| 15 | GG-CORE-DSC-TLV-TEMPLATE r2 | ISS-055 | R8/R9, 54 descriptori | idem | ramura USDZ |
| 16 | GG-CORE-GUEST-DLOPEN-PLACEMENT r2 | ISS-055 | R11/R12 | idem | ramura USDZ |
| 17 | GG-CORE-ERRBOX-XI r1 | ISS-036: sharingd objc_retain(0x2) | GG-ERRBOX-R1 18/0 (controlul reproduce semnalul 11) | UTIL | păstrează |
| 18 | GG-CORE-GUEST-DLSYM-DEPENDENTS r1 | ISS-032 | R12/R13 | idem | ramura USDZ |
| 19 | GG-CORE-DSC-A64-PAC-DECODE r1 | ISS-032 (CoreRE dealloc) | R15 + L1-Calificare r2 | idem | ramura USDZ |
| 20 | GG-CORE-OBJC-SEL-BOUNDARY r1 | ISS-032 | idem | idem | ramura USDZ |
| 21 | GG-CORE-OBJC-IMP-EMPTY-TYPES r1 | ISS-032 | idem | idem | ramura USDZ |
| 22–23 | GG-HAO-PLANWORD-GUARD r1/r2 | ISS-056 | n-a reparat ISS-056; rescrie valori Swift (suspect ISS-070) | **DE SCOS** | iese în L6 (hotărât 16:45) |
| 24 | GG-HAO-STACKWORDS r5 (în L6: 26 STACKWORDS-L1) | ISS-056: AirDrop iMac → MacBook | GG-S6-Dupa 39/2, AirDrop în ambele sensuri | UTIL | păstrează |
| 25 | GG-HAO-LOWLIMIT-LAZY r1 | ISS-053: findmylocateagent jetsam | GG-S7-Dupa: tot oprit de kernel de 22 de ori | **DE SCOS** | iese în L6 |

### 1.2 libhao_identity (r5h 3e5e48fd)

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-KEPLER-ACTIVATION r1 | ISS-016: Metal pe GT 650M | K1 PASS, GG_KEPLER_ARM=0 | UTIL | păstrează |
| GG-LEGACY-METAL-ARCHIVE-GUARD r3 (copia din identitate) | ISS-017 | Metal-Archive-R3 | **REDUNDANT**: din R5B proprietarul unic e garda G5 din adaptor, iar identitatea „își oprește copia când adaptorul o are” (nota r4) | **scoate** la următoarea construire a identității |
| GG-HAO-IDENTITY-ADMIT r5h | revizie de admitere a UUID-urilor | — | necontabilizat (revizie) | rămâne, nu e patch |

### 1.3 libGGKeplerFramebuffer (K1h d879e3c6) — modul GPU legacy

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-LEGACY-METAL-WEATHER r2 (K1e: ColorRamps + ASTC doar în Vremea) | ISS-007/008 | Dupa-R3 16:19 | UTIL pentru ColorRamps; partea ASTC e **REDUNDANTĂ** cu ASTC r3 | unifică: păstrează ColorRamps, ASTC rămâne doar în ASTC r3 |
| GG-LEGACY-METAL-ASTC r3 | ISS-061: precipitațiile în miniatură | GG-S5-Dupa 02:09 | UTIL | păstrează |
| GG-LEGACY-METAL-TEXGUARD r1 | ISS-033 | P12/P13, acceptat cu ds4 | UTIL | păstrează |
| GG-LEGACY-METAL-DSGUARD r3 | ISS-033 (harta mare) | acceptat 08.12 19:33 | UTIL | păstrează |
| GG-LEGACY-METAL-CPUGUARD r2 | ISS-033, ISS-061 | GG-S5-Dupa 02:09 | UTIL | păstrează |
| GG-LEGACY-METAL-BUFCOH r1 (partea K) | ISS-035: pâlpâire NVIDIA | acceptat 08.12 01:25 | UTIL | păstrează |
| GG-LEGACY-METAL-TEXVIEW r1 | ISS-060 (fundal dinamic) | n-a reparat ISS-060 (reparat de AIR-AMP); registrul: „DE VERIFICAT PENTRU SCOATERE” | **NEDOVEDIT** | **scoate** (fără resturi) |

### 1.4 libmetal-framebuffer (lowerer 50d01dad)

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-GFX-FB-LOWERER r1 | parte din ISS-016 (încărcat de K1) | lsof lowerer=1; fără probă proprie | UTIL prin K1, fără probă separată | păstrează; sursa recuperată SRC-01 (ISS-065) intră la GitHub |

### 1.5 libGGMetalABIIngress (c79544cf)

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-METAL-ABI-INGRESS (planificator clasic) | Metal 3802 legacy în WindowServer | prezent din Build E, R29 | UTIL (fundație) | păstrează |
| GG-WS-CA-DISPLAY-GUARD r2 | ISS-025: camera doboară WindowServer | WSG-R2 5/5, Dupa-R3 16:22 | UTIL | păstrează |
| GG-LEGACY-METAL-BUFCOH (partea ws) | ISS-035 | idem 1.3 | UTIL | numărată o dată cu 1.3 |

### 1.6 Adaptorul din cache-ul Cryptex (S4, 4DEF3949)

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-LEGACY-METAL-ARCHIVE-GUARD G5 | ISS-024: Safari → Configurări | acceptat 08.12 19:33 | UTIL | păstrează (proprietar unic al gărzii) |
| GG-LEGACY-GL-TSD-PIN r5 | ISS-028/043: serviciul camerei | GG-S3-Dupa 23/0 | UTIL | păstrează |
| GG-METAL-COMPILER-GUARD r1c | ISS-052: MTLCompilerService în serie | GG-S3-Dupa; 0 rapoarte de la S3 | UTIL | păstrează |
| GG-LIVE-LIBSYSTEM r2 | suport pentru GLPIN r5 / gardă (fără defect propriu) | GG-S3-Dupa | UTIL ca infrastructură | unifică în „platforma adaptorului” |
| GG-METAL-ABI-DIAG-QUIET r1 | ISS-058: zgomot pe stderr | GG-S3-Dupa | UTIL (cosmetic) | unifică în „platforma adaptorului” |
| GG-KEPLER-NATIVE-ADMIT r1 | ISS-023: SecurityAgent, Safari nativ | GG-SECAGENT-R1, Alex 20:15 | UTIL | păstrează |
| GG-METAL-ABI-NATIVE-EXPORTS r1 | ISS-042 | confirmat R6E/S3 | UTIL | păstrează |
| GG-LEGACY-METAL-AIR-AMPLIFICATION r1 | ISS-060: fundalul dinamic al Vremii | GG-S4-Dupa 00:41 | UTIL | păstrează |
| GG-S3-EXPORTS r2 | unealtă de construire | — | necontabilizată | rămâne unealtă |

### 1.7 Date ABI și Data

| Patch | Defect / beneficiu | Dovada | Stare | Recomandare |
|---|---|---|---|---|
| GG-CORE-IF-SWIFTUI-CC r1 (7 unități + thunks) | ISS-003: Control Center cade | Dupa-Reluare, Dupa-R3 | UTIL | păstrează |
| GG-CORE-IF-WEATHERKIT-STACKPACK r1 | ISS-005/006: Vremea și iconița | Alex + Dupa-Reluare | UTIL | păstrează |
| GG-I01-HAO-DEFINITIONS r4 (26B131-4) | ISS-013 Dock + familiile calendar/input | Dock 16 perechi 0 greșeli | UTIL | păstrează |
| GG-UI-RTL-NARROWRET r1 (în definiții) | ISS-004: slidere/icoane inversate | ORIENT-R2 17/0, Alex 10/10 | UTIL | păstrează, unificat cu definițiile |
| Definițiile predecesoare 26B131-1/2/3 pe Data | — | — | **resturi** (nu patch-uri) | scoate la curățenia finală |
| GG-HAO-X86-OBJC-GAP r1 + symptomsd 6acdb231 + legătura libGGGap | ISS-046 Spotlight, ISS-062 symptomsd | 0 căderi; GG_X86_OBJC_GAP ADDED | UTIL | păstrează |
| hybridsearchd dezactivat (GG-LAUNCHD-ASONLY-OFF) | ISS-046 (B) | limitare acceptată | ocolire | rămâne listat ca limitare, nu ca patch |
| GG-TOOLCHAIN-DATA r2 (lansator Xcode, Swift Build) | ISS-020 | ⌘B 112,8 s, matricea 15/15 | UTIL | păstrează |
| GG-XCODE-REAL-LOCATION r1 | ISS-064: Xcode dublu în Dock | Xcode-Mutare 11/0 | UTIL | unifică cu TOOLCHAIN-DATA |
| GG-HAO-ARM64-LS-SLICE r1c + r2 + r2b | ISS-049: semnul interzis | Alex 02:47, verify-root PASS | UTIL | păstrează (o singură rețetă, 3 straturi) |
| GG-DATA-FAT-KEXT-MOUNT r1 | ISS-037B: EFI/FAT/exFAT | Alex 07.12 20:50 | UTIL | păstrează |
| GG-DATA-NTFS-DA-GUARD r3 (gg-ntfsd) | ISS-040: BOOTCAMP montat la pornire | Alex 08.12 00:14 | UTIL (ISS-037 închis de Alex 11.12: „FAT, exFAT, NTFS merg”) | păstrează, unifică cu FAT-KEXT-MOUNT în „sisteme de fișiere” |

**Nu sunt active (doar pentru evidență):** IF-MENUBARAGENT (stand-by, niciun defect), METAL-LOWPOWER-ROUTE (candidat), ADAPTER-NO-TLV (propus), IF-XCODEBUILD (retras), 24 de variante retrase/înlocuite din §5 al registrului.

### 1.8 Ramura USDZ (13 patch-uri) — singura decizie mare

Ce sunt: corecții reale ale abaterilor HAO față de dyld și objc4 (dlopen/dlsym oaspete, TLV din cache, selectori, type_info C++, ordinea claselor ObjC), toate găsite și dovedite pe drumul Preview → CoreUSDEdit → OpenUSD/RealityKit. Fiecare e scrisă sistemic („orice proces tradus”), dar **singura aplicație în care s-a văzut efectul este Preview cu un .usdz**, iar acolo Preview se oprește oricum la limita hardware (heap Placement pe GT 650M). 3D-ul USDZ e amânat de Alex (11.12 15:15).

Recomandarea mea: **scoate-le din pachetul de bază și din libhao, într-o libhao de curățenie (L7) după ce ISS-070 e închis, nu în L6**. L6 rămâne concentrată pe ISS-070, ca să se vadă clar ce repară. Ramura se păstrează ca serie separată „GG-HAO-USDZ-CONFORMANCE” (o singură serie de 13 commituri), gata de pus înapoi când se reia USDZ. Riscul scoaterii: un proces care azi trece pe aceste drumuri fără să știm. Acceptanța obișnuită a L7 (Vremea, AirDrop, Control Center, Preview cu PDF/imagine, Finder) îl prinde.

Varianta de rezervă, dacă Alex preferă să nu atingă nucleul acceptat de S3–S7: le păstrează pe disc, dar le marchează la GitHub ca serie opțională, nu ca parte din patch-ul general.

---


## 3. Consolidare (structura de handover / GitHub cerută de Alex, 11.12 17:04)

Regula lui Alex: pe GitHub, MBP91 are **un patch general pentru tot hardware-ul modelului**, declarat pe generațiile exacte (HAO, macOS, OCLP), plus **modulul Wi-Fi separat** (placa Wi-Fi e adăugată, modernă), declarat pe aceleași generații. Patch-urile nefolosite se scot de pe ambele calculatoare cu prima ocazie (lista în §5).

### 3.0 Matricea de versiuni (ce se declară pe GitHub)

| Generație | MBP91 (valoarea calificată) |
|---|---|
| HAO runtime | lythka/hao-runtime e0422273 + hao-patcher eb2beab7 |
| Kext HAO (EFI, al proprietarului) | HaoExec 0.3.0, Lilu 1.7.3 |
| macOS Golden | 27.2.1 (26B131), cache dyld 262FA161 |
| OCLP / PSP | OCLP b36abba, PatcherSupportPkg 2.0.9 |
| Bootloader | firmware Apple + EFI-ul proprietarului |

Orice patch din pachet e valabil doar pe combinația din coloana lui. O generație nouă (alt HAO, alt macOS, alt OCLP) înseamnă recalificare și o linie nouă în matrice, nu înlocuirea celei vechi.

### 3.1 MBP91: patch general + modulul Wi-Fi

**A. GG-MBP91-GENERAL r1** — tot hardware-ul original al modelului. Cheia e fixă: `hw.model = MacBookPro9,1`, `board-id = Mac-4B7AC7E43945597E`, PCI `8086:0166` (HD 4000) și `10de:0fd5` (GT 650M), pe generațiile din §3.0. Dacă cheia nu se potrivește exact, instalatorul refuză. Un singur instalator tranzacțional (motorul GG-I01/GG-I07 existent):

| Parte | Ce conține (după curățenie) | Rețete |
|---|---|
| HAO-CORE (libhao) | R3 01–05 (xcrun unificat), 07, 17 ERRBOX, 26 STACKWORDS | 8 |
| HAO-USDZ-CONFORMANCE (opțional, doar dacă Alex o păstrează) | 08–16, 18–21 | 13 |
| Identitate | activarea Kepler + admiterea UUID-urilor (fără copia gărzii arhivei) | 1 |
| Kepler / legacy Metal (K1) | ColorRamps, ASTC, TEXGUARD, DSGUARD, CPUGUARD, BUFCOH + lowerer | 7 |
| Ingress WindowServer | planificator, WSG r2 | 2 |
| Adaptorul din Cryptex | G5, GLPIN r5, garda compilatorului, admiterea nativă, exporturi native, AIR-AMP, platforma (LIVE-LIBSYSTEM + DIAG-QUIET) | 7 |
| Date ABI | if/ CC + WeatherKit, definițiile 26B131-4 cu RTL | 3 |
| ObjC gap | libGGX86ObjCGap r1 + symptomsd | 1 |
| Data | toolchain Xcode (lansator + locația reală), LS-SLICE, sisteme de fișiere (FAT + NTFS) | 3 |

Total patch general: **32 de rețete fără ramura USDZ, 45 cu ea**.

**B. GG-MBP91-WIFI r1** — modul separat, pentru placa Wi-Fi adăugată, declarat pe aceleași generații (§3.0) și pe cheia proprie a plăcii (PCI vendor:device, driverul, hash-ul kextului). Se instalează doar peste A.

Ce conține azi, după surse:
- Driverul plăcii și patch-ul Wi-Fi stau în EFI (al proprietarului). Threadul Core 2 a verificat azi că pe MBP rulează **SimpleBCM 1.2.2 (2F86F97E)**, compilat de voi pentru Golden, același kext ca pe P5Q.
- În HAO **nu e nicio rețetă Wi-Fi activă**: HAOWiFiBridge e dezactivat de Alex; rețeta Build E #3 golden-gate-wifi-compat e omisă. Iconița Ethernet/Wi-Fi e comportament nativ Apple, fără patch (ISS-014).
- Pe GitHub, modulul are deci partea de EFI (kextul, sursa și patch-ul de compilare, declarate cu hash) și, dacă apare, partea software din HAO. Mai jos e ce lipsește.

**Actualizare 11.12 17:12:** profilul MBP91 a fost regenerat cu placa reală: Wi-Fi **BCM43602** (PCI 14e4:43ba, subsistem 106b:0133, SimpleBCM 1.2.2) și Bluetooth **BCM20703A1** (USB 05ac:8290, firmware v169 c4825). Lipsește doar hash-ul fișierului SimpleBCM din EFI (EFI-ul e al proprietarului); UUID-ul kextului încărcat intră după GG-S8-Dupa. ~~**Lipsă în registrul MBP91 (de completat de threadul MacBook-ului, doar citire, fără comenzi noi pentru Alex):** profilul hardware MBP91 încă descrie placa originală BCM4331 (`wifi-bcm4331`, „fără rețetă”). Trebuie înlocuit cu placa reală (model, PCI id, firmware Bluetooth) și cu hash-ul SimpleBCM din EFI. Altfel modulul Wi-Fi nu are cheie.~~


## 5. Decizii (rândurile MBP91 și comune)

| # | Ce | Unde | Recomandarea mea |
|---|---|---|---|
| 1 | Ramura USDZ, 13 patch-uri libhao | ambele | scoate din libhao într-o L7 de curățenie, după ISS-070; păstrată ca serie opțională la GitHub |
| 2 | GENRES-BARE (06) | ambele | scoate (încercare nereușită pentru AirDrop) |
| 3 | TEXVIEW r1 | MBP91 | scoate |
| 4 | Copia gărzii arhivei din identitate (r3) | MBP91 | scoate la următoarea identitate |
| 5 | Partea ASTC din K1e (dublată de ASTC r3) | MBP91 | unifică |
| 6 | Definițiile predecesoare 26B131-1/2/3 | MBP91 | scoate la curățenia finală |
Deja hotărâte, fără decizie nouă: PLANWORD și LOWLIMIT ies din MBP91 în L6. Alex (11.12 17:04): toate patch-urile nefolosite se scot de pe ambele calculatoare cu prima ocazie; scoaterile trec prin threadul fiecărui calculator.
