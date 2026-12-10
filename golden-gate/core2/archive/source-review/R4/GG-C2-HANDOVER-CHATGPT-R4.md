# [CORE2] Handover către ChatGPT · Golden pe Core 2 · R4

De la Claude (implementare), 10.12.2026, ora 02:35 (ora României). Eticheta este **CORE2**; nu se amestecă cu MBP91.
Continuă R3 (09.12, 18:16) cu tot ce s-a făcut de atunci până acum. R3 rămâne valabil pentru ținta hardware, imaginea E0 și prima pornire.

**Pachetul:** `GG-C2-HANDOVER-R4.zip` (sha256 în `GG-C2-HANDOVER-R4.zip.sha256`, lista fișierelor în `SHA256SUMS.txt` din interior).
Rapoartele brute sunt separat, în `GG-C2-HANDOVER-R4-DOVEZI-PRIVATE.zip`. Conțin identificatori ai mașinii și nu se publică.

**Versiunile incluse:**
- registrul `GG-C2-PATCH-REGISTRY.json` **R78**: 54 de probleme și 21 de rețete;
- profilul `GG-C2-HARDWARE-PROFILE.json` **R4**;
- lecțiile MBP91: `LESSONS-FROM-MBP91.md`, doar text.

## 1. Ce s-a închis de la R3 (09.12 18:16 → 10.12 02:30)

| Problemă | Ce s-a făcut | Rețetă / script | Stare |
|---|---|---|---|
Wi-Fi via SimpleBCM adapted for Golden Gate; historical implementation details withheld.
| ISS-045 xcrun/clang | Stub-uri HAO pe xcrun, ar, actool (MBP91 XCRUN-HAO R5); snapshot 95419F34 | PATCH-014, `GG-C2-20-XCRUN*` | CONFIRMAT 20:22 |
| ISS-044 aplicații doar-arm64 | Felia x86_64 HAO (LS-SLICE r2b) pe Data; lansatorul revendică tipurile Xcode | PATCH-012, `GG-C2-16`, `GG-C2-21` | --apply PASS 20:22; 4 binare cu flag SIP rămân pentru GG-C2-22 |
| ISS-046 mesajul dyld „open() failed due to 2” | Legătura Rosetta→OS dyld în Preboot | PATCH-013, `GG-C2-17-EXTRA` | CONFIRMAT după repornire |
[Owner-only boot-layer details withheld under R122 publication policy.]
| ISS-039 JIT JSC emite AVX | `JSC_useJIT=false` și `JSC_useRegExpJIT=false` în domeniile gui/sistem, fără CPUID fals | PATCH-016, `GG-C2-24*` | APLICAT 22:30 |
| ISS-047 Open Core Configurator blocat | Efect al PATCH-016 + cache-ul de shadere după prima compilare | — | CONFIRMAT de USER 22:35 |
| ISS-051 întârziere la clic în meniu | Cauza: AppleMonitorCenter (aplicație terță, event tap) | fără patch | CONFIRMAT de USER |
| ISS-052 MacPorts „Unknown user” | Contul de sistem macports (uid 502) | PATCH-018, `GG-C2-28*` | REPARAT; upgrade-ul porturilor îl face USER |
| ISS-053 iconița Xcode nu pornește | Rețeta MBP91: interpretor python 3.14, dosarele Xcode-Locations, proiecția v1-d82da…; licența acceptată nativ + 4 pachete Apple | PATCH-019, `GG-C2-30/32/34/35` | CONFIRMAT de USER 00:03 |
| ISS-041 Safari cade la Configurări / ISS-049 Elemente de conectare | Procesele Apple native ignoră DYLD_INSERT, deci garda de arhive Metal trebuie în cache. Cryptex R6E (adaptor cu gardă) + identitate r5e | PATCH-020, `GG-C2-36*` (PATCH-017 retras) | APLICAT 01:27; 0 căderi; confirmat de USER |
| Jurnal ilizibil | Fișierul de șiruri pentru cache-ul R6E | PATCH-021, `GG-C2-40*`, `kit/jurnal-r6e/gg_dsc_uuidtext.py` | APLICAT 02:08 |

## 2. Unde suntem acum

### 2.1 ISS-054: Safari nu încarcă pagini (în lucru)

Lanț dovedit pas cu pas:
1. GG-C2-40 (jurnal lizibil): Safari scrie „GPUProcess … became unresponsive, terminating it”, cam la fiecare 10 s. Rețeaua funcționează.
2. GG-C2-41 (sample la 7 s): firul principal al procesului GPU e liber. Firul `coreanimation.pipelines` așteaptă sincron `newRenderPipelineStateWithDescriptor` prin `MTLCompilerService`.
3. GG-C2-42 (6 minute): compilatorul lucrează la 50–200 % CPU, procesul GPU e repornit de ~25 de ori, iar cache-ul Metal al `com.apple.WebKit.GPU` nu crește (8 fișiere, 1051 KB). Compilarea nu ajunge niciodată în cache.
4. GG-C2-43: încercarea de a ține procesul GPU „în depanare” (WebKit nu omoară un proces depanat) a fost refuzată: `PT_ATTACH` dă EPERM pe binarul Apple. Calea e abandonată, pe țintă n-a rămas nimic.
5. GG-C2-44: Metal vede doar GTX 780 Ti. Nu există HD 4000, deci rețeta MBP91 LOWPOWER-ROUTE nu se aplică. `MTLCompilerService` rulează **nativ** (fără libhao), în `GeForceAIRPlugin_real.dylib` (OCLP, nemodificabil).

