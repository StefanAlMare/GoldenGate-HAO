# Golden Gate pe ASUS P8Z77-V

[English](README.md) · [Reparații](REPAIRS.ro.md) · [Construire](BUILD.ro.md) · [EFI](EFI/README.md) · [Drepturi](RIGHTS.md) · [Dovezi](EVIDENCE.json) · [Registru](REGISTRY-DELTA.json)

**1 ianuarie 2027 · [Primul upgrade pe un calculator fizic cu instalatorul USB Golden Gate](UPGRADE.ro.md)**

Upgrade-ul de la 27.3 la 27.3.1 a păstrat datele utilizatorului. La început, ecranul a rămas negru. După o reparație separată, proprietarul a confirmat imaginea, o compilare în Xcode, camera, Vremea și MacPorts.

## 26–28 decembrie 2026 · Prima instalare de pe USB cu 27.3

Intel Core i7-3770K · Ivy Bridge fără AVX2 · 16 GB DDR3 · Radeon RX 580 8 GB

Pe 26 decembrie am pornit instalatorul de pe USB, am instalat macOS 27.3 (26C62) pe un SSD extern separat de 256 GB, am ales macOS în OpenCore și am parcurs Setup Assistant. Acesta este primul calculator pe care am ajuns la desktop cu instalatorul USB al proiectului. Au fost necesare intervenții manuale. [Fotografiile și relatarea inițială](https://www.insanelymac.com/forum/topic/363611-from-usb-to-the-desktop-%E2%80%94-my-first-old-school-installation-of-macos-golden-gate-273-on-an-intel-pc/?comment=2858322&do=findComment) arată instalarea. Rezultatele de mai jos includ reparațiile și verificările din următoarele două zile.

[HAO, dezvoltat de lythka](https://github.com/lythka/hao), rulează componentele arm64 din macOS. Aici publicăm sursele reparațiilor pentru 27.3. Instalatorul rămâne privat. **Nu folosiți această versiune experimentală pentru upgrade.** Protecțiile sistemului erau reduse. Adaptorul de montare folosit pe 27.3 a fost retras.

## Șase reparații pe 27.3

Fiecare bifă indică o reparație aplicată pe 27.3. [Rezultatele pe 27.3.1](UPGRADE.ro.md) provin din probe separate.

- [x] [**PC-1 · Safari deschide paginile**](REPAIRS.ro.md#pc-1) — IntelCommpage 0.2.1, HaoExec 0.4.0 și cinci intrări OpenCore.
- [x] [**PC-2 · USB 2 funcționează din nou**](REPAIRS.ro.md#pc-2) — Ambele controlere EHCI pe un sistem fără VT-d.
- [x] [**PC-3 · Imagine stabilă pe RX 580**](REPAIRS.ro.md#pc-3) — Accelerare Metal, Dock, Centrul de control și harta vântului din Vremea.
- [x] [**PC-4 · Cryptex refăcut**](REPAIRS.ro.md#pc-4) — Patru modificări în cache. Împreună cu PC-3, au eliminat căderile grafice. Între timp, adaptorul de montare inițial a fost înlocuit.
- [x] [**PC-5 · Messages și FaceTime rămân conectate**](REPAIRS.ro.md#pc-5) — Corecția din runtime permite și folosirea Xcode și SwiftPM.
- [x] [**PC-6 · Apple Watch deblochează PC-ul și după trezire**](REPAIRS.ro.md#pc-6) — Pe 28 decembrie am verificat împreună somnul, trezirea și deblocarea.

**Recompilare · 6/6 amprente SHA-256 identice.** Pe un alt Mac Intel am reconstruit ambii arbori Git și am compilat executabilele celor două extensii de nucleu și patru biblioteci. Toate coincid cu amprentele înregistrate pe ASUS cu 27.3. [Rezultate și limite](VERIFICATION.json) · [Ghid de compilare](BUILD.ro.md) · [Sume de control](SHA256SUMS)

## Hardware

[Profil hardware](../hardware-profiles/hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [Kexturi și exemplu EFI](EFI/README.md)

Proprietarul a confirmat modelul plăcii de bază. SMBIOS indică modelul de Mac emulat. La sunet și Ethernet sunt identificate controlerele. Lipsesc probe separate de redare și de transfer prin cablu.

| Piesă | Acest calculator |
|---|---|
| Placa de bază | ASUS P8Z77-V, Intel Z77 (LPC 8086:1e44, subsistem 1043:84ca) |
| Procesor | Intel Core i7-3770K, Ivy Bridge, 3,5 GHz. AVX și F16C, fără AVX2 |
| Memorie | 16 GB DDR3 |
| VT-d | Indisponibil în acest test. Firmware-ul nu oferă tabela DMAR |
| Grafică | AMD Radeon RX 580 8 GB, Polaris (1002:67df rev e7, subsistem 1da2:e387) |
| Monitor | Dell S2721HGF, DisplayPort, 1920×1080 la 144 Hz |
| Sunet | Intel HD Audio 8086:1e20 (subsistem 1043:84fb) · sunetul HDMI al plăcii 1002:aaf0 |
| Ethernet | Intel 82579V (8086:1503) |
| Wi-Fi | Broadcom BCM4360 (14e4:43a0, subsistem 106b:0117) |
| Bluetooth | Broadcom BCM20702 pe USB |
| USB | EHCI 8086:1e26 și 8086:1e2d (USB 2), xHCI 8086:1e31 (USB 3) |
| Discuri | Golden Gate pe un SSD USB extern de 256 GB · NVMe Samsung (144d:a808) · SATA AHCI 8086:1e02 |
| Alte sisteme | macOS Tahoe și Windows, pe discurile lor |
| Cameră | Funcționează pe 27.3.1 · model necunoscut |
| Pornire | OpenCore, SMBIOS iMacPro1,1 |

## Ce a funcționat pe 27.3

[Observații și date](EVIDENCE.json) · [Registrul intervențiilor](REGISTRY-DELTA.json)

Proprietarul a verificat aceste funcții pe PC.

| Zona | Data |
|---|---|
| Desktop cu accelerare Metal, fără pâlpâire · Dock, Control Center | 26–27 decembrie |
| Vremea, cu harta de vânt | 27 decembrie |
| USB 2, Bluetooth, Wi-Fi (se reconectează după repornire) | 26 decembrie |
| Safari, Chrome, Firefox | 27 decembrie · Safari din nou pe 28 decembrie |
| Messages și FaceTime se conectează și rămân conectate | 27 și 28 decembrie |
| Deblocarea cu Apple Watch | 27 și 28 decembrie |
| Somn, trezire și deblocarea cu ceasul după trezire | 28 decembrie |

Raportul de pe calculator confirmă Xcode 27.2, `swiftc`, SwiftPM și MacPorts (27 decembrie). Pe 28 decembrie la 21:44, raportul arăta toate componentele ambelor extensii de nucleu active și nicio panică raportată în ultimele două zile.

## Ce mai trebuie verificat

- Un apel video prin FaceTime. Proprietarul a confirmat separat funcționarea camerei pe 27.3.1.
- Montarea automată a discurilor la pornirea la rece cu noul adaptor.
- Un program care există numai pentru arm64, pornit prin HaoExec. Partea este activă, dar niciun program nu trecuse prin ea la citire.
- Revenirea completă după încheierea unui upgrade, inclusiv recuperarea datelor utilizatorului.
- Aceeași instalare cu toate cele șase reparații pe alt calculator.

## Deschis

- **Adaptorul de montare.** [Adaptorul retras de pe 27.3](REGISTRY-DELTA.json) folosea o identitate fixă a apelantului pentru unele cereri. Înlocuitorul este [instalat pe 27.3.1](UPGRADE.ro.md).
- **Permisiunile folderelor comune (ISS-308).** Pe alte medii de test s-a constatat lipsa bitului sticky. Sursa instalatorului a fost între timp corectată. Pe ASUS permisiunile nu au fost măsurate sau reparate.
- Un profil sandbox refuzat și o cădere `amsengagementd` din 27 decembrie nu au fost examinate.
- La multisampling 4×, 330 din 360 de cazuri de probă Metal sunt identice. Celelalte diferă cu cel mult o treaptă din 255.
- O panică rară (`pmap_recycle_page`) a apărut într-o mașină virtuală și o dată pe un MacBook Pro 9,1. Aici nu a apărut. Cauza nu este cunoscută.

## Limite de securitate constatate pe 27.3

System Integrity Protection este redusă (`csr-active-config` 0x803), AMFI este relaxat (`amfi=0x80`), Secure Boot este oprit, iar volumul System nu este sigilat. HAO și OpenCore Legacy Patcher instalează fișiere pe acest volum. Un grup de reguli Sandbox noi în macOS 27 nu se aplică ([Reparații](REPAIRS.ro.md#pc-1)). Nu țineți singura copie a unor date pe un astfel de sistem.

## Instalare, reparații și upgrade

| Când (ora României) | Pasul |
|---|---|
| 26 decembrie, 15:46 | Instalat de pe USB · ecranul primei logări, accelerat |
| 26 decembrie, 18:28 | USB 2 merge |
| 26 decembrie, 20:43 | Cryptex refăcut · se opresc căderile grafice |
| 26 decembrie, 22:57 | Wi-Fi se reconectează singur |
| 27 decembrie, 00:48 | Biblioteca Metal · fără pâlpâire, Vremea corectă |
| 27 decembrie, 02:18 | Runtime HAO nou · Messages, FaceTime, Xcode |
| 27 decembrie, 03:44 | Reparația pentru ceas aplicată. Deblocare confirmată la 03:49 |
| 28 decembrie, 21:36 | Extensii de nucleu fără nicio valoare legată de un anumit nucleu |
| 28 decembrie, 22:23 | Somn, trezire și deblocare cu Apple Watch după trezire, confirmate |
| 31 decembrie 2026 | [Upgrade-ul la 27.3.1](UPGRADE.ro.md) s-a încheiat cu datele păstrate. Ecranul a rămas negru. |
| 1 ianuarie 2027 | Imaginea a revenit după o reparație separată. |

## Mulțumiri

lythka pentru HAO. Dortania și contribuitorii OpenCore Legacy Patcher. Acidanthera pentru OpenCore, Lilu și kexturi. KGP pentru găsirea cauzei la Apple Watch, în [HAO-X299](https://github.com/kgp-macPro/HAO-X299). laobamac pentru SimpleBCM și SimpleHDA.
