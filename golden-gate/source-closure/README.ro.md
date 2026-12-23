# Completarea surselor — cod, proveniență și reproducibilitate

[Installer E3 · 26C62 în VM](../installer/e3-source/STATUS.ro.md) · [Reconstrucția surselor](../installer/e3-source/BUILD.ro.md) · [Dovezi](../installer/e3-source/EVIDENCE.json)

Run-15 a necesitat intervenții de diagnostic și repornire manuală. Ramura curată și instalarea fizică rămân necalificate.

[Installer E2 · De la USB virtual la desktop](../installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](../installer/e2-source/BUILD.ro.md) · [Cronologie](../installer/CHRONOLOGY.ro.md) · [Dovezi](../installer/e2-source/EVIDENCE.json)

Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

[MacBookPro9,1 · S26 · investigație încheiată](../build-e/s26-source/README.ro.md) · [Istoric complet](../build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](../build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](../build-e/s26-source/BUILD.ro.md) · [Dovezi](../build-e/s26-source/EVIDENCE.json)

Cele 37 de patch-uri reconstruiesc exact arborele sursă L18. Reproducerea binarului pe alt Mac și reconstruirea integrală a imaginii S5 depind de intrările descrise în ghid.

**Istoric până la S24**

[MBP9,1 S24 · SATA intern](../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../build-e/s23-source/BUILD.ro.md)

S24 · Sursa L17 a fost reprodusă. Biblioteca Wi-Fi x86_64 coincide octet cu octet. SDK 26.5 nu poate compila întregul L17, iar r5k compilat local diferă de exemplarul raportat.

[Audit global A–E și Core 2](GLOBAL-AUDIT.ro.md) · [Lista consolidată în SOURCE-CLOSURE](SOURCE-CLOSURE.json).

[Construire pas cu pas](../BUILD-GUIDE.ro.md) — surse, cerințe, comenzi, rezultate și limite.

[Sursele și artefactele MBP9,1 S8](../build-e/s8-source/STATUS.ro.md). Sunt disponibile cele șapte binare consemnate în S8 și verificarea independentă a arborelui sursă L6. Intrările producătorului Cryptex, recompilarea independentă a binarelor macOS și calificarea revenirii rămân deschise.


[English](README.md) · [Exportul R4](../build-e/r4-source/README.ro.md) · [Index tehnic](../TECHNICAL-INDEX.ro.md)

**Obiectiv:** fiecare reparație proprie are sursa exactă, contractul de compilare și dovezile. Sursele terțe se conservă sau se fixează la o revizie upstream imuabilă, cu licența originală și atribuirea autorului. Un binar instalat, un arbore candidat și o compilare reproductibilă reprezintă niveluri de dovadă diferite.

[Registrul structurat al completării surselor](SOURCE-CLOSURE.json) este inventar de recuperare și dependențe, nu rețetă instalabilă. Exporturile R3 și R4 verificate rămân intacte.

## Muncă proprie și cu proveniență mixtă, de recuperat

