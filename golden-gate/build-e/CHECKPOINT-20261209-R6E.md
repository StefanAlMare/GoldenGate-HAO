# Build E / R6E — physical development checkpoint

[Step-by-step build](r6e-source/BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](CHECKPOINT-20261209-R6E.ro.md) · [Build E](README.md) · [Sources](r6e-source/README.md) · [Evidence map](r6e-source/EVIDENCE.md) · [Remaining work](r6e-source/RESEARCH.md)

**9 December 2026, 16:52 EET · MacBookPro9,1 · macOS 27.2.1 / 26B131.** Executor handover and reported owner physical observations, reviewed by Installer. The stable desktop reference is snapshot `46C43500` with Cryptex R6E, not an unrestricted compatibility or release certificate.

## Changes since R4

| Stage | Reported physical or transaction result |
|---|---|
| R5 phase 2 | Duplicate on-disk Metal provider shadowed the cached provider; icons, widgets and Safari regressed. Rolled back to phase 1; `224990E0` reported equivalent to `AC9DC9AB`. |
| R5B | G5 integrated in shared cache, no disk root; `473967BD`; framebuffer adds DSGUARD r3 and CPUGUARD r1. Owner confirms Safari Settings, icons/widgets, Weather layer changes and Spotlight. |
| R6C | Snapshot `46C43500`; GENRES-BARE installed; new provider with native export work. Background/camera regression associated with `_MTLCopyAllDevicesWithObserver` and `_tlv_bootstrap_error`. |
| R6D | Removed one redirection but four GOT interposition slots remained; regression persisted. |
| R6E | Removed remaining interposition, retained 24 reference slots; same System snapshot. Wallpaper and camera detection recovered; Safari and desktop confirmed. CMIO, AirDrop and background-service failures remain. |
| Data / launcher | NTFS guard r3 installed, BOOTCAMP mount confirmed; Xcode LS-SLICE r2/r2b recovers pop-out/document icons. |

[Original full handover](r6e-source/export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) · [R5B acceptance](r6e-source/export/reports/r5b/Acceptare-20261208-192418.txt) · [R6E construction](r6e-source/export/reports/r6/Construire-R6E-20261209-003007.txt) · [R6E installation](r6e-source/export/reports/r6/Instalare-R6E-20261209-010219.txt) · [R6E acceptance](r6e-source/export/reports/r6/Acceptare-20261209-021413.txt).

## Reported installed identity

| Component | State |
|---|---|
| System snapshot | `46C43500-3C25-4BA6-BC7B-3854F0517665` |
| Cryptex | `a7708f623227570d8aafabbb899f4b8500aa02faae1f0e46bc720a2919e28836`; cache `65AAF8BC-C21A-3473-8D00-C7D140F89B39` |
| Cached provider | `ea40049d` / `41549E3B`; no WithObserver redirect/interposition |
| HAO runtime | `17cf46cb` — upstream `e0422273`, R3 + 06 |
| Identity | `208e1ed1` (r5e) |
| Framebuffer / ingress | `a2a23150` / `c79544cf`; lowerer `50d01dad` |
| ObjC gap | `d8c87c04` |
| Data | `577094c7` definitions; LS-SLICE r2/r2b; NTFS guard r3 `b32050d4`; toolchain projection r2 |

See the [reconciled structured state](r6e-source/INSTALLED-STATE.json). The R4 count of 958 AOT files is historical; the current cache inventory after the runtime change is not established by this export.

## Acceptance and limits

R5B raw physical checks: 36 PASS / 4 FAIL / 5 NOT_VERIFIED. The executor attributes four failed graphics probe checks to the mismatch between a disk probe and cache routing. The full command later ended FAIL because network access was interrupted; the owner's specific physical confirmations are retained separately. R6E raw acceptance: 46 PASS / 6 FAIL / 6 NOT_VERIFIED. There are genuine CMIO, sharingd and WallpaperAgent crashes; some other failures concern probe assumptions or combined checks. No reclassification of the raw counts. The later Xcode root verification is 5/0. Seven reported local issues were closed or accepted in this interval, including MenuBarAgent without patch. Local inventory: 55 issues, 24 counted interventions; not a compatibility percentage.

Spotlight returns results (819 applications in the R6E receipt), with hybridsearchd disabled as an owner-approved reversible limitation. OBJC-GAP includes an explicitly approved load-command change in the x86_64 slices of two Spotlight daemons. Xcode LS-SLICE changes are likewise recorded owner-approved adaptations; neither authorizes arbitrary Apple-file modification. OCLP/PSP remain reported original; EFI is owner-controlled. The system is a hybrid HAO installation, not an Apple-sealed stock installation.

## Remaining work and recovery

USDZ and Quick Look 3D, CMIO lifecycle, AirDrop, Finder Network sidebar, background Swift crashes, Metal compilation, Xcode build path and Python stub-binder diagnostic remain open. Camera S2 is qualified privately, not built or installed. [Research and next steps](r6e-source/RESEARCH.md). The HEVC video limitation remains distinct from ordinary iPhone calls. Further hardware, NTFS and complete recovery acceptance is still required.

The reported return route is R6E Cryptex → compatible R5B Cryptex `1c47f2ca`, then System `473967BD` if required. Verify actual System/Data/Preboot state and matched provider/identity before any recovery. Prior R4/R3 references remain recorded; failed phase-2 snapshot `9C25E00B` was removed by the executor. Complete coherent rollback has not been independently exercised. Do not execute historical scripts on arbitrary disks. [Source completeness](../source-closure/README.md) is not yet closed.
