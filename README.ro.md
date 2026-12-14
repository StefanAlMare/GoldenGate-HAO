<div align="center">


<img src="golden-gate/images/project/hero-ro.svg" width="1200" alt="Golden Gate — HAO" />


**Un proiect independent de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao).**


[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Cum construiești sursele](golden-gate/BUILD-GUIDE.ro.md)

</div>


## Două calculatoare. O singură arhitectură.

**O a doua viață pentru calculatoarele Intel.** Golden Gate urmărește să facă utilizabil macOS modern pe hardware care nu mai este acceptat oficial. Nu ne oprim la pornirea sistemului: testăm aplicațiile, grafica, comunicațiile și folosirea zilnică, pe calculatoare reale.

Proiectul dezvoltă compatibilitatea peste HAO, cu macOS, OCLP și PSP originale ca intrări protejate. Soluțiile sunt organizate pe profiluri hardware, pentru a putea construi, actualiza și repara sistemul în mod reproductibil.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBookPro9,1 — Apple original (2012)</strong><br/>Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/><strong>AirDrop, FaceTime și grafica accelerată</strong><br/>S12 acceptat: 81/0/0. În S14, video și sunet în ambele sensuri; latența apelurilor rămâne de rezolvat.<br/><br/>78 poziții în registru · 56 rețete contabilizate local.<br/><br/><a href="#mbp">Vezi ce funcționează pe MacBook Pro →</a><br/><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultate verificate și limite</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300 — Hackintosh</strong><br/>ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti<br/><br/><strong>HAO actualizat, NTFS și Xcode</strong><br/>Noua fundație Penryn rulează. Indicatorul camerei funcționează corect; Vremea pornește, NTFS este montat citire-scriere pe volumul testat, iar Xcode 27.2 se deschide.<br/><br/>89 poziții în registru · acceptanța integrală R348 deschisă.<br/><br/><a href="#core">Vezi ce funcționează pe Core 2 →</a><br/><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultate verificate și limite</a></td>
</tr>
</table>

**Actualizat: 14 decembrie 2026.** Ambele platforme rulează Golden 27.2.1 (26B131). Numerele de mai sus descriu registrele și probele, nu un procent de compatibilitate. O funcție probată nu înseamnă că întreaga instalație este acceptată.

