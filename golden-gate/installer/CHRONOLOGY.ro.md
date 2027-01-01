# Etapele Installer

[English](CHRONOLOGY.md) · [Installer](README.ro.md)

| Decembrie 2026 | Dovezi și limite |
|---|---|
| 14 | [R4.1](r4.1-source/STATUS.ro.md) a verificat primele patru schimbări peste HAO pentru destinație, selecția mediului, profil și plan. |
| 15 | [D](r4.1-d-vm/STATUS.ro.md) a pregătit discul virtual pe gazdă. Auditul a consemnat 144.798 de blocuri și 18 firmlink-uri. E1 a extins seria până la poziția 43. |
| 17 | Două construcții independente alpha.906 au fost comparate după conținut. Comparația nu se extinde la versiunile ulterioare. |
| 18 | E7 a ajuns la Recovery de pe mediu. ISS-118 a afectat volume reale la manipularea imaginilor. Raportul corectat îl înlocuiește pe cel inițial. |
| 19 | O eroare de copiere a întrerupt alpha.913. [Alpha.914, run-13](e2-source/STATUS.ro.md) a ajuns la desktop, Recovery original de pe disc și autentificare. ISS-126 a urmat după pregătirea versiunii. |
| 20 | Cele două rute private au coincis la toate cele 168 de poziții. [Laboratorul public](e2-source/BUILD.ro.md) a reprodus arborele redactat. Siguranța demontării, impunerea planului și recuperarea rămân deschise. |
| 21 | Cele 37 de reparații MBP91 au fost portate pe un runtime mai nou. Imaginea macOS 27.3 a eșuat de cinci ori și a trecut la rularea 6. |
| 22 | Alpha.915 a trecut testul de versiune. Instalarea run-15 s-a terminat după ce o bibliotecă lipsă a fost pusă manual. |
| 23 | [27.3 a ajuns pe desktop într-un VM](e3-source/STATUS.ro.md), cu reparații de probă și o repornire manuală. Sursa curată nu a fost tăiată și nici confirmată. |
| 26 | [ASUS P8Z77-V](../ivy-bridge-rx580/README.ro.md) · Prima instalare fizică de pe USB cu acest instalator al proiectului. OpenCore, Setup Assistant și desktop pe un SSD extern separat. USB 2 și reconectarea automată la Wi-Fi confirmate. |
| 27 | [Reparații RX 580 și HAO](../ivy-bridge-rx580/REPAIRS.ro.md) · Pâlpâirea a dispărut. Harta vântului din Vremea, browserele, Messages, conectarea la FaceTime, uneltele de dezvoltare și deblocarea cu ceasul au fost verificate. |
| 28 | [Somn, trezire și deblocare cu Apple Watch](../ivy-bridge-rx580/EVIDENCE.json) cu extensiile actuale. [Șase recompilări identice](../ivy-bridge-rx580/VERIFICATION.json). Instalatorul folosit pe PC rămâne privat. Upgrade-urile rămân netestate. |
| 29 | [Un singur stick USB pentru instalare și upgrade](README.ro.md). În VM am demonstrat reinstalarea aceleiași versiuni și recuperarea după întrerupere în scenariile testate. Urmează proba 27.3 → 27.3.1 cu verificarea păstrării datelor și a recuperării. Versiunea 27.3.1 rămâne necalificată fizic. |
| 29 | [MacPro5,1 · instalare asistată](../mac-pro-5-1-w5100/INSTALL.ro.md). După ASUS P8Z77-V, al doilea calculator instalat de pe USB și primul Mac original. Recovery, Terminal, EFI propriu și SSD Apple intern de 121 GB pe 27.3 (26C62). |
| 30 | [Nouă intervenții instalate](../mac-pro-5-1-w5100/REPAIRS.ro.md). Proprietarul a acceptat starea pentru utilizarea curentă. [Dovezi](../mac-pro-5-1-w5100/EVIDENCE.json) pentru toate cele nouă intervenții în limitele probelor raportate. La MP-9, după proba izolată și repornirea de la 19:23:43, XCTest și Swift Testing au trecut împreună la o rulare normală `swift test` pe sistemul instalat. La 20:18, proprietarul a închis dezvoltarea pentru acest Mac pe 27.3, cu limita cunoscută Find My (GG-ISS-392). Cele patru calculatoare ghidează [dezvoltarea comună](README.ro.md). Prima probă 27.3 → 27.3.1 este estimată pentru sfârșitul lui decembrie 2026 sau începutul lui ianuarie 2027. **UPGRADE din 917 și 918 poate șterge date.** |
| 31 | [ASUS P8Z77-V · primul upgrade pe un calculator fizic cu instalatorul nostru USB](../ivy-bridge-rx580/UPGRADE.ro.md). Trecerea de la 27.3 la 27.3.1 a păstrat datele utilizatorului. Calculatorul a pornit cu ecranul negru. |

| Ianuarie 2027 | Dovezi și limite |
|---|---|
| 1 · 16:07–16:16 | [PC-7 a readus imaginea pe ASUS](../ivy-bridge-rx580/REPAIRS.ro.md#pc-7). Proprietarul a confirmat o compilare în Xcode, camera Logitech C930e, Vremea și MacPorts. |
| 1 · 18:17–18:50 | Firefox și meniul OpenCore funcționau. [PC-8](../ivy-bridge-rx580/REPAIRS.ro.md#pc-8) reduce protecția întregului sistem. [PC-9](../ivy-bridge-rx580/REPAIRS.ro.md#pc-9) și [PC-10](../ivy-bridge-rx580/REPAIRS.ro.md#pc-10) au vizat cache-urile de traducere și Xcode. |
| 1 · [Verificarea proprietarului](../ivy-bridge-rx580/UPGRADE.ro.md) | La 19:07, după repornire, proprietarul a redat simultan clipuri YouTube în 4K în Safari și Firefox, a folosit Mesaje, a deblocat PC-ul cu Apple Watch și a compilat un proiect în Xcode. Lucrul la acest ASUS s-a încheiat pentru 27.3.1. Revenirea completă rămâne neprobată. |
| 1 · Recompilare separată | Pe un alt Mac Intel am obținut [aceleași amprente pentru șase biblioteci](../ivy-bridge-rx580/VERIFICATION-27.3.1.json). Comparația exclude instalatorul și sistemul de operare complet. |
