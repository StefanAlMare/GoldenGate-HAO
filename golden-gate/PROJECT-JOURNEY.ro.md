[Înapoi la proiect](../README.ro.md) · [Catalog hardware](hardware-profiles/README.ro.md)

<div align="center">

# GOLDEN GATE — HAO

[Cum construiești sursele](BUILD-GUIDE.ro.md) — instrucțiuni, intrări, ieșiri, verificare și limite.


### Un viitor nou pentru Mac-urile Intel

Versiuni mai noi de macOS pe calculatoare Intel, cu un obiectiv clar: un sistem care să poată evolua în continuare.

**Build E · MacBookPro9,1 S26 · Investigație încheiată · macOS 27.2.1**

[**ENGLISH**](PROJECT-JOURNEY.md) &nbsp; | &nbsp; **ROMÂNĂ**

[Ultima realizare](#ultima-realizare) · [Viziunea proiectului](#viziunea-proiectului) · [Evoluția dezvoltării](#evoluția-dezvoltării) · [Galerie](#galerie-foto) · [Documentație tehnică](#documentație-tehnică)

</div>

## Credite și mulțumiri

**[lythka — HAO original](https://github.com/lythka/hao-patcher)** — proiectul original și fundația care au făcut posibilă această cercetare.

**[StefanAlMare — inițiator și proprietar al proiectului](https://github.com/StefanAlMare)** — adaptarea independentă Golden Gate, direcția, deciziile și testarea pe hardware real.

**ChatGPT (OpenAI) — coordonator AI de proiect** · **Claude (Anthropic) — inginer AI de implementare**

Mulțumiri și proiectelor [Dortania / OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher), [Acidanthera / OpenCore](https://github.com/acidanthera/OpenCorePkg) și Codex (OpenAI), care a asistat dezvoltarea anterioară.

**Cercetări independente și inspirație tehnică:** [KGP](https://github.com/kgp-macPro/HAO-X299), [Henrique](https://github.com/henriquejsza/hao-patcher/tree/vostro3520), [Moon Tran](https://github.com/minhnhan-tran/macOS27-HacktinMac), [Trung Kiên](https://github.com/trungkiengrxer/GoldenGateGlassBackport), [Tarek Wasfy](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) și [JulioNectar](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe).

[Runtime HAO original](https://github.com/lythka/hao-runtime) · [Resurse HAO](https://github.com/lythka/hao-assets) · [Creditele detaliate ale cercetării](governance/EXTERNAL-RESEARCH.ro.md) · [Notificări și licențe terțe](LEGAL.ro.md)

---

<!-- GG:LATEST:START -->
## Ultima realizare

**31 decembrie 2026 – 1 ianuarie 2027 · [ASUS P8Z77-V · Primul upgrade pe un calculator fizic cu instalatorul USB Golden Gate](ivy-bridge-rx580/UPGRADE.ro.md)**

Upgrade-ul asistat de la 27.3 la 27.3.1 a păstrat datele utilizatorului pe SSD-ul extern. Inițial, ASUS a pornit cu ecranul negru. Au urmat [patru reparații](ivy-bridge-rx580/REPAIRS.ro.md#pc-7). Proprietarul a confirmat imaginea, camera, Vremea și MacPorts.

La 19:07, după repornire, proprietarul a redat simultan clipuri YouTube în 4K în Safari și Firefox, a folosit Mesaje, a deblocat PC-ul cu Apple Watch și a compilat un proiect în Xcode. Lucrul la acest ASUS s-a încheiat pentru 27.3.1. Revenirea completă rămâne neprobată. O [recompilare separată](ivy-bridge-rx580/VERIFICATION-27.3.1.json) a reprodus șase biblioteci pe un Mac Intel.

### Etapa anterioară · Mac Pro 5,1

**29–30 decembrie 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.ro.md) · [Instalare](mac-pro-5-1-w5100/INSTALL.ro.md) · [Reparații](mac-pro-5-1-w5100/REPAIRS.ro.md) · [Compilare și limite](mac-pro-5-1-w5100/BUILD.ro.md) · [Dovezi](mac-pro-5-1-w5100/EVIDENCE.json)

Al doilea calculator instalat fizic de pe USB, după ASUS P8Z77-V, și primul Mac original pe acest traseu. Instalare asistată pe SSD-ul Apple intern de 121 GB. Proprietarul a acceptat sistemul pe 30 decembrie. Toate cele nouă intervenții instalate sunt confirmate în limitele probelor raportate. Pentru MP-9, XCTest și Swift Testing au trecut împreună după repornire. Proprietarul a închis dezvoltarea pentru acest Mac pe 27.3 (26C62). Find My rămâne o limită cunoscută (GG-ISS-392). Upgrade fizic necalificat.

### Etapa anterioară · S26

[MacBookPro9,1 · S26 · investigație încheiată](build-e/s26-source/README.ro.md) · [Istoric complet](build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](build-e/s26-source/BUILD.ro.md) · [Dovezi](build-e/s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

### Reper anterior · Core 2

![Primul boot Core 2](images/project/core2-milestone-20261209-ro.svg)

**9 decembrie — Core 2:** boot fizic pe Q9300 și GTX 780 Ti, fără AVX nativ; 58/58 probe runtime sub Tahoe. [Dosar separat Core 2](core2/README.ro.md).

![Realizări MBP9,1](images/project/milestone-20261209-ro.svg)

**9 decembrie — MBP9,1:** Safari Configurări, straturi Vremea, icoane/widgeturi, Spotlight delimitat, fundal/cameră și icoane Xcode recuperate în domeniul raportat. [Checkpoint R6E](build-e/CHECKPOINT-20261209-R6E.ro.md) · [Surse și dovezi](build-e/r6e-source/README.ro.md).

![S3 / K1g](images/project/milestone-20261210-mbp91-ro.svg)

**10 decembrie 2026 — S3 acceptat delimitat; K1g instalat, neacceptat.** S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED în testul fizic raportat. CMIO și indicatorul verde al camerei recuperate; zero căderi compilator Metal, WindowServer sau WallpaperAgent în fereastra observată. Finder Rețea a reapărut fără patch dedicat. K1g instalat, neacceptat: fundalul dinamic Vremea lipsește la 17:15; blocaj raportat în metadatele compilatorului GeForce. Șapte manifeste A1 verificate; sursele R1 încă de integrat. USDZ rămâne blocat de limita hardware Placement heap GT 650M; AirDrop, verificările punctuale de autentificare/servicii și recuperarea coerentă rămân deschise. [Checkpoint](build-e/CHECKPOINT-20261210-S3-K1g.ro.md).

**11 decembrie — observație ulterioară a proprietarului (MBP9,1):** Vremea este confirmată funcțională în domeniul observat: fundal dinamic, mini-hartă, hartă mare și precipitații dinamice. AirDrop transmite; recepția rămâne deschisă. Delta exactă instalată ulterior (snapshot/runtime/rețete) și dovezile de sursă/compilare/rollback nu au fost încă primite. Observația nu promovează K1g sau S4 drept release acceptat. Consultă [bazele funcționale actuale](source-closure/ACTIVE-BASELINES.ro.md).

<!-- GG:LATEST:END -->

<p align="center">
  <a href="images/mbp91/01-golden-gate-desktop-h264.webp"><img src="images/mbp91/01-golden-gate-desktop-h264.webp" width="90%" alt="Golden Gate pe un MacBook Pro real din 2012" /></a>
  <br /><em>Golden Gate pe un Mac Intel real — etapă anterioară de dezvoltare, 20 noiembrie 2026.</em>
</p>

---

## Viziunea proiectului

Proiectul original HAO a deschis o posibilitate remarcabilă: rularea programelor concepute pentru Apple Silicon pe calculatoare Intel. Golden Gate dezvoltă această idee, pornind de la un MacBook Pro din 2012, cu două plăci grafice, Intel și NVIDIA.

Scopul meu nu este doar să pornesc o versiune mai nouă de macOS pe un Mac vechi. Îmi propun să dezvolt o soluție care să mențină calculatorul util pe măsură ce macOS evoluează, păstrând pe cât posibil sistemul original.

### Strategia: păstrarea macOS original, adaptarea HAO

Experimentele anterioare au fost utile, dar au arătat cât de dificile ar putea deveni actualizările dacă reparațiile de compatibilitate ar fi împrăștiate în mai multe componente. Build E urmează o direcție diferită: fișierele originale macOS și OCLP rămân intacte, iar munca de compatibilizare a proiectului este concentrată în HAO. OpenCore rămâne stratul separat de pornire și suport hardware.

De aici vine importanța dezvoltării actuale. Obiectivul este o instalare simplă pe un disc gol, actualizarea independentă a HAO și, în final, actualizarea macOS la versiuni noi, cu păstrarea datelor utilizatorului.

![De la experimentele anterioare la o fundație curată pentru actualizări](images/project/strategy-ro.svg)

[Strategia proiectului, în detaliu](governance/ARCHITECTURE.ro.md)

## Evoluția dezvoltării

![Evoluția A–E](images/project/build-journey-ro.svg)

### Build A — Primul desktop

Primul obiectiv a fost pornirea Golden Gate pe un MacBook Pro Intel real. După depășirea blocajelor de pornire și de configurare inițială, calculatorul a ajuns la desktopul macOS și a putut fi repornit.

[Istoricul Build A](ISTORIC-A-B.md)

### Build B — O interfață utilizabilă

Accentul s-a mutat de la simpla pornire a calculatorului către utilizarea lui. Au fost obținute progrese cu ambele plăci grafice, monitoarele externe, Finder, Dock, manipularea ferestrelor și configurările bateriei.

[Detalii Build B](REGISTRU-TEHNIC-B.md)

### Build C — Calculatorul devine un mediu de dezvoltare

Proiectul a atins un nou prag: calculatorul a putut compila programe pentru Intel și Apple Silicon, inclusiv aplicații care conțin ambele versiuni. Au fost testate instrumentele de dezvoltare și MacPorts. Aplicația Vremea și-a recuperat fundalul animat și harta interactivă mare.

[Detalii Build C](build-c/README.ro.md)

### Build D — Înțelegerea problemelor de compatibilitate rămase

Cercetarea s-a concentrat pe grafică, servicii de sistem și compatibilitatea aplicațiilor. Această etapă a produs soluții importante și, la fel de important, a arătat de ce modificarea mai multor straturi ale sistemului nu reprezenta direcția potrivită pe termen lung.

[Istoricul dezvoltării și dosarele tehnice](build-e/CHRONOLOGY.ro.md)

### Build E — O fundație curată pentru actualizările viitoare

Dezvoltarea a fost reluată din componente originale, păstrând experiența și soluțiile demonstrate în build-urile anterioare. Obiectivul este recuperarea funcționalităților de zi cu zi prin HAO, fără preluarea modificărilor asupra fișierelor originale macOS sau OCLP.

**Realizările principale ale Build E**

- **O fundație nouă.** Sistemul a fost reconstruit din componente originale și a fost păstrată o referință independentă pentru testele viitoare.
- **Un desktop funcțional.** Au fost recuperate ecranul de autentificare și desktopul, iar spațiul disponibil pe discul de test a fost extins.
- **Grafică îmbunătățită și pictograme persistente.** Au fost recuperate pictogramele aplicațiilor și simbolurile barei de meniu, cu rezultat confirmat după restart normal și pornire la rece.

- **Control Center și indicator meteo recuperate.** Noul pachet HAO pornește pe MacBook; rezultatele sunt delimitate, fără declararea aplicației Vremea complet reparate.

<!-- GG:MILESTONES:APPEND -->

[Dosarul de dezvoltare Build E](build-e/README.ro.md) · [Istoricul complet al dezvoltării](TECHNICAL-INDEX.ro.md)

---

### 7 decembrie — R3

Actualizare HAO e0422273 cu reparațiile proprii reconciliate; 3E52E2F0 boot și acceptanță fizică delimitată. [Dovezi R3](build-e/CHECKPOINT-20261207-R3.ro.md).

### 8 decembrie — R4

Două porniri fizice. Coerența bufferelor GPU, orientarea comenzilor și compilarea Xcode îmbunătățite fără schimbarea runtime-ului. [Dosar](build-e/CHECKPOINT-20261208-R4.ro.md).

### 9 decembrie — R6E

Providerul Metal în cache elimină regresia icoanelor; corecția interpunerii WithObserver recuperează fundalul și camera. Safari, straturile Vremea, Spotlight și icoanele Xcode acceptate delimitat. [Dovezi](build-e/CHECKPOINT-20261209-R6E.ro.md).

## A doua platformă — Core 2 Hackintosh

![Evoluția Core 2](images/project/core2-journey-ro.svg)

[Dosar Core 2](core2/README.ro.md) · [Cronologie](core2/CHRONOLOGY.ro.md) · [Surse Penryn](core2/SOURCE-STATUS.ro.md).

**10 decembrie — R122:** Wi-Fi recuperat; NTFS read-write demonstrat anterior. Navigare Safari recuperată prin precompilare Metal (96/96 raportate), JIT reactivat, CoreWiFi/CoreSpotlight recuperate; C/C++/Objective-C raportate funcționale pentru x86_64, arm64 și universal. Swift, dovada DFG/FTL, camera, Vremea, Find My, Terminal, NTFS după update și recuperarea integrală rămân deschise. C2-L1/R6G pregătite, neinstalate; bonuri brute R6 restante. [Surse și dovezi](core2/archive/source-review/R6-R122/README.ro.md).

**10 decembrie — R7 / R163:** R6G este raportat instalat și verificat pe Core 2. Calificarea privată C2-L1 18/0/1 este documentată; verificarea R6G 14/0 este raportată. Registrul ulterior R163 consemnează compilare Swift în Xcode după login; recuperarea din 11 decembrie include bonurile originale aplicare/verificare R6G; intrările exacte Swift Build și dovezile funcțiilor restante necesită reconciliere. Imaginea camerei, AirDrop, Find My, fundalul dinamic Vremea, DFG/FTL și recuperarea rămân necalificate. R6H/C2-L3 este candidat, nu release instalat. [Dovezi recuperate](core2/archive/source-review/R6.2-R7-recovery/README.ro.md).

**11 decembrie — reproductibilitatea surselor:** sursa urmărită Swift Build Core2 verificată 1.310/1.310 față de upstream; bonul istoric MBP de compilare nativă identifică același commit și șapte dependențe rezolvate. Contractul de compilare/linkare și șablonul launchd NTFS R3 recuperate din sursa publicată. ORIENT min/fam regenerate bit-identic. [Audit toolchain/NTFS](source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) · [Audit ORIENT](source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json). Proveniența exactă a binarelor instalate și bonurile fizice restante rămân deschise.

**11 decembrie — predare MBP91 extinsă:** [Audit](source-closure/recovery-20261211-mbp91-r1-delta/README.ro.md) · [Audit lowerer](source-closure/recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Corespondențe toolchain și bonuri](source-closure/recovery-20261211-mbp91-r1-delta/INTAKE.json). Cinci surse lowerer concordă cu payload-ul istoric; reproducerea binară raportată, nu verificată independent. 78bee270 este prefixul SHA-256 al serviciului Swift nativ, nu commit.

## Galerie foto

Capturi reale de pe MacBook Pro-ul de test, din etape anterioare de dezvoltare, nu ilustrații ale unor funcții viitoare.

<table>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="MacBook Pro cu două monitoare active" /></a>
  <br /><strong>Monitor intern și extern</strong><br />Build A/B · Noiembrie 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/05-intel-hd4000-internal-display.webp"><img src="images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Grafică Intel pe monitorul intern" /></a>
  <br /><strong>Grafică Intel</strong><br />Build A/B · Noiembrie 2026
</td>
</tr>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/03-wifi-connected.webp"><img src="images/mbp91/03-wifi-connected.webp" width="100%" alt="Rețea wireless pe Mac-ul de test" /></a>
  <br /><strong>Conexiune wireless</strong><br />Build A/B · Noiembrie 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/11-weather-working-build-c-20261125.webp"><img src="images/mbp91/11-weather-working-build-c-20261125.webp" width="100%" alt="Aplicația Vremea și harta interactivă" /></a>
  <br /><strong>Vremea și hărțile interactive</strong><br />Build C · Noiembrie 2026
</td>
</tr>
</table>

**[Descoperă galeria foto completă](GALLERY.ro.md)**

## Privind spre viitor

Obiectivul imediat este un desktop fluid, stabil și o utilizare normală de zi cu zi. Urmează obiectivul mai amplu: un installer pentru un disc gol, actualizări independente ale compatibilității și o metodă sigură de trecere la versiunile viitoare de macOS, fără pierderea fișierelor personale.

Proiectul este încă experimental. Instalarea pe diferite calculatoare Intel și actualizările native macOS nu sunt încă validate. Rezultatele sunt publicate pe măsură ce sunt demonstrate, nu prezentate anticipat drept funcționalități finalizate.

## Documentație tehnică

Pentru dezvoltatori și cititorii care vor să înțeleagă modul de funcționare, dosarele de inginerie, rezultatele testelor, istoricul dezvoltării și problemele tehnice rămase sunt disponibile separat.

| Explorează | Documentație |
|---|---|
| Dezvoltarea actuală | [Dosar Build E](build-e/README.ro.md) |
| Istoricul ingineriei | [Toate dosarele tehnice și build-urile anterioare](TECHNICAL-INDEX.ro.md) |
| Progresul detaliat | [Registrul tehnic al problemelor și graficul de progres](governance/ISSUES.ro.md) |
| Instalare și actualizări viitoare | [Foaia de parcurs](governance/ROADMAP.ro.md) |
| Surse și atribuire | [Cercetare și credite](governance/EXTERNAL-RESEARCH.ro.md) |

---

<div align="center">

**Golden Gate — construit pe HAO, dezvoltat pentru a evolua.**

Cercetare experimentală independentă, realizată de StefanAlMare. Fără afiliere cu Apple. Nu sunt redistribuite programe Apple proprietare, instalatoare sau imagini de disc.

</div>


---
Prezentarea anterioară completă, conservată: [2026-12-05](https://github.com/StefanAlMare/GoldenGate-HAO/blob/6fdefe056a8e47332669ed74200aba6c1d4d7df4/README.ro.md).

<div align="center">
<a href="images/core2/core2-first-desktop-20261209-185259.webp"><img src="images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Primul desktop Golden Gate pe Core 2"/></a>
<sub>Captură autentică furnizată de proprietar, 9 decembrie 2026, 18:52:59 EET. Numele gazdei mascat; nu este benchmark.</sub>
</div>

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în containerul APFS propriu, lângă macOS Tahoe existent pe același disc fizic. Verificările R3 raportează conservarea celorlalte partiții; proprietarul confirmă mediul de pornire OpenCore comun. Nu este o restaurare a întregului disc. Un grup de volume separat într-un container APFS existent rămâne o destinație distinctă, necalificată încă.

[Topologie și dovezi](core2/INSTALLATION-LAYOUT.ro.md).
