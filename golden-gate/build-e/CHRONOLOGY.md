# Build E — development and evidence chronology

[MacBookPro9,1 · S26 · investigation complete](s26-source/README.md) · [Full history](s26-source/HISTORY.md) · [69 patches](s26-source/PATCHES.md) · [Build and verify](s26-source/BUILD.md) · [Evidence](s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

20–21 December · S25 restored three Apple services. Cryptex S5 took over Wi-Fi, Spotlight and FaceTime compatibility. S26 added L18 and 959 AOT triplets. The next test after the installer will be an update to the next macOS version.

**History through S24**

**20 December 2026 · S24.** The owner accepted S24 on one MacBookPro9,1 with internal SATA. S23 is the previous reference. All 17 post-boot checks passed. Separately, 39 integrity checks passed with 0 differences and 17 unread Preboot entries. **AMFI is disabled on the tested system.**

S20 L14 recorded 57/1/0. The team withdrew 34 r3. S21 L16 with 38 r5 recorded 59/0/1. S22 L17 with 30 r1 recorded 61/1/1. The 20 SATA checks include all 13 S23 checks. S24 r1 stopped before writing. S24 r2 restored Apple-signed symptomsd and removed the libGGGap link.

[MBP9,1 S24 · internal SATA](s23-source/README.md) · [Build, integration, verification and recovery](s23-source/BUILD.md)

**15 December 2026.** S17 38/0/0, S18 44/0/0, S19 52/0/0. Xcode normalization on Data has separate receipts. [S19](s19-source/STATUS.md).

[How to build the sources](../BUILD-GUIDE.md) — this stage is a historical reference; a complete build kit is not demonstrated.


**English** · [Română](CHRONOLOGY.ro.md) · [Build E](README.md) · [Register](../governance/ISSUES.md)

Checkpoint 10 December 2026 (S3 / K1g; Core 2 separate). Times are Romanian local time when specified; approximate dates are not converted into invented timestamps. Failed attempts and historical results are retained; Reviewed receipts and sources are in the R6E dossier; private raw evidence remains excluded.

| Date | Stage | Result and limits |
|---|---|---|
| 2026-11-18–20 | A/B | Initial assembly and desktop; Setup Assistant progressed when NTFS/exFAT automount was excluded; dual GPU and direct switching observed. Tahoe Intel IconServicesAgent donor, SkyLight narrow button/modifier returns and Foundation DateComponents were historical experiments/fixes. They are evidence, not permission to transplant Apple files into E. |
| 2026-11-21–25 | C | 77 compressed hard links recovered; 84/84 System + 3/3 Data staging verified historically. Clang/linker/LTO, x86_64/ARM64/Universal 2, Xcode CLI and 15/173 MacPorts evidence. Weather stable, animation and large map; mini-map and some menu-bar functions remained open. |
| 2026-11-30–12-01 | D / R12–R14 | Kepler attachment/DestinationRead and AIR research; controlled render oracle. D-era experimentation included modifications across layers (including PSP 3802). Useful algorithmic evidence retained, not the historical modified payload. |
| 2026-12-01 | GG-I07 RT2 | 20/20 synthetic runtime reconciliation reported; no physical update or recovery certification. |
| 2026-12-02 | E0 / strategy | Reassemble from original inputs, preserve E0 and C/D independently. GG-ARCH-2.3: HAO and separately controlled OpenCore/EFI; original OCLP/PSP, original macOS as protected inputs. New goal: system-level HAO compatibility and updates. |
| 2026-12-03 | E / login and Metal | R4R1 recovered login image via descriptor conversion. R5 premature global activation regressed boot; R5R1 corrected demand activation. Archive R6 was attempted then deliberately retired through R7/R7R1. Later native-cache/identity experiments had unresolved provenance/boot limitations; not automatically reactivated. |
| 2026-12-04, morning/afternoon | E / witnesses | Desktop B3A1398D…; graphic diagnostics separated generic icons, SwiftUI invisible glyphs, repeated service crashes and CPU pressure. Kepler controlled A/B recovered 4/4 attachments and glyphs; early activation mattered, late activation failed. Intel control measured separately. No proof all ControlCenter requests share the same cause. |
| 2026-12-04, 18:57 EET | TAKEOVER-FINAL | Claude reported read-only takeover inventory of 778 patch-related entries, confirmed R2 definitions after reboot, reconciled overwritten delivery script and identified missing evidence. No general inventory of every large file required. |
| 2026-12-04, 19:40 EET | GG-ICON-XPC-R3 | 30,718 listener rejections in 93 seconds reported for the user agent; native client also affected. __ISProcessIsRoot narrow return candidate; no physical causal proof. Earlier incomplete R1 capture invalidated as root-cause evidence. |
| 2026-12-04, before 22:20 EET | APFS / GG-ICON-XPC-R4 | Container expansion 51.3 → 255.85 GB after GPT geometry correction, preserving partition identity; integrity PASS, later boot confirmed. Definitions v2 applied; zero rejections did not prove Boolean repair while IconServicesAgent crashed in Metal. |
| 2026-12-04, 22:39 EET | GG-METAL-ARCHIVE-R1 | Both GPUs reproduced Target device architecture is nil in sliceIDForDevice with Apple-GPU-only archives. Identified actual cached adapter; not a missing disk-file problem. |
| 2026-12-04, 23:16 EET | GG-METAL-ARCHIVE-R2.1 | Compiled scoped initializer/factory guard; isolated Intel and NVIDIA tests pass. Old loadFromURL route excluded because of double-release SIGSEGV. Prefer demand identity route for physical trial, no cache rebuild. |
| 2026-12-05, 00:33–00:47 EET | g2 / GG-METAL-ARCHIVE-R3 | 84/84 isolated tests reported before application. Intermediate snapshot/Preboot finalization failed initially; completed at 00:47 without deleting historical snapshots. Boot checkpoint 8020E1F3…; no changes to protected original inputs or Cryptex reported. |
| 2026-12-05, 01:10–01:40 EET | g2 physical | User agent stable after previous repeated crashes; no sliceIDForDevice crash in reported boot, Dock functional but icons still blank. 454 RenderBox precondition and 447 compiler messages over the reported 60-min scope; residual pipeline reason private, not attributed to the guard as a whole. |
| 2026-12-05, 01:49 EET onward | GG-METAL-KEPLER-R1 / K1 | Build PASS, preflight/application PASS reported; snapshot 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A, g2 rollback preserved. Three HAO files changed, original components left untouched per receipt. |
| 2026-12-05, 02:11 EET | K1 physical oracle | Repeatable NVIDIA 4/4, 341/417 pixels; g2/kill-switch control 0/4. Intel 0/4 pre-existing on this oracle; Binary Archive behavior unchanged. No general Intel failure/pass conclusion from this test. |
| 2026-12-05, by 02:40 EET | Desktop milestone / next action | Owner-confirmed Finder, Dock, Applications, Settings, menu-bar and desktop widget imagery; Bluetooth/Wi-Fi visible, hot corners work. Control Center still fails, Wi-Fi icon incorrect, SecurityAgent separate. Next task GG-CONTROLCENTER-R1; public issue register and update-oriented strategy checkpoint. |
| 2026-12-05, after K1 restart | GG-ICON-PERSISTENCE-R1 / K1, K1b | K1 arming refused with Intel class already loaded (result=6); K1b removed the refusal but restored the Intel methods changed by the D lowerer, leaving Intel oracle 0/4. Blank images entered the caches. |
| 2026-12-05, 04:16–04:22 EET | K1c | Corrected driver initialization order and retained Intel lowering hooks; only libGGKeplerFramebuffer.dylib changed in the reported application. Intel 4/4 in both orders, NVIDIA 4/4, glyphs 341/417; g2 unchanged. Snapshot 71BD809E… |
| 2026-12-05, 04:50–05:25 EET | Icon persistence / owner acceptance | One cleanup of prior invalid icon/Dock cache artifacts; normal restart and cold boot PASS without further resets. Owner closes GG-ICON-PERSISTENCE-R1 at 05:25. Fresh-icon and service-relaunch tests not executed. Control Center Swift key-path crash is next. |
| 2026-12-05–06 | Toolchain and upstream | Matrix 15/15, release 3/3 and adapted GUI environment reported; 173 ports migrated. f3abab48 reconciled, BE08ECE5 boot; menu bar substantially faster. |
| 2026-12-06, 18:08–21:44 | GG-SNAPSHOT-R1 | 90FEAB55 boot; prior Control Center control crash absent in observed test; WeatherMenu functional by owner confirmation. Weather partial. Old crash count invalidated. |
| 2026-12-06 evening–2026-12-07 00:14 | R3 qualification | MODA-R2, K1e, X97, G4/G5 reported at private stages; Safari, FaceTime, Share and Dock separately tracked. R3 not built; mandatory security qualification. [Checkpoint](CHECKPOINT-20261207.md) |
| 2026-12-07 11:38–15:25 EET | R3 qualification | Owner approves upstream with proven repairs; private build 25/0, MODA 20/0, AGGSPI 12/0, NSURL 14/0, Python 15/0, Dock 14/0; preflight PASS. |
| 2026-12-07 15:40–16:35 EET | R3 physical | 3E52E2F0 boot/login, 51 PASS / 2 script FAIL / 4 INFO; 958 AOT v10; 16 local active interventions, 3 candidates. [R3 checkpoint](CHECKPOINT-20261207-R3.md). |
| 2026-12-07, export 18:45 EET | R3 source publication | Original archive 300/300 checks; exact five-patch series reproduces base/core/full source trees offline. Reviewed modules, definitions, tests and sanitized receipts published with explicit lowerer/rebuild gaps; R4 candidates remain separate. [Sources](r3-source/README.md). |
| 2026-12-07–08 | R3 / storage | Second boot 28 PASS/0 FAIL. Native-driver FAT/exFAT mounting and owner-approved macFUSE/ntfs-3g NTFS integration. BOOTCAMP read-write confirmed; USB/eject and native FSKit remain separate. |
| 2026-12-08 | R4 / physical hardware | Two boots, NVIDIA no flicker for 80 s, 0/59 temporal frames, orientation 10/10, Xcode Command+B 140.1 s. Runtime and AOT retained. 60/3/7/5 and 36/0/1/4 in PASS/FAIL/INFO/NOT_VERIFIED order. [Evidence](CHECKPOINT-20261208-R4.md). |
| 2026-12-08 | R5 / research | DSGUARD and G5 privately qualified, not installed; AirDrop/GENRES-BARE open. Cryptex verification and coherent recovery are gates for the next transaction. [R4 sources](r4-source/README.md). |
| 2026-12-08 | R5 phase 2 → R5B | Disk Metal provider regressed icons/widgets; rollback and cached G5 route. Safari Settings, Weather layers, icons and Spotlight physically accepted. |
| 2026-12-08–09 | R6C → R6D → R6E | R6C WithObserver wallpaper/camera regression; R6D retained four GOT slots. R6E removes those slots; wallpaper/camera detection recovered. Snapshot 46C43500, Cryptex a7708f62. LS-SLICE r2/r2b and NTFS guard r3 recorded. |
| 2026-12-09 | USDZ / camera / AirDrop research | S2 privately qualified, unbuilt; seven USDZ probes, latest fails; ERRBOX separate candidate. No research-series deployment. [Evidence](CHECKPOINT-20261209-R6E.md). |
| 2026-12-09 | Core 2 — separate profile | Owner-confirmed physical boot on ASUS P5Q/Q9300/GTX 780 Ti; 58/58 runtime checks under Tahoe, not Golden acceptance. [Separate chronology](../core2/CHRONOLOGY.md). |
| 2026-12-10 | S3 | 23/0/2 reported acceptance; CMIO/indicator and scoped compiler recovery. [Checkpoint](CHECKPOINT-20261210-S3-K1g.md). |
| 2026-12-10 16:52–17:55 | K1g / A1 | One HAO file installed; dynamic background absent at 17:15, NOT ACCEPTED. r2 .diag false crash classification; compiler candidate not built. Seven missing manifests recovered and verified. [Checkpoint](CHECKPOINT-20261210-S3-K1g.md). |

[K1c technical dossier](ICON-PERSISTENCE-K1c.md).

**Historical public references:** [A/B](../ISTORIC-A-B.en.md) · [B ledger](../REGISTRU-TEHNIC-B.en.md) · [C chronology](../build-c/CHRONOLOGY.md) · [C Weather](../build-c/WEATHER-MENUBAR-20261125.md) · [GG-I07](../milestones/gg-i07/rt2-reconcile-v1/MILESTONE.md).
