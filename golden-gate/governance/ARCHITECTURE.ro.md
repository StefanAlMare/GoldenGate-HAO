# Golden Gate — HAO | Contract de arhitectură

> **Regulă canonică obligatorie — 14.12.2026:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy este direcție activă sub proiectantul șef, fără Work/Codex. Instalarea directă cu imagine utilizabilă, inclusiv neaccelerată, precedă cercetarea MetalPluginName. R2 înlocuiește R1; GG-ARCH-2.3, E0 și GG-PUB-1.0 rămân obligatorii.

> **Addendum operațional obligatoriu — GG-PUB-1.0 (11.12.2026):** aplică [politica publicării](PUBLICATION-POLICY.ro.md) și starea persistentă înaintea fiecărui handover sau publicări. Proiectantul șef conduce arhitectura și rutarea, auditează independent publicarea tehnică și redactează, proiectează, publică și verifică modificarea exactă EN/RO a homepage-ului, cu aprobarea proprietarului. Current Golden publică materialele tehnice și este singurul rol autorizat să coordoneze Work. Numai expeditorul desemnat transmite batch-ul. Decizia prevalează asupra atribuirilor operaționale anterioare.

**GG-ARCH-2.3 · în vigoare din 2026-12-02 · regula E0 păstrată** · [English](ARCHITECTURE.md) · [Instrucțiuni agenți](../../AGENTS.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

Acesta este contractul normativ de proiectare și lucru al adaptării independente Golden Gate a proiectului HAO al lui lythka. Universal înseamnă suport bazat pe capabilități, dezvoltat și testat pe platforme Intel, nu afirmația că toate sistemele Intel funcționează deja.

## 1. Domeniu și reguli invariabile

- Installer curat, bootabil, pentru Mac-uri Intel originale și Hackintosh-uri Intel; asamblare directă pe destinație goală, fără clonarea unui disc finalizat. HAO independent de OCLP original opțional. Actualizări HAO și update-uri/upgrade-uri macOS viitoare cu păstrarea datelor, în final prin Software Update nativ.
- HAO și OpenCore/EFI sunt straturile normale de compatibilizare, conform §11. OCLP, PSP și payload-urile lor originale instalate sunt intrări imuabile, verificate. Păstrează macOS original ca regulă; modificările directe ale fișierelor Apple originale sunt excepționale. Adaptoarele și selecția HAO nu modifică artefactele OCLP. Dacă OCLP original nu acceptă ținta, consemnează blocajul. Nu falsifica build-ul OS.
- EFI este gestionat exclusiv de utilizator, inclusiv pe mediul de instalare: raportează sau propune configurații, fără scrieri automate. Nu modifica volume funcționale, EFI, partiții sau ramuri fără legătură, fără autorizare specifică.
- Păstrează Build C validat și snapshot-urile validate ulterior ca referințe independente. Nu propaga rezultate experimentale sau starea specifică unui utilizator în rețetele de producție. Păstrează atribuirea, licențele și dovezile istorice.

## 2. Straturi logice și responsabilitate

| Strat | Responsabilitate |
|:--|:--|
| Infrastructură Intel | Kernel Intel și donatori cu versiuni fixate, BootKC/SystemKC/AuxKC după caz, boot/Preboot/Recovery și drivere native, compatibilitate kernel–kext–framework |
| Runtime HAO | Execuție ARM64/ARM64e pe x86_64, loader/JIT/AOT, ABI, thunk-uri/callback-uri, dyld/HaoExec, interoperabilitate cu bibliotecile Intel native |
| Compatibilitate HAO de sistem | Servicii/framework-uri de sistem, Swift/Objective-C/C++, grafică inclusiv AIR/Metal/MPS/RenderBox, interfețe către componente native și OCLP originale |
| Compatibilitate hardware | Inventar de capabilități fizice, selecție drivere, determinarea necesității OCLP original și integrare condiționată |
| OpenCore/EFI | Configurație boot/platformă/kernel/drivere, blocare și injectare kext-uri, patch-uri OpenCore; profil versionat, aplicare aprobată specific de proprietar |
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
- Urmărește reviziile HAO upstream curente și permite actualizările controlate independente HAO/macOS. Separă detectarea, intrările verificate, adaptarea compatibilității, staging-ul, activarea și rollback-ul; actualizează dinamic manifestele devenite vechi în limitele autorizării. Nu instala artefacte neverificate, nu modifica OCLP/PSP originale și nu schimba politica de autentificare pentru a obține un PASS. Orice aplicare OpenCore/EFI necesită autorizarea specifică a proprietarului.

Determină relațiile System/Data/Preboot, stocarea fizică, destinația montată și snapshot-ul activ/selectat din metadatele curente live sau offline. Determină dinamic conturile și rolurile reale; verificarea privilegiilor reflectă operațiunea autorizată, nu un UID/GID personal fix. Reverifică identitățile detectate înainte de scriere; oprește tranzacția dacă ținta se schimbă sau devine ambiguă. Manifestul este imuabil pe durata tranzacției, nu între actualizări legitime ulterioare. Nu stabili încrederea doar calculând hash-ul a ceea ce este instalat. Păstrează proveniența verificată independent și constrângerile reale de format/ABI (inclusiv tabelele generate pentru kernel), regenerându-le pentru intrările noi compatibile. Permite detectarea read-only, compilarea și experimentele izolate pe configurații nevalidate, fără a confunda succesul experimental cu acceptarea pentru producție.

## 4. Rețete reproductibile și controlul regresiilor

Reutilizează `pipeline/`, `patches/`, `contract.json` upstream și formatele existente înainte de a adăuga extensii. Fiecare corecție permanentă trebuie să suporte aplicare controlată pe sistem instalat, aplicare offline pe destinație înainte de primul boot și aceeași operațiune pe ținta pregătită pentru update.

Pentru OpenCore/EFI păstrează și manifestul profilului, planul și aprobarea aplicării, conform §11.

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
- Când scopul și autorizarea permit, execută acțiunile utile în aceeași sarcină și raportează rezultatele reale. În caz contrar, livrează un handover scurt, gata de utilizare, către sesiunea activă responsabilă (proiectantul șef pentru rutare strategică și coordonare tehnică; Current Golden pentru publicarea tehnică desemnată; Curent Codex pentru operațiunile generale locale delegate). Păstrează limitele existente de monitorizare read-only, autorizare, licențiere, OCLP/PSP și EFI. Nu pretinde livrarea unui handover fără confirmare.
- Prioritizează modificările care accelerează activitatea curentă, separă acțiunile imediate de cercetarea viitoare pentru installer/update și continuă direcțiile independente sigure când alta este blocată. Nu introduce un ritual nou de raportare, nu repeta teste validate fără motiv și nu întrerupe o investigație eficientă doar pentru a produce un raport. Monitorizarea condițională rămâne fără notificări dacă nu există o schimbare semnificativă ori o acțiune nouă utilă.

## 10. Evoluție controlată și compatibilitate dinamică

**Regulă strategică permanentă aprobată de proprietar, în vigoare din 2026-12-02.** Această secțiune completează GG-ARCH-2.2 și este obligatorie pentru toate direcțiile de lucru și build-urile viitoare.

### 10.1 Punctul zero al dezvoltării: Build E0

Finalizează asamblarea Build E din surse originale verificate și efectuează prima pornire fizică pe MacBookPro9,1. Înaintea oricărei corecții experimentale, inventariază și conservă configurația inițială integrală ca Build E0: System și Data, Preboot/Cryptex, shared cache, kernel collections și bindinguri, runtime HAO, identități stub/unități de interfață și AOT, OCLP/PSP instalate și o evidență read-only a EFI. Consemnează manifestul, hash-urile, logurile, hardware-ul real, reviziile surselor și o referință recuperabilă independent. Înregistrează separat starea înainte de boot și rezultatul primei porniri. Dacă pornirea eșuează, conservă E0 și dovezile eșecului, identifică prima incompatibilitate demonstrată și menține validarea deschisă. Denumirea E0 nu echivalează cu PASS hardware. Nu importa preventiv reparațiile istorice C/D; reutilizează instrumentele și dovezile verificate, nu payload-urile reparate. Păstrează Build C recuperabil independent și Build D drept backup.

### 10.2 Integritate și semantică nativă

OCLP și PatcherSupportPkg, inclusiv fiecare payload original instalat, rămân originale octet cu octet pe întreaga durată a proiectului. Verifică conținutul protejat după etapele relevante ale asamblării și la acceptarea finală. Rezolvă fiecare scriere conflictuală înaintea activării; Adaptările locale utilizează HAO sau OpenCore/EFI, conform §11, fără editarea payload-urilor protejate OCLP/PSP. Modificările directe ale fișierelor Apple originale sunt ultima soluție, aprobată explicit separat. Păstrează funcționalitatea și semantica nativă macOS: corecția trebuie să restabilească comportamentul așteptat, nu să ascundă incompatibilitatea prin schimbarea funcționalității fundamentale sau slăbirea securității/autentificării. EFI este exclusiv sub controlul proprietarului.

### 10.3 Registrul permanent al intervențiilor și manifestul activ

Înregistrează fiecare intervenție, chiar și experimentele temporare sau încercările eșuate/retrase, cu ID/revizie stabilă, problemă, cauză demonstrată și soluție propusă/efectivă, fișiere/hookuri/dependențe afectate și strat responsabil, hash-uri înainte/după (inclusiv absența ori ștergerea), aplicabilitate reală, teste funcționale și de regresie, conflicte și corecții înlocuite, mecanism de rollback, rezultat efectiv și stadiu de validare. Marchează cauzele nedemonstrate ca ipoteze. Păstrează evidența istorică cumulativă, fără rescrierea istoricului, separat de manifestul versionat al rețetelor active. Manifestul activ descrie exclusiv starea aplicată și reconciliată; rețetele eșuate/retrase rămân dovezi istorice, nu intrări active.

### 10.4 Dezvoltare diferențială și retragerea corecțiilor

Nu suprapune reparații fără înțelegerea interacțiunilor. Testează fiecare corecție sau grup interdependent justificat diferențial față de referința imediată înregistrată; compară comportamentul observat și diferențele înainte/după. Când o soluție nouă face redundantă o reparație anterioară, retrage-o după validarea regresiilor. Retrage experimentele eșuate fără reziduuri în System, Data, Preboot, shared cache, KC, stuburi sau AOT, restaurând artefactele dependente și verificând recuperarea. Păstrează logurile, cercetarea, backupurile și dovezile eșecului în afara sistemului activ. Conservă referințele verificate și nu acumula modificări neverificate.

### 10.5 Evoluție dinamică și stare-țintă reproductibilă

Fiecare corecție este proiectată din prima zi ca rețetă offline versionată și reutilizabilă în motorul comun GG-I01 Installer/Update/Repair. La fiecare actualizare HAO, macOS/Golden, OpenCore, OCLP sau PSP, descoperă versiunile și capabilitățile hardware reale, verifică compatibilitatea ABI/simboluri/dependențe, stabilește dacă fiecare rețetă activă mai este necesară, regenerează artefactele afectate, retrage corecțiile rezolvate upstream după validare și validează funcționalitatea și rollback-ul/recuperarea. UUID-urile, hash-urile sau offseturile istorice sunt dovezi și garanții ale integrității tranzacției, nu restricții permanente de eligibilitate. Constrângerile reale actuale de ABI/format/securitate și binding kernel necesită în continuare verificare și regenerare pentru intrările noi. Compatibilitatea viitoare se demonstrează prin reconciliere și teste, nu se presupune.

Întreaga stare funcțională Golden Gate trebuie să poată fi reprodusă offline din componente originale autentice, rețete HAO versionate, profiluri OpenCore/EFI aprobate și eventualele diferențe macOS excepționale aprobate explicit, cu intrări explicite, ordine și ieșiri verificate, fără clonarea unui sistem deja reparat sau intervenții manuale nedocumentate. Prioritatea imediată rămâne asamblarea Build E curat, prima pornire fizică și conservarea E0 înaintea dezvoltării experimentale; acest addendum nu închide singur niciun prag de acceptare.

## 11. Două straturi de compatibilizare — păstrarea macOS, OCLP și PSP originale

**GG-ARCH-2.3 — decizie obligatorie a proprietarului, în vigoare din 2026-12-02.** Această regulă înlocuiește orice formulare anterioară care făcea din HAO singurul strat de intervenție. Toate celelalte garanții, praguri de acceptare, referința E0 și cerințele evoluției controlate din §10 rămân în vigoare.

- **HAO** este stratul nostru normal de compatibilitate la nivel de sistem/userspace: translație, runtime, ABI, încărcare, interoperabilitatea serviciilor/framework-urilor, grafică și adaptoare de compatibilitate separate. Preferă modificările codului, datelor și componentelor HAO proprii proiectului în locul modificării directe a fișierelor macOS originale.
- **OpenCore prin EFI** este al doilea instrument normal de compatibilizare, în special la nivel de preboot, platformă, kernel și drivere sau când HAO nu poate rezolva adecvat incompatibilitatea. În limitele autorizării specifice a proprietarului, planifică și testează configurări OpenCore adecvate, blocarea driverelor/kext-urilor/modulelor incompatibile, adăugarea sau injectarea kext-urilor compatibile și patch-uri OpenCore strict delimitate. Preferă adaptarea reversibilă la boot în locul modificării pe disc a binarelor Apple originale. Nu dezactiva funcționalități native necesare și nu slăbi autentificarea/securitatea doar pentru a ascunde un eșec. Verifică ce acceptă efectiv versiunea OpenCore aleasă și ținta reală.
- **Integritatea originalelor:** păstrează OCLP și PatcherSupportPkg, inclusiv payload-urile lor originale instalate, identice octet cu octet cu sursele autentificate și versionate. Păstrează payload-urile sursă macOS autentice și fișierele Apple originale instalate ori de câte ori este posibil; actualizările Apple autentice normale și infrastructura documentată de asamblare Intel/donator/HAO sunt distincte de editările ad-hoc ale fișierelor originale. Sistemul hibrid Intel/HAO nu este o instalare Apple standard și nu trebuie descris ca având sigiliul Apple autentic doar pentru că intrările sursă sunt autentice.
- **Modificarea directă a conținutului macOS original este o ultimă soluție excepțională, nu un al treilea strat obișnuit de intervenție.** Înainte de a o propune, demonstrează incompatibilitatea reală, evaluează alternativele HAO și OpenCore și explică de ce niciuna nu este suficientă. Evaluează consecințele asupra semanticii, securității, actualizărilor și recuperării; obține aprobarea explicită separată a proprietarului pentru modificarea concretă. O rețetă HAO care editează un binar Apple original nu este exceptată de la regulă. Folosește diferența minimă justificată, versionată și reversibilă; păstrează preimaginea originală. Nu extinde niciodată excepția la OCLP ori PSP și nu o utiliza pentru a ocoli autorizarea proprietarului sau a falsifica identitatea build-ului.
- **EFI rămâne sub controlul proprietarului.** Menține profilul EFI propus și manifestul său, versionate și utilizabile offline, separat de aplicarea efectivă. Consemnează release-ul OpenCore, schema config și diferențele exacte, versiunile/proveniența kext-urilor și driverelor, ordinea, hardware-ul țintă real și aplicabilitatea ABI/kernel/build, interacțiunile cu HAO/OCLP/PSP, efectele asupra securității, testele și rollback-ul. Conservă EFI-ul bootabil precedent și calea sa de recuperare independentă. Fără scrieri sau activări EFI automate, inclusiv pe mediul de instalare; numai proprietarul poate aproba o aplicare concretă. Monitorizarea read-only poate recomanda modificarea, nu o poate executa.
- **Un singur ciclu de viață, două straturi.** GG-I01 rămâne motorul comun de reconciliere pentru Installer/Update/Repair; verifică și planifică atât rețetele HAO, cât și profilurile EFI aprobate de proprietar, fără a prelua controlul EFI. Consemnează fiecare intervenție efectivă și propusă în registrul permanent și distinge rețetele HAO active, configurația OpenCore activă aprobată și diferențele macOS excepționale aprobate explicit. Reconciliază toate straturile afectate la fiecare update/upgrade compatibil HAO/macOS/OpenCore/OCLP/PSP; regenerează artefactele dependente de versiune, retrage corecțiile redundante doar după teste de regresie, păstrează intrările originale și demonstrează rollback-ul. Build-urile viitoare necunoscute sunt nevalidate, nu excluse permanent. Fără acumulare de corecții speculative ori neînregistrate.

Proprietarul proiectului aprobă reviziile de arhitectură; actualizează simultan versiunile engleză și română. Contractul nu autorizează singur lucrări de implementare.

## 12. Checkpoint strategic al proprietarului din 5 decembrie 2026 — o singură variabilă HAO întreținută

Acest addendum păstrează GG-ARCH-2.3 și E0, fără o nouă excepție față de §11. Experimentele mai ample Build D au demonstrat funcționalități utile, dar au îngreunat evoluția independentă a macOS, OCLP/PSP și HAO. Build E este noua referință de dezvoltare: recuperăm funcționalitatea prin **compatibilizare HAO la nivel sistemic**, nu editări per aplicație sau binar. macOS, OCLP și PSP originale (inclusiv payload-urile originale) sunt intrări protejate; nu sunt autorizate editări directe în direcția E actuală. OpenCore/EFI rămâne mecanismul separat de platformă, sub controlul proprietarului conform §11. Tratează modificările cache-urilor derivate HAO și metadatelor APFS/boot ca efecte tranzacționale distincte, atribuibile; nu echivala sistemul învelit HAO cu o imagine Apple stock bootabilă.

Consolidează reparațiile utile demonstrate într-un pachet HAO unic, modular și versionat, cu un singur ciclu GG-I01/GG-I07. Reconciliază dinamic rețetele active cu hardware-ul, ABI-ul și capabilitățile upstream. Retrage artefactele dovedit redundante/eșuate cu verificarea dependențelor și tranzacții reversibile; păstrează sursele și dovezile istorice în afara căilor active. Nu înlocui o configurație funcțională cu o colecție speculativă de patch-uri istorice. Unitatea reparației este frontiera sistemică (ABI tipizat, ciclu Metal/provider, contract serviciu); evită soluțiile per aplicație când defectul comun este demonstrat. Nu slăbi securitatea originală și nu simula succesul.

Menține [registrul viu al problemelor](ISSUES.ro.md) și [cronologia Build E](../build-e/CHRONOLOGY.ro.md). Păstrează ID-uri stabile, închidere fizică delimitată, PASS istoric explicit și subprobleme deschise. Redeschide același ID la regresie. După fiecare intervenție semnificativă actualizează numai stările afectate și verifică simptomele dependente separat. Prioritizează desktopul bootabil, utilizabil și stabil înaintea distribuției; regresia de boot trece imediat înainte. Reutilizează dovezile anterioare; rehash-urile costisitoare, buildurile integrale și regenerările cache sunt justificate numai de o dependență schimbată ori de un risc concret de integritate. Distinge bonul raportat de verificarea independentă.

Proprietarul conduce proiectul; proiectantul șef (Installer MBP9,1) coordonează prioritățile, lectura incrementală a celor trei fluxuri de monitorizare, arhitectura și promovarea rezultatelor; Claude este executorul curent pentru implementare/cercetare. Schimbările de thread/model/efort sunt coordonate, nu deschise speculativ. Proprietarul păstrează autoritatea aplicării fizice/EFI. Nu dubla sarcinile și nu pretinde livrarea între conversații fără dovadă.

Ținta viitoare este actualizarea independentă HAO plus update/upgrade macOS cu Data păstrată. Installerul universal, Software Update/OTA nativ și upgrade-ul necesită în continuare propriile teste fizice și recuperare. Milestone-ul desktop actual nu demonstrează finalizarea acestora.

---

## Identitate vizuală permanentă — decizia proprietarului, 9 decembrie 2026

**Bannerul original Golden Gate HAO este imuabil.** Păstrează fișierul existent [hero-en.svg](../images/project/hero-en.svg) ca primul element vizual din pagina principală `README.md`, în poziția actuală și la lățimea proporțională integrală. Referința canonică este exact obiectul Git `5c601d379a516811e66b0d448e48e8e3567eae23` din commitul `49ac0da431a0dd79bfed398d135d5d94f94e0a13`. Păstrează fișierul octet cu octet: compoziția de 1200 × 340, degradeurile bleumarin și auriu, tipografia, spațierea, desenul original al podului cu cele două turnuri și textele exacte:

- INTEL • HAO • RESEARCH
- Golden Gate
- HAO
- A new future for Intel Macs
- Preserve macOS. Adapt HAO. Build to evolve.

Bannerul românesc separat, [hero-ro.svg](../images/project/hero-ro.svg), obiect Git `b1bcc80e23e80f7b64a6d906500f69b639623046`, se păstrează de asemenea octet cu octet în partea de sus a `README.ro.md`. Este versiunea localizată existentă, nu o permisiune de redesenare a identității.

Nu redesena, nu regenera prin AI, nu decupa, nu recolora, nu reformula, nu deforma proporțiile, nu muta, nu înlocui și nu reinterpreta niciunul dintre bannere. Grafica nouă pentru realizări, istoricul build-urilor și traiectoriile hardware distincte se dezvoltă **sub** această identitate comună, continuând limbajul ei vizual. MacBookPro9,1, Core 2 și toate platformele viitoare au aceeași identitate; fiecare platformă poate avea sub ea propria traiectorie de dezvoltare, bazată pe dovezi.

Noua direcție a proprietarului pentru pagina principală înlocuiește cerința anterioară de păstrare a graficului generic de instalare: acesta este înlocuit cu istoricul real al build-urilor, problemelor, reparațiilor demonstrate, regresiilor și lucrărilor restante. Obiectivul installerului adaptat hardware și arhitectura comună HAO rămân vizibile. Sincronizează traiectoriile platformelor cu sesiunile Installer responsabile, fără a extrapola validarea fizică de la un calculator la altul.

Înaintea oricărei publicări care modifică prima pagină sau grafica, verifică identitatea ambelor obiecte Git ale bannerelor și păstrarea referințelor imaginilor în partea de sus a paginilor. Numai o decizie separată și explicită a proprietarului care autorizează în mod specific modificarea identității poate înlocui această regulă. Este un element fix de identitate vizuală, nu o restricție tehnică de compatibilitate fixată arbitrar.

## Regula permanentă a proprietarului — reconcilierea GitHub la fiecare handover Claude (10 decembrie 2026)

**Publicare coordonată — GG-PUB-1.0.** Installerii predau delta tehnică prin expeditorul desemnat. Current Golden menține inventarul comun de surse, reconciliază HEAD-ul real și publică documentația și materialele tehnice EN/RO. Proiectantul șef pregătește homepage-ul în același handover, aplică exact modificarea aprobată de proprietar și verifică paginile randate și legăturile după publicarea tehnică.

Se aplică Installer MacBookPro9,1, Installer Core 2 și tuturor direcțiilor Installer Golden Gate prezente și viitoare. Fiecare handover Claude declanșează reconcilierea stării fizice reale a platformei, a fișierelor tehnice și a prezentării publice. Este parte din handover, nu documentare opțională pentru mai târziu.

- Auditează HEAD-ul canonic al ramurii implicite și handover-ul față de checkpointul fizic anterior și matricea afirmație–sursă–dovadă. Reconciliază toate afirmațiile publice afectate, remedierile, regresiile, limitările, rețetele instalate și candidații neinstalați. Separă observațiile confirmate de proprietar, rezultatele raportate de executant, testele sursă/VM și afirmațiile neverificate; nu transforma rezultatul altei platforme sau un experiment în PASS fizic.
- Pentru fiecare rezultat publică sau referențiază sursa exactă publicabilă legal, deltele ordonate, generatoarele, intrările/dependențele verificate, instrucțiunile de compilare și integrare, hardware-ul/build-ul aplicabil, testele și rollback-ul. Reutilizează sursele comune și bonurile existente; actualizează SOURCE-CLOSURE.json și identifică exact materialele lipsă, implementările nepublicate și limitele de reproducere nerezolvate. Nu declara reproducibilitate fără fișiere utilizabile care o susțin. Respectă licențele, confidențialitatea, integritatea originalelor Apple/OCLP/PSP, EFI controlat de proprietar și restricțiile de publicare existente.
- Current Golden sincronizează EN/RO în registre, catalogul hardware, documentația tehnică și legăturile lor. Proiectantul șef sincronizează EN/RO pe homepage și în materialele sale vizuale. Păstrează checkpointurile istorice datate și delimitează acceptanța fizică pe platformă.
- Coordonează fișierele comune, reverifică HEAD și integrează schimbările concurente înaintea publicării. Current Golden confirmă commitul tehnic, căile, legăturile, domeniul probelor și lacunele. Proiectantul șef confirmă commitul editorial, referințele bannerelor, legăturile publice și concordanța text–grafică. Consemnează explicit lipsa schimbărilor sau blocajele.
- Continuă dezvoltarea tehnică fără cicluri redundante de aprobare/raportare. Un handover cu rezultate fizice noi nu se închide ca publicat până când textele publice, grafica și materialele tehnice disponibile afectate concordă. Lacunele surselor rămân vizibile; nu amâna raportarea sinceră și delimitată.

## Decizie permanentă a proprietarului — menține baza funcțională a fiecărei platforme (11 decembrie 2026)

Obiectivul este un **HAO actual**, complet, utilizabil și reproductibil pentru MBP9,1, Core2 și platformele viitoare, nu recrearea tuturor experimentelor istorice. Conservă istoricul separat. Fișierele istorice lipsă nu blochează release-ul curent decât dacă sunt necesare unei componente active. O reconstrucție funcțională etichetată explicit poate înlocui un original indisponibil numai cu echivalență verificată de ABI/contract, compilare, integrare și acceptanță a regresiilor în domeniul relevant.

Fiecare handover tehnic incremental Installer este reconciliat mai întâi de proiectantul șef, care asigură continuarea dezvoltării și desemnează un singur traseu de publicare; delta autorizată declanșează reconcilierea imediată și publicarea cumulativă verificată de Current Golden. Compară delta efectiv instalată (revizii rețete, purtători, dependențe, bonuri sursă/compilare, dovezi funcționale și de regresie) cu ultima bază recuperabilă calificată în domeniul demonstrat. Păstrează componentele acceptate; integrează delta calificată în mecanismul HAO existent installer/update/repair, separat pe fiecare platformă. Reutilizează dovezile PASS neschimbate, califică funcția afectată și recuperarea și nu înlocui referința acceptată cu o schimbare instalată necalificată, candidat, patch depășit sau probă. Dacă o sursă activă necesară este restricționată, furnizează o derivare locală legală sau arată lacuna rămasă. Current Golden verifică sursele, compilează/testează când este posibil, actualizează instrucțiunile bilingve și registrele, verifică publicarea tehnică și predă faptele proiectantului șef pentru homepage. Installerii păstrează managementul tehnic; proprietarul păstrează acceptanța fizică și autorizarea instalării/EFI. Conservă macOS/OCLP/PSP originale; reevaluează dinamic compatibilitatea la actualizări HAO/macOS, fără înghețarea hash-urilor/UUID-urilor istorice. La eșec, conservă baza acceptată, urmărește corecția/recuperarea țintită și continuă lucrările independente sigure.

Menține [indexul bazelor active](../source-closure/ACTIVE-BASELINES.json) cu SOURCE-CLOSURE și registrele existente. Publicarea, readback-ul instalat, funcționalitatea delimitată și reproductibilitatea completă sunt distincte. Fără schimbarea GG-ARCH-2.3 sau a limitelor de autorizare.

## Ciclul permanent al materialelor și continuitatea

Aplică [GG-STORAGE-LIFECYCLE-R1 și regulile permanente de coordonare](PUBLICATION-POLICY.ro.md#42-coordonare-permanentă-și-succesiune) la fiecare checkpoint material. Conservă închiderea dependențelor active, intrările originale autentice, sursele/bonurile de construire și recuperarea; separă intrările comune, staging-ul privat și ieșirile. Nicio operațiune de retenție nu schimbă contractul arhitectural, protecția originalelor, referințele acceptate ori autoritatea EFI/de instalare.

## 13. Arhitectura comună și prioritatea installerului USB — 14.12.2026

<a name="gg-arch-comun-3-0-r2"></a>

**GG-ARCH-COMUN-3.0-R2 — regulă permanentă obligatorie, decizia proprietarului.** Înlocuiește integral mandatul R1 cu același obiect, inclusiv condiționarea dezvoltării de cercetarea prealabilă MetalPluginName. Completează GG-ARCH-2.3, E0 și GG-PUB-1.0, fără eliminarea garanțiilor anterioare. Numai proprietarul aprobă modificări canonice.

### 13.1. Instalare înaintea accelerării

Installer USB & Update — Strategy este direcție activă, paralelă cu MBP9,1 și Core2, sub proiectantul șef. Obiectiv imediat: USB bootabil, instalare directă pe calculatorul țintă, inclusiv disc gol autorizat, fără Golden preinstalat sau dependență de al doilea calculator prin SSH. Reutilizează HAO/Assembler și Recovery Intel prin OpenCore, nu clonarea unui sistem finalizat. Prag minim: boot USB, detecție reală hardware și destinație, runtime/infrastructură Intel compatibile, stocare, tastatură/mouse, imagine utilizabilă **chiar neaccelerată**, instalare, Setup Assistant, desktop, restart și recuperare independentă. Calificare virtuală înaintea calificării fizice; separă SOURCE PASS, VM PASS și PHYSICAL PASS.

Metal accelerat integral, OpenGL avansat, Continuity, Apple Watch, AirDrop, Weather și Xcode sunt module suplimentare, nu criterii de primă instalare. Reutilizează modulele calificate compatibile; nu dezactiva arbitrar funcții validate. **MetalPluginName / MetalPluginClassName este cercetare ulterioară, nu blocaj de installer sau precondiție generală pentru dezvoltare.** Proba 0 doar când o problemă concretă o justifică, pe platforma relevantă, fără scrieri. Încărcarea driverului nu dovedește acoperirea tuturor proceselor native, OpenGL, MTLCompilerService, WindowServer sau GMUX.

Strategie permisivă pentru cercetarea Mac-urilor Intel originale și Hackintosh-urilor noi, strictă pentru operațiuni: fără refuz artificial după model/SMBIOS, fără falsificarea capabilităților sau promovarea unui profil necalificat. MBP9,1 și Core2 sunt primele referințe, nu instalări USB deja calificate.

### 13.2. Motor unic, destinație și interfață

Un singur motor Install/Update/Upgrade/Repair/Recovery pentru USB și instalarea asistată. Reutilizează producătorii, detecția, aplicabilitatea și conflictele rețetelor HAO; califică succesorul Assembler înaintea înlocuirii constructorului existent, fără două motoare permanente. Separă dezvoltarea/CI, simulatorul și ținta: artefacte verificate și producători HAO necesari intrărilor locale, fără Xcode/CLT sau mediu complet de dezvoltare impus utilizatorului.

Distinge ImageTarget (laborator), DiskTarget (disc integral gol autorizat), partiție autorizată cu container propriu și APFSVolumeTarget (grup Golden separat într-un container existent). Detectează System/Data prin identitatea grupului APFS autorizat, niciodată primul volum cu rol Data sau System ori doar numele volumului. Verifică store/container/grup/roluri înaintea scrierii și finalizării. Fără rută DiskTarget pentru autorizare de partiție/grup, ștergere container comun, traversarea firmlink-urilor către volume neautorizate sau atingerea Tahoe/Windows/Linux ori a altor instalații. Delimitează Preboot/Recovery și dovedește conservarea sistemelor vecine.

EFI numai generare/verificare în staging; aplicarea, inclusiv pe USB, rămâne proprietarului. Fără scrieri EFI/NVRAM automate sau operațiuni distructive neautorizate. Preflight read-only: identitate, capabilități, spațiu, integritate, dependențe și completitudine semantică KC/Preboot/Setup Assistant. Exit 0, mărimea și existența fișierelor nu dovedesc completitudinea. Refuz înaintea scrierii la neconformitate; erorile obligatorii de finalizare se propagă, fără PASS fals.

GUI este etapa a doua, peste același motor: interfață Intel nativă, utilizabilă fără Metal accelerat, cu hardware, discuri/volume, instalații existente, operațiune, spațiu, confirmări, progres și rezultat. Prototipul inițial se califică fără scrieri.

### 13.3. Update și mentenanță

Prima funcție Update este Golden-over-Golden cu păstrarea Data, conturilor, aplicațiilor, documentelor și configurărilor. Separă actualizarea HAO/OCLP/PSP de schimbarea buildului macOS. Clasifică dinamic modulele reutilizabile, regenerabile, absorbite upstream, incompatibile sau retrase. Upgrade macOS și OTA nativ au praguri proprii. USB incremental: manifest candidat, staging, verificare înaintea promovării, candidat activ recuperabil, fără reformatare inutilă sau rescriere automată EFI.

Verifică întreruperea, spațiul insuficient, corupția cu aceeași dimensiune, symlink-uri și reaplicarea. Reconciliere coerentă System/Data, Preboot, Cryptex, KC, runtime și dependențe înaintea primei porniri normale. Snapshotul System singur nu garantează rollback integral; demonstrează reluarea, revenirea și recuperarea inclusiv după migrarea Data. Nu promovează kituri, propuneri sau simulări drept instalări fizice.

### 13.4. Arhitectură comună, originale și securitate

HAO rămâne fundația comună; OCLP, PSP și payload-urile lor originale sunt imuabile. Componentele Apple originale sunt intrări protejate; preferă soluția fără modificarea lor. Inventariază intervențiile aprobate existente și reevaluează la stabilizarea finală pentru mentenanță minimă; păstrează până la înlocuire calificată. Excepția istorică nu autorizează altele. Dacă HAO original necesită Cryptex și altfel nu este fezabil, folosește producătorul reproductibil HAO. Pentru intervenții inevitabile suplimentare compară HAO/Cryptex după acoperire, performanță, securitate, update și recuperare, în limitele §11 și aprobărilor separate. Fără editări manuale ulterioare ale cache-ului ca metodă de producție.

Identitatea și libhao rămân punctele de intrare pentru procese HAO. Companionii/rețetele HAO și pachetul-driver separat sunt opțiuni condiționate de dovezi; mutarea gărzilor native și redirecționarea apelanților din afara cache-ului necesită demonstrație. Kext nou doar justificat și calificat separat, fără mecanism preventiv generalizat de patch în memorie sau extinderea politicii de securitate. Nu relaxa admiterea AOT sau autentificarea pentru compatibilitate. Surse comune unde mecanismul este identic, artefacte și probe distincte pentru Penryn/Ivy Bridge, Intel/Kepler/GMUX. Fără import binar automat între profiluri. Detectează capabilitățile reale și contractele ABI/build/donor/CPU/GPU/firmware. Păstrează integritatea, proveniența și ABI; UUID/hash identifică artefacte, nu fixează permanent o mașină, iar calea și root singure nu sunt suficiente pentru încredere.

### 13.5. Coordonare obligatorie

Aplică [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1), [strategia installerului](../installer/README.ro.md) și [handover](HANDOVER.ro.md). Installer USB consumă incremental profilurile, dependențele minime, modulele suplimentare, sursele/producătorii, contractele de integritate, dovezile și recuperarea platformelor, prin proiectantul șef. Nu dublează HAO sau cercetările încheiate. Nicio nouă autorizare fizică/EFI/ștergere și nicio funcționalitate declarată calificată prin această regulă.
