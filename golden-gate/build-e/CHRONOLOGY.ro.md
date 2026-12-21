# Build E — cronologia dezvoltării și a dovezilor

[MacBookPro9,1 · S26 · investigație încheiată](s26-source/README.ro.md) · [Istoric complet](s26-source/HISTORY.ro.md) · [69 de patch-uri](s26-source/PATCHES.ro.md) · [Compilare și verificare](s26-source/BUILD.ro.md) · [Dovezi](s26-source/EVIDENCE.json)

**21 decembrie 2026.** S26 pe SATA intern, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. Proprietarul a acceptat starea acestui Mac. Proba finală a trecut 41 de verificări. AMFI a rămas dezactivat.

20–21 decembrie · S25 a restaurat trei servicii Apple. Cryptex S5 a preluat corecțiile Wi-Fi, Spotlight și FaceTime. S26 a adăugat L18 și 959 de seturi AOT. După instalator urmează testul de actualizare la următoarea versiune de macOS.

**Istoric până la S24**

**20.12.2026 · S24.** Proprietarul a acceptat S24 pe un MacBookPro9,1 cu SATA intern. S23 este reperul anterior. După pornire au trecut 17 probe. Separat, 39 de verificări de integritate au trecut, 0 diferențe și 17 intrări Preboot necitite. **AMFI este oprit pe sistemul testat.**

S20 L14 a înregistrat 57/1/0. Echipa a retras 34 r3. S21 L16 cu 38 r5 a obținut 59/0/1. S22 L17 cu 30 r1 a obținut 61/1/1. Cele 13 probe S23 fac parte din cele 20 SATA. S24 r1 s-a oprit înainte de scriere. S24 r2 a restaurat symptomsd semnat de Apple și a eliminat legătura libGGGap.

[MBP9,1 S24 · SATA intern](s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](s23-source/BUILD.ro.md)

**15 decembrie 2026.** S17 38/0/0, S18 44/0/0, S19 52/0/0. Normalizarea Xcode pe Data are bonuri separate. [S19](s19-source/STATUS.ro.md).

[Cum construiești sursele](../BUILD-GUIDE.ro.md) — această etapă este o referință istorică; kitul complet nu este demonstrat.


[English](CHRONOLOGY.md) · **Română** · [Build E](README.ro.md) · [Registru](../governance/ISSUES.ro.md)

Checkpoint 10 decembrie 2026 (S3 / K1g; Core 2 separat). Orele sunt ora României când sunt precizate; datele aproximative nu sunt transformate în timestampuri inventate. Păstrăm încercările eșuate și rezultatele istorice; Bonurile și sursele publicabile sunt în dosarele R6E; dovezile brute private rămân excluse.

