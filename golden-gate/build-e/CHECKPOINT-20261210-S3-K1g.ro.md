# 10 decembrie 2026 — S3 acceptat delimitat; K1g instalat, acceptanță restantă

[English](CHECKPOINT-20261210-S3-K1g.md) · [R6E](CHECKPOINT-20261209-R6E.ro.md) · [Predare surse](s3-k1g-source/README.ro.md)

**MacBookPro9,1 · macOS 27.2.1 / 26B131**

Patru documente ale executantului au fost citite; auditul reciproc al arhivei este raportat de Installer Core 2. Installer MBP9,1 nu a putut citi direct ZIP-ul original, bonurile interne, FILE-INVENTORY.tsv sau REDACTIONS.json. Nu declarăm reproducere independentă, integrarea surselor brute sau certificare instalabilă.

S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED în testul fizic raportat. CMIO și indicatorul verde al camerei recuperate; zero căderi compilator Metal, WindowServer sau WallpaperAgent în fereastra observată. Finder Rețea a reapărut fără patch dedicat. K1g este instalat, fără acceptanță fizică. USDZ rămâne blocat de limita hardware Placement heap GT 650M; AirDrop, verificările punctuale de autentificare/servicii și recuperarea coerentă rămân deschise.

| State | Snapshot | Runtime / Cryptex | Acceptance |
|---|---|---|---|
| S2 | F237AE10 | r5f / 422070e9 | Acceptanță CMIO eșuată, 9 dec. |
| S3 | CC484768 | L1 fbafeff5 / 5e52428f | 23 PASS / 0 FAIL / 2 NOT_VERIFIED (14:07) |
| K1g | 46BA8228 | L1 fbafeff5 / 5e52428f | Instalat 16:52; acceptanță fizică restantă |

S3 raportează GLPIN r5, compiler guard r1c, live-libsystem r2, DIAG-QUIET r1 și admitere/exporturi native Kepler. K1g schimbă doar libGGKeplerFramebuffer.dylib (275d24e9), cu TEXVIEW r1 și ASTC r2; norii animați și miniatura precipitațiilor rămân neacceptate. Reproducerea bit cu bit K1f-ds4 a2a23150 este raportată de executant, în așteptarea auditului direct al manifestelor. L1 cuprinde seria raportată 06–21; ordinea exactă și ramurile suprapuse 08/17 necesită reconciliere. Nu autorizăm reutilizarea binarelor între platforme.

157 fișiere OCLP/PSP raportate identice; EFI necitit și nescris. Registru local: 62 probleme, 62 rețete, 48 active contabilizate, distinct de totalurile familiilor canonice publice.

[Stare raportată structurată](s3-k1g-source/REPORTED-STATE.json) · [Audit predare](s3-k1g-source/INTAKE-AUDIT.json)
