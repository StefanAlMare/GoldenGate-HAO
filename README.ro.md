<div align="center">


<img src="golden-gate/images/project/hero-ro.svg" width="1200" alt="Golden Gate — HAO" />


**Un proiect independent de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao-patcher).**


[English](README.md) · [Surse și dovezi](golden-gate/TECHNICAL-INDEX.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Cum construiești sursele](golden-gate/BUILD-GUIDE.ro.md)

</div>


## Două calculatoare. O singură arhitectură.

Golden Gate dezvoltă macOS 27.2.1 pe hardware Intel real, păstrând macOS, OCLP și PSP originale ca intrări protejate. Compatibilizarea se face în HAO și în stratul separat OpenCore/EFI, controlat de proprietar. Scopul este un sistem care să poată fi instalat, actualizat și reparat în mod reproductibil.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBookPro9,1 — Apple original</strong><br/>Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/><strong>73 înregistrări · 50 închise</strong><br/>4 deschise, dintre care 1 cu reparație probată după pornire; confirmare după restart restantă<br/><br/><a href="#mbp">Parcurge evoluția MacBook Pro</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300 — Hackintosh</strong><br/>ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti<br/><br/><strong>69 înregistrări · 42 închise</strong><br/>8 deschise · 6 de confirmat<br/><br/><a href="#core">Parcurge evoluția Core 2</a></td>
</tr>
</table>


**Checkpoint documentar: 12 decembrie 2026.** Numărătorile sunt stările raportate de registrele celor două platforme; includ poziții absorbite, istorice și fără patch. Nu sunt procente de compatibilitate și nu implică validarea independentă a fiecărei poziții. Ultimele rezultate raportate, încă fără bon original publicat, sunt marcate explicit.

🟢 Închis în domeniul raportat · 🔵 Calificat raportat, neinstalat · 🔴 Deschis · 🟡 Confirmare/observare · ⚪ Istoric, limitare sau decizie.


---


<a name="mbp"></a>


## MacBookPro9,1 — Apple original

**Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

Referință acceptată S10: 68 PASS / 0 FAIL / 0 NOT_VERIFIED. S11/L9 este instalat, neacceptat: verdict original după pornire 74 PASS / 5 FAIL / 0 NOT_VERIFIED. O corectură separată identifică un fals negativ al probei de transfer. Calificare izolată L9 56/0; root 27/27.

[Profil hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md) · [S10 acceptat](golden-gate/build-e/s10-source/STATUS.ro.md) · [S11 instalat și dovezi](golden-gate/build-e/s11-source/STATUS.ro.md) · [Compilare și revenire S11](golden-gate/build-e/s11-source/BUILD.ro.md) · [Dovezi S9 recuperate](golden-gate/build-e/s9-source/STATUS.ro.md)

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
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Consolidare și acceptanță</strong><br/>S10 are 68/0/0; Weather și transferuri AirDrop probate. S11/L9 instalat; acceptanța după prima pornire a eșuat (74/5/0).<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
</table>


### Problemele, în ordine crescătoare

Numerele sunt ID-urile stabile ale registrului, nu date inventate. Căsuțele păstrează mecanismul și rezultatul raportat, chiar dacă ulterior sunt înlocuite. Dosarele de grup nu sunt dovadă a reproducerii fiecărui patch; unde lipsește materialul se menține restanța tehnică.

<details open>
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
<td width="50%" valign="top"><a name="mbp-034"></a><strong>034 — FaceTime video cu iPhone</strong><br/><strong>⚪ Limitare acceptată</strong><br/><br/>Audio funcțional în domeniul testat; limitarea video este acceptată prin decizie, nu declarată reparată.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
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
<td width="50%" valign="top"><a name="mbp-045"></a><strong>045 — Prima lansare foarte lentă</strong><br/><strong>🟡 În observare</strong><br/><br/>Compilarea Metal lungă a fost observată istoric; simptom nereprodus pe R6E, candidat în rezervă.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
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


