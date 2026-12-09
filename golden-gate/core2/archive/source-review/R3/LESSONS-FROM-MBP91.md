# LESSONS-FROM-MBP91 — R1 · CORE2

Lecții scrise din lucrul pe MacBook Pro 9,1. Nu conțin fișiere, binare sau rețete copiate.
Sursa: registrul MBP91 `GG-PATCH-REGISTRY R1` (08.12.2026, 18:00): 51 de probleme, 37 de intrări de rețetă și 21 de variante retrase sau înlocuite.
Fiecare lecție spune ce s-a întâmplat pe MBP91 și ce înseamnă pentru Core 2.

## Metodă

1. **Reparația sistemică învinge reparația punctuală.**
   - **MBP91:** garda Metal pentru arhivele binare a pornit ca reparație pentru Dock (GG-ISS-017). A ajuns gardă sistemică, apoi a trecut în adaptorul comun `libGGMetalABI`, singurul care o deține.
   - **CORE2:** suportul Penryn este un **profil în motorul HAO comun** (`PROFILE=penryn`, biți `HAO_CPU_*`), nu un fork Core 2 și nici patch-uri per aplicație.

2. **Înainte de patch, verifică upstream-ul.**
   - **MBP91:** bara de meniu lentă (GG-ISS-018) s-a reparat prin upstream (libhao f3abab48), iar patch-urile GG au fost retrase. Rebaza f3abab48 → e0422273 (GG-ISS-031) a închis mai multe probleme dintr-odată.
   - **CORE2:** auditul a verificat HEAD-ul upstream d25585f7 (nimic nou pentru CPU). Înaintea fiecărei trepte se reverifică upstream-ul. Commitul 980aaf25 nu se folosește până nu i se găsește sursa publică.

3. **Patch-uri minime pe o bază fixată, cu registru.**
   - **MBP91:** 21 de variante retrase sau înlocuite. Fără registru, nu se mai știa ce rulează.
   - **CORE2:** `GG-C2-PATCH-REGISTRY.json` se actualizează la fiecare intervenție. Instrumentele, probele și componentele OCLP/Apple nu se contabilizează.

4. **Probă privată înainte de instalare, rollback pregătit.**
   - **MBP91:** regresia după snapshotul R5 fază 2 (GG-ISS-050) a fost prinsă cu rollback-ul pregătit.
   - **CORE2:**
     - nicio componentă nu ajunge pe P5Q fără o probă în director temporar;
     - nu se face snapshot până nu se închid erorile urmărite;
     - fiecare instalare viitoare are rollback scris înainte.

5. **Datele de interfață se instalează în seturi minime.**
   - **MBP91:** setul complet `if/` (1.892 de unități, R14) și setul de 3 unități (R16) au dat boot loop (GG-ISS-021). Au mers doar seturi minime, cu `swift.thunks`.
   - **CORE2:** pe calea de pornire nu intră date ABI neprobate. Seturile se reconstruiesc minimal pentru donorul ales.

6. **Comportamentul nativ Apple nu se repară.**
   - **MBP91:**
     - iconița Wi-Fi/Ethernet (GG-ISS-014);
     - resetarea Control Center (GG-ISS-038);
     - așezarea icoanelor pe desktop (GG-ISS-048).
     Toate trei s-au închis fără patch.
   - **CORE2:** înainte de orice investigație, comparăm cu Tahoe-ul nativ de pe același P5Q. Dacă problema apare și acolo, nu e treaba noastră.

## HAO

7. **Cache-urile AOT nu supraviețuiesc schimbării runtime-ului.**
   - **MBP91:** 958 de cache-uri AOT v8 (3,6 GB) au fost retrase reversibil la trecerea pe alt libhao.
   - **CORE2:**
     - un cache AOT trebuie să spună ce CPU cere, inclusiv baza: formatul v11 (GG-C2-ISS-005);
     - cache-urile se generează pe profilul Penryn, nu se copiază de pe MBP91;
     - în P1, AOT v10 e refuzat explicit.

8. **Politicile dyld/DYLD_* și identitatea procesului.**
   - **MBP91:** politica DYLD_* trebuie să fie identică cu cea nativă (GG-ISS-002). `NSBundle.executablePath = /usr/libexec/hao` rămâne limitare documentată (GG-ISS-010).
   - **CORE2:** profilul Penryn nu atinge acest strat. Orice diferență observată pe P5Q se compară întâi cu MBP91, unde e deja calificat.

