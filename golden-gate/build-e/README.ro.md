# Build E — referința de compatibilizare orientată către update-uri

**5 decembrie 2026 · 02:40 EET · referință fizică: MacBookPro9,1 (Mid 2012, 15″), Intel HD 4000 + GeForce GT 650M, Golden 27.2.1 (26B131)**

[English](README.md) · **Română** · [Cronologie](CHRONOLOGY.ro.md) · [Registrul problemelor](../governance/ISSUES.ro.md) · [Pagina proiectului](../../README.ro.md)

## De ce E înlocuiește D ca direcție de dezvoltare

Build-urile A/B/C au stabilit primul desktop, observațiile dual-GPU, corecțiile ABI și realizările toolchain/aplicații. D a extins cercetarea grafică și ABI către un desktop utilizabil comparabil. Proprietarul a decis explicit să nu perpetueze strategia modificărilor în mai multe straturi: experimentele D au inclus HAO și modificări ale componentelor macOS și intrărilor asociate OCLP; modificarea istorică a bibliotecii PSP 3802 este un exemplu documentat. Nu afirmăm că matricele funcționale D și E sunt identice.

E a fost asamblat din intrări originale verificate, păstrând E0 drept punct zero experimental imuabil. **Singura variabilă software de adaptare întreținută curent trebuie să fie HAO.** OCLP și Patch Support Package (PSP), inclusiv payload-urile originale instalate, rămân originale; editarea directă a fișierelor macOS originale este interzisă în această direcție de lucru. OCLP original poate aplica suportul său original când hardware-ul îl necesită. OpenCore/EFI rămâne fundația hardware separată, versionată și aprobată de proprietar, niciodată scrisă automat. HAO deține învelișurile, translația, interfețele ABI, activarea și artefactele derivate; nu afirmăm că discul APFS rezultat este o instalare Apple stock identică octet cu octet.

Un singur pachet HAO modular și versionat trebuie să susțină install, verify, repair, actualizarea HAO independentă și, în final, update/upgrade macOS. Recuperează reparațiile anterioare demonstrate, retrage variantele eșuate/redundante fără reziduuri și reconciliază dinamic dependențele. Nu importa integral un snapshot experimental D. Păstrează semantica nativă, securitatea și rollback-ul. Vezi [GG-ARCH-2.3 și addendumul din 5 decembrie](../governance/ARCHITECTURE.ro.md).

## Milestone fizic actual

| Domeniu | Rezultat raportat | Limită rămasă |
|---|---|---|
| Boot și login | Imagine și desktop recuperate; snapshot K1 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A | Acoperirea regresiilor viitoare boot/GMUX și SecurityAgent |
| Capacitate disc | APFS 51,3 GB → 255,85 GB; 204,6 GB liberi imediat după extindere; fsck_apfs exit 0, UUID-uri păstrate; boot ulterior | Extindere automată sigură în installer |
| ABI boolean / IconServices | Definiții v2 aplicate, zero refuzuri raportate înainte de g2, însă agentul se închidea | A/B cauzal individual R4 nedemonstrat |
| Binary Archive | g2 activează eșecul legitim al arhivei incompatibile la frontiera grafică existentă; 84/84 probe izolate, apoi agent utilizator stabil și zero crash-uri sliceIDForDevice în fereastra raportată | Nu înseamnă suport integral arhive sau dovada randării prin el însuși |
| Kepler | K1: oracol fizic controlat GT 650M 4/4, Bluetooth/Wi-Fi 341/417 pixeli alfa; martor g2/dezactivat 0/4 | Oracolul Intel 0/4 este preexistent; acoperirea GPU generală deschisă |
| Desktop | Proprietarul raportează pictograme recuperate Finder, Dock, Aplicații, Setări; simboluri bara de meniu și imagini widgeturi desktop vizibile; colțuri active funcționale | Control Center FAIL; simbol/stare Wi-Fi inexactă; verificări de interacțiune și stabilitate îndelungată rămase |

