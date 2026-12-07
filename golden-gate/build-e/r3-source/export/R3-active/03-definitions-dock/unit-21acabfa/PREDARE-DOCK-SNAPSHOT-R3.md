# Predare către SNAPSHOT-R3: unitatea Dock (GG-ISSUE-11, biluțe / Cmd+Tab)

**Stare:** DOVEDIT privat (R6 și R7), NEINSTALAT. Nimic modificat pe sistem. Instalarea o aprobă owner separat.

## Cauza (DOVEDIT)
Puntea HAO nu curăță cei 32 de biți ai rezultatului funcției private `_CPSEqualProcess` (SkyLight `__SLPSEqualProcess`, cod x86: `sete al`). Dock-ul arm64 testează `cbnz w0`, deci potrivește greșit o aplicație nouă cu alta deja deschisă. Biluța și „launch complete” ajung la iconița greșită. `killall Dock` doar reconstruiește lista pe altă cale.
Precedent: `__ISProcessIsRoot` (GG-ICON-R3/R4), aceeași clasă, reparată cu înregistrare `TYPED B`.

## Unitatea
- Fișier: `21acabfab6cc3ec9a3cf6d4d6b637f5a` (UUID SkyLight x86_64 pe MacBook). 423 B, sha256 `29112cb6cd9c4868ccdde63c952aa9273832e1a7852e974fc105e7b9075f6d62`. Same bytes în `unit.base64` (linie `ifunit UUID BASE64` pentru fișierul de definiții).
- 8 înregistrări (`records.tsv`): 4 vechi `TYPED C` (`_CGSInputButtonState`, `_CGSInputModifierKeyState`, `_SLSInputButtonState`, `_SLSInputModifierKeyState`) + 4 noi `TYPED B` (`_SLPSEqualProcess`, `__SLPSEqualProcess`, `_CPSEqualProcess`, `__CPSEqualProcess`).
- **OBLIGATORIU:** unitatea ÎNLOCUIEȘTE unitatea existentă cu același UUID din `26B131-N.haodefs` / `if/`. Nu se adaugă lângă ea (compozitorul refuză: shadowed_direct_unit / ifunit_conflict). Dacă pachetul R3 mai atinge UUID 21acabfa, se fuzionează, nu se suprapune.
- Dock-ul e proces „guarded”: citește doar `/usr/lib/hao/if` și definițiile, nu `HAO_IF_DIR`. Integrare prin compozitor (GG-I01), nu fișier brut.

## Dovezi
- R6 (privat, embedding cu stub și libhao private): fără unitate 12/12 greșeli, cu unitate 0.
- R7 (unitate fuzionată, MacBook 90FEAB55): 16 perechi; fără 12 greșeli, cu 0; „8 records, 4 at their addresses”; PASS=4 FAIL=0; ZERO LEFTOVERS. Raport: `GG-DOCK-R7/rapoarte/Dock-R7-20261207-024314.txt`.

## Criteriu fizic de acceptare (după apply, după autorizarea lui owner)
1. Reboot sau relogin curat, FĂRĂ `killall Dock`.
2. 5 lansări consecutive de aplicații diferite (inclusiv Configurări sistem, Notes, App Store, Telefon/Calendar/Contacte): biluța apare sub fiecare, rămâne, iconița nu mai sare la nesfârșit.
3. Cmd+Tab listează TOATE aplicațiile deschise.
4. Repetat la un al doilea boot (persistență).
5. Reparațiile CGS/SLSInput* existente continuă să funcționeze (unitatea fuzionată le păstrează; verifică și ele).
Rollback: snapshot tranzacțional (păstrează 90FEAB55 și BE08ECE5).

## Rămas deschis (IPOTEZĂ, neinvestigat)
- Alte funcții private cu rezultat bool/narrow fără intrare în `narrowret_gen.inc` (generat doar din antete publice). Audit ulterior, posibil generare din codul x86 al cache-ului.
- Registru: GG-ISSUE-11 (canonic, ChatGPT). Registrul local: neatins ca ID canonic duplicat.
