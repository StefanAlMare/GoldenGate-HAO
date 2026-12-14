# Golden Gate — HAO | Foaie de parcurs și criterii de validare

> **Regulă canonică obligatorie — 14.12.2026:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy este direcție activă sub proiectantul șef, fără Work/Codex. Instalarea directă cu imagine utilizabilă, inclusiv neaccelerată, precedă cercetarea MetalPluginName. R2 înlocuiește R1; GG-ARCH-2.3, E0 și GG-PUB-1.0 rămân obligatorii.

> **Addendum operațional obligatoriu — GG-PUB-1.0 (11.12.2026):** aplică [politica publicării](PUBLICATION-POLICY.ro.md) și starea persistentă înaintea fiecărui handover sau publicări. Proiectantul șef conduce arhitectura și rutarea, auditează independent publicarea tehnică și redactează, proiectează, publică și verifică modificarea exactă EN/RO a homepage-ului, cu aprobarea proprietarului. Current Golden publică materialele tehnice și este singurul rol autorizat să coordoneze Work. Numai expeditorul desemnat transmite batch-ul. Decizia prevalează asupra atribuirilor operaționale anterioare.

[English](ROADMAP.md) · [GG-ARCH-2.3](ARCHITECTURE.ro.md) · [Instrucțiuni agenți](../../AGENTS.ro.md)

**Referință, 2026-11-30:** dovezi hardware publice până la Build C (2026-11-25) pe MacBookPro9,1: desktop/restart, toolchain x86_64, compilare ARM64/Universal 2, inventar MacPorts 15/173 active, pornirea Vremea și harta mare, orientarea iconurilor baterie/sunet. Vezi [Build C](../build-c/README.ro.md), [cronologia](../build-c/CHRONOLOGY.ro.md), [dosarul tehnic](../ENGINEERING.ro.md). Mini-harta Vremea, iconurile Wi-Fi/Bluetooth, unele căi grafice/de stocare și Control Center rămân deschise în documentația respectivă. Build-urile experimentale ulterioare necesită propriile dovezi; fără afirmație de instalare universală sau OTA validate.

| Prag | Obiectiv | Criteriu de acceptare | Stadiu |
|:--|:--|:--|:--|
| GG-I00 | Contract și inventarul corecțiilor | Reguli bilingve aprobate, inventar versionat al corecțiilor demonstrate vs experimentale | Contract publicat; inventar deschis |
| GG-I01 | Motor comun de integrare HAO | Aceleași rețete deterministe, detectare dinamică și reconciliere manifest, pe sistem instalat/offline/țintă update; verificări înainte/după, reaplicare sigură, rollback | Deschis; componentă candidat GG-I07 publicată |
| GG-I02 | Planificare hardware | Inventarul fizic al țintei, matricea intrărilor compatibile, decizie OCLP original opțional, blocarea operațiunilor neacceptate pe ținte necunoscute | Deschis |
| GG-I03 | Prototip installer curat | Boot Recovery Intel independent; asamblare pe țintă APFS nouă, KC/Preboot/snapshot; fără clonă de disc completă; autorizarea explicită a discului | Cercetare incipientă |
| GG-I04 | Validare Intel fizică fără root patch | Instalare curată, utilizator nou, restart și teste de regresie fără root patch OCLP | Deschis |
| GG-I05 | Validare legacy MacBookPro9,1 | Același flux cu OCLP original, HD 4000/GT650M/GMUX și păstrarea referinței | Deschis |
| GG-I06 | Validare Hackintosh | Ținte fizice cu și fără root patch OCLP, criterii hardware și securitate | Deschis |
| GG-I07 | Actualizare HAO independentă | Detectare dinamică a versiunii HAO, proveniență verificată, compatibilitate ABI, înlocuire versionată fără valori istorice fixe, repetabilitate, verificarea funcționării, recuperare | **R3 actualizare fizică delimitată raportată; recuperare deschisă** — [RT2 Reconcile v1](../milestones/gg-i07/rt2-reconcile-v1/MILESTONE.ro.md); prag deschis |
| GG-I08 | Update macOS cu păstrarea Data | Două build-uri identificate, preflight, Intel/HAO înaintea primului boot normal, păstrarea conturilor/datelor și rollback testat | Cercetare |
| GG-I09 | Software Update nativ | Demonstrarea catalogului/staging OTA și update-ului complet din Software Update macOS pe Intel, cu primul boot și recuperare | Cercetare |
| GG-I10 | Upgrade major și extindere suport | Upgrade major compatibil demonstrat; familii CPU/GPU suplimentare, T2 și non-AVX validate separat | Cercetare |

