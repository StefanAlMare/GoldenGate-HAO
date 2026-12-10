# MBP9,1 — S3 / K1g · predare surse

[English](README.md) · [Checkpoint](../CHECKPOINT-20261210-S3-K1g.ro.md) · [Audit JSON](INTAKE-AUDIT.json)

Patru documente ale executantului au fost citite; auditul reciproc al arhivei este raportat de Installer Core 2. Installer MBP9,1 nu a putut citi direct ZIP-ul original, bonurile interne, FILE-INVENTORY.tsv sau REDACTIONS.json. Nu declarăm reproducere independentă, integrarea surselor brute sau certificare instalabilă.

Core 2 raportează 1.162 fișiere ZIP, 1.161/1.161 SHA-256 PASS, patru documente separate identice, 1.158/1.158 intrări prezente conforme și 10/10 referințe Git Kepler comune. Șapte intrări sunt exportate dar absente conform acelui audit. La HEAD auditat nu există căi Git identice; identitatea hash sub alt nume rămâne neverificată, deoarece digesturile așteptate sunt inaccesibile.

- `evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt`
- `evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt`
- `evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt`
- `evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt`
- `evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt`
- `evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt`
- `evidence/orient-r2/payload-r4/SHA256SUMS.txt`

Solicită exclusiv manifestele originale fără corespondent identic, cu inventarul și evidența redactărilor corectate; fără recompilări sau repetarea testelor.

Recuperate conform raportului, neintegrate încă: SRC-02 generator ORIENT-R2, SRC-06 delta r5f/r5g, SRC-07 OfflineKit RT4.3, SRC-08 1.899 fișiere IF din release, SRC-10 reproducerea K1f-ds4. Deschise: SRC-01 proveniență exactă lowerer 50d01dad; SRC-04 arbore local/bonuri Swift Build 78bee270; generator IF, versiune NTFS instalată/launchd, SkyLight link-only, jurnal R7R6 și seria L1 exactă.

[R7R4/R7R5](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/) — material comun deja recuperat; nu se solicită din nou. Core 2 menține propriul C2-L1 Penryn. Nu publicăm binare Apple, jurnale private, EFI sau implementarea SimpleBCM.
