# Golden Gate — registrul viu al problemelor

[English](ISSUES.md) · **Română** · [Build E](../build-e/README.ro.md) · [Cronologie](../build-e/CHRONOLOGY.ro.md) · [Registru structurat](ISSUES.json)

**Checkpoint: 5 decembrie 2026, 05:25 EET (UTC+02:00).** Referință fizică: MacBookPro9,1, Golden 27.2.1 / 26B131, Build E/K1c. Registrul cuprinde cele 43 de puncte principale stabilite de proprietar și 7 subprobleme trasabile, nu 43 de defecte independente. 3 puncte principale și 4 subprobleme sunt închise în domeniul explicit al dovezii. Nu calcula un procent de „macOS complet” din aceste numere.

![Starea registrului tehnic](../images/project/progress-ro.svg)

Bifează și taie **numai** problema confirmată pe configurația actuală, în domeniul măsurat. Un PASS anterior rămâne în istoric, dar nu este PASS automat pe E. Păstrează ID-ul la regresie și redeschide punctul; nu șterge istoricul. Tabelele de mai jos provin din aceleași date bilingve ca ISSUES.json. Datele de început sunt repere documentare, nu neapărat prima apariție a erorii. Bonurile fizice g2/K1/K1c sunt raportate de executor și proprietar; logurile primare și captura K1/K1c nu sunt publicate în acest commit.

**Ordine:** P0 boot și recuperare → P1 desktop → P2A Metal/GPU și P2B Swift/ABI → P3 funcții vizibile → P4 compatibilitate, installer și update. O regresie la boot primește prioritate imediată. Dependențele sunt piste de verificat, nu cauze garantate. Acum: GG-ISSUE-25, Control Center; atribuirea booleanului R4 rămâne GG-ISSUE-07A, fără a bloca inutil progresul.

**Delta 05:25 — K1c:** regresia după restart K1/K1b a redeschis 07 și 23A; persistența confirmată de proprietar la restart și cold boot le închide din nou în domeniul testat. Numărătoarea rămâne 3 puncte principale + 4 subprobleme. [Dosar tehnic](../build-e/ICON-PERSISTENCE-K1c.ro.md).

- **✅ Fizic / delimitat** — rezolvare pe ținta și domeniul precizate
- **◐ Parțial** — progres fără închidere integrală
- **↺ PASS istoric** — dovadă pe build anterior, reverificare țintită
- **○ Deschis** — nerezolvat
- **△ Aplicat, neverificat** — aplicat, efect individual neconfirmat
- **▶ În lucru** — intervenție activă
- **◇ Planificat** — obiectiv, nu funcționalitate livrată

## P0 — Pornire și recuperare

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-01 | 2026-12-03 | ~~Ecran negru înainte de login~~ | ✅ Fizic / delimitat | E K1c a trecut restartul normal și pornirea la rece; păstrează traseul funcțional. Autentificarea și stabilitatea extinsă rămân separate. (R4R1 → g2 → K1 → K1c) | — |
| GG-ISSUE-02 | 2026-11-18 | Login loop / SecurityAgent / Setup Assistant | ◐ Parțial | Login la desktop recuperat; crearea unui cont nou și regresiile SecurityAgent rămân separate. (E physical login) | GG-ISSUE-01, GG-ISSUE-02A |
| GG-ISSUE-02A | 2026-12-03 | Căderi SecurityAgent | ○ Deschis | Handoverul K1c raportează 16 erori de compilare Metal în SecurityAgent, fără admitere HAO. Diagnostic separat, cu păstrarea semanticii autentificării. (E diagnostic / K1c handover) | GG-ISSUE-01 |
| GG-ISSUE-03 | 2026-12-03 | Instabilitate WindowServer | ◐ Parțial | Zero crash-uri în fereastra g2 raportată; testarea susținută pe ambele GPU rămâne deschisă. (g2 physical window) | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16 |
| GG-ISSUE-04 | 2026-12-04 | ~~Container APFS restaurat subdimensionat~~ | ✅ Fizic / delimitat | 51,3 → 255,85 GB, fsck_apfs exit 0, UUID-uri păstrate; pornirile ulterioare au reușit. Automatizarea installerului: 39. (GG-INSTALLER-APFS-RESIZE-R1) | — |
| GG-ISSUE-05 | 2026-12-02 | Reziduuri ale reparațiilor eșuate sau redundante | ◐ Parțial | Conservarea/clasificarea continuă; retrage numai artefactele dovedit redundante, cu rollback. (TAKEOVER-FINAL / GG-I01) | GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-06 | 2026-12-02 | Proveniența runtime-ului, definițiilor și cache-urilor | ◐ Parțial | Inventarul fizic și identificarea providerului sunt raportate; proveniența coerentă integrală rămâne deschisă. (TAKEOVER-FINAL / R7) | GG-ISSUE-42 |

