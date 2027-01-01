# Golden Gate pe ASUS P8Z77-V

[English](README.md) · [Reparații](REPAIRS.ro.md) · [Construire](BUILD.ro.md) · [EFI](EFI/README.md) · [Drepturi](RIGHTS.md) · [Dovezi](EVIDENCE.json) · [Registru](REGISTRY-DELTA.json)

**1 ianuarie 2027 · Lucrul la acest PC s-a încheiat pentru macOS Golden Gate 27.3.1 (26C91).** Se redeschide la următorul upgrade de macOS.

[Primul nostru upgrade asistat de pe USB pe un calculator fizic](UPGRADE.ro.md) a păstrat datele utilizatorului pe SSD-ul extern. După patru reparații și o repornire, proprietarul a redat simultan clipuri YouTube în 4K în Safari și Firefox, a folosit Mesaje, a deblocat PC-ul cu Apple Watch și a compilat un proiect în Xcode. Verificarea finală a avut loc la 19:07.

[Galerie](GALLERY.ro.md) · [Rezultatele probelor](EVIDENCE.json) · [Compilare pe 27.3.1](BUILD.ro.md#27-3-1) · [Șase biblioteci identice](VERIFICATION-27.3.1.json)

<a name="result-2731"></a>

## Golden Gate 27.3.1 · starea finală

Proprietarul a verificat aceste funcții pe PC pe 1 ianuarie 2027.

| Zona | Ora |
|---|---|
| Imaginea, grafica Metal, Vremea | 16:07 |
| Logitech C930e pe USB 2 în Photo Booth | 16:07 |
| MacPorts | 16:16 |
| Meniul grafic OpenCore | 18:17 |
| Firefox | 18:17, din nou la 19:07 |
| Safari și Firefox împreună, YouTube 4K | 19:07 |
| Mesaje | 19:07 |
| Deblocarea cu Apple Watch | 19:07 |
| Xcode 27.2, un proiect compilat din nou | 19:07 |

[Raportul de upgrade](UPGRADE.ro.md) consemnează un transfer AirDrop trimis de pe acest PC. Primirea fișierelor rămâne neprobată.

**Patru reparații pe 27.3.1**

- [x] [**PC-7 · Imaginea a revenit**](REPAIRS.ro.md#pc-7) — O corecție în Cryptex a eliminat căderile compilatorului Metal.
- [x] [**PC-8 · Firefox încarcă paginile**](REPAIRS.ro.md#pc-8) — Modificarea dezactivează protecția porturilor de control ale proceselor în întregul sistem.
- [x] [**PC-9 · Programele din sandbox citesc cache-urile de traducere**](REPAIRS.ro.md#pc-9) — 967 de cache-uri refăcute fără niciun eșec. Efectul asupra vitezei nu a fost măsurat.
- [x] [**PC-10 · Xcode**](REPAIRS.ro.md#pc-10) — `ExternalViewService` a trecut de punctul în care se oprise.

[PC-1–PC-6 pe 27.3.1](REPAIRS.ro.md#carried-forward) arată ce componente s-au schimbat. Pe un alt Mac Intel am refăcut [ambii arbori de surse](BUILD.ro.md#27-3-1) și am obținut aceleași amprente pentru toate cele șase biblioteci. Verificarea acoperă doar aceste fișiere.

**Limite**

- **Viteza de pornire nu a fost măsurată,** nici înainte, nici după PC-9.
- **Găsire (Find My).** Pe 1 ianuarie, procesul `findmylocateagent` era oprit. Limita de 15 MB observată pe [Mac Pro 5,1](../mac-pro-5-1-w5100/README.ro.md) este o explicație probabilă. Cauza rămâne neconfirmată pe ASUS.
- **Universal Control · ISS-437.** La 16:51, WindowServer s-a oprit o dată după un gest de trackpad transmis de pe alt Mac. Sesiunea a repornit fără repornirea calculatorului. Problema rămâne deschisă.
- Somnul și trezirea, conectarea la FaceTime și Chrome nu au fost verificate din nou pe 27.3.1. Wi-Fi, Bluetooth și sunetul nu au rezultate separate pe această versiune.
- Lista din [Ce mai trebuie verificat](#ce-mai-trebuie-verificat) este valabilă și pentru 27.3.1.

## 26–28 decembrie 2026 · Prima instalare de pe USB cu 27.3

Intel Core i7-3770K · Ivy Bridge fără AVX2 · 16 GB DDR3 · Radeon RX 580 8 GB

Pe 26 decembrie am pornit instalatorul de pe USB, am instalat macOS 27.3 (26C62) pe un SSD extern separat de 256 GB, am ales macOS în OpenCore și am parcurs Setup Assistant. Acesta este primul calculator pe care am ajuns la desktop cu instalatorul USB al proiectului. Au fost necesare intervenții manuale. [Fotografiile și relatarea inițială](https://www.insanelymac.com/forum/topic/363611-from-usb-to-the-desktop-%E2%80%94-my-first-old-school-installation-of-macos-golden-gate-273-on-an-intel-pc/?comment=2858322&do=findComment) arată instalarea. Rezultatele de mai jos includ reparațiile și verificările din următoarele două zile.

[HAO, dezvoltat de lythka](https://github.com/lythka/hao), rulează componentele arm64 din macOS. Aici publicăm sursele reparațiilor pentru 27.3 și 27.3.1. Instalatorul rămâne privat. **Nu folosiți această versiune experimentală pentru upgrade.** Protecțiile sistemului erau reduse. Adaptorul de montare folosit pe 27.3 a fost retras.

## Șase reparații pe 27.3

Fiecare bifă de mai jos indică o reparație aplicată pe 27.3. [Rezultatele pe 27.3.1](#result-2731) provin din probe separate.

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
| Cameră | Logitech C930e pe USB 2 · funcționează pe 27.3.1 |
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
- Aceeași instalare cu toate reparațiile aferente pe alt calculator.

## Rezolvate pe acest PC

- **Adaptorul de montare.** [Adaptorul retras de pe 27.3](REGISTRY-DELTA.json) folosea o identitate fixă a apelantului pentru unele cereri. Înlocuitorul este [instalat pe 27.3.1](UPGRADE.ro.md).
- **Permisiunile folderelor comune · ISS-308.** Pe 1 ianuarie 2027, după upgrade, toate cele patru foldere verificate aveau bitul sticky (`/private/var/tmp`, `/Users/Shared`, `/Library/Caches` și `/Library/Fonts`).
- **Meniul OpenCore.** Proprietarul a confirmat la 18:17 că a revenit [meniul grafic](EFI/README.md). Această schimbare este separată de cele zece reparații.

## Observații rămase deschise pe 27.3

- Un profil sandbox refuzat și o cădere `amsengagementd` din 27 decembrie nu au fost examinate.
- La multisampling 4×, 330 din 360 de cazuri de probă Metal sunt identice. Celelalte diferă cu cel mult o treaptă din 255. Măsurat pe 27.3, nerepetat pe 27.3.1.
- O panică rară (`pmap_recycle_page`) a apărut într-o mașină virtuală și o dată pe un MacBook Pro 9,1. Aici nu a apărut. Cauza nu este cunoscută.

## Limite de securitate

System Integrity Protection este redusă (`csr-active-config` 0x803), AMFI este relaxat (`amfi=0x80`), Secure Boot este oprit, iar volumul System nu este sigilat. HAO și OpenCore Legacy Patcher instalează fișiere pe acest volum. Un grup de reguli Sandbox noi în macOS 27 nu se aplică ([Reparații](REPAIRS.ro.md#pc-1)). Nu țineți singura copie a unor date pe un astfel de sistem.

Pe 27.3.1, `ipc_control_port_options=0` dezactivează și protecția porturilor de control ale proceselor în întregul sistem ([PC-8](REPAIRS.ro.md#pc-8)). Slăbește izolarea proceselor chiar și pe un sistem unde protecția SIP este deja redusă.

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
| 1 ianuarie 2027, 15:50 | Cryptex reparat, pus pe disc. Imaginea confirmată la 16:07 |
| 1 ianuarie 2027, 18:17 | Firefox și meniul grafic OpenCore, confirmate |
| 1 ianuarie 2027, 18:50 | Actualizarea HAO pentru PC-9 și PC-10, instalată |
| 1 ianuarie 2027, 19:07 | Verificarea finală a proprietarului după repornire. Lucrul la acest PC s-a încheiat pentru 27.3.1 |

## Mulțumiri

lythka pentru HAO. Dortania și contribuitorii OpenCore Legacy Patcher. Acidanthera pentru OpenCore, Lilu și kexturi. KGP pentru găsirea cauzei la Apple Watch, în [HAO-X299](https://github.com/kgp-macPro/HAO-X299). laobamac pentru SimpleBCM și SimpleHDA.
