# MBP91 · Lanțul de revenire (stare 10.12.2026 16:52)

Toate revenirile se fac cu discul țintă (volumul de sistem HAO și Data) atașat la o mașină de lucru, nu pe MacBook-ul pornit. Fiecare motor cere întâi un `--preflight`, care nu scrie nimic. Preflight-ul emite un jeton de aplicare și unul de revenire, legate de snapshotul de referință măsurat. Jetoanele reale sunt scoase din pachet (`<token>`).

Niciun motor nu șterge snapshoturi. Revenirea înseamnă: se selectează pentru pornire snapshotul de referință (bless, RootTo), apoi se verifică.

## Lanțul

| Pornire | Snapshot | Ce aduce | Motor | Revenire la precedentul |
|---|---|---|---|---|
| **actual** | 46BA8228 (K1g) | libGGKeplerFramebuffer K1g 275d24e9 | `install-recipes/snapshot-k1g/GG-SNAPSHOT-K1g.command` (prin `install-recipes/vreme-r4-k1g/GG-K1g-Instalare.command`) | `GG-K1g-Instalare.command --revert` → `GG-SNAPSHOT-K1g --rollback --approve <token>` → CC484768 |
| | CC484768 (S3) | identitatea r5g dccce48d, libhao L1 fbafeff5; Cryptex S3 5e52428f | `install-recipes/snapshot-s3/GG-SNAPSHOT-S3.command` + `GG-S3-Instalare.command` | ÎNTÂI Cryptex: `GG-S3-Instalare --revenire-cryptex` (perechea S2 422070e9; r5g admite și adaptorul S2), APOI `GG-SNAPSHOT-S3 --rollback --approve <token>` → F237AE10 |
| | F237AE10 (S2) | identitatea r5f a0a3a1af; Cryptex S2 422070e9 | `install-recipes/snapshot-s2/GG-SNAPSHOT-S2.command` + `GG-S2-Instalare.command` | `GG-S2-Instalare --revenire-cryptex` (R6E a7708f62), apoi `GG-SNAPSHOT-S2 --rollback --approve <token>` → 46C43500 |
| | 46C43500 (R6C/R6E) | identitatea r5e 208e1ed1, libhao 17cf46cb | GG-SNAPSHOT-R5F3r3 (publicat în `golden-gate/build-e/r6e-source`) | documentat în r6e-source |
| | 473967BD (R5B) → 224990E0 → AC9DC9AB → 0EAC206B (R4) → 3E52E2F0 (R3) → 90FEAB55 (R1) → BE08ECE5 (pre-R1) | istoric | publicate în r3-source / r4-source | — |

## Ordinea obligatorie

1. Cryptex-ul se întoarce înaintea snapshotului de sistem. Identitatea dintr-un snapshot mai vechi admite doar adaptoarele pe care le cunoaște. Identitatea r5g (S3) admite și adaptorul S2, deci după `--revenire-cryptex` sistemul S3 rămâne pornibil.
2. K1g nu atinge Cryptex-ul. Revenirea lui e un singur pas.
3. Data nu e scrisă de S2, S3 sau K1g. Straturile de pe Data (definiții HAO, LS-SLICE, garda NTFS) au revenire proprie: definițiile prin motorul R4, LS-SLICE cu `--rollback`, iar NTFS cu scriptul gărzii r3.

## Ce verifică motorul la revenire

- RootTo = snapshotul de referință.
- Fișierele din `/usr/lib/hao` și `/usr/libexec/hao` sunt egale, SHA-256, cu inventarul referinței.
- 157 de fișiere OCLP/PSP/patcher sunt identice înainte și după.
- Cryptex: fișierele mici prin SHA-256, `os.dmg` și `os.clone.dmg` prin mărime și mtime.
- EFI nu se citește și nu se scrie.

## Limite

- Revenirea K1g și S3 nu a fost exersată fizic. Doar preflight-ul și aplicarea au fost exersate.
- Revenirea S2 → R6E nu a fost exersată.
- Exersate fizic: rollback-ul R5 faza 2 (224990E0) și cel R1.