[Surse, dovezi și instrucțiuni](#construieste) · [Ce mai trebuie rezolvat pe MacBook Pro](#mbp-next) · [Ce mai trebuie rezolvat pe Core 2](#core-next)

🟢 Confirmat în domeniul indicat · 🟡 Candidat, observație sau verificare restantă · 🔴 Deschis · 🔵 Calificat, neinstalat · ⚪ Istoric, limitare sau decizie.


---


<a name="mbp"></a>


## MacBookPro9,1 — Apple original

**Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**Ce funcționează:** în S12 au fost confirmate AirDrop cu descoperire unică și transferuri în ambele sensuri, Vremea cu hărți și fundal animat, Control Center, Finder, Preview și probele Metal pe ambele GPU-uri. S14 a adăugat confirmarea apelurilor FaceTime video cu imagine și sunet în ambele sensuri, precum și sunetul la apelul mobil de probă.

**Starea actuală:** S12 rămâne referința acceptată (81 PASS / 0 FAIL / 0 NOT_VERIFIED). S14 este instalat, dar are 44 PASS / 2 FAIL / 0 NOT_VERIFIED: ambele eșecuri sunt întârzieri ale apelurilor. Lipsa calificării HEVC nu anulează rezultatul video observat.

**Direcția următoare:** stabilizăm apelurile și restul funcțiilor, apoi actualizăm OCLP, PSP și HAO într-o etapă distinctă, înainte de migrarea pe SSD-ul intern.

[Profil hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [Stare S12–S14](golden-gate/build-e/s14-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/build-e/s14-source/BUILD.ro.md) · [Registru complet](golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json)

### Evoluția dezvoltării

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>Primul desktop</strong><br/>Pornire și configurare inițială; demonstrație pe MacBook Pro real.<br/><br/><a href="golden-gate/ISTORIC-A-B.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Interfață utilizabilă</strong><br/>Experimente cu două GPU-uri, Finder, Dock și baterie; păstrate ca istoric.<br/><br/><a href="golden-gate/REGISTRU-TEHNIC-B.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Mediu de dezvoltare</strong><br/>Clang, LTO, Xcode și MacPorts; harta mare și fundalul Weather.<br/><br/><a href="golden-gate/build-c/README.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Cercetare grafică</strong><br/>Lowering Kepler și AIR; rezultate algoritmice, nu payload modificat redistribuit.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Fundație curată, desktop și Metal</strong><br/>Login, pictograme, Control Center și provider grafic; testare diferențială.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Consolidarea desktopului</strong><br/>S10 acceptat 68/0/0; S11 instalat, fără acceptanță integrală. Proba log stream trece după restart.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop recuperat</strong><br/>O singură identitate la descoperire, transferuri în ambele sensuri și 81/0/0 în acceptanță.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>FaceTime și apeluri</strong><br/>S13 nereușit, urmat de S14: video și sunet în apeluri reale; latența rămâne prioritară.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
</table>


### Problemele, în ordine crescătoare

Căsuțele păstrează cronologic problemele, mecanismele și rezultatele, fără renumerotare. Verifică etapa indicată: o reparație istorică nu este automat calificată pe noua fundație. Deschide detaliile pentru surse și dovezi.

<details>
<summary><strong>001–024 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>001 — Linker și LTO</strong><br/><strong>🟢 Închis</strong><br/><br/>Politica DYLD a proceselor rutate a fost reconciliată; LTO ARM64 autentic a trecut proba fizică R3.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>002 — Politica DYLD pentru aplicații traduse</strong><br/><strong>🟢 Închis</strong><br/><br/>ROUTED-DYLD r2 a restabilit comportamentul nativ în probele de securitate delimitate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>003 — Control Center se închidea</strong><br/><strong>🟢 Închis</strong><br/><br/>Definițiile ABI SwiftUI corectează reprezentarea Optional între ARM și Intel; comenzile au funcționat în probe.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>004 — Slidere și pictograme inversate</strong><br/><strong>🟢 Închis</strong><br/><br/>Extensia rezultatului îngust SkyLight corectează direcția RTL; acceptare fizică 8 decembrie, registru reconciliat ulterior.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>005 — Indicatorul Vremea cădea</strong><br/><strong>🟢 Închis</strong><br/><br/>Definițiile WeatherKit STACKPACK repară argumentele înguste pe stiva ARM; accesul la meniu a fost confirmat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>006 — Vremea nu pornea</strong><br/><strong>🟢 Închis</strong><br/><br/>Aceeași familie STACKPACK corectează frontiera ABI; aplicația pornește și rămâne funcțională.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>007 — Cădere la fundalul animat</strong><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea contractului Metal legacy Weather a recuperat fundalul; regresia ulterioară este tratată separat la 060.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>008 — Căderea hărții mici</strong><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea Metal Weather a recuperat miniatura în proba R3; precipitațiile sunt urmărite separat la 061.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>009 — xcodebuild nu rezolvă SwiftPM</strong><br/><strong>⚪ Amânat</strong><br/><br/>Limitarea rămâne documentată; reluare după snapshotul final și mutarea pe SSD.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>010 — Calea executabilului din NSBundle</strong><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Procesele rutate pot raporta executabilul HAO; limitare acceptată, fără patch nou.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>011 — SwiftPM build/test fără ocolire</strong><br/><strong>⚪ Amânat</strong><br/><br/>Fluxul complet rămâne amânat prin decizia din 11 decembrie; nu se confundă cu compilarea Xcode funcțională.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>012 — Overlay-ul tastelor Fn</strong><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul a fost verificat împreună cu Control Center; nu este necesar un patch separat MenuBarAgent.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>013 — Indicatorul aplicațiilor active din Dock</strong><br/><strong>🟢 Închis</strong><br/><br/>Corectarea rezultatului boolean SkyLight a recuperat indicatorii și Cmd+Tab în probele fizice.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>014 — Indicatorul Wi-Fi/Ethernet</strong><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportamentul interfeței cu Ethernet primar este nativ; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>015 — Pictograme goale după restart</strong><br/><strong>🟢 Închis</strong><br/><br/>Ordinea de inițializare Intel/Kepler și lowering-ul au fost reconciliate prin K1c; restart și cold boot confirmate.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>016 — Accelerare Metal pe GT 650M</strong><br/><strong>🟢 Închis</strong><br/><br/>Activarea prin identitate a lowering-ului și framebufferului Kepler a trecut probele de atașamente/glyphs.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>017 — Arhive binare Metal incompatibile</strong><br/><strong>🟢 Închis</strong><br/><br/>Garda de compatibilitate tratează contractul sliceIDForDevice pe GPU-urile legacy; verificări delimitate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>018 — Bara de meniu foarte lentă</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Memorarea metadatelor Swift din upstream a redus latența; patch-urile locale redundante au fost retrase.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>019 — xcrun nu funcționa</strong><br/><strong>🟢 Închis</strong><br/><br/>Frontierele tipizate xcrun și dyld_get_image_versions sunt adaptate în runtime.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>020 — Lansarea Xcode și compilarea GUI</strong><br/><strong>🟢 Închis</strong><br/><br/>Integrarea toolchain-ului și lansatorului a permis Locations și Command+B; matricea de compilare este documentată.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>021 — Boot loop cu set complet IF</strong><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Perechile de thunk-uri lipsă duc la abort; se instalează setul minim necesar, nu întregul inventar IF.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>022 — Finder și IconServices</strong><br/><strong>🟢 Închis</strong><br/><br/>Definițiile HAOIF corectează rezultatul îngust al identității root; listenerul agentului a funcționat în domeniul verificat.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>023 — Dialogurile SecurityAgent</strong><br/><strong>🟡 În observare</strong><br/><br/>Dialogul de parolă este funcțional; noua compilare Metal specifică nu a fost observată în fereastra de test.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>024 — Safari Configurări se închidea</strong><br/><strong>🟢 Închis</strong><br/><br/>Providerul Metal corect în cache (R5B) a eliminat căderea; test fizic Safari Configurări acceptat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>025 — Camera reseta WindowServer</strong><br/><strong>🟢 Închis</strong><br/><br/>Garda QuartzCore/WindowServer tratează frontiera filtrului; Photo Booth și FaceTime au fost probate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>026 — Meniul Partajează gol</strong><br/><strong>🟢 Închis</strong><br/><br/>AGGSPI-ORDER corectează ordinea frontierei native; meniul Partajează a fost recuperat fizic.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>027 — Căderi nsurlsessiond</strong><br/><strong>🟢 Închis</strong><br/><br/>Regula comună pentru importurile nerezolvate acoperă și legarea leneșă; a doua pornire a confirmat stabilitatea delimitată.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>028 — Serviciul camerei cădea</strong><br/><strong>🟢 Închis</strong><br/><br/>Garda cheilor GL/TSD și integrarea providerului au fost acceptate fizic în S3.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>029 — Python CLT nu pornea</strong><br/><strong>🟢 Închis</strong><br/><br/>Politica de pornire și preferința arhitecturii au fost corectate; Python CLT funcțional în inventarul S3.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>030 — Diagnostice Python dyld_stub_binder</strong><br/><strong>🟢 Închis</strong><br/><br/>Inventarul S3 nu mai arată mesajele anterioare; nu se promovează separat un candidat neinstalat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>031 — Reconcilierea runtime-ului upstream</strong><br/><strong>🟢 Închis</strong><br/><br/>Baza e0422273 a fost integrată păstrând deltele proprii și acceptată fizic în R3.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>032 — Preview și CoreUSDEdit</strong><br/><strong>⚪ Limitare acceptată</strong><br/><br/>L1 a reparat frontiera HAO pentru încărcare; limita Placement Heap a GT 650M rămâne.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>033 — Cădere la schimbarea straturilor Vremea</strong><br/><strong>🟢 Închis</strong><br/><br/>Protecțiile texturilor și depth/stencil au permis schimbarea stratului și revenirea din harta mare.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>034 — FaceTime video și audio</strong><br/><strong>🟢 Confirmat în apeluri reale</strong><br/><br/>S14: imagine și sunet în ambele sensuri, inclusiv sunet la apelul mobil. Compatibilizarea negocierii video păstrează calitatea observată; HEVC nu este calificat, iar întârzierea rămâne la 076.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>035 — Pâlpâirea transparențelor NVIDIA</strong><br/><strong>🟢 Închis</strong><br/><br/>BUFCOH tratează coerența bufferelor pe GPU discret; testul fizic R4 a trecut în intervalul observat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>036 — sharingd și valorile Swift Error</strong><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile frontierei Swift au fost integrate progresiv; transferurile S10 în ambele sensuri sunt martorul funcțional.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>037 — Montare FAT, exFAT, NTFS</strong><br/><strong>🟢 Închis</strong><br/><br/>Rutare FAT/exFAT prin drivere native și guard NTFS; citire/scriere acceptate, fără a pretinde acoperirea tuturor configurațiilor.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>037B — Montarea partiției EFI</strong><br/><strong>🟢 Închis</strong><br/><br/>Rutarea sistemului de fișiere FAT a recuperat montarea în testul fizic; nu implică scrieri EFI autorizate.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>038 — Resetarea Control Center</strong><br/><strong>⚪ Închis fără patch</strong><br/><br/>Verificarea XPC a confirmat resetarea panoului nativ, nu a simbolurilor din bara de meniu.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>039 — Trimiterea AirDrop</strong><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile ABI și runtime au permis transferul; în S10 ambele sensuri au avut digesturi concordante.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>040 — NTFS și încărcarea componentelor terțe</strong><br/><strong>🟢 Închis</strong><br/><br/>Montarea BOOTCAMP read-write este confirmată prin integrarea autorizată macFUSE/ntfs-3g; nu echivalează cu AuxKC universal.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>041 — Rezervele motorului de instalare</strong><br/><strong>⚪ Regulă de lucru</strong><br/><br/>Cerințe de preflight, țintă dinamică și revenire; regulă de inginerie, nu defect de utilizare.<br/><br/><sub><a href="golden-gate/installer/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>042 — Pipeline intern GeForce</strong><br/><strong>🟡 În observare</strong><br/><br/>Semnătura layouts nu a mai apărut în intervalul urmărit; se redeschide numai la regresie.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>043 — Indicatorul verde al camerei rămânea</strong><br/><strong>🟢 Închis</strong><br/><br/>Integrarea camerei și garda GL/TSD au permis dispariția indicatorului după închiderea aplicației în S3.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>044 — HDMI prin hub Thunderbolt</strong><br/><strong>⚪ Amânat</strong><br/><br/>Adaptorul direct funcționează; hubul rămâne amânat până după migrarea pe SSD.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>045 — Prima lansare foarte lentă</strong><br/><strong>🟡 În investigație</strong><br/><br/>Măsurătorile S14 nu arată un câștig clar de pornire datorat AOT. Cercetarea continuă la 076 și 077, fără a declara o accelerare nedemonstrată.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>046 — Bucla de căderi Spotlight</strong><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Frontiera ObjC nativă a fost completată; hybridsearchd rămâne dezactivat prin decizie operațională.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>047 — Diferența amprentei EFI</strong><br/><strong>⚪ Predat separat</strong><br/><br/>Verificarea provenienței aparține proprietarului și coordonatorului; fără modificare EFI din partea agentului.<br/><br/><sub><a href="golden-gate/governance/ARCHITECTURE.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>048 — Pictograme desktop suprapuse</strong><br/><strong>⚪ Închis fără patch</strong><br/><br/>Comportament Finder tratat fără patch; ocolirea manuală este documentată, nu automatizată.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>049 — Simbol interzis la uneltele Xcode</strong><br/><strong>🟢 Închis</strong><br/><br/>Stratul de asociere LaunchServices și felii de lansare a recuperat icoanele în domeniul probat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>050 — Regresia icoanelor, widgeturilor și Safari</strong><br/><strong>🟢 Închis</strong><br/><br/>Providerul duplicat de pe disc a fost retras; ruta unică în cache R5B a recuperat interfața.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>051 — Regresia fundalului și camerei R6C</strong><br/><strong>🟢 Închis</strong><br/><br/>R6E a eliminat redirecționările WithObserver problematice; fundalul și camera au fost confirmate.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>052 — Căderi repetate MTLCompilerService</strong><br/><strong>🟢 Închis</strong><br/><br/>Garda de compilare este acceptată din S3; rapoartele S9/S10 nu au înregistrat căderi în intervalul probat.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>053 — Memoria Find My și HAO</strong><br/><strong>🔴 Deschis</strong><br/><br/>În S12, Find My a pornit; agentul său a avut 13 opriri de la boot, dintre care una după pregătirea AOT. Se investighează alocările reale, fără relaxarea limitelor de memorie.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/ISS-053-DIFFERENTIAL.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>054 — Rețea lipsea din Finder</strong><br/><strong>🟢 Închis</strong><br/><br/>Intrarea Rețea a reapărut și a fost confirmată în probele fizice; fără patch dedicat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>055 — Încărcarea dinamică USDZ</strong><br/><strong>⚪ Amânat</strong><br/><br/>Investigația suplimentară este amânată; păstrăm reparația HAO L1 și delimitarea hardware.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>056 — Căderi sharingd la recepție</strong><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile Swift și runtime sunt păstrate; recepția și trimiterea au trecut în S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>057 — Decodificarea jurnalului</strong><br/><strong>🔴 Parțial rezolvat</strong><br/><br/>La restartul S11, mesajele adaptorului au fost lizibile, dar jurnalul general a avut 551 mesaje ilizibile din 269.970. Nu confundăm aceasta cu proba reușită log stream (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>058 — Mesaje Metal nedorite în stderr</strong><br/><strong>🟢 Închis</strong><br/><br/>DIAG-QUIET separă diagnosticul de ieșirea normală; integrarea S3 a fost acceptată.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>059 — sudo prin conexiunea SSH comună</strong><br/><strong>⚪ Regulă de lucru</strong><br/><br/>Scripturile folosesc ruta de autorizare stabilită; regulă de lucru, fără patch HAO.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>060 — Fundalul dinamic Vremea lipsea</strong><br/><strong>🟢 Închis</strong><br/><br/>AIR amplification în S4 a recuperat fundalul animat și fluid în testul fizic raportat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>061 — Mini-harta fără precipitații</strong><br/><strong>🟢 Închis</strong><br/><br/>Adaptarea ASTC/Metal a fost acceptată fizic pe S5; Weather este funcțional în domeniul MBP calificat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>062 — symptomsd cădea în buclă</strong><br/><strong>🟢 Închis</strong><br/><br/>Stratul comun ObjC completează selectorul lipsă al profilului Wi-Fi; rezultatul S4 este consemnat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>063 — Căderi logd_reporter</strong><br/><strong>🟡 În observare</strong><br/><br/>Bonul S11 a consemnat o cădere de la instalare și zero după restart. S12 nu a raportat căderi în intervalul testat. Cauza și comportamentul pe termen lung rămân de verificat.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>064 — Xcode apărea de două ori în Dock</strong><br/><strong>🟢 Închis</strong><br/><br/>Relocarea reversibilă a aplicației reale și legăturilor a eliminat dublura.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>065 — Surse și documente restante</strong><br/><strong>⚪ Predat separat</strong><br/><br/>SOURCE-CLOSURE este registrul unic; recuperarea revine coordonatorului și Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>066 — Panica IOHIDFamily</strong><br/><strong>⚪ Observație închisă</strong><br/><br/>La restartul S11 nu au fost consemnate panici noi de la S5. Nu se declară o reparație nouă; investigația se redeschide la reapariție.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>067 — Valori Swift contaminate de cuvinte de plan</strong><br/><strong>🟢 Închis</strong><br/><br/>Reconcilierea L6 și testul S8 au închis simptomul în domeniul urmărit; păstrăm gardele utile.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>068 — Dublura AirDrop calculator/persoană</strong><br/><strong>🟢 Închis în S12</strong><br/><br/>SWIFT-ACFUNCS completează în HAO înregistrarea funcțiilor Swift accesibile. MacBook-ul a apărut o singură dată pe iMac și iPhone, iar fișierele transferate în ambele sensuri au avut digest identic.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>069 — MPS pe Kepler GT 650M</strong><br/><strong>🟢 Confirmat în S12</strong><br/><br/>Adaptarea AIR-I16 preluată din cercetarea Core2 a trecut din nou probele MPS pe ambele GPU-uri: 10/10; șase funcții legalizate, zero refuzuri.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>070 — Meniurile Finder se blocau</strong><br/><strong>🟢 Confirmat în S12</strong><br/><br/>Garda sistemică închide sesiunile de meniu rămase blocate fără să afecteze meniurile normale. În S12 a intervenit o dată; nicio sesiune nu a rămas blocată.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>071 — log stream cade la primul mesaj</strong><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>MAINSTACK-KEEP: log stream a funcționat 12 secunde după restartul S11 (1.807 mesaje cu dată) și din nou în S12. Decodificarea integrală a jurnalului este o problemă separată (057).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>072 — Legarea rigidă EFI–KC</strong><br/><strong>🔴 Deschis</strong><br/><br/>DYN a pornit pe Core 2, apoi a fost retras; MBP așteaptă mandat separat și calificare proprie.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>073–077 · 5 înregistrări · Ultimele progrese</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>073 — Accesul aplicațiilor la cache-urile AOT</strong><br/><strong>🟢 Acces confirmat în S14</strong><br/><br/>Cele 958 de cache-uri ale generației L10 sunt disponibile pe System. Proba S14 a înregistrat zero refuzuri de acces; această reparație nu dovedește o reducere a latenței.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/E-S14-AOT/aot/GG-S14-AOT-manifest-791127ab.txt">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>074 — Compatibilitatea stratului sandbox</strong><br/><strong>🔴 Cercetare</strong><br/><br/>Stratul de compatibilitate Tahoe diferă de cel Golden. Se cercetează efectele asupra serviciilor și aplicațiilor, păstrând autorizarea și izolarea normale.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>075 — Deblocarea cu Apple Watch</strong><br/><strong>🔴 Deschis</strong><br/><br/>Funcția nu este încă verificată pe acest MacBook. Există o sondă pregătită și o referință externă X299; nicio soluție nu a fost validată aici.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>076 — Apelurile apar cu întârziere</strong><br/><strong>🔴 Prioritatea 1</strong><br/><br/>În S14, apelurile s-au afișat cu 15,0 s întârziere pentru FaceTime și 30,2 s pentru mobil. Urmărim pornirea aplicației și notificările; niciun apel nu trebuie pierdut.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>077 — Căutarea conformanțelor Swift</strong><br/><strong>🔴 În studiu</strong><br/><br/>Analiza statică identifică o posibilă cale de optimizare a runtime-ului Swift. Corectitudinea conformanțelor trebuie păstrată; câștigul nu este încă măsurat.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/G-ISS077/conf_index.py">Sursă / detalii</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Registru</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### Următoarele căsuțe de închis

<table>
<tr>
<td width="50%" valign="top"><strong>076 — Apelurile apar cu întârziere</strong><br/><strong>🔴 Prioritatea 1</strong><br/><br/>În S14, apelurile s-au afișat cu 15,0 s întârziere pentru FaceTime și 30,2 s pentru mobil. Urmărim pornirea aplicației și notificările; niciun apel nu trebuie pierdut.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>077 — Căutarea conformanțelor Swift</strong><br/><strong>🔴 În studiu</strong><br/><br/>Analiza statică identifică o posibilă cale de optimizare a runtime-ului Swift. Corectitudinea conformanțelor trebuie păstrată; câștigul nu este încă măsurat.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/G-ISS077/conf_index.py">Sursă / detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>075 — Deblocarea cu Apple Watch</strong><br/><strong>🔴 Deschis</strong><br/><br/>Funcția nu este încă verificată pe acest MacBook. Există o sondă pregătită și o referință externă X299; nicio soluție nu a fost validată aici.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>053 — Memoria Find My și HAO</strong><br/><strong>🔴 Deschis</strong><br/><br/>În S12, Find My a pornit; agentul său a avut 13 opriri de la boot, dintre care una după pregătirea AOT. Se investighează alocările reale, fără relaxarea limitelor de memorie.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/ISS-053-DIFFERENTIAL.json">Sursă / detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>057 — Decodificarea jurnalului</strong><br/><strong>🔴 Parțial rezolvat</strong><br/><br/>La restartul S11, mesajele adaptorului au fost lizibile, dar jurnalul general a avut 551 mesaje ilizibile din 269.970. Nu confundăm aceasta cu proba reușită log stream (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a></sub></td>
<td width="50%" valign="top"><strong>063 — Căderi logd_reporter</strong><br/><strong>🟡 În observare</strong><br/><br/>Bonul S11 a consemnat o cădere de la instalare și zero după restart. S12 nu a raportat căderi în intervalul testat. Cauza și comportamentul pe termen lung rămân de verificat.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Sursă / detalii</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>074 — Compatibilitatea stratului sandbox</strong><br/><strong>🔴 Cercetare</strong><br/><br/>Stratul de compatibilitate Tahoe diferă de cel Golden. Se cercetează efectele asupra serviciilor și aplicațiilor, păstrând autorizarea și izolarea normale.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>072 — Actualizarea dinamică a fundației</strong><br/><strong>🔴 Deschis</strong><br/><br/>Mecanismul de actualizare și revenire trebuie calificat pe această platformă, fără intervenții EFI automate.<br/><br/><a href="#mbp-072">Detalii</a></td>
</tr>
</table>

Obiectiv: notificarea și soneria fără întârziere inutilă, fără apeluri pierdute și fără degradarea imaginii. Actualizarea fundației este o etapă ulterioară, nu un rezultat deja obținut.

Noile probleme primesc ID-uri noi; nu renumerotăm sau ștergem istoricul.


---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**Ce funcționează acum:** fundația HAO a fost actualizată și adaptată procesorului Penryn. K1v recuperează pornirea aplicației Vremea (10/10 în proba ASTC), iar indicatorul camerei se stinge normal după FaceTime și Photo Booth. NTFS este montat citire-scriere pe volumul Windows testat. MacPorts minim și uneltele de dezvoltare native sunt funcționale; Xcode 27.2 pornește.

**Starea actuală:** R348 / R6.28, C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați. Din PSP 2.0.10 a fost integrat GeForceAIRPlugin, singurul fișier Kepler cu schimbare de cod în comparația celor 134 de fișiere. Celelalte 133 păstrează octeții PSP 2.0.9. Adaptările HAO pentru Penryn rămân necesare. Calificarea integrală, reproducerea binară independentă și revenirea fizică sunt deschise.

**Rezultate măsurate:** 10/10 ASTC, 7/0 toolchain nativ, bridge și 23/23 comenzi unit x86_64; suita AOT are 112 PASS și un eșec rămas necalificat. Testele care cer alt mediu de execuție nu sunt declarate PASS. Aceste rezultate au domenii distincte.

**Direcția următoare:** FAT/exFAT, Safari, Terminal și Elemente de login, finalizarea Xcode și xcrun, apoi bibliotecile Metal Kepler pentru fundalul dinamic și mini-harta Vremii. Păstrăm rezultatele confirmate fără a suprapune preventiv reparații.

[Profil hardware](golden-gate/core2/r10-source/R6.28-PROFILE.json) · [Stare R348](golden-gate/core2/r10-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/core2/r10-source/BUILD.ro.md) · [Registru complet](golden-gate/core2/r10-source/R348-PUBLIC-STATE.json) · [Calificare runtime](golden-gate/core2/r10-source/RUNTIME-QUALIFICATION.json) · [Diferențial PSP](golden-gate/core2/r10-source/PSP-DIFFERENTIAL.json)

### Evoluția dezvoltării

<table>
<tr>
<td width="50%" valign="top"><sub>08–09.12.2026 · P1–P9</sub><br/><strong>Fundația Penryn</strong><br/>Profil CPU, JIT, SIMD, AOT și atomicitate; 58/58 sub Tahoe.<br/><br/><a href="golden-gate/core2/CHRONOLOGY.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>09.12.2026 · E0</sub><br/><strong>Primul Golden pe P5Q</strong><br/>Boot pe partiția dedicată, login, desktop, USB 2 și Tahoe păstrat.<br/><br/><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>09–10.12.2026 · R4–R6</sub><br/><strong>Stocare, Safari și JSC</strong><br/>Wi-Fi cu SimpleBCM, NTFS read-write, JIT fără AVX și provider Metal.<br/><br/><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>10–11.12.2026 · R6G / R6H-S4</sub><br/><strong>Toolchain și runtime</strong><br/>R6G 14/0; C2-L6 ulterior calificat 29/0/2 INFO, în domeniul Swift izolat.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>11.12.2026 · K1j / AWDL</sub><br/><strong>MPS Kepler și descoperire</strong><br/>AIR-I16 și recuperarea AWDL demonstrate; transferurile AirDrop distincte.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>12.12.2026 · R255–R271</sub><br/><strong>Cercetarea mini-hărții</strong><br/>Linia experimentală R6H este oprită în favoarea unei fundații noi; investigația mini-hărții rămâne deschisă.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>12–13.12.2026 · C2N-A / B</sub><br/><strong>Reconstrucție pentru NVIDIA</strong><br/>Selecție OCLP Kepler și HAO adaptat Penryn, fără ramurile Intel GPU. Instalare calificată virtual; primul login fizic reușit.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · R2</sub><br/><strong>Desktop stabil și cameră</strong><br/>BUFCOH, WindowServer, Control Center, camera și compatibilitățile de fundal au rezultate delimitate; acceptanța integrală rămâne deschisă.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Noua fundație HAO/Penryn</strong><br/>Runtime actualizat, selecție Kepler PSP 2.0.10 și K1v instalate. Indicatorul camerei recuperat.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.ro.md">Cronologie și dovezi</a></td>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Stocare și mediu de dezvoltare</strong><br/>NTFS citire-scriere, MacPorts minim, toolchain nativ 7/0 și Xcode 27.2 pornit. Restul integrării rămâne în lucru.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
</table>


### Problemele, în ordine crescătoare

Căsuțele păstrează cronologic problemele, mecanismele și rezultatele, fără renumerotare. Verifică etapa indicată: o reparație istorică nu este automat calificată pe noua fundație. Deschide detaliile pentru surse și dovezi.

<details>
<summary><strong>001–023 · 23 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>001 — Runtime-ul refuza procesorul Penryn</strong><br/><strong>🟢 Închis</strong><br/><br/>Profilul CPU Penryn acceptă capabilitățile reale, fără a declara AVX, SSE4.2 sau POPCNT inexistente; P1 trecut pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-002"></a><strong>002 — JIT emitea CRC32C incompatibil</strong><br/><strong>🟢 Închis</strong><br/><br/>Gardă ISA și rutare către implementarea compatibilă; calificare P2/P3 pe hardware.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-003"></a><strong>003 — Comparații PCMPGTQ incompatibile</strong><br/><strong>🟢 Închis</strong><br/><br/>Emițătorul respectă profilul CPU și evită SSE4.2; lowering-ul optimizat apare separat la 019.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-004"></a><strong>004 — Atomicitate incorectă la 16 octeți</strong><br/><strong>🟢 Închis</strong><br/><br/>Perechile de registre folosesc CMPXCHG16B și probe de atomicitate; calificare P1/P2.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-005"></a><strong>005 — Cache AOT fără identitatea CPU completă</strong><br/><strong>🟢 Închis</strong><br/><br/>Cache-urile incompatibile sunt refuzate; formatul dependent de profil este documentat.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-006"></a><strong>006 — libhao compilat pentru x86-64-v2</strong><br/><strong>🟢 Închis</strong><br/><br/>Compilarea pentru Penryn și verificarea ISA au permis execuția runtime-ului pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-007"></a><strong>007 — Compatibilitatea componentelor native</strong><br/><strong>🟢 Închis</strong><br/><br/>Inventarierea a separat componentele compatibile de libhao care necesita adaptare; P9 a calificat runtime-ul.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-008"></a><strong>008 — SDK modern fără legare Intel</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Shim SDK 26.5 pentru laborator; nu se declară un SDK universal de release.<br/><br/><sub><a href="golden-gate/core2/BUILD.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-009"></a><strong>009 — Reziduuri ale colectorului de probe</strong><br/><strong>🟢 Închis</strong><br/><br/>Curățarea controlată a rapoartelor proprii a trecut proba R2; nu este patch de sistem.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-010"></a><strong>010 — Reutilizarea integrală Kepler pe GK110B</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Calificarea generală R4 nu este închisă; păstrăm numai funcțiile demonstrate separat, inclusiv AIR-I16.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-011"></a><strong>011 — Alegerea donorului Tahoe</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Decizia de asamblare a stabilit donorul 25G342; Tahoe de lucru al P5Q rămâne separat.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-012"></a><strong>012 — HaoExec și kernelul Darwin 27</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Cazurile MouSSE/telemetrap nu sunt integral calificate; nu există simptom vizibil nou în R265.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-013"></a><strong>013 — Citirea atomică a paginilor read-only</strong><br/><strong>🟢 Închis</strong><br/><br/>Calea de recuperare a faultului tratează citirea paginii; P2 a verificat interpretorul și JIT.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-014"></a><strong>014 — Regresia LDP/LDXP read-only</strong><br/><strong>🟢 Închis</strong><br/><br/>Defectul latent P1 a fost reprodus și remediat în P2, cu martor pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-015"></a><strong>015 — Riscuri reziduale la citiri de 16 octeți</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Statisticile și cazurile de remapare sunt documentate; verificare suplimentară de laborator, nu defect vizibil.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-016"></a><strong>016 — Perechi LDP/STP lente în JIT</strong><br/><strong>🟢 Închis</strong><br/><br/>Emisie compatibilă optimizată; fib 90,7 → 23,6 ms și copiere 239 → 95 ms în P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-017"></a><strong>017 — Gardă ISA incompletă</strong><br/><strong>🟢 Închis</strong><br/><br/>Regula este centralizată în emițător; P3 a raportat zero emisii negardate în probe.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-018"></a><strong>018 — Oracol AOT presupunea x86-64-v2</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Martorul Penryn verifică comportamentul intenționat al fallback-ului CRC32C; P5 acceptat.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-019"></a><strong>019 — Lowering-uri SIMD lente</strong><br/><strong>🟢 Închis</strong><br/><br/>Comparațiile compatibile SSE2 reduc rutările către interpretor de la 56.824 la 1.028 în P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-020"></a><strong>020 — Rapoarte de crash generate de teste intenționate</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Testul fatal după fork a fost tratat în colector; P4 cere zero reziduuri proprii.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-021"></a><strong>021 — Statistici citite în afara snapshotului</strong><br/><strong>🟢 Închis</strong><br/><br/>Comutatorul de diagnostic este citit odată cu opțiunile de pornire; P5 a verificat contractul.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-022"></a><strong>022 — ABI xbuf cu profile amestecate</strong><br/><strong>🟢 Închis</strong><br/><br/>Interfața diferențiază profilul Penryn pentru a preveni legarea incompatibilă; calificare P5.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-023"></a><strong>023 — Căi temporare necanonice</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Normalizarea căilor a recuperat proba de politică AOT P5.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>024–047 · 24 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-024"></a><strong>024 — Test AOT setgid</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Eșec de laborator observat și pe referința Ivy; nu este atribuit automat Penryn.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-025"></a><strong>025 — Cazuri upstream Objective-C</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Cazul blocks2 a fost corectat prin varsniff; rămâne proba cu biblioteca slabă lipsă.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-026"></a><strong>026 — Oracol Objective-C diferit pe iMac</strong><br/><strong>🟢 Închis</strong><br/><br/>Decodorul varsniff recunoaște prologul VEX; P6 a fost reevaluat ca trecut pe Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-027"></a><strong>027 — Costul atomicității pe stivă</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Optimizare opțională, fără slăbirea atomicității; numai dacă aplicațiile reale justifică investigația.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-028"></a><strong>028 — Runtime Golden construit pentru Ivy</strong><br/><strong>🟢 Închis</strong><br/><br/>Profilul Penryn a fost integrat și P9 a obținut 58/58 sub Tahoe; nu este o probă Golden integrală.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-029"></a><strong>029 — Donorul Tahoe complet indisponibil</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Asamblarea E0 folosește donorul și KDK documentate; dependențele externe se obțin autorizat.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-030"></a><strong>030 — Coexistență Golden și Tahoe în OpenCore</strong><br/><strong>⚪ Închis / etapă istorică</strong><br/><br/>Topologia pe același disc și pornirea prin același OpenCore sunt confirmate; EFI rămâne la proprietar.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>031 — Compresie Zlib fără AVX</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Încărcarea sub kernelul Golden rămâne de calificat; nicio intervenție preventivă.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>032 — Amprentarea EFI inconsistentă în installer</strong><br/><strong>🟢 Închis</strong><br/><br/>Verificările folosesc același format de citire; mecanism de audit, nu modificare EFI.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>033 — USB 2 bloca pornirea</strong><br/><strong>🟢 Închis</strong><br/><br/>Corecția de alocare DMA prin OpenCore a fost aplicată de proprietar; USB 2 confirmat pe P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-034"></a><strong>034 — Procesele non-root nu încărcau HAO</strong><br/><strong>🟢 Închis</strong><br/><br/>Permisiunile directoarelor au fost corectate; erorile de acces nu au reapărut în proba de boot.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-035"></a><strong>035 — WindowServer nu inițializa Metal</strong><br/><strong>🟢 Închis</strong><br/><br/>Ingress-ul și carrier-ul Metal au fost reconciliate; semnătura layouts a dispărut din proba de pornire.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-036"></a><strong>036 — Watchdog WindowServer înainte de login</strong><br/><strong>🟢 Închis</strong><br/><br/>Planificatorul Metal clasic a recuperat login-ul; calificarea grafică se face separat.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-037"></a><strong>037 — Wi-Fi nefuncțional</strong><br/><strong>🟢 Închis</strong><br/><br/>Conexiune recuperată cu SimpleBCM (laobamac); implementarea restricționată nu se redistribuie.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-038"></a><strong>038 — Montare NTFS și exFAT</strong><br/><strong>🟡 Recuperare parțială R10</strong><br/><br/>Reparațiile istorice de stocare au necesitat reintegrare după C2N-B. NTFS este din nou montat citire-scriere pe volumul testat; FAT/exFAT așteaptă proba fizică (089).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>039 — JIT JavaScriptCore emitea AVX</strong><br/><strong>🟡 Confirmare delimitată R2</strong><br/><br/>Adaptarea Penryn respectă capabilitățile CPU. Reinstalată în R2: zero rapoarte softwareupdated în fereastra măsurată; execuția completă a nivelurilor JIT rămâne de calificat (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>040 — Servicii de fundal și Find My</strong><br/><strong>🔴 Deschis</strong><br/><br/>CoreWiFi și CoreSpotlight au rezultate favorabile delimitate în R2. hybridsearchd și searchpartyd încă au căderi; Find My rămâne în cercetare la 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>041 — Safari Configurări se închidea</strong><br/><strong>🔴 Deschis</strong><br/><br/>Simptomul persistă după actualizarea fundației. Garda arhivelor Metal este pregătită, dar încă neinstalată (080).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>042 — Terminal se bloca la deschidere</strong><br/><strong>🔴 Deschis</strong><br/><br/>Problema a reapărut în R2 și rămâne deschisă în R10. Se verifică funcționarea efectivă a Terminalului separat de căderile compilatorului Metal (085).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>043 — Uneltele de dezvoltare lipseau</strong><br/><strong>🟡 Recuperare delimitată R10</strong><br/><br/>MacPorts minim și uneltele native sunt din nou instalate; Xcode 27.2 pornește. Integrarea completă Xcode rămâne în lucru (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>044 — Aplicații ARM64 refuzate de LaunchServices</strong><br/><strong>🟢 Închis</strong><br/><br/>Stratul de lansare este recuperat în domeniul acceptat; cazurile root neautorizate rămân separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>045 — xcrun și clang nu porneau</strong><br/><strong>🟡 Toolchain nativ confirmat</strong><br/><br/>Toolchain-ul izolat a trecut 7/0, inclusiv compilare și execuție C/C++/Objective-C/Swift. Integrarea xcrun prin HAO rămâne în așteptare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>046 — Mesaj dyld ENOENT la fiecare proces</strong><br/><strong>🟡 Reparație reinstalată</strong><br/><br/>PATCH-013 a fost reinstalat în R2. Citirea post-instalare pentru acest simptom rămâne deschisă (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>047 — Open Core Configurator se bloca</strong><br/><strong>🟢 Închis</strong><br/><br/>Navigarea a fost confirmată după corecția JSC și reutilizarea shaderelor; workaround-ul inițial JIT retras.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>048 — Camera USB nu era văzută</strong><br/><strong>🟡 Imagine confirmată</strong><br/><br/>R2 a recuperat imaginea USB și Continuity Camera. În R10, indicatorul verde se stinge corect în FaceTime și Photo Booth (086). Acceptanța integrală a construcției rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>049 — Elemente de conectare se închidea</strong><br/><strong>🔴 Reapărut</strong><br/><br/>Căderea din configurările Elemente de login a reapărut în R10. Garda pregătită este urmărită la 091; proba fizică rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>050 — Căderi MTLCompilerService</strong><br/><strong>🔴 Deschis</strong><br/><br/>Actualizarea serializerului PSP nu a remediat căderile existente. Sunt pregătite intervenții de compatibilitate și se păstrează investigația cauzei (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>051 — Întârziere la clic în bara de meniu</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Atribuită AppleMonitorCenter; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>052 — Contul de serviciu MacPorts lipsea</strong><br/><strong>🟢 Confirmat în R10</strong><br/><br/>Setul minim MacPorts 2.12.7 a fost recuperat, inclusiv contul de serviciu și 69 de porturi în setul copiat. Probele Python, pip, git și zstd sunt consemnate în predare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>053 — Lansator Xcode nefuncțional</strong><br/><strong>🟢 Lansare confirmată R10</strong><br/><br/>După corecția lansatorului R2, Xcode 27.2 a pornit pe P5Q. Calificarea completă a aplicației rămâne separată (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>054 — Safari nu încărca paginile</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Precompilarea reală și reutilizarea pipeline-urilor au recuperat navigarea; verificare reziduală GPU și titluri.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>055 — Xcode apărea dublu în Dock</strong><br/><strong>🟡 În așteptare</strong><br/><br/>Mutarea reversibilă din construcția anterioară este istorică. În noul C2X, corectarea iconițelor și mutarea Xcode-Real așteaptă execuția și confirmarea vizuală.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>056 — Căderi sharingd la recepție</strong><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Absorbit în investigația AirDrop 068; nu este o afirmație că transferurile RX/TX sunt validate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>057 — Preview USDZ pe Kepler</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limită Placement Heap acceptată; nu se dezvoltă emulare exclusiv pentru Preview.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>058 — Mini-harta și ghidajele Kepler</strong><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Înlocuit de problema 061; nu se contabilizează drept remediere separată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>059 — Firmware Bluetooth intermitent</strong><br/><strong>🔴 Deschis</strong><br/><br/>Citirea R2 anterioară instalării a găsit AWDL activ, dar limitări ale modulului Bluetooth terț. Diagnosticul și transferurile AirDrop rămân separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>060 — Find My depășește bugetul de memorie</strong><br/><strong>🔴 Deschis</strong><br/><br/>R2: două evenimente de memorie pentru findmylocateagent și trei căderi searchpartyd. Reducerea alocărilor se studiază sistemic, fără relaxarea limitelor de memorie.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>061 — Mini-harta Weather fără precipitații</strong><br/><strong>🔴 Deschis</strong><br/><br/>K1v permite pornirea aplicației Weather. Mini-harta și fundalul dinamic depind în continuare de calificarea bibliotecilor Metal pentru Kepler (079, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>062 — Resetări GPU de la mediaanalysisd</strong><br/><strong>🟡 În observare</strong><br/><br/>Cauza istorică rămâne documentată. Pe C2N-B + R2 nu s-au observat resetări GPU de la instalare; calificarea pe termen lung rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>063 — Compilatorul GeForce consumă excesiv</strong><br/><strong>🔴 Deschis</strong><br/><br/>Căderile și consumul de resurse sunt probleme distincte. Se califică soluțiile pentru compilator, apoi se măsoară din nou încărcarea și timpul de compilare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>064 — AWDL nu revenea după ciclul Wi-Fi</strong><br/><strong>⚪ Remediere istorică</strong><br/><br/>Garda AWDL a funcționat în construcția anterioară. Pe C2N-B, citirea înainte de R2 a găsit AWDL activ și un peer; garda nu a fost reinstalată. Transferurile nu sunt implicit calificate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>065 — Identitatea Bluetooth lipsea din cont</strong><br/><strong>🟢 Închis</strong><br/><br/>Asocierea identității a fost raportată recuperată; dublura descoperirii rămâne la 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>066 — Anunțurile BLE nu sunt transmise</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limitarea modulului Bluetooth terț este documentată; decizia hardware aparține proprietarului. Nu se generalizează la toate transferurile.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>067 — USB 1.1 inactiv</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Intervenția USB11 nu a produs funcționare; suspendată prin decizie, fără reluare automată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>068 — Dublura AirDrop calculator/persoană</strong><br/><strong>🔴 Deschis</strong><br/><br/>MBP9,1 a rezolvat descoperirea dublă prin SWIFT-ACFUNCS în S12. Core2 va compara cauza și va recalifica sursa pe Penryn; nu se importă binarul MacBook (081).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>071 — Legarea rigidă EFI–colecție Boot</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>DYN a demonstrat pornirea, dar a fost retras; E0 rămâne activ conform deciziei proprietarului.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>072–086 · 15 înregistrări · Ultimele progrese</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-072"></a><strong>072 — Fundație grafică exclusiv NVIDIA</strong><br/><strong>🟢 Construcție instalată</strong><br/><br/>Fundația C2N-B pentru NVIDIA este păstrată. Runtime-ul HAO actualizat a fost portat pe Penryn și instalat; probele de laborator nu echivalează cu acceptanța integrală.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Surse</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-073"></a><strong>073 — Pâlpâirea imaginii NVIDIA</strong><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>BUFCOH-N asigură coerența bufferelor; pâlpâirea a dispărut în proba proprietarului. PATCH-043 rămâne candidat instalat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/kit-20261213-181253/surse/BufCoherence.m">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-074"></a><strong>074 — Cădere la Sunet &gt; Intrare</strong><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>Garda de afișaj din ingress a recuperat deschiderea configurării intrării audio fără căderea WindowServer. PATCH-044 rămâne candidat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-075"></a><strong>075 — Vremea din bară și Control Center</strong><br/><strong>🟡 Rezultat fizic R2 · candidat</strong><br/><br/>Cele nouă unități de interfață HAO au fost restabilite. Vremea din meniu și Control Center funcționează în proba R2; PATCH-045 așteaptă acceptanța integrală.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Sursă / detalii</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-076"></a><strong>076 — Eroare de căutare dyld</strong><br/><strong>🟡 Instalat · verificare restantă</strong><br/><br/>Reparația căii de căutare a fost reinstalată. Rezultatul specific trebuie verificat după pornire; nu se confundă cu blocarea Terminalului (085).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-077"></a><strong>077 — Camera USB și Continuity Camera</strong><br/><strong>🟡 Imagine confirmată · candidat</strong><br/><br/>Imaginea USB și iPhone a fost recuperată în R2. Problema indicatorului verde a fost rezolvată în proba R10 (086); PATCH-046 rămâne candidat instalat în registrul anterior.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>078 — Încărcarea sistemului</strong><br/><strong>🔴 Deschis</strong><br/><br/>Încărcarea mare după login a scăzut, dar indexarea, căderile serviciilor și consumul de memorie trebuie separate prin măsurători comparabile.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>079 — Aplicația Weather și efectele VFX</strong><br/><strong>🟡 Pornire recuperată</strong><br/><br/>K1v adaugă compatibilitate pentru vederile texturilor și ASTC; proba ASTC a trecut 10/10. Aplicația a pornit fără căderea anterioară, dar fundalul animat și mini-harta rămân deschise.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/sources/upstream-r1/surse/kepler-v">Surse</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>080 — Safari Configurări</strong><br/><strong>🔴 Deschis</strong><br/><br/>Noua fundație nu a eliminat căderea arhivelor Metal. PATCH-049 este pregătit în kitul GG-C2U-10, cu verificare fizică restantă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>081 — Descoperirea AirDrop</strong><br/><strong>🔴 Deschis</strong><br/><br/>AWDL a fost observat activ pe C2N-B. Descoperirea și transferurile se califică separat, ținând cont de rezultatul SWIFT-ACFUNCS de pe MBP9,1.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>082 — Buclele symptomsd</strong><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreWiFi a fost reinstalată. Niciun raport symptomsd în intervalul observat după R2; calificarea mai largă rămâne deschisă.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>083 — Buclele CoreSpotlight</strong><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Compatibilitatea CoreSpotlight a fost reinstalată. Zero rapoarte corespotlightd după instalare în intervalul observat.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>084 — JavaScriptCore pe Penryn</strong><br/><strong>🟡 Observație favorabilă R2</strong><br/><br/>Reparația pentru JIT fără AVX a fost reinstalată. Zero rapoarte softwareupdated în intervalul observat; aceasta nu certifică toate nivelurile JIT.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>085 — Terminal și compilatorul Metal</strong><br/><strong>🔴 Deschis</strong><br/><br/>Căderile compilatorului persistă după actualizarea Kepler. PATCH-050 rămâne candidat neinstalat; izolarea unei cereri nereușite nu rezolvă automat cauza sau funcționarea Terminalului.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>086 — Indicatorul camerei după Photo Booth</strong><br/><strong>🟢 Închis în domeniul probei</strong><br/><br/>A fost corectată durata de viață a bibliotecilor încărcate. Proprietarul a confirmat stingerea normală a indicatorului după FaceTime și Photo Booth, fără mascarea indicatorului de confidențialitate.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details open>
<summary><strong>087–091 · 5 înregistrări · Ultimele progrese</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>087 — Instalarea accidentală Command Line Tools</strong><br/><strong>🟢 Remediat</strong><br/><br/>Uneltele de dezvoltare au declanșat accidental instalarea CLT. Folderul și chitanțele au fost eliminate controlat. Uneltele autorizate C2X instalate ulterior sunt distincte.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>088 — Bibliotecile Metal pentru Weather</strong><br/><strong>🔴 De construit și calificat</strong><br/><br/>Bibliotecile grafice noi trebuie adaptate pentru compilatorul Kepler 3802. Cercetarea urmărește efectele vizuale complete și rezultate grafice corecte; nu se importă cache-uri Intel HD 4000.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>089 — FAT, exFAT și NTFS</strong><br/><strong>🟡 NTFS confirmat · restul în așteptare</strong><br/><br/>NTFS R4, cu ntfs-3g și macFUSE 5.5.0, a montat volumul Windows testat citire-scriere. FAT/exFAT are un kit simulat 21/0, încă neinstalat.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>090 — MacPorts, Xcode și uneltele native</strong><br/><strong>🟡 Funcționale parțial</strong><br/><br/>MacPorts 2.12.7, Python 3.14, pip, git și zstd au rezultate favorabile. Toolchain-ul nativ a trecut 7/0, iar Xcode 27.2 pornește. Iconițele, mutarea aplicației, compilarea GUI și xcrun trebuie finalizate.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>091 — Elemente de login</strong><br/><strong>🔴 Deschis</strong><br/><br/>Căderea configurărilor Elemente de login este urmărită împreună cu ruta arhivelor Metal. Garda pregătită în GG-C2U-10 nu este încă validată fizic.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Registru</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="core-next"></a>

### Următoarele căsuțe de închis

<table>
<tr>
<td width="50%" valign="top"><strong>089 — FAT, exFAT și NTFS</strong><br/><strong>🟡 NTFS confirmat · restul în așteptare</strong><br/><br/>NTFS R4, cu ntfs-3g și macFUSE 5.5.0, a montat volumul Windows testat citire-scriere. FAT/exFAT are un kit simulat 21/0, încă neinstalat.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>080 — Safari Configurări</strong><br/><strong>🔴 Deschis</strong><br/><br/>Noua fundație nu a eliminat căderea arhivelor Metal. PATCH-049 este pregătit în kitul GG-C2U-10, cu verificare fizică restantă.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>085 — Terminal și compilatorul Metal</strong><br/><strong>🔴 Deschis</strong><br/><br/>Căderile compilatorului persistă după actualizarea Kepler. PATCH-050 rămâne candidat neinstalat; izolarea unei cereri nereușite nu rezolvă automat cauza sau funcționarea Terminalului.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>091 — Elemente de login</strong><br/><strong>🔴 Deschis</strong><br/><br/>Căderea configurărilor Elemente de login este urmărită împreună cu ruta arhivelor Metal. Garda pregătită în GG-C2U-10 nu este încă validată fizic.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>090 — MacPorts, Xcode și uneltele native</strong><br/><strong>🟡 Funcționale parțial</strong><br/><br/>MacPorts 2.12.7, Python 3.14, pip, git și zstd au rezultate favorabile. Toolchain-ul nativ a trecut 7/0, iar Xcode 27.2 pornește. Iconițele, mutarea aplicației, compilarea GUI și xcrun trebuie finalizate.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>045 — xcrun și clang nu porneau</strong><br/><strong>🟡 Toolchain nativ confirmat</strong><br/><br/>Toolchain-ul izolat a trecut 7/0, inclusiv compilare și execuție C/C++/Objective-C/Swift. Integrarea xcrun prin HAO rămâne în așteptare.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>088 — Bibliotecile Metal pentru Weather</strong><br/><strong>🔴 De construit și calificat</strong><br/><br/>Bibliotecile grafice noi trebuie adaptate pentru compilatorul Kepler 3802. Cercetarea urmărește efectele vizuale complete și rezultate grafice corecte; nu se importă cache-uri Intel HD 4000.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
<td width="50%" valign="top"><strong>079 — Aplicația Weather și efectele VFX</strong><br/><strong>🟡 Pornire recuperată</strong><br/><br/>K1v adaugă compatibilitate pentru vederile texturilor și ASTC; proba ASTC a trecut 10/10. Aplicația a pornit fără căderea anterioară, dar fundalul animat și mini-harta rămân deschise.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a> · <a href="golden-gate/core2/r10-source/sources/upstream-r1/surse/kepler-v">Surse</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>078 — Încărcarea sistemului</strong><br/><strong>🔴 Deschis</strong><br/><br/>Separăm încărcarea după login, compilarea Metal și activitatea serviciilor; rezultatul rămâne de măsurat.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Stare și dovezi</a> · <a href="#core-078">Istoric</a></sub></td>
<td width="50%" valign="top"><strong>060 — Find My și memoria</strong><br/><strong>🔴 Deschis</strong><br/><br/>Reducerea consumului HAO rămâne o cercetare comună cu MacBook Pro, fără relaxarea limitelor de memorie.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Stare și dovezi</a> · <a href="#core-060">Istoric</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>081 — Descoperirea AirDrop</strong><br/><strong>🔴 Deschis</strong><br/><br/>Se verifică separat descoperirea, transferurile și aplicabilitatea lecției SWIFT-ACFUNCS de pe MBP9,1.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Stare și dovezi</a> · <a href="#core-081">Istoric</a></sub></td>
<td width="50%" valign="top"><strong>061 — Mini-harta Weather fără precipitații</strong><br/><strong>🔴 Deschis</strong><br/><br/>K1v permite pornirea aplicației Weather. Mini-harta și fundalul dinamic depind în continuare de calificarea bibliotecilor Metal pentru Kepler (079, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.ro.md">Rezultat și explicație</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></sub></td>
</tr>
</table>

Rămân deschise și diagnosticul hybridsearchd, Bluetooth, mediaanalysisd și decodificarea jurnalului. Kiturile pregătite nu sunt instalări confirmate. Recuperarea independentă R2 și revenirea fizică rămân necalificate.

Noile probleme primesc ID-uri noi; nu renumerotăm sau ștergem istoricul.


---
<a name="construieste"></a>

## Construiește, verifică și reproduce

Alege profilul calculatorului și consultă ghidul lui de compilare, sursele și dovezile. Documentăm rezultatele pe hardware, nu distribuim o imagine macOS preconstruită. Reproducerea binară independentă, revenirea fizică și installerul universal rămân de calificat.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · surse și reparații</strong><br/><a href="golden-gate/build-e/s14-source/BUILD.ro.md">Compilare S12–S14 și revenire</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">Manifest instalat</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Dovezi</a></td>
<td width="50%" valign="top"><strong>Core 2 · surse și reparații</strong><br/><a href="golden-gate/core2/r10-source/BUILD.ro.md">Compilare R348 și revenire</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Surse HAO/Penryn</a> · <a href="golden-gate/core2/r10-source/INTAKE.json">Proveniență</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Dovezi</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Installer, Update, Repair</strong><br/><a href="golden-gate/installer/README.ro.md">Motor comun</a> · <a href="golden-gate/governance/ARCHITECTURE.ro.md">Arhitectură</a></td>
<td width="50%" valign="top"><strong>Ce mai lipsește din documentație</strong><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">SOURCE-CLOSURE</a> · <a href="golden-gate/source-closure/ACTIVE-BASELINES.ro.md">Bazele funcționale</a></td>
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
