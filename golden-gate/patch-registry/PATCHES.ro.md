# Registrul patch-urilor Golden Gate

[Installer E2 · De la USB virtual la desktop](../installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](../installer/e2-source/BUILD.ro.md) · [Cronologie](../installer/CHRONOLOGY.ro.md) · [Dovezi](../installer/e2-source/EVIDENCE.json)

Aplicați patch-ul incremental E2 o singură dată peste arborele verificat R4.1. Cele 168 de commituri private documentează proveniența. Nu se adaugă patch-uri active de platformă.

[MacBookPro9,1 · S26 · investigație încheiată](../build-e/s26-source/README.ro.md) · [Istoric complet](../build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](../build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](../build-e/s26-source/BUILD.ro.md) · [Dovezi](../build-e/s26-source/EVIDENCE.json)

S26 are 55 de intervenții HAO, 11 în Cryptex și 3 pe Data. Cele două gărzi Metal G5 și G6 au consumatori diferiți.

**Istoric până la S24**

[MBP9,1 S24 · SATA intern](../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../build-e/s23-source/BUILD.ro.md)

[Registrul S24](../build-e/s23-source/REGISTRY.json) leagă 69 de înregistrări de 68 de căi distincte. G5 și G6 au roluri diferite. Cele două propuneri rămân inactive.

[S19 · istoric](../build-e/s19-source/STATUS.ro.md) · [Core2 R11](../core2/r11-source/STATUS.ro.md) · [Installer R4.1-D/R3](../installer/r4.1-d-vm/STATUS.ro.md)

[English](PATCHES.md) · [JSON](PATCHES.json) · [Probleme](../governance/ISSUES.ro.md)

**9 decembrie 2026 — R6E.** 47 familii logice MBP9,1/comune; inventar local 24 intervenții contabilizate. Nu manifest instalabil.

[Checkpoint R6E](../build-e/CHECKPOINT-20261209-R6E.ro.md) · [Surse R6E](../build-e/r6e-source/README.ro.md) · [Core 2 separat](../core2/SOURCE-STATUS.ro.md)

