# MBP91 · Ce lipsește (stare 10.12.2026 20:45, față de R1)

> **Actualizare 11.12.2026 — R1 extins:** [auditul celor 20 de materiale noi](../../source-closure/recovery-20261211-mbp91-r1-delta/README.ro.md) înlocuiește lista de recuperare anterioară pentru SRC-01 și SRC-04. Cele cinci surse lowerer au fost confruntate cu payload-ul istoric; bonul rebuild și lista de exporturi brute rămân de primit, nu sursele. 78bee270 este SHA-256 al serviciului, nu commit; upstream 2d847030. Migrările C/D/E și sursele LD recuperate; lipsesc bonurile exacte și intrările locale restante. SRC-05 contract parțial, SRC-08 verificator derivat; niciun PASS fizic nou.

> **Actualizare 11.12.2026 — R1 GitHub:** [predarea reconciliată](../../source-closure/recovery-20261211-mbp91-r1/README.ro.md) și [registrul central curent](../../source-closure/SOURCE-CLOSURE.json) înlocuiesc lista istorică de recuperare de mai jos. Nu se solicită din nou surse deja recuperate. SRC-02 min/fam reprodus independent bit-identic. SRC-03 șablonul launchd și contractul de compilare extrase; readback-ul efectiv și porturile MBP rămân deschise. SRC-05 procedura SkyLight link-only și linkarea istorică recuperate; 20/28 jurnale R7R6 analizate privat, HOLD păstrat. SRC-07 RT4–RT4.4 reconstruite 5/5, Snapshot confidențiale; SRC-08 arhiva IF verificată și scriptul WeatherKit deja publicat. Restanțele reale: lowerer 50d01dad (contractul sursă–binar), toolchain 78bee270 și bonurile Build C specificate, contractul intrărilor comune și rollback, OfflineKit separat și generatorul IF. Nu confundăm fișiere lipsă cu teste încă neexecutate. Datele fizice din checkpointul original nu sunt actualizate artificial.

---

**Istoric la predarea originală (10.12.2026):**

Lipsurile SRC-01, 02, 03, 04, 05, 06, 08 din R1 (`MISSING.md` R1) sunt **neschimbate**: nicio inspecție nouă nu s-a făcut. Nou de la R1:

## S4-01 · Cache-ul S4, os.dmg și fișierul uuidtext
- **Lipsesc** pentru că `GG-S4-Construire` nu a rulat: iMac-ul are 66 GB liberi, scriptul cere 80. Vezi `CLEANUP-REQUEST.md`.
- **Impact:** S4 nu poate fi calificat sau instalat. Nimic nu se fabrică: amprentele vor apărea doar din rulare.

## S4-02 · Motorul GG-SNAPSHOT-S4
- **Nu e scris încă.** Va fi derivat din GG-SNAPSHOT-K1g / S3 (publicate în R1): modulele identitate r5h, libhao L2, OBJC-GAP r1 și încărcarea lui în symptomsd (mecanismul rețetei 12, deja aprobat pentru Spotlight).
- **Impact:** fără el, B1/B2/B4 din lista unică nu se pot instala.

## S4-03 · Dovada cauzei exacte ISS-056
- Patch 22 e gardă + diagnostic. Locul exact al scrierii nu e dovedit static (instalarea unui dezasamblor în mediul de analiză a fost refuzată). Dovada vine după S4: o linie `GG_HAO_PLANWORD site=…` în jurnal sau absența căderii.

## S4-04 · Arborele sursă L2 complet
- În pachet: patch 22 (99ebb7c5) și digestul arborelui (63830ec8 = c3c11435 + 22). Arborele c3c11435 e descris în R1 (R3 c8fca352 + 06–21, publicat). Arborele L2 complet nu e copiat separat: se obține aplicând patch-ul.
- Varianta doar-diagnostic `22-HAO-IPTR-DIAG-r1` a fost scrisă și abandonată înainte de construire; nu e livrată.

## S4-05 · ISS-063 logd_reporter
- Doar analiza raportului .ips și jurnalul. Proba la rulare e amânată pe S4.

## S4-06 · Binare
- Adaptorul S4, r5h, L2, OBJC-GAP r1, gg_amp_test, gg_wifisel: doar SHA-256 (binare GG construite local, regenerabile din sursele livrate).