<details open>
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
<td width="50%" valign="top"><a name="mbp-053"></a><strong>053 — Find My și WallpaperAgent</strong><br/><strong>🔴 Deschis</strong><br/><br/>S11 consemnează 8 terminări ale agentului Find My după AOT și 39 de la pornire. Reducerea sistemică a memoriei HAO rămâne deschisă, fără creșterea jetsam.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>054 — Rețea lipsea din Finder</strong><br/><strong>🟢 Închis</strong><br/><br/>Intrarea Rețea a reapărut și a fost confirmată în probele fizice; fără patch dedicat.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>055 — Încărcarea dinamică USDZ</strong><br/><strong>⚪ Amânat</strong><br/><br/>Investigația suplimentară este amânată; păstrăm reparația HAO L1 și delimitarea hardware.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>056 — Căderi sharingd la recepție</strong><br/><strong>🟢 Închis</strong><br/><br/>Corecțiile Swift și runtime sunt păstrate; recepția și trimiterea au trecut în S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>057 — Decodificarea jurnalului cache-ului</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Generatorul de șiruri al cache-ului S4 și proveniența sursei sunt recuperate. Verificarea fișierului instalat și a decodificării rămâne deschisă, doar prin citire.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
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
<td width="50%" valign="top"><a name="mbp-063"></a><strong>063 — Căderi logd_reporter</strong><br/><strong>🟡 În observare</strong><br/><br/>O reapariție a fost consemnată pe S11. Problema rămâne în observare, fără patch preventiv.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>064 — Xcode apărea de două ori în Dock</strong><br/><strong>🟢 Închis</strong><br/><br/>Relocarea reversibilă a aplicației reale și legăturilor a eliminat dublura.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>065 — Surse și documente restante</strong><br/><strong>⚪ Predat separat</strong><br/><br/>SOURCE-CLOSURE este registrul unic; recuperarea revine coordonatorului și Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>066 — Panică IOHIDFamily</strong><br/><strong>🟡 În observare</strong><br/><br/>Niciun fișier panic nou în fereastra S11; verificarea istoricului S5–S11 rămâne deschisă. Fără patch preventiv.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>067 — Valori Swift contaminate de cuvinte de plan</strong><br/><strong>🟢 Închis</strong><br/><br/>Reconcilierea L6 și testul S8 au închis simptomul în domeniul urmărit; păstrăm gardele utile.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>068 — Dublura AirDrop calculator/persoană</strong><br/><strong>🔴 Deschis</strong><br/><br/>XPC-USERSESSION r2 este instalat în S11, dar nu a rezolvat dublura. Procesul nativ bluetoothd nu intră în domeniul său de acțiune. Păstrăm modul Toată lumea.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/evidence/ISS-068-FOLLOWUP.json">Investigația anterioară</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>069 — MPS pe Kepler GT 650M</strong><br/><strong>🟢 Închis</strong><br/><br/>AIR-I16, transferat din cercetarea Core 2, a legalizat 6 funcții cu zero refuzuri în S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">Sursă AIR-I16</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>070 — Meniurile Finder se blocau</strong><br/><strong>🟢 Închis</strong><br/><br/>MenuGuard a intervenit o dată și nu s-au observat eșecuri în proba S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/CLAIM-EVIDENCE.json">Matricea dovezilor</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>071 — log stream cade la primul mesaj</strong><br/><strong>🟡 De confirmat după restart</strong><br/><br/>MAINSTACK-KEEP r1 în L9 a trecut proba după pornire: 5.671 de linii reale în 12 secunde. Confirmarea după restart rămâne deschisă; L8 FAIL este istoric.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>072 — Legarea rigidă EFI–KC</strong><br/><strong>🔴 Deschis</strong><br/><br/>DYN a pornit pe Core 2, apoi a fost retras; MBP așteaptă mandat separat și calificare proprie.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Registru public</a></sub></td>
</tr>
</table>


</details>


### Următoarele căsuțe de închis

