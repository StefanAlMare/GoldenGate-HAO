# Pachete hardware pentru motorul comun Golden Gate

[MacBookPro9,1 · S26 · investigație încheiată](../../build-e/s26-source/README.ro.md) · [Istoric complet](../../build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](../../build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](../../build-e/s26-source/BUILD.ro.md) · [Dovezi](../../build-e/s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

**Istoric până la S24**

[MBP9,1 S24 · SATA intern](../../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../../build-e/s23-source/BUILD.ro.md)

[English](README.md) · [Catalog hardware](../README.ro.md) · [Installer universal](../../installer/README.ro.md)

Aceste pachete **de surse și manifest** organizează codul și dovezile deja publicate, fără a duplica runtime-ul sau fișierele donatoare. Nu sunt kituri instalabile. Fiecare descriptor fixează referințele Git ale surselor, criteriile hardware, dependențele și limitele. Versiunile istorice sunt dovezi de proveniență, nu condiții permanente de eligibilitate. Motorul GG-I01/GG-I07 trebuie să reconcilieze capabilitățile, ABI-ul, dependențele și conflictele, să genereze artefactele și să verifice rollback înainte de autorizare. Nicio activare automată și nicio scriere EFI.

## Profile fizice

| Profil | Manifest | Runtime |
|---|---|---|
| MacBookPro9,1 | [Pachet sursă](platforms/GG-APPLE-MBP91.json) | `cpu/ivy-bridge-avx` |
| ASUS P5Q / Q9300 / GTX780Ti | [Pachet sursă](platforms/GG-PC-P5Q-Q9300-GTX780Ti.json) | `cpu/penryn-nonavx` |

## Module pe componente

| Componentă | Manifest | Domeniu și limite |
|---|---|---|
| Fundația HAO originală | [JSON](foundation/hao-original/PACKAGE.json) | Fundație upstream comună; păstrează MIT și ABI-ul efectiv. Selectează o singură variantă runtime compatibilă. |
| Runtime Intel Ivy Bridge / AVX | [JSON](cpu/ivy-bridge-avx/PACKAGE.json) | MBP9,1 S24. Sursa L17 a fost reprodusă. Compilarea integrală cere SDK-ul potrivit. Păstrați AOT Ivy Bridge separat de Penryn. |
| Runtime Intel Penryn / non-AVX | [JSON](cpu/penryn-nonavx/PACKAGE.json) | 36 pre/postimagini verificate; delte ordonate, fără suprapunerea P1–P3. Runtime calificat sub Tahoe, boot Golden observat; JIT JSC reactivat raportat în R6F, dovada DFG/FTL și reproducerea integrală restante. |
| Intel HD 4000 / Ivy Bridge | [JSON](graphics/intel-hd4000/PACKAGE.json) | Cinci surse istorice lowerer verificate 5/5 față de ZIP-ul încorporat; utilitar build cu gărzi disponibil. Binar exact raportat, verificarea independentă și bonul brut build restante. |
| NVIDIA Kepler — surse comune Metal | [JSON](graphics/kepler-common/PACKAGE.json) | Familii sursă reutilizabile, nu binar combinat unic. Selectează providerul și runtime-ul coerent pentru topologie; reviziile R6E și Core 2 diferă. |
| Kepler GT 650M / dual-GPU GMUX | [JSON](graphics/kepler-gmux/PACKAGE.json) | Păstrează inițializarea Intel/GMUX validată. Reproducerea identică K1f-ds4 raportată; șapte manifeste checksum A1 verificate. K1g instalat, dar neacceptat: fundal dinamic Vremea absent, blocaj raportat la metadatele compilatorului. Surse R1 restante. |
| Kepler GTX 780 Ti / GPU unic | [JSON](graphics/kepler-single-gpu/PACKAGE.json) | Scheduler clasic și integrare ingress/carrier raportate; R6 PCQ/Kepler r3, navigare Safari și 96/96 pipeline-uri raportate. Fără GMUX. Bonuri brute și reutilizare generală cache restante; adaptarea purtătorului cere excepție explicită. |
| P45 / ICH10R fără VT-d — USB 2 | [JSON](platform/p45-ich10-ehci/PACKAGE.json) | USB 2 confirmat de proprietar pe Darwin 27.2.0. Propunere EFI specifică buildului, fără scrieri automate sau reutilizare oarbă. |
| Controler USB 3 FL1100 | [JSON](usb/fl1100/PACKAGE.json) | USB 3 în sistem raportat. Controlerul preboot și ruta USB boot rămân necalificate separat. |
| Familie Wi-Fi Broadcom | [JSON](network/broadcom-wifi/PACKAGE.json) | Wi-Fi Core 2 BCM94360 recuperat cu SimpleBCM (confirmat de proprietar); implementarea și configurația de pornire nepublicate. Dovezi MBP9,1 păstrate; fără afirmație de reproducere publică pentru implementarea nepublicată. Doar MBP9,1: biblioteca x86_64 pentru metoda lipsă a fost reprodusă. Reconectarea la pornire și la trezire se verifică separat. |
| Controlere Ethernet | [JSON](network/ethernet/PACKAGE.json) | Ethernet și SSH Core 2 raportate; controlerul/driverul exact trebuie detectat. Referințele X550/RTL8168 rămân distincte. |
| Module controlere Bluetooth | [JSON](bluetooth/controllers/PACKAGE.json) | Detectează controlerul real și separă dovezile Wi-Fi, pairing, sleep și firmware. Fără driver netestat. |
| Module codec audio | [JSON](audio/codecs/PACKAGE.json) | Codec/layout și provider original exact obligatorii; fără AppleHDA copiat sau selectare automată SimpleHDA. |
| Montare FAT32/exFAT nativă | [JSON](storage/fat-exfat/PACKAGE.json) | Rețetă MIT upstream completă și teste. Dovezi MBP delimitate; aplicare Core 2 netestată. Nu rula scriptul istoric pe disc. |
| NTFS prin macFUSE și NTFS-3G | [JSON](storage/ntfs-macfuse/PACKAGE.json) | BOOTCAMP RW raportat pe MBP; NTFS read-write demonstrat pe Core 2 înaintea actualizării portului, Portfile activ recuperat. Martor RW după update restant. Configurația de pornire nepublicată; fără RW nesigur. |
| Integrarea uneltelor de dezvoltare Intel | [JSON](toolchain/native-intel/PACKAGE.json) | MBP Command+B confirmat după mutarea pe Data; bonul istoric Swift Build nativ identifică revizia upstream fixată și șapte dependențe. Sursa urmărită Core2 concordă cu upstream (1310/1310), același commit; checkout swift-system observat diferit. Lock-urile reale per platformă, compilarea/linkarea, bonurile brute și SwiftPM xcodebuild deschise. Surse istorice migrare/LD recuperate; 78bee270 este prefixul SHA-256 al serviciului nativ, nu commit. |
| Familii grafice AMD — referințe de cercetare | [JSON](graphics/amd-reference/PACKAGE.json) | Rezultatele Radeon/GCN externe sunt distincte; fără admitere locală sau import executabil. Adaugă modul GPU separat după calificare independentă. |
| Intel Iris Xe — referință de cercetare | [JSON](graphics/iris-xe-reference/PACKAGE.json) | Doar cercetare externă; fără calificare locală sau import driver. |

[Index structurat și verificări](PACKAGES.json). Sursele comune rămân în arhivele originale și nu se combină automat. Un modul lipsă sau neverificat blochează numai selecția relevantă; nu devine PASS.
