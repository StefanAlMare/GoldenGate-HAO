<div align="center">

# GOLDEN GATE — HAO

### Compatibilitate macOS pe Intel, construită pentru evoluție

Dezvoltare independentă a [lythka's HAO](https://github.com/lythka/hao-patcher) — de la MacBookPro9,1 către compatibilitate Intel universală.

[**ENGLISH**](README.md) &nbsp; | &nbsp; **ROMÂNĂ**

![Build E](https://img.shields.io/badge/BUILD-E%20%2F%20K1-247a5a?style=flat-square) ![macOS](https://img.shields.io/badge/macOS-27.2.1%20%2F%2026B131-315d85?style=flat-square) ![Installer](https://img.shields.io/badge/INSTALLER-NEVALIDAT-b77d31?style=flat-square) ![Update](https://img.shields.io/badge/OTA-NEVALIDAT-b77d31?style=flat-square)

**Checkpoint public: 5 decembrie 2026 · 02:40 EET**

[**Starea actuală**](#starea-actuală) · [**Filozofia proiectului**](#filozofia-proiectului) · [**Build-uri A–E**](#build-uri-ae) · [**Cronologie**](#cronologia-dezvoltării) · [**Registru**](#registrul-viu-al-problemelor) · [**Galerie**](#galerie-foto) · [**Dosare tehnice**](#dosare-tehnice)

</div>

## Starea actuală

**Build E / K1 este referința activă de dezvoltare.** Pe MacBookPro9,1 (15″, Mid 2012, Ivy Bridge, Intel HD 4000 + NVIDIA GeForce GT 650M, GMUX), sistemul pornește cu imagine și ajunge la desktop. Reparațiile g2 și K1 au restabilit funcții vizibile prin HAO, fără modificări raportate ale macOS original, OCLP, PSP sau EFI în aceste tranzacții.

| Realizare | Rezultat raportat | Limită rămasă |
|---|---|---|
| Boot și autentificare | ✅ Imagine și desktop | SecurityAgent și stabilitate extinsă |
| Capacitate SSD | ✅ 51,3 → 255,85 GB APFS | Automatizare în installer |
| Binary Archive | ✅ g2: 84/84 teste izolate; agentul IconServices nu mai intră în bucla de crash | Nu certifică toate arhivele Metal |
| Grafică NVIDIA | ✅ K1: 4/4 atașamente în oracolul controlat; simboluri Bluetooth/Wi-Fi 341/417 pixeli alfa | Acoperirea grafică Intel/generală rămâne deschisă |
| Desktop | ✅ Pictograme Finder, Dock, Aplicații și Setări vizibile; imagini widgeturi și simboluri menubar recuperate, conform proprietarului | Control Center, starea Wi-Fi și stabilitatea de durată |
| Update și upgrade | ◇ Strategia HAO comună și prototipul GG-I07 | Fără OTA sau upgrade macOS validat fizic |

**ACUM — GG-ISSUE-25: Control Center.** Separăm defectele Metal/AIR de Swift ABI, păstrând g2/K1 și boot-ul funcțional. Verificarea cauzală individuală a corecției booleene IconServices R4 rămâne deschisă.

[Dosar fizic Build E](golden-gate/build-e/README.ro.md) · [Registru detaliat](golden-gate/governance/ISSUES.ro.md)

> Rezultatele E recente sunt consemnate din bonurile executorului și observațiile proprietarului. Jurnalele brute K1 și noua captură E nu sunt încă publicate; nu prezentăm rezultatele ca audit integral independent sau compatibilitate universală.

---

## Filozofia proiectului

**Scopul nu este doar să pornim Golden Gate astăzi, ci să putem actualiza și dezvolta sistemul mâine.**

![Strategia D către E](golden-gate/images/project/strategy-ro.svg)

Build D a demonstrat funcționalități importante prin experimente în mai multe straturi, inclusiv HAO, macOS și componente OCLP/PSP (exemplul documentat PSP 3802). Build E recuperează aceste realizări din intrări originale, fără a restaura integral modificările D. Nu presupunem că matricea tuturor funcțiilor D și E este identică.

- **macOS, OCLP și PSP originale:** intrări și payload-uri protejate; nu edităm fișierele originale în direcția E actuală.
- **HAO:** singura variabilă software de compatibilizare întreținută curent. Reparații la frontiere comune, nu patch-uri individuale pentru fiecare aplicație. Un pachet major modular, cu rețete, dependențe și rollback reconciliate.
- **OpenCore/EFI:** fundație hardware separată, sub controlul proprietarului. Păstrăm semantica nativă, verificările de securitate și posibilitatea de recuperare.
- **Actualizări:** un singur motor GG-I01/GG-I07 pentru instalare, verificare, reparație, actualizarea HAO și, în perspectivă, update/upgrade macOS cu Data păstrată. Regenerăm numai artefactele efectiv afectate și retragem reparațiile redundante demonstrate.

Aceasta este o strategie de compatibilizare sistemică, nu o afirmație că discul HAO este identic cu o instalare Apple stock sau că OTA funcționează deja.

[Contract GG-ARCH-2.3 + E0 + addendum 5 decembrie](golden-gate/governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](golden-gate/governance/ROADMAP.ro.md)

---

## Build-uri A–E

![Evoluția build-urilor A–E](golden-gate/images/project/timeline-ro.svg)

| Build | Perioadă documentată | Realizarea principală |
|---|---|---|
| **[A](golden-gate/ISTORIC-A-B.md)** | 17–19 nov. 2026 | Primul boot Intel: profil hardware, fundație kernel Intel, HAO și SSD extern; Setup Assistant și desktop recuperate după excluderea automontării NTFS/exFAT. |
| **[B](golden-gate/REGISTRU-TEHNIC-B.md)** | 19–20 nov. 2026 | Funcționare dual-GPU și comutare directă observate. Corecții istorice Finder, Dock, tragerea ferestrelor și Baterie; 16/16 pixeli NVIDIA în proba Metal simplă. |
| **[C](golden-gate/build-c/README.ro.md)** | 21–25 nov. 2026 | 77 hardlink-uri recuperate; Clang, LTO, Xcode CLI și MacPorts în domeniul testat. Animația Vremea și harta mare recuperate; mini-harta incompletă. |
| **[D](golden-gate/build-e/CHRONOLOGY.ro.md)** | 30 nov.–1 dec. 2026 | Cercetare framebuffer Kepler, DestinationRead, AIR și ABI Swift/Metal; rezultate controlate importante, dar modificările în HAO și straturile intrărilor protejate îngreunau întreținerea. |
| **[E](golden-gate/build-e/README.ro.md)** | 2–5 dec. 2026 | E0 cu intrări originale, imagine login recuperată, APFS extins, corecția arhivelor g2 și recuperarea desktopului K1. Compatibilizarea sistemică HAO este direcția activă. |

Build-urile anterioare rămân referințe de cercetare și regresie, nu pachete de copiat automat peste E.

## Cronologia dezvoltării

De la adaptarea hardware până la checkpointul E/K1. Orele explicite sunt ora României; păstrăm și încercările eșuate pentru a evita repetarea lor.

| Data | Etapa | Rezultat |
|---|---|---|
| **17–18 nov. 2026** | **Adaptarea hardware** | Profil 9,1, selecții Intel/NVIDIA/GMUX și OCLP; EFI OpenCore validat |
| **17–18 nov.** | **Pregătirea surselor** | Golden Gate și donori Tahoe, runtime HAO, 963 stubs pentru executabile ARM-only, componente Metal și colecții kernel |
| **18 nov.** | **Imaginea A** | Imagine APFS de 80 GiB, scrisă și recitită integral pe USB cu SHA256 identic; GPT/APFS extinse |
| **19 nov.** | **Primul desktop** | După investigarea automontării, Setup Assistant, configurarea contului, desktopul și autentificarea după repornire au funcționat |
| **19 nov.** | **Proba GPU** | Ecran intern pe HD 4000; test NVIDIA Metal 4 × 4 cu **16/16 pixeli** corecți |
| **20 nov.** | **Imaginea B / închiderea etapei 1** | Eliminarea a două suprascrieri Kepler ImageIO/CMPhoto (**38 → 36** operații); reparații Finder, Dock, ferestre și Baterie confirmate |
| 2026-11-21–25 | C | 77 hardlink-uri comprimate recuperate; staging istoric 84/84 System + 3/3 Data. Dovezi Clang/linker/LTO, x86_64/ARM64/Universal 2, Xcode CLI și MacPorts 15/173. Vremea stabilă, animația și harta mare; mini-harta și unele funcții menubar rămâneau deschise. |
| 2026-11-30–12-01 | D / R12–R14 | Cercetare Kepler atașamente/DestinationRead și AIR; oracol controlat de randare. Experimentele D au inclus modificări în mai multe straturi (inclusiv PSP 3802). Se păstrează dovezile algoritmice utile, nu payload-ul istoric modificat. |
| 2026-12-01 | GG-I07 RT2 | 20/20 teste sintetice de reconciliere runtime raportate; fără certificarea update-ului/recuperării fizice. |
| 2026-12-02 | E0 / strategie | Reasamblare din intrări originale, conservare independentă E0 și C/D. GG-ARCH-2.3: HAO și OpenCore/EFI controlat separat; OCLP/PSP și macOS originale ca intrări protejate. Obiectiv nou: compatibilizare sistemică HAO și actualizări. |
| 2026-12-03 | E / login și Metal | R4R1 a recuperat imaginea login prin conversia descriptorilor. Activarea globală prematură R5 a regresat boot; R5R1 a corectat activarea la cerere. Archive R6 a fost încercat și retras deliberat prin R7/R7R1. Experimentele ulterioare cache/identity aveau limite de proveniență și boot; nu sunt reactivate automat. |
| 2026-12-04, dimineață/după-amiază | E / probe martor | Desktop B3A1398D…; diagnosticul a separat pictogramele generice, simbolurile SwiftUI invizibile, crash-urile serviciilor și presiunea CPU. A/B Kepler controlat a recuperat 4/4 atașamente și simboluri; activarea timpurie a contat, cea tardivă a eșuat. Martorul Intel măsurat separat. Nu toate cererile ControlCenter au cauză comună demonstrată. |
| 2026-12-04, 18:57 EET | TAKEOVER-FINAL | Claude a raportat inventar read-only de preluare cu 778 intrări, definiții R2 confirmate după reboot, reconcilierea scriptului de livrare suprascris și dovezile lipsă. Fără obligație de inventar general al fiecărui fișier mare. |
| 2026-12-04, 19:40 EET | GG-ICON-XPC-R3 | 30.718 refuzuri listener în 93 secunde raportate la agentul utilizatorului; clientul nativ afectat. Candidat rezultat îngust __ISProcessIsRoot; fără dovadă cauzală fizică. Captura incompletă R1 invalidată ca dovadă a cauzei. |
| 2026-12-04, înainte de 22:20 EET | APFS / GG-ICON-XPC-R4 | Extindere container 51,3 → 255,85 GB după corecția geometriei GPT, păstrând identitatea partiției; integritate PASS, boot ulterior confirmat. Definiții v2 aplicate; zero refuzuri nu demonstra corecția booleană cât timp agentul IconServices se închidea în Metal. |
| 2026-12-04, 22:39 EET | GG-METAL-ARCHIVE-R1 | Ambele GPU au reprodus Target device architecture is nil în sliceIDForDevice cu arhive exclusiv Apple-GPU. Identificarea adaptorului efectiv din cache; nu era o simplă lipsă a fișierului de pe disc. |
| 2026-12-04, 23:16 EET | GG-METAL-ARCHIVE-R2.1 | Gardă compilată, delimitată la inițializator/fabrică; teste izolate Intel și NVIDIA PASS. Ruta veche loadFromURL exclusă din cauza SIGSEGV la eliberare dublă. Preferă ruta identity la cerere pentru proba fizică, fără rebuild cache. |
| 2026-12-05, 00:33–00:47 EET | g2 / GG-METAL-ARCHIVE-R3 | 84/84 teste izolate raportate înaintea aplicării. Finalizarea snapshot/Preboot a eșuat inițial în stare intermediară; finalizată la 00:47 fără ștergerea snapshoturilor istorice. Checkpoint boot 8020E1F3…; fără modificări raportate ale intrărilor originale protejate sau Cryptex. |
| 2026-12-05, 01:10–01:40 EET | g2 fizic | Agent utilizator stabil după bucla de crash; zero crash-uri sliceIDForDevice în bootul raportat, Dock funcțional dar pictograme încă goale. 454 mesaje precondiție RenderBox și 447 compilator în domeniul raportat de 60 min; motiv pipeline privat, neatribuit în ansamblu gărzii. |
| 2026-12-05, 01:49 EET și ulterior | GG-METAL-KEPLER-R1 / K1 | Build PASS, preflight/aplicare PASS raportate; snapshot 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A, rollback g2 conservat. Trei fișiere HAO modificate, componente originale neatinse conform bonului. |
| 2026-12-05, 02:11 EET | K1 — oracol fizic | NVIDIA repetabil 4/4, 341/417 pixeli; martor g2/kill-switch 0/4. Intel 0/4 preexistent în acest oracol; comportament Binary Archive neschimbat. Nu deduce verdict general Intel din acest test. |
| 2026-12-05, până la 02:40 EET | Milestone desktop / pas următor | Confirmare proprietar Finder, Dock, Aplicații, Setări, bara de meniu și imagini widgeturi desktop; Bluetooth/Wi-Fi vizibile, colțuri active funcționale. Control Center încă FAIL, icon Wi-Fi incorect, SecurityAgent separat. Următoarea sarcină GG-CONTROLCENTER-R1; registru public și checkpoint al strategiei de update. |

[Dosarul cronologic Build E](golden-gate/build-e/CHRONOLOGY.ro.md) · [Cronologia completă Build C](golden-gate/build-c/CHRONOLOGY.ro.md) · [Istoricul A/B](golden-gate/ISTORIC-A-B.md)

---

## Galerie foto

Capturi autentice, datate, de pe MacBookPro9,1 — nu imagini generate și nu imagini ale MacBookPro9,2 din proiectul upstream.

<table>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Desktop pe A/B" /></a><br /><strong>A/B · 20 noiembrie</strong><br />Desktop și H.264 raportat</td>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="NVIDIA și două ecrane" /></a><br /><strong>A/B · 20 noiembrie</strong><br />NVIDIA, ambele afișaje</td>
</tr>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp"><img src="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Intel HD 4000" /></a><br /><strong>A/B · 20 noiembrie</strong><br />Intel HD 4000, afișaj intern</td>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/11-weather-working-build-c-20261125.webp"><img src="golden-gate/images/mbp91/11-weather-working-build-c-20261125.webp" width="100%" alt="Vremea funcțională pe Build C" /></a><br /><strong>Build C · 25 noiembrie</strong><br />Vremea, prognoze și harta mare</td>
</tr>
</table>

**[Vezi toate cele 11 capturi autentice](golden-gate/GALLERY.md)** · Captura nouă Build E/K1 va fi adăugată după primirea ei. Capturile istorice de mai sus nu sunt prezentate ca dovezi E.

---

## Registrul viu al problemelor

![Starea celor 50 de intrări](golden-gate/images/project/progress-ro.svg)

43 de puncte principale și 7 subprobleme. **7 închideri delimitate**, 31 puncte active sau parțiale, 8 realizări istorice de reverificat pe E și 4 obiective planificate. Nu este un procent al compatibilității macOS. Lista completă este afișată direct mai jos, cu ID-uri stabile: tăiem numai ce este confirmat și redeschidem același ID dacă apare o regresie.

### Rezolvate în configurația actuală

| ID | Problemă rezolvată | Dovadă delimitată |
|---|---|---|
| GG-ISSUE-01 | ~~Ecran negru înainte de login~~ | ✅ Boot cu imagine pe E/K1. |
| GG-ISSUE-04 | ~~Container APFS restaurat subdimensionat~~ | ✅ 51,3 → 255,85 GB; integritate și boot ulterior. |
| GG-ISSUE-07 | ~~Pictograme generice sau absente în Finder/aplicații~~ | ✅ Vizibilitatea pictogramelor Finder/aplicații confirmată de proprietar pe K1. |
| GG-ISSUE-14A | ~~Kepler lowering: oracol atașamente și simboluri~~ | ✅ Martor controlat NVIDIA: 4/4 atașamente. |
| GG-ISSUE-16A | ~~Abort Binary Archive sliceIDForDevice~~ | ✅ Agent IconServices stabilizat; fără recurență în fereastra de boot raportată. |
| GG-ISSUE-23A | ~~Lipsa vizibilității simbolurilor Wi-Fi / Bluetooth~~ | ✅ Simboluri vizibile; corectitudinea Wi-Fi rămâne deschisă. |
| GG-ISSUE-33A | ~~Lipsa imaginilor widgeturilor desktop~~ | ✅ Imagini widgeturi desktop vizibile; alte erori widgeturi rămân deschise. |

### Probleme rămase — ordinea de lucru

P0: boot și recuperare · P1: desktop · P2A: Metal/GPU · P2B: Swift/ABI · P3: funcționalități · P4: compatibilitate și ciclu de viață. O regresie la pornire trece imediat înaintea celorlalte lucrări.

| ID · Prioritate | Problemă / obiectiv | Stare |
|---|---|---|
| GG-ISSUE-02 · P0 | Login loop / SecurityAgent / Setup Assistant | ◐ Parțial |
| GG-ISSUE-02A · P0 | Căderi SecurityAgent | ○ Deschis |
| GG-ISSUE-03 · P0 | Instabilitate WindowServer | ◐ Parțial |
| GG-ISSUE-05 · P0 | Reziduuri ale reparațiilor eșuate sau redundante | ◐ Parțial |
| GG-ISSUE-06 · P0 | Proveniența runtime-ului, definițiilor și cache-urilor | ◐ Parțial |
| GG-ISSUE-07A · P1 | Rezultat boolean îngust IconServices | △ Neverificat |
| GG-ISSUE-08 · P1 | Finder lent / cursor ocupat | ◐ Parțial |
| GG-ISSUE-09 · P1 | Dock nu reapare la margine | ◐ Parțial |
| GG-ISSUE-11 · P1 | Indicator aplicații active în Dock | ○ Deschis |
| GG-ISSUE-12 · P1 | Crash-uri Dock și dock.extra | ◐ Parțial |
| GG-ISSUE-14 · P2A | Inițializare Metal/framebuffer și DestinationRead | ◐ Parțial |
| GG-ISSUE-15 · P2A | Compatibilitate AIR și compilare shader | ◐ Parțial |
| GG-ISSUE-16 · P2A | ABI descriptori Metal și compatibilitate arhive | ◐ Parțial |
| GG-ISSUE-16B · P2A | Activarea providerului grafic comun HAO | ◐ Parțial |
| GG-ISSUE-17 · P2A | Transparențe și artefacte NVIDIA | ○ Deschis |
| GG-ISSUE-18 · P2A | Comutare GMUX și flicker | ◐ Parțial |
| GG-ISSUE-19 · P2A | Ecran negru la deconectarea HDMI din hub Thunderbolt | ○ Deschis |
| GG-ISSUE-20 · P2B | Swift ABI: Optional, metadate, witness, callback-uri | ◐ Parțial |
| GG-ISSUE-21 · P2B | Consum CPU / latență HAO | ○ Deschis |
| GG-ISSUE-22 · P2B | Căderi servicii de fundal | ○ Deschis |
| GG-ISSUE-23 · P3 | Simboluri Wi-Fi / Bluetooth în bara de meniu | ◐ Parțial |
| GG-ISSUE-25 · P3 | **Control Center nefuncțional** | ▶ În lucru |
| GG-ISSUE-28 · P3 | Mini-harta Vremea | ○ Deschis |
| GG-ISSUE-30 · P3 | Grafice istoric baterie și precizie indicatori | ○ Deschis |
| GG-ISSUE-31 · P3 | Conectare automată Wi-Fi la login | ○ Deschis |
| GG-ISSUE-32 · P3 | Reconectare Wi-Fi după wake | ○ Deschis |
| GG-ISSUE-33 · P3 | Crash-uri widgeturi și extensii de sistem | ◐ Parțial |
| GG-ISSUE-34 · P4 | Montare NTFS / exFAT și interacțiunea cu boot | ○ Deschis |
| GG-ISSUE-36 · P4 | Xcode GUI / First Launch | ◐ Parțial |
| GG-ISSUE-37 · P4 | Xcode Simulator / CoreSimulatorService | ○ Deschis |
| GG-ISSUE-40 · P4 | Actualizare independentă HAO | ◐ Parțial |

### Realizări istorice — nu le reinventăm

Aceste reparații sunt demonstrate pe build-uri anterioare. Reutilizăm soluțiile și dovezile; reverificăm punctual funcționalitatea pe E, fără să le declarăm automat rezolvate în configurația actuală.

| ID · Prioritate | Problemă / obiectiv | Stare |
|---|---|---|
| GG-ISSUE-10 · P1 | Etichete și mărirea Dock | ↺ PASS istoric |
| GG-ISSUE-13 · P1 | Tragerea ferestrelor / stare falsă Opțiune | ↺ PASS istoric |
| GG-ISSUE-24 · P3 | Orientare pictograme baterie / sunet | ↺ PASS istoric |
| GG-ISSUE-26 · P3 | Crash la lansarea Vremea | ↺ PASS istoric |
| GG-ISSUE-27 · P3 | Animația și harta mare Vremea | ↺ PASS istoric |
| GG-ISSUE-29 · P3 | Crash panou Baterie | ↺ PASS istoric |
| GG-ISSUE-35 · P4 | CLT, Clang, linker și LTO | ↺ PASS istoric |
| GG-ISSUE-38 · P4 | Compatibilitate MacPorts | ↺ PASS istoric |

### Obiective de dezvoltare și distribuție

| ID · Prioritate | Problemă / obiectiv | Stare |
|---|---|---|
| GG-ISSUE-39 · P4 | Installer universal / extindere APFS post-restaurare | ◇ Planificat |
| GG-ISSUE-41 · P4 | Software Update nativ / OTA / upgrade macOS | ◇ Planificat |
| GG-ISSUE-42 · P4 | Reconcilierea dinamică a familiilor de cache | ◇ Planificat |
| GG-ISSUE-43 · P4 | Restabilirea nivelului maxim fezabil de securitate | ◇ Planificat |

[Registrul detaliat cu dovezi și dependențe](golden-gate/governance/ISSUES.ro.md) · [Registrul structurat](golden-gate/governance/ISSUES.json)

---

## Ce urmează

1. **Control Center:** prima frontieră rămasă Metal/AIR/Swift, fără pierderea desktopului funcțional.
2. **Interfață completă:** reevaluarea Dock, ferestrelor, widgeturilor, Vremea și Baterie după corecțiile comune; validarea individuală a problemelor.
3. **Hardware și servicii:** Wi-Fi corect, auto-join și wake, GMUX/HDMI, stocare, stabilitate și performanță.
4. **Ciclu de viață:** consolidare HAO modulară, installer pe SSD gol (inclusiv redimensionare APFS dinamică), actualizare HAO independentă, apoi update/upgrade macOS cu păstrarea Data și rollback demonstrat.

Niciun build viitor nu trebuie exclus numai pe baza unui UUID, hash sau identificator istoric. Reconcilierea se bazează pe capabilități și dependențe reale. Fără rebuilduri și audituri integrale dacă intrările relevante nu s-au schimbat.

## Dosare tehnice

Pagina principală arată evoluția și starea proiectului. Detaliile ABI, hash-urile, inventarele, comenzile, snapshoturile, testele și criteriile de rollback sunt în documentele de mai jos.

| Document | Conținut |
|---|---|
| [Inginerie A/B](golden-gate/ENGINEERING.md) | Hardware, primul boot și frontierele serviciilor native |
| [Cronologie și registru A/B](golden-gate/ISTORIC-A-B.md) | [Registru reparații](golden-gate/REGISTRU-TEHNIC-B.md) · încercări și măsurători originale |
| [Dosar Build C](golden-gate/build-c/README.ro.md) | Clang, Xcode, LTO, MacPorts, Vremea, APFS |
| [Dosar Build E](golden-gate/build-e/README.ro.md) | Milestone actual, genealogie HAO activă, domeniul dovezilor și recuperare |
| [Cronologie detaliată E](golden-gate/build-e/CHRONOLOGY.ro.md) | Intervenții datate, încercări eșuate, teste și milestone-uri |
| [Registru detaliat al problemelor](golden-gate/governance/ISSUES.ro.md) | Dovezi și dependențe per problemă; [JSON structurat](golden-gate/governance/ISSUES.json) |
| [Contract arhitectural](golden-gate/governance/ARCHITECTURE.ro.md) | GG-ARCH-2.3 / E0 / addendum 5 dec. |
| [Foaie de parcurs](golden-gate/governance/ROADMAP.ro.md) | Installer, update, upgrade și criterii de acceptare |
| [Instrucțiuni agenți](AGENTS.ro.md) | Coordonare, istoric surse, validare și rollback |
| [Șablon handover](golden-gate/governance/HANDOVER.ro.md) | Bonuri, delta problemelor și curățare |
| [Reconciliere runtime RT2](golden-gate/milestones/gg-i07/rt2-reconcile-v1/MILESTONE.ro.md) | 20/20 teste sintetice prototip; update fizic deschis |
| [Cercetare externă și credite](golden-gate/governance/EXTERNAL-RESEARCH.ro.md) | Revizii sursă, proveniență și criterii licențiere |
| [Arhivă construcție inițială](golden-gate/etape-a/INDEX.md) | Scripturi și înregistrări istorice |
| [Prezentarea detaliată anterioară](golden-gate/HISTORICAL-OVERVIEW.ro.md) | Prezentare arhivată, fără pierderea informațiilor |

## Autori și credite

[**lythka**](https://github.com/lythka/hao-patcher) — creatorul HAO și autorul fundației Golden Gate pe Intel. [**StefanAlMare**](https://github.com/StefanAlMare) — direcția proiectului, adaptarea MacBookPro9,1, testele fizice și confirmările. Codex (OpenAI) — asistență de implementare anterioară; ChatGPT — coordonarea actuală; Claude — implementare și cercetare punctuală. Dortania, Acidanthera și ceilalți contributori upstream sunt creditați în [NOTICE.md](NOTICE.md).

Cercetare externă independentă: [KGP / HAO-X299](https://github.com/kgp-macPro/HAO-X299), [henriquejsza / Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) și ceilalți autori din [registrul cercetării externe](golden-gate/governance/EXTERNAL-RESEARCH.ro.md). Referințele nu echivalează cu import de cod sau suport demonstrat de noi.

> **Cercetare independentă, experimentală.** Proiectul nu este afiliat Apple. Nu redistribuie IPSW-uri, instalatoare, imagini macOS sau componente Apple proprietare. Reușita pe MacBookPro9,1 nu demonstrează compatibilitatea universală Intel.

