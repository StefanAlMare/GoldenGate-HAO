<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="100%" alt="Golden Gate — HAO. Un nou viitor pentru Mac-urile Intel" />

**Un proiect independent de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao-patcher).**

[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Installer universal](golden-gate/installer/README.ro.md) · [Cum construiești sursele](golden-gate/BUILD-GUIDE.ro.md)

</div>

## Starea proiectului

Golden Gate aduce macOS 27.2.1 pe Mac-uri Intel originale și pe sisteme Hackintosh Intel, cu HAO ca motor comun. Mai jos vezi ce funcționează pe fiecare calculator, ce rămâne și ce poți reproduce din fișierele publice. Ultimele dovezi integrate aici sunt din **12 decembrie 2026**.

[MacBook Pro](#macbookpro91--apple-original) · [Core 2](#core-2-quad-q9300--hackintosh) · [Compilare și folosire](#compilare-și-folosire) · [Installer și actualizări](#installer-și-actualizări)

## MacBookPro9,1 — Apple original

**MacBook Pro 15″ Mid 2012** · Intel HD 4000 · GeForce GT 650M · GMUX

Configurația probată: macOS `26B131`, HAO `e0422273` + L6, hao-patcher `eb2beab7`, OCLP `b36abba`, PSP 2.0.9. Dovada fizică S10 pe `84C69357`, cu K1n, consemnează 68 PASS, 0 FAIL și 0 probe neverificate. [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md)

[Profil hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Registrul MBP9,1](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json)

| Problemă sau funcție | Ce am obținut | Ce mai rămâne | Dovezi |
| :-- | :-- | :-- | :-- |
| **Pornire, login și runtime HAO** | Ecranul negru înainte de login a fost depășit. Sistemul a pornit fizic după reconcilierea runtime-ului, iar comportamentul DYLD al programelor traduse a fost verificat în probele raportate. | Login loop și pachetele de interfețe incomplete mai cer calificare. Proba de boot nu închide recuperarea integrală. | [Dovezi](golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md) · [Registru și probe](golden-gate/build-e/s8-source/STATUS.ro.md) |
| **Dock, Control Center și pictograme** | Indicatorii din Dock și ⌘Tab au revenit. Sliderele, tastatura Fn și pictogramele de baterie, sunet, Wi‑Fi și Bluetooth au fost verificate în probele lor. Resetarea Control Center și indicatorul de rețea folosesc comportamentul nativ. | Urmărim revenirea Dock la margine, căderile sporadice, widgeturile și precizia graficelor bateriei. Suprapunerea pictogramelor rămâne un defect Finder cu ocolire documentată. | [Dovezi](golden-gate/governance/ISSUES.ro.md) · [Registru și probe](golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md) |
| **Finder → Rețea și pictograme** | Intrarea Rețea afișează calculatoarele din rețea. Alexandru a confirmat-o pe 10 decembrie, iar bonul fizic din 11 decembrie o reconfirmă. Pictogramele Finder au trecut proba IconServices. | Latența Finder se urmărește separat. | [Dovezi](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) · [Registru și probe](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) |
| **Meniurile Finder** | MenuGuard a intervenit o dată și nu s-a înregistrat nicio acțiune de meniu eșuată în proba fizică S10. | Urmărim stabilitatea în sesiuni mai lungi. | [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Vremea și WeatherMenu** | Aplicația se deschide, fundalul este animat, mini-harta și harta mare afișează datele, iar precipitațiile trec proba fizică. Revenirea după schimbarea stratului și accesul la WeatherMenu au confirmări proprii. | Păstrăm probele grafice la următoarea schimbare a providerului Metal. | [Dovezi](golden-gate/build-e/s8-source/STATUS.ro.md) |
| **Accelerare grafică, compilator Metal și Kepler** | Accelerarea, transparențele și pâlpâirea pe traseul NVIDIA au probe delimitate. K1n a trecut probele AIR i16 pe Intel HD 4000 și GeForce GT 650M, iar jurnalul sistemului pornit consemnează șase funcții legalizate și zero refuzuri. | Rămân de calificat comutarea GPU pe toate traseele, pauza de compilare la pornire și alte operații MPS. | [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) · [Compilare și reproducere](golden-gate/build-e/s10-source/BUILD.ro.md) |
| **Cameră, autentificare și apeluri** | Camera în Photo Booth și FaceTime funcționează în proba locală, cu indicatorul verde care dispare la ieșire. Dialogul SecurityAgent și apelurile audio au trecut probele lor. | Apelul video FaceTime cu iPhone rămâne limitat de HEVC. | [Dovezi](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md) · [Registru și probe](golden-gate/governance/ISSUES.ro.md) |
| **Partajează, AirDrop și servicii de transfer** | Meniul Partajează afișează destinațiile. AirDrop a trecut în ambele sensuri pe aceeași pornire S10, cu SHA-256 identic pentru fiecare transfer. | Dublura „calculator + persoană” rămâne deschisă. Proba a afișat două intrări pe „Toată lumea” și una pe „Doar contacte”, după repornirea serviciului. | [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **FAT, exFAT, NTFS și EFI** | FAT32 și exFAT au trecut montare, scriere, citire și demontare în proba delimitată. NTFS BOOTCAMP s-a montat automat cu scriere, iar montarea EFI a fost confirmată. | Mai sunt de calificat conectarea și scoaterea dispozitivelor pe configurații diferite. Jurnalul nu califică modificări EFI. | [Dovezi](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) · [Registru și probe](golden-gate/source-closure/ACTIVE-BASELINES.ro.md) |
| **Xcode, Clang, LTO și Python** | ⌘B în Xcode, lansarea uneltelor Xcode, matricea C/C++/Objective‑C/Swift pentru x86_64, arm64 și Universal, LTO autentic și pornirea Python din CLT au rezultate documentate. Dublura Xcode din lista Aplicații a fost eliminată. | Simulatorul și cazurile de identitate a executabilului cer probe separate. | [Dovezi](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) · [Registru și probe](golden-gate/governance/ISSUES.ro.md) |
| **SwiftPM, Preview USDZ și Thunderbolt** | Compilarea din Xcode este disponibilă în proba consemnată. Preview depășește defectul de încărcare HAO și ajunge la randare. | `xcodebuild` pe SwiftPM încă iese cu 74. Preview USDZ are limita Placement heap a GT 650M. Monitorul HDMI prin hub Thunderbolt rămâne de verificat. | [Dovezi](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) · [Registru și probe](golden-gate/governance/ISSUES.ro.md) |
| **Safari, Spotlight, Găsire și jurnale** | Setările Safari se deschid, Spotlight întoarce rezultate în proba delimitată, iar metadatele au îmbunătățit citirea jurnalului. După dezactivarea persistentă a `modelmanagerd` pe sistemul de probă, jurnalul consemnează zero opriri ale serviciului. | Poziția proprie în Găsire rămâne deschisă. `findmylocateagent` a avut 29 de opriri după AOT. Corecția pentru `log stream` este candidat S11/L8 neinstalat. | [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Actualizare, recuperare și reproducere** | Actualizarea pe același build macOS a trecut proba fizică S10. Scripturile tranzacției S10 și ale candidatului S11 au fost regenerate cu SHA-256 identic. | Revenirea la S9 este documentată și încă neprobată fizic. Rămân lacune la intrările Cryptex și la recompilarea independentă a bibliotecilor. | [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) · [Compilare și reproducere](golden-gate/build-e/s10-source/BUILD.ro.md) |

## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q** · Q9300 Penryn · GeForce GTX 780 Ti

Configurația probată: macOS `26B131`, HAO Penryn C2-L1 `a0ce749b`, identitate r5g, donor și KDK Tahoe `25G342`.

[Profil și dovezi Core 2](golden-gate/core2/README.ro.md) · [Registrul public Core 2](golden-gate/core2/CURRENT-STATUS.json) · [Galeria dovezilor](golden-gate/core2/evidence/README.ro.md)

| Problemă sau funcție | Ce am obținut | Ce mai rămâne | Dovezi |
| :-- | :-- | :-- | :-- |
| **Pornire, desktop și profil Penryn** | Golden Gate pornește fizic pe Q9300 fără AVX, SSE4.2 sau POPCNT native. Loginul și desktopul au fost recuperate. Cele 58/58 probe Penryn sunt sub Tahoe. Cel mai recent bon Golden recuperat consemnează 14/14 verificări după pornire. | Mai rămân calificarea completă Golden, pornirea la rece și recuperarea fizică. | [Dovezi](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Registru și probe](golden-gate/core2/README.ro.md) |
| **Instrucțiuni Penryn și atomicitate** | Fallback-ul CRC32C, interdicția de a emite PCMPGTQ pe Q9300, operațiile atomice de 16 octeți și citirea paginilor read-only au trecut probele lor. Compilarea Penryn și protecția ABI pentru legarea cu profil greșit sunt documentate. | Calificarea completă a acestor căi în Golden rămâne distinctă de probele runtime sub Tahoe. | [Registrul probelor Penryn](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **Cache AOT, JIT și performanță** | Compatibilitatea cache-ului cu profilul CPU este controlată. Probele Q9300 au documentat îmbunătățirea perechilor de acces și reducerea rutărilor la interpretor. Statisticile Penryn citesc configurația capturată la pornire. | Măsurarea riscurilor reziduale la citirile de 16 octeți și optimizarea operațiilor pe stivă rămân deschise. | [Registrul probelor Penryn](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **SDK, unelte și probe de laborator** | Shim-ul SDK 26.5 a permis compilarea de laborator. Colectorul, curățarea proceselor copil și normalizarea căilor temporare au probe. Referința ObjC a fost corectată, iar uneltele Xcode, CLT și MacPorts au fost aduse pe țintă. | Cazul AOT `setgid` și unele probe ObjC upstream nu au calificare completă. | [Registrul probelor Penryn](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **Fundația de pornire și intrările installerului** | Donorul ales pentru Golden este Tahoe `25G342`. Citirea de verificare EFI folosește același format înainte și după. Pornirea fizică a fost demonstrată pe P5Q. | Matricea kernel/KC/HaoExec, combinațiile de boot și transferul complet al reparațiilor Kepler pe GK110B cer probe proprii. Detaliile restricționate ale stratului de boot rămân în regimul convenit. | [Registrul probelor Penryn](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **USB, rețea și Wi‑Fi** | USB 2, Ethernet/SSH și Wi‑Fi sunt documentate. Wi‑Fi a revenit cu adaptarea SimpleBCM confirmată de proprietar. | Implementarea SimpleBCM este restricționată. Camera USB are probă separată. | [Dovezi](golden-gate/core2/README.ro.md) · [Registru și probe](golden-gate/core2/CURRENT-STATUS.json) |
| **Coexistență cu Tahoe și stocare** | Golden Gate și Tahoe pornesc de pe același disc prin același OpenCore, din containere APFS distincte. Există o probă anterioară NTFS cu citire și scriere. | FAT/exFAT și confirmarea NTFS după actualizare. Instalarea într-un grup System/Data pe un container APFS existent cere calificare proprie. | [Dovezi](golden-gate/core2/INSTALLATION-LAYOUT.ro.md) · [Registru și probe](golden-gate/core2/CURRENT-STATUS.json) |
| **Safari, JIT și precompilare** | Safari își deschide Configurările și navigarea a trecut proba delimitată. PCQ/Xgc și reutilizarea cache-ului sunt documentate. JIT JSC a fost reactivat, iar OCC are o ocolire confirmată. | Execuția DFG/FTL și stabilitatea GPU pe durată mai lungă, după un eveniment de GPU blocat. | [Dovezi](golden-gate/core2/CURRENT-STATUS.json) · [Registru și probe](golden-gate/core2/archive/source-review/R6.2-R7-recovery/README.ro.md) |
| **Metal, Vremea și imaginea camerei** | Desktopul și accelerarea grafică sunt raportate. Vremea și Photo Booth au rămas pornite în fereastra de 60 de secunde, fără căderile urmărite. | Fundalul dinamic Vremea, imaginea reală a camerei, intrinsecii AIR i16 și calificarea grafică mai largă. Preview USDZ întâlnește limita Placement heap Kepler. | [Dovezi](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Registru și probe](golden-gate/core2/CURRENT-STATUS.json) |
| **Unelte de dezvoltare, Xcode și MacPorts** | `xcrun` și `clang` au probe. Swift a fost compilat din Xcode după login în proba AppKit. Relocarea Xcode are bon 11/0, iar contul de serviciu MacPorts a fost reparat. | SwiftPM `xcodebuild` încă întoarce 74. Reproducerea exactă a lansatorului original și verificarea elementului din Dock rămân deschise. | [Dovezi](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Registru și probe](golden-gate/core2/BUILD.ro.md) |
| **Spotlight, AirDrop și servicii de sistem** | CoreWiFi/CoreSpotlight au fost consemnate în inventarul pornit. Mesajul dyld ENOENT a dispărut în proba după restart. Întârzierea unui meniu a fost atribuită unei aplicații terțe. | AirDrop, Find My, blocarea Terminal și integrarea ARM64 rămasă. Pentru căderea la Elemente de conectare mai lipsește bonul original. | [Dovezi](golden-gate/core2/CURRENT-STATUS.json) |
| **Actualizare HAO și revenire** | Runtime-ul, identitatea și cache-ul revizuit au fost instalate și verificate după pornire peste aceeași versiune macOS. | Revenirea completă nu are probă fizică, iar C2-L3, actualizarea automată HAO prin internet și OTA macOS rămân de calificat. | [Dovezi](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Registru și probe](golden-gate/installer/README.ro.md) |

## Compilare și folosire

Pornește de la [ghidul de pregătire a gazdei](golden-gate/BUILD-GUIDE.ro.md). Alege componenta și configurația potrivită, verifică intrările și hash-urile, apoi compilează într-un director separat. Ghidurile indică unde există o probă de folosire sau o procedură de revenire. Intrările neredistribuibile sau încă lipsă sunt semnalate la componenta afectată.

| Componentă | Ce poate face un terț | Fișiere și instrucțiuni |
| :-- | :-- | :-- |
| **HAO L6 · MacBook Pro** | Arbore sursă reprodus independent. Contractul de construire și binarul public sunt disponibile. Recompilarea independentă a binarului pe macOS rămâne deschisă. | [Compilare și verificare](golden-gate/build-e/s8-source/STATUS.ro.md) · [Fișiere și verificări](golden-gate/build-e/s8-source/artifacts/INDEX.json) |
| **Bibliotecile MacBook Pro** | Șapte binare Golden Gate cu amprente și proveniență, inclusiv L6, identitate, adaptor și framebuffer Kepler, lowerer, ingress și ObjC gap. Contractele indică intrările, probele și revenirea. Unele intrări Cryptex rămân de recuperat. | [Compilare și verificare](golden-gate/build-e/s8-source/RECONSTRUIRE/CONTRACTE.md) · [Fișiere și verificări](golden-gate/build-e/s8-source/artifacts/MANIFEST-BINARE.md) · [Revenire](golden-gate/build-e/s8-source/RECONSTRUIRE/35-rollback/ROLLBACK.md) |
| **Kepler K1n · AIR i16** | Sursele și bonul K1n acoperă compilația și probele pe ambele GPU. Ghidul enumeră dependențele preluate din predările anterioare și modul de verificare a binarului. | [Compilare și reproducere](golden-gate/build-e/s10-source/BUILD.ro.md) · [Dovezi S10](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **MenuGuard K1m și r5i** | Cele trei scripturi S9 se pot regenera din checkout. Pentru cele două biblioteci mai trebuie sursa finală și bonurile de construire din Delta S9. | [Compilare și verificare](golden-gate/build-e/s9-source/BUILD.ro.md) · [Fișiere și verificări](golden-gate/build-e/s9-source/STATUS.ro.md) |
| **HAO Penryn / C2-L1** | Ghid cu revizia upstream, seria de patch-uri, profilul procesorului, SDK-ul și comenzile de compilare. Bonurile originale arată aplicarea și verificarea. Reproducerea independentă completă și revenirea fizică rămân deschise. | [Compilare și verificare](golden-gate/core2/BUILD.ro.md) · [Fișiere și verificări](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) |
| **Componente Core 2** | Comenzi și contracte pentru PCQ, Xgc, JSC, framebuffer, CoreWiFi și CoreSpotlight. Ghidul identifică intrările lipsă și restricțiile pentru SimpleBCM și fișierele Apple. | [Compilare și verificare](golden-gate/core2/BUILD.ro.md) · [Fișiere și verificări](golden-gate/core2/archive/source-review/R6-R122/R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) · [Revenire](golden-gate/core2/SOURCE-STATUS.ro.md) |

## Installer și actualizări

Actualizarea punctuală HAO are probe fizice pe ambele platforme, pe același build macOS. Actualizarea online nativă între două builduri Golden, instalarea într-un grup APFS comun și revenirea integrală System/Data/Preboot rămân de calificat.

[Proiectul installerului](golden-gate/installer/README.ro.md) · [Foaia de parcurs](golden-gate/governance/ROADMAP.ro.md) · [Pachete hardware](golden-gate/hardware-profiles/packages/README.ro.md)

## Istoric și dovezi tehnice

<details>
<summary>Capturi de pe cele două calculatoare</summary>

![Desktop MacBookPro9,1, captură de referință](golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp)

![Primul desktop Core 2 Q9300 și GTX 780 Ti](golden-gate/images/core2/core2-first-desktop-20261209-185259.webp)

</details>

[Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Cronologia Core 2](golden-gate/core2/CHRONOLOGY.ro.md) · [Galeria hardware](golden-gate/GALLERY.ro.md) · [Indexul tehnic](golden-gate/TECHNICAL-INDEX.ro.md) · [Completarea surselor](golden-gate/source-closure/README.ro.md)

## Oamenii din spatele Golden Gate

| Contributor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Autor HAO original și fundația proiectului | [HAO Patcher](https://github.com/lythka/hao-patcher) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Creatorul Golden Gate, proprietar, strategie și validare hardware fizică | [Site oficial](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | Coordonare AI, arhitectură, cercetare tehnică, audit și documentare | [Site oficial](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | Inginer AI de implementare, diagnostic, cod și calificare | [Site oficial](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Asistență anterioară de implementare și inginerie | [Site oficial](https://openai.com) |

### Cercetători independenți și contribuții tehnice

| Contributor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | Cercetare X299, grafică Radeon și compatibilitate | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Cercetare Hackintosh, ABI Swift și integrare sistemică | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Cercetare Intel Iris Xe și Dell Vostro | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Cercetare grafică și Liquid Glass | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Cercetare compatibilitate Xcode Intel | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Cercetare Intel Iris Xe și Hackintosh | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Cercetare Golden Gate Intel nativ și Recovery | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Cercetare Wi-Fi Broadcom și audio nativ | [SimpleBCM](https://github.com/laobamac/SimpleBCM) · [SimpleHDA](https://github.com/laobamac/SimpleHDA) |

Atribuirea distinge lucrările originale, contribuțiile adoptate și referințele de cercetare; nu implică preluarea codului, susținere oficială sau calificare pe hardware-ul nostru.

### Fundații și dependențe open-source

| Autor / proiect | Material |
|:--|:--|
| [Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher) | OpenCore Legacy Patcher |
| [Acidanthera](https://github.com/acidanthera) | OpenCore / Lilu / MacKernelSDK |
| [macFUSE](https://github.com/macfuse/macfuse) | macFUSE |
| [NTFS-3G](https://github.com/tuxera/ntfs-3g) | NTFS-3G |
| [MacPorts](https://github.com/macports) | MacPorts |
| [Swift Build](https://github.com/swiftlang/swift-build) | Swift Build |

[Registrul contribuțiilor](golden-gate/governance/EXTERNAL-RESEARCH.ro.md) · [Licențe și notificări](golden-gate/LEGAL.ro.md)

## Utilizare, distribuire și permisiuni comerciale

Golden Gate încurajează utilizarea personală, educația, cercetarea independentă și distribuirea cunoștințelor. Pentru materialele proprii Golden Gate desemnate explicit necomerciale, revânzarea, redistribuirea comercială și integrarea în produse comerciale necesită acord scris prealabil de la [StefanAlMare](https://github.com/StefanAlMare). Drepturile deja acordate prin MIT și licențele terțe rămân neschimbate.

[Condiții de utilizare și distribuire](golden-gate/USE-AND-SHARING.ro.md) · [MIT](LICENSE) · [Notices](NOTICE.md)

Dezvoltarea asistată de AI respectă condițiile serviciilor aplicabile: [Condiții OpenAI Europa](https://openai.com/policies/eu-terms-of-use/) și [Condiții Anthropic](https://www.anthropic.com/legal/consumer-terms). Aceste condiții nu înlocuiesc licențele software.

---
<div align="center">
<strong>Golden Gate — construit pe HAO, pentru a evolua.</strong><br/>
<sub>Cercetare independentă experimentală. Fără afiliere Apple. Nu distribuim software Apple proprietar, imagini macOS, configurații EFI sau implementarea SimpleBCM.</sub>
</div>
