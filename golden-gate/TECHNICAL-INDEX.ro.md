# Golden Gate — documentație tehnică

**31 decembrie 2026 – 1 ianuarie 2027 · [ASUS P8Z77-V · Primul upgrade pe un calculator fizic cu instalatorul USB Golden Gate](ivy-bridge-rx580/UPGRADE.ro.md)**

Upgrade-ul asistat de la 27.3 (26C62) la 27.3.1 (26C91) a păstrat datele utilizatorului. Au urmat patru reparații. Proprietarul a confirmat rezultatul final după repornire la 19:07. Pe un alt Mac Intel am reprodus cei doi arbori de surse și amprentele tuturor celor șase biblioteci.

[PC-7 · Afișare](ivy-bridge-rx580/REPAIRS.ro.md#pc-7) · [PC-8 · Firefox și riscul de securitate](ivy-bridge-rx580/REPAIRS.ro.md#pc-8) · [PC-9 · Cache-uri](ivy-bridge-rx580/REPAIRS.ro.md#pc-9) · [PC-10 · Xcode](ivy-bridge-rx580/REPAIRS.ro.md#pc-10) · [Compilare](ivy-bridge-rx580/BUILD.ro.md#27-3-1) · [Verificare](ivy-bridge-rx580/VERIFICATION-27.3.1.json) · [Probleme deschise](ivy-bridge-rx580/REGISTRY-DELTA.json)

**29–30 decembrie 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.ro.md) · [Instalare](mac-pro-5-1-w5100/INSTALL.ro.md) · [Reparații](mac-pro-5-1-w5100/REPAIRS.ro.md) · [Compilare și limite](mac-pro-5-1-w5100/BUILD.ro.md) · [Dovezi](mac-pro-5-1-w5100/EVIDENCE.json)

Al doilea calculator instalat fizic de pe USB, după ASUS P8Z77-V, și primul Mac original pe acest traseu. Instalare asistată pe SSD-ul Apple intern de 121 GB. Proprietarul a acceptat sistemul pe 30 decembrie. Toate cele nouă intervenții instalate sunt confirmate în limitele probelor raportate. Pentru MP-9, XCTest și Swift Testing au trecut împreună după repornire. Proprietarul a închis dezvoltarea pentru acest Mac pe 27.3 (26C62). Find My rămâne o limită cunoscută (GG-ISS-392). Upgrade fizic necalificat.

**26–28 decembrie 2026 · [Prima instalare fizică de pe USB pe ASUS P8Z77-V](ivy-bridge-rx580/README.ro.md)**

Golden Gate 27.3 (26C62) a ajuns la desktop pe un SSD extern, cu OpenCore și intervenții manuale. Cele șase reparații și verificările prin recompilare de mai jos privesc doar 27.3.

