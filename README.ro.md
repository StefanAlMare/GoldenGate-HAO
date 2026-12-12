<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="100%" alt="Golden Gate — HAO. Un nou viitor pentru Mac-urile Intel" />

**Un proiect independent de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao-patcher).**

[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Installer universal](golden-gate/installer/README.ro.md) · [Cum construiești sursele](golden-gate/BUILD-GUIDE.ro.md)

</div>

## Starea proiectului

**O nouă viață pentru calculatoarele Intel.** Golden Gate dezvoltă compatibilitatea macOS 27.2.1 pe hardware Apple original și Hackintosh, cu HAO ca motor comun. Două calculatoare reale au ajuns la desktop; reparăm funcțiile sistemului, publicăm sursele eligibile și documentăm pașii pentru ca alți utilizatori să poată reproduce rezultatele.

[MacBook Pro](#macbookpro91--apple-original) · [Core 2](#core-2-quad-q9300--hackintosh) · [Compilare și folosire](#compilare-și-folosire) · [Installer și actualizări](#installer-și-actualizări)

**Stare documentată la 12 decembrie 2026.** Rezultatele se referă la configurațiile de mai jos și la probele lor. Proiect experimental, nu distribuție macOS și nu installer universal lansat.

## MacBookPro9,1 — Apple original

**MacBook Pro 15″ Mid 2012** · Intel Core i7 · Intel HD 4000 + GeForce GT 650M · macOS 27.2.1

MacBook-ul de referință pornește fizic, ajunge la desktop și oferă funcții de zi cu zi, inclusiv Vremea completă și transfer AirDrop în ambele sensuri. [Starea tehnică și dovezile actuale](golden-gate/build-e/s10-source/STATUS.ro.md) · [Profil hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md)

| Funcție | Ce am realizat | Ce mai avem de făcut | Soluții și dovezi |
| :-- | :-- | :-- | :-- |
| **Pornire și autentificare** | Mac-ul pornește și ajunge la desktop. Am depășit ecranul negru. | Stabilitatea pe termen lung și recuperarea integrală. | [Runtime și compilare](golden-gate/build-e/s8-source/STATUS.ro.md) · [Dovada actuală](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Grafică și monitoare** | Accelerare Intel și NVIDIA; biblioteca grafică a fost recompilată din sursele publice cu rezultat identic. | Comutarea GPU și unele operații grafice complexe. | [Surse, compilare și probă](golden-gate/build-e/s10-source/BUILD.ro.md) · [Binar](golden-gate/build-e/s10-source/artifacts/libGGKeplerFramebuffer-K1n.dylib) |
| **Dock, pictograme și Centru de control** | Pictogramele, comenzile tastaturii și indicatorii de sunet și baterie au revenit. | Defecte reziduale la Dock, widgeturi și aranjarea pictogramelor. | [Compilare grafică](golden-gate/build-e/r4-source/BUILD.ro.md) · [Probe și probleme rămase](golden-gate/governance/ISSUES.ro.md) |
| **Wi-Fi și Bluetooth** | Wi-Fi și Bluetooth funcționează cu placa Broadcom montată pe acest Mac. | Alte plăci cer probe proprii; implementarea SimpleBCM nu este distribuită. | [Hardware și driver necesar](golden-gate/build-e/s8-source/RECONSTRUIRE/50-modul-wifi-separat/MODUL-WIFI.md) |
| **Finder și rețeaua locală** | Afișarea calculatoarelor din rețea și pictogramele au revenit; meniurile au trecut ultima probă fizică. | Latența ocazională și regresiile pe termen lung. Reparația meniurilor se poate recompila cu rezultat identic. | [Sursă și compilare](golden-gate/build-e/s10-source/BUILD.ro.md) · [Dovadă](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Vremea** | Fundalul animat, harta mică, harta mare și precipitațiile dinamice funcționează. | Revalidare la modificarea motorului grafic. | [Compilare grafică](golden-gate/build-e/s10-source/BUILD.ro.md) · [Dovezi fizice](golden-gate/build-e/s8-source/STATUS.ro.md) |
| **AirDrop și Partajează** | Trimiterea și primirea fișierelor funcționează; conținutul a fost verificat în ambele sensuri. | În ultima probă documentată rămâne dublura calculator/persoană. | [Instrucțiuni și probe](golden-gate/source-closure/FUNCTIONAL-REPRODUCTION.ro.md) · [Dovezi transfer](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Cameră, sunet și FaceTime** | Camera locală, dialogul de autentificare și apelurile audio funcționează în probele lor. | Apelul video FaceTime cu iPhone rămâne limitat. | [Surse și probe](golden-gate/build-e/s3-k1g-source/README.ro.md) |
| **Safari și Spotlight** | Configurările Safari se deschid; Spotlight afișează rezultate în probele efectuate. | Localizarea în Găsire și stabilitatea serviciilor de sistem. | [Probleme și reparații](golden-gate/governance/ISSUES.ro.md) · [Limite actuale](golden-gate/build-e/s10-source/STATUS.ro.md) |
| **Stocare și sisteme de fișiere** | FAT32, exFAT, NTFS cu citire/scriere și montarea EFI au trecut probele delimitate. | Verificarea pe mai multe dispozitive și configurații. | [Surse și contracte de instalare](golden-gate/build-e/r4-source/README.ro.md) · [Dovadă](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) |
| **Xcode și unelte de dezvoltare** | Compilarea din Xcode, C/C++/Objective-C/Swift, LTO și Python au probe documentate. | Compilarea SwiftPM din linia de comandă și simulatorul. | [Ghid de compilare](golden-gate/BUILD-GUIDE.ro.md) · [Probe și limite](golden-gate/governance/ISSUES.ro.md) |
| **Thunderbolt și previzualizări 3D** | Au fost observate funcționarea afișajului extern și progrese la randarea previzualizărilor 3D. | HDMI prin hub Thunderbolt și limita de memorie Kepler la USDZ. | [Probe și limitări](golden-gate/governance/ISSUES.ro.md) |

## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q** · Intel Core 2 Quad Q9300 · GeForce GTX 780 Ti · macOS 27.2.1

Am adus Golden Gate pe un PC din generația Core 2, cu un procesor fără AVX. Sistemul pornește lângă Tahoe de pe același disc, fără restaurarea întregului disc. [Starea actuală și dovezi](golden-gate/core2/r6h-source/STATUS.ro.md) · [Configurație](golden-gate/core2/README.ro.md)

| Funcție | Ce am realizat | Ce mai avem de făcut | Soluții și dovezi |
| :-- | :-- | :-- | :-- |
| **Pornire și desktop** | Golden pornește pe Q9300 și ajunge la autentificare și desktop. | Pornirea la rece, stabilitatea integrală și recuperarea fizică. | [Dovadă fizică](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Compilare runtime](golden-gate/core2/BUILD.ro.md) |
| **Compatibilitate procesor vechi** | Profil HAO dedicat Penryn. Runtime-ul actual este confirmat pe Golden; sursele au fost reconstruite și compilate. | Binarul recompilat diferă prin metadate; echivalența funcțională și reproducerea identică rămân de demonstrat. | [Patch-uri și compilare](golden-gate/core2/r6h-source/BUILD.ro.md) · [Comparație binară](golden-gate/core2/r6h-source/C2-L6-BINARY-COMPARISON.json) |
| **Grafică** | Desktopul și accelerarea sunt raportate; biblioteca grafică a fost recompilată identic. Dalele hărții Vremea sunt vizibile. | Probe grafice de durată, Vremea dinamică și imaginea camerei. | [Surse și compilare](golden-gate/core2/r6h-source/BUILD.ro.md) · [Dovezi și limite](golden-gate/core2/r6h-source/STATUS.ro.md) |
| **USB și Ethernet** | USB 2 și rețeaua prin cablu/SSH funcționează în configurația raportată. | Funcționarea USB 1.1 după aplicarea corecției și alte probe; EFI specific platformei. | [Hardware și dovezi](golden-gate/core2/README.ro.md) |
| **Wi-Fi** | Wi-Fi recuperat pe placa Broadcom cu SimpleBCM. | Driverul adaptat și configurația EFI nu sunt distribuite. | [Hardware și driver necesar](golden-gate/hardware-profiles/packages/network/broadcom-wifi/PACKAGE.json) |
| **Safari și răspunsul sistemului** | Configurările și navigarea Safari au fost recuperate în probe delimitate; motorul JavaScript reactivat. | Execuția JavaScript avansată și stabilitatea grafică de durată. | [Compilarea componentelor](golden-gate/core2/BUILD.ro.md) · [Probe](golden-gate/core2/CURRENT-STATUS.json) |
| **Stocare și coexistență Tahoe** | Golden și Tahoe pornesc de pe același disc prin același OpenCore, în containere APFS distincte. Există probă anterioară NTFS cu citire/scriere. | FAT/exFAT, reverificarea NTFS și instalarea într-un container comun. | [Schema de instalare](golden-gate/core2/INSTALLATION-LAYOUT.ro.md) · [Starea actuală](golden-gate/core2/CURRENT-STATUS.json) |
| **Xcode și unelte de dezvoltare** | Xcode, Clang și Swift au probe reușite; ultima calificare Swift izolată nu are eșecuri. Contul de serviciu MacPorts a fost reparat. | Compilarea SwiftPM din linia de comandă și reproducerea exactă a lansatorului. | [Instrucțiuni de compilare](golden-gate/core2/BUILD.ro.md) · [Probele actuale](golden-gate/core2/r6h-source/READBACK.json) |
| **Spotlight și servicii de sistem** | Compatibilitatea CoreWiFi/CoreSpotlight recuperată în domeniul raportat; mesajul de pornire eliminat. | AirDrop, Găsire, blocarea Terminal și integrarea ARM64 rămasă. | [Surse și probe](golden-gate/core2/BUILD.ro.md) · [Probleme deschise](golden-gate/core2/CURRENT-STATUS.json) |

## Compilare și folosire

**Vrei să încerci o soluție pe calculatorul tău?** Identifică hardware-ul real, selectează funcția din tabele și urmează ghidul de compilare. Verifică dependențele și rezultatul înainte de orice instalare. Reparațiile validate pe un calculator nu sunt automat validate pe celălalt.

| De unde începi | Ce găsești |
| :-- | :-- |
| [Pregătirea calculatorului de compilare](golden-gate/BUILD-GUIDE.ro.md) | Unelte, comenzi, intrări, verificare și condiții de folosire. |
| [MacBook Pro — surse și artefacte](golden-gate/build-e/s8-source/STATUS.ro.md) · [Grafică și actualizări](golden-gate/build-e/s10-source/BUILD.ro.md) | Cod, contracte de compilare, binare eligibile, probe și revenire. |
| [Core 2 — surse și compilare actuală](golden-gate/core2/r6h-source/BUILD.ro.md) | Patch-uri pentru Penryn și modulele platformei, în ordinea documentată. |
| [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Reproductibilitate](golden-gate/source-closure/README.ro.md) | Compatibilitate demonstrată, materiale lipsă și restricții. |

**Progresul reproducerii:** bibliotecile grafice actuale ale ambelor platforme au fost recompilate bit cu bit. Runtime-ul Core 2 și bibliotecile de identitate compilează, dar reproducerea binară identică și validarea funcțională a noilor binare rămân deschise. Revenirea fizică integrală nu este încă demonstrată. Unele intrări lipsesc sau au restricții de distribuire.

[Reproducere pe funcții — surse, compilare, probe și revenire](golden-gate/source-closure/FUNCTIONAL-REPRODUCTION.ro.md) · [Auditul integral și materialele rămase](golden-gate/source-closure/GLOBAL-AUDIT.ro.md). Nu instala scripturi istorice pe un sistem funcțional.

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
| **[Codex · OpenAI](https://openai.com)** | Asistență de inginerie și administrare tehnică a publicării | [Site oficial](https://openai.com) |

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
