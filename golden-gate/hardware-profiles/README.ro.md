# Catalogul hardware Golden Gate

[Inventar Intel · 23 decembrie 2026](index/README.ro.md) · [Indice comun Installer și Repair](index/index.json) · [Dovezi externe](index/external.json)

121 de modele Intel, 16 variante și 3 VM separate. Selecția automată rămâne dezactivată. Cele trei amprente concordante privesc exclusiv MacBookPro9,2 pe 26B131.

[MacBookPro9,1 · S26 · investigație încheiată](../build-e/s26-source/README.ro.md) · [Istoric complet](../build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](../build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](../build-e/s26-source/BUILD.ro.md) · [Dovezi](../build-e/s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

**Istoric până la S24**

**20.12.2026 · S24.** Proprietarul a acceptat S24 pe un MacBookPro9,1 cu SATA intern. S23 este reperul anterior. După pornire au trecut 17 probe. Separat, 39 de verificări de integritate au trecut, 0 diferențe și 17 intrări Preboot necitite. **AMFI este oprit pe sistemul testat.**

[MBP9,1 S24 · SATA intern](../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../build-e/s23-source/BUILD.ro.md)

**2026-12-09 — inventar de dovezi, NU pachete instalabile.**

[English](README.md) · [Date structurate](CATALOG.json) · [Registrul patch-urilor](../patch-registry/PATCHES.ro.md) · [Arhitectură](../governance/ARCHITECTURE.ro.md)

Catalogul colectează configurații fizice cu dovezi documentate, inclusiv rezultate externe și limitări. Existența unei intrări nu înseamnă că HAO-ul nostru o suportă. Pachetele Apple sunt selectate după modelul fizic și componente; Hackintosh după componentele reale, nu după SMBIOS. Rețetele comune se reutilizează, nu se multiplică per model.

## Mac-uri originale

### [MacBookPro9,1](apple/MacBookPro9,1.ro.md)

**StefanAlMare / Golden Gate** · `OWN_PROFILE_DRAFT` · 26B131 / macOS 27.2.1

Ivy Bridge i7-3615QM; Intel HD 4000 + GeForce GT 650M / GMUX.

S3 23 PASS/0 FAIL/2 NOT_VERIFIED acceptanță fizică raportată: CMIO, indicator verde și compilator Metal recuperate în fereastra observată; Finder Rețea reapărut fără patch. K1g instalat, dar neacceptat: fundal dinamic Vremea absent la 17:15, refuz raportat al metadatei AIR în compilatorul GeForce vechi.

[S3/K1g](../build-e/CHECKPOINT-20261210-S3-K1g.ro.md) · [Predare surse](../build-e/s3-k1g-source/README.ro.md) · [JSON](apple/MacBookPro9,1.json).

**S10 · 11.12.2026.** Bon fizic 68 PASS / 0 FAIL / 0 NOT_VERIFIED, K1n/L6/r5i. AirDrop TX și RX au trecut cu SHA-256 concordant la receptor. Dublura de descoperire în modul Everyone (GG-ISS-068) rămâne deschisă. Vremea dinamică a fost observată anterior, în domeniul consemnat. Find My și revenirea fizică rămân deschise. [S10](../build-e/s10-source/STATUS.ro.md)

### [MacBookPro9,2](apple/MacBookPro9,2.json)

**lythka / HAO** · `UPSTREAM_REFERENCE` · 26B131 / macOS 27.2.1

Ivy Bridge; Intel HD 4000.

Upstream raportează boot fizic, HD4000 accelerat inclusiv cercetare argument buffers/ASTC, Wi-Fi reconectat, Bluetooth împerecheat, audio și sleep/wake. Monitoarele externe, căștile, Thunderbolt și actualizările nu erau testate în raportul citat. Nu este test propriu.

[Sursa testelor](https://github.com/lythka/hao/blob/dde50c388e6e87c9dc7d1c97c12ddd36e74bc3fc/docs/progress.md) · [Licență](https://github.com/lythka/hao/blob/dde50c388e6e87c9dc7d1c97c12ddd36e74bc3fc/LICENSE).
MIT pentru sursa HAO originală, nu pentru fișierele donatoare Apple. Reutilizare upstream prioritară; fără import suplimentar acum.

### [MacPro6,1](apple/MacPro6,1.json)

**cook0001 / OpenCore-Patcher-GoldenGate** · `REFERENCE_ONLY_ARCHITECTURE_CONFLICT` · 26B131 / macOS 27.2.1

Xeon E5-1680 v2; 2 × AMD FirePro D500 / GCN (1002:679e).

Autorul raportează boot fizic USB, desktop la 2560×1440 și 9/9 probe pixel pentru puntea GCN discretă. Traseu de cercetare x86_64 nativ diferit, modificări de sistem și fork OCLP; nu dovedește compatibilitate HAO. Doar observații și metodologie; fără bypass, patch Apple sau import fork.

[Sursa testelor](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/blob/6cecdac4630d0c04eeef5634b96aa06f010c6358/docs/GOLDENGATE-RD.md) · [Licență](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/blob/6cecdac4630d0c04eeef5634b96aa06f010c6358/LICENSE.txt).
LICENSE.txt conține termenii BSD cu patru clauze Dortania. Drepturile muncii noi și ale dependențelor proprietare necesită audit.

### MacPro5,1 · 2 × Xeon E5645 · FirePro W5100

[Mac Pro 5,1 · FirePro W5100](../mac-pro-5-1-w5100/README.ro.md) · [Instalare](../mac-pro-5-1-w5100/INSTALL.ro.md) · [Reparații](../mac-pro-5-1-w5100/REPAIRS.ro.md) · [Compilare și limite](../mac-pro-5-1-w5100/BUILD.ro.md) · [Dovezi](../mac-pro-5-1-w5100/EVIDENCE.json)

**[Profil fizic](apple/MacPro5,1-2xE5645-W5100.json) · 26C62.** Westmere la 2,40 GHz, fără AVX, 16 GB. FirePro W5100 4 GB are ID-ul real `1002:6649`. OpenCore prezintă `1002:665c`. Configurația observată completează modelul istoric MacPro5,1. Activarea automată rămâne oprită.

Al doilea calculator instalat fizic de pe USB, după ASUS P8Z77-V, și primul Mac original pe acest traseu. Instalare asistată pe SSD-ul Apple intern de 121 GB. Proprietarul a acceptat sistemul pe 30 decembrie. Toate cele nouă intervenții instalate sunt confirmate în limitele probelor raportate. Pentru MP-9, XCTest și Swift Testing au trecut împreună după repornire. Proprietarul a închis dezvoltarea pentru acest Mac pe 27.3 (26C62). Find My rămâne o limită cunoscută (GG-ISS-392). Upgrade fizic necalificat.

## Hackintosh

### [ASUS P8Z77-V / Core i7-3770K / RX 580 8 GB](../ivy-bridge-rx580/README.ro.md)

**StefanAlMare / Golden Gate** · `PHYSICAL_USE_CONFIRMED_EXPERIMENTAL` · 26C62 → 26C91

Ivy Bridge fără AVX2, 16 GB DDR3, Polaris, DisplayPort la 144 Hz, Broadcom BCM4360. La instalarea inițială a versiunii 27.3 pe SSD-ul extern de 256 GB am verificat grafica Metal, USB 2, reconectarea automată la Wi-Fi și deblocarea cu Apple Watch după trezire.

[Upgrade-ul asistat de pe USB la 27.3.1](../ivy-bridge-rx580/UPGRADE.ro.md) a păstrat datele utilizatorului. Proprietarul a confirmat imaginea, camera Logitech C930e pe USB 2, Vremea, MacPorts și meniul grafic OpenCore. Pe 1 ianuarie 2027 la 19:07, după repornire, Safari și Firefox redau simultan clipuri YouTube în 4K. Proprietarul a confirmat și aplicația Mesaje, deblocarea cu Apple Watch și compilarea unui proiect în Xcode. Lucrul la acest PC s-a încheiat pentru 27.3.1. Montarea la rece cu noul adaptor rămâne neprobată. Activarea automată rămâne oprită.

[Configurație](hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [PC-1–PC-6 pe 27.3](../ivy-bridge-rx580/REPAIRS.ro.md#pc-1) · [PC-7–PC-10 pe 27.3.1](../ivy-bridge-rx580/REPAIRS.ro.md#pc-7) · [Compilare](../ivy-bridge-rx580/BUILD.ro.md) · [Dovezi](../ivy-bridge-rx580/EVIDENCE.json)

### [ASUS P5Q / Q9300 / GTX 780 Ti](hackintosh/ASUS-P5Q-Q9300-GTX780Ti.ro.md)

**StefanAlMare / Golden Gate** · `PHYSICAL_BOOT_CONFIRMED_EXPERIMENTAL` · 26B131

Core 2 Penryn fără AVX/SSE4.2/POPCNT native; 8 GB DDR2; Kepler GK110B. Profilul HAO comun Penryn, 58/58 probe sub Tahoe, boot Golden confirmat de proprietar. Desktop, accelerare, USB 2 și Ethernet/SSH raportate. R4 raportează recuperarea Wi-Fi, NTFS read-write, xcrun/clang și Safari Configurări. R122 adaugă navigarea Safari delimitată, JIT reactivat, CoreWiFi/CoreSpotlight și compilarea C/C++/Objective-C raportată. Calificarea integrală rămâne deschisă; bonuri R6.2 recuperate. [Dosar R122](../core2/archive/source-review/R6-R122/README.ro.md).

[Dosar Core 2](../core2/README.ro.md) · [Surse](../core2/SOURCE-STATUS.ro.md) · [JSON](hackintosh/ASUS-P5Q-Q9300-GTX780Ti.json).

### [Dell Vostro 3520](hackintosh/Dell-Vostro-3520.json)

**Henrique / henriquejsza** · `REFERENCE_ONLY_PENDING_RECIPE_REVIEW` · 26B131 / macOS 27.2.1

Intel Core i5-1235U / Alder Lake; Intel Iris Xe 8086:46a8 (80 EU). 

Desktop fizic în configurație safe și Iris Xe Metal 2 raportate, filiație NootedGreen/VostroXe. Rețeta este experimental/validated=false; workaround-ul grafic și driverele Apple TGL modificate contravin E0. Fără import automat EFI/driver.

[Sursa testelor](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md) · [Licență](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/LICENSE).
Notificare MIT la rădăcină moștenită din HAO. Adaosurile independente și dependențele se verifică separat; fișierele Apple excluse.

### [MSI B460M PRO / RX580](hackintosh/MSI-B460M-RX580.json)

**Moon Tran / moony-agent** · `REFERENCE_ONLY_PENDING_RECIPE_REVIEW` · 26B131 / macOS 27.2.1

Intel Core i5-10400 / Comet Lake; AMD Radeon RX 580 / Polaris + Intel UHD 630 (listed). Intel AX210 / AirportItlwm; Intel AX210 / IntelBluetoothFirmware, IntelBTPatcher, BlueToolFixup; Realtek ALC892; Realtek 8168

19/19 probe instrucțiuni CPU, Metal/OpenGL/OpenCL RX580 nativ și tradus, H.264/HEVC și audio analogic raportate; componente de rețea documentate. Validarea completă la instalare curată a perifericelor și desktopului rămâne deschisă în README. SMBIOS MacPro7,1 nu este un MacPro7,1 autentic. Fără import integral runtime/EFI.

[Sursa testelor](https://github.com/minhnhan-tran/macOS27-HacktinMac/blob/d120d2f616de3ca1b69821f82cb3184e6e36fcf6/README.md) · [Licență](https://github.com/minhnhan-tran/macOS27-HacktinMac/blob/d120d2f616de3ca1b69821f82cb3184e6e36fcf6/LICENSE).
Notificare MIT la rădăcină de la lythka; se verifică exact modificările Moon Tran și licențele kext/donator.

### [ASUS WS X299 Sage/10G / Radeon VII](hackintosh/ASUS-X299-RadeonVII.json)

**KGP / kgp-macPro / Codex** · `REFERENCE_ONLY_PERMISSION_AND_ARCHITECTURE` · 26B131 / macOS 27.2.1

Intel Core i9-7980XE; AMD Radeon VII / Vega 20. BCM943602CDP / SimpleBCM; BCM_20703A1 (native reported); Realtek ALC S1220A / SimpleHDA 1.0.2 (optical audio test); Intel X550-AT2 / IntelLucy

Desktop fizic, Control Center, Vremea, icoane dinamice/widgeturi și realizări media/grafice Radeon VII; Wi-Fi și audio optic raportate din experimental.3. Experimental.4 nelansat la revizia citată; flicker persistă. A/B separat al shaderelor negativ. Modificările RenderBox.framework nu sunt permise în ruta E0. Fără binare externe sau EFI copiat.

[Sursa testelor](https://github.com/kgp-macPro/HAO-X299/blob/6201de8664a70b6173fef0a8ebb56af12b9c3376/README.md).
Nu este verificată o licență generală a proiectului; MIT upstream privește sursa HAO originală. Permisiune pentru materialul nou ambiguu; payloadurile proprietare excluse.

## Catalog pe componente

| Familie / componentă | Dovezi și limite | Stare |
|---|---|---|
| graphics: Intel HD 4000 / Ivy Bridge | Capabilitate Metal legacy comună; inițializarea dual-GPU rămâne specifică profilului. | `OWN_AND_UPSTREAM_SCOPED` |
| graphics: NVIDIA GT 650M / Kepler + GMUX | Închidere fizică delimitată a pâlpâirii GT650M în R4; contracte GPU/topologie distincte. | `OWN_SCOPED` |
| graphics: AMD FirePro D500 / GCN | Probe pixel externe pe altă arhitectură; fără driver Apple modificat. | `REFERENCE_ONLY` |
| graphics: Intel Iris Xe 8086:46a8 | Desktop experimental raportat; fără import driver. | `REFERENCE_ONLY` |
| graphics: AMD RX580 / Polaris | Probe documentate render/compute/media; izolare provider și test hardware exact. | `REFERENCE_ONLY` |
| graphics: AMD Radeon VII / Vega 20 | Grafică/media documentate, flicker deschis; dovezi diferențiale, nu framework modificat. | `REFERENCE_ONLY` |
| wifi: Broadcom / SimpleBCM | ID PCI, firmware, build și release driver exact obligatorii. KGP raportează Broadcom conectat; fără dovadă nouă locală auto-join. | `DEPENDENCY_REFERENCE` |
| wifi: Intel AX210 / AirportItlwm | Componentă documentată; fork exact și validare asociere/wake restante. | `REFERENCE_ONLY` |
| bluetooth: Broadcom BCM_20703A1 | Controler nativ raportat; verificare transport, firmware, pairing și wake separat. | `REFERENCE_ONLY` |
| bluetooth: Intel AX210 Bluetooth | Separă firmware, rutare USB și compatibilitatea Bluetooth de Wi-Fi. | `REFERENCE_ONLY` |
| audio: SimpleHDA / Realtek ALC S1220A | Ieșire optică fizică raportată cu 1.0.2; doar versiunea exactă, fără acceptare automată a celor noi. | `DEPENDENCY_REFERENCE` |
| audio: Realtek ALC892 / AppleALC | Audio analogic raportat; AppleHDA donator proprietar separat; validare codec/layout. | `REFERENCE_ONLY` |
| ethernet: Intel X550-AT2 / IntelLucy | Controler documentat; verificare sursă, revizie, trafic/sleep. | `REFERENCE_ONLY` |
| ethernet: Realtek 8168 | Hardware enumerat; dovadă funcțională necesară înainte de admitere. | `REFERENCE_ONLY` |

[Manifest componente și dependențe](components/COMPONENTS.json)

## Licențe și dependențe

| Sursă | Decizie |
|---|---|
| [HAO](https://github.com/lythka/hao) | Fundație upstream; sursa MIT, intrările Apple separate. |
| [OCLP — matrice modele](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/docs/MODELS.md) | Inventar util pentru detectare hardware, nu dovadă HAO/macOS 27. Intrări oficiale originale. |
| [SimpleBCM — NOTICE](https://github.com/laobamac/SimpleBCM/blob/fcec84c2afb00d28ff85d33e241afd826dfb5ae0/NOTICE.md) | Referință externă; drepturi rezervate, componente Apple proprietare; fără redistribuire neautorizată. |
| [SimpleHDA — NOTICE](https://github.com/laobamac/SimpleHDA/blob/0748ca787d049bc75ef1e4ea46701ddc92f552b4/NOTICE.md) | Referință externă; 1.0.2 raportat pe X299, versiunile noi necesită test separat; fără redistribuire neautorizată. |

## Regulă de admitere

O sursă este evaluată după autor, revizie, licență exactă, hardware real, build, probe pozitive și negative, dependențe și rollback. Se preferă soluția upstream dacă există. Se integrează numai codul permis, adaptat, testat și aprobat; referințele externe nu devin automat rețete. Nu se distribuie fișiere Apple proprietare sau EFI personal. OCLP/PSP originale și EFI sub controlul proprietarului. Reconcilierea se face prin GG-I01/GG-I07. Un rezultat eșuat rămâne în registru, fără promovare.

Prima ediție nu este exhaustivă. Nicio contribuție executabilă externă nouă nu a fost admisă.

## Coexistență pe același disc

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în containerul APFS propriu, lângă macOS Tahoe existent pe același disc fizic. Verificările R3 raportează conservarea celorlalte partiții; proprietarul confirmă mediul de pornire OpenCore comun. Nu este o restaurare a întregului disc. Un grup de volume separat într-un container APFS existent rămâne o destinație distinctă, necalificată încă.

[Dovada Core 2](../core2/INSTALLATION-LAYOUT.ro.md).

## Pachete hardware pentru installer

[18 module și două profile sursă](packages/README.ro.md) · [Manifest structurat](packages/PACKAGES.json). Referințele sunt verificate, dar nu autorizează instalarea automată.

**Stare actuală — Core 2 R6H.** Citirea live Golden 26B131 confirmă C2-L6 și K1k. Bonul tranzacției indică r5h și selectarea `F4193AEB`; citirea live nu certifică acel snapshot. C2-L6 are 29 PASS / 0 FAIL / 2 INFO în calificarea Swift. R6G/C2-L1/r5g și bonul 14/0 rămân referința anterioară cu calificare mai largă. Camera, AirDrop, Vremea dinamică și revenirea fizică rămân deschise. [R6H](../core2/r6h-source/STATUS.ro.md)
