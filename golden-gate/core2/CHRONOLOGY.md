# Core 2 chronology

**Confirmed Core2 reference — R434 / R6.73.** R8 boots with the previous USB map. R9 was reinstalled and awaits post-boot acceptance. [R11 status](r11-source/STATUS.md) · [Build and recovery](r11-source/BUILD.md).

**R348 / R6.28 installed.** C2N-B + R2 with UPSTREAM-R1 and applied C2X, snapshot `C57D92A6`. [R10 technical status](r10-source/STATUS.md).

**R9 installed reference — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 records scoped physical results. Full R2 acceptance remains open. [R9 status, evidence and build](r9-source/STATUS.md).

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

## R4 — stabilization, reported events

[R4 handover, sources and exact receipt requests](CHECKPOINT-20261210-R4.md). Times are EET.

| Date/time | Stage | Reported result |
|---|---|---|
| 2026-12-09 19:42 | ISS-037 | Wi-Fi via MBP91 SimpleBCM, owner-applied EFI. |
| 2026-12-09 20:22 | PATCH-012/014 | xcrun/clang and LS-SLICE on Data; SIP4 remains unapplied. |
| 2026-12-09 21:51 | PATCH-010/013 | NTFS read-write confirmed in handover; dyld message removed after restart. |
| 2026-12-09 22:30–22:35 | PATCH-016 | JSC no-JIT workaround; OCC reported recovered. |
| 2026-12-09, evening | ISS-051 / PATCH-018 | Menu delay attributed to third-party app; MacPorts account reported repaired. |
| 2026-12-10 00:03 | PATCH-019 | Xcode launcher confirmed in handover. |
| 2026-12-10 01:27 | PATCH-020 | Cryptex R6E/r5e identity; Safari Settings crash reported removed; PATCH-017 withdrawn. |
| 2026-12-10 02:08 | PATCH-021 | Unified log readable after cache string generation. |
| 2026-12-10 02:12–02:29 | ISS-054 | Metal pipeline wait, GPUProcess loop; PT_ATTACH failed. Navigation remains open. |
| 2026-12-10 02:35 | R4 | Source intake, R78 registry; GG-C2-45 later suspended, not installed. |

No independent reproduction PASS is assigned solely from the handover.

## R85 — source recovery and Safari investigation

| Date/time EET | Stage | Evidence / limit |
|---|---|---|
| 2026-12-10 02:45 | GG-C2-45 / PATCH-022 | Suspended before installation; no incomplete responses. |
| 2026-12-10 03:10 | GG-C2-46 | Metal request receipt recovered; WebKit.GPU stall remains. |
| 2026-12-10 03:12 | GG-C2-47 | Capture r1 cd1de901 installed, readback and bless rc=0; probe, not repair. |
| 2026-12-10 03:25 | ISS-054 | Slow navigation reported by owner in R85; Xgc pipeline reported, r2 and GG-C2-50 unqualified. |
| 2026-12-10 03:56 | SOURCE-CLOSURE R2 / R85 | Producers and receipts recovered; 54 issues/22 historical recipes; inconsistent active manifest, editorial reconciliation. |

[R2 source and evidence dossier](archive/source-review/R4-closure-r2/README.md). No probe promoted to active repair; no complete reproduction claim.

## R6/R6.1 — R122, 10 December

| EET time | Stage | Reported result / limit |
|---|---|---|
| 09:51–11:04 | GG-C2-53/54 | Genuine Xgc precompile/reuse; 29/29 then 96/96 pipelines reported. |
| 11:26 | PATCH-023 | PCQ agent reported installed. |
| 12:20–12:37 | PATCH-024/025/026 | r3 adapter and CoreWiFi/CoreSpotlight layers reported working. |
| 12:33 | PATCH-027 | Temporary hybridsearchd configuration, not structural repair. |
| 13:47 | PATCH-028 | R6F/JSC-AVX; JIT enabled, PATCH-016 withdrawn, 2/2 tests reported. |
| 14:40 | PATCH-029 | C2-L1 built, not installed. |
| 15:24 | GG-C2-68 | C/C++/ObjC reported working; Swift slow, probe stopped. |
| 15:39 | GG-C2-51 | Active NTFS Portfile and GoldenGateStart documentary receipt recovered. |
| R122 | Register | 54 issues, 29 historical recipes, 24 active/integrated, 26 probes. |

[R122 dossier](archive/source-review/R6-R122/README.md). Raw R6 receipts not yet available. No automatic qualification.

## R6.2 / R7 and later R163 — 10 December

| Time (EET) | Record | Scope |
|---|---|---|
| 15:36–15:43 | GG-C2-69 | C2-L1 18 PASS / 0 FAIL / 1 INFO; recovered receipt. |
| 16:44 | GG-C2-70 r2 | R6G / C2-L1 / r5g installation PASS reported. |
| 17:02 | GG-C2-71 | 14/0 reported; Weather and Photo Booth alive for 60 s, camera image unverified. |
| 22:14 | GG-C2-84 | R163 records owner-reported Swift Command Line Tool build 29.7 s after login; raw log pending. |
| 23:08 onward | R163 | Preview abort attributed outside libhao; Kepler placement heap limit. R6H/C2-L3 and R6H-S4 candidates not installed in available evidence. |

[Recovered dossier](archive/source-review/R6.2-R7-recovery/README.md) · [R163 public projection](archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). 57 issues, 30 historical recipe IDs, 23 active/integrated, 48 probes in R163; not a compatibility percentage. R122 remains historical. No universal installer or physical rollback qualification.

**11 December — Core 2 R4 receipt recovery:** [Reviewed sources and original receipts](archive/source-review/R4-recovery-20261211/README.md). GG-C2-70 PASS, 71 14/0, 14 ordered C2-L1 patches and build log, PCQ/Xgc link flags, original Swift lock/build log and Xcode matrices recovered. AppKit xcodebuild final 3/0; SwiftPM xcodebuild rc74 open. GG-C2-68 aborted with no results; rollback never executed. No new physical or installer/update qualification.
