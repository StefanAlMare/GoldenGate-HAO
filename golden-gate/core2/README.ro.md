# Golden Gate — Core 2 / Penryn / Kepler

**Referință instalată curentă — R348 / R6.28.** C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați, snapshot `C57D92A6`. Acceptanța integrală rămâne deschisă. [Stare R10](r10-source/STATUS.ro.md) · [Compilare și revenire curente](r10-source/BUILD.ro.md).

[Contracte istorice de compilare](BUILD.ro.md) · [Checkpoint istoric R9](r9-source/STATUS.ro.md).


**Etapă: pornire fizică, 9 decembrie 2026.** Cercetare experimentală, nu release și nu afirmație de compatibilitate universală.

[English](README.md) · [Cronologie](CHRONOLOGY.ro.md) · [Dovezi runtime](evidence/README.ro.md) · [Profil hardware](PROFILE.json) · [Starea surselor](SOURCE-STATUS.ro.md)

## Ținta

| Componentă | Hardware |
|---|---|
| Placă de bază | ASUS P5Q, Intel P45 / ICH10R, fără VT-d |
| CPU | Intel Core 2 Quad Q9300 (Penryn/Yorkfield), 4 nuclee, SSE4.1 și CMPXCHG16B; fără SSE4.2, POPCNT și AVX native |
| Memorie | 8 GB DDR2 |
| Grafică | NVIDIA GeForce GTX 780 Ti, Kepler GK110B |
| USB | ICH10 USB 2 și controller FL1100 USB 3 |
| Rețea | Wi-Fi BCM94360, Ethernet Atheros/Attansic |
| Sistem | Golden 26B131, Darwin 27.2.0; donor și KDK Tahoe 25G342; container APFS separat lângă sistemele existente |
| Runtime | HAO comun, profil `hao-x86_64-penryn-cx16-v1`; commit local Golden Penryn `951851083a0c52d66b7d6a276ff25f599c45caaa` |

## Instalare pe un disc cu mai multe sisteme

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în propriul container APFS, lângă instalarea macOS Tahoe existentă pe același disc fizic — fără ștergerea sau restaurarea întregului disc. Verificările de instalare au raportat conservarea celorlalte partiții. Proprietarul confirmă că ambele instalații macOS pornesc prin același OpenCore. Este o realizare fizică la nivel de partiție; instalarea într-un grup System/Data separat în interiorul unui container APFS deja partajat rămâne un obiectiv distinct.

[Topologie și dovezi](INSTALLATION-LAYOUT.ro.md)

<div align="center">
<a href="../images/core2/core2-first-desktop-20261209-185259.webp"><img src="../images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Golden Gate 27.2.1 pe Q9300 și GTX 780 Ti — captură autentică" /></a>
<sub>Prima captură autentică a desktopului Core 2, 9 decembrie 2026, 18:52:59 EET. MacCPUID, Hackintool, AppleMonitorCenter și About This Hack afișează Q9300/Penryn, GTX 780 Ti, macOS 27.2.1 (26B131) și SMBIOS-ul declarat MacPro7,1. Doar numele gazdei a fost mascat. Nu este un benchmark de performanță.</sub>
</div>

## Contribuțiile tehnice

- Profil Penryn autentic în HAO: interpreter, emisie JIT gardată, comparații semnate de 64 de biți din SSE2, atomice de 16 octeți prin CMPXCHG16B și AOT dependent de CPU. Fără declararea unor capabilități CPUID inexistente.
- Integrare Build E: fundație R13, Cryptex generic x86_64, strat HAO R4 cu runtime Penryn. Sistemul live a primit apoi corecții punctuale; imaginea E0 inițială nu include toate aceste corecții.
- Recuperarea pornirii: permisiuni HAO corecte, integrarea purtătorului/ingress-ului Metal pentru WindowServer și planificator clasic Metal pe GPU unic.
- USB 2 recuperat pe P45/ICH10R fără VT-d printr-un patch OpenCore de alocare DMA joasă, limitat la Darwin 27.2.0. EFI aplicat de proprietar; patch-ul nu este calificat generic pe alte kerneluri.

## Dovezi și limite