Niciun prag nu se închide doar prin existența unei funcționalități upstream. Consemnează commitul/build-ul/hardware-ul/dovezile exacte într-un checkpoint; nu inventa validare. GG-I00–I02 pot avansa în paralel cu cercetarea runtime fără întreruperea experimentelor existente. Execuția GG-I03 și a etapelor ulterioare necesită autorizarea separată a proprietarului. Actualizează ambele limbi la schimbarea stadiului unui prag.

Conform GG-ARCH-2.1, criteriile sunt praguri de acceptare, nu o succesiune obligatorie pentru fiecare experiment. Reutilizează dovezile și testează proporțional cu modificările. Niciun prag tehnic nu este declarat închis prin această revizie de politică.

**Checkpoint 2026-12-01:** RT2 Runtime Reconcile v1 este păstrat ca milestone de implementare, cu 20/20 teste sintetice raportate și rollback logic/în director izolat. Integrarea fizică în motorul comun, actualizarea HAO și recuperarea efectivă rămân deschise. Niciun prag de producție nu este închis.

**Regulă obligatorie GG-ARCH-2.2:** fiecare checkpoint semnificativ include următoarea acțiune tehnică prioritară, argumentul, rezultatul urmărit și criteriul de decizie. La blocaje, propune o rezolvare, un test diferențiator sau o alternativă fezabilă, nu doar o constatare. Execută acțiunile utile în limitele autorizării; altfel pregătește handover-ul concret. Nu se modifică stadiul pragurilor prin această revizie de politică.

## Prag permanent de dezvoltare — Build E0 și evoluție controlată (2026-12-02)

