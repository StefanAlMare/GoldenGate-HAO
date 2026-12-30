<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="1200" alt="Golden Gate — HAO" />

**macOS 27 pe calculatoare Intel** · Proiect independent bazat pe [HAO, creat de lythka](https://github.com/lythka/hao) · **[English](README.md)**

[Instalator USB](#installer) · [MacBook Pro 15″](#mbp) · [Mac Pro 5,1](#mp51) · [ASUS P5Q](#core) · [ASUS P8Z77-V](#pc-asus) · [Contribuitori](#contributors) · [Drepturi de utilizare](#usage)

</div>

**Golden Gate aduce versiuni noi de macOS pe calculatoare Intel care nu mai au suport oficial.** Testăm pe calculatoare reale ce poți face zi de zi, de la un apel video până la copierea unui fișier pe un disc Windows.

<a name="installer"></a>

## 01 · Instalator USB

🟢 **De pe stick la desktop.** Pe 26 decembrie 2026, [ASUS P8Z77-V](#pc-asus) a devenit primul calculator pe care am instalat macOS Golden Gate 27.3 (26C62) cu instalatorul nostru USB. Am ales un SSD extern de 256 GB și am ajuns la desktop cu intervenții manuale.

🟢 **Al doilea calculator instalat de pe USB.** Pe 29 decembrie 2026 am instalat Golden Gate 27.3 pe SSD-ul intern al unui [Mac Pro 5,1](#mp51) cu două procesoare Xeon fără AVX. După [ASUS P8Z77-V](#pc-asus), acesta este primul Mac original instalat cu stickul nostru. Ambele instalări au necesitat intervenții manuale.

🟡 **Instalare și upgrade de pe același stick.** Construim un singur instrument care alege reparațiile după componentele calculatorului. Includem în catalog și configurații raportate de comunitate, fără a garanta compatibilitatea. Într-o mașină virtuală am testat reinstalarea peste aceeași versiune și revenirea după întrerupere.

🟡 **Upgrade de pe USB.** Suntem aproape de prima probă de upgrade de la 27.3 la 27.3.1 cu păstrarea datelor. Estimăm că o vom face la sfârșitul lui decembrie 2026 sau în primele zile din ianuarie 2027. Vom publica o versiune alfa când va fi pregătită.

> **Nu folosiți instalatorul pe un disc real.** Versiunea testată este privată. Instalarea fără intervenții, alegerea discului de pornire și recuperarea sistemului rămân de verificat.

[Fotografiile instalării](golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-01) · [Ce am testat](golden-gate/installer/README.ro.md) · [Istoricul instalatorului](golden-gate/installer/CHRONOLOGY.ro.md)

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

<a name="mbp-next"></a>AMFI a rămas dezactivat în teste. Instalarea de pe USB și upgrade-ul pe acest Mac rămân de verificat.

[11 capturi din noiembrie](golden-gate/GALLERY.ro.md) · [Dovezile S26](golden-gate/build-e/s26-source/EVIDENCE.json) · [Hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Rezultate S26](golden-gate/build-e/s26-source/README.ro.md) · [Istoric](golden-gate/build-e/s26-source/HISTORY.ro.md) · [Intervenții](golden-gate/build-e/s26-source/PATCHES.ro.md) · [Compilare](golden-gate/build-e/s26-source/BUILD.ro.md)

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
**macOS 27.3 (26C62)** · OpenCore · HAO · OCLP

🟢 **Confirmat în utilizarea zilnică.** Proprietarul apreciază că acest Mac funcționează la fel de bine ca în Tahoe. Am confirmat grafica Metal fără pâlpâire, Vremea, USB, Wi-Fi, Bluetooth, Mesaje, FaceTime audio, AirDrop și deblocarea cu Apple Watch.

După repornire, am rulat `swift test` pe sistemul instalat. Ambele teste au trecut, unul cu XCTest și unul cu Swift Testing. Find My se mai oprește. Camera, microfonul și upgrade-ul nu au fost testate.

[5 capturi de ecran](golden-gate/images/macpro51/README.ro.md) · [Hardware și rezultate](golden-gate/mac-pro-5-1-w5100/README.ro.md) · [Instalare de pe USB](golden-gate/mac-pro-5-1-w5100/INSTALL.ro.md) · [9 reparații](golden-gate/mac-pro-5-1-w5100/REPAIRS.ro.md) · [Dovezi](golden-gate/mac-pro-5-1-w5100/EVIDENCE.json) · [Registru](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Ghid de compilare](golden-gate/mac-pro-5-1-w5100/BUILD.ro.md)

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

<a name="core-next"></a>Am reinstalat R9. Mai avem de verificat pornirea cu această versiune, primirea prin AirDrop și accesoriile USB 1.1.

[Dovezile R11](golden-gate/core2/r11-source/EVIDENCE.json) · [Hardware](golden-gate/core2/PROFILE.json) · [Partiția Golden Gate](golden-gate/core2/INSTALLATION-LAYOUT.ro.md) · [Teste și limite](golden-gate/core2/r11-source/STATUS.ro.md) · [Istoric](golden-gate/core2/CHRONOLOGY.ro.md) · [Compilare](golden-gate/core2/r11-source/BUILD.ro.md)

<a name="pc-asus"></a>

<h4><a href="golden-gate/ivy-bridge-rx580/README.ro.md"><img src="golden-gate/images/project/system-p8z77-v.svg" width="1000" alt="ASUS P8Z77-V · Ivy Bridge" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-05"><img src="golden-gate/images/p8z77-v/05-Setup-Assistant.jpg" width="100%" alt="Configurarea macOS" /></a><br/><sub>Configurarea macOS</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-08"><img src="golden-gate/images/p8z77-v/ASUS-02-Wi-Fi.webp" width="100%" alt="Vremea și Wi-Fi" /></a><br/><sub>Vremea și Wi-Fi</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.ro.md#asus-11"><img src="golden-gate/images/p8z77-v/ASUS-05-Hardware.webp" width="100%" alt="Radeon RX 580 · 144 Hz" /></a><br/><sub>Radeon RX 580 · 144 Hz</sub></td>
</tr>
</table>

**Intel Z77** · Core i7-3770K · 16 GB DDR3 · Radeon RX 580 8 GB · SSD USB extern de 256 GB<br/>
**macOS 27.3 (26C62)** · HAO 63b057bd · OCLP 3.0.0 · [PSP 2.0.12 cerut de OCLP](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **Desktop funcțional după șase reparații.** Am obținut o imagine stabilă la 144 Hz cu accelerare Metal. Funcționează USB 2, Wi-Fi, Bluetooth, Safari, Chrome și Xcode. Messages și FaceTime rămân conectate. După trezire, Apple Watch deblochează calculatorul.

Calculatorul nu are cameră. Apelurile video și upgrade-ul rămân netestate. Adaptorul de montare instalat trebuie înlocuit.

[6 fotografii și 5 capturi](golden-gate/ivy-bridge-rx580/GALLERY.ro.md) · [Hardware și rezultate](golden-gate/ivy-bridge-rx580/README.ro.md) · [Reparații](golden-gate/ivy-bridge-rx580/REPAIRS.ro.md) · [Dovezi](golden-gate/ivy-bridge-rx580/EVIDENCE.json) · [Compilare](golden-gate/ivy-bridge-rx580/BUILD.ro.md)

---

<a name="construieste"></a>

**Documentație** · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Ghid de compilare](golden-gate/BUILD-GUIDE.ro.md) · [Galerie Mac](golden-gate/GALLERY.ro.md) · [Istoric](golden-gate/PROJECT-JOURNEY.ro.md)

<sub>OCLP = OpenCore Legacy Patcher · PSP = PatcherSupportPkg. Versiunile indică sursele de referință pentru fiecare calculator.</sub>

<details>
<summary>Istoricul testelor și fișele numerotate</summary>

🟢 Confirmat în test · 🟡 În verificare · 🔴 Nerezolvat · 🔵 Cod sau test separat · ⚪ Istoric sau amânat

Adaptăm HAO pentru fiecare calculator și lucrăm la o metodă comună de instalare, actualizare și reparare. Pentru instalator cerem versiunile originale OCLP și PSP. Documentăm separat modificările aduse unor componente macOS pe sistemul de test.

[Instalator USB](#installer) · [Dezvoltare pe Mac și Hackintosh](#development) · [Ghiduri și surse](#construieste)

**28 decembrie 2026** · [Golden Gate 27.3 (26C62) pe ASUS P8Z77-V](#pc-asus). Pe MacBook Pro rămâne 27.2.1 (26B131).

MacBook Pro folosește discul intern. Core 2 împarte discul cu Tahoe. ASUS P8Z77-V pornește de pe SSD-ul extern.

[Ghiduri și surse](#construieste) · [Următorul test pe MacBook Pro](#mbp-next) · [Ce mai lipsește pe Core 2](#core-next)

<details>
<summary>Instalator USB · Etapele anterioare</summary>

**Da, pe un singur PC de test.** Am ajuns de pe USB la desktop după intervenții manuale. Instalatorul folosit este privat.

**Nu folosiți instalatorul pe un disc real.** Mai avem de verificat instalarea fără intervenții, alegerea discului de pornire și recuperarea sistemului.

[Cronologia instalatorului](golden-gate/installer/CHRONOLOGY.ro.md) · [Ce am testat în E3](golden-gate/installer/e3-source/STATUS.ro.md) · [Compilare și verificare](golden-gate/installer/e3-source/BUILD.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/index/README.ro.md)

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

**Prima pornire, recuperarea și siguranța discurilor**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>Prima pornire și configurarea</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Am pornit sistemul instalat cu o copie separată de OpenCore. Configurarea s-a blocat la Liquid Glass. După o repornire manuală am putut intra pe desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recuperarea sistemului</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Am pornit în Recovery de pe discul virtual și am revenit la autentificare. Opțiunea de reinstalare oferă macOS Tahoe. Pentru Golden Gate încă depindem de stick.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protejarea celorlalte discuri</strong> <sub>· 007 · E3</sub><br/><strong>🟡 În verificare</strong><br/><br/>O unealtă a demontat în trecut volume din afara testului. Cele două simulări care au eșuat în E2 trec acum în E3. Protecția discurilor reale rămâne de verificat.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Testul de siguranță</a> · <a href="golden-gate/installer/e3-source/STATUS.ro.md">Rezultate E3</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Verificarea planului</strong> <sub>· 008 · E3</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>În E3, instalatorul cere un plan acceptat înainte de scriere. Verificăm dacă toate schimbările pe care le poate face apar în mesajul de confirmare.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">Surse E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>

**Ce trebuie verificat pe fiecare calculator**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>MacBook Pro de 15″</strong> <sub>· 009</sub><br/><strong>🟡 În verificare</strong><br/><br/>În simulare, planul include grafica Intel și NVIDIA. Mai avem de verificat ce detectează Recovery pe Mac-ul real și cum alege instalatorul componentele pentru ambele plăci.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md">Profil hardware</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Hackintosh cu Core 2</strong> <sub>· 010</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>În simulare, instalatorul a recunoscut placa de bază ASUS P5Q și a respins planul. Procesorul nu acceptă toate instrucțiunile cerute de versiunea standard HAO. Varianta Core 2 cere o probă separată.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.ro.md">Teste pe surse</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Fișierele de pornire</strong> <sub>· 011 · E3</sub><br/><strong>🟡 În verificare</strong><br/><br/>Pentru macOS 27.3 mai avem de construit pe calculatorul țintă cache-ul comun al bibliotecilor și de adaptat două corecții pentru interfața grafică.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.ro.md">Ce rămâne de verificat</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>USB fizic</strong> <sub>· 012</sub><br/><strong>🟢 Confirmat pe ASUS.</strong><br/><br/>Am instalat pe un SSD extern. Instalarea fără intervenții și upgrade-ul rămân netestate.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/README.ro.md">ASUS P8Z77-V</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>

**Instalarea lângă alt sistem și actualizările**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-013"></a><strong>Partiție dedicată</strong> <sub>· 013</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Pe Core 2 am instalat deja Golden Gate lângă Tahoe prin altă metodă. Vom testa dacă instalatorul USB poate folosi doar partiția aleasă, cu propriul container APFS.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Proba Core 2</a> · <a href="golden-gate/installer/README.ro.md">Instalatorul</a></sub></td>
<td width="50%" valign="top"><a name="installer-014"></a><strong>Container APFS comun</strong> <sub>· 014</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Vom testa instalarea într-un grup nou de volume, lângă sistemul existent. Vom verifica dacă acesta pornește în continuare și dacă datele lui rămân intacte.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="golden-gate/governance/ARCHITECTURE.ro.md">Arhitectură</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-015"></a><strong>Actualizare Golden Gate</strong> <sub>· 015</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Versiunea macOS rămâne aceeași. Vom verifica dacă aplicațiile, conturile, documentele și setările se păstrează la actualizare și la revenirea la versiunea anterioară.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="golden-gate/governance/ROADMAP.ro.md">Plan de testare</a></sub></td>
<td width="50%" valign="top"><a name="installer-016"></a><strong>Upgrade la o versiune nouă de macOS</strong> <sub>· 016</sub><br/><strong>⚪ Istoric sau amânat</strong><br/><br/>Vom testa trecerea la noua versiune pe același disc, mai întâi cu o copie separată a datelor. Funcția Actualizare software din macOS va avea propria probă.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Instalatorul</a> · <a href="golden-gate/governance/ROADMAP.ro.md">Plan de testare</a></sub></td>
</tr>
</table>

**macOS 27.3 în mașina virtuală și catalogul hardware**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-017"></a><strong>Instalarea din Recovery</strong> <sub>· 017 · E3</sub><br/><strong>🟡 În verificare</strong><br/><br/>Am ales Golden Gate în Recovery. Pentru a termina instalarea, am adăugat manual biblioteca libffi, care lipsea din mediul de instalare.<br/><br/><sub><a href="golden-gate/installer/e3-source/docs/E7-915-LISTA.md">Proba din Recovery</a> · <a href="golden-gate/installer/e3-source/BUILD.ro.md">Compilare și verificare</a></sub></td>
<td width="50%" valign="top"><a name="installer-018"></a><strong>Ultimul ecran de configurare</strong> <sub>· 018 · E3</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Asistentul Apple a creat contul, apoi s-a blocat la ultimul ecran. Am ajuns la desktop după reparații de test și o repornire manuală.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.ro.md">Rezultate E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-019"></a><strong>Alegerea discului de pornire</strong> <sub>· 019 · E3</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Instalatorul poate schimba discul de pornire chiar dacă mesajul de confirmare spune că alegerea rămâne neschimbată. Am observat această diferență în cod.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">Surse E3</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-020"></a><strong>Identificarea calculatorului</strong> <sub>· 020 · E3</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>Catalogul distinge 121 de modele de Mac cu procesor Intel și 16 variante suplimentare. Nu activează automat nicio modificare. Fiecare configurație cere teste proprii.<br/><br/><sub><a href="golden-gate/hardware-profiles/index/README.ro.md">Catalog hardware</a> · <a href="golden-gate/hardware-profiles/index/index.json">Date și verificări</a></sub></td>
</tr>
</table>

</details>

<details>
<summary>MacBook Pro · Cele 69 de intervenții</summary>

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

Am încheiat investigația S26 cu 69 de patch-uri active pe sistemul de pe discul SATA intern.

**Pasul următor** · După finalizarea instalatorului, vom testa actualizarea la următoarea versiune de macOS.

[Istoric complet](golden-gate/build-e/s26-source/HISTORY.ro.md) · [Compilare și verificare](golden-gate/build-e/s26-source/BUILD.ro.md) · [Surse și dovezi](golden-gate/build-e/s26-source/PATCHES.ro.md)

<details>
<summary><strong>01–24 · Pornirea utilitarelor Xcode → Adaptarea funcțiilor Metal</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p01">Pornirea utilitarelor Xcode</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite lansarea uneltelor Xcode prin xcrun pe Intel.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p02">Versiunile bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Oferă aplicațiilor versiunile bibliotecilor încărcate de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p03">Variabilele de mediu DYLD</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Aplică proceselor traduse aceleași reguli DYLD pe care le folosesc uneltele native de compilare.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p04">Meniul Partajează</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corectează ordinea argumentelor pentru ca meniul contextual să afișeze opțiunile de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p05">Clase opționale absente</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Tratează clasele indisponibile pe Intel ca valori nule, inclusiv la descărcările în fundal.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p06">Lansarea programelor ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Trimite cererile de pornire ARM către HAO pentru programe precum Python și instrumentele de diagnostic.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p07">Camera în FaceTime și Photo Booth</a></strong><br/><sub>HAO · intrare Metal</sub><br/><br/>Protejează WindowServer la pornirea camerei, astfel încât imaginea de pe ecran să rămână stabilă.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p08">Arhive Metal pentru alte plăci grafice</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Dock și Safari să refuze o arhivă precompilată pentru altă placă fără să se închidă.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p09">Centru de control</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Adaugă descrierile necesare pentru glisoare și tastele funcționale.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p10">Pornirea aplicației Vremea</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Descrie formatul datelor WeatherKit de care aplicația are nevoie la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p11">Orientarea interfeței</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Corectează direcția glisoarelor și poziția pictogramelor din bara de meniu.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p12">Rezultate asincrone în Swift</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Convertește rezultatele generice folosite de AirDrop și de serviciul de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p13">Erori Swift fără valoare</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Păstrează valoarea nulă între ARM și Intel când AirDrop verifică dacă a apărut o eroare.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p14">Definiții de interfață pentru Dock</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Leagă interfețele Dock și SkyLight de definițiile pregătite pentru această versiune de macOS.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p15">Intrarea apelurilor Metal</a></strong><br/><sub>HAO · intrare Metal</sub><br/><br/>Adaptează cererile grafice ale aplicațiilor traduse pentru driverele Intel HD 4000 și NVIDIA GT 650M.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p16">Fundalul animat din Vremea</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Pregătește texturile și efectele meteo pentru cele două plăci grafice ale MacBook-ului.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p17">Crearea texturilor</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează cererile pentru texturi pe care driverele vechi nu le pot crea în forma solicitată.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p18">Driverele OpenGL și OpenCL</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Împiedică apelarea funcțiilor de curățare ale driverului grafic după ce acesta a fost scos din memorie.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p19">Adâncime și șablon grafic</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Combină două formate de randare pentru ca placa să poată desena harta din Vremea.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p20">Accesul procesorului la texturi</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Folosește placa grafică pentru citire și scriere când procesorul nu poate accesa direct textura.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p21">Căutarea Spotlight</a></strong><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Permite absența unei valori Objective-C din versiunea Intel și evită repornirile repetate ale serviciului.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p22">Sincronizarea memoriei grafice</a></strong><br/><sub>HAO · K1 și intrare Metal</sub><br/><br/>Menține aceleași date în memoria procesorului și în cea a plăcii grafice dedicate.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p23">Accelerarea NVIDIA în aplicațiile traduse</a></strong><br/><sub>HAO · identitate și K1</sub><br/><br/>Permite proceselor care rulează prin HAO să folosească Metal pe GT 650M.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p24">Adaptarea funcțiilor Metal</a></strong><br/><sub>HAO · conversie Metal</sub><br/><br/>Transformă operațiile Metal recente în operații pe care le înțeleg driverele vechi.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · Aplicații Xcode disponibile numai pentru ARM → Texturi comprimate ASTC</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p25">Aplicații Xcode disponibile numai pentru ARM</a></strong><br/><sub>Data · aplicații Xcode</sub><br/><br/>Adaugă o componentă de lansare Intel pentru ca Finder să poată deschide aplicațiile vizate.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p26">Montarea FAT32 și exFAT</a></strong><br/><sub>Data · configurare de montare</sub><br/><br/>Selectează driverul de sistem compatibil pentru stickuri și partiții FAT și exFAT.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p27">Volume NTFS și BOOTCAMP</a></strong><br/><sub>Data · serviciul NTFS și ntfs-3g</sub><br/><br/>Folosește ntfs-3g și păstrează accesul doar pentru citire când Windows a lăsat date în cache.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p28">Metal în programele Intel native</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Expune funcțiile prin care Safari și alte aplicații Intel detectează plăcile grafice.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p29">NVIDIA în procesele native</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Safari și serviciilor de autentificare să folosească GT 650M direct.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p30">Jurnalul importurilor opționale</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Elimină mesajele repetitive despre simboluri care pot lipsi prin proiectare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p31">Șiruri și vectori C++</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Convertește șirurile și vectorii când aplicațiile ARM apelează biblioteci Intel.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p32">Identitatea tipurilor C++</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite excepțiilor și conversiilor dinamice să recunoască același tip în biblioteci diferite.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p33">Structuri Swift la pornire</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corectează inițializarea tipurilor Swift pentru a evita blocarea aplicației.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p34">Previzualizarea modelelor 3D</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Ține componentele OpenUSD în același mediu HAO. Unele fișiere USDZ rămân incompatibile.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p35">Citirea claselor Objective-C</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Folosește masca de adrese stabilită de mediul de execuție pentru datele claselor.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p36">Notificări la încărcarea bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Anunță o singură dată încărcarea fiecărei biblioteci ARM urmărite prin dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p37">Ordinea claselor Objective-C</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Pregătește clasele dintr-un grup de biblioteci în ordinea așteptată de macOS.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p38">Variabile proprii fiecărui fir</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Inițializează pentru fiecare fir de execuție datele locale ale bibliotecilor ARM.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p39">Încărcarea dinamică a bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Așază bibliotecile cerute de codul ARM în poziția așteptată de dyld.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p40">Căutarea simbolurilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Extinde căutarea în bibliotecile de care depinde aplicația, în ordinea folosită de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p41">Citirea instrucțiunilor ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Recunoaște instrucțiunile de autentificare a pointerilor la procesarea selectorilor din cache.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p42">Selectori Objective-C între ARM și Intel</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Traduce numai argumentele de tip selector. Astfel, logd_reporter își păstrează valorile numerice.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p43">Metode Objective-C fără tipuri declarate</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preia tipurile metodei existente atunci când o aplicație adaugă o metodă fără descriere.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p44">Compilatorul Metal</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite aplicației să primească o eroare de compilare și să continue să ruleze.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p45">Serviciile de sistem ale adaptorului</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Folosește firele și datele inițializate de procesul care a încărcat adaptorul grafic.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p46">Mesajele adaptorului Metal</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Trimite diagnosticul în jurnal și lasă liberă ieșirea programelor din Terminal.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p47">Vizualizări de textură</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează varianta cu cinci argumente pentru plăcile grafice mai vechi.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p48">Texturi comprimate ASTC</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Decomprimă texturile ASTC pentru plăcile care nu acceptă formatul direct.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Meniurile Finder → Compatibilitatea Wi-Fi</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p49">Meniurile Finder</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Închide un meniu rămas fără fereastră, astfel încât Finder să poată primi din nou comenzi.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p50">Coordonate grafice pe NVIDIA</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează programele grafice care folosesc coordonate de 16 biți pentru GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p51">Argumente transmise prin stivă</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Transferă între ARM și Intel argumentele care nu încap în registrele procesorului.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p52">Stiva firului principal</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Păstrează stiva pentru programele care continuă după funcția principală, precum log stream.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p53">Servicii din sesiunea utilizatorului</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite proceselor de sistem să găsească serviciile AirDrop și Rapport ale utilizatorului conectat.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p54">Actori distribuiți în Swift</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Expune funcțiile Swift folosite la asocierea dispozitivelor și la transferurile AirDrop.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p55">Negocierea video în FaceTime</a></strong><br/><sub>Cryptex S5 · AVConference în cache-ul dyld</sub><br/><br/>Permite continuarea apelului când unul dintre fluxurile video propuse nu poate fi decodat.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p56">Efecte vizuale în Vremea</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Adaptează efectele care folosesc amplificarea grafică pentru Intel HD 4000 și GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p57">Verificarea codului pregătit în avans</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Verifică blocul de cod AOT la prima execuție, evitând verificarea lui la fiecare copiere.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p58">Memoria pentru codul tradus</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Limitează memoria rezervată codului tradus în procesele cu un buget redus.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p59">Gestionarea excepțiilor protejate</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Adaptează transmiterea excepțiilor către mecanismele native de tratare a erorilor.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p60">Indexul codului precompilat</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Salvează indexul în fișierul AOT pentru a evita reconstruirea lui la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p61">Memoria folosită de OpenUSD</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Eliberează tabelele temporare după ce biblioteca 3D a terminat de lucrat cu ele.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p62">Cache separat pentru fiecare program</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Cele două copii VoiceOver Utility primesc fișiere AOT distincte, chiar dacă au același identificator.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p63">Încărcarea cache-ului AOT</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Folosește costul real de memorie pentru a decide dacă un cache poate fi încărcat.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p64">Deblocarea cu Apple Watch</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Adaptează comunicarea cu AppleKeyStore pentru deblocarea Mac-ului de la ceas.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p65">Numele și calea aplicației</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Permite aplicațiilor lansate prin HAO să își identifice propriul nume și dosar în CoreFoundation.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p66">Scrierea paginilor de cod</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Completează și verifică pagina înainte de execuție pentru a evita căderile serviciului Găsire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p67">Tabelele cache-ului ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reduce memoria ocupată de tabelele bibliotecilor ARM în fiecare proces tradus.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p68">Arhive Metal în modulul grafic</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Permite modulului K1 să semnaleze o arhivă incompatibilă fără să oprească procesul care o deschide.</td>
</tr>
<tr>
<td colspan="2" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.ro.md#p69">Compatibilitatea Wi-Fi</a></strong><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Tratează o funcție absentă pe Intel pentru ca serviciul de rețea și configurările Wi-Fi să funcționeze.</td>
</tr>
</table>

</details>

</details>

<details>
<summary>ASUS P5Q · Evoluție, fișe și probleme deschise</summary>

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**Conexiune și cameră.** Am conectat calculatorul la [Wi-Fi](#core-037). Am obținut imagine de la camera USB, iar indicatorul verde s-a stins după ce am închis FaceTime și Photo Booth.

**Vremea și discurile externe.** Harta mică din Vremea se actualizează. Am citit și am scris fișiere pe discul Windows testat (NTFS). Au funcționat și discurile FAT și exFAT testate.

**Ultima pornire confirmată.** Calculatorul a pornit după ce am revenit la versiunea R8 și la configurația anterioară a porturilor USB. Pentru că am schimbat două lucruri deodată, cauza rămâne neclară. Am reinstalat R9 și mai avem de verificat ce se întâmplă după pornire.

**Pentru programatori.** MacPorts funcționează în configurația minimă. Am folosit Xcode și uneltele de compilare cu pași suplimentari pe Core 2.

[Rezultate](golden-gate/core2/r11-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/core2/r11-source/BUILD.ro.md) · [Teste și limite](golden-gate/core2/r11-source/EVIDENCE.json) · [Testele anterioare și camera](golden-gate/core2/r10-source/STATUS.ro.md) · [Istoricul Core 2](golden-gate/core2/CHRONOLOGY.ro.md)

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

Aici apar doar fișele cu materiale publice. Am păstrat numerele originale, inclusiv acolo unde lipsesc fișe dintr-o serie.

<details>
<summary><strong>001–023 · 23 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>Pornirea pe un procesor Core 2</strong> <sub>· 001</sub><br/><strong>🟢 Închis</strong><br/><br/>Profilul CPU Penryn acceptă capabilitățile reale, fără a declara AVX, SSE4.2 sau POPCNT inexistente; P1 trecut pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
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
<td width="50%" valign="top"><a name="core-030"></a><strong>Alegerea între Golden și Tahoe la pornire</strong> <sub>· 030</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Topologia pe același disc și pornirea prin același OpenCore sunt confirmate; EFI rămâne la proprietar.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>Decomprimarea fișierelor pe Core 2</strong> <sub>· 031</sub><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Încărcarea sub kernelul Golden rămâne de calificat; nicio intervenție preventivă.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>Recunoașterea configurației de pornire</strong> <sub>· 032</sub><br/><strong>🟢 Închis</strong><br/><br/>Verificările folosesc același format de citire; mecanism de audit, nu modificare EFI.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>Pornirea cu dispozitive USB 2 conectate</strong> <sub>· 033</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecția de alocare DMA prin OpenCore a fost aplicată de proprietar; USB 2 confirmat pe P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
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
<td width="50%" valign="top"><a name="core-038"></a><strong>Accesul la discuri Windows și stickuri USB</strong> <sub>· 038</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>În testele recente am putut citi și scrie pe volumul NTFS. Au funcționat și discurile FAT și exFAT. Mai multe detalii la 089.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>Rularea paginilor cu JavaScript</strong> <sub>· 039</sub><br/><strong>🟡 Confirmare delimitată R2</strong><br/><br/>Adaptarea Penryn respectă capabilitățile CPU. Reinstalată în R2: zero rapoarte softwareupdated în fereastra măsurată; execuția completă a nivelurilor JIT rămâne de calificat (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>Găsire și serviciile din fundal</strong> <sub>· 040</sub><br/><strong>🔴 Deschis</strong><br/><br/>CoreWiFi și CoreSpotlight au rezultate favorabile delimitate în R2. hybridsearchd și searchpartyd încă au căderi; Find My rămâne în cercetare la 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>Setările Safari</strong> <sub>· 041</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, Safari se închidea la deschiderea configurărilor. Detaliile testului sunt la 080.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>Deschiderea aplicației Terminal</strong> <sub>· 042</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, Terminal se putea bloca la deschidere. Vezi și testul grafic de la 085.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>Instalarea uneltelor de dezvoltare</strong> <sub>· 043</sub><br/><strong>🟡 Recuperare delimitată R10</strong><br/><br/>MacPorts minim și uneltele native sunt din nou instalate; Xcode 27.2 pornește. Integrarea completă Xcode rămâne în lucru (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>Aplicații scrise pentru procesoare Apple</strong> <sub>· 044</sub><br/><strong>🟢 Închis</strong><br/><br/>Stratul de lansare este recuperat în domeniul acceptat; cazurile root neautorizate rămân separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>Pornirea compilatorului pe Intel</strong> <sub>· 045</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, cele șapte teste separate de compilare au trecut. Fluxul ulterior cu Xcode este la 090.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>Mesaje despre fișiere lipsă la pornirea programelor</strong> <sub>· 046</sub><br/><strong>🟡 Reparație reinstalată</strong><br/><br/>PATCH-013 a fost reinstalat în R2. Citirea post-instalare pentru acest simptom rămâne deschisă (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>Deschiderea OpenCore Configurator</strong> <sub>· 047</sub><br/><strong>🟢 Închis</strong><br/><br/>Navigarea a fost confirmată după corecția JSC și reutilizarea shaderelor; workaround-ul inițial JIT retras.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>Detectarea camerei USB</strong> <sub>· 048</sub><br/><strong>🟡 Imagine confirmată</strong><br/><br/>R2 a recuperat imaginea USB și Continuity Camera. În R10, indicatorul verde se stinge corect în FaceTime și Photo Booth (086). Acceptanța integrală a construcției rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>Aplicațiile care se deschid la autentificare</strong> <sub>· 049</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, fereastra se închidea la alegerea aplicațiilor care pornesc automat. Vezi și 091.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>Stabilitatea compilatorului grafic</strong> <sub>· 050</sub><br/><strong>🔴 Deschis</strong><br/><br/>Actualizarea serializerului PSP nu a remediat căderile existente. Sunt pregătite intervenții de compatibilitate și se păstrează investigația cauzei (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>Întârzierea la clic în bara de meniu</strong> <sub>· 051</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Atribuită AppleMonitorCenter; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>Contul de instalare MacPorts</strong> <sub>· 052</sub><br/><strong>🟢 Confirmat în R10</strong><br/><br/>Setul minim MacPorts 2.12.7 a fost recuperat, inclusiv contul de serviciu și 69 de porturi în setul copiat. Probele Python, pip, git și zstd sunt consemnate în predare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>Deschiderea Xcode</strong> <sub>· 053</sub><br/><strong>🟢 Lansare confirmată R10</strong><br/><br/>După corecția lansatorului R2, Xcode 27.2 a pornit pe P5Q. Calificarea completă a aplicației rămâne separată (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>Încărcarea paginilor în Safari</strong> <sub>· 054</sub><br/><strong>🟡 De confirmat</strong><br/><br/>Precompilarea reală și reutilizarea pipeline-urilor au recuperat navigarea; verificare reziduală GPU și titluri.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>Două pictograme Xcode în Dock</strong> <sub>· 055</sub><br/><strong>🟡 În așteptare</strong><br/><br/>Mutarea reversibilă din construcția anterioară este istorică. În noul C2X, corectarea iconițelor și mutarea Xcode-Real așteaptă execuția și confirmarea vizuală.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>Primirea prin AirDrop</strong> <sub>· 056</sub><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Absorbit în investigația AirDrop 068; nu este o afirmație că transferurile RX/TX sunt validate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>Modele 3D în Previzualizare</strong> <sub>· 057</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limită Placement Heap acceptată; nu se dezvoltă emulare exclusiv pentru Preview.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>Desenarea hărții în Vremea</strong> <sub>· 058</sub><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Înlocuit de problema 061; nu se contabilizează drept remediere separată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>Pornirea conexiunii Bluetooth</strong> <sub>· 059</sub><br/><strong>🔴 Deschis</strong><br/><br/>Citirea R2 anterioară instalării a găsit AWDL activ, dar limitări ale modulului Bluetooth terț. Diagnosticul și transferurile AirDrop rămân separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>Stabilitatea aplicației Găsire</strong> <sub>· 060</sub><br/><strong>🔴 Deschis</strong><br/><br/>Serviciul de localizare are nevoie de o nouă verificare pe R9. Nu avem încă un rezultat după pornire.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>Harta precipitațiilor din Vremea</strong> <sub>· 061</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Pe placa NVIDIA GTX 780 Ti, harta mică din Vremea a început să se actualizeze după sincronizarea datelor grafice.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/CpuGuard-z.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>Reporniri ale plăcii video în timpul analizei fotografiilor</strong> <sub>· 062</sub><br/><strong>🟡 În observare</strong><br/><br/>Cauza istorică rămâne documentată. Pe C2N-B + R2 nu s-au observat resetări GPU de la instalare; calificarea pe termen lung rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>Consumul de resurse la pregătirea graficii</strong> <sub>· 063</sub><br/><strong>🔴 Deschis</strong><br/><br/>Căderile și consumul de resurse sunt probleme distincte. Se califică soluțiile pentru compilator, apoi se măsoară din nou încărcarea și timpul de compilare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>Descoperirea dispozitivelor după repornirea Wi-Fi</strong> <sub>· 064</sub><br/><strong>⚪ Remediere istorică</strong><br/><br/>Garda AWDL a funcționat în construcția anterioară. Pe C2N-B, citirea înainte de R2 a găsit AWDL activ și un peer; garda nu a fost reinstalată. Transferurile nu sunt implicit calificate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>Identificarea Bluetooth în contul Apple</strong> <sub>· 065</sub><br/><strong>🟢 Închis</strong><br/><br/>Asocierea identității a fost raportată recuperată; dublura descoperirii rămâne la 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>Detectarea dispozitivelor Apple prin Bluetooth</strong> <sub>· 066</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limitarea modulului Bluetooth terț este documentată; decizia hardware aparține proprietarului. Nu se generalizează la toate transferurile.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>Dispozitive USB 1.1</strong> <sub>· 067</sub><br/><strong>🔴 Deschis</strong><br/><br/>Funcționarea dispozitivelor USB 1.1 pe această configurație rămâne nerezolvată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>Dispozitive afișate de două ori în AirDrop</strong> <sub>· 068</sub><br/><strong>🔴 Deschis</strong><br/><br/>Mai avem de verificat dacă același calculator apare de două ori în AirDrop și dacă poate primi fișiere.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>Pornirea după actualizări de sistem</strong> <sub>· 071</sub><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>DYN a demonstrat pornirea, dar a fost retras; E0 rămâne activ conform deciziei proprietarului.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details open>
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
<td width="50%" valign="top"><a name="core-077"></a><strong>Camera USB și camera iPhone-ului</strong> <sub>· 077</sub><br/><strong>🟡 Imagine confirmată · candidat</strong><br/><br/>Imaginea USB și iPhone a fost recuperată în R2. Problema indicatorului verde a fost rezolvată în proba R10 (086); PATCH-046 rămâne candidat instalat în registrul anterior.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>Activitatea sistemului după autentificare</strong> <sub>· 078</sub><br/><strong>🔴 Deschis</strong><br/><br/>Încărcarea mare după login a scăzut, dar indexarea, căderile serviciilor și consumul de memorie trebuie separate prin măsurători comparabile.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>Deschiderea aplicației Vremea</strong> <sub>· 079</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Vremea se deschide și harta mică se actualizează. Fundalul animat necesită o verificare separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>Deschiderea configurărilor Safari</strong> <sub>· 080</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10 am urmărit cum citește Safari datele grafice când deschidem configurările. Pentru rezultatul actual avem nevoie de o probă publică separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>Dispozitive vizibile în AirDrop</strong> <sub>· 081</sub><br/><strong>🔴 Deschis</strong><br/><br/>Calculatorul a detectat servicii din apropiere, dar nu am observat anunțurile Bluetooth Apple așteptate. Primirea fișierelor rămâne de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>Repornirea repetată a serviciului de rețea</strong> <sub>· 082</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreWiFi a fost reinstalată. Niciun raport symptomsd în intervalul observat după R2; calificarea mai largă rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>Indexarea fișierelor pentru căutare</strong> <sub>· 083</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreSpotlight a fost reinstalată. Zero rapoarte corespotlightd după instalare în intervalul observat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>Paginile web pe procesorul Core 2</strong> <sub>· 084</sub><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Reparația pentru JIT fără AVX a fost reinstalată. Zero rapoarte softwareupdated în intervalul observat; aceasta nu certifică toate nivelurile JIT.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>Terminal și pregătirea efectelor grafice</strong> <sub>· 085</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, pregătirea graficii eșua uneori. Trebuie verificate separat pornirea Terminalului și afișarea corectă a ferestrei.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>Indicatorul verde după închiderea Photo Booth</strong> <sub>· 086</sub><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>A fost corectată durata de viață a bibliotecilor încărcate. Proprietarul a confirmat stingerea normală a indicatorului după FaceTime și Photo Booth, fără mascarea indicatorului de confidențialitate.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details>
<summary><strong>087–104 · 11 fișe · Cele mai recente rezultate</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>Instalarea uneltelor Apple</strong> <sub>· 087</sub><br/><strong>🟢 Remediat</strong><br/><br/>Uneltele de dezvoltare au declanșat accidental instalarea CLT. Folderul și chitanțele au fost eliminate controlat. Uneltele autorizate C2X instalate ulterior sunt distincte.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>Efectele grafice din Vremea</strong> <sub>· 088</sub><br/><strong>🟡 În verificare</strong><br/><br/>Am confirmat că harta mică se actualizează. Rămâne de verificat dacă toate efectele grafice din Vremea se afișează corect.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>Citirea și scrierea pe discuri externe</strong> <sub>· 089</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Am citit și scris pe volumul Windows testat. Discurile FAT și exFAT au funcționat. Instalarea de la zero a componentei NTFS și revenirea independentă sunt încă de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/CONSTRUIRE.txt">Detalii</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>Xcode și MacPorts pe Core 2</strong> <sub>· 090</sub><br/><strong>🟡 În verificare</strong><br/><br/>Folosim o instalare minimă de MacPorts. Xcode și uneltele au funcționat cu pași suplimentari. Pornirea directă, ca pe MacBook Pro, rămâne de verificat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>Setările pentru deschiderea aplicațiilor la login</strong> <sub>· 091</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În R10, o modificare pentru deschiderea acestei ferestre aștepta verificarea pe calculator. Rezultatul actual are nevoie de o probă publică separată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="core-093"></a><strong>Harta mare din Vremea</strong> <sub>· 093</sub><br/><strong>🔵 Documentat în sursă</strong><br/><br/>Codul tratează cereri grafice pe care placa le refuză când deschidem harta mare. Testul hărții mici este separat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-096"></a><strong>Repetarea unor calcule grafice nereușite</strong> <sub>· 096</sub><br/><strong>🔵 Documentat în sursă</strong><br/><br/>Codul exclude anumite operații grafice din lista celor pregătite în avans. Efectul asupra fiecărei aplicații trebuie măsurat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/Encoder-y.m">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="core-097"></a><strong>Căutarea fișierelor cu Spotlight</strong> <sub>· 097</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>În testul R8, serviciul de indexare a rămas activ. În intervalul urmărit nu am înregistrat nicio excepție de tipul investigat.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-098"></a><strong>Repornirea cu un disc Windows conectat</strong> <sub>· 098</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Calculatorul a repornit normal în proba cu versiunea r5 a serviciului pentru discuri NTFS.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/gg-ntfsd.c">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="core-100"></a><strong>Cât durează prima deschidere a unei aplicații</strong> <sub>· 100</sub><br/><strong>🟡 Măsurare</strong><br/><br/>Avem un instrument pentru a măsura întârzierea. Nu avem încă o reducere confirmată.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/sources/src/gg_arh.m">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-104"></a><strong>Recuperarea pornirii calculatorului</strong> <sub>· 104</sub><br/><strong>🟢 Pornire confirmată pe R8</strong><br/><br/>Pornirea a revenit după restaurarea R8 și a vechii configurații USB. Cauza exactă rămâne necunoscută. R9 așteaptă verificarea după pornire.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%"></td>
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

Mai urmărim [Găsire](#user-content-core-060), [Bluetooth](#user-content-core-081) și [efectele grafice din Vremea](#user-content-core-088).

</details>

<details>
<summary>Ghiduri și primele capturi de ecran</summary>

Începe cu [ghidul de compilare](golden-gate/BUILD-GUIDE.ro.md), apoi alege calculatorul. Fiecare ghid arată ce poți construi din sursele publice și ce mai lipsește pentru a repeta instalarea completă. Proiectul nu distribuie o imagine macOS gata de instalat.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S26</strong><br/><a href="golden-gate/build-e/s26-source/README.ro.md">Rezultatul investigației</a><br/><a href="golden-gate/build-e/s26-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/build-e/s26-source/PATCHES.ro.md">Sursele celor 69 de patch-uri</a> · <a href="golden-gate/build-e/s26-source/EVIDENCE.json">Dovezi</a><br/><br/><a href="golden-gate/build-e/s26-source/HISTORY.ro.md">Istoricul complet și limitele testului</a></td>
<td width="50%" valign="top"><strong>Core 2 · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Surse</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.ro.md">Etapele anterioare</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Sursele etapei R10</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Instalare, actualizări și reparare</strong><br/><a href="golden-gate/installer/e3-source/BUILD.ro.md">Ghid de compilare E3</a><br/><a href="golden-gate/installer/e3-source/STATUS.ro.md">Testul virtual E3</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/hardware-profiles/index/README.ro.md">Catalog hardware</a><br/><br/><a href="golden-gate/installer/e2-source/STATUS.ro.md">Testul virtual E2</a> · <a href="golden-gate/installer/r4.1-source/BUILD.ro.md">Surse R4.1</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.ro.md">Testul anterior</a><br/><a href="golden-gate/installer/README.ro.md">Cum funcționează instalatorul</a></td>
<td width="50%" valign="top"><strong>Ce mai lipsește</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.ro.md">Versiunile testate</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Surse și verificări restante</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.ro.md">Strategia proiectului</a></td>
</tr>
</table>

**Galerie și istoric**

[Galeria completă](golden-gate/GALLERY.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md)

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
<sub>Cercetare independentă experimentală. Fără afiliere Apple. Nu distribuim software Apple proprietar, imagini macOS, configurații EFI sau implementarea SimpleBCM.</sub>
</div>
