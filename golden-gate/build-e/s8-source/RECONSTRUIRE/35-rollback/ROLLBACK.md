# [MBP91] Rollback — separat de construire, probe și instalare

Toate revenirile se fac pe țintă (MacBook Pro 9,1), din iMac, cu discul MacBook-ului în modul descris de scriptul de instalare. Fiecare revenire creează un snapshot NOU cu conținutul referinței și îl selectează pentru pornire; nimic nu se șterge. Tokenurile sunt cele tipărite la instalare (rapoartele `Instalare-Sx-*.txt`).

| Treaptă | Snapshot instalat | Revine la | Comanda (din `30-instalare-tinta/Sx/`) | Token |
|---|---|---|---|---|
| S8 (L6) | 77A5E856 | S7 B5383CCA | `GG-S8-Instalare.command --revenire` sau `GG-SNAPSHOT-S8.command --rollback --approve aaba6be7db` | aaba6be7db |
| S7 (L5) | B5383CCA | S6 45D942CC | `GG-S7-Instalare.command --revenire` sau `GG-SNAPSHOT-S7.command --rollback --approve 7c460b0ed2` | 7c460b0ed2 |
| S6 (L4) | 45D942CC | S5 852213D1 | `GG-S6-Instalare.command --revenire` sau `GG-SNAPSHOT-S6.command --rollback --approve 5085eb52ea` | 5085eb52ea |
| S5 (K1h + L3) | 852213D1 | S4 79F146C4 | `GG-S5-Instalare.command --revenire` sau `GG-SNAPSHOT-S5.command --rollback --approve 2079e2c22c` | 2079e2c22c |
| S4 (Cryptex S4, identitate r5h, L2, ObjC gap r1) | 79F146C4 | K1g 46BA8228 | `GG-S4-Instalare.command --revenire` (toate); `--revenire-cryptex` (doar perechea Cryptex); `--revenire-date` (doar Data); sau `GG-SNAPSHOT-S4.command --rollback --approve f0b6e7c75e` | f0b6e7c75e |
| Mai vechi | 46BA8228 → CC484768 → F237AE10 → 46C43500 → 473967BD → 224990E0 → AC9DC9AB → 0EAC206B → 3E52E2F0 → 90FEAB55 → BE08ECE5 | — | vezi `../MBP91/registry-current` (profilul, `lant_rollback`) | — |

Rețetele de pe Data au revenire proprie: LS-SLICE `--rollback`, Xcode real `GG-Xcode-Mutare-Anulare.command`, toolchain r2 și FAT/NTFS prin scripturile lor (`25-date-tinta/`).