| Familie | Stare | Probleme asociate | Material |
|---|---|---|---|
| Intrare tipizată xcrun (`GG-PATCH-CORE-XCRUN-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-36, GG-ISSUE-35A | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| Provider tipizat versiuni dyld (`GG-PATCH-CORE-DYLD-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-20 | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) |
| ABI descriptori Metal și activare la cerere (`GG-PATCH-GFX-ABI-001`) | Activ raportat | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16, GG-ISSUE-16B | [Sursă](../build-e/r6e-source/README.ro.md) |
| ABI Boolean îngust IconServices (`GG-PATCH-UI-BOOL-001`) | Reconciliere necesară | GG-ISSUE-07A | [Registru](../governance/ISSUES.ro.md) |
| Compatibilitate Metal Binary Archive (`GG-PATCH-GFX-ARCHIVE-001`) | Activ raportat | GG-ISSUE-16A, GG-ISSUE-16, GG-ISSUE-12, GG-ISSUE-16B, GG-ISSUE-44 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Lowering framebuffer Intel Ivy Bridge (`GG-PATCH-GPU-IVY-FB-001`) | Activ raportat | GG-ISSUE-14, GG-ISSUE-16B, GG-ISSUE-07 | [Sursă](../build-e/r3-source/export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) |
| Framebuffer Kepler și ordinea Intel/Kepler (`GG-PATCH-GPU-KEPLER-FB-001`) | Activ raportat | GG-ISSUE-14A, GG-ISSUE-07, GG-ISSUE-23A, GG-ISSUE-33A, GG-ISSUE-16B, GG-ISSUE-17, GG-ISSUE-18, GG-ISSUE-27A | [Sursă](../build-e/r6e-source/README.ro.md) |
| Compatibilitate self-exec a linkerului (`GG-PATCH-CORE-REEXEC-001`) | Activ raportat | GG-ISSUE-35, GG-ISSUE-35A, GG-ISSUE-36, GG-ISSUE-43, GG-ISSUE-43A | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) |
| Coerența interfețelor și thunk-urilor SwiftUI (`GG-PATCH-SWIFT-INTERFACE-001`) | Activ raportat | GG-ISSUE-20, GG-ISSUE-25, GG-ISSUE-24 | [Sursă](../build-e/r3-source/export/R3-active/02-swift-if/units/) |
| Contract stackpack WeatherKit (`GG-PATCH-SWIFT-STACKPACK-001`) | Activ raportat | GG-ISSUE-20, GG-ISSUE-22, GG-ISSUE-22A, GG-ISSUE-26 | [Sursă](../build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) |
| ABI Foundation Calendar/DateComponents (`GG-PATCH-SWIFT-CALENDAR-001`) | Reconciliere necesară | GG-ISSUE-29, GG-ISSUE-30 | [Sursă](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| ABI SkyLight butoane (`GG-PATCH-UI-INPUT-001`) | Reconciliere necesară | GG-ISSUE-09, GG-ISSUE-10 | [Sursă](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| ABI SkyLight modificatori (`GG-PATCH-UI-INPUT-002`) | Reconciliere necesară | GG-ISSUE-13 | [Sursă](../build-e/r3-source/export/R3-active/03-definitions-dock/generator/) |
| Candidat compatibilitate CoreWiFi (`GG-PATCH-NET-COREWIFI-001`) | Reconciliere necesară | GG-ISSUE-31, GG-ISSUE-32 | [Registru](../governance/ISSUES.ro.md) |
| Adaptare textură ColorRamps legacy (`GG-PATCH-GFX-COLORRAMPS-001`) | Activ raportat | GG-ISSUE-27, GG-ISSUE-27A | [Sursă](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| Experiment shadere AIR / mini-hartă (`GG-PATCH-GFX-AIR-MINIMAP-001`) | Referință istorică | GG-ISSUE-15, GG-ISSUE-28 | [Registru](../governance/ISSUES.ro.md) |
| Adaptare texturi ASTC legacy (`GG-PATCH-GFX-ASTC-001`) | Activ raportat | GG-ISSUE-28, GG-ISSUE-27, GG-ISSUE-27A | [Sursă](../build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/) |
| Contracte interfață overlay FN MenuBarAgent (`GG-PATCH-SWIFT-OSD-001`) | Candidat privat | GG-ISSUE-25A | [Registru](../governance/ISSUES.ro.md) |
| Candidat acoperire interfețe Xcode (`GG-PATCH-SWIFT-XCODE-001`) | Candidat privat | GG-ISSUE-36A, GG-ISSUE-20 | [Registru](../governance/ISSUES.ro.md) |
| Cercetare identitate executabil rutat (`GG-PATCH-CORE-EXECIDENT-001`) | Cercetare | GG-ISSUE-36B, GG-ISSUE-36A | [Registru](../governance/ISSUES.ro.md) |
| ABI Boolean egalitate procese Dock (`GG-PATCH-UI-CPS-001`) | Activ raportat | GG-ISSUE-11, GG-ISSUE-20 | [Sursă](../build-e/r4-source/README.ro.md) |
| Ordinea semnăturilor native generate (`GG-PATCH-CORE-AGGSPI-001`) | Activ raportat | GG-ISSUE-46, GG-ISSUE-20, GG-ISSUE-43, GG-ISSUE-46A | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Cercetare contract display compositor (`GG-PATCH-GFX-WSG-001`) | Activ raportat | GG-ISSUE-45, GG-ISSUE-03, GG-ISSUE-16B, GG-ISSUE-45A, GG-ISSUE-45B | [Sursă](../build-e/r4-source/README.ro.md) |
| Rezolvare coerentă importuri opționale de date (`GG-PATCH-CORE-UNRESOLVED-DATA-001`) | Activ raportat | GG-ISSUE-22B, GG-ISSUE-47 | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) |
| Compatibilitate preferință arhitectură Python CLT (`GG-PATCH-CORE-SPAWN-ARMPREF-001`) | Activ raportat | GG-ISSUE-35B, GG-ISSUE-35C, GG-ISSUE-43A | [Sursă](../build-e/r3-source/export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) |
| Candidat rută drivere kernel FAT/exFAT (`GG-PATCH-FS-FAT-001`) | Activ raportat | GG-ISSUE-34, GG-ISSUE-34A | [Sursă](../build-e/r4-source/README.ro.md) |
| Cercetare compatibilitate NTFS / FSKit (`GG-PATCH-FS-NTFS-001`) | Cercetare | GG-ISSUE-34, GG-ISSUE-39A | [Registru](../governance/ISSUES.ro.md) |
| Coerența bufferelor GPU (`GG-PATCH-GFX-BUFCOH-001`) | Activ raportat | GG-ISSUE-17, GG-ISSUE-16B, GG-ISSUE-18 | [Sursă](../build-e/r4-source/README.ro.md) |
| Compatibilitatea descriptorilor de textură (`GG-PATCH-GFX-TEXGUARD-001`) | Activ raportat | GG-ISSUE-27A, GG-ISSUE-16C | [Sursă](../build-e/r4-source/README.ro.md) |
| Orientarea comenzilor și pictogramelor (`GG-PATCH-UI-RTL-001`) | Activ raportat | GG-ISSUE-24, GG-ISSUE-25A | [Sursă](../build-e/r4-source/README.ro.md) |
| Integrarea NTFS la pornire (`GG-PATCH-FS-NTFS-FUSE-001`) | Activ raportat | GG-ISSUE-34B, GG-ISSUE-34C | [Sursă](../build-e/r6e-source/README.ro.md) |
| Compatibilitate depth/stencil (`GG-PATCH-GFX-DSGUARD-001`) | Activ raportat | GG-ISSUE-27A | [Sursă](../build-e/r6e-source/README.ro.md) |
| ABI rezultate generice Swift native (`GG-PATCH-SWIFT-GENRES-001`) | Activ raportat | GG-ISSUE-46A, GG-ISSUE-46B | [Sursă](../build-e/r6e-source/README.ro.md) |
| Gardă CPU/grafică (`GG-PATCH-GFX-CPUGUARD-001`) | Activ raportat | GG-ISSUE-27A, GG-ISSUE-16 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Gardă ciclul OpenGL (`GG-PATCH-GFX-GLPIN-001`) | Activ raportat | GG-ISSUE-45A, GG-ISSUE-45C | [Sursă](../build-e/r6e-source/README.ro.md) |
| Admitere și exporturi Metal native (`GG-PATCH-GFX-NATIVEADMIT-001`) | Activ raportat | GG-ISSUE-02A, GG-ISSUE-16C, GG-ISSUE-45E | [Sursă](../build-e/r6e-source/README.ro.md) |
| Gol compatibilitate Objective-C nativă (`GG-PATCH-CORE-OBJC-GAP-001`) | Activ raportat | GG-ISSUE-48 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Felia de lansare și proiecția icoanelor (`GG-PATCH-UI-LSSLICE-001`) | Activ raportat | GG-ISSUE-36C, GG-ISSUE-36 | [Sursă](../build-e/r6e-source/README.ro.md) |
| ABI rezultat Swift error imbricat (`GG-PATCH-SWIFT-ERRBOX-001`) | Cercetare | GG-ISSUE-46A, GG-ISSUE-46B | [Sursă](../build-e/r6e-source/README.ro.md) |
| Diagnostic binder leneș clasic (`GG-PATCH-CORE-STUB-BINDER-001`) | Cercetare | GG-ISSUE-35C | [Sursă](../build-e/r6e-source/README.ro.md) |
| ABI vector/string C++ (`GG-PATCH-USD-CXXSTR-VEC-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Compatibilitate RTTI C++ (`GG-PATCH-USD-CXX-TYPEINFO-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Domeniu guest OpenUSD coerent (`GG-PATCH-USD-USD-GUEST-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Starea inițializării metadatelor Swift (`GG-PATCH-USD-SWIFT-LAYOUT-STATE-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Masca datelor claselor Objective-C (`GG-PATCH-USD-OBJC-DATA-MASK-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Notificarea imaginilor guest (`GG-PATCH-USD-DYLD-IMAGE-NOTIFY-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |
| Pregătire colectivă Objective-C (`GG-PATCH-USD-OBJC-BATCH-PREPARE-001`) | Cercetare | GG-ISSUE-47 | [Sursă](../build-e/r6e-source/README.ro.md) |

Detaliile reviziilor, limitele și dovezile rămân în JSON. Candidații USDZ/AirDrop/S2 nu sunt reparații fizic acceptate. Core 2 are registru propriu și rețete cu aplicabilitate distinctă.

## 10 decembrie — delta raportată S3/K1g

Registru local 62 rețete / 48 active contabilizate; L1 06–21 și K1g instalate conform raportului. Tabelul canonic de mai sus rămâne R6E până la reconcilierea exactă a surselor/inventarului; fără activare automată. [Checkpoint](../build-e/CHECKPOINT-20261210-S3-K1g.ro.md).

**A1 17:55 EET:** K1g instalat, neacceptat; TEXVIEW 6/0 și rampă OK raportate, fundal dinamic Vremea absent. `GG-LEGACY-METAL-AIR-AMPLIFICATION` este candidat pe traseul compilatorului, neconstruit și neadmis. Acceptanța S3 neschimbată. Șapte manifeste verificate; filiația sursă R1 încă de integrat. [Checkpoint](../build-e/CHECKPOINT-20261210-S3-K1g.ro.md).

## Inventar R2 ulterior — 10 decembrie 20:45 (reconciliat la 11 decembrie)

65 probleme locale raportate, 64 înregistrări de rețetă, 49 active contabilizate; 62/62/48 este inventarul datat 17:55. [Registrul](../build-e/s4-source/evidence/registry/GG-PATCH-REGISTRY-R1.json) R2 ulterior și [indexul bazelor active](../source-closure/ACTIVE-BASELINES.ro.md) consemnează inventarul, nu 49 patch-uri calificate independent. Proprietarul a confirmat ulterior Vremea și transmiterea AirDrop; recepția și delta exactă instalată rămân deschise. Fără activare automată.

[Fișa R6H și sursele C2-L6/K1k](../core2/r6h-source/BUILD.ro.md)
