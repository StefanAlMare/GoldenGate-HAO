# Core 2 chronology

Times are Romanian local time (EET). Events and statuses follow Claude R3/R2 and the owner confirmation; test execution is distinct from system acceptance.

| Date/time | Stage | Result |
|---|---|---|
| 2026-12-08 19:39–20:51 | P1–P5 | Penryn interpreter, JIT guards, SIMD, 16-byte atomics, native boundary and AOT; physical runtime qualification. |
| 2026-12-08 21:45–22:52 | P6–P7 | P6 42/42 after oracle reconciliation; P7 4/4 native-boundary audit. |
| 2026-12-09 00:12 | P8 | Runtime revision 2: 52/52. |
| 2026-12-09 01:06 | P9 | Golden+Penryn 9518510: 58/58 under Tahoe 25G429. |
| 2026-12-09 02:41 | E0 | Assembly checks reported PASS; Build E R13, 26B131, donor/KDK 25G342, generic Cryptex, R4 HAO/Penryn. |
| 2026-12-09 03:28 | E0 install | Installed in a separate APFS container on the former Backup partition. |
| 2026-12-09 12:27 | PATCH-008 | HAO permissions fixed; EACCES cleared. |
| 2026-12-09 13:29 | PATCH-007 | WindowServer Metal ingress/carrier recovery. |
| 2026-12-09 13:55 | PATCH-006 | Classic Metal scheduler; login reached. |
| 2026-12-09 16:47 | PATCH-009 | USB 2 recovered by owner-applied OpenCore low-DMA patch. |
| 2026-12-09 18:14 | PATCH-011 | Toolchain copied; MacPorts port runs, xcrun/clang unresolved. |
| 2026-12-09 18:20–18:25 | R3 | Owner confirms Golden boot; R3 reports desktop/login and graphics acceleration, with remaining defects. |
| 2026-12-09 18:52:59 | Physical capture | First authentic Q9300/GTX 780 Ti desktop image, macOS 27.2.1 (26B131); hostname masked. [Evidence](evidence/README.md). |

**Additional owner confirmation:** partition-only installation, existing Tahoe on the same physical disk retained, both using the same OpenCore boot environment. [Layout](INSTALLATION-LAYOUT.md).
