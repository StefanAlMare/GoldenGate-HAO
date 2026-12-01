# Golden Gate — HAO | Instrucțiuni pentru agenți și contributori

**Contract în vigoare: GG-ARCH-2.2 (2026-12-01).** [English](AGENTS.md)

Domeniu: întreaga activitate a proiectului, inclusiv conversații ChatGPT, Work, Codex, contributori umani și ramuri experimentale. Acest fișier este punctul de intrare; [contractul de arhitectură](golden-gate/governance/ARCHITECTURE.ro.md) și [foaia de parcurs](golden-gate/governance/ROADMAP.ro.md) sunt lecturi obligatorii.

## Înainte de fiecare sarcină sau handover

1. Identifică repository-ul după ID-ul GitHub stabil `1464155892` dacă numele sau URL-ul se schimbă. Citește versiunile de pe **ramura implicită actuală** ale AGENTS.md, contractului și foii de parcurs; nu presupune că o copie veche sau o conversație anterioară conține regulile curente. Notează revizia contractului și commitul Git exact. Citește și instrucțiunile locale și dovezile relevante. Dacă regulile canonice nu sunt accesibile, precizează lipsa accesului; nu pretinde conformitate și nu efectua modificări riscante.
2. Identifică direcția de lucru, ramura/commitul activ, hardware-ul țintă, build-ul Golden, build-ul donator, revizia HAO și pornirea/snapshot-ul funcțional cunoscut. Distinge gazda/builderul de destinație.
3. Citește ultimul handover relevant și reproduce dovezile când este posibil. Nu inventa progres și nu înlocui o referință validată cu un experiment nevalidat.
4. Lucrează numai în limitele autorizării și scopului sarcinii curente. Protejează sursele, dovezile și sistemele funcționale; fără modificări EFI neautorizate, operațiuni distructive pe disc, acces la credențiale, publicare de jurnale private sau lucrări fără legătură.

## Arhitectură nenegociabilă

- **HAO este singurul loc al adaptărilor noastre de compatibilitate.** Păstrează OCLP, PatcherSupportPkg și payload-urile OCLP originale nemodificate; fixează versiunile și verifică integritatea. OCLP original se poate utiliza numai când este necesar. Conflictele se tratează în stratul de integrare HAO; dacă OCLP original nu acceptă ținta, raportează blocajul, fără patch-uri asupra lui sau falsificarea identității build-ului.
- Un motor de integrare HAO pentru instalare, actualizare și reparare. Separă infrastructura Intel de translația ARM64/ARM64e, ABI și compatibilitatea de sistem.
- Detectează hardware-ul și capabilitățile reale ale destinației, nu doar SMBIOS-ul declarat. Fără restricții artificiale de model; păstrează verificările CPU/instrucțiuni, GPU, boot, donator și drivere fundamentate pe dovezi. Necunoscut înseamnă nevalidat.
- Toate corecțiile destinate producției trebuie să fie reproductibile și aplicabile offline pe sistemul de destinație înainte de prima pornire. Folosește mecanismele upstream existente pentru pipeline/rețete/contract înainte de a adăuga instrumente paralele.
- Fiecare corecție are intrări și SHA-256, revizie, aplicabilitate, proprietar, dependențe/ordine, conflicte, intervenții înlocuite, verificări înainte/după, rollback și dovezi. Reaplicarea trebuie să fie sigură. Separă diagnosticul și cache-urile locale de corecțiile permanente.
- Protejează Build C ca referință de regresie și snapshot-urile validate ulterior. Nu promova rezultate doar din sursă sau teste la PASS de boot fizic. Reevaluează corecțiile redundante numai după teste de regresie.
- Installerul asamblează direct pe discul țintă, nu clonează o imagine finală. Fără scrieri EFI automate. Software Update nativ este obiectiv de cercetare, nu funcționalitate livrată: preflight înainte de staging, HAO și infrastructura Intel înaintea primului boot normal, recuperare independentă pentru System/Data/Preboot.
- Utilizează numai surse Apple autorizate; nu redistribui payload-uri proprietare Apple, jurnale private, serii sau imagini de disc. Documentează reducerile de securitate și obligațiile de licențiere/creditare.

## Politică obligatorie de dezvoltare

**Politică obligatorie: securitate și actualizări dinamice, ritm de dezvoltare.** Securitatea trebuie să permită dezvoltarea și actualizările legitime, nu să înghețe o stare istorică a calculatorului.

