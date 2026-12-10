# Golden Gate — Core 2 / Penryn / Kepler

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

| Funcționează în domeniul raportat (R4) | Rămâne deschis |
|---|---|
| Boot, login, desktop, accelerare grafică raportată, USB 2, Ethernet/SSH | Calificare grafică integrală, pornire la rece și recuperare |
| Wi-Fi, NTFS read-write raportate recuperate | FAT/exFAT/EFI, cameră USB |
| xcrun/clang și lansatorul Xcode raportate recuperate; port/Python/pip/Git documentate | Calificare integrală Xcode, integrarea ARM64 restantă |
| Crash Safari Configurări raportat eliminat | Navigare Safari, JIT JavaScriptCore nativ fără AVX (workaround), Terminal și performanță |

**10 decembrie, R4:** [surse, dovezi și inventarul exact de recuperare](CHECKPOINT-20261210-R4.ro.md). Nicio rețetă nouă nu este admisă automat; confirmările executorului/proprietarului sunt distincte de reproducerea independentă.

**Nu este pregătit pentru producție.** Registrul R3 original conține câmpuri istorice de stare rămase în urmă; profilul public și cronologia sunt o reconciliere editorială, nu manifest de instalare. Sursele și dovezile originale se păstrează distinct.

Credit: lythka (HAO original), StefanAlMare (proiect și validare fizică), ChatGPT (arhitectură și coordonare), Claude (implementare). OpenCore/OCLP și celelalte contribuții păstrează creditul și licențele proprii.

[Predarea R3 (istoric, română)](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Verificarea surselor](SOURCE-STATUS.ro.md) · [Registru original R32](archive/source-review/R3/GG-C2-PATCH-REGISTRY.json) · [Inventar public](PUBLICATION-INTEGRITY.json).

**Actualizare R85 — 10 decembrie:** [Sursele și bonurile recuperate](archive/source-review/R4-closure-r2/README.ro.md) detaliază rezultatele confirmate delimitat, inclusiv NTFS read-write după restart, XCRUN, FirstLaunch și LS-SLICE parțial (7+2 aplicații, 4 protejate neatinse). Safari navigare rămâne deschisă. Manifestul primit nu este instalabil; inventarul explică fiecare lacună.
