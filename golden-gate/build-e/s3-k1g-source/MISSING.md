# MBP91 · Ce lipsește (stare 10.12.2026)

> **Actualizare 11.12.2026 — R1 extins:** [auditul celor 20 de materiale noi](../../source-closure/recovery-20261211-mbp91-r1-delta/README.ro.md) înlocuiește lista de recuperare anterioară pentru SRC-01 și SRC-04. Cele cinci surse lowerer au fost confruntate cu payload-ul istoric; bonul rebuild și lista de exporturi brute rămân de primit, nu sursele. 78bee270 este SHA-256 al serviciului, nu commit; upstream 2d847030. Migrările C/D/E și sursele LD recuperate; lipsesc bonurile exacte și intrările locale restante. SRC-05 contract parțial, SRC-08 verificator derivat; niciun PASS fizic nou.

> **Actualizare 11.12.2026 — R1 GitHub:** [predarea reconciliată](../../source-closure/recovery-20261211-mbp91-r1/README.ro.md) și [registrul central curent](../../source-closure/SOURCE-CLOSURE.json) înlocuiesc lista istorică de recuperare de mai jos. Nu se solicită din nou surse deja recuperate. SRC-02 min/fam reprodus independent bit-identic. SRC-03 șablonul launchd și contractul de compilare extrase; readback-ul efectiv și porturile MBP rămân deschise. SRC-05 procedura SkyLight link-only și linkarea istorică recuperate; 20/28 jurnale R7R6 analizate privat, HOLD păstrat. SRC-07 RT4–RT4.4 reconstruite 5/5, Snapshot confidențiale; SRC-08 arhiva IF verificată și scriptul WeatherKit deja publicat. Restanțele reale: lowerer 50d01dad (contractul sursă–binar), toolchain 78bee270 și bonurile Build C specificate, contractul intrărilor comune și rollback, OfflineKit separat și generatorul IF. Nu confundăm fișiere lipsă cu teste încă neexecutate. Datele fizice din checkpointul original nu sunt actualizate artificial.

---

**Istoric la predarea originală (10.12.2026):**

Pentru fiecare lipsă: ce s-a căutat, unde e probabil, ce împiedică recuperarea, impactul și alternativa exactă. Nimic de aici nu e fabricat. Unde nu există o sursă, se spune.

## SRC-01 · Lowerer `libmetal-framebuffer.dylib` 50d01dad (326.752 B)

**Ce există:**
- Binarul, ca payload de intrare: `GG-METAL-KEPLER-R1-Candidat/payload` și `build/k1`. E identic cu cel instalat, dar e doar o copie.
- Trei arbori sursă candidați:
  - `GoldenGate-Framebuffer-Surse.zip` conține doi arbori identici, `buildd/pre3802/assembly/source` și `buildd/control-src/hao-patcher`, cu digestul `build/src` b669a33d;
  - checkout-urile `hao-patcher` și `hao-patcher-mbp91` au digestul `build/src` badab654, deci diferă de arhivă.

**Ce nu există:** în niciunul nu e un build.json, un jurnal de compilare sau un binar care să dea 50d01dad. Artefactul `hao-patcher-mbp91` step10 (`libmetal-framebuffer.dylib` 898cab41) e altul.

**Căutat:**
- `grep 50d01dad` în toate textele dosarului Golden;
- arhiva Framebuffer-Surse, despachetată și comparată;
- artefactele step10.

Apare doar în manifeste, rapoarte și handover-uri, ca hash așteptat.

**Locație probabilă:** dosarul de lucru Build D `~/Documents/Codex/2026-11-25/new-chat-2/work/buildd/` pe stația de lucru. Arhiva provine de acolo, după căile interne. E în afara dosarului conectat și nu a fost inspectat.

**Impact:** binarul activ nu poate fi reconstruit de un terț. Sursa candidată e publicată ca „comparație”, nu ca reproducere.

**Alternativă:**
1. Inspectarea doar prin citire a dosarului `buildd`, cu acordul lui Alex, după build.json, jurnalul de construire și obiectele intermediare.
2. Dacă lipsesc, o reconstruire din arborele b669a33d cu comanda din `build/metal-framebuffer`, apoi comparația exporturilor și a secțiunilor `__TEXT` cu 50d01dad. Asta ar arăta echivalența funcțională, nu identitatea.

## SRC-04 · Toolchain (Build C, Swift Build 78bee270, GoldenGateToolchain)

- Fișierele `GoldenGate-C-LD-verify-20261122-041834-f7bb5acb.txt`, `GoldenGate-C-Clang.HcenV1/Raport.jsonl` și `GoldenGate-Xcode-Arhitecturi-b2n9s5h0/Dovezi.zip` NU sunt în dosarul Golden pe stația de lucru. Căutarea a mers până la adâncimea 6, fără `run-*`, GG-CORE2 și GG-R5B/R6C.
- `GoldenGateToolchain` și `toolchain-de` nu sunt găsite acolo.
- **Locație probabilă:** MBP91, în `~/Developer` (unde rulează compilările HAO) și în dosarul temporar al raportului Clang. Accesul se face doar prin SSH, de Alex.
- **Impact:** Build C și Xcode/Swift Build nu se pot reproduce de un terț. Adaptarea instalată pe Data (GG-TOOLCHAIN-DATA r2) e publicată ca rezultat, fără arborele sursă complet.
- **Alternativă:** după acceptanța K1g, o probă doar de citire pe MBP91:
  - `git -C <swift-build> remote -v; rev-parse HEAD; status --porcelain; diff`;
  - listarea `GoldenGateToolchain`;
  - copierea rapoartelor Build C.

  Fără reconstruire.