9. **Golurile Objective-C și Swift țin de donor, nu de CPU.**
   - **MBP91:** golul ObjC x86_64 (getter lipsă în felia x86_64, GG-HAO-X86-OBJC-GAP), metadatele Swift nerezolvate (GG-CORE-UNRESOLVED-DATA), sharingd cu `objc_retain(0x2)` (GG-ISS-036).
   - **CORE2:** sunt independente de Penryn. Reparațiile din nucleul HAO se moștenesc prin baza comună, nu se re-implementează.

## Grafică (Kepler)

10. **Pe P5Q, NVIDIA e singurul GPU, deci problemele „NVIDIA ca GPU de ecran” sunt centrale.**
    - **MBP91:**
      - pâlpâire în zonele transparente cu NVIDIA ca GPU de ecran (GG-ISS-035, prioritate maximă R4);
      - pipeline intern al driverului GeForce care cade în compilatorul Metal macOS 27 (GG-ISS-042);
      - SecurityAgent cu erori de compilare Metal (GG-ISS-023).
    - **CORE2:** acestea sunt primele de verificat pe GTX 780 Ti. Problemele de ordine Intel-înainte-de-NVIDIA (GG-ISS-015) nu se aplică, pentru că P5Q nu are GPU Intel.

11. **GPU fără memorie unificată și formate de textură.**
    - **MBP91:** gărzile Kepler au fost necesare pe GK107:
      - coerența bufferelor MANAGED (BUFCOH);
      - descriptorii de textură (TEXGUARD);
      - adâncime și stencil separate (DSGUARD);
      - accesul CPU la texturi (CPUGUARD);
      - ASTC emulat (Vremea).
    - **CORE2:** GK110B e tot Kepler, deci gărzile probabil se aplică, dar e alt cip, cu altă memorie și alt VBIOS: NOT_TESTED. Se recompilează pentru Penryn (GG-C2-ISS-007) și se probează pe rând.

12. **Prima folosire a unei aplicații poate dura minute.**
    - **MBP91:** o compilare Metal de ~180 s în MTLCompilerService la prima folosire (GG-ISS-045).
    - **CORE2:** pe Q9300 (2,5 GHz, fără L3, interpretor HAO până la JIT) va fi mai lent. Nu se confundă cu o blocare. Watchdogurile probelor au limite largi.

## Sistem, discuri, unelte

13. **exFAT/FAT/NTFS și FSKit.**
    - **MBP91:** sistemele de fișiere FAT/exFAT/NTFS nu se montau pe Golden și puteau bloca Disk Arbitration (GG-ISS-037).
    - **CORE2:** P5Q are o partiție exFAT „Backup” de 246 GB. Montarea ei pe Golden e un risc de calificat înainte de prima pornire Golden.

14. **Kexturile terțe și EFI.**
    - **MBP91:** kexturile terțe la cerere (GG-ISS-040) și hash-ul EFI schimbat după R4 (GG-ISS-047).
    - **CORE2:** EFI rămâne la proprietar. Nu citim `config.plist` fără cererea lui și nu tragem concluzii despre OpenCore din hash-uri.

15. **Uneltele de dezvoltare.**
    - **MBP91:**
      - xcodebuild și SwiftPM sub HAO (GG-ISS-009, GG-ISS-011);
      - python3 din CLT (GG-ISS-029, GG-ISS-030);
      - lansatorul Xcode (GG-ISS-020).
    - **CORE2:** SDK-ul macOS 27 nu se leagă pe Intel (GG-C2-ISS-008). Build-urile de laborator folosesc SDK 26.5 cu shim; build-ul de release se decide separat.

## Lucrul cu Alex

16. **Comenzi una câte una, numerotate, fără teste inutile.** Dacă e dubiu că s-a umblat la un fișier, îl întrebăm pe Alex întâi.

17. **Zero urme pe țintă (R-C2-01).** Lecția vine din CORE2, nu din MBP91: colectorul R1 a lăsat 5 rapoarte `.ips`. De aici:
    - probele cu semnale rulează în procese copil, cu porturile Mach dezactivate;
    - fiecare probă are watchdog;
    - fiecare se verifică singură la final;
    - filtrele se testează pe formatul real al fișierelor (căile din `.ips` sunt scăpate și mascate).

## Lecție inversă (CORE2 → MBP91), 08.12.2026