<table>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>068 — Dublura AirDrop calculator/persoană</strong><br/>XPC-USERSESSION r2 este instalat în S11, dar nu a rezolvat dublura. Procesul nativ bluetoothd nu intră în domeniul său de acțiune. Păstrăm modul Toată lumea.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🟡 De confirmat după restart</strong><br/><strong>071 — log stream cade la primul mesaj</strong><br/>MAINSTACK-KEEP r1 în L9 a trecut proba după pornire: 5.671 de linii reale în 12 secunde. Confirmarea după restart rămâne deschisă; L8 FAIL este istoric.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Ultima dovadă publică</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>053 — Find My și WallpaperAgent</strong><br/>S11 consemnează 8 terminări ale agentului Find My după AOT și 39 de la pornire. Reducerea sistemică a memoriei HAO rămâne deschisă, fără creșterea jetsam.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>072 — Legarea rigidă EFI–KC</strong><br/>DYN a pornit pe Core 2, apoi a fost retras; MBP așteaptă mandat separat și calificare proprie.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Ultima dovadă publică</a></td>
</tr>
</table>


Noile probleme primesc ID-uri noi; nu renumerotăm sau ștergem istoricul.


---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

C2-L6/r5h/R6H-S4: 29 PASS / 0 FAIL / 2 INFO în calificarea Swift izolată. AIR-I16 și AWDL documentate public. R265 și K1k-d6 sunt raportate ulterior; mini-harta rămâne deschisă.

[Profil hardware](golden-gate/core2/PROFILE.json) · [Stare și dovezi R6H](golden-gate/core2/r6h-source/STATUS.ro.md) · [Compilare și revenire](golden-gate/core2/r6h-source/BUILD.ro.md)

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
<td width="50%" valign="top"><sub>12.12.2026 · R255–R265</sub><br/><strong>Investigarea Weather</strong><br/>DYN demonstrat la boot, retras. K1k-d6 diagnostic temporar, proba 162 în lucru conform raportului.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Cronologie și dovezi</a></td>
</tr>
</table>


### Problemele, în ordine crescătoare

Numerele sunt ID-urile stabile ale registrului, nu date inventate. Căsuțele păstrează mecanismul și rezultatul raportat, chiar dacă ulterior sunt înlocuite. Dosarele de grup nu sunt dovadă a reproducerii fiecărui patch; unde lipsește materialul se menține restanța tehnică.

