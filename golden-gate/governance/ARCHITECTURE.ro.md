# Golden Gate — HAO | Contract de arhitectură

**GG-ARCH-2.0 · în vigoare din 2026-11-30** · [English](ARCHITECTURE.md) · [Instrucțiuni agenți](../../AGENTS.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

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

Fixează o matrice de compatibilitate pentru fiecare combinație acceptată: build Golden, donator Intel, runtime HAO și contract ABI, OCLP și PatcherSupportPkg originale, KDK și MetallibSupportPkg după caz, instrucțiuni CPU necesare, condiții de boot/securitate și hash-uri/proveniență ale artefactelor. Nu presupune compatibilitate între build-uri și nu copia arbitrar binare donatoare.

## 4. Rețete reproductibile și controlul regresiilor

Reutilizează `pipeline/`, `patches/`, `contract.json` upstream și formatele existente înainte de a adăuga extensii. Fiecare corecție permanentă trebuie să suporte aplicare controlată pe sistem instalat, aplicare offline pe destinație înainte de primul boot și aceeași operațiune pe ținta pregătită pentru update.

Consemnează ID/revizie stabilă a rețetei, cauză demonstrată, commit sursă, hash-uri exacte intrări/ieșiri și căi System/Data afectate, aplicabilitate, proprietar de fișier/hook, dependențe/ordine, conflicte și corecții înlocuite, precondiții, postcondiții, teste, regenerare cache/KC/snapshot, rollback. Reaplicarea sigură este obligatorie; păstrează metadatele APFS, fișierele comprimate și grupurile de hardlink-uri. Separă probele temporare, cache-urile generate și datele specifice utilizatorului. Folosește corect metadatele de validare existente; testele sursă, în VM și pornirea pe hardware sunt distincte.

Reevaluează corecțiile vechi ale simptomelor când apare o corecție generală. Elimină-le numai după o comparație controlată fără regresii pe căile CPU/GPU/hardware relevante. Preferă corecțiile cauzei în locul acumulării de workaround-uri. Protejează referințele funcționale.

## 5. Installer

Analizează și reutilizează `hao create-installer`, `hao install`, `golden-assemble.sh`, Recovery, manifestele, contractele de build și reconstrucția shared cache upstream, unde sunt disponibile pentru revizia upstream fixată. Fluxul comun este **Detect → Plan → Prepare → Apply → Verify → Commit → Boot → Health Check**.

Discul țintă trebuie identificat fără ambiguitate; fără scrieri distructive neautorizate. Asamblează System/Data și structurile APFS/Preboot/Recovery necesare direct din surse autorizate pe destinație; se pot furniza artefacte HAO compilate și KC reutilizabile. Clonarea unui disc complet pregătit anterior nu este installerul final. Generarea KC Intel locală este un prag de cercetare, nu rezultat validat. Folosește Recovery independent, compatibil Intel, când este necesar; evaluează integrarea cu installerul Apple după ce funcționează asamblarea directă.

## 6. Ciclul de actualizare

Separă detectarea/ofertarea update-urilor Apple, preflight-ul de compatibilitate **înainte de orice staging**, descărcarea/autentificarea payload-ului, staging, boot-ul de instalare și migrarea datelor, integrarea offline HAO/Intel, OCLP original condiționat, regenerarea cache/KC/Preboot/snapshot, verificarea pre-boot, prima pornire și verificarea funcționării. Păstrează sistemul anterior până la validarea celui nou, unde este fezabil.

Noua țintă trebuie să fie compatibilă înaintea primei porniri normale. Nu te baza exclusiv pe un helper post-login. Cercetează separat catalogul/ofertarea, aplicabilitatea payload-urilor OTA specifice arhitecturii, execuția installerului și migrarea. Recomandă evitarea actualizărilor automate sau a staging-ului necontrolat până la validare. Upgrade-ul prin installer complet cu păstrarea Data este un prag util, **nu dovada unui OTA nativ**. Nu declara OTA funcțional înaintea demonstrării între două build-uri compatibile identificate.

## 7. Recovery, integritate și securitate

Recovery nu trebuie să depindă de instalarea HAO reparată. Rollback-ul trebuie să trateze snapshot-urile System, Data/migrările, Preboot/KC și bonurile HAO; snapshot-ul System singur nu garantează recuperarea. Testează efectiv procedura de recuperare. Păstrează integritatea fișierelor, consemnează hash-uri; verificarea proiectului nu este sigiliul criptografic original Apple. Documentează separat implicațiile SIP, AMFI, authenticated-root, Secure Boot, T2, FileVault, firmware și alte cerințe de securitate. Nu ascunde reducerea protecțiilor. Utilizează surse Apple autorizate; nu redistribui artefacte proprietare Apple sau dovezi private.

## 8. Ordinea validării și criterii de trecere

Începe cu o țintă Intel fără root patch OCLP pentru izolarea HAO. Validează apoi MacBookPro9,1 (HD 4000, GT 650M, GMUX), un Hackintosh Intel fără root patch-uri și unul care le necesită, apoi alte familii CPU/GPU. T2 și procesoarele fără AVX necesită criterii explicite separate de fezabilitate/validare. Pentru fiecare configurație: instalare curată, Setup Assistant/cont nou, restart, funcționalități hardware/de sistem de bază, teste de regresie. Pentru actualizare: două build-uri compatibile, păstrarea conturilor/datelor, verificarea primei porniri și testarea recuperării. Nu declara suport universal pe baza unui singur rezultat.

## 9. Protocol de lucru între sesiuni

Citește contractul canonic la începutul fiecărei sarcini. Folosește [AGENTS.ro.md](../../AGENTS.ro.md), [foaia de parcurs](ROADMAP.ro.md) și [șablonul checkpoint](HANDOVER.ro.md). Menține cronologia verificată și furnizează handover-uri punctuale cu revizia sursă exactă, modificări, dovezi, riscuri nerezolvate și pasul următor. Pentru lucrările în curs, compară soluțiile upstream AIR/ASTC/argument buffers/Metal pe căile Intel și NVIDIA, fără import automat. Protejează Build C și orice referințe ulterioare validate independent; continuă investigațiile runtime în desfășurare dacă nu există risc concret care impune intervenția.

Proprietarul proiectului aprobă reviziile de arhitectură; actualizează simultan versiunile engleză și română. Contractul nu autorizează singur lucrări de implementare.