| ID | Material | Stadiu |
|---|---|---|
| SRC-01 | Lowerer Metal exact | Cinci surse istorice verificate. Compilarea independentă macOS reproduce exact 50d01dad. Bonul execuției istorice rămâne restant. |
| SRC-02 | Definiții de orientare | Regenerare istorică independentă min/fam bit-identică: 2/2 digesturi unități și 2/2 definiții, familia concordă cu R4 publicat. Selecția ABI și bonurile fizice distincte. |
| SRC-03 | Daemon NTFS și integrare | Sursa R3 și șablonul compilare/launchd extras publicate. [Bonurile istorice R3](recovery-20261211-mbp91-r1/SRC-03-ntfs/R3-DEPLOYMENT-READBACK.json) consemnează patru prefixe SHA-256 instalate. Rămân de recuperat amprentele complete, bonul original de compilare și identitățile exacte ale dependențelor MBP. |
| SRC-04 | Swift Build nativ Intel | Upstream 2d847030; 78bee270 este prefixul SHA-256 al binarului serviciului nativ. Migrările istorice C/D/E și sursele C-LD recuperate; build/lock exact și bonurile brute specificate restante. |
| SRC-05 | Metal ABI și Cryptex | Producer comun, Login ABI/SkyLight link-only și contract istoric parțial recuperate. HOLD R7R6 neschimbat. Intrări comune complete și rollback coerent deschise. |
| SRC-06 | Identitatea HAO | Surse ordonate r5e–r5h publicate; r5g bit-identic raportat de executant. Reconstruire independentă restantă. |
| SRC-07 | Motor comun actualizare / OfflineKit | Reproducere exclusiv sursă RT4–RT4.4 5/5, o bază și patru delte; Snapshot reținute pentru confidențialitate, contract OfflineKit separat și calificări installer/update restante. |
| SRC-08 | Set IF și generator | 1.899 digesturi unități locale verificate; verificator set exact release oficial publicat, încă nerulat pe octeții oficiali. Generatorul upstream original deschis. |
| SRC-09 | Reproducere sursă R3/L1/L2 | 22 patch-uri ordonate și 10 părți arhivă upstream publicate. Replay independent și build binar deschise. |
| SRC-10 | Framebuffer K1f-ds4 / K1g | Surse principale, contract build și șapte manifeste A1 publicate. Intrări istorice și replay independent restante; K1g neacceptat. |
| SRC-11 | Core 2 Penryn și construire platformă | R4: bonuri aplicare/verificare, serie ordonată și log C2-L1, flag-uri PCQ/Xgc, lock Swift original și matrice recuperate. Sursa GoldenGateStart indisponibilă; replay exact și rollback fizic deschise. |

### Proveniență recuperată