## SRC-08 · Generatorul unităților IF

- **Închis:** datele. `hao-if-497f126.tar.gz` (756160d6, 844.733 B) are 1.899 de fișiere, identice SHA-256 cu `payload/root/usr/lib/hao/if` din release-ul oficial `lythka/hao-runtime v0.0.1-beta.1`, asset-ul `hao-runtime-26B131-497f12609b76-public.tar.gz` (d5b3f8dd…, 4.296.658 B). Ambele liste au digestul 13af23c9. Lista e în `evidence/registry/if-497f126-units.sha256`. „1.902” din raportul R3 numără și intrările de director.
- **Lipsește:** generatorul upstream al unităților. Nu e în release și nu e pe stația de lucru.
- **Unitatea instalată e87ba82e** (WeatherKit stackpack) e generată de `GoldenGate-D-WeatherKit.py` (Build D). Scriptul nu a fost găsit în rădăcinile colectate.
- **Alternativă:** setul complet se obține din release-ul oficial (metoda de mai sus). Regula de selecție (9 unități: SwiftUI/ControlCenter și WeatherKit) e în registru (GG-CORE-IF-*).

## SRC-02 · Generatorul definițiilor 26B131-4 (ORIENT/RTL)

- În pachet:
  - `GG-ORIENT-R2.command` (construiește și probează);
  - `GG-ORIENT-R1-Proba.command`;
  - sursele `GG-ORIENT-R2/sursa`, fără unitățile binare `.unit`, care sunt date generate și doar au hash;
  - payload-ul `26B131-4.haodefs`.
- **Lipsește:** un generator separat de scriptul R2. Nu a existat: definițiile au fost scrise de scriptul R2. Bonul 17/0 e în `evidence/orient-r2`.

## SRC-05 și SRC-06 · Cryptex și identitate

- **Producătorul R7R4:** gestionat de firul Core 2 (R85/R122). Nu l-am recolectat.
- **În pachet:**
  - diferențele S2/S3: etapele de exporturi `gg_s2_*`, `gg_s3_*`, `gg_s3r2_*`, readback, `gg_s2_cryptex.py`/`gg_s3_cryptex.py`;
  - sursa adaptorului S3 (adapter.m, compiler_guard.h, gl_tsd_pin.h, demand.h, diag.h, live_libsystem.h);
  - antetele identității r5f/r5g și diff-urile r5e→r5f→r5g.
- **Lipsesc:**
  - contractul complet de linking al adaptorului: comanda e în `GG-S3-Adaptor`/`GG-S2-Calificare`, din R6E publicat; lipsește un document separat;
  - procedura SkyLight link-only: Core 2;
  - jurnalul R7R6.

## SRC-03 · Stocare

- În pachet: GG-FSKIT-R2 (NTFS-GUARD-R3 gg-ntfsd.c, antete, rapoartele de instalare și verificare) și NTFS-AUTO (retras).
- **Lipsesc:**
  - versiunea ntfs-3g/macFUSE efectiv instalată pe MBP91;
  - plist-ul launchd exact, citit de pe țintă.

  Se citesc doar de pe MBP91. Nu s-a făcut acum.
- **Alternativă:** în GG-S3-Inventar sau într-o probă separată, doar de citire.

## SRC-07 · Installer GG-I07

- În pachet: OfflineKit `GoldenGate-GG-I07-OfflineKit-20261202-013826-19628` (RT4.3 și variantele Snapshot, manifestele).
- `GoldenGate-GG-I07-RT4*.tar.gz` nu a fost găsit în rădăcini.
- Stadiul real e documentat în registru. Motoarele GG-SNAPSHOT-* sunt implementările folosite efectiv. APFSVolumeTarget, USB și OTA sunt **neimplementate sau necalificate**.

## GoldenGateStart (P1.5)

Gestionat de firul Core 2 (contract, șiruri, dezasamblare). Implementarea marcată RECONSTRUITĂ nu e făcută în această predare. E o sarcină separată, cu aprobarea lui Alex.

## USDZ / Preview

Defectul HAO (dealloc CoreRE) e reparat de L1. Preview se oprește la limita hardware Placement heap (GT 650M). **Nu e declarat reparat.**

## Materiale omise după mărime sau tip (doar hash, la origine)

28 de fișiere peste 2,5 MB: jurnale complete, `.tgz` de dovezi. Au SHA-256 în `FILE-INVENTORY.tsv`, cu statusul `omitted-size`, și rămân în dosarul de lucru.