## P1 — Desktop și interacțiune

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-07 | 2026-11-19 | ~~Pictograme generice sau absente în Finder/aplicații~~ | ✅ Fizic / delimitat | După regresia K1/K1b, K1c a recuperat pictogramele Finder, Dock, Aplicații și Setări; proprietarul confirmă persistența la restart și pornire la rece, fără alte resetări cache. Probele pentru icon nou și relansare servicii nu au fost executate; cauzalitatea individuală R4 rămâne deschisă. (GG-ICON-PERSISTENCE-R1 / K1c; owner acceptance 05:25) | GG-ISSUE-07A, GG-ISSUE-14A, GG-ISSUE-16A |
| GG-ISSUE-07A | 2026-12-04 | Rezultat boolean îngust IconServices | △ Aplicat, neverificat | __ISProcessIsRoot TYPED B aplicat în definiții v2; validare izolată, comparația cauzală fizică rămâne deschisă. (GG-ICON-XPC-R4) | GG-ISSUE-16A |
| GG-ISSUE-08 | 2026-11-19 | Finder lent / cursor ocupat | ◐ Parțial | Finder raportat responsiv după intervenție; extinderea stocării și alte corecții împiedică atribuirea exactă. Latența susținută nu este cuantificată. (g2/K1 owner report) | GG-ISSUE-07, GG-ISSUE-21 |
| GG-ISSUE-09 | 2026-11-20 | Dock nu reapare la margine | ◐ Parțial | Dock funcționează vizual pe g2/K1; interacțiunea exactă de ascundere/reapariție mai necesită o verificare punctuală. (B SkyLight / E K1) | GG-ISSUE-07, GG-ISSUE-10, GG-ISSUE-12 |
| GG-ISSUE-10 | 2026-11-20 | Etichete și mărirea Dock | ↺ PASS istoric | B a demonstrat corecția rezultatului îngust SkyLight pentru mouse; reverifică pe E numai dacă simptomul persistă. (B repair ledger) | GG-ISSUE-09 |
| GG-ISSUE-11 | 2026-11-20 | Indicator aplicații active în Dock | ○ Deschis | Indicatorul pe buildul actual nu a fost verificat independent. (B repair ledger) | GG-ISSUE-09, GG-ISSUE-14 |
| GG-ISSUE-12 | 2026-12-04 | Crash-uri Dock și dock.extra | ◐ Parțial | Zero crash-uri Dock în observația g2 raportată; acoperirea randării și stabilitatea de durată rămân deschise. (g2 physical reports) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-16A |
| GG-ISSUE-13 | 2026-11-20 | Tragerea ferestrelor / stare falsă Opțiune | ↺ PASS istoric | Corecția SkyLight pentru modificatori a fost validată fizic pe B; comportamentul E nu este izolat. (B repair ledger) | GG-ISSUE-20 |

