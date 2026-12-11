<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="100%" alt="Golden Gate — HAO. Un nou viitor pentru Mac-urile Intel" />

**Un proiect independent de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao-patcher).**

[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Installer universal](golden-gate/installer/README.ro.md) · [Cum construiești sursele](golden-gate/BUILD-GUIDE.ro.md)

**macOS 27.2.1 · Dezvoltare pe Intel fizic · 11 decembrie 2026**

</div>

## Progres recent · 11 decembrie 2026

| Platformă | Progres | Ce urmează |
| :-- | :-- | :-- |
| **MacBookPro9,1** · Apple original | **S8:** Vremea trece probele pentru fundal animat, hărți și precipitații. Recepția AirDrop a trecut cu sume de control identice. **S9:** instalarea a trecut verificările de tranzacție. | Publicarea probelor S9 după pornire pentru Finder și AirDrop în ambele sensuri. Rezolvarea opririlor Find My și modelmanagerd provocate de limita de memorie și calificarea recuperării complete. |
| **Core 2 Quad Q9300** · Hackintosh | Golden Gate pornește pe ASUS P5Q cu GTX 780 Ti. Golden Gate și Tahoe pornesc prin același OpenCore din containere APFS distincte. Au fost recuperate bonurile originale de test și compilare Core 2 R4. | Calificarea camerei, AirDrop, vremii dinamice, graficii și recuperării. Compilarea SwiftPM prin Xcode încă se oprește cu codul 74. |

[Surse și dovezi MacBook Pro](golden-gate/build-e/s8-source/00-INDEX.md) · [Surse și dovezi Core 2](golden-gate/core2/README.ro.md) · [Cum compilezi](golden-gate/BUILD-GUIDE.ro.md)

**Installer și actualizări.** Am testat o actualizare punctuală a runtime-ului HAO. Actualizarea online nativă a macOS și recuperarea integrală System/Data/Preboot rămân de calificat fizic. [Starea installerului și criteriile de acceptanță](golden-gate/installer/README.ro.md)

<!-- GG:FEATURED:CORE2:START -->
## Golden Gate ajunge pe Core 2 — prima pornire fizică

<img src="golden-gate/images/project/core2-milestone-20261209-ro.svg" width="100%" alt="Golden Gate pe Core 2 Quad Q9300: desktop, login, grafică și USB 2" />

**9 decembrie 2026.** Golden Gate a pornit pe ASUS P5Q cu Intel Core 2 Quad Q9300 și NVIDIA GeForce GTX 780 Ti, fără AVX, SSE4.2 sau POPCNT native. Proprietarul confirmă pornirea fizică, iar predarea raportează desktop și accelerare grafică. Profilul Penryn face parte din motorul comun HAO; cele 58/58 probe runtime au fost efectuate sub Tahoe, nu constituie acceptanță integrală Golden.

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în propriul container APFS, lângă instalarea macOS Tahoe existentă pe același disc fizic — fără ștergerea sau restaurarea întregului disc. Verificările de instalare au raportat conservarea celorlalte partiții. Proprietarul confirmă că ambele instalații macOS pornesc prin același OpenCore. Este o realizare fizică la nivel de partiție; instalarea într-un grup System/Data separat în interiorul unui container APFS deja partajat rămâne un obiectiv distinct.

<div align="center">
<a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Golden Gate 27.2.1 pe Q9300 și GTX 780 Ti — captură autentică" /></a>
<sub>Prima captură autentică a desktopului Core 2, 9 decembrie 2026, 18:52:59 EET. MacCPUID, Hackintool, AppleMonitorCenter și About This Hack afișează Q9300/Penryn, GTX 780 Ti, macOS 27.2.1 (26B131) și SMBIOS-ul declarat MacPro7,1. Doar numele gazdei a fost mascat. Nu este un benchmark de performanță.</sub>
</div>

[Instalare pe partiție și OpenCore comun](golden-gate/core2/INSTALLATION-LAYOUT.ro.md) · [Dovezi vizuale](golden-gate/core2/evidence/README.ro.md)

[Realizarea Core 2, sursele și dovezile](golden-gate/core2/README.ro.md)
<!-- GG:FEATURED:CORE2:END -->