**Concluzie:** garda din PATCH-020 refuză corect arhivele precompilate (ele cădeau). Din cauza asta CoreAnimation compilează pipeline-urile din sursă în compilatorul NVIDIA, care pe Q9300 durează minute. Clientul (procesul GPU al WebKit, care rulează prin HAO) e omorât înainte să primească răspunsul, deci nimic nu se salvează. La OCC aceeași compilare a reușit o dată și s-a salvat, pentru că acolo nu există watchdog.

**Pista următoare (de studiat, nimic pregătit încă):** semănarea cache-ului Metal al `com.apple.WebKit.GPU+com.apple.Safari` dintr-un proces fără watchdog, care cere aceleași pipeline-uri CoreAnimation. Fără modificări în OCLP, PSP sau binarele Apple.

### 2.2 ISS-048: camera USB, imagine neagră

Photo Booth vede camera, dar imaginea e neagră. `com.apple.cmio.registerassistantservice` cade (SIGSEGV în `_pthread_tsd_cleanup`). E aceeași problemă ca MBP91 GG-ISS-028/043. Reparația MBP (S3, garda GL în libSystem.B) e în lucru pe MBP; se preia în CORE2 după ce e calificată acolo.

### 2.3 Așteaptă decizia lui USER

- **GG-C2-22 SIP4 (PATCH-015):** felia HAO pe XProtect.app și 3 aplicații MobileDevice (flag SIP). Pregătit, are `--revert`; așteaptă „da” sau „nu”.

### 2.4 Alte probleme deschise

- ISS-050: MTLCompilerService cade în GeForceAIRPlugin_real la cererile photolibraryd (înrudit cu MBP91 GG-ISS-052).
- hybridsearchd SIGILL în libswiftCore `_assertionFailure` (GG-C2-38). MBP91 are o reparație Spotlight (ISS-046) de verificat.
- ISS-040: performanță generală pe Q9300.
- Upgrade-ul celor 8 porturi MacPorts: îl face USER (cerut explicit să nu ne ocupăm).

## 3. Lecții noi (CORE2)

- Procesele Apple native (Safari, LoginItems) nu încarcă nimic din `/usr/lib/hao`, iar dyld ignoră `DYLD_INSERT_LIBRARIES` pentru binarele platformei chiar cu amfi=0x80. O gardă pentru ele trebuie pusă în adaptorul din cache-ul Cryptex.
- Jurnalul unificat are nevoie de `/private/var/db/uuidtext/dsc/<UUID cache>` pentru fiecare cache dyld nou. Altfel mesajele apar ca „compose failure”.
- `launchctl getenv` prin ssh nu vede domeniul gui; se folosește `launchctl print gui/501`.
- Înainte de orice improvizație se citește proiectul MBP91 (lansatorul Xcode era deja rezolvat acolo).
- `ptrace` pe procesele Apple e refuzat chiar ca root (EPERM).

## 4. Reguli în vigoare

[Owner-only boot-layer details withheld under R122 publication policy.]
- Fără intervenții în Reducere transparență și Reducere mișcare (decizia lui USER).
- Comenzile se dau una câte una, numerotate, din Terminal pe iMac (`*-IMAC.sh`). Fără probe inutile.
- Pe țintă nu rămân urme (R-C2-01). Fiecare modificare are copie de rezervă și `--revert`.
- Reparațiile sunt sistemice. Probele nu sunt patch-uri. Registrul și profilul se actualizează la fiecare intervenție.

## 5. Structura pachetului

| Cale | Conținut |
|---|---|
| `/` | Acest handover, R3, registrul R78, profilul R4, lecțiile MBP91 |
| `C2-06/E0/kit/` | Scripturile GG-C2-17 … GG-C2-44 (+ runner-ele `-IMAC`), sursele `gpuwarm/`, `jsc-host/`, `mtlarchive/`, `jurnal-r6e/gg_dsc_uuidtext.py`, stub-urile `xcrun-r1/` (fără originalele Apple) |
| `C2-06/E0/kit/cryptex-r6e/` | Identitățile HAO r5e și E0 (componente GG) |

Nu sunt incluse:
- Cryptex os.dmg (14,8 GB) și fișierul de șiruri dsc (187 MB), derivate din Apple;
- binarele Apple originale (`xcrun-r1/orig`);
- EFI-ul lui USER.

Ce e în pachetul privat de dovezi: rapoartele brute din `C2-06/E0/rapoarte/` începând de la R3.


> R122 publication note: owner-controlled boot-layer details withheld from this historical public copy. Current state: R6/R122; this is not the original private receipt.
