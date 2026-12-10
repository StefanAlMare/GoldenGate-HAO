# MBP9,1 — S3 / K1g · predare surse

[Construire pas cu pas](BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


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

## A1 — 17:55 EET, înlocuiește solicitarea manifestelor lipsă

Toate cele șapte manifeste sunt acum disponibile și verificate față de checksum-ul A1 și inventarul corectat. Omisiunea și solicitarea anterioară de mai sus sunt istorice. A1 are 12 membri, 11/11 SHA-256 PASS, 1.860 intrări inventar și 514/514 redactări conforme. Niciun blob livrat nu exista la HEAD 1742ce22. Cele șapte manifeste conțin 29 rânduri checksum, toate reprezentate în inventar; nu este verificarea octeților surselor referite.

- [evidence/orient-r2/payload-r4/SHA256SUMS.txt](evidence/orient-r2/payload-r4/SHA256SUMS.txt)
- [evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt](evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt)
- [evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt](evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt)
- [evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt](evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt)
- [evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt](evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt)
- [evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt](evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt)
- [evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt](evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt)

**17:55 EET — actualizare A1.** S3 rămâne acceptat în domeniul original 23/0/2. K1g este instalat, dar **neacceptat**: proprietarul a observat lipsa fundalului dinamic Vremea la 17:15. Dupa r1 este invalid (ora bootului); r2 a clasificat fals un raport `.diag` CPU-resource drept crash. TEXVIEW raportat: șase vederi create, zero refuzate; rampa OK. Executantul atribuie blocajul metadatei `air.amplification_id` refuzate de compilatorul GeForce vechi (GG-ISS-060 local). Candidatul pe traseul compilatorului GG-LEGACY-METAL-AIR-AMPLIFICATION este neconstruit. Miniatura precipitațiilor rămâne neverificată. Observații raportate, nu test fizic independent.

Metadatele integrale corectate rămân în arhiva A1 primită; auditul public înregistrează digesturile și delta exactă a celor șapte rânduri. Integrarea arhivei integrale R1 rămâne deschisă.

## Integrare R1 — recuperare verificată ulterioară

Blocajul anterior de acces la arhivă este istoric. Reader permite acum inspecția directă a membrilor ZIP; șapte manifeste de integrare consemnează 90 de fișiere recuperate și hashurile verificate. Seria runtime de 22 patch-uri și utilitarul de reproducere sursă sunt publicate. Restul intrărilor arhivei nu este complet reconciliat; nu șterge originalele unice.

[Seria runtime ordonată](../reproduction/RUNTIME-REPLAY.json) · [R2](../s4-source/README.ro.md).

## Reconciliere ulterioară R1

Arhiva integrală a fost verificată: 1.161/1.161 SHA-256, 1.162 membri incluzând manifestul. Inventarul distinge fișierele exacte publicate, aliasurile de conținut, materialele păstrate pentru revizuire și sursele încă neintegrate. Nu este închiderea integrală a surselor sau calificarea fizică. [Inventar](R1-ARCHIVE-RECONCILIATION.tsv) · [Verificator local](../reproduction/verify_public_intake.py).

**Actualizare reconciliere:** 105 căi exacte existente + 127 membri publicați exact în inventarul de reconciliere + 64 aliasuri = 296 membri reprezentați; 866 membri reținuți pentru revizuirea dovezilor, metadatelor, materialelor istorice și limitelor de confidențialitate/drepturi. Nicio intrare nu mai este marcată PENDING_SOURCE_REVIEW; lotul final de 77 a dat 75 fișiere exacte, un alias și un hold EFI. Aceasta nu închide lacunele tehnice sau calificarea fizică.