Am inițiat Golden Gate pentru a oferi calculatoarelor Intel un viitor dincolo de suportul lor macOS original — nu doar să pornească, ci să fie utile, fiabile și capabile să evolueze. Obiectivul nostru este o arhitectură HAO comună, adaptată hardware, pentru Mac-uri Apple originale și sisteme Hackintosh Intel.

<!-- GG:LATEST:START -->
## Arhivă · MacBook Pro și recuperarea surselor

<details>
<summary>Rezultatele anterioare și recuperarea surselor</summary>

<img src="golden-gate/images/project/milestone-20261210-mbp91-ro.svg" width="100%" alt="S3 23/0/2; K1g neacceptat" />

S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED în testul fizic raportat. CMIO și indicatorul verde al camerei recuperate; zero căderi compilator Metal, WindowServer sau WallpaperAgent în fereastra observată. Finder Rețea a reapărut fără patch dedicat. K1g este instalat, dar neacceptat: fundalul dinamic Vremea lipsește (17:15); blocaj raportat în metadatele compilatorului GeForce. USDZ rămâne blocat de limita hardware Placement heap GT 650M; AirDrop, verificările punctuale de autentificare/servicii și recuperarea coerentă rămân deschise.

[Checkpoint fizic](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md) · [Predare surse și lacune](golden-gate/build-e/s3-k1g-source/README.ro.md) · [R6E](golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md)

**11 decembrie — observație ulterioară a proprietarului (MBP9,1):** Vremea este confirmată funcțională în domeniul observat: fundal dinamic, mini-hartă, hartă mare și precipitații dinamice. AirDrop transmite; recepția rămâne deschisă. Delta exactă instalată ulterior (snapshot/runtime/rețete) și dovezile de sursă/compilare/rollback nu au fost încă primite. Observația nu promovează K1g sau S4 drept release acceptat. Consultă [bazele funcționale actuale](golden-gate/source-closure/ACTIVE-BASELINES.ro.md).

R1: 1.161/1.161 SHA-256 verificate; toți cei 1.162 membri clasificați (296 reprezentați prin fișiere exacte sau aliasuri, 866 păstrați pentru revizuire). Completarea integrală a surselor rămâne deschisă. [Inventar R1](golden-gate/build-e/s3-k1g-source/R1-ARCHIVE-RECONCILIATION.tsv) · [Cum compilezi S3/K1g](golden-gate/build-e/s3-k1g-source/BUILD.ro.md) · [S4 candidat: surse și compilare](golden-gate/build-e/s4-source/BUILD.ro.md).

**11 decembrie — reproductibilitatea surselor:** sursa urmărită Swift Build Core2 verificată 1.310/1.310 față de upstream oficial; bonul istoric MBP de compilare nativă identifică același commit și șapte dependențe rezolvate. Contractul de compilare/linkare și șablonul launchd NTFS R3 localizate în sursele existente. Binarele instalate exacte și închiderea integrală a surselor rămân deschise. [Dovezi și lacune restante](golden-gate/source-closure/README.ro.md) · [Audit contracte](golden-gate/source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json).

**11 decembrie — reproducere sursă ORIENT:** ambele definiții istorice min/fam regenerate independent bit-identic (2/2 unități și 2/2 definiții integrale); familia concordă exact cu R4 publicat. [Audit](golden-gate/source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json) · [Utilitar exclusiv reproducere sursă](golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py). Fără acceptanță fizică nouă.

**11 decembrie — predare surse MBP9,1 R1:** 122/122 checksum-uri, 120/120 materiale reconciliate, 100 reprezentări publice și 20 jurnale brute păstrate privat. Reconstituire surse istorice RT4–RT4.4 verificată 5/5; contracte Login ABI și SkyLight link-only, șabloane NTFS recuperate. [Predare și lacune restante](golden-gate/source-closure/recovery-20261211-mbp91-r1/README.ro.md) · [Registru central](golden-gate/source-closure/README.ro.md). Fără acceptanță fizică nouă sau release installer.

**11 decembrie — delta surse MBP91:** 142/142 checksum-uri, 140/140 rânduri manifest; 120 materiale anterioare neschimbate, 20 suplimentare auditate. Cinci surse lowerer verificate față de payload-ul istoric; reconstruire binară exactă raportată de Claude, bon brut și build macOS independent restante. Swift Build 78bee270 este prefix digest binar, nu revizie Git. Sursele istorice migrare toolchain/LD recuperate. [Audit și limite](golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/README.ro.md).

