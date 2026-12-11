# [CORE2] P2.5 · GoldenGateStart: sursa originală nerecuperată, alternativa de reproducere

## Stare
- Sursa compilată a executabilului `GoldenGateStart` (lansatorul Xcode, `ro.goldengate.xcode-single`) **nu există** în materialele disponibile. Căutările din R2 nu se repetă.
- Lansatorul exista deja pe Build C/D, înainte de migrare.
- Singurul producător găsit, `GoldenGate-D-Xcode-Launcher-R7.py`, doar repară `prepare.py`.

## Ce se știe din bonurile existente (fără probă nouă)
- Mach-O 64-bit x86_64. Semnătură ad-hoc, CodeDirectory v20400, `hashes=4+3`, Identifier `ro.goldengate.xcode-single` (rapoarte/lansator-proba-20261209-230912.txt).
- Interpretorul din executabil este `/usr/local/lib/hao/python/bin/python3.12`. Rețeta MBP91 (PATCH-019) îl pune pe 3.14 prin legătură; vezi rapoarte/xcode-lansator-20261209-231420.txt.
- Comportament:
  - pornește `prepare.py` din `~/Library/Application Support/GoldenGate`;
  - fără dosarul de lucru iese cu „Xcode session: No such file or directory” (GG-C2-31/32);
  - cu proiecția v1-d82da… pornește Xcode (GG-C2-34, confirmat de owner 00:03).

## Alternativa de reproducere (explicit reconstrucție, nu sursa originală)
1. **Bon fizic, doar citire:** GG-C2-51 extins (secțiunea `[P2.5]`) citește de pe Golden sha256, mărimea și mtime, semnătura, Info.plist, dependențele, șirurile și dezasamblarea `__text` ale `/Applications/Xcode.app/Contents/MacOS/GoldenGateStart`. Rezultatul intră în rapoarte/portfile-<ora>/raport.txt.
2. **Specificație:** din șiruri și dezasamblare se scrie contractul exact: căi, variabile de mediu, argumente și codurile de ieșire.
3. **Reimplementare:** `GoldenGateStart-reconstruit.c`, care respectă contractul, compilat `-arch x86_64 -march=penryn` și semnat ad-hoc cu același Identifier. Se marchează în registru ca **RECONSTRUIT** (alt sha decât originalul).
4. **Echivalență:** aceeași comportare la cele trei stări dovedite (fără dosar de lucru, cu dosar, cu proiecție). Se verifică cu scripturile GG-C2-31/32/34 existente, fără probe noi pe originalul instalat.
5. **Pe Golden** rămâne originalul. Reconstrucția nu se instalează fără „da” de la owner.

## Bonul fizic (GG-C2-51, 10.12.2026 15:39, doar citire)
- **Executabil:**
  - sha256 `3754c4e4b5cff23e90fd598e324c2426d3c58c379de7531347756ae6a6e03fff`, 14960 B, mtime 09.12 23:14;
  - Mach-O x86_64, ad-hoc, Identifier `ro.goldengate.xcode-single`, depinde doar de libSystem.B.
  - Acesta e executabilul după rețeta PATCH-019, care a pus interpretorul pe `/opt/local/bin/python3.14`.
- **Info.plist (Xcode.app):** `CFBundleExecutable=GoldenGateStart`, `CFBundleIdentifier=ro.goldengate.xcode-single`, `GoldenGateSingleEntry=2`.
- **Fișiere:**
  - șirurile: `GG-C2-P2-5-GOLDENGATESTART-SIRURI.txt`;
  - dezasamblarea completă `__text` (540 de linii): `GG-C2-P2-5-GOLDENGATESTART-DEZASAMBLARE.txt`.

## Contractul (specificația pentru reconstrucție, din șiruri și dezasamblare)
1. Determină directorul acasă și directorul temporar Darwin. Dacă eșuează, scrie „Directorul temporar Darwin nu a putut fi determinat.” și iese.
2. Creează sesiunea `~/Library/Application Support/GoldenGate/Xcode-Locations/Sessions/Single-XXXXXXXX` (mkdtemp), cu jurnalele `Lansare.log` și `Selector.log`. Fără ea iese cu „Xcode session: …” (GG-C2-31).
3. Rulează pregătirea prin fork: `/opt/local/bin/python3.14 /Applications/Xcode.app/Contents/Resources/GoldenGate/prepare.py /Applications/Xcode.app`. Așteaptă terminarea (wait). Dacă pregătirea eșuează, scrie „Pregătirea sesiunii a eșuat (wait status %d).”
4. Setează mediul: `HAO_EXEC`, `DEVELOPER_DIR`, `XCODE_DEVELOPER_DIR_PATH`, `SDKROOT`, `TOOLCHAINS`, `TMPDIR`, `IDEXcodeSelectHelperLogLevel` și `IDEXcodeSelectHelperLogToFile`. Argumentele: `-IDEXcodeSelectHelperLogLevel` și `-IDEXcodeSelectHelperLogToFile`.
5. Face exec pe `…/Xcode-Locations/v1-d82da1eaba5f8a885a4a/Xcode.app/Contents/MacOS/hao` cu `…/MacOS/Xcode`, adică Xcode-ul proiecției v1, prin HAO. Jurnalul scrie „Pornire prin Finder, PID %ld, Xcode 27.2: %s”. Ieșirea standard merge în `/dev/console`.

Reconstrucția (pașii 3–4 de mai sus: reimplementare marcată RECONSTRUIT + echivalență pe cele 3 stări) are acum toate datele. Nu e necesară pentru funcționare, pentru că originalul rulează (PATCH-019 confirmat de owner). Se face doar dacă se cere sursă compilabilă.
