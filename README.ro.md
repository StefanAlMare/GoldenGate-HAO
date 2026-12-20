<div align="center">


<img src="golden-gate/images/project/hero-ro.svg" width="1200" alt="Golden Gate — HAO" />


**Golden Gate este un proiect independent construit pe [HAO, creat de lythka](https://github.com/lythka/hao).**


[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Ghid de compilare](golden-gate/BUILD-GUIDE.ro.md)

</div>


## macOS pentru Apple silicon pe calculatoare Intel

**Golden Gate aduce versiuni noi de macOS pe calculatoare Intel care nu mai au suport oficial.** Testăm pe calculatoare reale ce poți face zi de zi, de la un apel video până la copierea unui fișier pe un disc Windows.

Adaptăm HAO pentru fiecare calculator și lucrăm la o metodă comună de instalare, actualizare și reparare. Pentru instalator cerem versiunile originale OCLP și PSP. Documentăm separat modificările aduse unor componente macOS pe sistemul de test.

[Instalator USB](#installer) · [Dezvoltare pe Mac și Hackintosh](#development) · [Ghiduri și surse](#construieste)

**20 decembrie 2026** · Golden 27.2.1 (26B131). Rezultatele provin din etape diferite. Fiecare test spune ce am verificat pe calculatorul respectiv.

🟢 Confirmat în test · 🟡 În verificare · 🔴 Nerezolvat · 🔵 Cod sau test separat · ⚪ Istoric sau amânat

---

<a name="installer"></a>

## Instalare de pe USB, actualizări și upgrade

### Pot instala Golden Gate de pe un stick USB?

**Până acum, doar într-o mașină virtuală, pe un disc gol.** Pentru prima pornire am folosit OpenCore separat. Am ajuns la desktop după o repornire manuală.

**Nu folosiți această versiune pe un disc real.** Două teste de siguranță au eșuat. Publicăm sursele pentru verificare. Nu există încă o imagine pregătită pentru instalare pe un Mac sau pe un Hackintosh.

[Cronologia instalatorului](golden-gate/installer/CHRONOLOGY.ro.md) · [Ce am testat](golden-gate/installer/e2-source/STATUS.ro.md) · [Compilare și verificare](golden-gate/installer/e2-source/BUILD.ro.md)

### De la primele teste la instalarea de pe USB virtual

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

### Prima pornire, recuperarea și siguranța discurilor

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>Prima pornire și configurarea</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Am pornit sistemul instalat cu o copie separată de OpenCore. Configurarea s-a blocat la Liquid Glass. După o repornire manuală am putut intra pe desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recuperarea sistemului</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Am pornit în Recovery de pe discul virtual și am revenit la autentificare. Opțiunea de reinstalare oferă macOS Tahoe. Pentru Golden Gate încă depindem de stick.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protejarea celorlalte discuri</strong> <sub>· 007</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Într-o probă anterioară, o unealtă a demontat volume reale din afara testului. În două simulări, instalatorul a cerut detașarea unui disc fără să îi confirme identitatea.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Testul de siguranță</a> · <a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Verificarea planului</strong> <sub>· 008</sub><br/><strong>🟡 În verificare</strong><br/><br/>Putem compara configurația cu planul aprobat. Mai trebuie să ne asigurăm că instalarea se oprește înainte de prima scriere dacă s-a schimbat discul sau un fișier.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/installer/r4.1-source/STATUS.ro.md">Teste pe surse</a></sub></td>
</tr>
</table>

### Ce trebuie verificat pe fiecare calculator

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>MacBook Pro de 15″</strong> <sub>· 009</sub><br/><strong>🟡 În verificare</strong><br/><br/>În simulare, planul include grafica Intel și NVIDIA. Mai avem de verificat ce detectează Recovery pe Mac-ul real și cum alege instalatorul componentele pentru ambele plăci.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md">Profil hardware</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Hackintosh cu Core 2</strong> <sub>· 010</sub><br/><strong>🔵 Cod sau test separat</strong><br/><br/>În simulare, instalatorul a recunoscut placa de bază ASUS P5Q și a respins planul. Procesorul nu acceptă toate instrucțiunile cerute de versiunea standard HAO. Varianta Core 2 cere o probă separată.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.ro.md">Teste pe surse</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Fișierele de pornire</strong> <sub>· 011</sub><br/><strong>🟡 În verificare</strong><br/><br/>Pentru fiecare calculator trebuie să generăm fișierele de pornire și cache-ul comun al bibliotecilor. Vom compara două construcții independente pentru aceeași configurație.<br/><br/><sub><a href="golden-gate/installer/e2-source/BUILD.ro.md">Compilare și teste</a> · <a href="golden-gate/build-e/s4-source/BUILD.ro.md">Construcția anterioară</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>Stick fizic și disc gol</strong> <sub>· 012</sub><br/><strong>🔴 Nerezolvat</strong><br/><br/>Proba rămâne blocată până când putem proteja celelalte discuri. Vom verifica pe un disc gol separat că ecranul și tastatura funcționează din Recovery până la desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.ro.md">Rezultate E2</a> · <a href="golden-gate/governance/ROADMAP.ro.md">Plan de testare</a></sub></td>
</tr>
</table>

### Instalarea lângă alt sistem și actualizările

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

---

<a name="development"></a>

## Dezvoltare pe Mac-uri originale și pe Hackintosh

Pe MacBook Pro am mutat sistemul pe discul intern. Pe Hackintosh, Golden Gate și macOS Tahoe împart același disc. Rezultatele de mai jos provin din dezvoltarea pe aceste două calculatoare. Proba cu stickul USB a avut loc separat, în mașina virtuală.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro de 15″ din 2012</strong><br/><sub>Apple · Intel HD 4000 · GeForce GT 650M</sub><br/><br/><strong>Apeluri video și transfer de fișiere</strong><br/>În FaceTime, ambii participanți s-au văzut și s-au auzit. Am trimis și am primit fișiere prin AirDrop. Apelurile primite apar încă târziu.<br/><br/><a href="#mbp">Vezi testele pe MacBook Pro →</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300</strong><br/><sub>Hackintosh · ASUS P5Q · GeForce GTX 780 Ti</sub><br/><br/><strong>Wi-Fi, hărți și discuri Windows</strong><br/>Ne-am conectat la Wi-Fi. Harta mică din Vremea se actualizează. Am citit și am scris fișiere pe discul Windows testat. Primirea prin AirDrop rămâne de verificat.<br/><br/><a href="#core">Vezi testele pe Core 2 →</a></td>
</tr>
</table>

[Ghiduri și surse](#construieste) · [Ce mai lipsește pe MacBook Pro](#mbp-next) · [Ce mai lipsește pe Core 2](#core-next)

---


<a name="mbp"></a>


## MacBook Pro din 2012

**MacBookPro9,1 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**Grafică și aplicații.** Am verificat accelerarea grafică pe ambele plăci video. În Finder am putut lucra cu fișiere, iar în Vremea s-au afișat hărțile și fundalul animat.

**Apeluri și fișiere.** MacBook-ul a apărut o singură dată în AirDrop și a transferat fișiere în ambele sensuri. Imaginea și sunetul au funcționat în FaceTime, dar în testul din 13 decembrie apelul a apărut după 15 secunde. Pentru apelul mobil am măsurat 30,2 secunde.

**Programare.** Xcode se deschide direct și folosește propriul serviciu de compilare. Am construit și am rulat un program Swift. Putem alege uneltele din Terminal. Schimbarea din fereastra de configurări rămâne blocată.

**MacBook Pro pornește de pe discul SATA intern.** Am mutat instalarea existentă și am verificat ce se întâmplă după repornire. Toate cele 17 verificări S24 au trecut. Serviciul de rețea `symptomsd` rulează din nou în versiunea originală, semnată de Apple. Proprietarul a confirmat și oprirea normală a calculatorului.

**Limitele testului.** CoreWiFi rămâne modificat. Pe acest Mac, protecția AMFI a fost dezactivată pentru întregul sistem. Configurația este experimentală. Instalarea de la zero și revenirea pe acest Mac la versiunea anterioară rămân de verificat.

[Profil hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Rezultate](golden-gate/build-e/s23-source/README.ro.md) · [Compilare și revenire](golden-gate/build-e/s23-source/BUILD.ro.md) · [Teste și limite](golden-gate/build-e/s23-source/EVIDENCE.json) · [Registrul intervențiilor](golden-gate/build-e/s23-source/REGISTRY.json) · [Apeluri și AirDrop](golden-gate/build-e/s14-source/STATUS.ro.md)

### Evoluția dezvoltării

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>Prima pornire</strong><br/>Am configurat sistemul și am ajuns la desktop pe MacBook Pro.<br/><br/><a href="golden-gate/ISTORIC-A-B.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Ferestre, pictograme și baterie</strong><br/>Am testat Finder, Dock, bateria și cele două plăci video.<br/><br/><a href="golden-gate/REGISTRU-TEHNIC-B.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Aplicații și instrumente de lucru</strong><br/>Am testat Xcode, MacPorts și harta mare din Vremea.<br/><br/><a href="golden-gate/build-c/README.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Grafica pe placa NVIDIA</strong><br/>Am studiat cum poate placa mai veche să afișeze efecte grafice noi.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Pictogramele reapar</strong><br/>După o instalare curată am restabilit pictogramele și Centrul de control.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Desktopul după repornire</strong><br/>În S10 au trecut 68 de teste. În S11 am verificat din nou jurnalul după repornire.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop în ambele sensuri</strong><br/>Am eliminat dublura din listă și am verificat trimiterea și primirea.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>Apeluri cu imagine și sunet</strong><br/>După încercarea nereușită din S13, în S14 au funcționat apelurile. Întârzierea a rămas.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · S17–S18</sub><br/><strong>Pregătirea aplicațiilor</strong><br/>Au trecut 38 de teste în S17 și 44 în S18. Cele două copii ale Utilitarului VoiceOver pot folosi fiecare propriile date.<br/><br/><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate și limite</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · S19 · Xcode</sub><br/><strong>Xcode și un program Swift</strong><br/>Au trecut toate cele 52 de teste S19, plus 18 pentru pornirea Xcode și 22 pentru alegerea uneltelor din Terminal.<br/><br/><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate și limite</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>17–19.12.2026 · S20–S22</sub><br/><strong>Spotlight și Găsire</strong><br/>Am retras modificarea care a eșuat în S20. În S21, Spotlight a trecut a doua probă cu Safari închis. În S22, problema de memorie din Găsire a rămas sub observație.<br/><br/><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></td>
<td width="50%" valign="top"><sub>19–20.12.2026 · S23–S24</sub><br/><strong>Trecerea pe discul intern</strong><br/>În S23 au trecut 20 de verificări SATA, inclusiv cele 13 teste ale versiunii. În S24 au trecut 39 de verificări de integritate. Alte 17 intrări din Preboot au rămas necitite.<br/><br/><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></td>
</tr>
</table>

### Istoricul problemelor și al reparațiilor

Deschide un grup pentru a vedea ce s-a întâmplat și ce am testat. Numerele identifică problemele în registrul proiectului. Rezultatele vechi se referă la etapa indicată.

<details>
<summary><strong>001–024 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>Construirea programelor</strong> <sub>· 001</sub><br/><strong>🟢 Închis</strong><br/><br/>Politica DYLD a proceselor rutate a fost reconciliată; LTO ARM64 autentic a trecut proba fizică R3.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>Pornirea aplicațiilor create pentru procesoare Apple</strong> <sub>· 002</sub><br/><strong>🟢 Închis</strong><br/><br/>ROUTED-DYLD r2 a restabilit comportamentul nativ în probele de securitate delimitate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>Centrul de control</strong> <sub>· 003</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile ABI SwiftUI corectează reprezentarea Optional între ARM și Intel; comenzile au funcționat în probe.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>Glisoarele și pictogramele afișate invers</strong> <sub>· 004</sub><br/><strong>🟢 Închis</strong><br/><br/>Extensia rezultatului îngust SkyLight corectează direcția RTL; acceptare fizică 8 decembrie, registru reconciliat ulterior.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>Vremea în bara de meniu</strong> <sub>· 005</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile WeatherKit STACKPACK repară argumentele înguste pe stiva ARM; accesul la meniu a fost confirmat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>Deschiderea aplicației Vremea</strong> <sub>· 006</sub><br/><strong>🟢 Închis</strong><br/><br/>Aceeași familie STACKPACK corectează frontiera ABI; aplicația pornește și rămâne funcțională.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>Animațiile meteo</strong> <sub>· 007</sub><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea contractului Metal legacy Weather a recuperat fundalul; regresia ulterioară este tratată separat la 060.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>Harta mică din Vremea</strong> <sub>· 008</sub><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea Metal Weather a recuperat miniatura în proba R3; precipitațiile sunt urmărite separat la 061.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>Descărcarea componentelor unui proiect în Xcode</strong> <sub>· 009</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Xcode a găsit componentele de care avea nevoie proiectul de test. Comanda xcodebuild a încheiat căutarea fără erori.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>Cum își găsesc aplicațiile propriile fișiere</strong> <sub>· 010</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Corecția din S19 permite aplicației să își identifice propriile fișiere. Compilatorul Swift a găsit bibliotecile din Xcode.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>Crearea și rularea unui program Swift</strong> <sub>· 011</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Swift Package Manager a construit un program pentru procesorul Intel. Programul a rulat pe MacBook Pro.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>Ce apare pe ecran când folosești tastele Fn</strong> <sub>· 012</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul a fost verificat împreună cu Control Center; nu este necesar un patch separat MenuBarAgent.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>Punctele de sub aplicațiile deschise în Dock</strong> <sub>· 013</sub><br/><strong>🟢 Închis</strong><br/><br/>Corectarea rezultatului boolean SkyLight a recuperat indicatorii și Cmd+Tab în probele fizice.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>Pictograma rețelei cu și fără cablu</strong> <sub>· 014</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul interfeței cu Ethernet primar este nativ; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>Pictograme goale după repornire</strong> <sub>· 015</sub><br/><strong>🟢 Închis</strong><br/><br/>Ordinea de inițializare Intel/Kepler și lowering-ul au fost reconciliate prin K1c; restart și cold boot confirmate.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>Accelerarea grafică pe placa NVIDIA</strong> <sub>· 016</sub><br/><strong>🟢 Închis</strong><br/><br/>Activarea prin identitate a lowering-ului și framebufferului Kepler a trecut probele de atașamente/glyphs.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>Refolosirea efectelor grafice deja pregătite</strong> <sub>· 017</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda de compatibilitate tratează contractul sliceIDForDevice pe GPU-urile legacy; verificări delimitate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>Viteza meniurilor</strong> <sub>· 018</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Memorarea metadatelor Swift din upstream a redus latența; patch-urile locale redundante au fost retrase.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>Găsirea uneltelor de programare</strong> <sub>· 019</sub><br/><strong>🟢 Închis</strong><br/><br/>Frontierele tipizate xcrun și dyld_get_image_versions sunt adaptate în runtime.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>Deschiderea proiectelor în Xcode</strong> <sub>· 020</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Xcode pornește acum direct și folosește propriul serviciu Swift Build. Alegerea uneltelor din fereastra de configurări rămâne deschisă la 083.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>Reporniri repetate la încărcarea sistemului</strong> <sub>· 021</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Perechile de thunk-uri lipsă duc la abort; se instalează setul minim necesar, nu întregul inventar IF.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>Pictogramele din Finder</strong> <sub>· 022</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile HAOIF corectează rezultatul îngust al identității root; listenerul agentului a funcționat în domeniul verificat.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>Ferestrele de autentificare</strong> <sub>· 023</sub><br/><strong>🟡 În observare</strong><br/><br/>Dialogul de parolă este funcțional; noua compilare Metal specifică nu a fost observată în fereastra de test.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>Deschiderea configurărilor Safari</strong> <sub>· 024</sub><br/><strong>🟢 Închis</strong><br/><br/>Providerul Metal corect în cache (R5B) a eliminat căderea; test fizic Safari Configurări acceptat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>Imaginea de pe ecran când pornește camera</strong> <sub>· 025</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda QuartzCore/WindowServer tratează frontiera filtrului; Photo Booth și FaceTime au fost probate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>Opțiunile din meniul Partajează</strong> <sub>· 026</sub><br/><strong>🟢 Închis</strong><br/><br/>AGGSPI-ORDER corectează ordinea frontierei native; meniul Partajează a fost recuperat fizic.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>Transferurile în fundal</strong> <sub>· 027</sub><br/><strong>🟢 Închis</strong><br/><br/>Regula comună pentru importurile nerezolvate acoperă și legarea leneșă; a doua pornire a confirmat stabilitatea delimitată.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>Stabilitatea camerei</strong> <sub>· 028</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>După corecția din S3, camera a funcționat în probele video. Proprietarul a confirmat că o poate folosi.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>Pornirea Python din uneltele Apple</strong> <sub>· 029</sub><br/><strong>🟢 Închis</strong><br/><br/>Politica de pornire și preferința arhitecturii au fost corectate; Python CLT funcțional în inventarul S3.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>Diagnosticarea erorilor la pornirea Python</strong> <sub>· 030</sub><br/><strong>🟢 Închis</strong><br/><br/>Inventarul S3 nu mai arată mesajele anterioare; nu se promovează separat un candidat neinstalat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>Actualizarea componentei de compatibilitate</strong> <sub>· 031</sub><br/><strong>🟢 Închis</strong><br/><br/>Baza e0422273 a fost integrată păstrând deltele proprii și acceptată fizic în R3.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>Previzualizarea modelelor 3D</strong> <sub>· 032</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>L1 a reparat frontiera HAO pentru încărcare; limita Placement Heap a GT 650M rămâne.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>Comutarea între straturile hărții meteo</strong> <sub>· 033</sub><br/><strong>🟢 Închis</strong><br/><br/>Protecțiile texturilor și depth/stencil au permis schimbarea stratului și revenirea din harta mare.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>Imagine și sunet în FaceTime</strong> <sub>· 034</sub><br/><strong>🟢 Confirmat în apeluri reale</strong><br/><br/>S14: imagine și sunet în ambele sensuri, inclusiv sunet la apelul mobil. Compatibilizarea negocierii video păstrează calitatea observată; HEVC nu este calificat, iar întârzierea rămâne la 076.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>Pâlpâirea zonelor transparente</strong> <sub>· 035</sub><br/><strong>🟢 Închis</strong><br/><br/>Proprietarul a confirmat că nu mai observă pâlpâirea pe GeForce GT 650M.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>Partajarea fișierelor între dispozitive</strong> <sub>· 036</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile frontierei Swift au fost integrate progresiv; transferurile S10 în ambele sensuri sunt martorul funcțional.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>Accesul la discuri și stickuri USB</strong> <sub>· 037</sub><br/><strong>🟢 Închis</strong><br/><br/>Rutare FAT/exFAT prin drivere native și guard NTFS; citire/scriere acceptate, fără a pretinde acoperirea tuturor configurațiilor.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>Accesul la partiția de pornire</strong> <sub>· 037B</sub><br/><strong>🟢 Închis</strong><br/><br/>Rutarea sistemului de fișiere FAT a recuperat montarea în testul fizic; nu implică scrieri EFI autorizate.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>Resetarea Centrului de control</strong> <sub>· 038</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Verificarea XPC a confirmat resetarea panoului nativ, nu a simbolurilor din bara de meniu.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>Trimiterea fișierelor prin AirDrop</strong> <sub>· 039</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile ABI și runtime au permis transferul; în S10 ambele sensuri au avut digesturi concordante.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>Accesul la discuri Windows</strong> <sub>· 040</sub><br/><strong>🟢 Închis</strong><br/><br/>Montarea BOOTCAMP read-write este confirmată prin integrarea autorizată macFUSE/ntfs-3g; nu echivalează cu AuxKC universal.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>Verificări înainte de instalare</strong> <sub>· 041</sub><br/><strong>🟡 Verificare rămasă</strong><br/><br/>Verificăm discul ales și posibilitatea de revenire înainte de instalare. Rămâne de verificat curățarea directoarelor temporare.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/installer/README.ro.md">Instalare</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>Procesarea grafică pe GeForce</strong> <sub>· 042</sub><br/><strong>🟡 În observare</strong><br/><br/>Semnătura layouts nu a mai apărut în intervalul urmărit; se redeschide numai la regresie.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>Lumina verde a camerei</strong> <sub>· 043</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>Proprietarul a confirmat că indicatorul verde se stinge după închiderea aplicației care folosește camera.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>Ecran extern printr-un hub Thunderbolt</strong> <sub>· 044</sub><br/><strong>⚪ Amânat</strong><br/><br/>Adaptorul direct funcționează; hubul rămâne amânat până după migrarea pe SSD.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>Timpul de așteptare la prima deschidere</strong> <sub>· 045</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În S14, testele nu au arătat un câștig clar la pornire. Urmărirea aplicațiilor Swift s-a încheiat. Întârzierea apelurilor se măsoară separat.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>Căutarea fișierelor cu Spotlight</strong> <sub>· 046</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Frontiera ObjC nativă a fost completată; hybridsearchd rămâne dezactivat prin decizie operațională.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>Verificarea configurației de pornire</strong> <sub>· 047</sub><br/><strong>⚪ Predat separat</strong><br/><br/>Verificarea provenienței aparține proprietarului și coordonatorului; fără modificare EFI din partea agentului.<br/><br/><sub><a href="golden-gate/governance/ARCHITECTURE.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>Pictograme suprapuse pe desktop</strong> <sub>· 048</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportament Finder tratat fără patch; ocolirea manuală este documentată, nu automatizată.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>Semnul de interdicție pe uneltele Xcode</strong> <sub>· 049</sub><br/><strong>🟢 Închis</strong><br/><br/>Stratul de asociere LaunchServices și felii de lansare a recuperat icoanele în domeniul probat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>Pictograme, widgeturi și Safari după actualizare</strong> <sub>· 050</sub><br/><strong>🟢 Închis</strong><br/><br/>Providerul duplicat de pe disc a fost retras; ruta unică în cache R5B a recuperat interfața.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>Fundalul desktopului și camera</strong> <sub>· 051</sub><br/><strong>🟢 Închis</strong><br/><br/>R6E a eliminat redirecționările WithObserver problematice; fundalul și camera au fost confirmate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>Închideri repetate la pregătirea graficii</strong> <sub>· 052</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda de compilare este acceptată din S3; rapoartele S9/S10 nu au înregistrat căderi în intervalul probat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>Găsire în fundal</strong> <sub>· 053</sub><br/><strong>🟡 În observație</strong><br/><br/>În S22, consumul de memorie al serviciului Găsire putea încă depăși limita. Urmărim dacă serviciul se mai oprește în utilizarea de zi cu zi.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>Calculatoarele din rețea în Finder</strong> <sub>· 054</sub><br/><strong>🟢 Închis</strong><br/><br/>Intrarea Rețea a reapărut și a fost confirmată în probele fizice; fără patch dedicat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>Fișiere 3D în Previzualizare</strong> <sub>· 055</sub><br/><strong>🔴 Limită cunoscută</strong><br/><br/>Am retras corecția pentru fișierele USDZ. Poziționarea obiectelor 3D în Previzualizare rămâne o problemă.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>Primirea fișierelor prin AirDrop</strong> <sub>· 056</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile Swift și runtime sunt păstrate; recepția și trimiterea au trecut în S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>Lizibilitatea mesajelor de diagnostic</strong> <sub>· 057</sub><br/><strong>🔴 Parțial rezolvat</strong><br/><br/>La restartul S11, mesajele adaptorului au fost lizibile, dar jurnalul general a avut 551 mesaje ilizibile din 269.970. Nu confundăm aceasta cu proba reușită log stream (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>Mesaje grafice în Terminal</strong> <sub>· 058</sub><br/><strong>🟢 Închis</strong><br/><br/>DIAG-QUIET separă diagnosticul de ieșirea normală; integrarea S3 a fost acceptată.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>Confirmarea comenzilor la distanță</strong> <sub>· 059</sub><br/><strong>⚪ Regulă de lucru</strong><br/><br/>Scripturile folosesc ruta de autorizare stabilită; regulă de lucru, fără patch HAO.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>Fundalul animat din Vremea</strong> <sub>· 060</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>Am restabilit animația în S4. Proprietarul a confirmat afișarea fundalului animat în Vremea.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>Precipitațiile pe harta mică</strong> <sub>· 061</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>După adaptarea grafică din S5, harta mică din Vremea afișează din nou precipitațiile pe acest Mac.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>Stabilitatea serviciului de rețea</strong> <sub>· 062</sub><br/><strong>🟢 Confirmat în S24</strong><br/><br/>CoreWiFi încarcă o bibliotecă pentru funcția lipsă. Serviciul original symptomsd rulează din nou cu semnătura Apple. Reconectarea Wi-Fi după trezire rămâne de verificat.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s23-source/sources/wifi/gg_cwf_gap.c">Cod</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>Stabilitatea raportării erorilor</strong> <sub>· 063</sub><br/><strong>🟡 În observare</strong><br/><br/>Bonul S11 a consemnat o cădere de la instalare și zero după restart. S12 nu a raportat căderi în intervalul testat. Cauza și comportamentul pe termen lung rămân de verificat.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>Xcode apărea de două ori în Dock</strong> <sub>· 064</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>Soluția anterioară pentru pictograma dublă a fost retrasă. Xcode pornește acum din locația sa obișnuită.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s8-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>Fișiere necesare pentru a repeta testele</strong> <sub>· 065</sub><br/><strong>⚪ Predat separat</strong><br/><br/>SOURCE-CLOSURE este registrul unic; recuperarea revine coordonatorului și Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>MacBook-ul repornea la oprire</strong> <sub>· 066</sub><br/><strong>🟢 Închis de proprietar</strong><br/><br/>Proprietarul a confirmat oprirea normală după ce a ajustat configurația EFI. Cauza exactă nu a fost stabilită independent. Observația din S11 privind dispozitivele de intrare rămâne în istoric.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>Stabilitatea aplicațiilor Swift</strong> <sub>· 067</sub><br/><strong>🟢 Închis</strong><br/><br/>Reconcilierea L6 și testul S8 au închis simptomul în domeniul urmărit; păstrăm gardele utile.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>Dispozitive afișate de două ori în AirDrop</strong> <sub>· 068</sub><br/><strong>🟢 Închis în S12</strong><br/><br/>SWIFT-ACFUNCS completează în HAO înregistrarea funcțiilor Swift accesibile. MacBook-ul a apărut o singură dată pe iMac și iPhone, iar fișierele transferate în ambele sensuri au avut digest identic.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>Calcule grafice pe GeForce GT 650M</strong> <sub>· 069</sub><br/><strong>🟢 Confirmat în S12</strong><br/><br/>Adaptarea AIR-I16 preluată din cercetarea Core2 a trecut din nou probele MPS pe ambele GPU-uri: 10/10; șase funcții legalizate, zero refuzuri.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>Meniurile din Finder</strong> <sub>· 070</sub><br/><strong>⚪ Observație încheiată</strong><br/><br/>În testul S19, protecția împotriva blocării meniurilor nu a trebuit să intervină. Proprietarul a încheiat urmărirea.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>Afișarea în timp real a jurnalului</strong> <sub>· 071</sub><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>MAINSTACK-KEEP: log stream a funcționat 12 secunde după restartul S11 (1.807 mesaje cu dată) și din nou în S12. Decodificarea integrală a jurnalului este o problemă separată (057).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>Pornirea după actualizări</strong> <sub>· 072</sub><br/><strong>🔴 Deschis</strong><br/><br/>La o actualizare, configurația de pornire trebuie să corespundă versiunii de sistem instalate. Verificarea pe acest Mac rămâne deschisă.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>073–085 · 13 fișe · Cele mai recente rezultate</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>Cod pregătit pentru aplicații</strong> <sub>· 073</sub><br/><strong>🟢 Manifest verificat</strong><br/><br/>Am verificat cele 2.875 de intrări din manifestul AOT. Copiile de pe Mac nu au fost recitite individual în auditul publicării.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>Accesul aplicațiilor la funcțiile sistemului</strong> <sub>· 074</sub><br/><strong>🔴 Cercetare</strong><br/><br/>Stratul de compatibilitate Tahoe diferă de cel Golden. Se cercetează efectele asupra serviciilor și aplicațiilor, păstrând autorizarea și izolarea normale.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>Deblocarea cu Apple Watch</strong> <sub>· 075</sub><br/><strong>⚪ Fără confirmare publică</strong><br/><br/>Există o adaptare în cod. Deblocarea efectivă cu ceasul pe acest Mac nu are un test public de confirmare.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Detalii</a> · <a href="golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>Întârzierea apelurilor primite</strong> <sub>· 076</sub><br/><strong>🟡 De măsurat din nou</strong><br/><br/>În S14, apelul FaceTime a apărut după 15 secunde și cel mobil după 30,2 secunde. Mai avem de măsurat timpii pe SATA intern.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>Timpul de răspuns în aplicații Swift</strong> <sub>· 077</sub><br/><strong>⚪ Observație încheiată</strong><br/><br/>Proprietarul a încheiat urmărirea. Nu am stabilit o legătură cu întârzierea apelurilor.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-078"></a><strong>Mesajele din iCloud</strong> <sub>· 078</sub><br/><strong>🔴 Deschis</strong><br/><br/>Rămâne de verificat sincronizarea ștergerilor între dispozitive. Nu s-a demonstrat o legătură cu problema de identificare din Configurări.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-079"></a><strong>Citirea fișierelor grafice mai vechi</strong> <sub>· 079</sub><br/><strong>🔵 Documentat în sursă</strong><br/><br/>Codul de verificare urmărește protecția folosită la citirea arhivelor grafice Metal. Comportamentul fiecărei aplicații trebuie verificat separat.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/05-tranzactii-S17-S18-S19/S18/dupa/mkdupa18.py">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-080"></a><strong>Două copii ale Utilitarului VoiceOver</strong> <sub>· 080</sub><br/><strong>🟢 Confirmat în S19</strong><br/><br/>Cele două copii au folosit fișiere separate în S19. Verificarea suplimentară a numelor fișierelor mapate a fost amânată.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-081"></a><strong>Xcode se deschide direct</strong> <sub>· 081</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Cele 18 verificări au trecut cu aplicația originală și propriul serviciu de compilare. Am arhivat vechiul lansator și serviciul auxiliar.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-082"></a><strong>Alegerea uneltelor Xcode din Terminal</strong> <sub>· 082</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Au trecut toate cele 22 de verificări pentru selecția din Terminal și funcționarea uneltelor. Alegerea din fereastra Xcode are o probă separată.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-083"></a><strong>Schimbarea versiunii din configurările Xcode</strong> <sub>· 083</sub><br/><strong>🔴 Deschis</strong><br/><br/>În Configurări → Locations, serviciul refuză schimbarea la verificarea semnăturii programului care face cererea. Alegerea din Terminal funcționează.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Diag.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-084"></a><strong>Spotlight</strong> <sub>· 084</sub><br/><strong>🟢 Confirmat în proba S21</strong><br/><br/>În a doua probă, cu Safari închis, serviciul de indexare a trecut verificarea. Funcționarea cu Safari deschis necesită o probă separată.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-085"></a><strong>Protecția aplicațiilor</strong> <sub>· 085</sub><br/><strong>🔴 Deschis</strong><br/><br/>Pe MacBook-ul de test, protecția AMFI este dezactivată la nivelul întregului sistem. Configurația nu este recomandată pentru utilizarea de zi cu zi.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### Ce mai avem de rezolvat pe MacBook Pro

<table>
<tr>
<td width="50%" valign="top"><strong>Apelurile apar cu întârziere</strong><br/>Instalarea a fost mutată pe SATA intern. Urmează să măsurăm din nou cât durează până apare apelul.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#user-content-mbp-076">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Stabilitatea serviciului Găsire</strong><br/>Urmărim dacă serviciul de localizare se oprește din cauza consumului de memorie în utilizarea de zi cu zi.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#user-content-mbp-053">Fișa problemei</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Sincronizarea mesajelor</strong><br/>Verificăm dacă mesajele șterse pe un dispozitiv dispar și de pe celelalte dispozitive conectate la iCloud.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#user-content-mbp-078">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Selectarea uneltelor în Xcode</strong><br/>Fereastra de configurări refuză schimbarea când verifică semnătura aplicației. Din Terminal putem face selecția.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#user-content-mbp-083">Fișa problemei</a></sub></td>
</tr>
</table>

Mai urmărim [protecția aplicațiilor](#user-content-mbp-085), [pornirea după actualizări](#user-content-mbp-072) și [afișarea obiectelor 3D](#user-content-mbp-055).

---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**Conexiune și cameră.** Am conectat calculatorul la [Wi-Fi](#user-content-core-037). Am obținut imagine de la camera USB, iar indicatorul verde s-a stins după ce am închis FaceTime și Photo Booth.

**Vremea și discurile externe.** Harta mică din Vremea se actualizează. Am citit și am scris fișiere pe discul Windows testat (NTFS). Au funcționat și discurile FAT și exFAT testate.

**Ultima pornire confirmată.** Calculatorul a pornit după ce am revenit la versiunea R8 și la configurația anterioară a porturilor USB. Pentru că am schimbat două lucruri deodată, cauza rămâne neclară. Am reinstalat R9 și mai avem de verificat ce se întâmplă după pornire.

**Pentru programatori.** MacPorts funcționează în configurația minimă. Am folosit Xcode și uneltele de compilare cu pași suplimentari pe Core 2.

[Rezultate](golden-gate/core2/r11-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/core2/r11-source/BUILD.ro.md) · [Teste și limite](golden-gate/core2/r11-source/EVIDENCE.json) · [Testele anterioare și camera](golden-gate/core2/r10-source/STATUS.ro.md) · [Istoricul Core 2](golden-gate/core2/CHRONOLOGY.ro.md)

### Evoluția dezvoltării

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

### Istoricul problemelor și al reparațiilor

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


<a name="core-next"></a>

### Ce mai avem de rezolvat pe Core 2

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

---
<a name="construieste"></a>

## Surse, ghiduri și revenire la versiunea anterioară

Începe cu [ghidul de compilare](golden-gate/BUILD-GUIDE.ro.md), apoi alege calculatorul. Fiecare ghid arată ce poți construi din sursele publice și ce mai lipsește pentru a repeta instalarea completă. Proiectul nu distribuie o imagine macOS gata de instalat.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S24</strong><br/><a href="golden-gate/build-e/s23-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s23-source/SOURCES.json">Surse</a><br/><br/>Am reconstruit sursele. Cu uneltele testate, compilarea bibliotecii principale s-a oprit, iar biblioteca de identificare a diferit de cea de pe Mac.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.ro.md">Etapele anterioare</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">Istoric S14</a></td>
<td width="50%" valign="top"><strong>Core 2 · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="golden-gate/core2/r11-source/STATUS.ro.md">Rezultate</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Surse</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.ro.md">Etapele anterioare</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Sursele etapei R10</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Instalare, actualizări și reparare</strong><br/><a href="golden-gate/installer/e2-source/BUILD.ro.md">Ghid de compilare și verificare E2</a><br/><a href="golden-gate/installer/e2-source/STATUS.ro.md">Testul cu stick USB virtual</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Dovezi</a><br/><br/><a href="golden-gate/installer/r4.1-source/BUILD.ro.md">Surse R4.1</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.ro.md">Testul virtual anterior</a><br/><a href="golden-gate/installer/README.ro.md">Cum funcționează instalatorul</a></td>
<td width="50%" valign="top"><strong>Ce mai lipsește</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.ro.md">Versiunile testate</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Surse și verificări restante</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.ro.md">Strategia proiectului</a></td>
</tr>
</table>

## Galerie și istoric

<table>
<tr>
<td width="50%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="MacBook Pro desktop" /></a><br/><strong>MacBookPro9,1</strong><br/><sub>Captură autentică din dezvoltare</sub></td>
<td width="50%" valign="top"><a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Core 2 desktop" /></a><br/><strong>Core 2 Q9300</strong><br/><sub>Prima captură autentică, 9 decembrie</sub></td>
</tr>
</table>


[Galeria completă](golden-gate/GALLERY.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md)


## Oamenii din spatele Golden Gate

| Contributor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Autor HAO original și fundația proiectului | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Creatorul Golden Gate, proprietar, strategie și validare hardware fizică | [Site oficial](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | Coordonare AI, arhitectură, cercetare tehnică, audit și documentare | [Site oficial](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | Inginer AI de implementare, diagnostic, cod și calificare | [Site oficial](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Asistență anterioară de implementare și inginerie | [Site oficial](https://openai.com) |

### Cercetători independenți și contribuții tehnice

| Contributor | Rol și contribuție | Proiect / sursă |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | Cercetare X299, grafică Radeon și compatibilitate | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Cercetare Hackintosh, ABI Swift și integrare sistemică | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Cercetare Intel Iris Xe și Dell Vostro | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Cercetare grafică și Liquid Glass | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Cercetare compatibilitate Xcode Intel | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Cercetare Intel Iris Xe și Hackintosh | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Cercetare Golden Gate Intel nativ și Recovery | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Cercetare Wi-Fi Broadcom și audio nativ | [SimpleBCM](https://github.com/laobamac/SimpleBCM) · [SimpleHDA](https://github.com/laobamac/SimpleHDA) |

Atribuirea distinge lucrările originale, contribuțiile adoptate și referințele de cercetare; nu implică preluarea codului, susținere oficială sau calificare pe hardware-ul nostru.

### Fundații și dependențe open-source

| Autor / proiect | Material |
|:--|:--|
| [Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher) | OpenCore Legacy Patcher |
| [Acidanthera](https://github.com/acidanthera) | OpenCore / Lilu / MacKernelSDK |
| [macFUSE](https://github.com/macfuse/macfuse) | macFUSE |
| [NTFS-3G](https://github.com/tuxera/ntfs-3g) | NTFS-3G |
| [MacPorts](https://github.com/macports) | MacPorts |
| [Swift Build](https://github.com/swiftlang/swift-build) | Swift Build |

[Registrul contribuțiilor](golden-gate/governance/EXTERNAL-RESEARCH.ro.md) · [Licențe și notificări](golden-gate/LEGAL.ro.md)

## Utilizare, distribuire și permisiuni comerciale

Golden Gate încurajează utilizarea personală, educația, cercetarea independentă și distribuirea cunoștințelor. Pentru materialele proprii Golden Gate desemnate explicit necomerciale, revânzarea, redistribuirea comercială și integrarea în produse comerciale necesită acord scris prealabil de la [StefanAlMare](https://github.com/StefanAlMare). Drepturile deja acordate prin MIT și licențele terțe rămân neschimbate.

[Condiții de utilizare și distribuire](golden-gate/USE-AND-SHARING.ro.md) · [MIT](LICENSE) · [Notices](NOTICE.md)

Dezvoltarea asistată de AI respectă condițiile serviciilor aplicabile: [Condiții OpenAI Europa](https://openai.com/policies/eu-terms-of-use/) și [Condiții Anthropic](https://www.anthropic.com/legal/consumer-terms). Aceste condiții nu înlocuiesc licențele software.

---
<div align="center">
<strong>Golden Gate — construit pe HAO, pentru a evolua.</strong><br/>
<sub>Cercetare independentă experimentală. Fără afiliere Apple. Nu distribuim software Apple proprietar, imagini macOS, configurații EFI sau implementarea SimpleBCM.</sub>
</div>
