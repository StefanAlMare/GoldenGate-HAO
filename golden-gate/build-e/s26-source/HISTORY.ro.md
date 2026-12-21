# MacBookPro9,1 · Istoria investigației

[English](HISTORY.md) · [S26](README.ro.md) · [Registru](PATCHES.ro.md) · [Cronologia Build E](../CHRONOLOGY.ro.md)

Am încheiat investigația la S26 pe 21 decembrie 2026. Am păstrat și încercările retrase. Datele de mai jos separă etapele de dezvoltare de testele instalatorului.

| Etapă | Ce s-a schimbat | Documente și fișiere |
|---|---|---|
| A → B | De la primul desktop la o interfață utilizabilă. Unele etape timpurii au doar bonuri sau surse parțiale. | [Istoric](../../ISTORIC-A-B.md) · [Probe](../../PROBE-A-B.md) · [Surse](../../etape-a/INDEX.md) · [B](../../REGISTRU-TEHNIC-B.md) |
| C | Compilatoare, Xcode, aplicații universale și probe MacPorts. | [Build C](../../build-c/CHRONOLOGY.ro.md) · [Clang](../../build-c/TOOLCHAIN-EVIDENCE.ro.md) · [MacPorts](../../build-c/MACPORTS.ro.md) |
| D → E0 | Grafica Kepler și testele AIR au arătat limitele versiunii D. Build E a repornit de la intrările originale. | [D / E0](../CHRONOLOGY.ro.md) · [GG-I07](../../milestones/gg-i07/rt2-reconcile-v1/README.ro.md) · [Build E](../README.ro.md) |
| R3 → R4 → R6E | Identitatea proceselor, Metal, iconițele și pornirea aplicațiilor. | [R3](../r3-source/BUILD.ro.md) · [R4](../r4-source/BUILD.ro.md) · [R6E](../r6e-source/BUILD.ro.md) |
| S1–S9 | Camera, Vremea și interfața grafică. S5 din 11 decembrie desemnează o stare anterioară cu L3. | [S3](../s3-k1g-source/BUILD.ro.md) · [S4](../s4-source/BUILD.ro.md) · [S8](../s8-source/STATUS.ro.md) · [S9](../s9-source/BUILD.ro.md) |
| S10–S14 | AirDrop în ambele sensuri, o probă nereușită la S11 și apelurile audio/video la S14. | [S10](../s10-source/STATUS.ro.md) · [S11](../s11-source/STATUS.ro.md) · [S14](../s14-source/STATUS.ro.md) |
| S15–S19 | Fișiere AOT distincte, Xcode, identitatea r5k și L13. S19 a trecut 52 de verificări. | [S19](../s19-source/BUILD.ro.md) · [Rezultate](../s19-source/STATUS.ro.md) |
| S20–S22 | Retragerea variantei 34 r3, apoi 38 r5 și 30 r1 până la L17. | [L17](../s23-source/REPLAY.json) · [34 r3](../s23-source/history/withdrawn-34-r3/34-GG-HAO-CODE-BUDGET-r3.patch) |
| S23 → SATA | Cele 20 de verificări SATA includ cele 13 verificări S23. Sistemul a fost mutat de pe USB. Registrul inițial număra 68 de intervenții. | [SATA](../s23-source/sources/history/SATA-r6/GG-SATA-Verificare.command.txt) · [USDZ 39 · retras](history/S23/withdrawn-39/39-GG-HAO-STUB-USD-WORLD-r1.patch) |
| S24 | Restaurarea symptomsd. 17 probe după pornire. Separat, 39 verificări de integritate și 17 intrări Preboot necitite. Înregistrarea explicită a CWF-GAP ridică totalul la 69. | [S24](../s23-source/EVIDENCE.json) · [Registru](../s23-source/REGISTRY.json) |
| S25 · 20.12 | 24 verificări după pornire. Cele două servicii Spotlight și avconferenced au revenit la original. CoreWiFi încă încărca libGGCWFGap r2. Citirea separată a celor 17 intrări din Cryptex S4 a fost raportată pe S25. | [S25](EVIDENCE.json) · [S24 → S25 → S5](#delta) |
| Cryptex S5 · 20.12 | CoreWiFi original Build E, fără biblioteca r2. Cele trei intervenții rulează în cache. 118 verificări pregătitoare și 26 după pornire. | [S5](evidence/S5.json) · [Surse](cryptex/unelte/gg_s5_edits.py) |
| S26 · 21.12 | L18 peste Cryptex S5. 27 verificări pregătitoare, 42 după pornire și 41 la închidere. Fiecare serie are propriul domeniu. | [L18](REPLAY.json) · [S26](EVIDENCE.json) · [Proba finală](history/S26/GG-Inchidere-S26.command.txt) |

<a name="delta"></a>

## Ce a rămas pe sistem

Amprentele scurte sunt repere istorice. Se verifică fișierul complet înainte de folosire.

| Fișier | S24 | S25 | Cryptex S5 → S26 |
|---|---|---|---|
| corespotlightd | 3857afa5 | 7e030636 | 7e030636 |
| managedcorespotlightd | f9915e29 | 16b1e333 | 16b1e333 |
| avconferenced | 0761d373 | 3c6e0c08 | 3c6e0c08 |
| symptomsd | 9be3af59 | 9be3af59 | 9be3af59 |
| CoreWiFi | 2b21aace | 2b21aace | 7d8694dd |
| libGGCWFGap | 966b7d38 | 2ca6d85f | — |
| libGGX86ObjCGap | e047a436 | — | — |
| libGGAVCGuard | 83589c26 | — | 2442a65f doar în cache |
| libhao | 768b313b | 768b313b | 768b313b → f1c5dadb |

Semnul „—” indică absența bibliotecii separate. Etapa S25 este documentată din registru. Pachetul integral al tranzacției intermediare și producătorul r2 nu fac parte din această publicare.

## Închiderea celor 88 de fișe

Cele 86 de fișe originale se află mai jos, urmate cronologic de cele două observații noi prezentate aici. Starea din 21 decembrie prevalează asupra etichetelor istorice.

- **063 și 080.** logd_reporter a trecut cele șase moduri. Cele două copii VoiceOver Utility au cache-uri .aot9 separate. Proprietarul a confirmat VoiceOver Utility și FaceTime. [Verificări](history/S26/GG-S26-Dupa.command.txt)
- **076, 078 și 083.** Proprietarul a închis urmărirea apelurilor, sincronizării Mesaje și setării Locations din Xcode. Valorile de latență anterioare rămân măsurători istorice.
- **086.** Tonul de apel FaceTime s-a auzit în căști, dar a fost inaudibil în difuzoarele interne la nivelul solicitat de aplicație. Fără patch. [Proba audio](diagnostics/gg-sunet.m)
- **087.** Refuzurile pentru displaypolicyd și mediaanalysisd corespund opțiunilor gmux și media din [RestrictEvents](https://github.com/acidanthera/RestrictEvents/blob/9265e787bbd288ef6f7d5cee2cb77e751377b4ef/README.md). Fără patch GG. [Proba](history/S26/GG-Proba-Exit78.command.txt)

**Limite acceptate.** AMFI a rămas oprit global, SIP redus și Authenticated Root oprit. Unele previzualizări USDZ și accesul aplicațiilor izolate la cache-ul AOT rămân limitate. Etichetele de memorie ajută diagnosticul, fără să demonstreze eliminarea tuturor problemelor de memorie. BOOTCAMP rămâne doar pentru citire dacă Windows a lăsat date în cache. EFI aparține proprietarului.

## Arhiva primei pagini până la S24

Am păstrat rezultatele, întrebările deschise la acea dată și legăturile din [pagina din 20 decembrie](https://github.com/StefanAlMare/GoldenGate-HAO/blob/10f4aced3e1c7aa4a5d170b74bc11787557b5573/README.ro.md#mbp). Pentru starea finală, consultă [rezultatele S26](README.ro.md).

### Rezumatul publicat la S24

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro de 15″ din 2012</strong><br/><sub>Apple · Intel HD 4000 · GeForce GT 650M</sub><br/><br/><strong>Apeluri video și transfer de fișiere</strong><br/>În FaceTime, ambii participanți s-au văzut și s-au auzit. Am trimis și am primit fișiere prin AirDrop. Apelurile primite apar încă târziu.<br/><br/><a href="#s24">Vezi testele pe MacBook Pro →</a></td>
<td width="50%" valign="top"><strong>MacBook Pro · S24</strong><br/><a href="../../../golden-gate/build-e/s23-source/BUILD.ro.md">Compilare, verificare și revenire</a><br/><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s23-source/SOURCES.json">Surse</a><br/><br/>Am reconstruit sursele. Cu uneltele testate, compilarea bibliotecii principale s-a oprit, iar biblioteca de identificare a diferit de cea de pe Mac.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.ro.md">Etapele anterioare</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">Istoric S14</a></td>
</tr>
</table>

<a name="s24"></a>

## MacBook Pro din 2012

**MacBookPro9,1 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**Grafică și aplicații.** Am verificat accelerarea grafică pe ambele plăci video. În Finder am putut lucra cu fișiere, iar în Vremea s-au afișat hărțile și fundalul animat.

**Apeluri și fișiere.** MacBook-ul a apărut o singură dată în AirDrop și a transferat fișiere în ambele sensuri. Imaginea și sunetul au funcționat în FaceTime, dar în testul din 13 decembrie apelul a apărut după 15 secunde. Pentru apelul mobil am măsurat 30,2 secunde.

**Programare.** Xcode se deschide direct și folosește propriul serviciu de compilare. Am construit și am rulat un program Swift. Putem alege uneltele din Terminal. Schimbarea din fereastra de configurări rămâne blocată.

**MacBook Pro pornește de pe discul SATA intern.** Am mutat instalarea existentă și am verificat ce se întâmplă după repornire. Toate cele 17 verificări S24 au trecut. Serviciul de rețea `symptomsd` rulează din nou în versiunea originală, semnată de Apple. Proprietarul a confirmat și oprirea normală a calculatorului.

**Limitele testului.** CoreWiFi rămâne modificat. Pe acest Mac, protecția AMFI a fost dezactivată pentru întregul sistem. Configurația este experimentală. Instalarea de la zero și revenirea pe acest Mac la versiunea anterioară rămân de verificat.

[Profil hardware](../../../golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Rezultate](../../../golden-gate/build-e/s23-source/README.ro.md) · [Compilare și revenire](../../../golden-gate/build-e/s23-source/BUILD.ro.md) · [Teste și limite](../../../golden-gate/build-e/s23-source/EVIDENCE.json) · [Registrul intervențiilor](../../../golden-gate/build-e/s23-source/REGISTRY.json) · [Apeluri și AirDrop](../../../golden-gate/build-e/s14-source/STATUS.ro.md)

### Evoluția dezvoltării

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>Prima pornire</strong><br/>Am configurat sistemul și am ajuns la desktop pe MacBook Pro.<br/><br/><a href="../../../golden-gate/ISTORIC-A-B.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Ferestre, pictograme și baterie</strong><br/>Am testat Finder, Dock, bateria și cele două plăci video.<br/><br/><a href="../../../golden-gate/REGISTRU-TEHNIC-B.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Aplicații și instrumente de lucru</strong><br/>Am testat Xcode, MacPorts și harta mare din Vremea.<br/><br/><a href="../../../golden-gate/build-c/README.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Grafica pe placa NVIDIA</strong><br/>Am studiat cum poate placa mai veche să afișeze efecte grafice noi.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Pictogramele reapar</strong><br/>După o instalare curată am restabilit pictogramele și Centrul de control.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Desktopul după repornire</strong><br/>În S10 au trecut 68 de teste. În S11 am verificat din nou jurnalul după repornire.<br/><br/><a href="../../../golden-gate/build-e/s11-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop în ambele sensuri</strong><br/>Am eliminat dublura din listă și am verificat trimiterea și primirea.<br/><br/><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>Apeluri cu imagine și sunet</strong><br/>După încercarea nereușită din S13, în S14 au funcționat apelurile. Întârzierea a rămas.<br/><br/><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · S17–S18</sub><br/><strong>Pregătirea aplicațiilor</strong><br/>Au trecut 38 de teste în S17 și 44 în S18. Cele două copii ale Utilitarului VoiceOver pot folosi fiecare propriile date.<br/><br/><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate și limite</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · S19 · Xcode</sub><br/><strong>Xcode și un program Swift</strong><br/>Au trecut toate cele 52 de teste S19, plus 18 pentru pornirea Xcode și 22 pentru alegerea uneltelor din Terminal.<br/><br/><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate și limite</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>17–19.12.2026 · S20–S22</sub><br/><strong>Spotlight și Găsire</strong><br/>Am retras modificarea care a eșuat în S20. În S21, Spotlight a trecut a doua probă cu Safari închis. În S22, problema de memorie din Găsire a rămas sub observație.<br/><br/><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></td>
<td width="50%" valign="top"><sub>19–20.12.2026 · S23–S24</sub><br/><strong>Trecerea pe discul intern</strong><br/>În S23 au trecut 20 de verificări SATA, inclusiv cele 13 teste ale versiunii. În S24 au trecut 39 de verificări de integritate. Alte 17 intrări din Preboot au rămas necitite.<br/><br/><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></td>
</tr>
</table>

### Istoricul problemelor și al reparațiilor

Deschide un grup pentru a vedea ce s-a întâmplat și ce am testat. Numerele identifică problemele în registrul proiectului. Rezultatele vechi se referă la etapa indicată.

<details>
<summary><strong>001–024 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>Construirea programelor</strong> <sub>· 001</sub><br/><strong>🟢 Închis</strong><br/><br/>Politica DYLD a proceselor rutate a fost reconciliată; LTO ARM64 autentic a trecut proba fizică R3.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>Pornirea aplicațiilor create pentru procesoare Apple</strong> <sub>· 002</sub><br/><strong>🟢 Închis</strong><br/><br/>ROUTED-DYLD r2 a restabilit comportamentul nativ în probele de securitate delimitate.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>Centrul de control</strong> <sub>· 003</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile ABI SwiftUI corectează reprezentarea Optional între ARM și Intel; comenzile au funcționat în probe.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>Glisoarele și pictogramele afișate invers</strong> <sub>· 004</sub><br/><strong>🟢 Închis</strong><br/><br/>Extensia rezultatului îngust SkyLight corectează direcția RTL; acceptare fizică 8 decembrie, registru reconciliat ulterior.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>Vremea în bara de meniu</strong> <sub>· 005</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile WeatherKit STACKPACK repară argumentele înguste pe stiva ARM; accesul la meniu a fost confirmat.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>Deschiderea aplicației Vremea</strong> <sub>· 006</sub><br/><strong>🟢 Închis</strong><br/><br/>Aceeași familie STACKPACK corectează frontiera ABI; aplicația pornește și rămâne funcțională.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>Animațiile meteo</strong> <sub>· 007</sub><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea contractului Metal legacy Weather a recuperat fundalul; regresia ulterioară este tratată separat la 060.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>Harta mică din Vremea</strong> <sub>· 008</sub><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea Metal Weather a recuperat miniatura în proba R3; precipitațiile sunt urmărite separat la 061.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>Descărcarea componentelor unui proiect în Xcode</strong> <sub>· 009</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Xcode a găsit componentele de care avea nevoie proiectul de test. Comanda xcodebuild a încheiat căutarea fără erori.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>Cum își găsesc aplicațiile propriile fișiere</strong> <sub>· 010</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Corecția din S19 permite aplicației să își identifice propriile fișiere. Compilatorul Swift a găsit bibliotecile din Xcode.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>Crearea și rularea unui program Swift</strong> <sub>· 011</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Swift Package Manager a construit un program pentru procesorul Intel. Programul a rulat pe MacBook Pro.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>Ce apare pe ecran când folosești tastele Fn</strong> <sub>· 012</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul a fost verificat împreună cu Control Center; nu este necesar un patch separat MenuBarAgent.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>Punctele de sub aplicațiile deschise în Dock</strong> <sub>· 013</sub><br/><strong>🟢 Închis</strong><br/><br/>Corectarea rezultatului boolean SkyLight a recuperat indicatorii și Cmd+Tab în probele fizice.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>Pictograma rețelei cu și fără cablu</strong> <sub>· 014</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul interfeței cu Ethernet primar este nativ; proprietarul a decis fără patch.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>Pictograme goale după repornire</strong> <sub>· 015</sub><br/><strong>🟢 Închis</strong><br/><br/>Ordinea de inițializare Intel/Kepler și lowering-ul au fost reconciliate prin K1c; restart și cold boot confirmate.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>Accelerarea grafică pe placa NVIDIA</strong> <sub>· 016</sub><br/><strong>🟢 Închis</strong><br/><br/>Activarea prin identitate a lowering-ului și framebufferului Kepler a trecut probele de atașamente/glyphs.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>Refolosirea efectelor grafice deja pregătite</strong> <sub>· 017</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda de compatibilitate tratează contractul sliceIDForDevice pe GPU-urile legacy; verificări delimitate.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>Viteza meniurilor</strong> <sub>· 018</sub><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Memorarea metadatelor Swift din upstream a redus latența; patch-urile locale redundante au fost retrase.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>Găsirea uneltelor de programare</strong> <sub>· 019</sub><br/><strong>🟢 Închis</strong><br/><br/>Frontierele tipizate xcrun și dyld_get_image_versions sunt adaptate în runtime.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>Deschiderea proiectelor în Xcode</strong> <sub>· 020</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Xcode pornește acum direct și folosește propriul serviciu Swift Build. Alegerea uneltelor din fereastra de configurări rămâne deschisă la 083.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>Reporniri repetate la încărcarea sistemului</strong> <sub>· 021</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Perechile de thunk-uri lipsă duc la abort; se instalează setul minim necesar, nu întregul inventar IF.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>Pictogramele din Finder</strong> <sub>· 022</sub><br/><strong>🟢 Închis</strong><br/><br/>Definițiile HAOIF corectează rezultatul îngust al identității root; listenerul agentului a funcționat în domeniul verificat.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>Ferestrele de autentificare</strong> <sub>· 023</sub><br/><strong>🟡 În observare</strong><br/><br/>Dialogul de parolă este funcțional; noua compilare Metal specifică nu a fost observată în fereastra de test.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>Deschiderea configurărilor Safari</strong> <sub>· 024</sub><br/><strong>🟢 Închis</strong><br/><br/>Providerul Metal corect în cache (R5B) a eliminat căderea; test fizic Safari Configurări acceptat.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>Imaginea de pe ecran când pornește camera</strong> <sub>· 025</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda QuartzCore/WindowServer tratează frontiera filtrului; Photo Booth și FaceTime au fost probate.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>Opțiunile din meniul Partajează</strong> <sub>· 026</sub><br/><strong>🟢 Închis</strong><br/><br/>AGGSPI-ORDER corectează ordinea frontierei native; meniul Partajează a fost recuperat fizic.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>Transferurile în fundal</strong> <sub>· 027</sub><br/><strong>🟢 Închis</strong><br/><br/>Regula comună pentru importurile nerezolvate acoperă și legarea leneșă; a doua pornire a confirmat stabilitatea delimitată.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>Stabilitatea camerei</strong> <sub>· 028</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>După corecția din S3, camera a funcționat în probele video. Proprietarul a confirmat că o poate folosi.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>Pornirea Python din uneltele Apple</strong> <sub>· 029</sub><br/><strong>🟢 Închis</strong><br/><br/>Politica de pornire și preferința arhitecturii au fost corectate; Python CLT funcțional în inventarul S3.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>Diagnosticarea erorilor la pornirea Python</strong> <sub>· 030</sub><br/><strong>🟢 Închis</strong><br/><br/>Inventarul S3 nu mai arată mesajele anterioare; nu se promovează separat un candidat neinstalat.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>Actualizarea componentei de compatibilitate</strong> <sub>· 031</sub><br/><strong>🟢 Închis</strong><br/><br/>Baza e0422273 a fost integrată păstrând deltele proprii și acceptată fizic în R3.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>Previzualizarea modelelor 3D</strong> <sub>· 032</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>L1 a reparat frontiera HAO pentru încărcare; limita Placement Heap a GT 650M rămâne.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>Comutarea între straturile hărții meteo</strong> <sub>· 033</sub><br/><strong>🟢 Închis</strong><br/><br/>Protecțiile texturilor și depth/stencil au permis schimbarea stratului și revenirea din harta mare.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>Imagine și sunet în FaceTime</strong> <sub>· 034</sub><br/><strong>🟢 Confirmat în apeluri reale</strong><br/><br/>S14: imagine și sunet în ambele sensuri, inclusiv sunet la apelul mobil. Compatibilizarea negocierii video păstrează calitatea observată; HEVC nu este calificat, iar întârzierea rămâne la 076.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>Pâlpâirea zonelor transparente</strong> <sub>· 035</sub><br/><strong>🟢 Închis</strong><br/><br/>Proprietarul a confirmat că nu mai observă pâlpâirea pe GeForce GT 650M.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>Partajarea fișierelor între dispozitive</strong> <sub>· 036</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile frontierei Swift au fost integrate progresiv; transferurile S10 în ambele sensuri sunt martorul funcțional.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>Accesul la discuri și stickuri USB</strong> <sub>· 037</sub><br/><strong>🟢 Închis</strong><br/><br/>Rutare FAT/exFAT prin drivere native și guard NTFS; citire/scriere acceptate, fără a pretinde acoperirea tuturor configurațiilor.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>Accesul la partiția de pornire</strong> <sub>· 037B</sub><br/><strong>🟢 Închis</strong><br/><br/>Rutarea sistemului de fișiere FAT a recuperat montarea în testul fizic; nu implică scrieri EFI autorizate.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>Resetarea Centrului de control</strong> <sub>· 038</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Verificarea XPC a confirmat resetarea panoului nativ, nu a simbolurilor din bara de meniu.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>Trimiterea fișierelor prin AirDrop</strong> <sub>· 039</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile ABI și runtime au permis transferul; în S10 ambele sensuri au avut digesturi concordante.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>Accesul la discuri Windows</strong> <sub>· 040</sub><br/><strong>🟢 Închis</strong><br/><br/>Montarea BOOTCAMP read-write este confirmată prin integrarea autorizată macFUSE/ntfs-3g; nu echivalează cu AuxKC universal.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>Verificări înainte de instalare</strong> <sub>· 041</sub><br/><strong>🟡 Verificare rămasă</strong><br/><br/>Verificăm discul ales și posibilitatea de revenire înainte de instalare. Rămâne de verificat curățarea directoarelor temporare.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/installer/README.ro.md">Instalare</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>Procesarea grafică pe GeForce</strong> <sub>· 042</sub><br/><strong>🟡 În observare</strong><br/><br/>Semnătura layouts nu a mai apărut în intervalul urmărit; se redeschide numai la regresie.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>Lumina verde a camerei</strong> <sub>· 043</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>Proprietarul a confirmat că indicatorul verde se stinge după închiderea aplicației care folosește camera.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>Ecran extern printr-un hub Thunderbolt</strong> <sub>· 044</sub><br/><strong>⚪ Amânat</strong><br/><br/>Adaptorul direct funcționează; hubul rămâne amânat până după migrarea pe SSD.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>Timpul de așteptare la prima deschidere</strong> <sub>· 045</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>În S14, testele nu au arătat un câștig clar la pornire. Urmărirea aplicațiilor Swift s-a încheiat. Întârzierea apelurilor se măsoară separat.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>Căutarea fișierelor cu Spotlight</strong> <sub>· 046</sub><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Frontiera ObjC nativă a fost completată; hybridsearchd rămâne dezactivat prin decizie operațională.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>Verificarea configurației de pornire</strong> <sub>· 047</sub><br/><strong>⚪ Predat separat</strong><br/><br/>Verificarea provenienței aparține proprietarului și coordonatorului; fără modificare EFI din partea agentului.<br/><br/><sub><a href="../../../golden-gate/governance/ARCHITECTURE.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>Pictograme suprapuse pe desktop</strong> <sub>· 048</sub><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportament Finder tratat fără patch; ocolirea manuală este documentată, nu automatizată.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>Semnul de interdicție pe uneltele Xcode</strong> <sub>· 049</sub><br/><strong>🟢 Închis</strong><br/><br/>Stratul de asociere LaunchServices și felii de lansare a recuperat icoanele în domeniul probat.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>Pictograme, widgeturi și Safari după actualizare</strong> <sub>· 050</sub><br/><strong>🟢 Închis</strong><br/><br/>Providerul duplicat de pe disc a fost retras; ruta unică în cache R5B a recuperat interfața.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>Fundalul desktopului și camera</strong> <sub>· 051</sub><br/><strong>🟢 Închis</strong><br/><br/>R6E a eliminat redirecționările WithObserver problematice; fundalul și camera au fost confirmate.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>Închideri repetate la pregătirea graficii</strong> <sub>· 052</sub><br/><strong>🟢 Închis</strong><br/><br/>Garda de compilare este acceptată din S3; rapoartele S9/S10 nu au înregistrat căderi în intervalul probat.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>Găsire în fundal</strong> <sub>· 053</sub><br/><strong>🟡 În observație</strong><br/><br/>În S22, consumul de memorie al serviciului Găsire putea încă depăși limita. Urmărim dacă serviciul se mai oprește în utilizarea de zi cu zi.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>Calculatoarele din rețea în Finder</strong> <sub>· 054</sub><br/><strong>🟢 Închis</strong><br/><br/>Intrarea Rețea a reapărut și a fost confirmată în probele fizice; fără patch dedicat.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>Fișiere 3D în Previzualizare</strong> <sub>· 055</sub><br/><strong>🔴 Limită cunoscută</strong><br/><br/>Am retras corecția pentru fișierele USDZ. Poziționarea obiectelor 3D în Previzualizare rămâne o problemă.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>Primirea fișierelor prin AirDrop</strong> <sub>· 056</sub><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile Swift și runtime sunt păstrate; recepția și trimiterea au trecut în S10.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>Lizibilitatea mesajelor de diagnostic</strong> <sub>· 057</sub><br/><strong>🔴 Parțial rezolvat</strong><br/><br/>La restartul S11, mesajele adaptorului au fost lizibile, dar jurnalul general a avut 551 mesaje ilizibile din 269.970. Nu confundăm aceasta cu proba reușită log stream (071).<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>Mesaje grafice în Terminal</strong> <sub>· 058</sub><br/><strong>🟢 Închis</strong><br/><br/>DIAG-QUIET separă diagnosticul de ieșirea normală; integrarea S3 a fost acceptată.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>Confirmarea comenzilor la distanță</strong> <sub>· 059</sub><br/><strong>⚪ Regulă de lucru</strong><br/><br/>Scripturile folosesc ruta de autorizare stabilită; regulă de lucru, fără patch HAO.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>Fundalul animat din Vremea</strong> <sub>· 060</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>Am restabilit animația în S4. Proprietarul a confirmat afișarea fundalului animat în Vremea.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>Precipitațiile pe harta mică</strong> <sub>· 061</sub><br/><strong>🟢 Confirmat de proprietar</strong><br/><br/>După adaptarea grafică din S5, harta mică din Vremea afișează din nou precipitațiile pe acest Mac.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>Stabilitatea serviciului de rețea</strong> <sub>· 062</sub><br/><strong>🟢 Confirmat în S24</strong><br/><br/>CoreWiFi încarcă o bibliotecă pentru funcția lipsă. Serviciul original symptomsd rulează din nou cu semnătura Apple. Reconectarea Wi-Fi după trezire rămâne de verificat.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s23-source/sources/wifi/gg_cwf_gap.c">Cod</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>Stabilitatea raportării erorilor</strong> <sub>· 063</sub><br/><strong>🟡 În observare</strong><br/><br/>Bonul S11 a consemnat o cădere de la instalare și zero după restart. S12 nu a raportat căderi în intervalul testat. Cauza și comportamentul pe termen lung rămân de verificat.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>Xcode apărea de două ori în Dock</strong> <sub>· 064</sub><br/><strong>⚪ Rezultat anterior</strong><br/><br/>Soluția anterioară pentru pictograma dublă a fost retrasă. Xcode pornește acum din locația sa obișnuită.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s8-source/STATUS.ro.md">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>Fișiere necesare pentru a repeta testele</strong> <sub>· 065</sub><br/><strong>⚪ Predat separat</strong><br/><br/>SOURCE-CLOSURE este registrul unic; recuperarea revine coordonatorului și Current Golden.<br/><br/><sub><a href="../../../golden-gate/source-closure/SOURCE-CLOSURE.json">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>MacBook-ul repornea la oprire</strong> <sub>· 066</sub><br/><strong>🟢 Închis de proprietar</strong><br/><br/>Proprietarul a confirmat oprirea normală după ce a ajustat configurația EFI. Cauza exactă nu a fost stabilită independent. Observația din S11 privind dispozitivele de intrare rămâne în istoric.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>Stabilitatea aplicațiilor Swift</strong> <sub>· 067</sub><br/><strong>🟢 Închis</strong><br/><br/>Reconcilierea L6 și testul S8 au închis simptomul în domeniul urmărit; păstrăm gardele utile.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>Dispozitive afișate de două ori în AirDrop</strong> <sub>· 068</sub><br/><strong>🟢 Închis în S12</strong><br/><br/>SWIFT-ACFUNCS completează în HAO înregistrarea funcțiilor Swift accesibile. MacBook-ul a apărut o singură dată pe iMac și iPhone, iar fișierele transferate în ambele sensuri au avut digest identic.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>Calcule grafice pe GeForce GT 650M</strong> <sub>· 069</sub><br/><strong>🟢 Confirmat în S12</strong><br/><br/>Adaptarea AIR-I16 preluată din cercetarea Core2 a trecut din nou probele MPS pe ambele GPU-uri: 10/10; șase funcții legalizate, zero refuzuri.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s10-source/src/AirI16.mm">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>Meniurile din Finder</strong> <sub>· 070</sub><br/><strong>⚪ Observație încheiată</strong><br/><br/>În testul S19, protecția împotriva blocării meniurilor nu a trebuit să intervină. Proprietarul a încheiat urmărirea.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>Afișarea în timp real a jurnalului</strong> <sub>· 071</sub><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>MAINSTACK-KEEP: log stream a funcționat 12 secunde după restartul S11 (1.807 mesaje cu dată) și din nou în S12. Decodificarea integrală a jurnalului este o problemă separată (057).<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>Pornirea după actualizări</strong> <sub>· 072</sub><br/><strong>🔴 Deschis</strong><br/><br/>La o actualizare, configurația de pornire trebuie să corespundă versiunii de sistem instalate. Verificarea pe acest Mac rămâne deschisă.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>073–085 · 13 fișe · Cele mai recente rezultate</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>Cod pregătit pentru aplicații</strong> <sub>· 073</sub><br/><strong>🟢 Manifest verificat</strong><br/><br/>Am verificat cele 2.875 de intrări din manifestul AOT. Copiile de pe Mac nu au fost recitite individual în auditul publicării.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>Accesul aplicațiilor la funcțiile sistemului</strong> <sub>· 074</sub><br/><strong>🔴 Cercetare</strong><br/><br/>Stratul de compatibilitate Tahoe diferă de cel Golden. Se cercetează efectele asupra serviciilor și aplicațiilor, păstrând autorizarea și izolarea normale.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>Deblocarea cu Apple Watch</strong> <sub>· 075</sub><br/><strong>⚪ Fără confirmare publică</strong><br/><br/>Există o adaptare în cod. Deblocarea efectivă cu ceasul pe acest Mac nu are un test public de confirmare.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Detalii</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.ro.md">Istoric</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>Întârzierea apelurilor primite</strong> <sub>· 076</sub><br/><strong>🟡 De măsurat din nou</strong><br/><br/>În S14, apelul FaceTime a apărut după 15 secunde și cel mobil după 30,2 secunde. Mai avem de măsurat timpii pe SATA intern.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>Timpul de răspuns în aplicații Swift</strong> <sub>· 077</sub><br/><strong>⚪ Observație încheiată</strong><br/><br/>Proprietarul a încheiat urmărirea. Nu am stabilit o legătură cu întârzierea apelurilor.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><a name="mbp-078"></a><strong>Mesajele din iCloud</strong> <sub>· 078</sub><br/><strong>🔴 Deschis</strong><br/><br/>Rămâne de verificat sincronizarea ștergerilor între dispozitive. Nu s-a demonstrat o legătură cu problema de identificare din Configurări.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-079"></a><strong>Citirea fișierelor grafice mai vechi</strong> <sub>· 079</sub><br/><strong>🔵 Documentat în sursă</strong><br/><br/>Codul de verificare urmărește protecția folosită la citirea arhivelor grafice Metal. Comportamentul fiecărei aplicații trebuie verificat separat.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/05-tranzactii-S17-S18-S19/S18/dupa/mkdupa18.py">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-080"></a><strong>Două copii ale Utilitarului VoiceOver</strong> <sub>· 080</sub><br/><strong>🟢 Confirmat în S19</strong><br/><br/>Cele două copii au folosit fișiere separate în S19. Verificarea suplimentară a numelor fișierelor mapate a fost amânată.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-081"></a><strong>Xcode se deschide direct</strong> <sub>· 081</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Cele 18 verificări au trecut cu aplicația originală și propriul serviciu de compilare. Am arhivat vechiul lansator și serviciul auxiliar.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-082"></a><strong>Alegerea uneltelor Xcode din Terminal</strong> <sub>· 082</sub><br/><strong>🟢 Confirmat în test</strong><br/><br/>Au trecut toate cele 22 de verificări pentru selecția din Terminal și funcționarea uneltelor. Alegerea din fereastra Xcode are o probă separată.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command">Detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-083"></a><strong>Schimbarea versiunii din configurările Xcode</strong> <sub>· 083</sub><br/><strong>🔴 Deschis</strong><br/><br/>În Configurări → Locations, serviciul refuză schimbarea la verificarea semnăturii programului care face cererea. Alegerea din Terminal funcționează.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Dovezi</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Diag.command">Detalii</a></sub></td>
<td width="50%" valign="top"><a name="mbp-084"></a><strong>Spotlight</strong> <sub>· 084</sub><br/><strong>🟢 Confirmat în proba S21</strong><br/><br/>În a doua probă, cu Safari închis, serviciul de indexare a trecut verificarea. Funcționarea cu Safari deschis necesită o probă separată.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-085"></a><strong>Protecția aplicațiilor</strong> <sub>· 085</sub><br/><strong>🔴 Deschis</strong><br/><br/>Pe MacBook-ul de test, protecția AMFI este dezactivată la nivelul întregului sistem. Configurația nu este recomandată pentru utilizarea de zi cu zi.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Rezultate</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### Ce mai avem de rezolvat pe MacBook Pro

<table>
<tr>
<td width="50%" valign="top"><strong>Apelurile apar cu întârziere</strong><br/>Instalarea a fost mutată pe SATA intern. Urmează să măsurăm din nou cât durează până apare apelul.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#mbp-076">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Stabilitatea serviciului Găsire</strong><br/>Urmărim dacă serviciul de localizare se oprește din cauza consumului de memorie în utilizarea de zi cu zi.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#mbp-053">Fișa problemei</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Sincronizarea mesajelor</strong><br/>Verificăm dacă mesajele șterse pe un dispozitiv dispar și de pe celelalte dispozitive conectate la iCloud.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#mbp-078">Fișa problemei</a></sub></td>
<td width="50%" valign="top"><strong>Selectarea uneltelor în Xcode</strong><br/>Fereastra de configurări refuză schimbarea când verifică semnătura aplicației. Din Terminal putem face selecția.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.ro.md">Vezi rezultatele</a> · <a href="#mbp-083">Fișa problemei</a></sub></td>
</tr>
</table>

Mai urmărim [protecția aplicațiilor](#mbp-085), [pornirea după actualizări](#mbp-072) și [afișarea obiectelor 3D](#mbp-055).

