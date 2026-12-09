# scripts/ — scripturile .command (rulate pe iMac, cu MacBook-ul prin SSH sau cu discul E la iMac)

Fiecare subfolder corespunde unei tranșe sau unei probleme. Scripturile au fost rulate de Alex unul câte unul. Rapoartele lor sunt în `reports/`.

- `etapa2/`:
  - `GG-S2-Calificare-r2.command`: **PASS** 13:24.
  - `GG-S2-Calificare.command`: r1, FAIL 15/3 la 12:49.
  - `GG-S2-Construire.command`: **nerulat**.
- `r6/`: tranșa R6C → R6D → R6E (construire, instalare, acceptare, diagnostic), plus motorul de snapshot `r5f3r3/GG-SNAPSHOT-R5F3r3.command`.
- `r5b/`: ruta B (G5 în cache) și motorul `r5f3r2/GG-SNAPSHOT-R5F3r2.command`.
- `usdz/`: `GG-USDZ-Date.command` și proba `GG-USDZ-Punte.command` (r7 afc7996e); `arhiva/` = r4, r5, r6.
- `retea/`: ISS-054 (Date, Comparare, Cauza rulate; Finder **nerulat**).
- `xcode/`: LS-SLICE r1 și r2 (felia x86_64 pentru aplicațiile doar-arm64 de pe Data și root).
- `spotlight/`: studiul și construirea OBJC-GAP.
- `glpin/`: calificarea și proba locală GLPIN.
- `airdrop/`: probele GENRES, ERRBOX și colectarea AirDrop.
- `secagent/`, `iss045/`, `r49/`: probe doar-citire.
- `comun/gg-macbook.sh`: găsește MacBook-ul în rețea după cheia lui SSH, nu după IP.

**Atenție:** scripturile scriu pe discul MacBook-ului sau în Cryptex. Nu se rulează fără planul tranzacției și aprobarea proprietarului. EFI nu se citește și nu se atinge.

## Subfoldere
- `airdrop/`
- `comun/`
- `etapa2/`
- `glpin/`
- `iss045/`
- `r49/`
- `r5b/`
- `r6/`
- `retea/`
- `secagent/`
- `spotlight/`
- `usdz/`
- `xcode/`
