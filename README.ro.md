<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="1200" alt="Golden Gate — HAO" />

**macOS 27 pe calculatoare Intel** · Proiect independent bazat pe [HAO, creat de lythka](https://github.com/lythka/hao) · **[English](README.md)**

[USB Installer & Upgrader](#installer) · [MacBook Pro 15″](#mbp) · [Mac Pro 5,1](#mp51) · [ASUS P5Q](#core) · [ASUS P8Z77-V](#pc-asus) · [Istoric](#user-content-history) · [Contribuitori](#contributors) · [Drepturi de utilizare](#usage)

</div>

**Golden Gate aduce versiuni noi de macOS pe calculatoare Intel care nu mai au suport oficial.** Testăm pe calculatoare reale ce poți face zi de zi, de la un apel video până la copierea unui fișier pe un disc Windows.

<a name="installer"></a>

## 01 · USB Installer & Upgrader · Testate pe hardware real

<a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md"><img src="golden-gate/images/project/upgrade-2731-ro.svg" width="1000" alt="Upgrade reușit · Golden Gate 27.3 → 27.3.1 · ASUS P8Z77-V · Date păstrate" /></a>

🟢 **Primul nostru upgrade de pe USB.** Pe 31 decembrie am ales **Upgrade** pe același SSD extern de 256 GB pe care instalasem Golden Gate cu cinci zile înainte. Pe [ASUS P8Z77-V](#pc-asus), instalatorul nostru a trecut sistemul de la **27.3 (26C62) la 27.3.1 (26C91)** și a păstrat volumul APFS Data cu datele utilizatorului.

<a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-16"><img src="golden-gate/images/p8z77-v/16-Desktop-26C91.png" width="1000" alt="ASUS P8Z77-V · Golden Gate 27.3.1 (26C91) · RX 580 · 144 Hz" /></a>

<sub>După upgrade · ASUS P8Z77-V · 26C91 · RX 580 · Metal 2 · 144 Hz · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-11">Înainte, pe 27.3</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-17">Xcode în 17,5 s</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-19">AirDrop</a></sub>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12"><img src="golden-gate/images/p8z77-v/12-Upgrade.jpg" width="100%" alt="Alegerea upgrade-ului" /></a><br/><sub>Alegerea upgrade-ului</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-13"><img src="golden-gate/images/p8z77-v/13-Data.jpg" width="100%" alt="Volumul Data păstrat" /></a><br/><sub>Volumul Data păstrat</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-14"><img src="golden-gate/images/p8z77-v/14-Finished.jpg" width="100%" alt="33 din 33 · Finalizat" /></a><br/><sub>33 din 33 · Finalizat</sub></td>
</tr>
</table>

🟢 **De la ecran negru la un proiect compilat în Xcode.** La prima pornire, macOS rula, dar compilatorul Metal se oprea înainte să apară desktopul. Am corectat cauza în componenta comună prin care integrăm HAO. Pe 1 ianuarie 2027 am aplicat reparația separat, cu SSD-ul conectat la un Mac Pro. Înapoi pe ASUS, am avut imagine și am compilat în Xcode. Au funcționat și camera Logitech C930e, Vremea și MacPorts. [Rezultatul după ultima repornire](#user-content-installer-030)

🟢 **Două instalări și un upgrade, cu intervenții manuale.** Pe 26 decembrie am instalat 27.3 pe ASUS. Pe 29 decembrie am instalat aceeași versiune pe SSD-ul intern al unui [Mac Pro 5,1](#mp51) cu două procesoare Xeon fără AVX. Este primul Mac original instalat cu stickul nostru.

🟡 **Înainte de prima versiune alfa publică** vrem să facem upgrade pe [MacBook Pro 9,1](#mbp), [Mac Pro 5,1](#mp51) și [ASUS P5Q](#core), un Hackintosh cu procesor Core 2 fără AVX. Dacă probele reușesc și verificările de siguranță sunt încheiate, vom publica versiunea alfa. [Cum va funcționa aplicația](#user-content-installer-028)

> **Nu folosiți instalatorul pe un disc real.** Versiunea testată este privată. **Opțiunea UPGRADE din versiunile 917 și 918 poate șterge datele utilizatorului.** Instalarea fără intervenții, alegerea discului de pornire și recuperarea completă pe hardware real rămân de verificat.

[Raportul upgrade-ului](golden-gate/ivy-bridge-rx580/UPGRADE.ro.md) · [4 fotografii și 4 capturi](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12) · [Instalarea pe ASUS P8Z77-V](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-01) · [Instalarea pe Mac Pro](golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md) · [Ce am testat](golden-gate/installer/README.ro.md) · [Cronologie](golden-gate/installer/CHRONOLOGY.ro.md) · [Fișele 001–030](#user-content-history-usb)

<a name="development"></a>

## 02 · Calculatoare testate

### Mac-uri originale

<a name="mbp"></a>

<h4><a href="golden-gate/build-e/s26-source/README.ro.md"><img src="golden-gate/images/project/system-mbp91.svg" width="1000" alt="MacBook Pro 15″ · MacBookPro9,1" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Desktop · H.264" /></a><br/><sub>Desktop · H.264</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp"><img src="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Intel HD 4000 · ecran intern" /></a><br/><sub>Intel HD 4000 · ecran intern</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="GT 650M · două ecrane" /></a><br/><sub>GT 650M · două ecrane</sub></td>
</tr>
</table>

**Apple · 2012** · Core i7-3615QM · Intel HD 4000 și GeForce GT 650M · Disc SATA intern<br/>
**macOS 27.2.1 (26B131)** · HAO L18 · OCLP 3.0.0 · PSP 2.0.9

🟢 **Mac de referință.** Toate cele 41 de verificări finale din S26 au trecut. Am confirmat grafica Metal, Wi-Fi, Xcode, transferurile AirDrop în ambele sensuri și apelurile video FaceTime.

<a name="mbp-next"></a>În teste, AMFI și Authenticated Root au fost dezactivate, iar protecția SIP a fost redusă. Instalarea de pe USB și upgrade-ul pe acest Mac rămân de verificat. [Planul de upgrade](#user-content-installer-027)

[11 capturi din noiembrie](golden-gate/GALLERY.ro.md) · [Dovezile S26](golden-gate/build-e/s26-source/EVIDENCE.json) · [Hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Rezultate S26](golden-gate/build-e/s26-source/README.ro.md) · [Istoric](golden-gate/build-e/s26-source/HISTORY.ro.md) · [Intervenții](golden-gate/build-e/s26-source/PATCHES.ro.md) · [Compilare](golden-gate/build-e/s26-source/BUILD.ro.md) · [Fișele 01–69](#user-content-history-mbp)

<a name="mp51"></a>

<h4><a href="golden-gate/mac-pro-5-1-w5100/README.ro.md"><img src="golden-gate/images/project/system-macpro51.svg" width="1000" alt="Mac Pro 5,1 · FirePro W5100" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/images/macpro51/01-MacPro51-Golden-Gate.png"><img src="golden-gate/images/macpro51/01-MacPro51-Golden-Gate.png" width="100%" alt="Mac Pro · Golden Gate 27.3" /></a><br/><sub>Mac Pro · Golden Gate 27.3</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/macpro51/03-MacPro51-FirePro-Metal.png"><img src="golden-gate/images/macpro51/03-MacPro51-FirePro-Metal.png" width="100%" alt="FirePro W5100 · Metal" /></a><br/><sub>FirePro W5100 · Metal</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/macpro51/04-MacPro51-Weather-144Hz.png"><img src="golden-gate/images/macpro51/04-MacPro51-Weather-144Hz.png" width="100%" alt="Vremea · 144 Hz" /></a><br/><sub>Vremea · 144 Hz</sub></td>
</tr>
</table>

**Apple** · 2 × Xeon E5645 la 2,40 GHz · 16 GB · FirePro W5100 4 GB · SSD Apple de 121 GB<br/>
**macOS 27.3 (26C62)** · OpenCore · HAO · OCLP 3.0.0 · [PSP 2.0.12 cerut de OCLP](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **Confirmat în utilizarea zilnică.** Proprietarul apreciază că acest Mac funcționează la fel de bine ca în Tahoe. Am confirmat grafica Metal fără pâlpâire, Vremea, USB, Wi-Fi, Bluetooth, Mesaje, FaceTime audio, AirDrop și deblocarea cu Apple Watch.

După repornire, am rulat `swift test` pe sistemul instalat. Ambele teste au trecut, unul cu XCTest și unul cu Swift Testing. Find My se mai oprește. Camera, microfonul și upgrade-ul nu au fost testate. [Planul de upgrade](#user-content-installer-027)

[5 capturi de ecran](golden-gate/images/macpro51/README.ro.md) · [Hardware și rezultate](golden-gate/mac-pro-5-1-w5100/README.ro.md) · [Instalare de pe USB](golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md) · [9 reparații](golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md) · [Dovezi](golden-gate/mac-pro-5-1-w5100/EVIDENCE.json) · [Registru](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Ghid de compilare](golden-gate/mac-pro-5-1-w5100/BUILD.ro.md) · [Profil fizic](golden-gate/hardware-profiles/apple/MacPro5,1-2xE5645-W5100.json) · [Fișele MP-1–MP-9 și MP-W1](#user-content-history-mp51)

### Hackintosh-uri

<a name="core"></a>

<h4><a href="golden-gate/core2/r11-source/STATUS.ro.md"><img src="golden-gate/images/project/system-p5q.svg" width="1000" alt="ASUS P5Q · Core 2 Quad" /></a></h4>

<table>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="ASUS P5Q · Primul desktop · 9 decembrie 2026" /></a></td>
<td width="50%" valign="top"><strong>Primul desktop · 9 decembrie 2026</strong><br/><br/>În captură se văd procesorul Q9300, placa video GTX 780 Ti și Golden Gate 27.2.1. OpenCore prezintă calculatorul ca MacPro7,1.<br/><br/><a href="golden-gate/core2/evidence/README.ro.md">Ce confirmă imaginea</a><br/><a href="golden-gate/core2/evidence/SCREENSHOT-20261209-185259.json">Proveniență și SHA-256</a></td>
</tr>
</table>

**Intel P45** · Core 2 Quad Q9300 · 8 GB DDR2 · GeForce GTX 780 Ti · Pe același disc cu Tahoe<br/>
**macOS 27.2.1 (26B131)** · HAO Penryn · OCLP 3.0.0 · PSP 2.0.9, cu [GeForceAIRPlugin din 2.0.10](golden-gate/core2/r10-source/STATUS.ro.md)

🟡 **Funcțional parțial.** Am confirmat desktopul, conexiunea Wi-Fi, camera USB și citirea și scrierea pe un disc NTFS. Ultima pornire confirmată a fost cu R8.

<a name="core-next"></a>Am reinstalat R9. Mai avem de verificat pornirea cu această versiune, primirea prin AirDrop și accesoriile USB 1.1. [Planul de upgrade](#user-content-installer-027)

[Dovezile R11](golden-gate/core2/r11-source/EVIDENCE.json) · [Hardware](golden-gate/core2/PROFILE.json) · [Partiția Golden Gate](golden-gate/core2/INSTALLATION-LAYOUT.ro.md) · [Teste și limite](golden-gate/core2/r11-source/STATUS.ro.md) · [Istoric](golden-gate/core2/CHRONOLOGY.ro.md) · [Compilare](golden-gate/core2/r11-source/BUILD.ro.md) · [102 fișe publice](#user-content-history-p5q)

<a name="pc-asus"></a>

<h4><a href="golden-gate/ivy-bridge-rx580/README.ro.md"><img src="golden-gate/images/project/system-p8z77-v.svg" width="1000" alt="ASUS P8Z77-V · Ivy Bridge" /></a></h4>

<sub>Instalarea și desktopul pe 27.3 · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12">Fotografiile upgrade-ului la 27.3.1</a></sub>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-05"><img src="golden-gate/images/p8z77-v/05-Setup-Assistant.jpg" width="100%" alt="Configurarea macOS" /></a><br/><sub>Configurarea macOS</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-08"><img src="golden-gate/images/p8z77-v/ASUS-02-Wi-Fi.webp" width="100%" alt="Vremea și Wi-Fi" /></a><br/><sub>Vremea și Wi-Fi</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-11"><img src="golden-gate/images/p8z77-v/ASUS-05-Hardware.webp" width="100%" alt="Radeon RX 580 · 144 Hz" /></a><br/><sub>Radeon RX 580 · 144 Hz</sub></td>
</tr>
</table>

**Intel Z77** · Core i7-3770K · 16 GB DDR3 · Radeon RX 580 8 GB · SSD USB extern de 256 GB<br/>
**macOS 27.3.1 (26C91)** · HAO · OCLP 3.0.0 · [PSP 2.0.12 cerut de OCLP](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **ASUS P8Z77-V · Teste încheiate pentru 27.3.1 la 1 ianuarie 2027.** După ultima repornire, proprietarul a redat simultan videoclipuri YouTube 4K în Safari și Firefox, cu Mesaje și Xcode deschise. A compilat un proiect și a confirmat deblocarea cu Apple Watch. Vom relua testele pe acest PC la următorul upgrade de macOS.

**Zece reparații pe două versiuni.** Celor șase de pe 27.3 li se adaugă [patru pe 27.3.1](#user-content-pc-7). Remediul pentru [Firefox](#user-content-pc-8) reduce protecția întregului sistem. [AirDrop a confirmat expedierea](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-19). Primirea pe ASUS și apelurile video FaceTime rămân de verificat.

**Pe 27.3** am verificat Metal la 144 Hz, USB 2, Wi-Fi, Bluetooth, Safari, Chrome, conectarea la Mesaje și FaceTime și deblocarea cu Apple Watch după trezire. **Nu folosiți adaptorul de montare retras din PC-4.** Pe 27.3.1 am instalat înlocuitorul de pe Mac Pro. Montarea la pornirea la rece rămâne de verificat.

[Upgrade și reparații](golden-gate/ivy-bridge-rx580/UPGRADE.ro.md) · [10 fotografii și 9 capturi](golden-gate/ivy-bridge-rx580/GALLERY.ro.md) · [Hardware și rezultate](golden-gate/ivy-bridge-rx580/README.ro.md) · [Reparații](golden-gate/ivy-bridge-rx580/REPAIRS.ro.md) · [Dovezi pe ambele versiuni](golden-gate/ivy-bridge-rx580/EVIDENCE.json) · [Compilare 27.3 și 27.3.1](golden-gate/ivy-bridge-rx580/BUILD.ro.md) · [Registru](golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json) · [Profil fizic](golden-gate/hardware-profiles/hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [Fișele PC-1–PC-10](#user-content-history-p8z77)

---

<a name="construieste"></a>

**Documentație** · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Ghid de compilare](golden-gate/BUILD-GUIDE.ro.md) · [Galerii · 4 calculatoare](#user-content-galleries) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Ghiduri pe calculator](#user-content-guides)

<sub>OCLP = OpenCore Legacy Patcher · PSP = PatcherSupportPkg. Versiunile indică sursele de referință pentru fiecare calculator.</sub>

<a name="history"></a>

<details>
<summary>Istoricul testelor și fișele numerotate</summary>

🟢 Confirmat în test · 🟡 În verificare · 🔴 Nerezolvat · 🔵 Cod sau test separat · ⚪ Istoric sau amânat

Urmărim separat instalarea de pe USB, actualizarea componentelor Golden Gate și trecerea la o nouă versiune de macOS. O reparație confirmată pe un calculator este un punct de plecare pentru celelalte. Fiecare rezultat se aplică versiunii, operației și componentelor testate.

[Instalator și upgrade](#user-content-history-usb) · [MacBook Pro](#user-content-history-mbp) · [Mac Pro 5,1](#user-content-history-mp51) · [ASUS P5Q](#user-content-history-p5q) · [ASUS P8Z77-V](#user-content-history-p8z77) · [Ghiduri și galerii](#user-content-guides)

**1 ianuarie 2027 · Patru calculatoare, două instalări de pe USB și un upgrade asistat.**

**27.2.1 (26B131)** · Am mutat sistemul de dezvoltare de pe USB pe discul SATA intern al [MacBook Pro](#mbp). Pe [ASUS P5Q](#core) am instalat Golden Gate alături de Tahoe prin altă metodă. Ultima pornire confirmată rămâne cea cu R8.

**27.3 (26C62)** · Cu instalatorul USB am ajuns la desktop pe SSD-ul extern al [ASUS P8Z77-V](#pc-asus) și apoi pe SSD-ul intern al [Mac Pro 5,1](#mp51). Ambele instalări au necesitat pași manuali.

**27.3.1 (26C91)** · Am trecut de la [proba în mașina virtuală](#user-content-installer-023) la [upgrade-ul pe ASUS P8Z77-V](#user-content-installer-025). Datele au rămas pe același volum. [Reparația din 1 ianuarie](#user-content-installer-026) a readus desktopul. [Verificarea finală](#user-content-installer-030) a încheiat etapa 27.3.1 pe acest PC.

[De verificat pe MacBook Pro](#user-content-mbp-next) · [De verificat pe P5Q](#user-content-core-next) · [Upgrade de sistem](#user-content-installer-016) · [Rezultatul pe ASUS](golden-gate/ivy-bridge-rx580/UPGRADE.ro.md) · [Următoarele calculatoare](#user-content-installer-027)

<details>
<summary>Instalare și upgrade de pe USB · Două instalări și primul upgrade fizic · 001–030</summary>

<a name="history-usb"></a>

**Instalare de pe stick.** Prima reușită a fost pe un Hackintosh cu AVX, apoi pe un Mac original fără AVX. Fișele 001–020 descriu primele etape și ce am aflat ulterior. [Fișele 021–024](#user-content-installer-021) urmăresc probele din 26–30 decembrie. [Fișele 025–028](#user-content-installer-025) leagă upgrade-ul de reparația grafică și de probele următoare. [Fișele 029–030](#user-content-installer-029) explică pornirea de pe stick și verificarea finală pe ASUS.

**Nu folosiți instalatorul privat pe un disc real.** Instalarea fără intervenții, alegerea discului de pornire și recuperarea completă pe hardware real rămân de verificat. [Avertisment privind datele](#installer).

[Raportul 27.3 → 27.3.1](golden-gate/ivy-bridge-rx580/UPGRADE.ro.md) · [Stadiul actual](golden-gate/installer/README.ro.md) · [Cronologia instalatorului](golden-gate/installer/CHRONOLOGY.ro.md) · [Ce am testat în E3](golden-gate/installer/e3-source/STATUS.ro.md) · [Compilare și verificare](golden-gate/installer/e3-source/BUILD.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/index/README.ro.md)

**De la primele teste la instalarea de pe USB virtual**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-001"></a><strong>Alegerea discului</strong> <sub>· 001 · R4.1</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>Am simulat două sisteme pe același disc. Instalatorul a identificat volumele sistemului ales și a refuzat operațiile care le-ar fi afectat pe celelalte.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.ro.md">Teste pe surse</a> · <a href="golden-gate/installer/r4.1-source/BUILD.ro.md">Ghid de compilare</a></sub></td>
<td width="50%" valign="top"><a name="installer-002"></a><strong>Discul pregătit pe gazdă</strong> <sub>· 002 · R4.1-D</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>În prima probă am pregătit discul virtual pe calculatorul gazdă. Am încheiat instalarea în Recovery și am ajuns la desktop.<br/><br/><sub><a href="golden-gate/installer/r4.1-d-vm/STATUS.ro.md">Testul anterior</a> · <a href="golden-gate/installer/r4.1-d-vm/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-003"></a><strong>Pregătirea stickului</strong> <sub>· 003 · E2</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>Codul pregătește imagini separate pentru sistem și aplicații. Nu am putut confirma că proba virtuală a folosit împreună versiunile originale OCLP și PSP.<br/><br/><sub><a href="golden-gate/installer/e2-source/BUILD.ro.md">Compilare și teste</a> · <a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a></sub></td>
<td width="50%" valign="top"><a name="installer-004"></a><strong>Instalarea de pe USB virtual</strong> <sub>· 004 · E2 · alpha.914</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am pornit de pe stickul virtual prin OpenCore. În Recovery am ales Golden Gate și am instalat macOS 27.2.1 pe întregul disc virtual gol.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>

**Prima pornire, recuperarea și siguranța discurilor în E2 și E3**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>Prima pornire și configurarea</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>⚪ Rezultat E2</strong><br/><br/>În E2 am folosit o copie separată de OpenCore. După blocajul de la Liquid Glass am repornit manual și am ajuns la desktop. În E3 s-a blocat ultimul ecran de configurare.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-installer-018">018</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recuperarea sistemului</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>⚪ Recovery în E2</strong><br/><br/>Recovery de pe discul virtual ne-a readus la autentificare, dar oferea reinstalarea Tahoe. Mai târziu am testat în VM revenirea după întrerupere. Recuperarea integrală de pe disc rămâne deschisă.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-installer-023">023</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protejarea celorlalte discuri</strong> <sub>· 007 · E3</sub><br/><strong>🟡 În verificare</strong><br/><br/>O unealtă a demontat în trecut volume din afara testului. Cele două simulări care au eșuat în E2 trec acum în E3. Protecția discurilor reale rămâne de verificat.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Testul de siguranță</a> · <a href="golden-gate/installer/e3-source/STATUS.ro.md">Rezultate E3</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Verificarea planului</strong> <sub>· 008 · E3</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>În E3, instalatorul cere un plan acceptat înainte de scriere. Verificăm dacă toate schimbările pe care le poate face apar în mesajul de confirmare.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">Surse E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-installer-019">019</a> · <a href="#user-content-installer-025">025</a></sub></td>
</tr>
</table>

**Ce trebuie verificat pe fiecare calculator**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>MacBook Pro de 15″</strong> <sub>· 009</sub><br/><strong>🟡 În verificare</strong><br/><br/>În simulare, planul include grafica Intel și NVIDIA. Mai avem de verificat ce detectează Recovery pe Mac-ul real și cum alege instalatorul componentele pentru ambele plăci.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md">Profil hardware</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-history-mbp">Rezultatul pe SATA</a> · <a href="#user-content-installer-027">027</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Hackintosh cu Core 2</strong> <sub>· 010</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>În simulare, instalatorul a recunoscut placa de bază ASUS P5Q și a respins planul. Procesorul nu acceptă toate instrucțiunile cerute de versiunea standard HAO. Varianta Core 2 cere o probă separată.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.ro.md">Teste pe surse</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-history-p5q">Rezultatul pe P5Q</a> · <a href="#user-content-installer-027">027</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Fișierele de pornire</strong> <sub>· 011 · E3</sub><br/><strong>🟡 Rezultate pe două sisteme</strong><br/><br/>În E3 lipseau generarea cache-ului de biblioteci pe destinație și două adaptări grafice. Ulterior am refăcut cache-ul pe ambele calculatoare cu 27.3. Adaptoarele de montare erau diferite. Pe ASUS, 27.3.1 include adaptorul mai nou.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.ro.md">Ce rămâne de verificat</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Dovezi</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>USB fizic</strong> <sub>· 012</sub><br/><strong>🟢 Două instalări asistate</strong><br/><br/>ASUS P8Z77-V a pornit de pe SSD-ul extern, iar Mac Pro 5,1 de pe SSD-ul intern. Am folosit stickul pentru instalare în ambele cazuri.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/README.ro.md">ASUS P8Z77-V</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md">Mac Pro 5,1</a> · <a href="#user-content-installer-021">021</a> · <a href="#user-content-installer-024">024</a> · <a href="#user-content-installer-025">025</a></sub></td>
</tr>
</table>

**Instalarea lângă alt sistem și actualizările**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-013"></a><strong>Partiție dedicată</strong> <sub>· 013</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Pe Core 2 am instalat deja Golden Gate lângă Tahoe prin altă metodă. Vom testa dacă instalatorul USB poate folosi doar partiția aleasă, cu propriul container APFS.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Proba Core 2</a> · <a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="#user-content-history-p5q">ASUS P5Q</a> · <a href="#user-content-installer-028">028</a></sub></td>
<td width="50%" valign="top"><a name="installer-014"></a><strong>Container APFS comun</strong> <sub>· 014</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Vom testa instalarea într-un grup nou de volume, lângă sistemul existent. Vom verifica dacă acesta pornește în continuare și dacă datele lui rămân intacte.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="golden-gate/governance/ARCHITECTURE.ro.md">Arhitectură</a> · <a href="#user-content-installer-028">028</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-015"></a><strong>Actualizare Golden Gate</strong> <sub>· 015</sub><br/><strong>🟡 În verificare</strong><br/><br/>La actualizarea componentelor Golden Gate păstrăm versiunea macOS. Verificarea aplicațiilor, conturilor, fișierelor și configurărilor după actualizare și revenire este separată de proba de reinstalare.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="golden-gate/governance/ROADMAP.ro.md">Plan de testare</a> · <a href="#user-content-installer-023">023</a></sub></td>
<td width="50%" valign="top"><a name="installer-016"></a><strong>Upgrade macOS</strong> <sub>· 016</sub><br/><strong>🟢 Prima probă pe ASUS</strong><br/><br/>Prin USB am trecut la 27.3.1 cu volumul Data păstrat. A fost nevoie de o reparație separată pentru afișare. Revenirea completă după upgrade și Actualizare software din macOS mai trebuie testate.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalator</a> · <a href="golden-gate/governance/ROADMAP.ro.md">Plan</a> · <a href="#user-content-installer">Avertisment</a> · <a href="#user-content-installer-025">025</a> · <a href="#user-content-installer-026">026</a> · <a href="#user-content-installer-030">030</a></sub></td>
</tr>
</table>

**macOS 27.3 în mașina virtuală și catalogul hardware**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-017"></a><strong>Instalarea din Recovery</strong> <sub>· 017 · E3</sub><br/><strong>⚪ Rezultat E3</strong><br/><br/>Am ales Golden Gate în Recovery. Pentru a încheia instalarea virtuală am adăugat manual biblioteca libffi, care lipsea în mediul de instalare. Mac Pro a necesitat alți pași în Terminal.<br/><br/><sub><a href="golden-gate/installer/e3-source/docs/E7-915-LISTA.md">Proba din Recovery</a> · <a href="golden-gate/installer/e3-source/BUILD.ro.md">Compilare și verificare</a> · <a href="#user-content-installer-024">024</a></sub></td>
<td width="50%" valign="top"><a name="installer-018"></a><strong>Ultimul ecran de configurare</strong> <sub>· 018 · E3</sub><br/><strong>🔴 Blocaj în E3</strong><br/><br/>Asistentul a creat contul, apoi s-a blocat la ultimul ecran. Am ajuns la desktop după reparații de probă și o repornire manuală. Ambele instalări fizice au necesitat intervenții.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.ro.md">Rezultate E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-installer-012">012</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-019"></a><strong>Alegerea discului de pornire</strong> <sub>· 019 · E3</sub><br/><strong>🔴 Alegere de verificat</strong><br/><br/>În codul E3, instalatorul putea schimba discul de pornire chiar dacă mesajul de confirmare anunța păstrarea selecției. Pornirea celor două calculatoare nu verifică această alegere.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">Surse E3</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Dovezi</a> · <a href="#user-content-installer-008">008</a></sub></td>
<td width="50%" valign="top"><a name="installer-020"></a><strong>Identificarea calculatorului</strong> <sub>· 020</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>Catalogul cuprinde 121 de modele de Mac Intel și 16 variante suplimentare. Cele nouă profiluri fizice descriu configurații concrete, inclusiv P8Z77-V și Mac Pro 5,1. Activarea automată este oprită.<br/><br/><sub><a href="golden-gate/hardware-profiles/index/README.ro.md">Catalog hardware</a> · <a href="golden-gate/hardware-profiles/index/index.json">Date și verificări</a> · <a href="golden-gate/hardware-profiles/CATALOG.json">Profiluri</a></sub></td>
</tr>
</table>

**26–30 decembrie 2026 · De la mașina virtuală la cele două SSD-uri**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-021"></a><strong>26–28 decembrie · Primul desktop după instalarea de pe USB</strong> <sub>· 021</sub><br/><strong>🟢 ASUS P8Z77-V · 27.3</strong><br/><br/>Am instalat pe un SSD extern de 256 GB. După configurare am reparat USB 2, grafica și serviciile Apple. Am verificat deblocarea cu Apple Watch după trezire.<br/><br/><sub><a href="#user-content-history-p8z77">Cele șase reparații</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-01">Fotografii</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-022"></a><strong>29 decembrie · Un singur instalator</strong> <sub>· 022</sub><br/><strong>🟡 În dezvoltare</strong><br/><br/>Pregătim același stick pentru Mac-uri originale și Hackintosh-uri, cu și fără AVX. Componentele reale determină reparațiile. În catalog intră și configurațiile raportate de contribuitorii HAO. Fiecare rezultat privește doar hardware-ul testat.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Metodă</a> · <a href="#user-content-installer-009">009</a> · <a href="#user-content-installer-010">010</a> · <a href="#user-content-installer-020">020</a> · <a href="#user-content-installer-028">028</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-023"></a><strong>29–31 decembrie · Probe în mașina virtuală</strong> <sub>· 023</sub><br/><strong>🟢 Reinstalare, revenire și upgrade</strong><br/><br/>Am reinstalat aceeași versiune și am verificat revenirea după întrerupere. Apoi am făcut upgrade de la 27.3 la 27.3.1 cu date de test. Recuperarea integrală pe hardware real rămâne de verificat.<br/><br/><sub><a href="golden-gate/installer/CHRONOLOGY.ro.md">Cronologie</a> · <a href="#user-content-installer-006">006</a> · <a href="#user-content-installer-015">015</a> · <a href="#user-content-installer-016">016</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-024"></a><strong>29–30 decembrie · Primul Mac original</strong> <sub>· 024</sub><br/><strong>🟢 Mac Pro 5,1 · 27.3</strong><br/><br/>Am instalat de pe USB pe SSD-ul Apple intern de 121 GB, cu Terminal în Recovery și EFI-ul proprietarului. După repornire, XCTest și Swift Testing au trecut pe sistemul instalat.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md">Pașii instalării</a> · <a href="#user-content-history-mp51">Cele nouă reparații</a> · <a href="#user-content-mp-9">MP-9</a> · <a href="#user-content-installer-027">027</a></sub></td>
</tr>
</table>

**31 decembrie 2026 – 1 ianuarie 2027 · Primul upgrade fizic și ce urmează**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-025"></a><strong>31 decembrie · Aceeași unitate SSD</strong> <sub>· 025</sub><br/><strong>🟢 27.3 → 27.3.1 · Date păstrate</strong><br/><br/>După patru încercări întrerupte, am terminat upgrade-ul pe grupul de volume APFS existent. La fiecare oprire, sistemul anterior a rămas intact sau a fost restaurat. La prima pornire în 27.3.1, ecranul a rămas negru.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">Raport</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12">Fotografii</a> · <a href="#user-content-installer-021">021</a> · <a href="#user-content-installer-026">026</a></sub></td>
<td width="50%" valign="top"><a name="installer-026"></a><strong>1 ianuarie · Imaginea a revenit</strong> <sub>· 026</sub><br/><strong>🟢 Desktop pe ASUS · 26C91</strong><br/><br/>Am corectat modul în care o componentă comună a integrării HAO apela serviciile sistemului. Eroarea putea afecta și alte plăci Metal. Am confirmat reparația pe RX 580. Pe Mac Pro lipsa imaginii a avut alte simptome.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">Rezultat</a> · <a href="#user-content-mbp-45">Precedent MacBook Pro · 45</a> · <a href="#user-content-mp-w1">MP-W1</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-16">Desktop 26C91</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-027"></a><strong>Următoarele trei sisteme</strong> <sub>· 027</sub><br/><strong>🟡 Upgrade-uri planificate</strong><br/><br/>Urmează două Mac-uri originale și un Hackintosh. MacBook Pro are două plăci grafice. Mac Pro și ASUS P5Q au procesoare fără AVX. Pe P5Q, confirmarea pornirii cu R9 rămâne separată.<br/><br/><sub><a href="#user-content-history-mbp">MacBook Pro</a> · <a href="#user-content-history-mp51">Mac Pro</a> · <a href="#user-content-history-p5q">P5Q</a> · <a href="#user-content-installer-022">022</a></sub></td>
<td width="50%" valign="top"><a name="installer-028"></a><strong>O singură aplicație</strong> <sub>· 028</sub><br/><strong>🟡 Plan pentru versiunea alfa și etapele următoare</strong><br/><br/>Alegi versiunea și opțiunile, creezi stickul și pornești de pe el pentru instalare sau upgrade. Plănuim să adăugăm reparații și feedback în aceeași aplicație. Mai târziu vrem să poți pregăti o partiție sau un volum APFS de pornire, fără stick extern.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Proiect</a> · <a href="#user-content-installer-003">003</a> · <a href="#user-content-installer-013">013</a> · <a href="#user-content-installer-014">014</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-029"></a><strong>Pornirea de pe stick cu EFI-ul PC-ului</strong> <sub>· 029</sub><br/><strong>🟢 Pornire confirmată pe ASUS</strong><br/><br/>Două extensii pentru Golden Gate se încărcau și în mediul de instalare bazat pe Tahoe. După ce proprietarul a limitat încărcarea lor la nucleul 27 și versiunile ulterioare, instalatorul a pornit.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/EFI/README.md">Exemplu EFI</a> · <a href="#user-content-pc-1">PC-1</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-030"></a><strong>1 ianuarie · După ultima repornire</strong> <sub>· 030</sub><br/><strong>🟢 27.3.1 · Verificare încheiată</strong><br/><br/>După upgrade am reparat afișarea, Firefox, accesul la cache-uri și un serviciu Xcode. La 19:07 proprietarul a confirmat rezultatul pe ASUS. Aceste intervenții au fost separate de upgrade-ul de pe stick.<br/><br/><sub><a href="#user-content-installer-026">026</a> · <a href="#user-content-pc-7">PC-7–PC-10</a> · <a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">Raport</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>

</details>

<details>
<summary>MacBook Pro 15″ · De la USB la SATA · 69 de intervenții</summary>

<a name="history-mbp"></a>

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

**S23 → S24** · Am mutat sistemul de dezvoltare de pe USB pe SATA intern. În S24 am restabilit serviciul de diagnostic al rețelei și am înregistrat explicit intervenția Wi-Fi. Numărul a trecut de la 68 la 69.

**20 decembrie · S25 → Cryptex S5** · Am restabilit serviciile Spotlight și de apel video. Trei intervenții au trecut în cache, iar CoreWiFi a revenit la versiunea originală din Build E.

**21 decembrie · S26** · Am confirmat FaceTime și Utilitar VoiceOver. Au trecut 42 de verificări după pornire și 41 la închidere. Seturile se suprapun. Investigația pe acest Mac s-a încheiat.

**Cele 69 de intervenții** · 55 în HAO, 11 în Cryptex și 3 pe volumul Data. Sunt 68 de identificatori distincți. [08](#user-content-mbp-08) și [68](#user-content-mbp-68) protejează componente diferite care deschid arhive Metal.

**Legătura cu instalatorul** · Mutarea sistemului pe SATA și testarea ambelor plăci grafice ne ajută să pregătim [planul pentru acest Mac](#user-content-installer-009). Instalarea de la zero, actualizarea, upgrade-ul și recuperarea fizică au nevoie de probe separate. [Următoarea etapă](#user-content-installer-027)

[Istoric complet](golden-gate/build-e/s26-source/HISTORY.ro.md) · [Compilare și verificare](golden-gate/build-e/s26-source/BUILD.ro.md) · [Surse și dovezi](golden-gate/build-e/s26-source/PATCHES.ro.md) · [Registrul S26](golden-gate/build-e/s26-source/REGISTRY.json) · [MacBook Pro](#user-content-mbp) · [Găsire · observația anterioară](golden-gate/build-e/s26-source/HISTORY.ro.md#mbp-053)

<details>
<summary><strong>01–24 · Pornirea utilitarelor Xcode → Adaptarea funcțiilor Metal</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-01"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p01">Pornirea utilitarelor Xcode</a></strong> <sub>· 01</sub><br/><sub>HAO · libhao</sub><br/><br/>Permite lansarea uneltelor Xcode prin xcrun pe Intel.<br/><br/><sub>Vezi și <a href="#user-content-core-090">ASUS P5Q</a> · <a href="#user-content-mp-9">MP-9</a></sub></td>
<td width="50%" valign="top"><a name="mbp-02"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p02">Versiunile bibliotecilor</a></strong> <sub>· 02</sub><br/><sub>HAO · libhao</sub><br/><br/>Oferă aplicațiilor versiunile bibliotecilor încărcate de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-03"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p03">Variabilele de mediu DYLD</a></strong> <sub>· 03</sub><br/><sub>HAO · libhao</sub><br/><br/>Aplică proceselor traduse aceleași reguli DYLD pe care le folosesc uneltele native de compilare.</td>
<td width="50%" valign="top"><a name="mbp-04"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p04">Meniul Partajează</a></strong> <sub>· 04</sub><br/><sub>HAO · libhao</sub><br/><br/>Corectează ordinea argumentelor pentru ca meniul contextual să afișeze opțiunile de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-05"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p05">Clase opționale absente</a></strong> <sub>· 05</sub><br/><sub>HAO · libhao</sub><br/><br/>Tratează clasele indisponibile pe Intel ca valori nule, inclusiv la descărcările în fundal.</td>
<td width="50%" valign="top"><a name="mbp-06"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p06">Lansarea programelor ARM</a></strong> <sub>· 06</sub><br/><sub>HAO · libhao</sub><br/><br/>Trimite cererile de pornire ARM către HAO pentru programe precum Python și instrumentele de diagnostic.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-07"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p07">Camera în FaceTime și Photo Booth</a></strong> <sub>· 07</sub><br/><sub>HAO · intrare Metal</sub><br/><br/>Protejează WindowServer la pornirea camerei, astfel încât imaginea de pe ecran să rămână stabilă.</td>
<td width="50%" valign="top"><a name="mbp-08"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p08">Arhive Metal pentru alte plăci grafice</a></strong> <sub>· 08</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Dock și Safari să refuze o arhivă precompilată pentru altă placă fără să se închidă.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-09"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p09">Centru de control</a></strong> <sub>· 09</sub><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Adaugă descrierile necesare pentru glisoare și tastele funcționale.</td>
<td width="50%" valign="top"><a name="mbp-10"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p10">Pornirea aplicației Vremea</a></strong> <sub>· 10</sub><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Descrie formatul datelor WeatherKit de care aplicația are nevoie la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-11"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p11">Orientarea interfeței</a></strong> <sub>· 11</sub><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Corectează direcția glisoarelor și poziția pictogramelor din bara de meniu.</td>
<td width="50%" valign="top"><a name="mbp-12"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p12">Rezultate asincrone în Swift</a></strong> <sub>· 12</sub><br/><sub>HAO · libhao</sub><br/><br/>Convertește rezultatele generice folosite de AirDrop și de serviciul de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-13"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p13">Erori Swift fără valoare</a></strong> <sub>· 13</sub><br/><sub>HAO · libhao</sub><br/><br/>Păstrează valoarea nulă între ARM și Intel când AirDrop verifică dacă a apărut o eroare.</td>
<td width="50%" valign="top"><a name="mbp-14"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p14">Definiții de interfață pentru Dock</a></strong> <sub>· 14</sub><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Leagă interfețele Dock și SkyLight de definițiile pregătite pentru această versiune de macOS.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-15"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p15">Intrarea apelurilor Metal</a></strong> <sub>· 15</sub><br/><sub>HAO · intrare Metal</sub><br/><br/>Adaptează cererile grafice ale aplicațiilor traduse pentru driverele Intel HD 4000 și NVIDIA GT 650M.</td>
<td width="50%" valign="top"><a name="mbp-16"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p16">Fundalul animat din Vremea</a></strong> <sub>· 16</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Pregătește texturile și efectele meteo pentru cele două plăci grafice ale MacBook-ului.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-17"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p17">Crearea texturilor</a></strong> <sub>· 17</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează cererile pentru texturi pe care driverele vechi nu le pot crea în forma solicitată.</td>
<td width="50%" valign="top"><a name="mbp-18"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p18">Driverele OpenGL și OpenCL</a></strong> <sub>· 18</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Împiedică apelarea funcțiilor de curățare ale driverului grafic după ce acesta a fost scos din memorie.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-19"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p19">Adâncime și șablon grafic</a></strong> <sub>· 19</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Combină două formate de randare pentru ca placa să poată desena harta din Vremea.</td>
<td width="50%" valign="top"><a name="mbp-20"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p20">Accesul procesorului la texturi</a></strong> <sub>· 20</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Folosește placa grafică pentru citire și scriere când procesorul nu poate accesa direct textura.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-21"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p21">Căutarea Spotlight</a></strong> <sub>· 21</sub><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Permite absența unei valori Objective-C din versiunea Intel și evită repornirile repetate ale serviciului.</td>
<td width="50%" valign="top"><a name="mbp-22"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p22">Sincronizarea memoriei grafice</a></strong> <sub>· 22</sub><br/><sub>HAO · K1 și intrare Metal</sub><br/><br/>Menține aceleași date în memoria procesorului și în cea a plăcii grafice dedicate.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-23"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p23">Accelerarea NVIDIA în aplicațiile traduse</a></strong> <sub>· 23</sub><br/><sub>HAO · identitate și K1</sub><br/><br/>Permite proceselor care rulează prin HAO să folosească Metal pe GT 650M.</td>
<td width="50%" valign="top"><a name="mbp-24"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p24">Adaptarea funcțiilor Metal</a></strong> <sub>· 24</sub><br/><sub>HAO · conversie Metal</sub><br/><br/>Transformă operațiile Metal recente în operații pe care le înțeleg driverele vechi.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · Aplicații Xcode disponibile numai pentru ARM → Texturi comprimate ASTC</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-25"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p25">Aplicații Xcode disponibile numai pentru ARM</a></strong> <sub>· 25</sub><br/><sub>Data · aplicații Xcode</sub><br/><br/>Adaugă o componentă de lansare Intel pentru ca Finder să poată deschide aplicațiile vizate.</td>
<td width="50%" valign="top"><a name="mbp-26"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p26">Montarea FAT32 și exFAT</a></strong> <sub>· 26</sub><br/><sub>Data · configurare de montare</sub><br/><br/>Selectează driverul de sistem compatibil pentru stickuri și partiții FAT și exFAT.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-27"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p27">Volume NTFS și BOOTCAMP</a></strong> <sub>· 27</sub><br/><sub>Data · serviciul NTFS și ntfs-3g</sub><br/><br/>Folosește ntfs-3g și păstrează accesul doar pentru citire când Windows a lăsat date în cache.<br/><br/><sub>Vezi și <a href="#user-content-core-089">089</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="mbp-28"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p28">Metal în programele Intel native</a></strong> <sub>· 28</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Expune funcțiile prin care Safari și alte aplicații Intel detectează plăcile grafice.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-29"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p29">NVIDIA în procesele native</a></strong> <sub>· 29</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Safari și serviciilor de autentificare să folosească GT 650M direct.</td>
<td width="50%" valign="top"><a name="mbp-30"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p30">Jurnalul importurilor opționale</a></strong> <sub>· 30</sub><br/><sub>HAO · libhao</sub><br/><br/>Elimină mesajele repetitive despre simboluri care pot lipsi prin proiectare.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-31"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p31">Șiruri și vectori C++</a></strong> <sub>· 31</sub><br/><sub>HAO · libhao</sub><br/><br/>Convertește șirurile și vectorii când aplicațiile ARM apelează biblioteci Intel.</td>
<td width="50%" valign="top"><a name="mbp-32"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p32">Identitatea tipurilor C++</a></strong> <sub>· 32</sub><br/><sub>HAO · libhao</sub><br/><br/>Permite excepțiilor și conversiilor dinamice să recunoască același tip în biblioteci diferite.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-33"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p33">Structuri Swift la pornire</a></strong> <sub>· 33</sub><br/><sub>HAO · libhao</sub><br/><br/>Corectează inițializarea tipurilor Swift pentru a evita blocarea aplicației.</td>
<td width="50%" valign="top"><a name="mbp-34"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p34">Previzualizarea modelelor 3D</a></strong> <sub>· 34</sub><br/><sub>HAO · libhao</sub><br/><br/>Ține componentele OpenUSD în același mediu HAO. Unele fișiere USDZ rămân incompatibile.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-35"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p35">Citirea claselor Objective-C</a></strong> <sub>· 35</sub><br/><sub>HAO · libhao</sub><br/><br/>Folosește masca de adrese stabilită de mediul de execuție pentru datele claselor.</td>
<td width="50%" valign="top"><a name="mbp-36"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p36">Notificări la încărcarea bibliotecilor</a></strong> <sub>· 36</sub><br/><sub>HAO · libhao</sub><br/><br/>Anunță o singură dată încărcarea fiecărei biblioteci ARM urmărite prin dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-37"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p37">Ordinea claselor Objective-C</a></strong> <sub>· 37</sub><br/><sub>HAO · libhao</sub><br/><br/>Pregătește clasele dintr-un grup de biblioteci în ordinea așteptată de macOS.</td>
<td width="50%" valign="top"><a name="mbp-38"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p38">Variabile proprii fiecărui fir</a></strong> <sub>· 38</sub><br/><sub>HAO · libhao</sub><br/><br/>Inițializează pentru fiecare fir de execuție datele locale ale bibliotecilor ARM.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-39"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p39">Încărcarea dinamică a bibliotecilor</a></strong> <sub>· 39</sub><br/><sub>HAO · libhao</sub><br/><br/>Așază bibliotecile cerute de codul ARM în poziția așteptată de dyld.</td>
<td width="50%" valign="top"><a name="mbp-40"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p40">Căutarea simbolurilor</a></strong> <sub>· 40</sub><br/><sub>HAO · libhao</sub><br/><br/>Extinde căutarea în bibliotecile de care depinde aplicația, în ordinea folosită de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-41"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p41">Citirea instrucțiunilor ARM</a></strong> <sub>· 41</sub><br/><sub>HAO · libhao</sub><br/><br/>Recunoaște instrucțiunile de autentificare a pointerilor la procesarea selectorilor din cache.</td>
<td width="50%" valign="top"><a name="mbp-42"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p42">Selectori Objective-C între ARM și Intel</a></strong> <sub>· 42</sub><br/><sub>HAO · libhao</sub><br/><br/>Traduce numai argumentele de tip selector. Astfel, logd_reporter își păstrează valorile numerice.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-43"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p43">Metode Objective-C fără tipuri declarate</a></strong> <sub>· 43</sub><br/><sub>HAO · libhao</sub><br/><br/>Preia tipurile metodei existente atunci când o aplicație adaugă o metodă fără descriere.</td>
<td width="50%" valign="top"><a name="mbp-44"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p44">Compilatorul Metal</a></strong> <sub>· 44</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite aplicației să primească o eroare de compilare și să continue să ruleze.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-45"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p45">Serviciile de sistem ale adaptorului</a></strong> <sub>· 45</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Folosește firele și datele inițializate de procesul care a încărcat adaptorul grafic.<br/><br/><sub><a href="#user-content-installer-026">Aceeași clasă de eroare pe ASUS · 026</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
<td width="50%" valign="top"><a name="mbp-46"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p46">Mesajele adaptorului Metal</a></strong> <sub>· 46</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Trimite diagnosticul în jurnal și lasă liberă ieșirea programelor din Terminal.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-47"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p47">Vizualizări de textură</a></strong> <sub>· 47</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează varianta cu cinci argumente pentru plăcile grafice mai vechi.</td>
<td width="50%" valign="top"><a name="mbp-48"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p48">Texturi comprimate ASTC</a></strong> <sub>· 48</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Decomprimă texturile ASTC pentru plăcile care nu acceptă formatul direct.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Meniurile Finder → Compatibilitatea Wi-Fi</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-49"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p49">Meniurile Finder</a></strong> <sub>· 49</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Închide un meniu rămas fără fereastră, astfel încât Finder să poată primi din nou comenzi.</td>
<td width="50%" valign="top"><a name="mbp-50"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p50">Coordonate grafice pe NVIDIA</a></strong> <sub>· 50</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează programele grafice care folosesc coordonate de 16 biți pentru GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-51"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p51">Argumente transmise prin stivă</a></strong> <sub>· 51</sub><br/><sub>HAO · libhao</sub><br/><br/>Transferă între ARM și Intel argumentele care nu încap în registrele procesorului.</td>
<td width="50%" valign="top"><a name="mbp-52"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p52">Stiva firului principal</a></strong> <sub>· 52</sub><br/><sub>HAO · libhao</sub><br/><br/>Păstrează stiva pentru programele care continuă după funcția principală, precum log stream.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-53"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p53">Servicii din sesiunea utilizatorului</a></strong> <sub>· 53</sub><br/><sub>HAO · libhao</sub><br/><br/>Permite proceselor de sistem să găsească serviciile AirDrop și Rapport ale utilizatorului conectat.</td>
<td width="50%" valign="top"><a name="mbp-54"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p54">Actori distribuiți în Swift</a></strong> <sub>· 54</sub><br/><sub>HAO · libhao</sub><br/><br/>Expune funcțiile Swift folosite la asocierea dispozitivelor și la transferurile AirDrop.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-55"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p55">Negocierea video în FaceTime</a></strong> <sub>· 55</sub><br/><sub>Cryptex S5 · AVConference în cache-ul dyld</sub><br/><br/>Permite continuarea apelului când unul dintre fluxurile video propuse nu poate fi decodat.</td>
<td width="50%" valign="top"><a name="mbp-56"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p56">Efecte vizuale în Vremea</a></strong> <sub>· 56</sub><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Adaptează efectele care folosesc amplificarea grafică pentru Intel HD 4000 și GT 650M.<br/><br/><sub>Vezi și <a href="#user-content-core-088">088</a> · <a href="#user-content-mp-3">MP-3</a> · <a href="#user-content-pc-3">PC-3</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-57"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p57">Verificarea codului pregătit în avans</a></strong> <sub>· 57</sub><br/><sub>HAO · libhao</sub><br/><br/>Verifică blocul de cod AOT la prima execuție, evitând verificarea lui la fiecare copiere.</td>
<td width="50%" valign="top"><a name="mbp-58"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p58">Memoria pentru codul tradus</a></strong> <sub>· 58</sub><br/><sub>HAO · libhao</sub><br/><br/>Limitează memoria rezervată codului tradus în procesele cu un buget redus.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-59"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p59">Gestionarea excepțiilor protejate</a></strong> <sub>· 59</sub><br/><sub>HAO · libhao</sub><br/><br/>Adaptează transmiterea excepțiilor către mecanismele native de tratare a erorilor.</td>
<td width="50%" valign="top"><a name="mbp-60"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p60">Indexul codului precompilat</a></strong> <sub>· 60</sub><br/><sub>HAO · libhao</sub><br/><br/>Salvează indexul în fișierul AOT pentru a evita reconstruirea lui la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-61"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p61">Memoria folosită de OpenUSD</a></strong> <sub>· 61</sub><br/><sub>HAO · libhao</sub><br/><br/>Eliberează tabelele temporare după ce biblioteca 3D a terminat de lucrat cu ele.</td>
<td width="50%" valign="top"><a name="mbp-62"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p62">Cache separat pentru fiecare program</a></strong> <sub>· 62</sub><br/><sub>HAO · libhao</sub><br/><br/>Cele două copii VoiceOver Utility primesc fișiere AOT distincte, chiar dacă au același identificator.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-63"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p63">Încărcarea cache-ului AOT</a></strong> <sub>· 63</sub><br/><sub>HAO · libhao</sub><br/><br/>Folosește costul real de memorie pentru a decide dacă un cache poate fi încărcat.</td>
<td width="50%" valign="top"><a name="mbp-64"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p64">Deblocarea cu Apple Watch</a></strong> <sub>· 64</sub><br/><sub>HAO · libhao_identity</sub><br/><br/>Adaptează comunicarea cu AppleKeyStore pentru deblocarea Mac-ului de la ceas.<br/><br/><sub>Vezi și <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-65"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p65">Numele și calea aplicației</a></strong> <sub>· 65</sub><br/><sub>HAO · libhao_identity</sub><br/><br/>Permite aplicațiilor lansate prin HAO să își identifice propriul nume și dosar în CoreFoundation.</td>
<td width="50%" valign="top"><a name="mbp-66"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p66">Scrierea paginilor de cod</a></strong> <sub>· 66</sub><br/><sub>HAO · libhao</sub><br/><br/>Completează și verifică pagina înainte de execuție pentru a evita căderile serviciului Găsire.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-67"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p67">Tabelele cache-ului ARM</a></strong> <sub>· 67</sub><br/><sub>HAO · libhao</sub><br/><br/>Reduce memoria ocupată de tabelele bibliotecilor ARM în fiecare proces tradus.</td>
<td width="50%" valign="top"><a name="mbp-68"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p68">Arhive Metal în modulul grafic</a></strong> <sub>· 68</sub><br/><sub>HAO · modul grafic K1</sub><br/><br/>Permite modulului K1 să semnaleze o arhivă incompatibilă fără să oprească procesul care o deschide.</td>
</tr>
<tr>
<td colspan="2" valign="top"><a name="mbp-69"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p69">Compatibilitatea Wi-Fi</a></strong> <sub>· 69</sub><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Tratează o funcție absentă pe Intel pentru ca serviciul de rețea și configurările Wi-Fi să funcționeze.<br/><br/><sub>Vezi și <a href="#user-content-core-082">082</a></sub></td>
</tr>
</table>

</details>

</details>

<details>
<summary>Mac Pro 5,1 · A doua instalare de pe USB · 9 reparații și o soluție temporară</summary>

<a name="history-mp51"></a>

**29 decembrie · 27.3 (26C62)** · Versiunea 917 a refuzat acest Mac fără AVX. Cu 918 am instalat pe SSD-ul intern. După instalare, ecranul a rămas negru până la reparația pentru FirePro W5100.

**30 decembrie · Acceptat pentru utilizare zilnică.** Proprietarul a închis etapa 27.3 pentru acest exemplar. Cele nouă reparații au fost confirmate în limitele probelor. Doar pentru Vremea am verificat scoaterea și reaplicarea reparației.

[Rezumat](#user-content-mp51) · [Fișa USB 024](#user-content-installer-024) · [Hardware și rezultate](golden-gate/mac-pro-5-1-w5100/README.ro.md) · [Registru](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Compilare și limite](golden-gate/mac-pro-5-1-w5100/BUILD.ro.md) · [Galerie](golden-gate/images/macpro51/README.ro.md)

<table>
<tr>
<td width="50%" valign="top"><a name="mp-1"></a><strong>Ecranul negru la pornirea interfeței</strong> <sub>· MP-1</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>HAO oferă acum răspunsul Metal pe care îl așteaptă driverul AMD din Monterey. Interfața a pornit pe FirePro W5100.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#1-ecran-negru-cu-driverul-grafic-din-monterey">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-2">MP-2</a></sub></td>
<td width="50%" valign="top"><a name="mp-2"></a><strong>Pâlpâirea imaginii</strong> <sub>· MP-2</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am restabilit biblioteca RenderBox de la Apple și am sincronizat accesul la datele grafice. Proprietarul a confirmat imaginea stabilă.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#2-pâlpâirea">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-3">PC-3</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-3"></a><strong>Harta din Vremea</strong> <sub>· MP-3</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Decodăm texturile ASTC 8×8 înainte să ajungă la placă. Harta se deschide din nou. Pe GTX 780 Ti urmărim separat harta mică și harta mare.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#3-vremea">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
<td width="50%" valign="top"><a name="mp-4"></a><strong>Pornirea controlerelor USB</strong> <sub>· MP-4</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am păstrat listele controlerelor sub limita de 4 GB. Au pornit controlerele USB 2 și USB 1.1. Aceeași corecție a ajutat USB 2 pe P8Z77-V.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#4-controlerele-usb-2-și-usb-11">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-2">PC-2</a> · <a href="#user-content-mp-5">MP-5</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-5"></a><strong>USB 1.1 și Bluetooth</strong> <sub>· MP-5</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>După MP-4 am ținut și paginile intermediare de transfer sub 4 GB. Bluetooth a funcționat. Transferurile mari rămân netestate, iar pe P5Q problema USB 1.1 rămâne deschisă.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#5-transferurile-usb-11-și-bluetooth">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-core-067">067</a></sub></td>
<td width="50%" valign="top"><a name="mp-6"></a><strong>Pagini web și Sandbox</strong> <sub>· MP-6</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Adaptarea profilurilor a permis încărcarea paginilor în Safari, Chrome și Firefox. Regulile pe care componenta din Tahoe nu le recunoaște rămân neaplicate, ceea ce reduce protecția.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#6-profilurile-sandbox">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-1">PC-1</a> · <a href="#user-content-pc-8">Firefox pe ASUS · PC-8</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-7"></a><strong>Bibliotecile sistemului și discurile</strong> <sub>· MP-7</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am refăcut cache-ul Cryptex pentru procesoare fără AVX. Noul adaptor transmite identitatea reală a apelantului. Am montat discuri NTFS și exFAT. Pe ASUS adaptorul este acum instalat. Montarea la rece rămâne de verificat.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#7-cryptex-refăcut">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-installer-011">011</a></sub></td>
<td width="50%" valign="top"><a name="mp-8"></a><strong>Mesaje, FaceTime și Apple Watch</strong> <sub>· MP-8</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>După corecțiile HAO, Mesaje și FaceTime au rămas conectate. Am confirmat apelurile cu sunet, AirDrop și deblocarea cu ceasul. KGP a identificat cauza problemei de deblocare.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#8-runtime-ul-hao-mesaje-facetime-xcode-apple-watch">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-5">PC-5</a> · <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-9"></a><strong>XCTest și Swift Testing după repornire</strong> <sub>· MP-9</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>După proba izolată am rulat swift test pe sistemul instalat. Ambele teste au trecut împreună, cu codul 0. Proba acoperă lansarea prin posix_spawn. Verificarea separată a gazdei de compilare rămâne la 20/21.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#9-swift-test">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/mac-pro-5-1-w5100/BUILD.ro.md">Proba separată</a></sub></td>
<td width="50%" valign="top"><a name="mp-w1"></a><strong>Imaginea la pornire</strong> <sub>· MP-W1</sub><br/><strong>🟡 Soluție temporară</strong><br/><br/>Un serviciu local repornește serviciul de afișare Apple dacă acesta s-a oprit. Cauza este necunoscută. Soluția rămâne pe acest Mac, în afara instalatorului și a celor nouă reparații.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md#mp-w1--soluție-de-ocolire-pentru-imaginea-la-pornire">Explicație și surse</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/mac-pro-5-1-w5100/README.ro.md">Limite</a> · <a href="#user-content-installer-026">Caz distinct pe ASUS · 026</a></sub></td>
</tr>
</table>

**Limite** · Find My s-a oprit de două ori la 71 de secunde distanță. Cauza rămâne necunoscută. Urmărim separat [observația de pe MacBook Pro](golden-gate/build-e/s26-source/HISTORY.ro.md#mbp-053), [cazul P5Q](#user-content-core-060) și [observația de pe ASUS P8Z77-V](#user-content-asus-limits). RadeonSensor este dezactivat. Calculatorul nu are cameră sau microfon. [Pașii instalării](golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md) au fost documentați. [Upgrade-ul acestui Mac](#user-content-installer-027) rămâne de testat.

</details>

<details>
<summary>ASUS P5Q · Evoluție, 102 fișe publice și probleme deschise</summary>

<a name="history-p5q"></a>

**ASUS P5Q · Q9300 Penryn · GeForce GTX 780 Ti · 27.2.1 (26B131)**

**Conexiune și cameră.** Am conectat calculatorul la [Wi-Fi](#user-content-core-037). Am obținut imagine de la camera USB, iar indicatorul verde s-a stins după ce am închis FaceTime și Photo Booth. [Fișa 086](#user-content-core-086)

**Vremea și discurile externe.** Proprietarul a confirmat revenirea [hărții mari](#user-content-core-093) și, ulterior, actualizarea [hărții mici](#user-content-core-061). Am citit și scris pe [discul NTFS](#user-content-core-089). Au funcționat și discurile FAT și exFAT testate.

**Ultima pornire confirmată.** Calculatorul a pornit după ce am revenit la versiunea R8 și la configurația anterioară a porturilor USB. Pentru că am schimbat două lucruri deodată, cauza rămâne neclară. Am reinstalat R9 și mai avem de verificat ce se întâmplă după pornire.

**Pentru programatori.** MacPorts funcționează în configurația minimă. Am folosit Xcode și uneltele de compilare cu pași suplimentari pe Core 2.

**Legătura cu instalatorul** · Am păstrat Tahoe pe același disc. Această instalare a folosit o [partiție separată](#user-content-installer-013). Procesorul Penryn are nevoie de [propria variantă HAO](#user-content-installer-010). Rezultatul de pe Mac Pro fără AVX se verifică separat pe P5Q.

[Rezultate](golden-gate/core2/r11-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/core2/r11-source/BUILD.ro.md) · [Teste și limite](golden-gate/core2/r11-source/EVIDENCE.json) · [Testele anterioare și camera](golden-gate/core2/r10-source/STATUS.ro.md) · [Istoricul Core 2](golden-gate/core2/CHRONOLOGY.ro.md) · [Fișe suplimentare](golden-gate/core2/r11-source/R434-ISSUE-CARDS.json) · [ASUS P5Q](#user-content-core) · [Plan de upgrade](#user-content-installer-027)

**Evoluția dezvoltării**

<table>
<tr>
<td width="50%" valign="top"><sub>08–09.12.2026 · P1–P9</sub><br/><strong>Verificarea procesorului</strong><br/>Am verificat ce operații poate face procesorul mai vechi. Au trecut 58 de teste în Tahoe.<br/><br/><a href="golden-gate/core2/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>09.12.2026 · E0</sub><br/><strong>Prima pornire pe Core 2</strong><br/>Am ajuns la desktop, am testat USB 2 și am păstrat instalarea Tahoe.<br/><br/><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>09–10.12.2026 · R4–R6</sub><br/><strong>Wi-Fi, Safari și discuri</strong><br/>Am conectat calculatorul la Wi-Fi, am testat Safari și am scris fișiere pe un disc Windows.<br/><br/><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>10–11.12.2026 · R6G / R6H-S4</sub><br/><strong>Primele programe Swift</strong><br/>Am verificat separat construirea și rularea programelor de test.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>11.12.2026 · K1j / AWDL</sub><br/><strong>Dispozitive din apropiere</strong><br/>Am recuperat descoperirea prin rețeaua locală Apple. Transferul fișierelor cere un test separat.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>12.12.2026 · R255–R271</sub><br/><strong>Harta mică din Vremea</strong><br/>Am oprit prima serie de încercări și am continuat pe o instalare nouă.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>12–13.12.2026 · C2N-A / B</sub><br/><strong>O instalare pentru placa NVIDIA</strong><br/>După proba virtuală, am ajuns la prima autentificare pe calculator.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · R2</sub><br/><strong>Desktop și cameră</strong><br/>Am verificat desktopul, Centrul de control și imaginea camerei.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Indicatorul camerei</strong><br/>Lumina verde se stinge după închiderea aplicației care folosește camera.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Instrumente de programare</strong><br/>Xcode 27.2 s-a deschis. Cele șapte probe separate ale uneltelor au trecut.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · R8</sub><br/><strong>Harta meteo se actualizează</strong><br/>Am urmărit harta mică în mișcare. Calculatorul a repornit normal în testul cu discul Windows.<br/><br/><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate și limite</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · R9</sub><br/><strong>Verificarea după reinstalare</strong><br/>Am reinstalat R9 la ora locală 21:15. Până la verificarea după pornire, R8 rămâne versiunea confirmată.<br/><br/><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate și limite</a></td>
</tr>
</table>

**Istoricul problemelor și al reparațiilor**

Deschide un grup pentru a vedea ce s-a întâmplat și ce am testat. Numerele identifică problemele în registrul proiectului. Rezultatele vechi se referă la etapa indicată.

Cele 102 fișe au numerele din documentația publică. Seria sare de la 068 la 071. Numerele reparațiilor candidate din R9 formează o serie separată.

<details>
<summary><strong>001–023 · 23 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>Pornirea pe un procesor Core 2</strong> <sub>· 001</sub><br/><strong>🟢 Închis</strong><br/><br/>Profilul CPU Penryn acceptă capabilitățile reale, fără a declara AVX, SSE4.2 sau POPCNT inexistente; P1 trecut pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-102">102</a></sub></td>
<td width="50%" valign="top"><a name="core-002"></a><strong>Instrucțiuni mai noi decât procesorul</strong> <sub>· 002</sub><br/><strong>🟢 Închis</strong><br/><br/>Gardă ISA și rutare către implementarea compatibilă; calificare P2/P3 pe hardware.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-003"></a><strong>Compatibilitatea calculelor pe Core 2</strong> <sub>· 003</sub><br/><strong>🟢 Închis</strong><br/><br/>Emițătorul respectă profilul CPU și evită SSE4.2; lowering-ul optimizat apare separat la 019.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-004"></a><strong>Accesul simultan la memorie</strong> <sub>· 004</sub><br/><strong>🟢 Închis</strong><br/><br/>Perechile de registre folosesc CMPXCHG16B și probe de atomicitate; calificare P1/P2.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-005"></a><strong>Reutilizarea codului potrivit pentru procesor</strong> <sub>· 005</sub><br/><strong>🟢 Închis</strong><br/><br/>Cache-urile incompatibile sunt refuzate; formatul dependent de profil este documentat.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-006"></a><strong>Cerințele minime ale procesorului</strong> <sub>· 006</sub><br/><strong>🟢 Închis</strong><br/><br/>Compilarea pentru Penryn și verificarea ISA au permis execuția runtime-ului pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-007"></a><strong>Componentele care rulează direct pe Intel</strong> <sub>· 007</sub><br/><strong>🟢 Închis</strong><br/><br/>Inventarierea a separat componentele compatibile de libhao care necesita adaptare; P9 a calificat runtime-ul.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-008"></a><strong>Construirea aplicațiilor pentru Intel</strong> <sub>· 008</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Shim SDK 26.5 pentru laborator; nu se declară un SDK universal de release.<br/><br/><sub><a href="golden-gate/core2/BUILD.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-009"></a><strong>Fișiere temporare după teste</strong> <sub>· 009</sub><br/><strong>🟢 Închis</strong><br/><br/>Curățarea controlată a rapoartelor proprii a trecut proba R2; nu este patch de sistem.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-010"></a><strong>Adaptarea graficii la GeForce GTX 780 Ti</strong> <sub>· 010</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Calificarea generală R4 nu este închisă; păstrăm numai funcțiile demonstrate separat, inclusiv AIR-I16.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-011"></a><strong>Alegerea versiunii compatibile de Tahoe</strong> <sub>· 011</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Decizia de asamblare a stabilit donorul 25G342; Tahoe de lucru al P5Q rămâne separat.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-012"></a><strong>Încărcarea sistemului la pornire</strong> <sub>· 012</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Cazurile MouSSE/telemetrap nu sunt integral calificate; nu există simptom vizibil nou în R265.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-013"></a><strong>Citirea memoriei protejate</strong> <sub>· 013</sub><br/><strong>🟢 Închis</strong><br/><br/>Calea de recuperare a faultului tratează citirea paginii; P2 a verificat interpretorul și JIT.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-014"></a><strong>Citiri repetate din memoria protejată</strong> <sub>· 014</sub><br/><strong>🟢 Închis</strong><br/><br/>Defectul latent P1 a fost reprodus și remediat în P2, cu martor pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-015"></a><strong>Stabilitatea citirii datelor din memorie</strong> <sub>· 015</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Statisticile și cazurile de remapare sunt documentate; verificare suplimentară de laborator, nu defect vizibil.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-016"></a><strong>Viteza operațiilor în memorie</strong> <sub>· 016</sub><br/><strong>🟢 Închis</strong><br/><br/>Emisie compatibilă optimizată; fib 90,7 → 23,6 ms și copiere 239 → 95 ms în P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-017"></a><strong>Recunoașterea funcțiilor procesorului</strong> <sub>· 017</sub><br/><strong>🟢 Închis</strong><br/><br/>Regula este centralizată în emițător; P3 a raportat zero emisii negardate în probe.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-018"></a><strong>Testele pentru procesoare Intel mai vechi</strong> <sub>· 018</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Martorul Penryn verifică comportamentul intenționat al fallback-ului CRC32C; P5 acceptat.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-019"></a><strong>Viteza calculelor în paralel</strong> <sub>· 019</sub><br/><strong>🟢 Închis</strong><br/><br/>Comparațiile compatibile SSE2 reduc rutările către interpretor de la 56.824 la 1.028 în P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-020"></a><strong>Rapoartele de eroare produse de teste</strong> <sub>· 020</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Testul fatal după fork a fost tratat în colector; P4 cere zero reziduuri proprii.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-021"></a><strong>Când se înregistrează rezultatele testelor</strong> <sub>· 021</sub><br/><strong>🟢 Închis</strong><br/><br/>Comutatorul de diagnostic este citit odată cu opțiunile de pornire; P5 a verificat contractul.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-022"></a><strong>Schimbul de date între componente</strong> <sub>· 022</sub><br/><strong>🟢 Închis</strong><br/><br/>Interfața diferențiază profilul Penryn pentru a preveni legarea incompatibilă; calificare P5.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-023"></a><strong>Localizarea fișierelor temporare</strong> <sub>· 023</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Normalizarea căilor a recuperat proba de politică AOT P5.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>024–047 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-024"></a><strong>Programe care pornesc cu drepturi speciale</strong> <sub>· 024</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Eșec de laborator observat și pe referința Ivy; nu este atribuit automat Penryn.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-025"></a><strong>Compatibilitatea aplicațiilor Objective-C</strong> <sub>· 025</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Cazul blocks2 a fost corectat prin varsniff; rămâne proba cu biblioteca slabă lipsă.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-026"></a><strong>Compararea cu rezultatele obținute pe iMac</strong> <sub>· 026</sub><br/><strong>🟢 Închis</strong><br/><br/>Decodorul varsniff recunoaște prologul VEX; P6 a fost reevaluat ca trecut pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-027"></a><strong>Viteza accesului la memoria de lucru</strong> <sub>· 027</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Optimizare opțională, fără slăbirea atomicității; numai dacă aplicațiile reale justifică investigația.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-028"></a><strong>Adaptarea la o generație Intel mai veche</strong> <sub>· 028</sub><br/><strong>🟢 Închis</strong><br/><br/>Profilul Penryn a fost integrat și P9 a obținut 58/58 sub Tahoe; nu este o probă Golden integrală.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-029"></a><strong>Fișierele necesare din Tahoe</strong> <sub>· 029</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Asamblarea E0 folosește donorul și KDK documentate; dependențele externe se obțin autorizat.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-030"></a><strong>Alegerea între Golden și Tahoe la pornire</strong> <sub>· 030</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Topologia pe același disc și pornirea prin același OpenCore sunt confirmate; EFI rămâne la proprietar.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-installer-013">013</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>Decomprimarea fișierelor pe Core 2</strong> <sub>· 031</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Încărcarea sub kernelul Golden rămâne de calificat; nicio intervenție preventivă.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>Recunoașterea configurației de pornire</strong> <sub>· 032</sub><br/><strong>🟢 Închis</strong><br/><br/>Verificările folosesc același format de citire; mecanism de audit, nu modificare EFI.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>Pornirea cu dispozitive USB 2 conectate</strong> <sub>· 033</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecția de alocare DMA prin OpenCore a fost aplicată de proprietar; USB 2 confirmat pe P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-067">067</a> · <a href="#user-content-pc-2">PC-2</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-034"></a><strong>Deschiderea aplicațiilor dintr-un cont obișnuit</strong> <sub>· 034</sub><br/><strong>🟢 Închis</strong><br/><br/>Permisiunile directoarelor au fost corectate; erorile de acces nu au reapărut în proba de boot.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-035"></a><strong>Pornirea interfeței grafice</strong> <sub>· 035</sub><br/><strong>🟢 Închis</strong><br/><br/>Ingress-ul și carrier-ul Metal au fost reconciliate; semnătura layouts a dispărut din proba de pornire.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-036"></a><strong>Blocaj înainte de autentificare</strong> <sub>· 036</sub><br/><strong>🟢 Închis</strong><br/><br/>Planificatorul Metal clasic a recuperat login-ul; calificarea grafică se face separat.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-037"></a><strong>Conectarea la Wi-Fi</strong> <sub>· 037</sub><br/><strong>🟢 Închis</strong><br/><br/>Conexiune recuperată cu SimpleBCM (laobamac); implementarea restricționată nu se redistribuie.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-038"></a><strong>Accesul la discuri Windows și stickuri USB</strong> <sub>· 038</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>În testele recente am putut citi și scrie pe volumul NTFS. Au funcționat și discurile FAT și exFAT. Mai multe detalii la 089.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-089">089</a> · <a href="#user-content-core-098">098</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>Rularea paginilor cu JavaScript</strong> <sub>· 039</sub><br/><strong>🟡 Confirmare delimitată R2</strong><br/><br/>Adaptarea Penryn respectă capabilitățile CPU. Reinstalată în R2: zero rapoarte softwareupdated în fereastra măsurată; execuția completă a nivelurilor JIT rămâne de calificat (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-084">084</a> · <a href="#user-content-core-101">101</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>Găsire și serviciile din fundal</strong> <sub>· 040</sub><br/><strong>🔴 Deschis</strong><br/><br/>CoreWiFi și CoreSpotlight au rezultate favorabile delimitate în R2. hybridsearchd și searchpartyd încă au căderi; Find My rămâne în cercetare la 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-060">060</a> · <a href="#user-content-core-082">082</a> · <a href="#user-content-core-083">083</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>Setările Safari</strong> <sub>· 041</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, Safari se închidea la deschiderea configurărilor. Detaliile testului sunt la 080.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-080">080</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>Deschiderea aplicației Terminal</strong> <sub>· 042</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, Terminal se putea bloca la deschidere. Vezi și testul grafic de la 085.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-085">085</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>Instalarea uneltelor de dezvoltare</strong> <sub>· 043</sub><br/><strong>🟡 Recuperare delimitată R10</strong><br/><br/>MacPorts minim și uneltele native sunt din nou instalate; Xcode 27.2 pornește. Integrarea completă Xcode rămâne în lucru (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-090">090</a> · <a href="#user-content-core-095">095</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>Aplicații scrise pentru procesoare Apple</strong> <sub>· 044</sub><br/><strong>🟢 Închis</strong><br/><br/>Stratul de lansare este recuperat în domeniul acceptat; cazurile root neautorizate rămân separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>Pornirea compilatorului pe Intel</strong> <sub>· 045</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, cele șapte teste separate de compilare au trecut. Fluxul ulterior cu Xcode este la 090.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-090">090</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>Mesaje despre fișiere lipsă la pornirea programelor</strong> <sub>· 046</sub><br/><strong>🟡 Reparație reinstalată</strong><br/><br/>PATCH-013 a fost reinstalat în R2. Citirea post-instalare pentru acest simptom rămâne deschisă (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-076">076</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>Deschiderea OpenCore Configurator</strong> <sub>· 047</sub><br/><strong>🟢 Închis</strong><br/><br/>Navigarea a fost confirmată după corecția JSC și reutilizarea shaderelor; workaround-ul inițial JIT retras.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>Detectarea camerei USB</strong> <sub>· 048</sub><br/><strong>🟡 Imagine confirmată</strong><br/><br/>R2 a recuperat imaginea USB și Continuity Camera. În R10, indicatorul verde se stinge corect în FaceTime și Photo Booth (086). Acceptanța integrală a construcției rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-077">077</a> · <a href="#user-content-core-086">086</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>Aplicațiile care se deschid la autentificare</strong> <sub>· 049</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, fereastra se închidea la alegerea aplicațiilor care pornesc automat. Vezi și 091.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-091">091</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>Stabilitatea compilatorului grafic</strong> <sub>· 050</sub><br/><strong>🔴 Deschis</strong><br/><br/>Actualizarea serializerului PSP nu a remediat căderile existente. Sunt pregătite intervenții de compatibilitate și se păstrează investigația cauzei (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-085">085</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-092">092</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>Întârzierea la clic în bara de meniu</strong> <sub>· 051</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Atribuită AppleMonitorCenter; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>Contul de instalare MacPorts</strong> <sub>· 052</sub><br/><strong>🟢 Confirmat în R10</strong><br/><br/>Setul minim MacPorts 2.12.7 a fost recuperat, inclusiv contul de serviciu și 69 de porturi în setul copiat. Probele Python, pip, git și zstd sunt consemnate în predare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>Deschiderea Xcode</strong> <sub>· 053</sub><br/><strong>🟢 Lansare confirmată R10</strong><br/><br/>După corecția lansatorului R2, Xcode 27.2 a pornit pe P5Q. Calificarea completă a aplicației rămâne separată (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-090">090</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>Încărcarea paginilor în Safari</strong> <sub>· 054</sub><br/><strong>🟡 De confirmat</strong><br/><br/>Precompilarea reală și reutilizarea pipeline-urilor au recuperat navigarea; verificare reziduală GPU și titluri.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>Două pictograme Xcode în Dock</strong> <sub>· 055</sub><br/><strong>🟡 În așteptare</strong><br/><br/>Mutarea reversibilă din construcția anterioară este istorică. În noul C2X, corectarea iconițelor și mutarea Xcode-Real așteaptă execuția și confirmarea vizuală.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>Primirea prin AirDrop</strong> <sub>· 056</sub><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Absorbit în investigația AirDrop 068; nu este o afirmație că transferurile RX/TX sunt validate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-068">068</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>Modele 3D în Previzualizare</strong> <sub>· 057</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limită Placement Heap acceptată; nu se dezvoltă emulare exclusiv pentru Preview.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>Desenarea hărții în Vremea</strong> <sub>· 058</sub><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Înlocuit de problema 061; nu se contabilizează drept remediere separată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>Pornirea conexiunii Bluetooth</strong> <sub>· 059</sub><br/><strong>🔴 Deschis</strong><br/><br/>Citirea R2 anterioară instalării a găsit AWDL activ, dar limitări ale modulului Bluetooth terț. Diagnosticul și transferurile AirDrop rămân separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-081">081</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>Stabilitatea aplicației Găsire</strong> <sub>· 060</sub><br/><strong>🔴 Deschis</strong><br/><br/>Serviciul de localizare are nevoie de o nouă verificare pe R9. Nu avem încă un rezultat după pornire.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-104">104</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>Harta precipitațiilor din Vremea</strong> <sub>· 061</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Pe placa NVIDIA GTX 780 Ti, harta mică din Vremea a început să se actualizeze după sincronizarea datelor grafice.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/CpuGuard-z.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>Reporniri ale plăcii video în timpul analizei fotografiilor</strong> <sub>· 062</sub><br/><strong>🟡 În observare</strong><br/><br/>Cauza istorică rămâne documentată. Pe C2N-B + R2 nu s-au observat resetări GPU de la instalare; calificarea pe termen lung rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>Consumul de resurse la pregătirea graficii</strong> <sub>· 063</sub><br/><strong>🔴 Deschis</strong><br/><br/>Căderile și consumul de resurse sunt probleme distincte. Se califică soluțiile pentru compilator, apoi se măsoară din nou încărcarea și timpul de compilare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-096">096</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>Descoperirea dispozitivelor după repornirea Wi-Fi</strong> <sub>· 064</sub><br/><strong>⚪ Remediere istorică</strong><br/><br/>Garda AWDL a funcționat în construcția anterioară. Pe C2N-B, citirea înainte de R2 a găsit AWDL activ și un peer; garda nu a fost reinstalată. Transferurile nu sunt implicit calificate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-068">068</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>Identificarea Bluetooth în contul Apple</strong> <sub>· 065</sub><br/><strong>🟢 Închis</strong><br/><br/>Asocierea identității a fost raportată recuperată; dublura descoperirii rămâne la 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-068">068</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>Detectarea dispozitivelor Apple prin Bluetooth</strong> <sub>· 066</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limitarea modulului Bluetooth terț este documentată; decizia hardware aparține proprietarului. Nu se generalizează la toate transferurile.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-081">081</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>Dispozitive USB 1.1</strong> <sub>· 067</sub><br/><strong>🔴 Deschis</strong><br/><br/>Funcționarea dispozitivelor USB 1.1 pe această configurație rămâne nerezolvată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-mp-5">MP-5</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>Dispozitive afișate de două ori în AirDrop</strong> <sub>· 068</sub><br/><strong>🔴 Deschis</strong><br/><br/>Mai avem de verificat dacă același calculator apare de două ori în AirDrop și dacă poate primi fișiere.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-081">081</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-mbp">MacBook Pro</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>Pornirea după actualizări de sistem</strong> <sub>· 071</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>DYN a demonstrat pornirea, dar a fost retras; E0 rămâne activ conform deciziei proprietarului.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a> · <a href="#user-content-core-104">104</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>072–086 · 15 fișe</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-072"></a><strong>Folosirea plăcii NVIDIA fără grafică Intel</strong> <sub>· 072</sub><br/><strong>🟢 Construcție instalată</strong><br/><br/>Fundația C2N-B pentru NVIDIA este păstrată. Runtime-ul HAO actualizat a fost portat pe Penryn și instalat; probele de laborator nu echivalează cu acceptanța integrală.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Surse</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-073"></a><strong>Pâlpâirea imaginii</strong> <sub>· 073</sub><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>BUFCOH-N asigură coerența bufferelor; pâlpâirea a dispărut în proba proprietarului. PATCH-043 rămâne candidat instalat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/kit-20261213-181253/surse/BufCoherence.m">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-074"></a><strong>Selectarea microfonului</strong> <sub>· 074</sub><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>Garda de afișaj din ingress a recuperat deschiderea configurării intrării audio fără căderea WindowServer. PATCH-044 rămâne candidat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-075"></a><strong>Vremea în bara de meniu</strong> <sub>· 075</sub><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>Cele nouă unități de interfață HAO au fost restabilite. Vremea din meniu și Control Center funcționează în proba R2; PATCH-045 așteaptă acceptanța integrală.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-076"></a><strong>Fișiere semnalate ca lipsă</strong> <sub>· 076</sub><br/><strong>🟡 Instalat · verificare restantă</strong><br/><br/>Reparația căii de căutare a fost reinstalată. Rezultatul specific trebuie verificat după pornire; nu se confundă cu blocarea Terminalului (085).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-077"></a><strong>Camera USB și camera iPhone-ului</strong> <sub>· 077</sub><br/><strong>🟡 Imagine confirmată · candidat</strong><br/><br/>Imaginea USB și iPhone a fost recuperată în R2. Problema indicatorului verde a fost rezolvată în proba R10 (086); PATCH-046 rămâne candidat instalat în registrul anterior.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-086">086</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>Activitatea sistemului după autentificare</strong> <sub>· 078</sub><br/><strong>🔴 Deschis</strong><br/><br/>Încărcarea mare după login a scăzut, dar indexarea, căderile serviciilor și consumul de memorie trebuie separate prin măsurători comparabile.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-097">097</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>Deschiderea aplicației Vremea</strong> <sub>· 079</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Vremea se deschide și harta mică se actualizează. Fundalul animat necesită o verificare separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>Deschiderea configurărilor Safari</strong> <sub>· 080</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10 am urmărit cum citește Safari datele grafice când deschidem configurările. Pentru rezultatul actual avem nevoie de o probă publică separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>Dispozitive vizibile în AirDrop</strong> <sub>· 081</sub><br/><strong>🔴 Deschis</strong><br/><br/>Calculatorul a detectat servicii din apropiere, dar nu am observat anunțurile Bluetooth Apple așteptate. Primirea fișierelor rămâne de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-068">068</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>Repornirea repetată a serviciului de rețea</strong> <sub>· 082</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreWiFi a fost reinstalată. Niciun raport symptomsd în intervalul observat după R2; calificarea mai largă rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>Indexarea fișierelor pentru căutare</strong> <sub>· 083</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreSpotlight a fost reinstalată. Zero rapoarte corespotlightd după instalare în intervalul observat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-097">097</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>Paginile web pe procesorul Core 2</strong> <sub>· 084</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Reparația pentru JIT fără AVX a fost reinstalată. Zero rapoarte softwareupdated în intervalul observat; aceasta nu certifică toate nivelurile JIT.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>Terminal și pregătirea efectelor grafice</strong> <sub>· 085</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, pregătirea graficii eșua uneori. Trebuie verificate separat pornirea Terminalului și afișarea corectă a ferestrei.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-092">092</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>Indicatorul verde după închiderea Photo Booth</strong> <sub>· 086</sub><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>A fost corectată durata de viață a bibliotecilor încărcate. Proprietarul a confirmat stingerea normală a indicatorului după FaceTime și Photo Booth, fără mascarea indicatorului de confidențialitate.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details open>
<summary><strong>087–104 · 18 fișe · Cele mai recente rezultate</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>Instalarea uneltelor Apple</strong> <sub>· 087</sub><br/><strong>🟢 Remediat</strong><br/><br/>Uneltele de dezvoltare au declanșat accidental instalarea CLT. Folderul și chitanțele au fost eliminate controlat. Uneltele autorizate C2X instalate ulterior sunt distincte.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a> · <a href="#user-content-core-095">095</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>Efectele grafice din Vremea</strong> <sub>· 088</sub><br/><strong>🟡 În verificare</strong><br/><br/>Am confirmat că harta mică se actualizează. Rămâne de verificat dacă toate efectele grafice din Vremea se afișează corect.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>Citirea și scrierea pe discuri externe</strong> <sub>· 089</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am citit și scris pe volumul Windows testat. Discurile FAT și exFAT au funcționat. Instalarea de la zero a componentei NTFS și revenirea independentă sunt încă de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/CONSTRUIRE.txt">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-098">098</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>Xcode și MacPorts pe Core 2</strong> <sub>· 090</sub><br/><strong>🟡 În verificare</strong><br/><br/>Folosim o instalare minimă de MacPorts. Xcode și uneltele au funcționat cu pași suplimentari. Pornirea directă, ca pe MacBook Pro, rămâne de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a> · <a href="#user-content-core-095">095</a> · <a href="#user-content-mbp-01">MacBook Pro</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>Setările pentru deschiderea aplicațiilor la login</strong> <sub>· 091</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, o modificare pentru deschiderea acestei ferestre aștepta verificarea pe calculator. Rezultatul actual are nevoie de o probă publică separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-092"></a><strong>Opriri în CoreAnimation</strong> <sub>· 092</sub><br/><strong>🟡 În verificare</strong><br/><br/>Am observat opriri cu protecția anterioară a compilatorului Metal. Revizia r3 este pregătită. Efectul ei pe acest calculator rămâne de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-050">050</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-093"></a><strong>Harta mare din Vremea</strong> <sub>· 093</sub><br/><strong>🟢 Observat în R4b</strong><br/><br/>Proprietarul a confirmat că harta mare a revenit. Actualizarea hărții mici și efectele meteo au probe separate.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-mp-3">MP-3</a></sub></td>
<td width="50%" valign="top"><a name="core-094"></a><strong>Mesaje ilizibile din cache</strong> <sub>· 094</sub><br/><strong>🟡 În verificare</strong><br/><br/>Mesajele din cache-ul de biblioteci erau ilizibile. Am înregistrat corecția R3, iar rezultatul rămâne de confirmat.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/STATUS.ro.md">Stadiu</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-095"></a><strong>Compilarea cu uneltele Apple pentru Intel</strong> <sub>· 095</sub><br/><strong>🟢 Compilare limitată la lmdb</strong><br/><br/>Uneltele native pentru Intel au compilat lmdb. Actualizarea integrală rămâne de verificat separat.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-087">087</a> · <a href="#user-content-core-090">090</a></sub></td>
<td width="50%" valign="top"><a name="core-096"></a><strong>Repetarea unor calcule grafice nereușite</strong> <sub>· 096</sub><br/><strong>🟢 Izolare observată în R6</strong><br/><br/>În R6 sistemul a izolat capturile grafice care eșuau repetat. Efectul asupra timpului de lansare rămâne de măsurat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/Encoder-y.m">Detalii</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-097"></a><strong>Căutarea fișierelor cu Spotlight</strong> <sub>· 097</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>În testul R8, serviciul de indexare a rămas activ. În intervalul urmărit nu am înregistrat nicio excepție de tipul investigat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-083">083</a></sub></td>
<td width="50%" valign="top"><a name="core-098"></a><strong>Repornirea cu un disc Windows conectat</strong> <sub>· 098</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Calculatorul a repornit normal în proba cu versiunea r5 a serviciului pentru discuri NTFS.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/gg-ntfsd.c">Detalii</a> · <a href="#user-content-core-089">089</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-099"></a><strong>Montări suprapuse</strong> <sub>· 099</sub><br/><strong>🟡 În verificare</strong><br/><br/>În R6 am observat montări suprapuse. Cauza lor rămâne necunoscută.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-089">089</a></sub></td>
<td width="50%" valign="top"><a name="core-100"></a><strong>Cât durează prima deschidere a unei aplicații</strong> <sub>· 100</sub><br/><strong>🟡 În verificare</strong><br/><br/>La prima pornire a unei aplicații, pregătirea shaderelor poate întârzia afișarea. Am documentat instrumentul de măsurare. Îmbunătățirea vitezei rămâne neconfirmată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/gg_arh.m">Detalii</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="#user-content-core-096">096</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-101"></a><strong>Oprire în JavaScriptCore</strong> <sub>· 101</sub><br/><strong>🟡 În verificare</strong><br/><br/>A fost raportată o eroare de verificare internă în versiunea nativă JavaScriptCore. Cauza rămâne necunoscută.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-039">039</a> · <a href="#user-content-core-084">084</a></sub></td>
<td width="50%" valign="top"><a name="core-102"></a><strong>Instrucțiunile AVX și FMA</strong> <sub>· 102</sub><br/><strong>⚪ Limită hardware</strong><br/><br/>Procesorul Q9300 nu oferă aceste instrucțiuni. Am închis investigația ca limită a procesorului.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-001">001</a> · <a href="#user-content-installer-010">010</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-103"></a><strong>Deblocarea cu Apple Watch</strong> <sub>· 103</sub><br/><strong>🟡 În verificare</strong><br/><br/>Reparația propusă așteaptă verificarea după pornirea cu R9. Deblocarea a funcționat pe P8Z77-V și pe Mac Pro. Pe P5Q rămâne de confirmat.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">Registrul R434</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-mp-8">MP-8</a></sub></td>
<td width="50%" valign="top"><a name="core-104"></a><strong>Recuperarea pornirii calculatorului</strong> <sub>· 104</sub><br/><strong>🟢 Pornire confirmată pe R8</strong><br/><br/>Pornirea a revenit după restaurarea R8 și a vechii configurații USB. Cauza exactă rămâne necunoscută. R9 așteaptă verificarea după pornire.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
</table>

</details>

**Ce mai avem de rezolvat pe Core 2**

<table>
<tr>
<td width="50%" valign="top"><strong>Pornirea cu versiunea nouă</strong><br/>Verificăm ce versiune rulează după repornire și dacă funcțiile deja confirmate pe R8 s-au păstrat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Vezi rezultatele</a> · <a href="#user-content-core-104">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Primirea fișierelor prin AirDrop</strong><br/>Verificăm separat dacă dispozitivul apare o singură dată în listă și dacă primește un fișier întreg.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Vezi rezultatele</a> · <a href="#user-content-core-068">Fișa problemei</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Accesorii USB mai vechi</strong><br/>Unele accesorii folosesc USB 1.1. Mai avem de rezolvat funcționarea lor pe această placă de bază.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Vezi rezultatele</a> · <a href="#user-content-core-067">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Pornirea Xcode fără pași în plus</strong><br/>Vrem să verificăm dacă Xcode poate folosi direct propriile unelte și pe acest calculator.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Vezi rezultatele</a> · <a href="#user-content-core-090">Fișa problemei</a></sub></td>
</tr>
</table>

Mai urmărim [Găsire](#user-content-core-060), [Bluetooth](#user-content-core-081), [efectele din Vremea](#user-content-core-088) și [deblocarea cu Apple Watch](#user-content-core-103). Reparațiile propuse în R9 așteaptă verificarea pe această configurație.

</details>

<details>
<summary>ASUS P8Z77-V · Instalare și upgrade de pe USB · 6 reparații pe 27.3 și 4 pe 27.3.1</summary>

<a name="history-p8z77"></a>

**26 decembrie · 27.3 (26C62)** · Am pornit instalatorul de pe stick, am ales un SSD extern separat de 256 GB și am ajuns la desktop prin OpenCore și Asistentul de configurare. Am restabilit USB 2 și am verificat reconectarea la Wi-Fi.

**27–28 decembrie** · Am stabilizat imaginea pe RX 580, am verificat aplicațiile și am deblocat calculatorul cu Apple Watch după trezire. Pe un alt Mac Intel am recompilat două executabile și patru biblioteci. Toate șase corespund fișierelor instalate.

**31 decembrie – 1 ianuarie · 27.3.1 (26C91)** · [Upgrade-ul de pe USB](#user-content-installer-025) a păstrat volumul Data. Am conectat temporar SSD-ul la Mac Pro pentru [reparația afișării](#user-content-installer-026). Am verificat desktopul pe ASUS, cu aceeași RX 580. În [istoricul Xcode](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-17) se văd o rulare din 27 decembrie și compilarea reușită din 1 ianuarie.

**1 ianuarie · Verificarea finală** · La 18:17 proprietarul a confirmat meniul grafic OpenCore și Firefox. La 19:07, după actualizarea HAO și repornire, a confirmat și [folosirea simultană a aplicațiilor](#user-content-installer-030). Fișierul care lipsea din tema OpenCore a fost restaurat separat.

[Rezumat](#user-content-pc-asus) · [Fișa USB 021](#user-content-installer-021) · [Hardware și rezultate](golden-gate/ivy-bridge-rx580/README.ro.md) · [Registru](golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json) · [Compilare și limite](golden-gate/ivy-bridge-rx580/BUILD.ro.md) · [Galerie](golden-gate/ivy-bridge-rx580/GALLERY.ro.md) · [Raportul 27.3.1](golden-gate/ivy-bridge-rx580/UPGRADE.ro.md)

**27.3 · Cele șase reparații inițiale**

<table>
<tr>
<td width="50%" valign="top"><a name="pc-1"></a><strong>Extensiile de kernel și OpenCore</strong> <sub>· PC-1</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am adaptat profilurile Sandbox și am verificat încărcarea paginilor în Safari. Regulile necunoscute rămân neaplicate. Lansarea separată a unui program exclusiv ARM rămâne netestată.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-1">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-6">MP-6</a> · <a href="#user-content-installer-029">029</a></sub></td>
<td width="50%" valign="top"><a name="pc-2"></a><strong>USB 2 pe cele două controlere</strong> <sub>· PC-2</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am ținut listele de transfer sub 4 GB. Ambele controlere USB 2 au funcționat. Pe Mac Pro, pentru USB 1.1 a fost nevoie și de o a doua reparație.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-2">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-mp-5">MP-5</a> · <a href="#user-content-core-033">033</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-3"></a><strong>Metal și Vremea pe RX 580</strong> <sub>· PC-3</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>După corecțiile grafice și refacerea cache-ului, imaginea a rămas stabilă la 144 Hz. Au revenit pictogramele și harta vântului din Vremea.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-3">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-mp-2">MP-2</a> · <a href="#user-content-mp-3">MP-3</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
<td width="50%" valign="top"><a name="pc-4"></a><strong>Cryptex și montarea discurilor</strong> <sub>· PC-4</sub><br/><strong>🔴 Adaptor retras</strong><br/><br/>Pe 27.3, refacerea cache-ului împreună cu PC-3 a oprit căderile grafice. Adaptorul vechi folosea o identitate fixă. Nu îl folosiți. Pe 27.3.1 am instalat înlocuitorul. Montarea la rece mai trebuie verificată.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-4">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-7">MP-7</a> · <a href="#user-content-installer-011">011</a> · <a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">27.3.1</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-5"></a><strong>Mesaje, FaceTime și Xcode</strong> <sub>· PC-5</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>HAO identifică funcțiile sistemului după rol. Mesaje și FaceTime au rămas conectate. Au funcționat Xcode, instrumentele Swift și MacPorts. Nu am testat apelurile video.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-5">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-mp-9">MP-9</a> · <a href="#user-content-pc-10">PC-10</a></sub></td>
<td width="50%" valign="top"><a name="pc-6"></a><strong>Deblocarea după trezire</strong> <sub>· PC-6</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am adaptat cererea de deblocare cu Apple Watch după diagnosticul lui KGP. Am verificat împreună repausul, trezirea și deblocarea. Rezultatul pe P5Q rămâne deschis.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-6">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
</table>

**27.3.1 · Cele patru reparații după upgrade**

<table>
<tr>
<td width="50%" valign="top"><a name="pc-7"></a><strong>Ecranul negru după upgrade</strong> <sub>· PC-7</sub><br/><strong>🟢 Imagine restabilită</strong><br/><br/>Cinci componente din Cryptex folosesc acum direct nucleul pentru a verifica accesul la fișiere. Compilatorul Metal a putut lucra din nou, iar desktopul a revenit pe RX 580.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-7">Explicație și surse</a> · <a href="#user-content-pc-3">PC-3</a> · <a href="#user-content-installer-026">026</a> · <a href="#user-content-mbp-45">MacBook Pro · 45</a></sub></td>
<td width="50%" valign="top"><a name="pc-8"></a><strong>Firefox</strong> <sub>· PC-8</sub><br/><strong>🟢 Paginile se încarcă</strong><br/><br/>Firefox se deschidea fără să încarce nici măcar setările. Proprietarul a confirmat remediul la două verificări. <strong>Argumentul de pornire dezactivează protecția porturilor de control ale proceselor în întregul sistem.</strong><br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-8">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EFI/README.md">Exemplu EFI</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-9"></a><strong>Cache-uri de traducere</strong> <sub>· PC-9</sub><br/><strong>🟢 967 refăcute fără erori</strong><br/><br/>HAO păstrează cache-urile într-un folder pe care îl pot citi și aplicațiile afectate din sandbox. În primele 15 minute jurnalul nu a arătat citiri refuzate. Viteza de pornire nu a fost măsurată.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-9">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-mbp-60">MacBook Pro · 60</a></sub></td>
<td width="50%" valign="top"><a name="pc-10"></a><strong>Serviciul de ferestre din Xcode</strong> <sub>· PC-10</sub><br/><strong>🟢 Proiect recompilat</strong><br/><br/>Compilarea funcționa deja. HAO indică acum folderul corect la pornirea serviciului ExternalViewService. După repornire nu s-a înregistrat o nouă cădere a serviciului.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-10">Explicație și surse</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="#user-content-pc-5">PC-5</a></sub></td>
</tr>
</table>

**Ce putem reproduce** · Pe un alt Mac Intel am recompilat [două executabile și patru biblioteci pentru 27.3](golden-gate/ivy-bridge-rx580/VERIFICATION.json) și [șase biblioteci pentru 27.3.1](golden-gate/ivy-bridge-rx580/VERIFICATION-27.3.1.json). Fiecare fișier a avut aceeași amprentă SHA-256 ca pe ASUS pentru versiunea respectivă. Adaptorul vechi PC-4 rămâne retras. [Sursele publice](golden-gate/ivy-bridge-rx580/BUILD.ro.md#27-3-1) acoperă reparațiile. Instalatorul și procesul complet de construire a imaginii Cryptex rămân private.

<a name="asus-limits"></a>

**Limite pe 27.3.1** · La o încercare cu Universal Control, WindowServer s-a oprit și sesiunea a repornit. Agentul Găsire era oprit la verificare. Cauza pe acest PC rămâne necunoscută. [Vezi limitele și funcțiile neverificate](golden-gate/ivy-bridge-rx580/README.ro.md). Instalarea și upgrade-ul fără intervenții, precum și revenirea completă după upgrade, rămân de verificat.

</details>

<details>
<summary>Ghiduri, surse și imagini pentru cele patru calculatoare</summary>

<a name="guides"></a>

Începe cu [ghidul de compilare](golden-gate/BUILD-GUIDE.ro.md), apoi alege calculatorul. Fiecare ghid arată ce poți construi din sursele publice și ce mai lipsește pentru a repeta instalarea completă. Proiectul nu distribuie o imagine macOS gata de instalat.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S26</strong><br/><a href="golden-gate/build-e/s26-source/README.ro.md">Rezultatul investigației</a><br/><a href="golden-gate/build-e/s26-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/build-e/s26-source/PATCHES.ro.md">Sursele celor 69 de patch-uri</a> · <a href="golden-gate/build-e/s26-source/EVIDENCE.json">Dovezi</a><br/><br/><a href="golden-gate/build-e/s26-source/HISTORY.ro.md">Istoricul complet și limitele testului</a> · <a href="golden-gate/GALLERY.ro.md">Galerie</a></td>
<td width="50%" valign="top"><strong>Mac Pro 5,1 · 27.3</strong><br/><a href="golden-gate/mac-pro-5-1-w5100/README.ro.md">Hardware și rezultate</a><br/><a href="golden-gate/mac-pro-5-1-w5100/BUILD.ro.md">Compilare și verificare</a><br/><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md">Reparații</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json">Registru</a><br/><br/><a href="golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md">Instalare asistată</a> · <a href="golden-gate/images/macpro51/README.ro.md">Galerie</a><br/><a href="golden-gate/mac-pro-5-1-w5100/EFI/README.md">Exemplu EFI</a> · <a href="golden-gate/mac-pro-5-1-w5100/RIGHTS.md">Drepturi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>ASUS P5Q · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Surse</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.ro.md">Etapele anterioare</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Sursele etapei R10</a> · <a href="golden-gate/core2/evidence/README.ro.md">Prima captură</a></td>
<td width="50%" valign="top"><strong>ASUS P8Z77-V · 27.3 → 27.3.1</strong><br/><a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">Upgrade și reparația pentru afișare</a><br/><a href="golden-gate/ivy-bridge-rx580/README.ro.md">Hardware și rezultate</a><br/><a href="golden-gate/ivy-bridge-rx580/BUILD.ro.md">Compilare și verificare</a><br/><a href="golden-gate/ivy-bridge-rx580/REPAIRS.ro.md">Reparații</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json">Registru</a><br/><br/><a href="golden-gate/ivy-bridge-rx580/VERIFICATION.json">Recompilare 27.3</a> · <a href="golden-gate/ivy-bridge-rx580/VERIFICATION-27.3.1.json">Recompilare 27.3.1</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md">Galerie</a><br/><a href="golden-gate/ivy-bridge-rx580/EFI/README.md">Exemplu EFI</a> · <a href="golden-gate/ivy-bridge-rx580/RIGHTS.md">Drepturi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Instalare, actualizare, upgrade și reparare</strong><br/><a href="golden-gate/ivy-bridge-rx580/UPGRADE.ro.md">USB · 27.3 → 27.3.1</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12">Fotografii</a><br/><a href="golden-gate/installer/CHRONOLOGY.ro.md">Cronologie</a> · <a href="#user-content-history-usb">Fișe 001–030</a><br/><a href="golden-gate/ivy-bridge-rx580/README.ro.md">ASUS P8Z77-V</a> · <a href="golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md">Mac Pro 5,1</a><br/><br/><a href="golden-gate/installer/e3-source/BUILD.ro.md">Ghid de compilare E3</a><br/><a href="golden-gate/installer/e3-source/STATUS.ro.md">Testul virtual E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/hardware-profiles/index/README.ro.md">Catalog hardware</a><br/><br/><a href="golden-gate/installer/e2-source/STATUS.ro.md">Testul virtual E2</a> · <a href="golden-gate/installer/r4.1-source/BUILD.ro.md">Surse R4.1</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.ro.md">Testul anterior</a><br/><a href="golden-gate/installer/README.ro.md">Cum funcționează instalatorul</a></td>
<td width="50%" valign="top"><strong>Ce mai lipsește</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.ro.md">Versiunile testate</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Surse și verificări restante</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.ro.md">Strategia proiectului</a><br/><a href="golden-gate/TECHNICAL-INDEX.ro.md">Index tehnic</a> · <a href="golden-gate/hardware-profiles/CATALOG.json">Profiluri</a></td>
</tr>
</table>

<a name="galleries"></a>

**Galerii și istoric**

[MacBook Pro · 11 capturi din noiembrie](golden-gate/GALLERY.ro.md) · [Mac Pro · 5 capturi](golden-gate/images/macpro51/README.ro.md) · [ASUS P5Q · primul desktop](golden-gate/core2/evidence/README.ro.md) · [ASUS P8Z77-V · 10 fotografii și 9 capturi](golden-gate/ivy-bridge-rx580/GALLERY.ro.md) · [Direct la upgrade](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-12) · [Desktop 27.3.1](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-16)

[Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Cronologia instalatorului](golden-gate/installer/CHRONOLOGY.ro.md) · [Înapoi la fișe](#user-content-history)

**Surse și instrumente**

Mai folosim [macFUSE](https://github.com/macfuse/macfuse), [NTFS-3G](https://github.com/tuxera/ntfs-3g), [MacPorts](https://github.com/macports) și [Swift Build](https://github.com/swiftlang/swift-build).

[Acidanthera](https://github.com/acidanthera) · OpenCore, Lilu, MacKernelSDK. [SimpleBCM](https://github.com/laobamac/SimpleBCM) și [SimpleHDA](https://github.com/laobamac/SimpleHDA) sunt proiectele lui laobamac.

[Istoric detaliat](golden-gate/HISTORICAL-OVERVIEW.ro.md) · [Pagina integrală înainte de reorganizare](https://github.com/StefanAlMare/GoldenGate-HAO/blob/933d8a75c95e966c86b59540c4c37a5fcdec5d77/README.ro.md) · [Pagina integrală cu galeria ASUS](https://github.com/StefanAlMare/GoldenGate-HAO/blob/593ae3d189a7d2b49e9f928e38308e5063d157de/README.ro.md)

</details>

</details>

<a name="usage"></a>

## Drepturi de utilizare

**Uz personal gratuit.** Poți studia, compila, instala, folosi și adapta codul pe calculatoarele tale personale, fără să ceri aprobare.

**Uz comercial sau monetizare numai cu acordul scris prealabil al lui [StefanAlMare](https://github.com/StefanAlMare).** Regula se aplică inclusiv instalărilor și serviciilor contra cost, revânzării și integrării în aplicații care aduc venituri din reclame, abonamente sau alte plăți.

Aceste condiții acoperă codul propriu nou și modificările originale ale lui StefanAlMare publicate sub [licența Golden Gate 1.0](LICENSE-GOLDEN-GATE.ro.md). HAO și codul publicat deja sub [MIT](LICENSE) permit și utilizarea comercială în condițiile respective. Licențele terților rămân în vigoare.

[Cum ceri acordul](golden-gate/USE-AND-SHARING.ro.md#permission) · [Distribuire și grafică](golden-gate/USE-AND-SHARING.ro.md) · [Ce licență se aplică](golden-gate/LEGAL.ro.md) · [Notificări](NOTICE.md)

<a name="contributors"></a>

## Contribuitori

| Contribuitor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Autorul HAO, baza proiectului Golden Gate | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Creatorul Golden Gate, proprietar, strategie și validare hardware fizică | [Site oficial](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | Coordonare AI, arhitectură, cercetare tehnică, audit și documentare | [Site oficial](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | Inginer AI de implementare, diagnostic, cod și calificare | [Site oficial](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Implementare, verificări și publicare pe GitHub | [Site oficial](https://openai.com) |

### Cercetare și contribuții tehnice

Mulțumim autorilor de mai jos pentru cercetări, diagnostice și instrumente. [Registrul contribuțiilor](golden-gate/governance/EXTERNAL-RESEARCH.ro.md) arată ce am folosit și ce am consultat pentru comparație.

| Contribuitor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | Cercetare X299 și Radeon. A identificat cauza problemei de [deblocare cu Apple Watch](golden-gate/ivy-bridge-rx580/REPAIRS.ro.md#pc-6). | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Hackintosh, ABI Swift și [diagnosticul independent pentru R3](golden-gate/build-e/r3-source/export/LICENSES/ATTRIBUTION.md). | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Cercetare Intel Iris Xe și Dell Vostro | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Cercetare grafică și Liquid Glass | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Cercetare compatibilitate Xcode Intel | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Cercetare Intel Iris Xe și Hackintosh | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Cercetare Golden Gate Intel nativ și Recovery | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Cercetare Wi-Fi Broadcom și audio nativ | [Drepturi și surse](golden-gate/ivy-bridge-rx580/RIGHTS.md) |

### Proiecte de bază

**[Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher)** · **[OpenCore](https://github.com/acidanthera/OpenCorePkg)**

Găsești versiunile și drepturile în [inventarul tehnic](golden-gate/ivy-bridge-rx580/DEPENDENCIES.json), [catalogul hardware](golden-gate/hardware-profiles/index/external.json) și [notificările de licență](NOTICE.md). Menționarea unui proiect nu implică susținerea oficială a Golden Gate de către autorii lui.

<sub>This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.</sub>

[Condițiile OpenAI Europa](https://openai.com/policies/eu-terms-of-use/) și [condițiile Anthropic](https://www.anthropic.com/legal/consumer-terms) se aplică serviciilor de asistență AI. Licențele software rămân distincte.

---
<div align="center">
<strong>Golden Gate — construit pe HAO, pentru a evolua.</strong><br/>
<sub>Cercetare independentă experimentală. Fără afiliere Apple. Nu distribuim software Apple proprietar, imagini macOS, configurații EFI personale sau implementarea SimpleBCM.</sub>
</div>
