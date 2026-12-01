# Golden Gate — HAO | Contract de arhitectură

**GG-ARCH-2.2 · în vigoare din 2026-12-01** · [English](ARCHITECTURE.md) · [Instrucțiuni agenți](../../AGENTS.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

Acesta este contractul normativ de proiectare și lucru al adaptării independente Golden Gate a proiectului HAO al lui lythka. Universal înseamnă suport bazat pe capabilități, dezvoltat și testat pe platforme Intel, nu afirmația că toate sistemele Intel funcționează deja.

## 1. Domeniu și reguli invariabile

- Installer curat, bootabil, pentru Mac-uri Intel originale și Hackintosh-uri Intel; asamblare directă pe destinație goală, fără clonarea unui disc finalizat. HAO independent de OCLP original opțional. Actualizări HAO și update-uri/upgrade-uri macOS viitoare cu păstrarea datelor, în final prin Software Update nativ.
- HAO deține adaptările noastre de compatibilitate la nivel de sistem. OCLP, PatcherSupportPkg și binarele/payload-urile originale OCLP sunt intrări imuabile, verificate. Adaptoarele și selecția aparțin HAO; fără modificări ale artefactelor OCLP. Dacă OCLP original nu poate opera pe o țintă, consemnează blocajul. Nu falsifica build-ul OS pentru a ascunde incompatibilitatea.
- EFI este gestionat exclusiv de utilizator, inclusiv pe mediul de instalare: raportează sau propune configurații, fără scrieri automate. Nu modifica volume funcționale, EFI, partiții sau ramuri fără legătură, fără autorizare specifică.
- Păstrează Build C validat și snapshot-urile validate ulterior ca referințe independente. Nu propaga rezultate experimentale sau starea specifică unui utilizator în rețetele de producție. Păstrează atribuirea, licențele și dovezile istorice.

## 2. Straturi logice și responsabilitate

| Strat | Responsabilitate |
|:--|:--|
| Infrastructură Intel | Kernel Intel și donatori cu versiuni fixate, BootKC/SystemKC/AuxKC după caz, boot/Preboot/Recovery și drivere native, compatibilitate kernel–kext–framework |
| Runtime HAO | Execuție ARM64/ARM64e pe x86_64, loader/JIT/AOT, ABI, thunk-uri/callback-uri, dyld/HaoExec, interoperabilitate cu bibliotecile Intel native |
| Compatibilitate HAO de sistem | Servicii/framework-uri de sistem, Swift/Objective-C/C++, grafică inclusiv AIR/Metal/MPS/RenderBox, interfețe către componente native și OCLP originale |
| Compatibilitate hardware | Inventar de capabilități fizice, selecție drivere, determinarea necesității OCLP original și integrare condiționată |
| Ciclul de viață | Un motor de integrare pentru Installer, Update, Repair, Verify, Recovery |

Definește proprietarul fiecărui fișier/hook modificat; detectează conflictele și stabilește ordinea deterministă. Straturile sunt limite conceptuale, nu instrucțiuni de restructurare imediată a întregului cod. Un translator ARM userspace nu translatează implicit kernelul și toate driverele.

## 3. Detectarea țintei și compatibilitatea

Inventariază pe destinație: CPUID și seturile de instrucțiuni (inclusiv cerințele AVX ale backendului ales), identificatori PCI ai GPU și topologia/GMUX, stocare, USB, audio, rețea, ACPI, platforma reală și separat SMBIOS/Board-ID declarate, T2 și mediul de boot. Condițiile fundamentate pe dovezi sunt obligatorii; elimină numai restricțiile nejustificate de model. Profil necunoscut = nevalidat. Lipsa root patch OCLP nu înseamnă lipsa infrastructurii Intel.

Menține și actualizează dinamic o matrice de compatibilitate versionată pentru fiecare combinație acceptată: build Golden, donator Intel, runtime HAO și contract ABI, OCLP și PatcherSupportPkg originale, KDK și MetallibSupportPkg după caz, instrucțiuni CPU necesare, condiții de boot/securitate și hash-uri/proveniență ale artefactelor. Nu presupune compatibilitate între build-uri și nu copia arbitrar binare donatoare.

### 3.1 Securitate și actualizări dinamice

**Politică obligatorie: securitate și actualizări dinamice, ritm de dezvoltare.** Securitatea trebuie să permită dezvoltarea și actualizările legitime, nu să înghețe o stare istorică a calculatorului.

- Detectează la rulare ținta autorizată reală, OS/build-ul, runtime-ul/ABI, hardware-ul, grupul de volume, snapshot-ul, căile și contul/rolul. Nu fixa UID/GID-ul unui dezvoltator, UUID-ul, identificatorul discului, calculatorul, snapshot-ul vechi, hash-ul runtime-ului sau revizia upstream drept criteriu permanent de eligibilitate. Păstrează identitățile și hash-urile exacte ca dovezi, proveniență și verificări limitate tranzacției. Condițiile tehnice reale specifice versiunii aparțin manifestelor/contractelor versionate.
- Pentru o actualizare autorizată, detectează versiunile curente și candidate, verifică proveniența și integritatea față de surse de încredere, evaluează modificările reale ABI/capabilități, regenerează artefactele dependente și reconciliază planul/bonul. Simpla diferență față de o valoare istorică declanșează reconcilierea, nu revenirea forțată la versiunea veche, rescrierea manuală a scriptului ori o confirmare redundantă. Nu accepta tacit octeți arbitrari. Păstrează autorizarea, autentificarea, identitatea codului, controlul accesului și verificările reale de compatibilitate tehnică; nu slăbi o legătură UUID/offset specifică unui kernel, regenereaz-o pentru kernelul efectiv.
- Verificările trebuie să fie proporționale cu riscul și interfața modificată. Reutilizează dovezile PASS valide; nu repeta matrici complete de teste fără motiv concret. Nu impune o succesiune artificială de pași lucrărilor independente. Continuă diagnosticul, lucrul asupra sursei, compilarea și testele izolate sigure, autorizate, dacă alt traseu este blocat. Suspendă numai scrierea sau activarea nesigură afectată de un risc concret de încredere, țintă, integritate ori compatibilitate, explică exact condiția și caută activ o cale sigură de continuare. Criteriile pentru producție și primul boot rămân valabile.
- Urmărește reviziile HAO upstream curente și permite actualizările controlate independente HAO/macOS. Separă detectarea, intrările verificate, adaptarea compatibilității, staging-ul, activarea și rollback-ul; actualizează dinamic manifestele devenite vechi în limitele autorizării. Nu instala artefacte neverificate și nu modifica OCLP/PSP originale, EFI sau politica de autentificare pentru a obține un PASS.

Determină relațiile System/Data/Preboot, stocarea fizică, destinația montată și snapshot-ul activ/selectat din metadatele curente live sau offline. Determină dinamic conturile și rolurile reale; verificarea privilegiilor reflectă operațiunea autorizată, nu un UID/GID personal fix. Reverifică identitățile detectate înainte de scriere; oprește tranzacția dacă ținta se schimbă sau devine ambiguă. Manifestul este imuabil pe durata tranzacției, nu între actualizări legitime ulterioare. Nu stabili încrederea doar calculând hash-ul a ceea ce este instalat. Păstrează proveniența verificată independent și constrângerile reale de format/ABI (inclusiv tabelele generate pentru kernel), regenerându-le pentru intrările noi compatibile. Permite detectarea read-only, compilarea și experimentele izolate pe configurații nevalidate, fără a confunda succesul experimental cu acceptarea pentru producție.

## 4. Rețete reproductibile și controlul regresiilor

Reutilizează `pipeline/`, `patches/`, `contract.json` upstream și formatele existente înainte de a adăuga extensii. Fiecare corecție permanentă trebuie să suporte aplicare controlată pe sistem instalat, aplicare offline pe destinație înainte de primul boot și aceeași operațiune pe ținta pregătită pentru update.

Consemnează ID/revizie stabilă a rețetei, cauză demonstrată, commit sursă, hash-uri exacte intrări/ieșiri și căi System/Data afectate, aplicabilitate, proprietar de fișier/hook, dependențe/ordine, conflicte și corecții înlocuite, precondiții, postcondiții, teste, regenerare cache/KC/snapshot, rollback. Reaplicarea sigură este obligatorie; păstrează metadatele APFS, fișierele comprimate și grupurile de hardlink-uri. Separă probele temporare, cache-urile generate și datele specifice utilizatorului. Folosește corect metadatele de validare existente; testele sursă, în VM și pornirea pe hardware sunt distincte.

Reevaluează corecțiile vechi ale simptomelor când apare o corecție generală. Elimină-le numai după o comparație controlată fără regresii pe căile CPU/GPU/hardware relevante. Preferă corecțiile cauzei în locul acumulării de workaround-uri. Protejează referințele funcționale.

### 4.1 Ritm de dezvoltare

Utilizează cel mai restrâns set de verificări semnificative pentru interfața modificată. Direcțiile independente pot avansa simultan în limitele autorizării. O probă eșuată ori o valoare istorică devenită veche nu blochează toate diagnosticele sigure. Repetă teste mai ample numai dacă dependențele s-au schimbat, dovezile sunt insuficiente sau riscul o justifică. Pragurile de producție nu reprezintă o succesiune obligatorie pentru fiecare experiment.

## 5. Installer

Analizează și reutilizează `hao create-installer`, `hao install`, `golden-assemble.sh`, Recovery, manifestele, contractele de build și reconstrucția shared cache upstream, unde sunt disponibile pentru revizia upstream fixată. Fluxul comun este **Detect → Plan → Prepare → Apply → Verify → Commit → Boot → Health Check**.

Discul țintă trebuie identificat fără ambiguitate; fără scrieri distructive neautorizate. Asamblează System/Data și structurile APFS/Preboot/Recovery necesare direct din surse autorizate pe destinație; se pot furniza artefacte HAO compilate și KC reutilizabile. Clonarea unui disc complet pregătit anterior nu este installerul final. Generarea KC Intel locală este un prag de cercetare, nu rezultat validat. Folosește Recovery independent, compatibil Intel, când este necesar; evaluează integrarea cu installerul Apple după ce funcționează asamblarea directă.

## 6. Ciclul de actualizare

Separă detectarea/ofertarea update-urilor Apple, preflight-ul de compatibilitate **înainte de orice staging**, descărcarea/autentificarea payload-ului, staging, boot-ul de instalare și migrarea datelor, integrarea offline HAO/Intel, OCLP original condiționat, regenerarea cache/KC/Preboot/snapshot, verificarea pre-boot, prima pornire și verificarea funcționării. Păstrează sistemul anterior până la validarea celui nou, unde este fezabil.

Înainte de o actualizare autorizată, detectează dinamic versiunile și identitățile instalate și candidate, verifică proveniența și diferențele de contract, reconstruiește intrările dependente și generează planul curent. Manifestul rămâne stabil pe durata execuției, dar nu blochează următoarea actualizare.

Noua țintă trebuie să fie compatibilă înaintea primei porniri normale. Nu te baza exclusiv pe un helper post-login. Cercetează separat catalogul/ofertarea, aplicabilitatea payload-urilor OTA specifice arhitecturii, execuția installerului și migrarea. Recomandă evitarea actualizărilor automate sau a staging-ului necontrolat până la validare. Upgrade-ul prin installer complet cu păstrarea Data este un prag util, **nu dovada unui OTA nativ**. Nu declara OTA funcțional înaintea demonstrării între două build-uri compatibile identificate.

## 7. Recovery, integritate și securitate

Recovery nu trebuie să depindă de instalarea HAO reparată. Rollback-ul trebuie să trateze snapshot-urile System, Data/migrările, Preboot/KC și bonurile HAO; snapshot-ul System singur nu garantează recuperarea. Testează efectiv procedura de recuperare. Păstrează integritatea fișierelor, consemnează hash-uri; verificarea proiectului nu este sigiliul criptografic original Apple. Documentează separat implicațiile SIP, AMFI, authenticated-root, Secure Boot, T2, FileVault, firmware și alte cerințe de securitate. Nu ascunde reducerea protecțiilor. Utilizează surse Apple autorizate; nu redistribui artefacte proprietare Apple sau dovezi private.

**Securitate dinamică:** aplică secțiunea 3.1. Separă autorizarea, integritatea și compatibilitatea reală de valorile istorice. Nu transforma restricțiile experimentale în politică globală.

## 8. Ordinea validării și criterii de trecere

Începe cu o țintă Intel fără root patch OCLP pentru izolarea HAO. Validează apoi MacBookPro9,1 (HD 4000, GT 650M, GMUX), un Hackintosh Intel fără root patch-uri și unul care le necesită, apoi alte familii CPU/GPU. T2 și procesoarele fără AVX necesită criterii explicite separate de fezabilitate/validare. Pentru fiecare configurație: instalare curată, Setup Assistant/cont nou, restart, funcționalități hardware/de sistem de bază, teste de regresie. Pentru actualizare: două build-uri compatibile, păstrarea conturilor/datelor, verificarea primei porniri și testarea recuperării. Nu declara suport universal pe baza unui singur rezultat.

## 9. Protocol de lucru între sesiuni

Citește contractul canonic la începutul fiecărei sarcini. Folosește [AGENTS.ro.md](../../AGENTS.ro.md), [foaia de parcurs](ROADMAP.ro.md) și [șablonul checkpoint](HANDOVER.ro.md). Menține cronologia verificată și furnizează handover-uri punctuale cu revizia sursă exactă, modificări, dovezi, riscuri nerezolvate și pasul următor. Pentru lucrările în curs, compară soluțiile upstream AIR/ASTC/argument buffers/Metal pe căile Intel și NVIDIA, fără import automat. Protejează Build C și orice referințe ulterioare validate independent; continuă investigațiile runtime în desfășurare dacă nu există risc concret care impune intervenția.

### 9.1 Raportarea trebuie să accelereze dezvoltarea

**Condiție esențială: fiecare raport semnificativ trebuie să conducă la o acțiune de continuare.** Obiectivul proiectului este dezvoltarea, nu raportarea de dragul raportării. Un raport, diagnostic, rezultat al cercetării sau checkpoint este incomplet dacă doar descrie ce s-a întâmplat, fără a identifica o direcție utilă de continuare.

- Explică ce s-a schimbat, ce demonstrează dovezile și impactul asupra direcției efective de lucru. Recomandă apoi cel mai util pas concret sau o direcție de rezolvare, cu argument tehnic și prioritate. Identifică, după caz, componenta afectată, sursa/revizia relevantă, modificarea propusă ori testul care diferențiază ipotezele și rezultatul așteptat sau criteriul de decizie.
- La un eșec sau blocaj, investighează o cauză plauzibilă și propune o reparație punctuală, un test care diferențiază explicațiile concurente sau o cale alternativă fezabilă; nu repeta doar eroarea ori același pas eșuat. Dacă dovezile sunt insuficiente, identifică exact informația lipsă și modul în care obținerea ei permite progresul. Marchează ipotezele ca atare; nu inventa o soluție sau o validare doar pentru a completa raportul.
- Când scopul și autorizarea permit, execută acțiunile utile în aceeași sarcină și raportează rezultatele reale. În caz contrar, livrează un handover scurt, gata de utilizare, către sesiunea activă responsabilă (Current Golden pentru analiză/dezvoltare, Current Work pentru implementarea Work). Păstrează limitele existente de monitorizare read-only, autorizare, licențiere, OCLP/PSP și EFI. Nu pretinde livrarea unui handover fără confirmare.
- Prioritizează modificările care accelerează activitatea curentă, separă acțiunile imediate de cercetarea viitoare pentru installer/update și continuă direcțiile independente sigure când alta este blocată. Nu introduce un ritual nou de raportare, nu repeta teste validate fără motiv și nu întrerupe o investigație eficientă doar pentru a produce un raport. Monitorizarea condițională rămâne fără notificări dacă nu există o schimbare semnificativă ori o acțiune nouă utilă.

Proprietarul proiectului aprobă reviziile de arhitectură; actualizează simultan versiunile engleză și română. Contractul nu autorizează singur lucrări de implementare.
