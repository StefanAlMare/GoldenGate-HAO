# GG-ICON-PERSISTENCE-R1 — checkpoint tehnic K1c

**5 decembrie 2026, 05:25 EET · Acceptat de proprietar, rezultat fizic delimitat** · [English](ICON-PERSISTENCE-K1c.md) · [Build E](README.ro.md) · [Cronologie](CHRONOLOGY.ro.md) · [Registru](../governance/ISSUES.ro.md)

Țintă: MacBookPro9,1, Golden 27.2.1 / 26B131, Ivy Bridge, Intel HD 4000 + NVIDIA GT 650M, GMUX automat. Contract GG-ARCH-2.3 / E0 / addendumul din 5 decembrie. Sursa documentului: handoverul executorului și confirmarea vizuală a proprietarului, nu o repetare independentă a probelor sau publicarea bonurilor brute.

## Cauza și registrul intervențiilor

| Revizie | Observație demonstrată / cauză raportată | Stare |
|---|---|---|
| K1 | Armarea Kepler returna result=6 dacă MTLIGAccelDevice era deja încărcată; după restart ordinea de încărcare s-a schimbat. Pictogramele goale au intrat în cache. | Înlocuit, snapshot păstrat |
| K1b | A eliminat refuzul, dar a restaurat metodele Intel modificate de lowererul D. Oracolul Intel framebuffer-fetch a rămas 0/4; apelantul IconServices observat era AppleIntelHD4000GraphicsMTLDriver. | Înlocuit, snapshot păstrat |
| K1c | _install din lowererul D instalează traseul Intel numai dacă Intel este prezent la încărcarea lowererului. La armarea la cerere, se încarcă mai întâi imaginea driverului HD 4000 dacă lipsește, se păstrează hook-urile Intel și Encoder.m NVIDIA rămâne neschimbat. Delta sursă raportată: numai KeplerHAO.m. | Activ, acceptat de proprietar |
| Artefacte cache anterioare | Intrări goale de pictograme/Dock generate sub K1b; K1c le servea inițial fără randare nouă. O singură curățare a mutat artefactele invalide din căile active, păstrând dovezile. Regenerarea pe Intel a reușit. | Migrare unică, **nu** resetare recurentă sau distribuire cache per utilizator |

K1c rezolvă o dependență de ordinea inițializării în infrastructura grafică HAO comună, nu un workaround al unei aplicații. Nu forțează GPU Intel ca dispozitiv de randare; încarcă imaginea driverului Intel la nevoie, la armarea Metal. Încărcarea imaginii în fiecare proces Metal este limita raportată; nu s-au observat efecte adverse în domeniul testelor raportate, fără verdict general de performanță.

## Delta instalată raportată

| Element | Stare consemnată |
|---|---|
| Snapshot System activ | 71BD809E… (K1c) |
| Snapshoturi păstrate | C3DFCA4C… (K1b), 89B73D94… (K1), 8020E1F3… (g2), B3A1398D… (R7R7) |
| Fișier instalat schimbat | `/usr/lib/hao/libGGKeplerFramebuffer.dylib` — prefix SHA-256 5010f742… |
| Componente HAO păstrate | identity K1 prefix 2de9bb6b…; lowerer D prefix 50d01dad… |
| Intrări protejate | Fără modificări raportate la OCLP/PSP, fișierele macOS originale sau Cryptex în K1c; nicio scriere EFI de către intervenție |
| Observație EFI externă | Identitatea EFI s-a schimbat în afara comenzilor; consemnată ca eveniment separat, controlat de proprietar, nu schimbare HAO. Nu se deduce identitatea EFI pe întreg intervalul. |

Hash-urile complete, sursa originală, preimaginea/bonul exact și o probă fizică de rollback nu sunt publicate aici. Snapshoturile păstrate dovedesc existența opțiunilor de revenire, nu un rollback integral System/Data/Preboot.

## Dovezi și acceptare

| Bon raportat | Rezultat |
|---|---|
| Diagnostic-Repornire-031859 | Refuz K1 dependent de ordine |
| Diagnostic-Icoane-040416 | Apelant Intel în agentul pictogramelor, Intel 0/4 pe traseul anterior |
| Proba-K1c-041640 | Intel 4/4 în ambele ordini, NVIDIA 4/4; 341/417 pixeli alfa; arhivă g2 neschimbată; martor kill raportat 0/0 |
| Aplicare-K1c--apply-042226 | O bibliotecă HAO schimbată; OCLP/PSP/EFI/Cryptex protejate neschimbate în tranzacție |
| Proba-GPU-nvidia-044628 | Fără randare nouă când erau servite imaginile goale din cache |
| Icoane-Curatare-K1c-045058 | O singură curățare; pictograme regenerate pe Intel, zero erori de compilare și zero pictograme transparente în domeniul agentului |
| Persistenta-restart-050449 | PASS; fără resetare cache; 30 armări, toate cu Intel tratat, zero refuzuri; fără „Compiler failed” în afara SecurityAgent |
| Persistenta-coldboot-051917 | PASS, aceleași valori raportate; fără resetare cache |
| Acceptare proprietar, 05:25 | Persistența Finder, Dock, Aplicații, Setări și simboluri wireless confirmată; GG-ICON-PERSISTENCE-R1 închis în acest domeniu |

Perechea g2 UNSUPPORTED_LEGACY / precondiție RenderBox apare și când pictogramele funcționează; nu este demonstrată drept cauză a regresiei lor. Garda g2 este neschimbată. Cauzalitatea individuală a booleanului R4 rămâne nedemonstrată.

**Neexecutate, subiect închis de proprietar:** relansarea explicită a serviciilor și generarea unei pictograme noi, necachate, independent pe Intel/NVIDIA. Comenzile pregătite Proba-GPU și Icoana-noua sunt păstrate local conform handoverului. Nu este certificare generală Metal, widgeturi sau sistem. Widgetul Poze absent, bucla WeatherMenu, simbolul Wi-Fi incorect, erorile de compilare SecurityAgent și crash-ul Swift key-path Control Center rămân separate.

## Implicații pentru Installer / Update

Consemnează K1c drept rețetă candidată activă, K1/K1b drept înlocuite, păstrând dovezile originale. Rezolvă dinamic hardware-ul real, disponibilitatea driverului/providerului, ABI și proveniența sursei/artefactului compilat; păstrează activarea la cerere. Reutilizează oracolul ordinii GPU și dovezile de boot delimitate, testează dependențele schimbate material și validează instalarea curată și actualizarea fără cache de utilizator copiat. Dacă sunt identificate artefacte cache invalide vechi, reconciliază numai artefactele afectate, cu backup; niciodată resetare la fiecare login/boot. Păstrează macOS și OCLP/PSP autentice, EFI sub controlul proprietarului și recuperarea independentă. Nu se afirmă finalizarea GG-I01/GG-I03/GG-I07 sau OTA nativ.

Urmează GG-CONTROLCENTER-R1. Conservă K1c; verifică coerența runtime/interfețe/thunk-uri/ABI/AOT și crash-ul raportat swift_setAtWritableKeyPath. [Raportul X299 din 5 decembrie](../governance/EXTERNAL-RESEARCH.ro.md) este referință distinctă pentru această sarcină, nu sursa K1c.

**Atribuire:** StefanAlMare — proprietar și acceptare fizică; ChatGPT (OpenAI) — coordonator AI de proiect; Claude (Anthropic) — implementare AI și dovezi de inginerie raportate. Fundație HAO originală: lythka și contributorii. Nu se afirmă import de cod terț în K1c. Nu sunt publicate binare Apple proprietare, loguri private sau payload-uri noi de cod.