Observațiile recente ale proprietarului înlocuiesc descrierea anterioară g2 cu pictograme goale. Checkpointul K1 a fost construit și instalat cu rollback g2 conservat. Executorul raportează numai trei fișiere HAO modificate pentru K1. Tranzacțiile g2/K1 raportează zero modificări ale fișierelor macOS originale, OCLP, PSP sau EFI și zero reconstrucții noi shared cache/Cryptex/KC. Rezultatele pentru intrările protejate și tranzacții sunt bonuri raportate, nu un audit independent integral, octet cu octet, al discului pentru această publicare.

## Checkpoint delimitat al reparațiilor active (nu manifest integral de producție)

| Rețetă / referință | Funcție | Stare |
|---|---|---|
| Genealogie R4R1 / provider Metal în cache | Layout descriptori corect la frontierele native legacy; păstrează login | Recuperare fizică anterioară și genealogie activă raportate |
| GG-ICON-XPC-R4 | Rezultat boolean îngust __ISProcessIsRoot; 26B131-2.haodefs | Aplicat, verificarea cauzală individuală deschisă |
| GG-METAL-ARCHIVE-R3 / g2 | Eroare reală înainte de deserializarea arhivei Apple-GPU incompatibile; frontiera la cerere identity | PASS fizic delimitat; snapshot 8020E1F3… păstrat ca rollback K1 |
| GG-METAL-KEPLER-R1 / K1 | Activare la cerere și lowering Kepler prin componente HAO; hook-uri specifice NVIDIA | PASS fizic delimitat pentru martorul NVIDIA și ameliorarea desktopului observată de proprietar |

Instalarea g2 a ajuns inițial într-o stare intermediară, deoarece finalizarea snapshot/Preboot nu era completă, apoi a fost finalizată cu succes; scrierea intermediară nu înseamnă boot reușit. Snapshotul System singur nu recuperează Data sau modificările independente Preboot/Cryptex. Păstrează bonurile exacte și referința efectiv bootabilă, nu un snapshot vechi eșuat doar pentru că îi corespunde numele. Nu declarăm aici o probă fizică de rollback integral al configurației K1.

## Pasul următor

**Control Center (GG-ISSUE-25 / GG-CONTROLCENTER-R1)** este noua sarcină activă. Păstrează g2/K1 constante, separă compilarea AIR/Metal de ABI Swift, reutilizează dovezile anterioare, închide lacuna cauzală R4 numai când este fezabilă o comparație punctuală sigură și validează separat simptomele rămase. [Registrul viu](../governance/ISSUES.ro.md) conține ordinea dependențelor și punctele deschise.

Corecția manuală APFS devine cerință nouă a installerului (GG-INSTALLER-APFS-RESIZE-R1): detectează dinamic geometria și Physical Store, salvează GPT, extinde APFS normal unde este posibil, corectează GPT doar după demonstrarea inconsistenței, păstrează identificatorii și celelalte partiții, verifică integritatea și nu micșora orbește containerul deja extins la rollback.

## Dovezi și publicare

Acest checkpoint sintetizează bonurile fizice datate ale proprietarului și executorului; bonul brut K1, inventarul integral al fișierelor protejate și captura nouă nu sunt incluse aici. [Dovezile Build C](../build-c/README.ro.md), [registrul B](../REGISTRU-TEHNIC-B.md), [dosarul tehnic](../ENGINEERING.md) și [galeria](../GALLERY.md) rămân dovezi istorice. Fotografiile noi se adaugă în galerie numai după primirea imaginilor reale și verificarea identificatorilor privați. Nu publicăm binare Apple, imagini de disc, jurnale private, credențiale sau payload-uri donatoare proprietare în acest commit de documentație. Nu declarăm installer universal, OTA sau upgrade major finalizate.

HAO original: [lythka](https://github.com/lythka/hao-patcher). Direcție, teste fizice și adaptare: [StefanAlMare](https://github.com/StefanAlMare). Asistență de implementare anterioară: Codex (OpenAI); coordonare curentă: ChatGPT; implementare și cercetare punctuală curente: Claude. Păstrăm creditele și licențele upstream/terțe.