Addendum aprobat de proprietar la [GG-ARCH-2.2 §10](ARCHITECTURE.ro.md#10-evoluție-controlată-și-compatibilitate-dinamică). Prioritate imediată: finalizează Build E din intrări originale, validează asamblarea offline, protejează C/D și EFI și încearcă prima pornire fizică pe MacBookPro9,1. Conservă inventarul E0 integral, manifestul, hash-urile, logurile și referința recuperabilă independent înaintea corecțiilor experimentale. O pornire eșuată este o referință diagnostică păstrată, nu PASS hardware.

| Milestone | Dovezi obligatorii | Stadiu la adoptare |
|:--|:--|:--|
| Asamblare E | Intrări originale verificate, manifest complet, zero coliziuni PSP active nerezolvate, artefacte dependente regenerate, verificare offline și destinație autorizată recuperabilă | Deschis |
| Referința E0 | Inventar integral înaintea corecțiilor și stare recuperabilă; rezultat separat al primei porniri fizice și dovezi ale eșecului, dacă este cazul | Deschis |
| Evoluție controlată (GG-I00/I01/I05) | Fiecare intervenție în istoricul permanent; rețete active separate; teste diferențiale funcționale/de regresie și rollback fără reziduuri în toate straturile afectate | Obligatoriu, continuu |
| Reconciliere dinamică (GG-I07/I08/I09/I10) | Verificări versiuni/capabilități/ABI/simboluri/dependențe reale, necesitate și retragere rețete, artefacte regenerate, validare funcțională și recuperare; Installer/Update/Repair reproductibil offline | Obligatoriu, deschis |

OCLP/PSP originale, inclusiv payload-urile instalate, trebuie să rămână identice octet cu octet; HAO și OpenCore/EFI sunt cele două straturi normale de adaptare; păstrează macOS original, inclusiv semantica nativă, iar EFI rămâne sub controlul proprietarului. Nu restaura preventiv experimentele C/D. Regula strategică adaugă cerințe de evidență, nu o afirmație de validare tehnică finalizată.

## Prag permanent GG-ARCH-2.3 — HAO și OpenCore/EFI (2026-12-02)

Aplică [Arhitectură §11](ARCHITECTURE.ro.md#11-două-straturi-de-compatibilizare--păstrarea-macos-oclp-și-psp-originale). Pentru GG-I00/I01/I02/I03/I05/I06/I07–I10, inventariază și reconciliază separat rețetele HAO și profilurile OpenCore/EFI, cu versiuni, proveniență, aplicabilitate hardware/kernel/ABI, conflicte, teste și recuperare independentă. Planifică blocările, injectarea de kext-uri și patch-urile OpenCore fără a scrie EFI automat. Confirmă integritatea OCLP/PSP și păstrarea fișierelor macOS originale. Orice excepție macOS necesită justificarea insuficienței ambelor straturi, aprobarea explicită separată, delta minimă și rollback demonstrat. Reconcilierea la update/upgrade trebuie să includă OpenCore și artefactele dependente. Aceste cerințe sunt obligatorii; niciun prag tehnic nu este declarat închis prin revizia de politică.

## Obiectiv permanent al proprietarului — reconcilierea dinamică a tuturor familiilor de cache (2026-12-03)

După stabilizarea pornirii fizice și autentificării Build E, cercetează și implementează, oriunde este fezabil tehnic, generarea, validarea, reutilizarea și invalidarea automată în funcție de dependențe pentru fiecare cache sau artefact derivat utilizat de Golden Gate. Extinde GG-I01/GG-I07, fără un updater paralel. Include providerii și metadatele cache-ului dyld nativ, AOT și unitățile de interfață HAO, cache-urile pipeline Metal/AIR și celelalte artefacte derivate relevante. Preferă reutilizarea cache-urilor nemodificate, reconcilierea la cerere sau incrementală și pregătirea automată înaintea primului boot normal, în locul regenerării integrale. Reconstruiește numai ceea ce impun intrările, ABI-ul sau formatul efectiv. Păstrează traseul nativ, macOS/OCLP/PSP originale, runtime-ul upstream, autorizarea și garanțiile de recuperare; nu reeticheta cod incompatibil, nu slăbi verificările și nu pretinde că toate tipurile de cache pot fi regenerate live. Reconstrucția integrală rămâne legitimă dacă formatul o impune. Consemnează fezabilitatea demonstrată și testele diferențiale pentru fiecare familie de cache. Acesta este un obiectiv de cercetare amânat, nu permisiunea de a întârzia Build E sau de a activa un cache experimental.

## 5 decembrie 2026 — ordinea istorică a dezvoltării fizice

La acel checkpoint, Build E/K1c era referința desktop, nu release de producție sau installer universal. Vezi [checkpointul Build E](../build-e/README.ro.md), [cronologia](../build-e/CHRONOLOGY.ro.md) și [registrul viu](ISSUES.ro.md). Succese delimitate: boot cu imagine, APFS extins, vizibilitate pictograme recuperată, eliminarea crash-ului Binary Archive g2 și oracolul Intel/NVIDIA K1c, cu persistența pictogramelor la restart/cold boot; imagini widgeturi desktop raportate. Referința de 30 noiembrie de mai sus este istorică.

1. Conservă referințele bootabile g2/K1c și dovezile sursă; regresiile boot/autentificare trec înaintea celorlalte lucrări.
2. **Acum — GG-CONTROLCENTER-R1 / GG-ISSUE-25:** verifică întâi coerența runtime/interfețe/thunk-uri HAO, apoi separă crash-ul Swift key-path raportat de eșecurile Metal/AIR independente. Reconciliază efectul individual boolean R4 numai printr-o comparație sigură și proporțională.
3. Reverifică interacțiunile Dock/ferestre efectiv rămase, indicatorii barei, mini-harta Vremea, graficele bateriei și familiile de crash widgeturi/servicii după reparațiile comune. Închide fiecare separat.
4. Stare Wi-Fi corectă, auto-join și wake; probleme SecurityAgent, GMUX/hot-unplug, sisteme de fișiere și performanță independente după impactul măsurat. Invariantele securității se aplică permanent.
5. GG-I01/I07 consolidează modulele HAO demonstrate și reconciliază cache-urile; installerul GG-I03 include **GG-INSTALLER-APFS-RESIZE-R1** după restaurare. Verificări dinamice geometrie/țintă, backup GPT în afara țintei, corecție GPT condiționată de inconsistența demonstrată, extindere APFS normală, conservare identificatori/alte partiții, verificări integritate și boot. Nu micșora un container APFS extins prin restaurarea oarbă a GPT vechi.
6. GG-I08/I09/I10 probe independente update/upgrade cu Data păstrată, autorizare și recuperare. Fără PASS OTA/upgrade dedus din milestone desktop.

Pragurile installer/update publicate anterior rămân deschise conform tabelului. Starea actuală a problemelor se află în registrul viu, nu în descrierea buildurilor istorice.

## 7 decembrie 2026 — R3 și strategia R4

[Checkpoint R3](../build-e/CHECKPOINT-20261207-R3.ro.md). Al doilea boot R3 și recuperarea coerentă mai întâi; transparențele NVIDIA/Kepler sunt prioritatea grafică imediată. Măsoară descriptorul Vremea la schimbarea stratului, reconciliază G5 și păstrează semantica Metal originală. Apoi orientare, EFI/FAT/exFAT/NTFS, Xcode/SwiftPM, CMIO și sharingd independente, apeluri; cercetarea sigură poate continua în paralel. Strategia USB/APFSVolumeTarget continuă fără atingerea Tahoe intern.

GG-I03: destinație APFSVolumeTarget în constructorul existent, grup Golden Gate separat lângă Tahoe, fără ștergere container; calificare virtuală înaintea testului fizic. Closure al runtime-ului, rețetelor și pachetului USB; protecție Preboot/Recovery și rollback. OTA nativ nevalidat.

## 8 decembrie 2026 — checkpoint R4 și următorii pași

R4: două porniri fizice, corecția flicker NVIDIA, orientarea comenzilor, Command+B și păstrarea AOT. [Checkpoint](../build-e/CHECKPOINT-20261208-R4.ro.md) · [Surse](../build-e/r4-source/README.ro.md). Această acceptanță nu închide GG-I01/I03/I07, installerul universal sau OTA.

R5: califică separat DSGUARD, combinația G5 + identitate, integritatea Cryptex și rollback-ul; fără instalare neautorizată. AirDrop/GENRES-BARE și SwiftPM rămân direcții de cercetare. Protejează R4 și Tahoe. Extinde testele ordinii rețetelor la matricea hardware/set/donator. [Strategia installerului universal](../installer/README.ro.md).

## 9 decembrie 2026 — R6E și prima pornire Core 2

MBP9,1: păstrează R6E; continuă USDZ, camera S2, AirDrop, Finder și serviciile rămase. [Checkpoint](../build-e/CHECKPOINT-20261209-R6E.ro.md).

Core 2: boot fizic confirmat, profil Penryn comun; calificarea perifericelor, JIT nativ, aplicațiilor, performanței și toolchain continuă separat. [Dosar](../core2/README.ro.md). Nu închide automat GG-I06/GG-I10 sau installerul universal; recuperarea și actualizarea rămân criterii independente.

**Completare Core 2:** destinație dedicată la nivel de partiție demonstrată fizic; Tahoe pe același disc păstrat și OpenCore comun confirmat de proprietar. Nu echivalează cu calificarea destinației într-un container APFS existent sau cu release USB. [Topologie și dovezi](../core2/INSTALLATION-LAYOUT.ro.md).

**10 decembrie — Core 2 R122 (istoric, actualizat de R7/R163 mai jos):** Wi-Fi și NTFS read-write demonstrat anterior, navigare Safari/precompilare Metal delimitate, JIT reactivat, CoreWiFi/CoreSpotlight și rezultate C/C++/Objective-C raportate. Bonuri brute, dovada nivelurilor JIT, Swift, periferice, recuperare integrală și instalare reproductibilă restante; C2-L1/R6G neinstalate. [Dovezi](../core2/archive/source-review/R6-R122/README.ro.md). Checkpointul nu închide niciun criteriu installer/update.

**10 decembrie — Core 2 R7/R163 (checkpoint ulterior):** R6G/C2-L1/r5g raportate instalate (GG-C2-70 r2); verificarea GG-C2-71 14/0 raportată, bonurile brute restante. Calificarea privată C2-L1 18/0/1 recuperată; compilarea Swift în Xcode după logout/login raportată în R163, matricea brută de compilare și SwiftPM xcodebuild încă deschise. R6H/C2-L3 rămâne candidat; rollback fizic, camera, AirDrop, Find My, Vremea dinamică, DFG/FTL și recuperarea completă rămân deschise. [Dovezi curente](../core2/archive/source-review/R6.2-R7-recovery/README.ro.md) · [Proiecție R163](../core2/archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). Niciun criteriu installer/update nu este închis.

**11 decembrie — completare surse, nu admitere installer:** [Reproducere ORIENT min/fam](../source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json) verifică definițiile istorice exacte. [Audit Swift Build și NTFS](../source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) reutilizează bonuri și surse publicate. Proveniența binarelor instalate, rollback-ul și calificarea fizică rămân deschise.

**11 decembrie — recuperare bonuri Core 2 R4:** [Surse și bonuri originale auditate](../core2/archive/source-review/R4-recovery-20261211/README.ro.md). GG-C2-70 PASS, 71 14/0, 14 patch-uri C2-L1 ordonate și log compilare, flag-uri PCQ/Xgc, lock/log Swift original și matrice Xcode recuperate. AppKit xcodebuild final 3/0; SwiftPM xcodebuild rc74 deschis. GG-C2-68 oprit fără rezultate; rollback neexecutat. Fără calificare fizică sau installer/update nouă.

## 14.12.2026 — Installer USB activ, prag minim înaintea accelerării

Aplică [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Ordinea produsului, cu lucrări paralele permise: 1) instalare USB directă, boot, imagine chiar neaccelerată, input, Setup Assistant, desktop/restart și recuperare; 2) GUI peste motor; 3) module hardware suplimentare; 4) Golden-over-Golden cu Data păstrată; 5) upgrade macOS; 6) mentenanță/Repair/Recovery și OTA separat calificat. Calificare virtuală înaintea celei fizice. Niciun prag tehnic nu se închide prin decizia de strategie; GG-I01–I10 și dovezile istorice se păstrează. MetalPluginName nu blochează prima etapă. Installer USB & Update — Strategy răspunde de această direcție activă sub proiectantul șef, fără Work/Codex.
