# Golden Gate Installer & Upgrader pentru calculatoare Intel

## 1 ianuarie 2027 · Primul nostru upgrade de pe USB pe un calculator fizic

Pe 31 decembrie, [ASUS P8Z77-V](../ivy-bridge-rx580/UPGRADE.ro.md) a trecut de la 27.3 (26C62) la 27.3.1 (26C91) printr-un upgrade asistat care a păstrat datele utilizatorului. Ecranul a rămas negru. Pe 1 ianuarie au urmat [patru reparații separate](../ivy-bridge-rx580/REPAIRS.ro.md#pc-7) pentru afișare, Firefox, cache-urile de traducere și un serviciu Xcode. Modificarea pentru Firefox reduce protecția întregului sistem.

La 19:07, după repornire, proprietarul a redat simultan clipuri YouTube în 4K în Safari și Firefox, a folosit Mesaje, a deblocat PC-ul cu Apple Watch și a compilat un proiect în Xcode. Lucrul la acest ASUS s-a încheiat pentru 27.3.1. Revenirea completă rămâne neprobată.

**Probe virtuale anterioare.** Am trecut de la 27.3 la 27.3.1 într-o mașină virtuală cu date de test. În probe separate, am reinstalat aceeași versiune și am recuperat sistemul după o întrerupere.

> **Nu folosiți instalatorul pe un disc fizic.** Versiunea testată este privată. **Nu folosiți UPGRADE din 917 sau 918. Poate șterge datele utilizatorului.**

### O singură aplicație pentru instalare și upgrade

Plănuim o aplicație în care utilizatorul să pregătească kitul și să îl scrie pe un stick USB. La pornirea de pe stick, va putea alege între o instalare nouă și un upgrade. Golden Gate va selecta reparațiile în funcție de componentele reale ale calculatorului. [Catalogul hardware](../hardware-profiles/index/README.ro.md) include rapoarte din comunitate și va crește pe măsură ce testăm alte configurații. Un raport nu garantează compatibilitatea.

Ulterior, vrem să adăugăm unelte de reparare, o opțiune pentru trimiterea de feedback și posibilitatea de a porni de pe o partiție sau un volum APFS, fără stick extern.

**Următoarele probe.** Avem în vedere două Mac-uri Intel, MacBook Pro (MacBookPro9,1) și Mac Pro (MacPro5,1), precum și un Hackintosh ASUS P5Q cu procesor Core 2 fără AVX. Vom publica o versiune alfa după ce analizăm rezultatele acestor probe de upgrade și rezolvăm problemele care împiedică distribuirea. Nu avem încă o dată de lansare.

### Cele patru calculatoare pe care se bazează dezvoltarea comună

- [MacBookPro9,1 · S26](../build-e/s26-source/README.ro.md) — Proprietarul a acceptat 27.2.1 (26B131) pe SATA intern după migrarea de pe USB. Instalarea curată, actualizarea și revenirea fizică necesită probe separate.
- [ASUS P5Q · Core 2](../core2/r11-source/STATUS.ro.md) — Pe 27.2.1 (26B131), ultima pornire confirmată a folosit R8 și harta USB anterioară. Am reinstalat R9. Verificarea pornirii rămâne în așteptare.
- **26–28 decembrie 2026 · [Prima instalare fizică de pe USB pe ASUS P8Z77-V](../ivy-bridge-rx580/README.ro.md)**

  Golden Gate 27.3 (26C62) a ajuns la desktop pe un SSD extern, cu OpenCore și intervenții manuale. PC-1–PC-6 datează de la acea instalare. PC-7–PC-10 au urmat după [upgrade-ul la 27.3.1](../ivy-bridge-rx580/UPGRADE.ro.md).

  [Reparații](../ivy-bridge-rx580/REPAIRS.ro.md) · [Compilare și verificare](../ivy-bridge-rx580/BUILD.ro.md) · [Dovezi](../ivy-bridge-rx580/EVIDENCE.json)

- **29–30 decembrie 2026 · [Mac Pro 5,1 cu FirePro W5100](../mac-pro-5-1-w5100/README.ro.md)**

  Al doilea calculator instalat fizic de pe USB și primul Mac original pe acest traseu. Instalarea 27.3 (26C62) pe SSD-ul Apple intern de 121 GB a necesitat intervenții în Recovery, prin Terminal, și EFI-ul proprietarului. Proprietarul a acceptat starea pentru utilizarea sa curentă. Toate cele nouă intervenții instalate sunt confirmate în limitele probelor raportate. Pentru MP-9, XCTest și Swift Testing au trecut împreună după repornire. Proprietarul a închis dezvoltarea pentru acest Mac pe 27.3 (26C62). Find My rămâne o limită cunoscută (GG-ISS-392).

  [Procedura documentată](../mac-pro-5-1-w5100/INSTALL.ro.md) · [Reparații](../mac-pro-5-1-w5100/REPAIRS.ro.md) · [Compilare](../mac-pro-5-1-w5100/BUILD.ro.md) · [Dovezi](../mac-pro-5-1-w5100/EVIDENCE.json)

## Etapele instalatorului și limitele tehnice

[Installer E3 · macOS 27.3 în VM](e3-source/STATUS.ro.md) · [Construirea sursei E3](e3-source/BUILD.ro.md)

[Installer E2 · De la USB virtual la desktop](e2-source/STATUS.ro.md) · [Compilare, testare și revenire](e2-source/BUILD.ro.md) · [Cronologie](CHRONOLOGY.ro.md) · [Dovezi](e2-source/EVIDENCE.json)

**E7 run-13 · alpha.914** — Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

Etapă anterioară · **R4.1-D/R3.** PASS VM delimitat pentru build-image. USB autonom și calificarea fizică rămân neexecutate. [Stare și dovezi](r4.1-d-vm/STATUS.ro.md).

> **Regulă canonică obligatorie — 14.12.2026:** [GG-ARCH-COMUN-3.0-R2](../governance/ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](../governance/PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy este direcție activă sub proiectantul șef, fără Work/Codex. Instalarea directă cu imagine utilizabilă, inclusiv neaccelerată, precedă cercetarea MetalPluginName. R2 înlocuiește R1; GG-ARCH-2.3, E0 și GG-PUB-1.0 rămân obligatorii.

[Checkpoint de sursă Installer R4.1](r4.1-source/STATUS.ro.md) · [Reconstrucția sursei](r4.1-source/BUILD.ro.md) — **SOURCE PASS DELIMITAT · VM NOT EXECUTED · PHYSICAL NOT EXECUTED**.

[Construire pas cu pas](../BUILD-GUIDE.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Acasă](../../README.ro.md) · [Arhitectură](../governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](../governance/ROADMAP.ro.md)

Obiectivul este **un singur ciclu de instalare, actualizare și reparare bazat pe hardware** pentru Mac-uri Intel originale și Hackintosh Intel, cu HAO pentru compatibilitate software și componente originale OpenCore/OCLP unde sunt necesare. Este un proiect de cercetare și dezvoltare, nu installer lansat. Primul profil fizic de referință este [MacBookPro9,1](../hardware-profiles/apple/MacBookPro9,1.ro.md).

| Etapă | Obiectiv | Stare actuală |
|---|---|---|
| Detectare hardware | Identifică instrucțiunile CPU, topologia GPU, stocarea, rețeaua și driverele; selectează intrările autorizate compatibile | Catalog și dovezi; calificare generală deschisă |
| Rețete comune | Ordine deterministă a dependențelor și motor HAO reutilizabil, cu profiluri EFI autorizate separat | Reparații R4 delimitate fizic; inventarul nu este instalabil |
| USB bootabil | Recuperare Intel independentă, asamblare directă offline pe disc sau grup de volume APFS | E2 și E3 documentează probe în VM. Două instalări fizice asistate de pe USB au ajuns la desktop pe [ASUS P8Z77-V](../ivy-bridge-rx580/README.ro.md) și [MacPro5,1](../mac-pro-5-1-w5100/INSTALL.ro.md). Containerele partajate și instalarea fără intervenții rămân necalificate. |
| Coexistență Tahoe | Grup System/Data Golden Gate separat în containerul autorizat existent; protejează Tahoe și auxiliarele comune | Necalificată fizic |
| Verificare și recuperare | Validare înaintea primei porniri normale; păstrează System/Data/Preboot recuperabile și recuperare independentă | Referințele R4 și recuperarea după întrerupere în VM acoperă scenarii precise. Recuperarea integrală rămâne necalificată. |
| Actualizare HAO | Descoperă versiunile reale, reconciliază rețetele și dependențele; regenerează doar artefactele afectate | Actualizare runtime R3 delimitată; recuperare completă deschisă |
| Upgrade macOS manual | Păstrarea datelor, aplicarea HAO înainte de prima pornire normală și verificarea revenirii între două build-uri | [27.3 → 27.3.1 pe un ASUS](../ivy-bridge-rx580/UPGRADE.ro.md) a păstrat datele cu intervenții manuale. Au urmat patru reparații. Revenirea completă rămâne neprobată. |
| OTA nativ macOS | Software Update nativ, cu calificarea separată a tranziției și a recuperării | Nevalidat |

Proveniența pentru `stub-identities`, `trusted-cdhashes` și `install.json` rămâne deschisă în Install, Update și Repair. Trebuie documentate producătorul, versiunile, intrările exacte, regenerarea și verificarea rezultatului. Dovezile despre hash-urile instalate nu închid proveniența de generare. [Registrul surselor](../source-closure/SOURCE-CLOSURE.json).

Punctul de plecare este constructorul existent. Adaugă destinația grup de volume APFS alături de imagine și disc integral; nu șterge și nu repartitiona containerul comun. Rezolvă System/Data după identitatea grupului APFS, delimitează modificările Preboot la destinație, păstrează payloadurile Apple/OCLP/PSP originale și nu aplica automat EFI. Validează ordinea planului pentru fiecare combinație hardware/build suportată, cu un test negativ înaintea oricărei scrieri.

Integrările FAT/exFAT și macFUSE/NTFS trebuie exprimate prin rețete versionate, cu proveniență, dependențe și siguranță, nu prin starea fixă a unui calculator. Scrierea NTFS trebuie să respecte hibernarea și consistența sistemului de fișiere. Consultă [sursele și dovezile R4](../build-e/r4-source/README.ro.md), [catalogul hardware](../hardware-profiles/README.ro.md), [registrul rețetelor](../patch-registry/PATCHES.ro.md).

Criteriile de acceptanță sunt în [foaia de parcurs canonică](../governance/ROADMAP.ro.md). Un desktop funcțional nu înlocuiește proba unei instalări curate, recuperării independente ori actualizării native macOS.

## Milestone fizic: destinație la nivel de partiție

Rezultatul anterior Core 2 folosește o rută diferită și nu califică instalarea E2 pe partiție.

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în containerul APFS propriu, lângă macOS Tahoe existent pe același disc fizic. Verificările R3 raportează conservarea celorlalte partiții; proprietarul confirmă mediul de pornire OpenCore comun. Nu este o restaurare a întregului disc. Un grup de volume separat într-un container APFS existent rămâne o destinație distinctă, necalificată încă.

[Dovada instalării Core 2](../core2/INSTALLATION-LAYOUT.ro.md). Motorul comun trebuie să distingă destinația disc integral, partiția autorizată cu container propriu și grupul de volume într-un container existent. Interzice ruta DiskTarget pentru o autorizare exclusivă de partiție. Califică independent destinația APFSVolumeTarget și recuperarea.

## Pachete sursă modulare

[Catalogul de pachete hardware](../hardware-profiles/packages/README.ro.md) oferă profile MBP9,1 și Core 2 cu module distincte CPU/GPU, platformă, conectivitate, audio, USB, stocare și toolchain. Folosește [manifestul structurat](../hardware-profiles/packages/PACKAGES.json) ca intrare pentru calificarea motorului comun. Verifică sursele, ABI-ul real, dependențele și conflictele înainte de asamblare. Nu combina variante runtime sau provideri incompatibili. Aceste pachete nu sunt instalatoare binare calificate.

[Trasee tehnice și lacune pe platformă](../source-closure/FUNCTIONAL-REPRODUCTION.ro.md).

## Contract activ de dezvoltare

Reutilizează Assembler/HAO pentru DiskTarget, ImageTarget, destinația partiție autorizată și APFSVolumeTarget. System/Data asociate prin grupul autorizat, fără selectarea primului Data/System. Preflight și erori obligatorii de finalizare fail-closed, fără scrieri EFI/NVRAM neautorizate; calificare semantică KC/Setup Assistant și recuperare. Golden-over-Golden cu Data păstrată este prima funcție Update; Upgrade și OTA distincte. Califică virtual pe imagini dispensabile înaintea fizicului. Predă proiectantului șef deltele, sursele, testele, blocajele și acțiunea executabilă următoare; nu emite mandate direct Claude și nu utilizează Work/Codex. Modulele platformelor se primesc prin proiectantul șef; publicarea tehnică Current Golden, retenția Curent Codex. Nu declara installer universal calificat fără dovezi.

## Contractul aprobat al produsului — R4

Aplică obligatoriu [GG-INSTALLER-PRODUCT-ENGINE-R4](../governance/ARCHITECTURE.ro.md#gg-installer-product-r4). Creatorul USB reutilizează OCLP original pentru Mac-uri eligibile, iar pentru Hackintosh același motor original de selecție cu EFI existent/importat și profil hardware portabil dacă este necesar. Golden Gate adaugă HAO, catalogul extensibil, motorul comun și GUI. EFI USB și EFI destinație sunt distincte; staging și aplicare controlată de proprietar. Assembler Go rămâne candidat, nu installer calificat. Califică prima instalare autonomă pe disc virtual gol fără accelerare obligatorie; APFS coexistence și Update ulterior. Nu fixa versiuni istorice sau detalii ale unui calculator în contractul permanent.