| Data | Etapă | Rezultat și limite |
|---|---|---|
| 2026-11-18–20 | A/B | Asamblare și desktop inițial; Setup Assistant a progresat cu excluderea automontării NTFS/exFAT; dual GPU și comutare directă observate. Agentul IconServices Intel donator Tahoe, rezultatele înguste SkyLight pentru mouse/modificatori și Foundation DateComponents sunt experimente/corecții istorice. Nu autorizează transplantul fișierelor Apple în E. |
| 2026-11-21–25 | C | 77 hardlink-uri comprimate recuperate; staging istoric 84/84 System + 3/3 Data. Dovezi Clang/linker/LTO, x86_64/ARM64/Universal 2, Xcode CLI și MacPorts 15/173. Vremea stabilă, animația și harta mare; mini-harta și unele funcții menubar rămâneau deschise. |
| 2026-11-30–12-01 | D / R12–R14 | Cercetare Kepler atașamente/DestinationRead și AIR; oracol controlat de randare. Experimentele D au inclus modificări în mai multe straturi (inclusiv PSP 3802). Se păstrează dovezile algoritmice utile, nu payload-ul istoric modificat. |
| 2026-12-01 | GG-I07 RT2 | 20/20 teste sintetice de reconciliere runtime raportate; fără certificarea update-ului/recuperării fizice. |
| 2026-12-02 | E0 / strategy | Reasamblare din intrări originale, conservare independentă E0 și C/D. GG-ARCH-2.3: HAO și OpenCore/EFI controlat separat; OCLP/PSP și macOS originale ca intrări protejate. Obiectiv nou: compatibilizare sistemică HAO și actualizări. |
| 2026-12-03 | E / login and Metal | R4R1 a recuperat imaginea login prin conversia descriptorilor. Activarea globală prematură R5 a regresat boot; R5R1 a corectat activarea la cerere. Archive R6 a fost încercat și retras deliberat prin R7/R7R1. Experimentele ulterioare cache/identity aveau limite de proveniență și boot; nu sunt reactivate automat. |
| 2026-12-04, morning/afternoon | E / witnesses | Desktop B3A1398D…; diagnosticul a separat pictogramele generice, simbolurile SwiftUI invizibile, crash-urile serviciilor și presiunea CPU. A/B Kepler controlat a recuperat 4/4 atașamente și simboluri; activarea timpurie a contat, cea tardivă a eșuat. Martorul Intel măsurat separat. Nu toate cererile ControlCenter au cauză comună demonstrată. |
| 2026-12-04, 18:57 EET | TAKEOVER-FINAL | Claude a raportat inventar read-only de preluare cu 778 intrări, definiții R2 confirmate după reboot, reconcilierea scriptului de livrare suprascris și dovezile lipsă. Fără obligație de inventar general al fiecărui fișier mare. |
| 2026-12-04, 19:40 EET | GG-ICON-XPC-R3 | 30.718 refuzuri listener în 93 secunde raportate la agentul utilizatorului; clientul nativ afectat. Candidat rezultat îngust __ISProcessIsRoot; fără dovadă cauzală fizică. Captura incompletă R1 invalidată ca dovadă a cauzei. |
| 2026-12-04, before 22:20 EET | APFS / GG-ICON-XPC-R4 | Extindere container 51,3 → 255,85 GB după corecția geometriei GPT, păstrând identitatea partiției; integritate PASS, boot ulterior confirmat. Definiții v2 aplicate; zero refuzuri nu demonstra corecția booleană cât timp agentul IconServices se închidea în Metal. |
| 2026-12-04, 22:39 EET | GG-METAL-ARCHIVE-R1 | Ambele GPU au reprodus Target device architecture is nil în sliceIDForDevice cu arhive exclusiv Apple-GPU. Identificarea adaptorului efectiv din cache; nu era o simplă lipsă a fișierului de pe disc. |
| 2026-12-04, 23:16 EET | GG-METAL-ARCHIVE-R2.1 | Gardă compilată, delimitată la inițializator/fabrică; teste izolate Intel și NVIDIA PASS. Ruta veche loadFromURL exclusă din cauza SIGSEGV la eliberare dublă. Preferă ruta identity la cerere pentru proba fizică, fără rebuild cache. |
| 2026-12-05, 00:33–00:47 EET | g2 / GG-METAL-ARCHIVE-R3 | 84/84 teste izolate raportate înaintea aplicării. Finalizarea snapshot/Preboot a eșuat inițial în stare intermediară; finalizată la 00:47 fără ștergerea snapshoturilor istorice. Checkpoint boot 8020E1F3…; fără modificări raportate ale intrărilor originale protejate sau Cryptex. |
| 2026-12-05, 01:10–01:40 EET | g2 physical | Agent utilizator stabil după bucla de crash; zero crash-uri sliceIDForDevice în bootul raportat, Dock funcțional dar pictograme încă goale. 454 mesaje precondiție RenderBox și 447 compilator în domeniul raportat de 60 min; motiv pipeline privat, neatribuit în ansamblu gărzii. |
| 2026-12-05, 01:49 EET onward | GG-METAL-KEPLER-R1 / K1 | Build PASS, preflight/aplicare PASS raportate; snapshot 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A, rollback g2 conservat. Trei fișiere HAO modificate, componente originale neatinse conform bonului. |
| 2026-12-05, 02:11 EET | K1 physical oracle | NVIDIA repetabil 4/4, 341/417 pixeli; martor g2/kill-switch 0/4. Intel 0/4 preexistent în acest oracol; comportament Binary Archive neschimbat. Nu deduce verdict general Intel din acest test. |
| 2026-12-05, by 02:40 EET | Desktop milestone / next action | Confirmare proprietar Finder, Dock, Aplicații, Setări, bara de meniu și imagini widgeturi desktop; Bluetooth/Wi-Fi vizibile, colțuri active funcționale. Control Center încă FAIL, icon Wi-Fi incorect, SecurityAgent separat. Următoarea sarcină GG-CONTROLCENTER-R1; registru public și checkpoint al strategiei de update. |
| 2026-12-05, după restartul K1 | GG-ICON-PERSISTENCE-R1 / K1, K1b | K1 refuza armarea când clasa Intel era deja încărcată (result=6); K1b a eliminat refuzul, dar a restaurat metodele Intel schimbate de lowererul D, lăsând oracolul Intel 0/4. Imaginile goale au intrat în cache. |
| 2026-12-05, 04:16–04:22 EET | K1c | Corecția ordinii inițializării driverelor și păstrarea hook-urilor Intel; numai libGGKeplerFramebuffer.dylib schimbată în aplicarea raportată. Intel 4/4 în ambele ordini, NVIDIA 4/4, simboluri 341/417; g2 neschimbat. Snapshot 71BD809E… |
| 2026-12-05, 04:50–05:25 EET | Persistență pictograme / acceptare proprietar | O singură curățare a artefactelor cache invalide anterioare; restart normal și cold boot PASS fără alte resetări. Proprietarul închide GG-ICON-PERSISTENCE-R1 la 05:25. Probele icon nou și relansare servicii neexecutate. Urmează crash-ul Swift key-path Control Center. |
| 2026-12-05–06 | Toolchain și upstream | Matrice 15/15, Release 3/3 și GUI cu mediu adaptat raportate; 173 porturi migrate. Runtime f3abab48 reconciliat, BE08ECE5 boot; bara sensibil mai rapidă. |
| 2026-12-06, 18:08–21:44 | GG-SNAPSHOT-R1 | 90FEAB55 boot; Control Center fără crash la comenzi în proba observată, WeatherMenu funcțional confirmat. Vremea parțială. Numărătoarea veche a crash-urilor invalidată. |
| 2026-12-06, seara–2026-12-07 00:14 | Calificare R3 | MODA-R2, K1e, X97, G4/G5 raportate la stadii private; Safari, FaceTime, Partajează și Dock urmărite separat. R3 neconstruit, calificare securitate obligatorie. [Checkpoint](CHECKPOINT-20261207.ro.md) |
| 2026-12-07 11:38–15:25 EET | Calificare R3 | Proprietarul aprobă noul upstream cu reparațiile demonstrate; build privat 25/0, MODA 20/0, AGGSPI 12/0, NSURL 14/0, Python 15/0, Dock 14/0; preflight PASS. |
| 2026-12-07 15:40–16:35 EET | R3 fizic | 3E52E2F0 boot/login, 51 PASS / 2 FAIL script / 4 INFO; 958 AOT v10; 16 intervenții locale active, 3 candidați. [Checkpoint R3](CHECKPOINT-20261207-R3.ro.md). |
| 2026-12-07, export 18:45 EET | Publicare surse R3 | Arhivă originală 300/300 verificări; seria exactă de cinci patch-uri reproduce arborii base/core/full offline. Module, definiții, teste și bonuri anonimizate publicate cu limite lowerer/rebuild explicite; candidații R4 separați. [Surse](r3-source/README.ro.md). |
| 2026-12-07–08 | R3 / stocare | A doua pornire 28 PASS/0 FAIL. Montare FAT/exFAT prin drivere native, integrare NTFS prin macFUSE/ntfs-3g aprobată de proprietar. BOOTCAMP read-write confirmat; USB/Eject și FSKit nativ rămân distincte. |
| 2026-12-08 | R4 / hardware real | Două porniri, NVIDIA fără flicker 80 s, 0/59 cadre temporale, orientare 10/10, Xcode Command+B 140,1 s. Runtime și AOT păstrate. 60/3/7/5 și 36/0/1/4 în ordinea PASS/FAIL/INFO/NOT_VERIFIED. [Dovezi](CHECKPOINT-20261208-R4.ro.md). |
| 2026-12-08 | R5 / cercetare | DSGUARD și G5 calificate privat, neinstalate; AirDrop/GENRES-BARE deschis. Verificarea Cryptex și recuperarea coerentă sunt criterii pentru următoarea tranzacție. [Sursele R4](r4-source/README.ro.md). |
| 2026-12-08 | R5 faza 2 → R5B | Regresia icoanelor/widgeturilor prin providerul Metal pe disc, rollback și G5 în cache. Safari Configurări, straturi Vremea, icoane și Spotlight acceptate fizic. |
| 2026-12-08–09 | R6C → R6D → R6E | R6C: regresie fundal/cameră din WithObserver. R6D păstrează patru sloturi GOT. R6E le elimină; fundal/cameră recuperate. Snapshot 46C43500, Cryptex a7708f62. LS-SLICE r2/r2b și NTFS guard r3 consemnate. |
| 2026-12-09 | Cercetare USDZ / cameră / AirDrop | S2 calificat privat, neconstruit; șapte probe USDZ, ultima cade; ERRBOX candidat separat. Nicio instalare a seriilor de cercetare. [Dovezi](CHECKPOINT-20261209-R6E.ro.md). |
| 2026-12-09 | Core 2 — profil distinct | Boot fizic pe ASUS P5Q/Q9300/GTX 780 Ti confirmat; 58/58 probe runtime sub Tahoe, nu acceptanță Golden. [Cronologie separată](../core2/CHRONOLOGY.ro.md). |
| 2026-12-10 | S3 | Acceptanță raportată 23/0/2; CMIO/indicator și compilator delimitat recuperate. [Checkpoint](CHECKPOINT-20261210-S3-K1g.ro.md). |
| 2026-12-10 16:52–17:55 | K1g / A1 | Un fișier HAO instalat; fundal dinamic absent la 17:15, NEACCEPTAT. Clasificare falsă crash .diag r2; candidat compilator neconstruit. Șapte manifeste lipsă recuperate și verificate. [Checkpoint](CHECKPOINT-20261210-S3-K1g.ro.md). |

[Dosarul K1c](ICON-PERSISTENCE-K1c.ro.md).

**Referințe publice istorice:** [A/B](../ISTORIC-A-B.md) · [B ledger](../REGISTRU-TEHNIC-B.md) · [C chronology](../build-c/CHRONOLOGY.ro.md) · [C Weather](../build-c/WEATHER-MENUBAR-20261125.ro.md) · [GG-I07](../milestones/gg-i07/rt2-reconcile-v1/MILESTONE.ro.md).