<details open>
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
<td width="50%" valign="top"><a name="core-038"></a><strong>038 — Montare NTFS și exFAT</strong><br/><strong>🟢 Închis</strong><br/><br/>Integrarea rețetelor de stocare și ntfs-3g/macFUSE a recuperat NTFS read-write; închis conform R265.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>039 — JIT JavaScriptCore emitea AVX</strong><br/><strong>🟢 Închis</strong><br/><br/>Etapa JSC-AVX selectează capabilitățile reale; JIT reactivat. DFG/FTL integral este calificare distinctă.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>040 — Servicii de fundal și keychain Find My</strong><br/><strong>🔴 Deschis</strong><br/><br/>CoreWiFi/CoreSpotlight recuperate delimitat; searchpartyd și memoria findmylocateagent rămân de investigat împreună cu 060.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>041 — Safari Configurări se închidea</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Providerul Metal din cache a remediat simptomul; rămân confirmările reziduale din R265.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>042 — Terminal se bloca la deschidere</strong><br/><strong>⚪ Laborator · fără simptom</strong><br/><br/>Nereprodus în proba actuală; se redeschide numai la reapariție demonstrată.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>043 — Uneltele de dezvoltare lipseau</strong><br/><strong>🟢 Închis</strong><br/><br/>Toolchain-ul, lansatorul și MacPorts au fost aduse pe țintă; compilarea este documentată separat.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>044 — Aplicații ARM64 refuzate de LaunchServices</strong><br/><strong>🟢 Închis</strong><br/><br/>Stratul de lansare este recuperat în domeniul acceptat; cazurile root neautorizate rămân separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>045 — xcrun și clang nu porneau</strong><br/><strong>🟢 Închis</strong><br/><br/>Toolchain nativ Intel izolat și matrice C/C++/Objective-C/Swift; Xcode GUI probat separat.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>046 — Mesaj dyld ENOENT la fiecare proces</strong><br/><strong>🟢 Închis</strong><br/><br/>Semnătura a dispărut după restartul verificat.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>047 — Open Core Configurator se bloca</strong><br/><strong>🟢 Închis</strong><br/><br/>Navigarea a fost confirmată după corecția JSC și reutilizarea shaderelor; workaround-ul inițial JIT retras.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>048–071 · 22 înregistrări</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>048 — Camera USB nu este văzută</strong><br/><strong>🔴 Deschis</strong><br/><br/>IOData eșuează și în Tahoe; VT-d este ipoteză. Urmează confirmarea fizică Photo Booth, fără instalare preventivă.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>049 — Elemente de conectare se închidea</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Zero căderi raportate; confirmarea vizuală rămâne.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>050 — Căderi MTLCompilerService</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Garda structurală a trecut observația delimitată; se verifică absența rapoartelor noi în utilizare.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>051 — Întârziere la clic în bara de meniu</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Atribuită AppleMonitorCenter; proprietarul a decis fără patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>052 — Contul de serviciu MacPorts lipsea</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Contul a fost recuperat; opt porturi rămâneau de actualizat în ultimul raport.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>053 — Lansator Xcode nefuncțional</strong><br/><strong>🟢 Închis</strong><br/><br/>Lansarea Xcode și Locations au fost confirmate; sursa originală a lansatorului rămâne în recuperare.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>054 — Safari nu încărca paginile</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Precompilarea reală și reutilizarea pipeline-urilor au recuperat navigarea; verificare reziduală GPU și titluri.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>055 — Xcode apărea dublu în Dock</strong><br/><strong>🟡 De confirmat</strong><br/><br/>Relocarea reversibilă a trecut 11/0; confirmarea vizuală rămâne.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>056 — Căderi sharingd la recepție</strong><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Absorbit în investigația AirDrop 068; nu este o afirmație că transferurile RX/TX sunt validate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>057 — Preview USDZ pe Kepler</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limită Placement Heap acceptată; nu se dezvoltă emulare exclusiv pentru Preview.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>058 — Mini-harta și ghidajele Kepler</strong><br/><strong>⚪ Absorbit / înlocuit</strong><br/><br/>Înlocuit de problema 061; nu se contabilizează drept remediere separată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>059 — Firmware Bluetooth intermitent</strong><br/><strong>🔴 Deschis</strong><br/><br/>Firmware-ul actualizat a fost observat, dar rămân mesajele sharingd și căderile bluetoothd; observare în colector.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>060 — Find My depășește bugetul de memorie</strong><br/><strong>🔴 Deschis</strong><br/><br/>Reducerea memoriei private HAO va fi comună cu MBP9,1 și calificată separat pe Penryn; fără modificări jetsam.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>061 — Mini-harta Weather fără precipitații</strong><br/><strong>🔴 Deschis</strong><br/><br/>Proba 160 raportează toate dalele corecte pe GPU; K1k-d6 este diagnostic temporar, iar 162 caută prima trecere defectă.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>062 — Resetări GPU de la mediaanalysisd</strong><br/><strong>🔴 Deschis</strong><br/><br/>Cauza este documentată în rapoartele urmărite; verificarea intervenției EFI rămâne la proprietar.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>063 — Compilatorul GeForce consumă excesiv</strong><br/><strong>🔴 Deschis</strong><br/><br/>Garda de memorie/timp este planificată la următoarea reconstrucție Cryptex; fără rezultate Metal false.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>064 — AWDL nu revenea după ciclul Wi-Fi</strong><br/><strong>🟢 Închis</strong><br/><br/>Garda AWDL recuperează interfața în 82 și 91 secunde în probele raportate; transferurile rămân separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/awdl/gg-awdl-guard.sh">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/awdl/com.goldengate.awdlguard.plist">Integrare AWDL</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>065 — Identitatea Bluetooth lipsea din cont</strong><br/><strong>🟢 Închis</strong><br/><br/>Asocierea identității a fost raportată recuperată; dublura descoperirii rămâne la 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>066 — Anunțurile BLE nu sunt transmise</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Limitarea modulului Bluetooth terț este documentată; decizia hardware aparține proprietarului. Nu se generalizează la toate transferurile.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>067 — USB 1.1 inactiv</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>Intervenția USB11 nu a produs funcționare; suspendată prin decizie, fără reluare automată.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>068 — Dublura AirDrop calculator/persoană</strong><br/><strong>🔴 Deschis</strong><br/><br/>Așteaptă transferul corecției de identitate de pe MBP9,1 după acceptanța S11; mod Everyone păstrat.<br/><em>Bonul nou integral nu este încă publicat.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>071 — Legarea rigidă EFI–colecție Boot</strong><br/><strong>⚪ Suspendat / decizie</strong><br/><br/>DYN a demonstrat pornirea, dar a fost retras; E0 rămâne activ conform deciziei proprietarului.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Dosar tehnic</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Registru public</a></sub></td>
</tr>
</table>