P8: 52/52; P9: 58/58. Aceste teste au fost efectuate pe Q9300 fizic **sub Tahoe 25G429**, nu în desktopul Golden. Rezultatele selectate și hash-urile jurnalelor originale sunt în directorul dovezilor. P9 acoperă interpreter/JIT/AOT, Swift/Objective-C, atomice și frontiere native, cu confirmarea curățării probelor. Proprietarul a confirmat pornirea fizică Golden; handover-ul Claude R3 raportează desktop, login, accelerare grafică, USB 2 și Ethernet/SSH. Calificarea grafică integrală, sarcinile susținute, cold boot/recuperarea și instalarea reproductibilă rămân deschise. Arhiva privată de diagnostic Golden nu este inclusă în această predare.

| Funcționează în domeniul raportat (R7/R163) | Rămâne de calificat |
|:--|:--|
| Boot, login, desktop, accelerare grafică raportată; USB 2, Ethernet/SSH | Calificare grafică integrală și recuperare |
| Wi-Fi recuperat cu SimpleBCM; NTFS read-write demonstrat anterior | FAT/exFAT, cameră USB; confirmare RW după upgrade |
| Safari navigare recuperată delimitat; bonuri R6.2 recuperate; JIT reactivat | Un eveniment GPU-unresponsive; DFG/FTL și reutilizare generală Metal |
| CoreWiFi/CoreSpotlight restaurate; compilare Swift în Xcode după login raportată în R163 | Bonuri toolchain; SwiftPM xcodebuild, integrare ARM64, Find My |
| R6G/C2-L1 raportate instalate; R163: 23 ID-uri active/integrate din 30 istorice | R6H/C2-L3 candidat; camera, AirDrop, Vremea dinamică și recuperare |

**10 decembrie — Core 2 R6/R6.1 (R122).** [Dosarul surselor și dovezilor](archive/source-review/R6-R122/README.ro.md) · [Matricea afirmație–fișiere](archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Checkpoint istoric, completat de recuperarea R6.2 și de R7/R163. Nu publicăm EFI sau implementarea SimpleBCM.

**Checkpoint istoric — Core 2 R6H.** C2-L6 este instalat, cu 29 PASS / 0 FAIL / 2 INFO în calificarea Swift izolată. AIR-I16 a trecut proba Core 2. K1k-d4 este diagnostic temporar, iar mini-harta Vremea rămâne nerezolvată. Compilarea nativă pe Penryn, Xcode 27.2, Swift Build nativ Intel și revenirea AWDL sunt documentate în proiecția R255/R6.6. [Stare și dovezi](r6h-source/STATUS.ro.md)

**Nu este pregătit pentru producție.** Registrul R3 original conține câmpuri istorice de stare rămase în urmă; profilul public și cronologia sunt o reconciliere editorială, nu manifest de instalare. Sursele și dovezile originale se păstrează distinct.

Credit: lythka (HAO original), StefanAlMare (proiect și validare fizică), ChatGPT (arhitectură și coordonare), Claude (implementare). OpenCore/OCLP și celelalte contribuții păstrează creditul și licențele proprii.

[Predarea R3 (istoric, română)](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Verificarea surselor](SOURCE-STATUS.ro.md) · [Registru original R32](archive/source-review/R3/GG-C2-PATCH-REGISTRY.json) · [Inventar public](PUBLICATION-INTEGRITY.json).

**R85 rămâne checkpoint istoric.** Starea sa Safari este înlocuită de R122.

**11 decembrie — bonuri originale Core 2 R4 recuperate:** [Audit surse și bonuri](archive/source-review/R4-recovery-20261211/README.ro.md) · [Inventar](archive/source-review/R4-recovery-20261211/INTAKE.json). GG-C2-70 PASS; GG-C2-71 14/0; serie exactă ordonată 14 patch-uri C2-L1 și log compilare; flag-uri originale PCQ/Xgc; lock Swift Build original și log build reușit. GG-C2-81 final 3/0 pentru AppKit (SwiftPM xcodebuild rc74 deschis); mutare Xcode 11/0. Numărătorile R163 neschimbate. GG-C2-68 fără rezultate; rollback fizic neexecutat. Fără calificare fizică nouă.
