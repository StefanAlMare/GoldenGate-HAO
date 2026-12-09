# Cronologie Core 2

Orele sunt locale, România (EET). Evenimentele și stările urmează R3/R2 Claude și confirmarea proprietarului; execuția probelor este distinctă de acceptarea sistemului.

| Dată/oră | Etapă | Rezultat |
|---|---|---|
| 2026-12-08 19:39–20:51 | P1–P5 | Interpreter Penryn, gardă JIT, SIMD, atomice 16 octeți, frontieră nativă și AOT; calificare fizică runtime. |
| 2026-12-08 21:45–22:52 | P6–P7 | P6 42/42 după reconcilierea oracolului; P7 4/4 audit frontieră nativă. |
| 2026-12-09 00:12 | P8 | Runtime revizia 2: 52/52. |
| 2026-12-09 01:06 | P9 | Golden+Penryn 9518510: 58/58 sub Tahoe 25G429. |
| 2026-12-09 02:41 | E0 | Verificări de asamblare raportate PASS; Build E R13, 26B131, donor/KDK 25G342, Cryptex generic, HAO R4/Penryn. |
| 2026-12-09 03:28 | E0 install | Instalat în container APFS separat pe fosta partiție Backup. |
| 2026-12-09 12:27 | PATCH-008 | Permisiuni HAO corectate; EACCES eliminat. |
| 2026-12-09 13:29 | PATCH-007 | Recuperarea ingress/purtătorului Metal pentru WindowServer. |
| 2026-12-09 13:55 | PATCH-006 | Planificator Metal clasic; login atins. |
| 2026-12-09 16:47 | PATCH-009 | USB 2 recuperat prin patch OpenCore LOWDMA aplicat de proprietar. |
| 2026-12-09 18:14 | PATCH-011 | Toolchain copiat; MacPorts port rulează, xcrun/clang nerezolvate. |
| 2026-12-09 18:20–18:25 | R3 | Proprietarul confirmă bootul Golden; R3 raportează desktop/login și accelerare grafică, cu defecte restante. |
| 2026-12-09 18:52:59 | Captură fizică | Prima imagine autentică pe Q9300/GTX 780 Ti, macOS 27.2.1 (26B131); numele gazdei mascat. [Dovadă](evidence/README.ro.md). |

**Confirmare ulterioară a proprietarului:** instalare doar pe partiția dedicată, Tahoe păstrat pe același disc fizic, pornire din același OpenCore. [Topologie](INSTALLATION-LAYOUT.ro.md).
