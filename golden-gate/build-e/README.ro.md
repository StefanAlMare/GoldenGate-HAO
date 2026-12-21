# Build E — referința orientată către actualizări

[MacBookPro9,1 · S26 · investigație încheiată](s26-source/README.ro.md) · [Istoric complet](s26-source/HISTORY.ro.md) · [69 de patch-uri](s26-source/PATCHES.ro.md) · [Compilare și verificare](s26-source/BUILD.ro.md) · [Dovezi](s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

**Istoric până la S24**

**20.12.2026 · S24.** Proprietarul a acceptat S24 pe un MacBookPro9,1 cu SATA intern. S23 este reperul anterior. După pornire au trecut 17 probe. Separat, 39 de verificări de integritate au trecut, 0 diferențe și 17 intrări Preboot necitite. **AMFI este oprit pe sistemul testat.**

[MBP9,1 S24 · SATA intern](s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](s23-source/BUILD.ro.md)

**15 decembrie 2026.** S19 instalat, acceptat delimitat 52/0/0. Xcode NORMAL 18/0 și Locations 22/0. [Stare și dovezi](s19-source/STATUS.ro.md).

[Cum construiești sursele](../BUILD-GUIDE.ro.md) — instrucțiuni, intrări, ieșiri, verificare și limite.


**11 decembrie 2026 · MBP9,1 · 26B131**

[English](README.md) · [Cronologie](CHRONOLOGY.ro.md) · [Registru](../governance/ISSUES.ro.md) · [Acasă](../../README.ro.md)

## Etape anterioare

**S10 · 11.12.2026.** Bon fizic 68 PASS / 0 FAIL / 0 NOT_VERIFIED, K1n/L6/r5i. AirDrop TX și RX au trecut cu SHA-256 concordant la receptor. Dublura de descoperire în modul Everyone (GG-ISS-068) rămâne deschisă. Vremea dinamică a fost observată anterior, în domeniul consemnat. Find My și revenirea fizică rămân deschise. [S10](s10-source/STATUS.ro.md) · [S9 52/0/0](s9-source/STATUS.ro.md)

## Checkpoint istoric S3 / K1g — 10 decembrie

S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED în testul fizic raportat. CMIO și indicatorul verde al camerei recuperate; zero căderi compilator Metal, WindowServer sau WallpaperAgent în fereastra observată. Finder Rețea a reapărut fără patch dedicat. K1g instalat, neacceptat: fundalul dinamic Vremea lipsește la 17:15; blocaj raportat în metadatele compilatorului GeForce. Șapte manifeste A1 verificate; sursele R1 încă de integrat. USDZ rămâne blocat de limita hardware Placement heap GT 650M; AirDrop, verificările punctuale de autentificare/servicii și recuperarea coerentă rămân deschise.

Patru documente ale executantului au fost citite; auditul reciproc al arhivei este raportat de Installer Core 2. Installer MBP9,1 nu a putut citi direct ZIP-ul original, bonurile interne, FILE-INVENTORY.tsv sau REDACTIONS.json. Nu declarăm reproducere independentă, integrarea surselor brute sau certificare instalabilă.

[S3 / K1g](CHECKPOINT-20261210-S3-K1g.ro.md) · [Predare surse](s3-k1g-source/README.ro.md) · [R6E](CHECKPOINT-20261209-R6E.ro.md) · [Core 2](../core2/README.ro.md).

## De ce E înlocuiește D ca direcție de dezvoltare

Build-urile A/B/C au stabilit primul desktop, observațiile dual-GPU, corecțiile ABI și realizările toolchain/aplicații. D a extins cercetarea grafică și ABI către un desktop utilizabil comparabil. Proprietarul a decis explicit să nu perpetueze strategia modificărilor în mai multe straturi: experimentele D au inclus HAO și modificări ale componentelor macOS și intrărilor asociate OCLP; modificarea istorică a bibliotecii PSP 3802 este un exemplu documentat. Nu afirmăm că matricele funcționale D și E sunt identice.

E a fost asamblat din intrări originale verificate, păstrând E0 drept punct zero experimental imuabil. **Singura variabilă software de adaptare întreținută curent trebuie să fie HAO.** OCLP și Patch Support Package (PSP), inclusiv payload-urile originale instalate, rămân originale; editarea directă a fișierelor macOS originale este interzisă în această direcție de lucru. OCLP original poate aplica suportul său original când hardware-ul îl necesită. OpenCore/EFI rămâne fundația hardware separată, versionată și aprobată de proprietar, niciodată scrisă automat. HAO deține învelișurile, translația, interfețele ABI, activarea și artefactele derivate; nu afirmăm că discul APFS rezultat este o instalare Apple stock identică octet cu octet.

Un singur pachet HAO modular și versionat trebuie să susțină install, verify, repair, actualizarea HAO independentă și, în final, update/upgrade macOS. Recuperează reparațiile anterioare demonstrate, retrage variantele eșuate/redundante fără reziduuri și reconciliază dinamic dependențele. Nu importa integral un snapshot experimental D. Păstrează semantica nativă, securitatea și rollback-ul. Vezi [GG-ARCH-2.3 și addendumul din 5 decembrie](../governance/ARCHITECTURE.ro.md).

## Milestone fizic istoric K1c

| Domeniu | Rezultat raportat | Limită rămasă |
|---|---|---|
| Boot și login | Imagine și desktop recuperate; snapshot K1c 71BD809E…; restart și cold boot PASS | Acoperirea regresiilor viitoare boot/GMUX și SecurityAgent |
| Capacitate disc | APFS 51,3 GB → 255,85 GB; 204,6 GB liberi imediat după extindere; fsck_apfs exit 0, UUID-uri păstrate; boot ulterior | Extindere automată sigură în installer |
| ABI boolean / IconServices | Definiții v2 aplicate, zero refuzuri raportate înainte de g2, însă agentul se închidea | A/B cauzal individual R4 nedemonstrat |
| Binary Archive | g2 activează eșecul legitim al arhivei incompatibile la frontiera grafică existentă; 84/84 probe izolate, apoi agent utilizator stabil și zero crash-uri sliceIDForDevice în fereastra raportată | Nu înseamnă suport integral arhive sau dovada randării prin el însuși |
| Intel + NVIDIA framebuffer | K1c: Intel 4/4 în ambele ordini, NVIDIA 4/4, simboluri 341/417; g2 neschimbat | Oracol delimitat; acoperirea generală rămâne deschisă |
| Desktop | Proprietarul confirmă persistența pictogramelor Finder, Dock, Aplicații, Setări și simbolurilor wireless la restart și cold boot, fără alte resetări | Control Center FAIL; icon Wi-Fi incorect; Poze absent; probe icon nou/relansare neexecutate |

K1 a regresat după restart; K1b nu a remediat randarea Intel. K1c corectează ordinea driverelor și păstrează hook-urile Intel ale lowererului D. Numai biblioteca HAO `libGGKeplerFramebuffer.dylib` a fost schimbată conform bonului de aplicare. După o singură curățare a cache-urilor invalide generate anterior, persistența a fost confirmată fizic. [Dovezi, genealogie și limite K1c](ICON-PERSISTENCE-K1c.ro.md). OCLP/PSP, Cryptex și EFI neschimbate în tranzacția K1c conform bonului; EFI s-a schimbat separat în afara comenzilor HAO. Nu este audit independent integral.

## Checkpoint delimitat al reparațiilor active (nu manifest integral de producție)

| Rețetă / referință | Funcție | Stare |
|---|---|---|
| Genealogie R4R1 / provider Metal în cache | Layout descriptori corect la frontierele native legacy; păstrează login | Recuperare fizică anterioară și genealogie activă raportate |
| GG-ICON-XPC-R4 | Rezultat boolean îngust __ISProcessIsRoot; 26B131-2.haodefs | Aplicat, verificarea cauzală individuală deschisă |
| GG-METAL-ARCHIVE-R3 / g2 | Eroare reală înainte de deserializarea arhivei Apple-GPU incompatibile; frontiera la cerere identity | PASS fizic delimitat; snapshot 8020E1F3… păstrat ca rollback K1 |
| GG-METAL-KEPLER-R1 / K1 | Activare la cerere și lowering Kepler prin componente HAO; hook-uri specifice NVIDIA | PASS fizic delimitat pentru martorul NVIDIA și ameliorarea desktopului observată de proprietar |
| GG-ICON-PERSISTENCE-R1 / K1c | Inițializare Intel înaintea lowererului la nevoie; păstrarea hook-urilor Intel și encoder NVIDIA neschimbat | Acceptat fizic, restart/cold boot; K1/K1b păstrate ca istoric/rollback |

Instalarea g2 a ajuns inițial într-o stare intermediară, deoarece finalizarea snapshot/Preboot nu era completă, apoi a fost finalizată cu succes; scrierea intermediară nu înseamnă boot reușit. Snapshotul System singur nu recuperează Data sau modificările independente Preboot/Cryptex. Păstrează bonurile exacte și referința efectiv bootabilă, nu un snapshot vechi eșuat doar pentru că îi corespunde numele. Nu declarăm aici o probă fizică de rollback integral al configurației K1c.

## Pasul următor la checkpointul K1c (istoric)

**Control Center (GG-ISSUE-25 / GG-CONTROLCENTER-R1)** este noua sarcină activă. Păstrează g2/K1c constante, verifică întâi coerența interfețe/thunk-uri/runtime HAO, apoi separă compilarea AIR/Metal de ABI Swift, reutilizează dovezile anterioare, închide lacuna cauzală R4 numai când este fezabilă o comparație punctuală sigură și validează separat simptomele rămase. [Registrul viu](../governance/ISSUES.ro.md) conține ordinea dependențelor și punctele deschise.

Corecția manuală APFS devine cerință nouă a installerului (GG-INSTALLER-APFS-RESIZE-R1): detectează dinamic geometria și Physical Store, salvează GPT, extinde APFS normal unde este posibil, corectează GPT doar după demonstrarea inconsistenței, păstrează identificatorii și celelalte partiții, verifică integritatea și nu micșora orbește containerul deja extins la rollback.

## Dovezi și publicare

Acest checkpoint sintetizează bonurile fizice datate ale proprietarului și executorului; bonurile brute K1/K1c, inventarul integral al fișierelor protejate și captura nouă nu sunt incluse aici. [Dovezile Build C](../build-c/README.ro.md), [registrul B](../REGISTRU-TEHNIC-B.md), [dosarul tehnic](../ENGINEERING.md) și [galeria](../GALLERY.md) rămân dovezi istorice. Fotografiile noi se adaugă în galerie numai după primirea imaginilor reale și verificarea identificatorilor privați. Nu publicăm binare Apple, imagini de disc, jurnale private, credențiale sau payload-uri donatoare proprietare în acest commit de documentație. Nu declarăm installer universal, OTA sau upgrade major finalizate.

HAO original: [lythka](https://github.com/lythka/hao-patcher). Direcție, teste fizice și adaptare: [StefanAlMare](https://github.com/StefanAlMare). Asistență de implementare anterioară: Codex (OpenAI); coordonator AI de proiect: ChatGPT (OpenAI); inginer AI de implementare: Claude (Anthropic), din 4 decembrie 2026. Păstrăm creditele și licențele upstream/terțe.
