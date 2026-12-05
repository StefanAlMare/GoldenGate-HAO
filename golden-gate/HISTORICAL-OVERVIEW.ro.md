> **Arhivă istorică — prezentarea de dinaintea reorganizării din 5 decembrie 2026**. Starea actuală este în [pagina principală](../README.ro.md).

<div align="center">

# GOLDEN GATE — HAO
### Compatibilitate Intel universală, installer și cercetare pentru actualizări

**O dezvoltare independentă a [proiectului HAO al lui lythka](https://github.com/lythka/hao-patcher), de la prima adaptare MacBookPro9,1 verificată pe hardware real către o platformă Intel universală.**

[**ENGLISH**](HISTORICAL-OVERVIEW.md) &nbsp; | &nbsp; **ROMÂNĂ — VERSIUNE COMPLETĂ**

![HAO](https://img.shields.io/badge/HAO-compatibilitate_Intel-315d85?style=flat-square) ![Installer](https://img.shields.io/badge/INSTALLER-CERCETARE_INCIPIENTĂ-b77d31?style=flat-square) ![Actualizări](https://img.shields.io/badge/SOFTWARE_UPDATE-NEVALIDAT-b77d31?style=flat-square) ![Hardware](https://img.shields.io/badge/MBP9%2C1-DESKTOP_VALIDAT-247a5a?style=flat-square)

**[Direcția proiectului](#direcția-proiectului) · [Reguli de lucru](../AGENTS.ro.md) · [Contract de arhitectură](../golden-gate/governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](../golden-gate/governance/ROADMAP.ro.md) · [Dosar hardware MacBookPro9,1](../golden-gate/ENGINEERING.md)**

</div>

## 5 decembrie 2026 — Build E: recuperarea desktopului prin HAO

**Checkpoint fizic nou — MacBookPro9,1, Golden 27.2.1 (26B131).** Proiectul a trecut deliberat de la experimentele mai ample Build D la Build E construit din intrări originale, concentrând compatibilizarea în HAO. Proprietarul raportează recuperarea pictogramelor aplicațiilor/Finder/Dock, vizibilitatea simbolurilor Wi-Fi și Bluetooth din bara de meniu și a imaginilor widgeturilor desktop. Aborturile Binary Archive ale agentului IconServices al utilizatorului au fost eliminate în fereastra g2 raportată; K1 a recuperat cazul framebuffer NVIDIA demonstrat. Control Center este următorul blocaj activ; simbolul Wi-Fi rămâne inexact, iar acoperirea generală Intel/Metal nu este certificată.

| Milestone | Domeniul dovezii |
|---|---|
| Pornire cu imagine / login desktop | Fizic Build E, g2 și K1 |
| Capacitate APFS după restaurare | 51,3 → 255,85 GB; boot ulterior confirmat |
| Binary Archive | g2, 84/84 probe izolate raportate; bucla fizică de crash eliminată |
| Framebuffer Kepler | K1, oracol fizic controlat GT 650M 4/4 atașamente; 341/417 pixeli pentru simboluri Bluetooth/Wi-Fi |
| Pictograme și imagini widgeturi | Vizibilitate confirmată de proprietar pe K1; captura se va adăuga când este furnizată |
| Control Center / Wi-Fi auto-join și wake / SecurityAgent | Rămân deschise; fără certificare generală a desktopului |

**O singură variabilă de compatibilizare întreținută.** Build D a demonstrat funcționalități importante, dar experimentele în HAO, componentele originale OS și OCLP/PSP îngreunau întreținerea ulterioară. E recuperează funcționalitățile prin HAO, păstrând fișierele macOS originale și intrările OCLP/PSP originale, cu profil EFI separat sub controlul proprietarului atunci când hardware-ul îl necesită. Aceasta este baza pentru viitoarele actualizări HAO independente, update-uri și upgrade-uri macOS — nu o afirmație că OTA, installerul universal sau o imagine Apple integral stock bootabilă au fost deja demonstrate. Cache-urile derivate HAO și metadatele APFS/boot sunt artefacte gestionate, nu permisiune de a edita cod Apple original.

[**Build E — rezultate actuale**](../golden-gate/build-e/README.ro.md) · [**Cronologie tehnică datată**](../golden-gate/build-e/CHRONOLOGY.ro.md) · [**Registru viu de bifare**](../golden-gate/governance/ISSUES.ro.md) · [**Arhitectură și ciclu de viață**](../golden-gate/governance/ARCHITECTURE.ro.md)

---

*Secțiunile istorice de mai jos păstrează rezultatele A/B/C și cercetarea inițială; starea actuală este în registrul viu.*

## Direcția proiectului

**Golden Gate — HAO nu mai este limitat la un singur model de Mac.** Obiectivul este dezvoltarea HAO drept strat de compatibilitate ARM–Intel la nivelul sistemului și motor comun de integrare pentru Mac-uri Intel originale și Hackintosh-uri Intel, în funcție de capabilitățile CPU, de boot, drivere și securitate validate. MacBookPro9,1 rămâne prima platformă fizică documentată de referință, nu limita proiectului.

| Direcție | Stadiu |
|:--|:--|
| Compatibilitate HAO la nivel de sistem | Dezvoltare experimentală și validare hardware |
| Detectarea hardware-ului și selectarea profilului | Arhitectură definită; generalizare nevalidată |
| Installer curat pe SSD gol | **Cercetare incipientă**; evaluarea installerului Recovery upstream și asamblării directe |
| OCLP original, opțional | Regulă de arhitectură; integrare multiplatformă nevalidată |
| Actualizări și upgrade-uri macOS native | Obiectiv de cercetare; OTA nedemonstrat |

Installerul urmărit asamblează sistemul de operare direct pe destinația selectată, fără clonarea unei imagini de disc complete, pregătite anterior. Un singur motor HAO trebuie să deservească instalarea, actualizarea și repararea. OCLP și componentele originale ale acestuia rămân nemodificate și opționale. Un sistem funcțional pe un calculator nu dovedește compatibilitatea universală.

**Pentru fiecare contributor și sesiune asistată de AI:** citește [AGENTS.md](../AGENTS.md) și [contractul de arhitectură](../golden-gate/governance/ARCHITECTURE.ro.md) de pe ramura implicită actuală, înainte de a propune sau executa lucrări. Regulile sunt versionate separat de prezentarea publică; [regulile în română](../AGENTS.ro.md) și [contractul în engleză](../golden-gate/governance/ARCHITECTURE.md) sunt echivalente. Consultă [foaia de parcurs](../golden-gate/governance/ROADMAP.ro.md) pentru rezultate verificate și criterii de validare.

## Prima platformă fizică de referință — MacBookPro9,1

## 1 decembrie 2026 — GG-I07: RT2 Runtime Reconcile v1

**Milestone de dezvoltare — prototip testat la nivel de sursă, pragul rămâne deschis.** Prima componentă comună de reconciliere runtime păstrată pentru Install / Update / Repair conform GG-ARCH-2.1, nu un installer paralel.

[Milestone, surse și dovezi](../golden-gate/milestones/gg-i07/rt2-reconcile-v1/MILESTONE.ro.md) · [Arhiva ZIP originală](../golden-gate/milestones/gg-i07/rt2-reconcile-v1/GoldenGate-GG-I07-RT2-Reconcile-v1.zip) · [Milestone în engleză](../golden-gate/milestones/gg-i07/rt2-reconcile-v1/MILESTONE.md).

Jurnalul de teste furnizat consemnează 20/20 teste sintetice reușite, inclusiv trecerea A→B→C cu identități schimbate, aplicare idempotentă și rollback la nivel de octeți în director izolat. Bonurile istorice RT1 raportează pornire fizică și probe ARM64/x86_64 pe MBP9,1, dar adaptorul v1 nu a executat o tranzacție APFS fizică și nu a demonstrat recuperarea fizică. Detectarea dinamică, reconcilierea provenienței și ABI, planificarea reutilizării/regenerării AOT și payload-ul privat direct/invers sunt componentele reutilizabile. Integrarea în engine și update-ul/rollback-ul fizic rămân deschise. Nu sunt publicate binare Apple originale sau jurnale private; OCLP/PSP originale și EFI nu sunt modificate. Build C rămâne referința de regresie.

În continuare este păstrată documentația adaptării hardware inițiale și a dovezilor Build A–C. Aceasta nu reprezintă o declarație de disponibilitate a installerului universal.

> [!IMPORTANT]
> **Un desktop funcțional, dar nu încă o distribuție finalizată.** Pe **19 noiembrie 2026**, macOS Golden Gate 27.2.1 (26B131) a ajuns la Setup Assistant, configurarea contului și desktop pe un **MacBook Pro real de 15″, Mid 2012**, pornind de pe SSD USB extern. Autentificarea a reușit și după restart. Pe **20 noiembrie**, a doua imagine a primit reparații verificate pe laptop. **Etapa 1 este încheiată; proiectul rămâne experimental.**

<!-- GOLDEN-GATE-C-20261123-START -->
## Etapa C — toolchain, MacPorts și compatibilitate desktop (23–25 noiembrie 2026)

> **Realizare nouă pe MacBookPro9,1 real din 2012:** Apple CLT **27.2 / Clang 21** compilează și execută prin HAO **programe native x86_64 în C, C++, LTO și make**. Au trecut și **compilările directe Clang pentru ARM64 și Universal 2**. Xcode **27.2 (27B52)** a produs **cinci proiecte x86_64** și **10/10 builduri ARM64/Universal 2** (C, C++17, Objective-C, Swift, AppKit), cu arhitecturile verificate prin Mach-O și `lipo`.

![Clang](https://img.shields.io/badge/Clang_21-x86__64_ARM64_Universal_2-247a5a?style=flat-square) ![Xcode](https://img.shields.io/badge/Xcode_27.2-10%2F10_ARM%2BUniversal-247a5a?style=flat-square) ![MacPorts](https://img.shields.io/badge/MacPorts_2.12.7-15_BASIC_173_active-247a5a?style=flat-square)

| Rezultatul etapei C | Starea demonstrată |
|:--|:--|
| **CLT Intel** | C, C++, `-flto`, `make` și Python 3.14.10 x86_64 **PASS** |
| **Clang arhitecturi suplimentare** | **ARM64-direct PASS** · **Universal2-direct PASS** |
| **Xcode** | **5 proiecte Intel + 10/10 ARM64/Universal 2** cu `xcodebuild` și Swift Build 6.4.2 nativ Intel |
| **MacPorts 2.12.7** | Am făcut posibilă compilarea pachetelor din surse cu CLT adaptat. **Toate cele 15/15 porturi BASIC selectate sunt instalate și active; inventarul din 24 noiembrie cuprinde 173 de porturi active în total (inclusiv pachete auxiliare/dependențe).** Raportul confirmă instalarea; proveniența compilării din surse și testele individuale de execuție rămân necertificate. |
| **HAO / APFS** | Repararea hardlinkurilor comprimate, **84 fișiere System + 3 configurații Data**, boot confirmat din snapshotul CLT nou |
| **Vremea (25 nov.)** | **Pornește stabil pe ultimul snapshot C, fără închidere spontană**; fundalul animat, prognozele, harta meteo mare și panourile testate funcționează. **Miniatura hărții de pe pagina principală rămâne neterminată.** | Captură și observație directă a operatorului; fără certificare completă a tuturor straturilor meteo |
| **Pictograme baterie și sunet** | Orientarea corectă confirmată după restart (capătul bateriei spre dreapta; undele difuzorului spre dreapta). | Nu certifică procentul bateriei sau rezolvarea altor pictograme |

**[Realizările Vremea și bara de meniu — 25 noiembrie](../golden-gate/build-c/WEATHER-MENUBAR-20261125.ro.md)** · **[English](../golden-gate/build-c/WEATHER-MENUBAR-20261125.md)**

**Documentația și dovezile, în ordinea execuției:** [**Prezentarea build-ului C (RO)**](../golden-gate/build-c/README.ro.md) · [English](../golden-gate/build-c/README.md) · [Cronologie](../golden-gate/build-c/CHRONOLOGY.ro.md) · [Probe Clang (RO)](../golden-gate/build-c/TOOLCHAIN-EVIDENCE.ro.md) · [EN](../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md) · [Xcode — 15 proiecte](../golden-gate/build-c/XCODE.ro.md) · [Registrul MacPorts](../golden-gate/build-c/MACPORTS.ro.md).

*Fotografiile și descrierile A/B de mai jos sunt dovezi istorice din etapa 1. Buildurile Xcode prin CLI și inventarul celor 173 de porturi MacPorts active sunt documentate; `⌘B` interactiv, execuția nativă Apple Silicon, verificarea individuală a compilării/funcționării porturilor și installerul general necesită teste distincte.*
<!-- GOLDEN-GATE-C-20261123-END -->

<!-- MBP91-PHOTO-SECTION-START -->
## Fotografii — Golden Gate pe MacBookPro9,1 real

Cele două capturi A/B evidențiate mai jos sunt din **20 noiembrie 2026**, de pe MacBookPro9,1 de 15″. Galeria completă include acum și **Vremea pe Build C, din 25 noiembrie**.

<table>
<tr>
<td width="50%" align="center" valign="top"><a href="../golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="../golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Desktop Golden Gate 27.2.1 pe MacBookPro9,1" /></a><br /><strong>Golden Gate 27.2.1: desktop funcțional</strong><br /><sub>macOS 27.2.1 (26B131) · MacBookPro9,1</sub></td>
<td width="50%" align="center" valign="top"><a href="../golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="../golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="NVIDIA GT 650M controlează ecranul intern și extern" /></a><br /><strong>GT 650M: ambele monitoare pe NVIDIA</strong><br /><sub>Ecran intern 1680×1050 + extern 1920×1080</sub></td>
</tr>
</table>

**[Vezi toate cele 11 capturi →](../golden-gate/GALLERY.md)** (zece imagini A/B și Vremea funcțională pe Build C).

<!-- MBP91-PHOTO-SECTION-END -->

## Viziunea

**Dacă autorul HAO a demonstrat că Golden Gate poate porni pe MacBook Pro-ul de 13″ din 2012, putem extinde soluția la versiunea de 15″, cu o arhitectură grafică mai complexă?**

[lythka](https://github.com/lythka), creatorul original **HAO**, demonstrase Golden Gate pe **MacBookPro9,2**, cu Ivy Bridge și Intel HD Graphics 4000. **MacBookPro9,1**, varianta de 15″, folosește aceeași generație Intel, dar are și **NVIDIA GeForce GT 650M**, plus **GMUX**, multiplexorul fizic de comutare grafică.

Așadar, nu este vorba doar despre schimbarea unui identificator. Era nevoie de un mediu kernel Intel compatibil, drivere vechi, execuția programelor ARM prin HAO și **comutarea reală între două procesoare grafice**.

Proiectul a fost inițiat și coordonat de **[StefanAlMare](https://github.com/StefanAlMare)** pentru a testa această posibilitate pe hardware real. Scopul este **pornirea și utilizarea Golden Gate pe MacBookPro9,1**, documentarea etapelor și investigarea limitelor rămase. Instalarea funcțională Tahoe/OCLP a fost păstrată separat, pentru comparație și recuperare.

## Configurația testată

| Componentă | Configurație |
|---|---|
| **Calculator** | MacBook Pro 15-inch, Mid 2012 — MacBookPro9,1 |
| **Procesor** | Intel Core i7-3615QM, Ivy Bridge |
| **Grafică integrată** | Intel HD Graphics 4000 |
| **Grafică dedicată** | NVIDIA GeForce GT 650M, 512 MB |
| **Multiplexor video** | Apple GMUX |
| **Display intern** | 1680 × 1050 |
| **macOS țintă** | Golden Gate 27.2.1, build **26B131** |
| **Donator Intel** | Tahoe 26.7.3, build **25G342** |
| **Boot și patching** | OpenCore, OpenCore Legacy Patcher, HAO |
| **Suport de test** | SSD USB extern de 256 GB; imagine APFS inițială de **80 GiB** |

## Hardware în funcțiune

**Nu ne-am oprit la o imagine bootabilă.** Hardware-ul principal funcționează, iar sistemul cu două plăci grafice a demonstrat comutare reală în utilizare.

| Domeniu | Ce am observat pe MacBookPro9,1 |
|---|---|
| **Intel HD 4000 / ecran intern** | Ecranul intern funcționează la rezoluția nativă și este controlat de **Intel** în configurația obișnuită, fără monitor extern. |
| **NVIDIA GT 650M** | Recunoscută și utilizabilă. Un test Metal explicit de umplere și recitire a returnat corect **16/16 pixeli** pe GT 650M. |
| **GMUX + monitor extern** | La conectarea monitorului extern prin conexiunea video directă funcțională, **ambele ecrane sunt controlate de NVIDIA**. |
| **GMUX după deconectare** | După scoaterea monitorului prin conexiunea directă funcțională, **ecranul intern revine la Intel HD 4000**. |
| **Comutare la cererea aplicației** | Lansarea **Photos / Poze** poate activa **NVIDIA pe ecranul intern și fără monitor extern**. |
| **Monitor extern** | Funcționează prin adaptor direct mini DisplayPort–HDMI, inclusiv după reconectare. |
| **Hub Thunderbolt** | Monitorul HDMI conectat prin hub a afișat imagine dacă era prezent de la pornire. **La o deconectare anterioară prin hub, ambele ecrane au rămas negre**; acest scenariu este încă deschis. |
| **Conectivitate** | **Wi-Fi, Bluetooth și Ethernet funcționează.** Lipsesc **simbolurile Wi-Fi și Bluetooth din bara de meniu**, dar conexiunile și comenzile accesibile prin clic funcționează. |
| **Dispozitive și iluminare** | **Tastatură, mouse, trackpad, iluminare tastatură și ecran, taste de luminozitate și de volum** funcționale. |
| **USB și audio** | Porturile și dispozitivele USB, precum și sunetul, funcționează în configurația probată. |
| **Baterie** | Sistemul citește informațiile bateriei, iar panoul Baterie se deschide după corecție; **graficele de utilizare încă nu sunt corecte**. |

### GMUX face efectiv comutarea

Cele două GPU nu apar doar într-o listă de dispozitive. **Comutarea a fost observată direct:** Intel controlează ecranul intern în utilizare obișnuită; cu un monitor extern, **NVIDIA controlează ambele ecrane**; după deconectarea directă, ecranul intern revine la Intel. **Photos poate solicita NVIDIA chiar fără monitor extern.**

Această funcționare este un rezultat important față de demonstrația originală pe MacBookPro9,2, modelul de 13″ cu un singur GPU. Totuși, testul Metal cu 16 pixeli **nu verifică toate shaderele**, unele transparențe NVIDIA prezintă artefacte, iar **deconectarea HDMI din hubul Thunderbolt a produs anterior pierderea imaginii**.

[**Probe hardware și NVIDIA**](../golden-gate/STADIUL-1.md) · [**Interpretarea tehnică**](../golden-gate/ENGINEERING.md)

## Desktop și aplicații

**Situația actuală în Build C (25 noiembrie): Vremea pornește fără să se mai închidă singură și afișează fundalul animat, prognozele și harta meteo mare.** Miniatura hărții de pe pagina principală rămâne incompletă. Aceasta înlocuiește observația istorică A/B potrivit căreia aplicația nu pornea; nu certifică toate funcțiile.

Desktopul utilizabil include **Finder, Dock, gestionarea ferestrelor, Configurări sistem și Photos**, alături de celelalte aplicații încercate. Imaginea B a primit și reparații confirmate:

| Componentă | Intervenție | Rezultat pe MacBookPro9,1 |
|---|---|---|
| **Finder / IconServices** | Agent Intel nativ din Tahoe 25G422 | Patru cereri de pictograme au trecut de la **73 de erori fiecare la zero**; Finder receptiv după restart |
| **Dock** | Corecție SkyLight pentru starea butonului mouse-ului | Mărirea pictogramelor, etichetele și reapariția automată funcționează |
| **Tragerea ferestrelor** | Corecție SkyLight pentru starea tastei Opțiune | Ferestrele se deplasează normal, fără mozaicare necerută |
| **Configurări → Baterie** | Corecție de compatibilitate Foundation/Swift pentru <code>DateComponents</code> | Panoul nu mai cade la deschidere și selecția perioadelor funcționează; **graficele rămân incorecte** |

**Vremea funcționează acum pe ultimul snapshot C**, singurul element încă nefinalizat din testele actuale fiind miniatura hărții de pe pagina principală. Pictogramele bateriei și sunetului au acum orientarea corectă după repornire. Unele interacțiuni din **Centrul de control** pot produce în continuare erori Swift. [Raportul din 25 noiembrie](../golden-gate/build-c/WEATHER-MENUBAR-20261125.ro.md).

[**Registrul reparațiilor imaginii B**](../golden-gate/REGISTRU-TEHNIC-B.md)

## Baza tehnică

Am combinat mai multe straturi de compatibilitate:

| Strat | De ce este necesar |
|---|---|
| **Golden Gate 26B131** | System și Data macOS 27, Darwin 27, aplicațiile și frameworkurile |
| **Donori Intel Tahoe** | Extensii kernel x86_64, resurse Boot/Recovery, DriverKit și servicii native selectate |
| **HAO Runtime** | Execuție ARM pe Intel, stubs și HaoExec |
| **OpenCore Legacy Patcher** | Intel Ivy Bridge, NVIDIA Kepler, Metal și compatibilitate cu hardware vechi |
| **OpenCore / profil GMUX** | EFI specific 9,1, legăturile kernel și configurația dual-GPU |
| **Validare** | SHA256, verificări BootKC/SystemKC, <code>ocvalidate</code>, recitirea integrală a imaginii și probe fizice |

Adaptarea locală a pornit de la [HAO Patcher **6bd75aa**](https://github.com/lythka/hao-patcher/commit/6bd75aab112d1078acd8e75180eb510672461365) și [HAO Runtime **1547dcb**](https://github.com/lythka/hao-runtime/commit/1547dcb4e19a2ab0843086e3288223f998507a4c).

**Limită tehnică:** bootstrap-ul HAO construit local nu este identic cu pachetul complet al autorului: unele interface units, biblioteci thunk externe și providerul async opțional nu au fost reproduse. Această diferență este documentată, dar **nu demonstrează singură cauza unei anumite probleme grafice sau de interfață**.

[**Dosarul de inginerie**](../golden-gate/ENGINEERING.md) · [**Arhiva etapelor de construire**](../golden-gate/etape-a/INDEX.md)

## Parcursul proiectului

| Data | Etapa | Rezultat |
|---|---|---|
| **17–18 nov. 2026** | **Adaptarea hardware** | Profil 9,1, selecții Intel/NVIDIA/GMUX și OCLP; EFI OpenCore validat |
| **17–18 nov.** | **Pregătirea surselor** | Golden Gate și donori Tahoe, runtime HAO, 963 stubs pentru executabile ARM-only, componente Metal și colecții kernel |
| **18 nov.** | **Imaginea A** | Imagine APFS de 80 GiB, scrisă și recitită integral pe USB cu SHA256 identic; GPT/APFS extinse |
| **19 nov.** | **Primul desktop** | După investigarea automontării, Setup Assistant, configurarea contului, desktopul și autentificarea după repornire au funcționat |
| **19 nov.** | **Proba GPU** | Ecran intern pe HD 4000; test NVIDIA Metal 4 × 4 cu **16/16 pixeli** corecți |
| **20 nov.** | **Imaginea B / închiderea etapei 1** | Eliminarea a două suprascrieri Kepler ImageIO/CMPhoto (**38 → 36** operații); reparații Finder, Dock, ferestre și Baterie confirmate |

### De la bara blocată la configurarea inițială

Primele porniri se opreau la circa **60% din bara Apple**, deși funcționau procesarea tastaturii, traficul de rețea și discul. Jurnalele arătau așteptări asociate cu **DiskImages, Disk Arbitration, FSKit și discul RAM de configurare**.

O serie de probe a izolat comportamentul automontării volumelor NTFS și exFAT. Când **ambele volume interne au fost excluse de la automontare**, prin reguli <code>ro,noauto</code> distincte pentru UUID, configurarea s-a deschis și MacBook-ul a ajuns la desktop.

Aceasta este **o intervenție demonstrată pe calculatorul respectiv**, nu un remediu universal pentru FSKit. Capturile nu au identificat definitiv volumul cererii de montare.

### Imaginea A și imaginea B

**A** a demonstrat prima pornire USB și primul desktop. **B** a păstrat Intel și NVIDIA, dar a eliminat două suprascrieri Kepler ImageIO/CMPhoto, reducând profilul de la **38 la 36 de operații**. Ulterior, pe B au fost aplicate și verificate reparațiile de interfață.

[**Istoricul complet A/B**](../golden-gate/ISTORIC-A-B.md) · [**Etapele 2–13**](../golden-gate/etape-a/INDEX.md)

## Probleme consemnate istoric înainte de Build E

| Problemă | Stadiu |
|---|---|
| **Pictogramele Wi-Fi și Bluetooth** | **Nu sunt vizibile în bara de meniu**, deși dispozitivele și zonele de control funcționează |
| **NTFS și exFAT** | **Volumele nu au putut fi montate cu succes** în configurația Golden Gate documentată |
| **Graficele bateriei** | Eroarea de deschidere a panoului este **rezolvată**, dar **graficele de consum și utilizare încă nu sunt corecte** |
| **Miniatura hărții din Vremea** | **Aplicația pornește și funcționează** pe Build C; miniatura hărții meteo din pagina principală încă nu este gata |
| **Control Center și interfață** | Unele căderi Swift, simboluri incomplete și indicatori de aplicații active inconsistenți |
| **Thunderbolt / video extern** | HDMI prin hub funcționează la pornire, dar o deconectare anterioară a lăsat ambele ecrane negre; conexiunea directă a funcționat |
| **Randarea NVIDIA** | Unele transparențe și contururi prezintă artefacte |
| **Compatibilitatea HAO** | Este necesară evaluarea diferențelor dintre bootstrap-ul local și pachetul ABI extern complet al autorului |

**Există deja hardware și aplicații funcționale; problemele rămase sunt sarcini tehnice delimitate.**

## Galeria foto

**Sunt publicate 11 capturi autentice de pe MacBookPro9,1:** zece din 20 noiembrie și realizarea Vremea din Build C, din 25 noiembrie. Galeria documentează desktopul, cele două GPU, monitoarele, conectivitatea, audio, camera, stocarea și aplicația Vremea funcțională. Cele două imagini principale sunt afișate mai sus, iar galeria completă permite deschiderea fiecărei capturi și include explicații în engleză și română. Vom putea adăuga fotografii suplimentare cu comutarea grafică la cererea aplicațiilor și reparațiile viitoare.

**[Vezi toate cele 11 capturi autentice](../golden-gate/GALLERY.md)**

[Galeria originală HAO](../docs/gallery.md) prezintă **MacBookPro9,2** și nu este folosită drept dovadă vizuală pentru 9,1.

## Harta documentației

| Document | Conținut |
|---|---|
| [Dosarul tehnic](../golden-gate/ENGINEERING.md) | Platforma, componentele, probele și limitele |
| [Stadiul 1](../golden-gate/STADIUL-1.md) | Prima pornire, desktop și NVIDIA Metal |
| [Istoric A/B](../golden-gate/ISTORIC-A-B.md) | Cronologia completă a dezvoltării |
| [Registru tehnic B](../golden-gate/REGISTRU-TEHNIC-B.md) | Reparații, teste retrase și hash-uri |
| [Etapele 2–13](../golden-gate/etape-a/INDEX.md) | Scripturi istorice și surse de construire |
| [Kit pentru volume](../golden-gate/kit-volume/Citeste.md) | Inventar și probe NTFS/exFAT |
| [Galeria foto](../golden-gate/GALLERY.md) | 11 capturi reale MacBookPro9,1, inclusiv Vremea pe Build C, cu explicații bilingve |
| [Credite și licențe](../NOTICE.md) | Atribuiri upstream |

## Pași istorici de continuare (înainte de Build E)

**Etapa 1 s-a încheiat la 20 noiembrie 2026.** Build C a restabilit pornirea și funcțiile principale din Vremea, precum și orientarea pictogramelor bateriei și sunetului. Urmează miniatura hărții din Vremea, simbolurile încă lipsă Wi-Fi/Bluetooth, NTFS/exFAT, graficele bateriei și Control Center, apoi validările GMUX/Thunderbolt și HAO ABI.

## Autori și credite

**[lythka](https://github.com/lythka)** — creatorul și autorul principal al **HAO**, al bazei Golden Gate pe Intel și al demonstrației MacBookPro9,2.

**[StefanAlMare](https://github.com/StefanAlMare)** — inițiativa, coordonarea tehnică și adaptarea **MacBookPro9,1**, testele fizice și confirmarea rezultatelor.

**Codex (OpenAI)** — contribuție de implementare asistată la integrarea locală, instrumentele de construire, diagnostic și reparații, validate ulterior pe laptop.

**Dortania, Acidanthera și ceilalți contributori originali** — OpenCore Legacy Patcher, OpenCore și alte componente esențiale creditate în [NOTICE.md](../NOTICE.md).

### Cercetare externă independentă

**[KGP (kgp-macPro)](https://github.com/kgp-macPro/HAO-X299)** — portare independentă Intel X299 / Radeon VII, investigații de generare KC pe Intel și grafică, precum și atribuirea reciprocă a muncii noastre MacBookPro9,1.

**[henriquejsza](https://github.com/henriquejsza/hao-patcher/tree/vostro3520)** — adaptare independentă Dell Vostro 3520 / Intel Iris Xe și investigații SystemKC pe Intel.

Vezi [registrul cercetării externe și creditelor](../golden-gate/governance/EXTERNAL-RESEARCH.ro.md) pentru reviziile exacte, dovezi și condiții de licențiere. Acestea sunt referințe de cercetare creditate, nu afirmații că am importat cod sau am reprodus independent suportul.

> **Proiect de cercetare independent și experimental.** Nu este afiliat Apple și nu redistribuie IPSW-uri, instalatoare sau imagini macOS. Reușita pe un singur MacBookPro9,1 nu garantează compatibilitatea altor modele Intel.

<div align="center">

[**Read in English**](HISTORICAL-OVERVIEW.md) · [**Dosar tehnic**](../golden-gate/ENGINEERING.md) · [**HAO original**](https://github.com/lythka/hao-patcher)

</div>