**11 decembrie — bonuri originale Core 2 R4 recuperate:** [Audit surse și bonuri](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Inventar](golden-gate/core2/archive/source-review/R4-recovery-20261211/INTAKE.json). GG-C2-70 PASS; GG-C2-71 14/0; serie exactă ordonată 14 patch-uri C2-L1 și log compilare; flag-uri originale PCQ/Xgc; lock Swift Build original și log build reușit. GG-C2-81 final 3/0 pentru AppKit (SwiftPM xcodebuild rc74 deschis); mutare Xcode 11/0. Numărătorile R163 neschimbate. GG-C2-68 fără rezultate; rollback fizic neexecutat. Fără calificare fizică nouă.
</details>
<!-- GG:LATEST:END -->

## 01 — Hardware Apple original

<table>
<tr><td width="43%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Captură fizică istorică MacBookPro9,1" /></a><br/><sub>Captură reală, 20 noiembrie 2026. Nu este prezentată ca rezultat actual.</sub></td><td valign="top"><h3>MacBook Pro (15-inch, Mid 2012)</h3><strong>MacBookPro9,1</strong><br/>Intel Core i7 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/>Prima platformă fizică de referință. Calificare distinctă pentru fiecare calculator.<br/><br/><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md">Profil hardware și dovezi</a><br/><a href="golden-gate/GALLERY.ro.md">Galerie foto autentică</a></td></tr>
</table>

## De la primul boot la utilizare

<img src="golden-gate/images/project/build-journey-ro.svg" width="100%" alt="Evoluția A–E: obstacole, reparații și restanțe" />

Fiecare etapă păstrează problemele, reparațiile și rezultatele negative în contextul lor cronologic. Traiectoria este calitativă, nu un procent de compatibilitate.

[Build A](golden-gate/ISTORIC-A-B.md) · [Build B](golden-gate/REGISTRU-TEHNIC-B.md) · [Build C](golden-gate/build-c/README.ro.md) · [Build D](golden-gate/build-e/CHRONOLOGY.ro.md) · [Build E](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md) · [Istoricul complet](golden-gate/PROJECT-JOURNEY.ro.md)

## Starea R6E · 9 decembrie

Situația istorică a validării pe MacBook Pro.

<img src="golden-gate/images/project/status-working-ro.svg" width="100%" alt="Funcționalități fizice demonstrate" />

<img src="golden-gate/images/project/status-remaining-ro.svg" width="100%" alt="Cercetări și calificări restante" />

**Comunicații:** apelurile telefonice prin iPhone funcționează, conform proprietarului. FaceTime video rămâne limitat de HEVC. **Stocare:** FAT/exFAT folosesc drivere native; NTFS BOOTCAMP folosește macFUSE 5.5.0 prin OpenCore controlat de proprietar și NTFS-3G. Hot-plug/Eject și recuperarea completă rămân de calificat.

[Registrul complet](golden-gate/governance/ISSUES.ro.md) · [Cercetare curentă](golden-gate/build-e/r6e-source/RESEARCH.ro.md)

## 02 — Hackintosh Intel Core 2

**ASUS P5Q · Core 2 Quad Q9300 · 8 GB DDR2 · GTX 780 Ti (Kepler).** A doua traiectorie fizică a proiectului, cu un profil CPU autentic fără AVX, nu o copie a calificării MacBook-ului.

<img src="golden-gate/images/project/core2-journey-ro.svg" width="100%" alt="Evoluția Core 2 până la 10 decembrie: runtime, desktop, Wi-Fi, Safari, Metal, JIT și unelte" />

| Funcționează în domeniul raportat | Rămâne de calificat |
|:--|:--|
| Boot, login, desktop, accelerare grafică raportată; USB 2, Ethernet/SSH | Calificare grafică integrală și recuperare |
| Wi-Fi recuperat cu SimpleBCM; NTFS read-write demonstrat anterior | FAT/exFAT, cameră USB; confirmare RW după upgrade |
| Safari navigare recuperată delimitat; bonuri R6.2 recuperate; JIT reactivat | Un eveniment GPU-unresponsive; DFG/FTL și reutilizare generală Metal |
| CoreWiFi/CoreSpotlight restaurate; compilare Swift în Xcode după login raportată în R163 | Bonuri toolchain; SwiftPM xcodebuild, integrare ARM64, Find My |
| R6G/C2-L1 raportate instalate; R163: 23 ID-uri active/integrate din 30 istorice | R6H/C2-L3 candidat; camera, AirDrop, Vremea dinamică și recuperare |