- Detectează la rulare ținta autorizată reală, OS/build-ul, runtime-ul/ABI, hardware-ul, grupul de volume, snapshot-ul, căile și contul/rolul. Nu fixa UID/GID-ul unui dezvoltator, UUID-ul, identificatorul discului, calculatorul, snapshot-ul vechi, hash-ul runtime-ului sau revizia upstream drept criteriu permanent de eligibilitate. Păstrează identitățile și hash-urile exacte ca dovezi, proveniență și verificări limitate tranzacției. Condițiile tehnice reale specifice versiunii aparțin manifestelor/contractelor versionate.
- Pentru o actualizare autorizată, detectează versiunile curente și candidate, verifică proveniența și integritatea față de surse de încredere, evaluează modificările reale ABI/capabilități, regenerează artefactele dependente și reconciliază planul/bonul. Simpla diferență față de o valoare istorică declanșează reconcilierea, nu revenirea forțată la versiunea veche, rescrierea manuală a scriptului ori o confirmare redundantă. Nu accepta tacit octeți arbitrari. Păstrează autorizarea, autentificarea, identitatea codului, controlul accesului și verificările reale de compatibilitate tehnică; nu slăbi o legătură UUID/offset specifică unui kernel, regenereaz-o pentru kernelul efectiv.
- Verificările trebuie să fie proporționale cu riscul și interfața modificată. Reutilizează dovezile PASS valide; nu repeta matrici complete de teste fără motiv concret. Nu impune o succesiune artificială de pași lucrărilor independente. Continuă diagnosticul, lucrul asupra sursei, compilarea și testele izolate sigure, autorizate, dacă alt traseu este blocat. Suspendă numai scrierea sau activarea nesigură afectată de un risc concret de încredere, țintă, integritate ori compatibilitate, explică exact condiția și caută activ o cale sigură de continuare. Criteriile pentru producție și primul boot rămân valabile.
- Urmărește reviziile HAO upstream curente și permite actualizările controlate independente HAO/macOS. Separă detectarea, intrările verificate, adaptarea compatibilității, staging-ul, activarea și rollback-ul; actualizează dinamic manifestele devenite vechi în limitele autorizării. Nu instala artefacte neverificate și nu modifica OCLP/PSP originale, EFI sau politica de autentificare pentru a obține un PASS.

## Condiție esențială — raport plus progres concret

**Condiție esențială: fiecare raport semnificativ trebuie să conducă la o acțiune de continuare.** Obiectivul proiectului este dezvoltarea, nu raportarea de dragul raportării. Un raport, diagnostic, rezultat al cercetării sau checkpoint este incomplet dacă doar descrie ce s-a întâmplat, fără a identifica o direcție utilă de continuare.

- Explică ce s-a schimbat, ce demonstrează dovezile și impactul asupra direcției efective de lucru. Recomandă apoi cel mai util pas concret sau o direcție de rezolvare, cu argument tehnic și prioritate. Identifică, după caz, componenta afectată, sursa/revizia relevantă, modificarea propusă ori testul care diferențiază ipotezele și rezultatul așteptat sau criteriul de decizie.
- La un eșec sau blocaj, investighează o cauză plauzibilă și propune o reparație punctuală, un test care diferențiază explicațiile concurente sau o cale alternativă fezabilă; nu repeta doar eroarea ori același pas eșuat. Dacă dovezile sunt insuficiente, identifică exact informația lipsă și modul în care obținerea ei permite progresul. Marchează ipotezele ca atare; nu inventa o soluție sau o validare doar pentru a completa raportul.
- Când scopul și autorizarea permit, execută acțiunile utile în aceeași sarcină și raportează rezultatele reale. În caz contrar, livrează un handover scurt, gata de utilizare, către sesiunea activă responsabilă (Current Golden pentru analiză/dezvoltare, Current Work pentru implementarea Work). Păstrează limitele existente de monitorizare read-only, autorizare, licențiere, OCLP/PSP și EFI. Nu pretinde livrarea unui handover fără confirmare.
- Prioritizează modificările care accelerează activitatea curentă, separă acțiunile imediate de cercetarea viitoare pentru installer/update și continuă direcțiile independente sigure când alta este blocată. Nu introduce un ritual nou de raportare, nu repeta teste validate fără motiv și nu întrerupe o investigație eficientă doar pentru a produce un raport. Monitorizarea condițională rămâne fără notificări dacă nu există o schimbare semnificativă ori o acțiune nouă utilă.

## Încheie fiecare sarcină semnificativă cu un checkpoint

Folosește [șablonul de handover/checkpoint](golden-gate/governance/HANDOVER.ro.md). Raportează modificările și dovezile, starea curentă (propus / testat la nivel de sursă / testat în VM / testat pe hardware / blocat), reviziile exacte, riscurile rămase, impactul asupra regresiilor și următoarea acțiune concretă. Precizează impactul asupra installerului/actualizării/reparării și corecțiile potențial înlocuite. Include handover explicit pentru sesiunea responsabilă când este necesar; nu pretinde că altă conversație l-a primit fără confirmare de livrare.

Menține echivalentele engleză și română ale documentelor noi sau revizuite destinate proiectului, în același commit, cu linkuri reciproce. Păstrează materialele istorice/upstream și licențele; marchează materialul moștenit netradus, nu îl prezenta ca tradus. Dacă traducerile diferă, oprește-te și reconciliază cu proprietarul înainte de schimbarea contractului.

**Acest fișier nu autorizează rularea comenzilor, modificarea altor ramuri sau începerea unui build de installer.** Utilizatorul autorizează separat execuția. Regulile se modifică numai prin revizie bilingvă aprobată explicit de proprietar; nicio sesiune nu le poate redefini tacit.
