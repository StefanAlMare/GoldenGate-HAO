# Installer universal Intel — direcția proiectului

[Construire pas cu pas](../BUILD-GUIDE.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Acasă](../../README.ro.md) · [Arhitectură](../governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](../governance/ROADMAP.ro.md)

Obiectivul este **un singur ciclu de instalare, actualizare și reparare bazat pe hardware** pentru Mac-uri Intel originale și Hackintosh Intel, cu HAO pentru compatibilitate software și componente originale OpenCore/OCLP unde sunt necesare. Este un proiect de cercetare și dezvoltare, nu installer lansat. Primul profil fizic de referință este [MacBookPro9,1](../hardware-profiles/apple/MacBookPro9,1.ro.md).

| Etapă | Obiectiv | Stare actuală |
|---|---|---|
| Detectare hardware | Identifică instrucțiunile CPU, topologia GPU, stocarea, rețeaua și driverele; selectează intrările autorizate compatibile | Catalog și dovezi; calificare generală deschisă |
| Rețete comune | Ordine deterministă a dependențelor și motor HAO reutilizabil, cu profiluri EFI autorizate separat | Reparații R4 delimitate fizic; inventarul nu este instalabil |
| USB bootabil | Recuperare Intel independentă, asamblare directă offline pe disc sau grup de volume APFS | Strategia constructorului existent; destinație în container comun în proiectare |
| Coexistență Tahoe | Grup System/Data Golden Gate separat în containerul autorizat existent; protejează Tahoe și auxiliarele comune | Necalificată fizic |
| Verificare și recuperare | Validare înaintea primei porniri normale; păstrează System/Data/Preboot recuperabile și recuperare independentă | Referințe R4 delimitate; recuperare integrală deschisă |
| Actualizare HAO | Descoperă versiunile reale, reconciliază rețetele și dependențele; regenerează doar artefactele afectate | Actualizare runtime R3 delimitată; recuperare completă deschisă |
| Upgrade macOS manual | Păstrează datele, aplică HAO înaintea primei porniri normale; validează două build-uri reale și revenirea | Cercetare; probele pe două build-uri și revenirea rămân deschise |
| OTA nativ macOS | Software Update nativ, cu calificarea separată a tranziției și a recuperării | Nevalidat |

Proveniența pentru `stub-identities`, `trusted-cdhashes` și `install.json` rămâne deschisă în Install, Update și Repair. Trebuie documentate producătorul, versiunile, intrările exacte, regenerarea și verificarea rezultatului. Dovezile despre hash-urile instalate nu închid proveniența de generare. [Registrul surselor](../source-closure/SOURCE-CLOSURE.json).

Punctul de plecare este constructorul existent. Adaugă destinația grup de volume APFS alături de imagine și disc integral; nu șterge și nu repartitiona containerul comun. Rezolvă System/Data după identitatea grupului APFS, delimitează modificările Preboot la destinație, păstrează payloadurile Apple/OCLP/PSP originale și nu aplica automat EFI. Validează ordinea planului pentru fiecare combinație hardware/build suportată, cu un test negativ înaintea oricărei scrieri.

Integrările FAT/exFAT și macFUSE/NTFS trebuie exprimate prin rețete versionate, cu proveniență, dependențe și siguranță, nu prin starea fixă a unui calculator. Scrierea NTFS trebuie să respecte hibernarea și consistența sistemului de fișiere. Consultă [sursele și dovezile R4](../build-e/r4-source/README.ro.md), [catalogul hardware](../hardware-profiles/README.ro.md), [registrul rețetelor](../patch-registry/PATCHES.ro.md).

Criteriile de acceptanță sunt în [foaia de parcurs canonică](../governance/ROADMAP.ro.md). Un desktop funcțional nu înlocuiește proba unei instalări curate, recuperării independente ori actualizării native macOS.

## Milestone fizic: destinație la nivel de partiție

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în containerul APFS propriu, lângă macOS Tahoe existent pe același disc fizic. Verificările R3 raportează conservarea celorlalte partiții; proprietarul confirmă mediul de pornire OpenCore comun. Nu este o restaurare a întregului disc. Un grup de volume separat într-un container APFS existent rămâne o destinație distinctă, necalificată încă.

[Dovada instalării Core 2](../core2/INSTALLATION-LAYOUT.ro.md). Motorul comun trebuie să distingă destinația disc integral, partiția autorizată cu container propriu și grupul de volume într-un container existent. Interzice ruta DiskTarget pentru o autorizare exclusivă de partiție. Califică independent destinația APFSVolumeTarget și recuperarea.

## Pachete sursă modulare

[Catalogul de pachete hardware](../hardware-profiles/packages/README.ro.md) oferă profile MBP9,1 și Core 2 cu module distincte CPU/GPU, platformă, conectivitate, audio, USB, stocare și toolchain. Folosește [manifestul structurat](../hardware-profiles/packages/PACKAGES.json) ca intrare pentru calificarea motorului comun. Verifică sursele, ABI-ul real, dependențele și conflictele înainte de asamblare. Nu combina variante runtime sau provideri incompatibili. Aceste pachete nu sunt instalatoare binare calificate.

[Trasee tehnice și lacune pe platformă](../source-closure/FUNCTIONAL-REPRODUCTION.ro.md).