</details>


### Următoarele căsuțe de închis

<table>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>061 — Mini-harta Weather fără precipitații</strong><br/>Proba 160 raportează toate dalele corecte pe GPU; K1k-d6 este diagnostic temporar, iar 162 caută prima trecere defectă.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>060 — Find My depășește bugetul de memorie</strong><br/>Reducerea memoriei private HAO va fi comună cu MBP9,1 și calificată separat pe Penryn; fără modificări jetsam.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>040 — Servicii de fundal și keychain Find My</strong><br/>CoreWiFi/CoreSpotlight recuperate delimitat; searchpartyd și memoria findmylocateagent rămân de investigat împreună cu 060.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>068 — Dublura AirDrop calculator/persoană</strong><br/>Așteaptă transferul corecției de identitate de pe MBP9,1 după acceptanța S11; mod Everyone păstrat.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>063 — Compilatorul GeForce consumă excesiv</strong><br/>Garda de memorie/timp este planificată la următoarea reconstrucție Cryptex; fără rezultate Metal false.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>048 — Camera USB nu este văzută</strong><br/>IOData eșuează și în Tahoe; VT-d este ipoteză. Urmează confirmarea fizică Photo Booth, fără instalare preventivă.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>059 — Firmware Bluetooth intermitent</strong><br/>Firmware-ul actualizat a fost observat, dar rămân mesajele sharingd și căderile bluetoothd; observare în colector.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
<td width="50%" valign="top"><strong>🔴 Deschis</strong><br/><strong>062 — Resetări GPU de la mediaanalysisd</strong><br/>Cauza este documentată în rapoartele urmărite; verificarea intervenției EFI rămâne la proprietar.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.ro.md">Ultima dovadă publică</a></td>
</tr>
</table>


Noile probleme primesc ID-uri noi; nu renumerotăm sau ștergem istoricul.


---
## Construiește, verifică și reproduce

Pachetele și ghidurile sunt organizate pe profil hardware și module comune. Păstrăm distinct sursele, artefactele eligibile, instrucțiunile, acceptanța fizică și rollback-ul. Nu promitem instalarea universală sau OTA până la calificarea integrală.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · surse și reparații</strong><br/><a href="golden-gate/build-e/s8-source/RECONSTRUIRE/CONTRACTE.md">Contracte de construire</a> · <a href="golden-gate/build-e/s10-source/BUILD.ro.md">Compilare S10</a> · <a href="golden-gate/build-e/s10-source/INSTALLED-MANIFEST.json">Manifest instalat</a> · <a href="golden-gate/build-e/s8-source/RECONSTRUIRE/35-rollback/ROLLBACK.md">Rollback</a></td>
<td width="50%" valign="top"><strong>Core 2 · surse și reparații</strong><br/><a href="golden-gate/core2/BUILD.ro.md">Ghid de construire</a> · <a href="golden-gate/core2/r6h-source/BUILD.ro.md">C2-L6 și integrare</a> · <a href="golden-gate/core2/r6h-source/R8-COORDINATION.json">Dovezi și reproducere</a></td>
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
| **[lythka](https://github.com/lythka)** | Autor HAO original și fundația proiectului | [HAO Patcher](https://github.com/lythka/hao-patcher) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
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