[PC-1–PC-6](ivy-bridge-rx580/REPAIRS.ro.md#pc-1) · [Compilare](ivy-bridge-rx580/BUILD.ro.md) · [Verificarea pe 27.3](ivy-bridge-rx580/VERIFICATION.json) · [Dovezi](ivy-bridge-rx580/EVIDENCE.json)

[Installer E2 · De la USB virtual la desktop](installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](installer/e2-source/BUILD.ro.md) · [Cronologie](installer/CHRONOLOGY.ro.md) · [Dovezi](installer/e2-source/EVIDENCE.json)

Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

[MacBookPro9,1 · S26 · investigație încheiată](build-e/s26-source/README.ro.md) · [Istoric complet](build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](build-e/s26-source/BUILD.ro.md) · [Dovezi](build-e/s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

**Istoric până la S24**

[MBP9,1 S24 · SATA intern](build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](build-e/s23-source/BUILD.ro.md)

[S19 · istoric](build-e/s19-source/STATUS.ro.md) · [Core2 R11](core2/r11-source/STATUS.ro.md) · [Installer R4.1-D/R3](installer/r4.1-d-vm/STATUS.ro.md)

[Audit global și materiale de recuperat](source-closure/GLOBAL-AUDIT.ro.md)

[Pagina proiectului](../README.ro.md) · [English](TECHNICAL-INDEX.md)

Acest index separă dosarele detaliate de inginerie de prezentarea publică. Experimentele istorice rămân distincte de dovezile fizice actuale. Registrul viu este sursa canonică pentru problemele tehnice deschise și închise; numărătoarea lor nu reprezintă un procent general al compatibilității macOS.

[MBP9,1 S10 · stare, dovezi și artefact](build-e/s10-source/STATUS.ro.md) · [MBP9,1 S8 · acceptanță fizică și artefacte](build-e/s8-source/STATUS.ro.md) · [MBP9,1 S9 · aplicare și dovezi](build-e/s9-source/STATUS.ro.md) · [Core 2 · starea proprie](core2/README.ro.md)

## Dezvoltare și dovezi

| Dosar | Conținut |
|---|---|
| [Inginerie A/B](ENGINEERING.ro.md) | Hardware, primul boot și frontierele serviciilor native |
| [Cronologie A/B](ISTORIC-A-B.md) · [Registrul reparațiilor](REGISTRU-TEHNIC-B.md) | Încercări, măsurători și reparații originale |
| [Build C](build-c/README.ro.md) · [Cronologie](build-c/CHRONOLOGY.ro.md) | Clang, Xcode, LTO, MacPorts, Vremea, APFS |
| [Cronologia Build D și E](build-e/CHRONOLOGY.ro.md) | Cercetările D, E0, intervenții și realizări datate |
| [Build E](build-e/README.ro.md) | Checkpoint fizic actual, genealogie HAO activă, domeniul dovezilor și recuperare |
| [Acceptanța R6E](build-e/CHECKPOINT-20261209-R6E.ro.md) | Stare fizică, regresii și limite |
| [Surse R6E](build-e/r6e-source/README.ro.md) · [Dovezi](build-e/r6e-source/EVIDENCE.ro.md) | Arhivă integrală a predării publicabile, manifest și verificare offline |
| [Core 2](core2/README.ro.md) · [Surse Penryn](core2/SOURCE-STATUS.ro.md) | Profil non-AVX, teste Tahoe și boot fizic Golden distinct |
| [Acceptanța fizică R4](build-e/CHECKPOINT-20261208-R4.ro.md) | Probe, limite, rezerve și recuperare |
| [Sursele R4](build-e/r4-source/README.ro.md) · [Reconstruirea grafică](build-e/r4-source/BUILD.ro.md) | Cod exact, definiții, dovezi, inventar verificabil și limite |
| [Installer universal](installer/README.ro.md) | Arhitectura fluxului, starea și criteriile de acceptare |
| [Acceptanța fizică R3](build-e/CHECKPOINT-20261207-R3.ro.md) | Domeniu raportat, rezultate și lucrări restante |
| [Disponibilitatea surselor R3](build-e/r3-source/README.ro.md) | 16 intervenții active raportate; serie originală, surse module, dovezi și limite explicite |
| [Persistența pictogramelor — K1c](build-e/ICON-PERSISTENCE-K1c.ro.md) | Inițializare dual-GPU, eșecurile K1/K1b, corecția K1c și probele restart/cold boot |
| [Reconciliere runtime RT2](milestones/gg-i07/rt2-reconcile-v1/MILESTONE.ro.md) | Prototip istoric GG-I07 testat la nivel sursă; actualizare fizică delimitată R3 raportată, recuperare deschisă |
| [Arhiva construcției inițiale](etape-a/INDEX.md) | Scripturi istorice și înregistrări ale construcției |
| [Galerie foto](GALLERY.ro.md) | Capturi autentice și descrierile lor originale |

## Progresul tehnic actual

![Registrul viu al problemelor](images/project/progress-20261210-mbp91-ro.svg)

[Registrul tehnic complet](governance/ISSUES.ro.md) · [Registru structurat](governance/ISSUES.json)

Registrul păstrează ID-urile stabile, dependențele, prioritățile, dovezile și domeniul validării. La regresie, se redeschide același ID.

## Strategie, guvernanță și atribuire

| Document | Conținut |
|---|---|
| [Contract arhitectural](governance/ARCHITECTURE.ro.md) | GG-ARCH-2.3 / E0 / addendumuri actuale |
| [Foaie de parcurs](governance/ROADMAP.ro.md) | Installer, update, upgrade și criterii de acceptare |
| [Instrucțiuni agenți](../AGENTS.ro.md) | Coordonare, istoric surse, validare, rollback și publicare incrementală |
| [Șablon handover](governance/HANDOVER.ro.md) | Bonuri, delta problemelor și curățare |
| [Cercetare externă](governance/EXTERNAL-RESEARCH.ro.md) | Referințe sursă datate, proveniență și criterii de licențiere |
| [Notificări terțe](LEGAL.ro.md) | Atribuire și licențe |

### Traseul Core 2

Proiectantul șef predă materialele către Installer Core2. Installer Core2 întoarce răspunsul tehnic proiectantului șef, care îl predă lui Alexandru. Alexandru este expeditorul către Claude. Pentru publicare, proiectantul șef desemnează un singur expeditor către Current Golden, care administrează registrul și coada unică. Core2 nu retransmite batch-urile MBP9,1. [Registrul publicării](governance/PUBLICATION-STATE.json).

Pentru fiecare predare, proiectantul șef transmite constatările relevante din Control arhitectură, Contribuții externe și Urmărește Golden Gate HAO, cu ora și sursa, dacă Installer Core2 nu are acces direct. Installer Core2 confirmă primirea și consemnează ce lipsește înaintea predării către Alexandru.

## Prezentări conservate

Pagina principală detaliată anterioară, inclusiv lista completă a problemelor, cronologia exactă și creditele datate, rămâne disponibilă la revizia Git imuabilă dinaintea refacerii prezentării publice:

- [Tabloul detaliat în română — 5 decembrie 2026](https://github.com/StefanAlMare/GoldenGate-HAO/blob/8a4433f4fb22a9545aaa252838c645a1eb340eab/README.ro.md)
- [Prezentarea istorică anterioară](HISTORICAL-OVERVIEW.ro.md)

Refacerea paginii nu elimină istoricul intervențiilor, testele, dovezile brute, ID-urile problemelor sau dosarele de inginerie anterioare.


## Catalog hardware și registrul patch-urilor (2026-12-06)

[Profiluri și dovezi](hardware-profiles/README.ro.md) · [Registrul patch-urilor](patch-registry/PATCHES.ro.md) · [Cronologie și galerie](PROJECT-JOURNEY.ro.md)

Separă catalogul de pachetele acceptate. Nu declara suport sau import executabil pe baza unei surse externe.

## Completarea surselor

[Inventarul recuperării surselor proprii și dependențelor externe](source-closure/README.ro.md) · [Registrul structurat](source-closure/SOURCE-CLOSURE.json). Rețete upstream exacte, proveniență, revizii fixate și lipsuri de reproducere.

[Pachete hardware modulare](hardware-profiles/packages/README.ro.md) · [Topologie Core 2](core2/INSTALLATION-LAYOUT.ro.md) · [Dovezi vizuale Core 2](core2/evidence/README.ro.md).


## S3 / K1g — A1

S3/K1g A1 (10 dec., 17:55): S3 acceptat 23/0/2; K1g instalat, neacceptat. Șapte manifeste verificate independent; sursele R1 originale încă de integrat. [Checkpoint](build-e/CHECKPOINT-20261210-S3-K1g.ro.md) · [Audit predare](build-e/s3-k1g-source/INTAKE-AUDIT.json).

[Dovezi recuperate Core 2 R6.2/R7 și proiecție R163](core2/archive/source-review/R6.2-R7-recovery/README.ro.md) · [Predare surse comune](source-closure/recovery-20261210/INTAKE.json).

**11 decembrie — contracte și reproducere sursă:** [Inventar curent, 11 categorii](source-closure/README.ro.md) · [Audit Swift Build MBP91/NTFS R3](source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) · [Audit arbore upstream Swift Build Core2](source-closure/recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json) · [Reproducere ORIENT bit-identică](source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json).

**11 decembrie — predare surse MBP91 R1:** [Surse și proveniență verificate](source-closure/recovery-20261211-mbp91-r1/README.ro.md) · [Dispoziția exactă a 120 materiale](source-closure/recovery-20261211-mbp91-r1/INTAKE.json) · [Reproducere exclusiv sursă RT4–RT4.4](source-closure/recovery-20261211-mbp91-r1/installer-rt4/REPLAY.json).

**11 decembrie — predare MBP91 extinsă:** [Audit](source-closure/recovery-20261211-mbp91-r1-delta/README.ro.md) · [Audit lowerer](source-closure/recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Corespondențe toolchain și bonuri](source-closure/recovery-20261211-mbp91-r1-delta/INTAKE.json). Cinci surse lowerer concordă cu payload-ul istoric; reproducerea binară raportată, nu verificată independent. 78bee270 este prefixul SHA-256 al serviciului Swift nativ, nu commit.