## P2A — Metal și GPU

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-14 | 2026-11-30 | Inițializare Metal/framebuffer și DestinationRead | ◐ Parțial | K1c corectează ordinea inițializării Intel/NVIDIA în traseul framebuffer HAO; Intel 4/4 în ambele ordini și NVIDIA 4/4 în oracolul raportat. Acoperirea generală Metal rămâne deschisă. (GG-METAL-KEPLER-R1 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-14A, GG-ISSUE-16B |
| GG-ISSUE-14A | 2026-11-30 | ~~Kepler lowering: oracol atașamente și simboluri~~ | ✅ Fizic / delimitat | K1 a demonstrat NVIDIA 4/4 și 341/417 pixeli alfa (g2/dezactivat 0/4); K1c raportează Intel 4/4 în ambele ordini de încărcare și NVIDIA 4/4, cu comportamentul arhivelor g2 neschimbat. Înlocuiește rezultatul Intel 0/4 anterior doar pentru acest oracol. (R12 / Dec 4 A/B / Proba-K1c-041640) | GG-ISSUE-16B |
| GG-ISSUE-15 | 2026-11-30 | Compatibilitate AIR și compilare shader | ◐ Parțial | Cazul Kepler validat; atribuirea cererilor ControlCenter și erorile de compilare rămase sunt nerezolvate. (R12/R13 / activity 74314) | GG-ISSUE-14, GG-ISSUE-25 |
| GG-ISSUE-16 | 2026-12-03 | ABI descriptori Metal și compatibilitate arhive | ◐ Parțial | Traseul descriptorilor recuperat; corecție arhivă g2 limitată; păstrează semantica nativă și acoperirea. (R4R1 / g2) | GG-ISSUE-16A, GG-ISSUE-16B |
| GG-ISSUE-16A | 2026-12-03 | ~~Abort Binary Archive sliceIDForDevice~~ | ✅ Fizic / delimitat | Ambele GPU legacy au reprodus aserțiunea arhitectură nil; g2 84/84 izolat, apoi agent stabil în bootul observat. K1c păstrează g2 neschimbat; perechea raportată UNSUPPORTED_LEGACY / precondiție RenderBox apare și când pictogramele funcționează. Nu este suport integral arhive. (GG-METAL-ARCHIVE-R1–R3/g2 / K1c) | — |
| GG-ISSUE-16B | 2026-12-03 | Activarea providerului grafic comun HAO | ◐ Parțial | K1c păstrează hook-urile lowererului Intel și asigură prezența imaginii driverului Intel la armarea Metal la cerere, evitând refuzul K1 dependent de ordine. Restart și cold boot PASS; admiterea generală a providerului, inclusiv SecurityAgent, rămâne deschisă. (R5/R5R1 / R7R7 / g2 / K1c) | GG-ISSUE-14A |
| GG-ISSUE-17 | 2026-11-20 | Transparențe și artefacte NVIDIA | ○ Deschis | Reverifică artefactele vizuale efectiv rămase după K1; fără concluzie generală. (A/B engineering) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-18 | 2026-11-20 | Comutare GMUX și flicker | ◐ Parțial | Comutarea directă a fost demonstrată istoric; K1c readuce gpuswitch la automat (2). Stabilitatea comutării, flickerul și matricea hot-unplug rămân deschise. (A/B engineering / K1c handover) | GG-ISSUE-03, GG-ISSUE-14 |
| GG-ISSUE-19 | 2026-11-20 | Ecran negru la deconectarea HDMI din hub Thunderbolt | ○ Deschis | Eșec istoric; validează traseul exact separat de adaptorul direct. (A/B engineering) | GG-ISSUE-18 |

## P2B — Swift, ABI și stabilitate

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-20 | 2026-11-20 | Swift ABI: Optional, metadate, witness, callback-uri | ◐ Parțial | Mai multe corecții anterioare și cercetare upstream; frontiera tipizată rămasă trebuie demonstrată exact. (B Foundation / E ABI) | GG-ISSUE-25, GG-ISSUE-29, GG-ISSUE-33 |
| GG-ISSUE-21 | 2026-12-04 | Consum CPU / latență HAO | ○ Deschis | Măsoară după desktop stabil; separă buclele crash/retry, grafica și traseele Swift costisitoare. (Dec 4 diagnostic / Swift hotpath) | GG-ISSUE-07, GG-ISSUE-16A, GG-ISSUE-25 |
| GG-ISSUE-22 | 2026-12-04 | Căderi servicii de fundal | ○ Deschis | Separă familiile selector, copiere WeatherKit, callback și alte crash-uri. Handoverul K1c raportează 10 relansări WeatherMenu în 7 minute; fără ipoteză de cauză unică. (Dec 4 diagnostic / K1c handover) | GG-ISSUE-20 |

## P3 — Funcționalități vizibile

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-23 | 2026-11-20 | Simboluri Wi-Fi / Bluetooth în bara de meniu | ◐ Parțial | Vizibilitatea simbolurilor persistă în domeniul K1c acceptat; pictograma Wi-Fi rămâne incorectă. Verifică identitatea/starea separat de randare și reconectare. (GG-ICON-PERSISTENCE-R1 / K1c) | GG-ISSUE-23A, GG-ISSUE-31, GG-ISSUE-32 |
| GG-ISSUE-23A | 2026-11-20 | ~~Lipsa vizibilității simbolurilor Wi-Fi / Bluetooth~~ | ✅ Fizic / delimitat | Proprietarul confirmă vizibilitatea recuperată Bluetooth/Wi-Fi după restart și pornire la rece pe K1c; corectitudinea Wi-Fi rămâne la 23. (GG-ICON-PERSISTENCE-R1 / K1c owner acceptance) | GG-ISSUE-14A |
| GG-ISSUE-24 | 2026-11-25 | Orientare pictograme baterie / sunet | ↺ PASS istoric | Confirmată pe C; nu deduce precizia bateriei sau orientarea pe E din vizibilitatea generală a barei. (Build C Weather/menubar) | GG-ISSUE-30 |
| GG-ISSUE-25 | 2026-11-20 | Control Center nefuncțional | ▶ În lucru | Sarcina activă după K1c: SIGSEGV raportat în swift_setAtWritableKeyPath. Verifică întâi coerența runtime/interfețe/thunk-uri/ABI/AOT HAO, apoi frontiera Swift demonstrată; separă erorile Metal independente. (GG-CONTROLCENTER-R1 / K1c handover; X299 Dec 5 reference) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-20 |
| GG-ISSUE-26 | 2026-11-19 | Crash la lansarea Vremea | ↺ PASS istoric | C a demonstrat lansarea stabilă; E necesită reverificare punctuală. (Build C Weather) | GG-ISSUE-20 |
| GG-ISSUE-27 | 2026-11-25 | Animația și harta mare Vremea | ↺ PASS istoric | Confirmate de proprietar pe C; E necertificat. (Build C Weather) | GG-ISSUE-14, GG-ISSUE-20 |
| GG-ISSUE-28 | 2026-11-25 | Mini-harta Vremea | ○ Deschis | Istoric incompletă pe ambele GPU; testează după corecțiile grafice comune. (Build C Weather) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-29 | 2026-11-20 | Crash panou Baterie | ↺ PASS istoric | Puntea Calendar/DateComponents pe B a permis deschiderea panoului; verifică regresia E. (B repair ledger) | GG-ISSUE-20 |
| GG-ISSUE-30 | 2026-11-20 | Grafice istoric baterie și precizie indicatori | ○ Deschis | Deschiderea panoului nu demonstrează corectitudinea valorilor sau randării PowerLog/Charts. (B/C battery evidence) | GG-ISSUE-14, GG-ISSUE-20, GG-ISSUE-29 |
| GG-ISSUE-31 | 2026-12-02 | Conectare automată Wi-Fi la login | ○ Deschis | Legătura manuală funcționează; asocierea automată nevalidată. (GG-WIFI / E reports) | GG-ISSUE-23 |
| GG-ISSUE-32 | 2026-12-02 | Reconectare Wi-Fi după wake | ○ Deschis | Testează reconectarea naturală, fără serviciu artificial de reconectare. (GG-WIFI / E reports) | GG-ISSUE-31 |
| GG-ISSUE-33 | 2026-12-04 | Crash-uri widgeturi și extensii de sistem | ◐ Parțial | Unele imagini widgeturi desktop au fost recuperate pe K1, dar widgetul Poze este raportat absent pe K1c; familiile callback/crash rămân deschise. (K1 owner report / K1c handover) | GG-ISSUE-33A, GG-ISSUE-20, GG-ISSUE-22 |
| GG-ISSUE-33A | 2026-12-05 | ~~Lipsa imaginilor widgeturilor desktop~~ | ✅ Fizic / delimitat | Recuperare delimitată a imaginilor widgeturilor desktop pe K1, confirmată de proprietar, nu a tuturor widgeturilor; Poze este explicit în afara închiderii (problema 33). K1c nu certifică integral widgeturile. (K1 owner confirmation / K1c limits) | GG-ISSUE-14A, GG-ISSUE-16A |

## P4 — Compatibilitate și ciclu de viață

| ID | Prima consemnare | Problemă | Stare | Dovadă și limită | Dependențe |
|---|---|---|---|---|---|
| GG-ISSUE-34 | 2026-11-19 | Montare NTFS / exFAT și interacțiunea cu boot | ○ Deschis | Excluderea reversibilă de la automount a permis istoric Setup Assistant; montarea efectivă rămâne nevalidată. (A/B engineering) | GG-ISSUE-02 |
| GG-ISSUE-35 | 2026-11-21 | CLT, Clang, linker și LTO | ↺ PASS istoric | C a verificat builduri x86_64, ARM64/Universal 2 și LTO; păstrează rețetele, reverifică E la nevoie. (C toolchain evidence) | GG-ISSUE-06 |
| GG-ISSUE-36 | 2026-11-22 | Xcode GUI / First Launch | ◐ Parțial | Buildurile CLI pe C sunt verificate; GUI și regresiile curente E rămân deschise. (C Xcode) | GG-ISSUE-35, GG-ISSUE-20 |
| GG-ISSUE-37 | 2026-11-23 | Xcode Simulator / CoreSimulatorService | ○ Deschis | Serviciul efectiv și fluxul simulatorului nevalidate. (C Xcode / external references) | GG-ISSUE-36 |
| GG-ISSUE-38 | 2026-11-24 | Compatibilitate MacPorts | ↺ PASS istoric | C: 15/15 selectate active, 173 distincte active; fără afirmație de compilare/test individual pe E. (C MacPorts evidence) | GG-ISSUE-35 |
| GG-ISSUE-39 | 2026-12-04 | Installer universal / extindere APFS post-restaurare | ◇ Planificat | Redimensionarea fizică demonstrată; integrare necesară a geometriei dinamice, corecției GPT condiționate, backupului și validării; installer nevalidat. (GG-INSTALLER-APFS-RESIZE-R1 / GG-I03) | GG-ISSUE-04, GG-ISSUE-05, GG-ISSUE-06 |
| GG-ISSUE-40 | 2026-12-01 | Actualizare independentă HAO | ◐ Parțial | Prototip RT2 reconcile 20/20 sintetic; tranzacția/recuperarea fizică nevalidate. (GG-I07) | GG-ISSUE-05, GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-41 | 2026-11-30 | Software Update nativ / OTA / upgrade macOS | ◇ Planificat | Obiectiv de proiectare, nu compatibilitate livrată; păstrează Data și demonstrează update/rollback integral. (GG-I08/I09/I10) | GG-ISSUE-39, GG-ISSUE-40, GG-ISSUE-42 |
| GG-ISSUE-42 | 2026-12-03 | Reconcilierea dinamică a familiilor de cache | ◇ Planificat | K1c a necesitat o singură eliminare a artefactelor cache de pictograme/Dock invalidate anterior; fără resetare repetată la boot. Reconcilierea generală după dependențe rămâne planificată; regenerează numai artefactele afectate. (GG-I01/I07 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-06 |
| GG-ISSUE-43 | 2026-11-30 | Restabilirea nivelului maxim fezabil de securitate | ◇ Planificat | Obiectiv permanent; fără slăbirea autorizării pentru PASS; validează separat politica platformei. (GG-ARCH-2.3 / security) | GG-ISSUE-02, GG-ISSUE-06, GG-ISSUE-40 |