Cele 21 de fișiere publicate ale lowererului candidat au fost comparate cu [rețeta inițială a lui lythka](https://github.com/lythka/hao/tree/1e2ab1462c2b1f1c2a39ce2d92c88bb7d6cdcc2d/patches/golden-gate-metal-framebuffer): **16 obiecte Git identice**, cinci diferite sau locale. Aceasta nu demonstrează că acel candidat a produs binarul instalat cu SHA-256 `50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b`. Rețeta istorică include o modificare de driver Apple; activarea ei nu este autorizată în Build E.

[Sursa adaptorului Metal ABI](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/reference/adapter.m) și [garda arhivei](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/source/archive_guard.h) coincid deja cu amprentele surselor G5 raportate. Coincidența celor două surse nu demonstrează compilarea completă a providerului și integrarea în cache. [Sursa identității păstrate](../build-e/r3-source/export/R3-active/01-libhao_identity/base/identity/native_bundle_identity.gg.c) coincide cu baza din [bonul R5ID](../build-e/r4-source/evidence/research/Proba-R5ID-20261208-021643.txt), care raportează reproducerea identității instalate R3/R4. Nu declarăm recompilare macOS independentă.

## Dependențe upstream și terțe

| Dependență | Sursă și stadiu |
|---|---|
| Runtime HAO | [Sursa originală arhivată și seria locală exactă](../build-e/r3-source/export/R3-active/00-hao-core/). |
| FAT/exFAT | [Rețeta MIT originală completă](vendor/hao-fat-exfat/README.ro.md), declarația, trei fișiere și testele, la `eb2beab7`. Referință de sursă, fără activare automată. |
| Datele IF HAO | [Release oficial](https://github.com/lythka/hao-runtime/releases/tag/v0.0.1-beta.1) și digestul activului publicat fixate; digestul arhivei IF locale consemnat separat. Octeții activului și generatorul rămân de recuperat. |
| macFUSE 5.5.0 | [Revizia sursă exactă](https://github.com/macfuse/macfuse/tree/60ce6003f470896a0dfb6bf6649360d8484d2a65), reviziile submodulelor și digestul release-ului oficial fixate. Extensia kernel este closed-source conform upstream; folosim dependența oficială, nu o pretinsă reproducere din surse. |
| NTFS-3G | [Sursa de referință 2022.10.3](https://github.com/tuxera/ntfs-3g/tree/78414d93613532fd82f3a82aba5d4a1c32898781). Candidat de compilare consemnat separat, nu confirmarea versiunii portului MacPorts instalat. |
| Swift Build | [Upstream istoric fixat](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); bonul MBP și arborele urmărit Core2 concordă. Proveniența instalată curentă și contractele specifice platformei rămân deschise. |
| SDK Apple / donatori macOS | Numai intrări locale autorizate. Fără redistribuirea software-ului proprietar, imaginilor donatoare sau EFI personal. |

Pregătește rețeta FAT/exFAT de la autor, cu toate sumele verificate. [Instrucțiuni](../../tools/upstream/README.ro.md) · [Notificarea MIT](vendor/hao-fat-exfat/LICENSE).

```sh
python3 tools/upstream/prepare.py fat-exfat
python3 -B -m unittest discover -s golden-gate/source-closure/vendor/hao-fat-exfat/tests
```

Testul generării octet cu octet prin `plutil` necesită utilitarul Apple compatibil pe macOS. Comanda nu instalează rețeta. Celelalte dependențe păstrează licențele proprii; reviziile Git și activele oficiale fixate nu constituie pachet binar complet redistribuibil.

## Acceptanță

Pentru fiecare arbore recuperat consemnează proveniența, revizia exactă sau SHA-256 original, modificările locale, dependențele, compilatorul/SDK, amprentele produselor și testele. Conservă separat dovezile originale de copiile anonimizate. Reconciliază numai dependența lipsă; nu recompila componente neschimbate doar pentru colectarea surselor. Nu declara colecția completă înaintea închiderii lipsurilor codului propriu sau a consemnării unei limitări precise și verificabile.

Inventarul nu autorizează scrieri EFI, instalare, înlocuire Cryptex sau modificarea macOS/OCLP/PSP originale.

## Completare 9 decembrie — două platforme

[Surse R6E](../build-e/r6e-source/README.ro.md): întreaga predare text publicabilă, seria runtime reconstruită offline, adaptor/cache, NTFS r3 și candidații separați. Sursa completă K1f-ds4, generatorul definițiilor, r5f, producerul R7R4 și toolchain-ul exact rămân de recuperat.

[Surse Core 2](../core2/SOURCE-STATUS.ro.md): patru delte Penryn verificate, 36 intrări pre/post verificate, manifest arbore sursă. Nu demonstrăm reproducerea integrală a binarelor sau a grafului Git local. Dovezile Golden brute private nu sunt redistribuite. Inventarul JSON rămâne complete=false.

## Completare 10 decembrie — Core 2 R122 (istoric; vezi Recuperare R1 mai jos)

[Dosar R122](../core2/archive/source-review/R6-R122/README.ro.md) · [Matrice afirmație/sursă/dovadă](../core2/archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Intrările sursă verificate includ PCQ/Xgc, Kepler r3, CoreWiFi/CoreSpotlight și JSC-AVX; rezultatele fizice sunt delimitate, nu reproducere integrală. Manifestul exact al intrărilor comune și contractele de linkare, bonurile fizice, bonul ISA LS-SLICE, sursele matricei GG-C2-68 și compilarea/fixture C2-L1, precum și sursa originală GoldenGateStart rămân restante. Nu solicita materiale recuperate deja în R85/R122. EFI și implementarea SimpleBCM nepublicate. SOURCE-CLOSURE.json rămâne incomplet; regula permanentă de reconciliere a handover-ului din [AGENTS.ro.md](../../AGENTS.ro.md) se aplică tuturor platformelor.

## Completare 10 decembrie — MBP9,1 S3/K1g

Recuperări raportate de executant; ZIP R1 nu a putut fi deschis direct. Șapte manifeste fără corespondent de cale Git exactă; digesturi SHA-256 așteptate inaccesibile. Corectarea inventarului și redactărilor originale restantă. [Audit predare](../build-e/s3-k1g-source/README.ro.md).

## Actualizare A1 — șapte manifeste recuperate (10 decembrie, 17:55 EET)

Omisiunea celor șapte manifeste este închisă: 11/11 checksum A1, 7/7 manifeste, 1.860 intrări inventar și 514/514 redactări reconciliate. Manifestele sunt publicate cu identitățile Git exacte ale octeților livrați. Nu închide SRC-02/SRC-10 sau integrarea completă a surselor R1. Metadatele integrale corectate rămân în arhiva A1 primită. [Audit A1](../build-e/s3-k1g-source/INTAKE-AUDIT.json).

## 10 decembrie — actualizare recuperare surse R1/R2

Accesul la membrii ZIP R1 este acum disponibil. Seria sursă ordonată R3→L1→L2 (22 patch-uri) este publicată. Utilitarul de reproducere sursă nu a fost rulat încă integral. Audit manifest rădăcină R1: 90 căi directe, 22 referințe digest, 1.049 intrări nereconciliate (812 dovezi). R2: 139 fișiere publicate exact, 21 căi alias, 31 materiale păstrate privat și lista checksum rădăcină conservată în arhivă. Este inventar de acoperire, nu reproducere completă a surselor sau binarelor. Lowerer, Swift Build, generator IF, NTFS instalat, SkyLight link-only și R7R6 rămân deschise. Fără modificări Core 2.

[Reproducere runtime](../build-e/reproduction/RUNTIME-REPLAY.json) · [R2](../build-e/s4-source/README.ro.md).

## Reconciliere R1 — arhiva integrală

1.161/1.161 SHA-256 verificați. Inventarul celor 1.162 membri separă materialul publicat exact, aliasurile de conținut și materialul rămas pentru revizuire. Închiderea completă a surselor rămâne deschisă; imaginile Apple, materialul restricționat și datele private nu se publică. [Inventar R1](../build-e/s3-k1g-source/R1-ARCHIVE-RECONCILIATION.tsv) · [Verificator local](../build-e/reproduction/verify_public_intake.py).

**Actualizare reconciliere:** 105 căi exacte existente + 127 membri publicați exact în inventarul de reconciliere + 64 aliasuri = 296 membri reprezentați; 866 membri reținuți pentru revizuirea dovezilor, metadatelor, materialelor istorice și limitelor de confidențialitate/drepturi. Nicio intrare nu mai este marcată PENDING_SOURCE_REVIEW; lotul final de 77 a dat 75 fișiere exacte, un alias și un hold EFI. Aceasta nu închide lacunele tehnice sau calificarea fizică.

## 10 decembrie — recuperare locală centralizată

Inventarul iMac localizează binarul istoric framebuffer exact și arhiva sursă candidat (SRC-01), constructorul/bonul R7R6, arhiva IF originală, wrapper-ele RT4.3 Snapshot și arhiva Core 2 R6.2 și arborele sursă C2-L1. Localizarea nu demonstrează încă proveniența sursă–binar. [Sursa istorică Xcode Locations](historical-toolchain/GoldenGate-Xcode-Locations.command.txt) și [proveniența](historical-toolchain/PROVENANCE.json) sunt disponibile ca referință istorică redactată pentru confidențialitate, neadmisă pentru instalare. Sursa exactă Swift Build, proveniența lowerer, generatorul și calificarea fizică rămân deschise. La acest checkpoint istoric al predării nu s-au declarat rezultate fizice noi; proiecția ulterioară R7/R163 este consemnată mai jos. Inventarul local privat nu se redistribuie.

## Recuperare R1 — fișiere recuperate, 10 decembrie

[Predare auditată](recovery-20261210/INTAKE.json) · [Manifest arhivă framebuffer](recovery-20261210/framebuffer-candidate/ARCHIVE-MANIFEST.json) · [Constructor și bon HOLD R7R6](recovery-20261210/cryptex-r7r6/Result-PROJECTION.json) · [Audit IF](recovery-20261210/IF-ARCHIVE-AUDIT.json) · [Dovezi Core 2 R6.2/R7](../core2/archive/source-review/R6.2-R7-recovery/README.ro.md). 19/19 identități selectate și 17/17 checksum-uri R6.2 verificate. 68 fișiere framebuffer istorice distincte: 63 deja prezente, cinci candidați suplimentari publicați; buildul exact al lowererului rămâne deschis. Arhiva IF locală concordă cu toate cele 1.899 digesturi publicate; generarea upstream rămâne deschisă. R7R6 este HOLD istoric, nu admitere boot. R7 raportează R6G instalat; R163 are rezultate ulterioare delimitate, nu calificare fizică integrală. Nu se distribuie EFI sau payload Apple restricționat.

[Corespondența surselor framebuffer și procedura de refacere](recovery-20261210/framebuffer-candidate/README.ro.md): toate cele 68 de conținuturi arhivate distincte au obiecte Git concordante; proveniența exactă lowerer instalat rămâne deschisă.

**Referință curentă pentru închiderea surselor Core 2:** [Proiecție R163](../core2/archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). Bonurile ISA LS-SLICE și calificare C2-L1 au fost recuperate; nu se solicită din nou. Bonurile brute aplicare/verificare GG-C2-70/71, GG-C2-68 și compilare Swift/Xcode, flag-urile exacte de linkare PCQ/Xgc, sursa originală GoldenGateStart, intrările compilării C2-L1 și rollback-ul fizic rămân deschise. Închiderea surselor rămâne incompletă.

## 11 decembrie — SRC-04 identitatea sursei upstream Core 2

Commitul local recuperat [2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09) și arborele `bb993399bfcc4034a8e12d397c883143df244fa2` concordă cu upstream oficial Swift Build. Toate cele 1.310 căi urmărite, moduri, tipuri de obiect și SHA-uri concordă, zero diferențe. [Audit independent](recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json) · [Ghid de construire](../core2/BUILD.ro.md). Păstrează licența upstream Apache 2.0 cu Runtime Library Exception; fără duplicare de surse. Contractul de compilare/linkare, dependențele, bonurile brute, revizia MBP și calificarea fizică rămân deschise.

## 11 decembrie — reconcilierea contractelor existente

[Audit Swift Build MBP91 și NTFS R3](recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json). Bonul istoric MBP Swift Build nativ identifică aceeași revizie upstream ca Core2 și șapte dependențe rezolvate; checkout-ul swift-system observat în inventarul Core2 diferă, deci nu se confundă lock-urile platformelor. Constructorul NTFS R3 conține flag-urile, framework-urile, semnarea ad hoc și șablonul launchd. Readback-ul instalat și intrările restante rămân deschise. Fără rezultat fizic nou sau instalare.

## 11 decembrie — reproducere sursă ORIENT (SRC-02)

[Audit independent](recovery-20261210/orient-replay/REPLAY-AUDIT.json) · [Utilitar reproducere](recovery-20261210/orient-replay/replay_orient.py). Obiectele Git originale generator/predecesor verificate; 8 înregistrări de bază reproduse, 9 min și 50 fam regenerate. Ambele SHA-256 unitate și definiție completă concordă cu manifestul istoric; familia este exact obiectul Git R4 publicat. Un singur rând din corp modificat la fiecare. Listele recuperate provin din candidații publicați, nu dintr-o nouă inferență ABI Apple. Din rădăcina repository-ului:

```sh
python3 golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py
```

Reproducere exclusiv sursă; fără modificări pe țintă sau calificare fizică nouă.

## 11 decembrie — predare surse GitHub MBP91 R1

[Predare verificată](recovery-20261211-mbp91-r1/README.ro.md) · [Corespondențe 120 materiale](recovery-20261211-mbp91-r1/INTAKE.json) · [Reproducere surse RT4](recovery-20261211-mbp91-r1/installer-rt4/REPLAY.json). Arhivă și 122/122 checksum-uri verificate; 120/120 materiale clasificate, 100 reprezentate public, 20 jurnale brute de disc păstrate privat. Cele 68 de conținuturi framebuffer existau deja. Materiale noi: șabloane NTFS compilare/launchd, linkare Login ABI R4 și stub SkyLight link-only, metadate istorice step10 și RT4–RT4.4 reconstruite 5/5. Fără calificare fizică nouă sau dovadă sursă–binar instalat.

## 11 decembrie — arhivă MBP91 R1 extinsă

**11 decembrie — delta surse MBP91:** 142/142 checksum-uri, 140/140 rânduri manifest; 120 materiale anterioare neschimbate, 20 suplimentare auditate. Cinci surse lowerer verificate față de payload-ul istoric; reconstruire binară exactă raportată de Claude, bonul original de execuție era restant la acel checkpoint. Swift Build 78bee270 este prefix digest binar, nu revizie Git. Sursele istorice migrare toolchain/LD recuperate. [Audit și limite](recovery-20261211-mbp91-r1-delta/README.ro.md). [Audit surse lowerer](recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Clasificare materiale](recovery-20261211-mbp91-r1-delta/INTAKE.json). Nu se mai solicită cele cinci surse lowerer sau un commit Swift inexistent.

## 11 decembrie — recuperare surse Core 2 R4

[Arhivă auditată](../core2/archive/source-review/R4-recovery-20261211/README.ro.md) · [Corespondențe 92 materiale](../core2/archive/source-review/R4-recovery-20261211/INTAKE.json). Toate cele 92 SHA-256 concordă cu manifestul; 85 texte reprezentate public, două binare și un avertisment cheie SSH păstrate privat, patru fișiere goale reprezentate prin metadate. Antetele celor 14 patch-uri C2-L1 concordă cu logul original; 26 tranziții index acoperă 12 căi modificate, zero neconcordanțe la capete față de cele două manifeste de 1.089 intrări. Bonuri GG-C2-70 PASS și GG-C2-71 14/0 recuperate. Lock Swift original și log build reușit recuperate (Core2 swift-system 1.9.1). GG-C2-81 final 3/0 în domeniul aplicațiilor; SwiftPM xcodebuild rc74 separat. GG-C2-68 oprit, rollback neexecutat. Fără probă fizică nouă sau build binar independent.

**11 decembrie — distincție writer IF (SRC-08):** [Writer oficial de referință fixat](https://github.com/lythka/hao-runtime/blob/e0422273b6c78d35b065c903c2342cb3205b5286/tools/hao_ifunit.py) există cu același obiect Git la HEAD main verificat. Scrie și validează unități din records TSV și UUID-ul bibliotecii; generarea/selecția intrărilor specifice release-ului de 1.899 unități și verificarea independentă a asset-ului oficial rămân deschise. [Dovadă](recovery-20261210/IF-WRITER-UPSTREAM-REFERENCE.json). Nu se mai solicită writer-ul ca generator lipsă.

## 11 decembrie — delte istorice ICON-R4

[Recuperare și ghid de reproducere](recovery-20261211-icon-r4/README.ro.md) · [Audit](recovery-20261211-icon-r4/AUDIT.json). Două delte exacte conservate; composer reprodus independent bit-identic. Transaction necesită preimaginea istorică; sursa R3 actuală nu este echivalentă. Doar arhivă istorică, fără instalare sau calificare fizică nouă.

## 11 decembrie — predare arhivă istorică Tahoe

[Audit de conținut și legături către surse](recovery-20261211-tahoe-files/README.ro.md). Douăzeci de fișiere existente concordă (11 exacte, 9 doar anonimizate); opt surse/texte pas 16 recuperate cu ghid de compilare temporară. Dovezi macFUSE și First Launch istorice adăugate. Celelalte arhive imbricate și readback-ul instalat rămân deschise.

**11 decembrie — etapa A, pașii 2–4:** [55 membri verificați și ghid de verificare a sursei](../etape-a/steps-2-4-recovered/README.ro.md). Zece surse finale exacte referite în commitul istoric, două ținte intermediare și constructorul Step 4 original recuperate. Recompilarea independentă rămâne deschisă.

**11 decembrie — etapa A, pașii 14–15:** [Sursa colectorului și dovezi](../etape-a/steps-14-15-recovered/README.ro.md). Colector Step 14 original recuperat cu anonimizarea țintei. Bonuri și manifest Step 15 concordante; scriptul și șablonul launchd rămân lipsă, fără observație capturată sau reparație fizică demonstrată.

**11 decembrie — checkout HAO original:** [Audit index Git și surse candidate](../etape-a/steps-2-4-recovered/CHECKOUT-AUDIT.json). Toate cele 2.104 intrări index concordă cu arborele HAO original; zece fișiere delta inspectate concordă cu integrarea istorică existentă. Profilul detectării inițiale recuperat, nu profil instalat. Modificările de aceeași dimensiune nu sunt integral excluse.

**11 decembrie — contract construire artefact hardware Step 3:** [contract intrări/ieșiri din bonul original](../etape-a/steps-2-4-recovered/STEP3-BUILD-CONTRACT.json). Zece surse verificate exact SHA-256 și digestul bonului original concordant; 404 intrări de ieșire consemnate. Utilitar și instrucțiuni construire/verificare fără instalare, nerulate pe macOS.

## Completarea funcțională curentă — decizia proprietarului, 11 decembrie

[Baze active și familii de surse](ACTIVE-BASELINES.ro.md) · [Index prelucrabil automat](ACTIVE-BASELINES.json). Prioritate reconstrucției/calificării surselor active. Lacunele istorice rămân consemnate, dar nu blochează dacă nu sunt necesare reproducerii active. Delta instalată MBP și maparea curentă Core2 rămân deschise. Fără activare automată sau afirmație de release complet.

## R5 — conservare și verificarea surselor

Arhiva workspace conservată a fost verificată integral după SHA-256 și inventariată la sursă. Step 2 are 14/14 identități confirmate din cele două arhive. Inventarul workspace păstrează rezultatul separat de 8/14. [Corespondențele Stage A](../etape-a/steps-2-4-recovered/INTAKE.json). Step 3 are 5/6 în arhivă și 6/6 cu ținta istorică deja publicată. Constructorul Step 5 coincide cu copia publicată. [Dovezi](recovery-20261211-tahoe-files/INTAKE.json) · [Contract istoric Step 3](../etape-a/steps-2-4-recovered/STEP3-BUILD-CONTRACT.json).

Pentru fiecare predare tehnică, leagă delta publicabilă de intrările canonice și dovezile de retenție existente. În bon consemnează dependențele ACTIVE după cale și identitate, referințele ARCHIVE și motivul/condiția de ridicare pentru HOLD. Publicarea nu schimbă clasificarea locală. Curent Codex execută separat transferurile și verifică restaurarea.

[Reproducere exactă lowerer 50d01dad](recovery-20261211-mbp91-r1-delta/lowerer/MACOS-REPLAY.json), cu [invocare documentată](recovery-20261211-mbp91-r1-delta/README.ro.md#reproducerea-macos-exactă). Bonul execuției istorice rămâne separat.