**10 decembrie — Core 2 R6/R6.1 (R122).** [Dosarul surselor și dovezilor](golden-gate/core2/archive/source-review/R6-R122/README.ro.md) · [Matricea afirmație–fișiere](golden-gate/core2/archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Checkpoint istoric, completat de recuperarea R6.2 și de R7/R163. Nu publicăm EFI sau implementarea SimpleBCM.

**10 decembrie — R7 / R163:** R6G este raportat instalat și verificat pe Core 2. Calificarea privată C2-L1 18/0/1 este documentată; verificarea R6G 14/0 este raportată. Registrul ulterior R163 consemnează compilare Swift în Xcode după login; recuperarea din 11 decembrie include bonurile originale aplicare/verificare R6G; intrările exacte Swift Build și dovezile funcțiilor restante necesită reconciliere. Imaginea camerei, AirDrop, Find My, fundalul dinamic Vremea, DFG/FTL și recuperarea rămân necalificate. R6H/C2-L3 este candidat, nu release instalat. [Dosarul recuperat](golden-gate/core2/archive/source-review/R6.2-R7-recovery/README.ro.md).

Sistem experimental. Nu declarăm un installer general sau reproducerea integrală a tuturor binarelor. [Profil, cronologie, surse și dovezi](golden-gate/core2/README.ro.md) · [Verificarea surselor Penryn](golden-gate/core2/SOURCE-STATUS.ro.md). · [Cum compilezi Core 2](golden-gate/core2/BUILD.ro.md).

## Un HAO. Multe calculatoare Intel.

<img src="golden-gate/images/project/hardware-architecture-ro.svg" width="100%" alt="Nucleu HAO comun și module hardware" />

Păstrăm intrările originale macOS, OCLP și PatcherSupportPkg și preferăm reparațiile sistemice HAO; OpenCore/EFI rămâne stratul de pornire controlat de proprietar. Excepțiile Apple sunt individual aprobate și documentate. Selectăm modulele după CPU, GPU, conectivitate și topologie reală. Nu întreținem un HAO diferit pentru fiecare calculator. Traiectoriile MacBookPro9,1 și Core 2 sunt publicate separat; platformele viitoare urmează aceeași regulă, după sincronizarea dovezilor cu responsabilul fiecăreia.

[Pachete sursă modulare — CPU, GPU, conectivitate și platforme](golden-gate/hardware-profiles/packages/README.ro.md)

## Proiectul installerului universal

<img src="golden-gate/images/project/installer-vision-ro.svg" width="100%" alt="Installer USB, APFS, actualizări HAO și macOS" />

Obiectivul este un installer USB care asamblează direct o instalație curată, inclusiv într-un grup APFS separat lângă Tahoe, fără clonarea unui disc experimental. Actualizarea independentă HAO și viitoarele upgrade-uri macOS trebuie să conserve datele și să aibă recuperare verificată. Sunt obiective în dezvoltare, nu funcționalități universale lansate.

[Proiect installer](golden-gate/installer/README.ro.md) · [Arhitectură](golden-gate/governance/ARCHITECTURE.ro.md) · [Roadmap](golden-gate/governance/ROADMAP.ro.md)

## Explorează. Reproduce. Contribuie.

| Document | Conținut |
|:--|:--|
| [Surse și dovezi MacBook Pro S8](golden-gate/build-e/s8-source/00-INDEX.md) | Arhivă de surse, referințe de compilare, teste și integritate |
| [Completarea surselor](golden-gate/source-closure/README.ro.md) | Inventarul recuperării și lipsurile exacte de dependențe |
| [Bazele funcționale actuale](golden-gate/source-closure/ACTIVE-BASELINES.ro.md) | Stare instalată/acceptată per platformă și lacune de construire/calificare |
| [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) | Profile individuale și compatibilitate bazată pe dovezi |
| [Index tehnic](golden-gate/TECHNICAL-INDEX.ro.md) | Cronologie, familii patch-uri și probleme |
| [Galerie](golden-gate/GALLERY.ro.md) | Capturi fizice istorice autentice |

Sursele, rezultatele negative și golurile de reproducere rămân publice. Arhiva nu este un pachet instalabil; nu rula scripturile istorice împotriva unui disc arbitrar.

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
