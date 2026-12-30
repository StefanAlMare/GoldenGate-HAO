# Golden Gate 27.3 pe un Mac Pro 5,1 cu FirePro W5100

[English](README.md) · [Instalarea](INSTALL.ro.md) · [Reparațiile](REPAIRS.ro.md) · [Construirea](BUILD.ro.md) · [EFI](EFI/README.md) · [Scripturile](scripts/README.md) · [Drepturi](RIGHTS.md) · [Dovezi](EVIDENCE.json) · [Registru](REGISTRY-DELTA.json)

**macOS Golden Gate 27.3 (26C62) merge pe acest Mac Pro 5,1 și a fost instalat de pe un stick USB pe 29 decembrie 2026.** Două procesoare Xeon E5645 din 2010, fără niciun fel de AVX, și o placă AMD FirePro W5100. Părțile arm64 din macOS 27 merg prin [HAO](https://github.com/lythka/hao), făcut de lythka. Starea din 30 decembrie 2026.

Acesta este primul Mac original și al doilea calculator instalat fizic de pe USB în proiect, după [ASUS P8Z77-V](../ivy-bridge-rx580/README.ro.md). Instalarea a necesitat intervenții manuale în Recovery, prin Terminal, și EFI-ul proprietarului. Pe 30 decembrie, proprietarul a acceptat sistemul pentru utilizarea sa curentă și îl apreciază ca fiind comparabil cu Tahoe. Această apreciere privește exemplarul descris aici.

Folderul conține sursa reparațiilor noastre, scripturile care le-au instalat și un exemplu de configurație EFI. Nu este un installer. Installerul folosit aici este privat și încă se schimbă.

**Toate cele nouă intervenții instalate (MP-1–MP-9) sunt confirmate în limitele [probelor documentate](REPAIRS.ro.md).** MP-W1, soluția separată pentru `displaypolicyd`, rămâne instalată și sub observație. Este exclusă din installer.

## Hardware

| Piesa | Acest calculator |
|---|---|
| Model | Mac Pro 5,1, Intel 5520 / ICH10 |
| Procesoare | 2 × Intel Xeon E5645, Westmere, 2,40 GHz. Fără AVX, fără AVX2, fără F16C |
| Memorie | 16 GB |
| VT-d | Există un tabel DMAR; în Golden Gate nu merge niciun driver VT-d |
| Grafică | AMD FirePro W5100 4 GB, Bonaire, GCN 2. ID real 1002:6649, prezentat de OpenCore ca 1002:665c |
| Monitor | Dell S2721HGF, DisplayPort, 1920×1080 la 144 Hz |
| Ethernet | Intel 82574L, două porturi |
| Wi-Fi | Broadcom BCM43602 (14e4:43ba) |
| Bluetooth | Broadcom, intern, pe USB 1.1 |
| USB | 2 EHCI (USB 2), 6 UHCI (USB 1.1), Fresco Logic 1b73:1100 (USB 3) |
| Discuri | Golden Gate pe un SSD Apple intern de 121 GB; placă SATA Marvell 1b4b:9183 |
| Alte sisteme | macOS Tahoe 26.7.6 și Windows, pe discurile lor |
| Cameră, microfon | Nu are |
| Pornire | OpenCore făcut cu OpenCore Legacy Patcher, model MacPro5,1 |

## Ce merge

Confirmate de proprietar pe calculatorul real, 29–30 decembrie:

| Zona | Starea |
|---|---|
| Desktop cu accelerare Metal, fără pâlpâire, bara de meniu, Control Center | Confirmat |
| Vremea, cu harta ei | Confirmat |
| Safari, Chrome, Firefox | Confirmat |
| Wi-Fi | Confirmat |
| USB 2, USB 1.1, Bluetooth | Confirmat |
| Mesaje; apeluri în Telefon și FaceTime, cu sunet | Confirmat. Nu are cameră și microfon |
| AirDrop, deblocarea cu Apple Watch | Confirmat |
| Apple TV | Confirmat, după oprirea RadeonSensor.kext |
| Discuri NTFS și exFAT | Confirmat |
| MacPorts și Xcode 27.2 | Confirmat |

Confirmate prin raport de pe calculator: C, C++, Objective-C, Swift, SwiftUI, un shader compilat la rulare, `swift build`, `xcodebuild`, o aplicație universală semnată și un pachet de extensie de nucleu.

**MP-9 · `swift test`.** După repornirea de la 19:23:43, pe sistemul instalat, un test XCTest și unul Swift Testing au trecut împreună într-o rulare normală, cu cod de ieșire 0. [Dovezile](EVIDENCE.json) disting acest rezultat de proba izolată anterioară. La 20:18 pe 30 decembrie, proprietarul a închis dezvoltarea pentru acest Mac pe 27.3 (26C62). „Da, închidem Mac Pro”.

## Limitele confirmării

- **MP-9.** Lansarea ARM acoperă `posix_spawn`. Nu acoperă `execve` sau un proces Intel deja pornit care încarcă ulterior un modul exclusiv ARM. Varianta pentru 27.3.1 rămâne necompilată și neprobată.
- **Find My · GG-ISS-392.** Mutarea cache-urilor a eliminat refuzurile Sandbox. Totuși, `findmylocateagent` a depășit de două ori limita Apple de 15360 KB, rămasă neschimbată, la 20:10:19 (15364 KB) și la 20:11:30 (16864 KB). Între opriri au trecut 71 de secunde. Cauza rămâne necunoscută. Coincidența în timp nu dovedește o legătură cu `swift test`. La următoarea versiune HAO vom relua investigația comună, ținând cont de precedentul GG-ISS-053 pe MacBookPro9,1. Fără excepții suplimentare de securitate.

## Neprobate

- Orice altă versiune decât 27.3 și orice upgrade.
- Întoarcerea cu opțiunile `--inapoi` ale scripturilor, cu excepția celei pentru Vremea.
- Shaderele compilate dinainte în Xcode: componenta Metal Toolchain nu este instalată.
- Camera și microfonul. Calculatorul nu le are.
- Transferurile DMA mari ale dispozitivelor pe 32 de biți, de exemplu FireWire.
- Orice alt calculator sau altă placă grafică. Reparația pentru ecranul negru cuprinde în sursă și grafica Broadwell, dar acolo a fost numai citită din fișiere.

## Deschise

- **`displaypolicyd`.** Serviciul Apple care aprinde imaginea iese singur la circa două secunde după pornire, la cele mai multe porniri. O sarcină mică îl pornește din nou. Nu se știe de ce iese, deci sarcina este o soluție de ocolire și nu intră în installer.
- **`amsengagementd`** a căzut o dată, în JavaScriptCore. S-a întâmplat și pe alte calculatoare. Monitorizarea continuă.
- **RadeonSensor.kext** a blocat de două ori acest Mac în timp ce rula Apple TV. Pe această placă se ține oprit.
- **Cinci patch-uri OpenCore și HaoExec 0.3.0 sunt legate de nucleul 27.3.** Pentru altă versiune trebuie refăcute. Variantele generale există în [folderul Ivy Bridge](../ivy-bridge-rx580/EFI/README.md); pe acest Mac nu au rulat.

## La ce securitate se renunță

System Integrity Protection este redus (`csr-active-config` 0x803), AMFI este relaxat (`amfi=0x80`), Secure Boot este oprit, iar volumul System nu este sigilat. HAO și OpenCore Legacy Patcher pun fișiere pe acest volum. Nu țineți pe un asemenea sistem singura copie a vreunui lucru.

## Cum s-a ajuns aici

Ora locală.

| Când | Pasul |
|---|---|
| 29 decembrie, 16:30 | Stick scris și verificat |
| 29 decembrie, 20:39 | Instalat pe SSD-ul intern |
| 29 decembrie, 22:46 | Ecranul negru reparat; primul desktop accelerat |
| 30 decembrie, 00:16 | Pâlpâirea reparată |
| 30 decembrie, 01:11 | Vremea și Wi-Fi |
| 30 decembrie, 02:22 | Imaginea la pornire |
| 30 decembrie, 03:48 | USB 2, USB 1.1, Bluetooth |
| 30 decembrie, 05:24 | Mesaje, FaceTime, Xcode |
| 30 decembrie, 15:20 | Cache-urile de traducere pe volumul System |
| 30 decembrie, 17:12 | AirDrop și deblocarea cu Apple Watch confirmate |
| 30 decembrie, 17:50 | Prima reparație pentru `swift test` instalată |
| 30 decembrie, 18:37 | Swift Testing a trecut după prima repornire |
| 30 decembrie, 19:14 | XCTest și Swift Testing au trecut împreună în proba izolată |
| 30 decembrie, 19:17 | A doua reparație pentru `swift test` instalată |
| 30 decembrie, după repornirea de la 19:23:43 | Ambele teste au trecut pe sistemul instalat |
| 30 decembrie, 20:18 | Proprietarul a închis dezvoltarea pentru 27.3 pe acest Mac, cu limita cunoscută Find My |

## Mulțumiri

lythka, pentru HAO. Dortania și contribuitorii OpenCore Legacy Patcher. Acidanthera, pentru OpenCore, Lilu și kexturi. KGP, care a găsit cauza pentru Apple Watch în [HAO-X299](https://github.com/kgp-macPro/HAO-X299). laobamac, pentru SimpleBCM.
