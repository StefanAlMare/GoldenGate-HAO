# registry/ — registrul problemelor și al patch-urilor, profilul hardware

Versiunea curentă la 09.12 16:55. Regula permanentă a proiectului: aceste fișiere se actualizează la fiecare reparație, probă sau snapshot și se includ în fiecare handover.

- `GG-PATCH-REGISTRY-R1.md` / `.json`:
  - registrul: 55 de probleme (GG-ISS-001 … 054, 037B) și rețetele (patch-urile), cu starea fiecăreia;
  - primul segment al câmpului „stare” e cel mai nou, iar segmentele mai vechi sunt despărțite prin ` || `;
  - patch-urile contabilizate ca active: 24.
- `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md` / `.json`: profilul hardware și **starea fizică la zi** (`snapshot_pornire`, `snapshot_rollback`).
- `GG-MANIFEST-MBP91-R1.md` / `.json`: manifestul fișierelor din `/usr/lib/hao` pe referința R1.
- `generator/`: sursa din care se generează toate fișierele de mai sus (`data.py` = datele, `gen.py` = generatorul).

Regenerare:
```
cd registry/generator && mkdir -p /tmp/regout && python3 gen.py /tmp/regout
```
Generatorul afișează `24 4 55`: patch-uri contabilizate, candidați, probleme.

Nu se contabilizează ca patch-uri active: variantele retrase, testele, markerii, cache-urile și componentele Apple/OCLP/PSP/EFI.

## Subfoldere
- `generator/`

## Fișiere
| Fișier | Mărime (B) | sha256 (12) |
|---|---|---|
| `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json` | 20234 | fe60ea513a08 |
| `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md` | 18989 | b362714af930 |
| `GG-MANIFEST-MBP91-R1.json` | 9706 | 4c2e982203de |
| `GG-MANIFEST-MBP91-R1.md` | 6909 | bd771f27e4c6 |
| `GG-PATCH-REGISTRY-R1.json` | 490408 | 6803b8067135 |
| `GG-PATCH-REGISTRY-R1.md` | 334681 | 99522464611a |