**Laboratorul pe Haswell+ vede alt cod Apple decât ținta.**
- **CORE2:** iMac-ul de laborator (i9-9900K) încarcă cache-ul dyld x86_64h, iar P5Q și MBP 9,1 încarcă cache-ul x86_64 generic. Funcțiile variadice din x86_64h salvează XMM cu instrucțiuni VEX, pe care decodorul HAO upstream nu le citea. Pe iMac, `appendFormat:` pierdea argumentele, iar blocks2 secțiunea 5 cădea (GG-C2-ISS-026, reparat în GG-C2-PATCH-002).
- **Pentru MBP91, ca lecție:** o diferență apărută doar pe iMac nu înseamnă automat o eroare pe MacBook. Se verifică întâi ce cache dyld încarcă fiecare mașină (`/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/`). Nu s-au atins fișiere MBP91.

## L-C2-E0-1 (09.12.2026) — fundația = R13 + TOATĂ diferența System a MBP91, nu doar /usr/lib/hao
E0 a luat din MBP91 doar /usr/lib/hao și /usr/libexec/hao. Pe MBP91, WindowServer își încarcă ingress-ul printr-un fișier din afara acestui arbore (/usr/lib/dss_shim.dylib cu un LC_LOAD_DYLIB în plus). Fără el WindowServer cade pe Kepler. Regula: înainte de compoziție, inventar complet System MBP91 vs bază (cale, tip, mărime, mod, proprietar) și fiecare diferență clasificată; și modurile directoarelor (R13 avea /usr/lib/hao 700).

## L-C2-E0-2 (09.12.2026) · reparațiile MBP91 legate de topologia GPU
- Pe MBP91, ingress-ul WindowServer alege planificatorul clasic al compilatorului Metal (Scheduler-HAO) doar pe ramura cache-ului per GPU, care cere exact Intel + NVIDIA.
- Pe o mașină cu un singur GPU (P5Q), ramura nu rulează și WindowServer revine la planificatorul modern. Rezultatul e același watchdog pe care MBP91 Build E îl avea înainte de Scheduler-HAO (GG-C2-ISS-036).
- Regula: la portarea unui modul MBP91, verific fiecare condiție de admitere. O reparație care ține de calea software (driver Metal legacy, compilator 3802) nu are voie să depindă de o condiție hardware a MBP91 (două GPU-uri, HD4000, panou intern).
- Semn în jurnal: lipsesc markerii pe care MBP91 îi scrie (aici GG_E_GPU_CACHE și GG_E_MTL_SCHEDULER), deși ingress-ul rulează (GG_E_R4_NATIVE PREPARED).
- Un jurnal unificat Darwin 27 se citește pe un host 26 fără `log show`: blocurile 0x600d din .tracev3 sunt LZ4/LZBITMAP (algoritm 0x702 în libcompression), iar șirurile se extrag direct.

## L-C2-E0-3 (09.12.2026) · kexturile EFI pentru Golden E se iau de la MBP91, nu de la Tahoe
- Golden E (26B131) rulează familiile de rețea ale donorului Tahoe 25G342 (IOSkywalkFamily A6EDB8DB, IO80211Family 4C2B4969). Nu rulează familiile GoldenGate 26B123 pentru care sunt făcute profilurile „GoldenGate” din kexturile upstream (de exemplu SimpleBCM).
- Pe MBP91, SimpleBCM a fost reconstruit cu profilul Golden scos din BootKC-ul real 26B131 (SimpleBCM-1.2.1-MBP91, 1239cc0c).
- Regula: pentru orice kext din EFI care are profil pe versiune de Darwin, Golden ia construcția validată pe MBP91, nu pe cea din EFI-ul Tahoe al mașinii.
- Corecție la GG-C2-06-EFI-LISTA §6: pe MBP91 Golden E, Wi-Fi-ul merge prin SimpleBCM. IOSkywalkFamily blocat, IO80211FamilyLegacy și AirPortBrcmNIC-Tahoe sunt dezactivate în config.

## L-C2-E0-4 (09.12.2026) · Darwin 27 presupune VT-d pentru DMA pe 32 de biți
- Kernelul Golden nu mai are pool-ul de memorie joasă (vm_lopage) și nici KMA_LOMEM în IOKernelAllocateWithPhysicalRestrict. Pe MBP91, AppleVTD mapează DMA sub 4 GB, deci problema nu se vede.
- Pe orice placă fără VT-d (P45/ICH10, Core 2) cu RAM peste 4 GB, dispozitivele cu DMA pe 32 de biți (EHCI) primesc pagini peste 4 GB și dau Host System Error.
- Ce a mers pe MBP91 nu dovedește nimic pe Core 2 când diferă IOMMU-ul. Verifică întâi AppleVTD în ioreg.
