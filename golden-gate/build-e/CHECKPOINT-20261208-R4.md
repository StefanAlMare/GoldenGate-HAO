# Build E / R4 — physical checkpoint, 8 December 2026

[Step-by-step build](r4-source/BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](CHECKPOINT-20261208-R4.ro.md) · [Build E](README.md) · [R4 source and evidence](r4-source/README.md) · [Issue register](../governance/ISSUES.md)

**MacBookPro9,1, 15-inch Mid 2012 · Intel i7-3615QM · HD 4000 and GT 650M / GMUX · macOS 27.2.1 (26B131).** Reported boot snapshot prefix `0EAC206B`; retained recovery references `3E52E2F0`, `90FEAB55`, `BE08ECE5`. HAO upstream `e0422273` with the original R3 patch series and reconciled modules. No claim of a stock Apple seal.

## Physical and transactional evidence

| Scope | Recorded result and limitation | Evidence |
|---|---|---|
| Second R3 boot | 28 PASS / 0 FAIL / 2 INFO, on-demand WeatherMenu verified; 958 AOT v10 retained | [Receipt](r4-source/evidence/Dupa-R3-scurt-20261207-190601.txt) |
| R4 preflight and application | PASS, authorized owner application 00:48–00:51; two HAO System libraries and Data definitions/receipt changed, no EFI write | [Preflight](r4-source/evidence/Snap-R4--preflight-20261208-004356.txt) · [Apply](r4-source/evidence/Snap-R4--apply-20261208-004832.txt) |
| R4 first boot | 60 PASS / 3 FAIL / 7 INFO / 5 NOT_VERIFIED in the full receipt. The correction explains instrumentation and FAT detection; Weather layer change is a genuine existing functional failure. | [Full receipt](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [Correction](r4-source/evidence/Dupa-R4-complet-20261208-010057-CORECTIE.txt) |
| R4 second boot | 36 PASS / 0 FAIL / 1 INFO / 4 NOT_VERIFIED, narrower persistence check; correct snapshot, no WindowServer/loginwindow crash in measured window | [Second boot](r4-source/evidence/Dupa-R4-scurt-20261208-021247.txt) |
| NVIDIA transparency | Owner observed 80 seconds without flicker on Weather map and stable direct external display. 0/59 temporal frame differences; 3,000 and 10,000 coherence operations correct with candidate installed; disabling module reproduces defect. 2,000 lifetime cycles, 1,773 reused addresses and no inherited markers. Intel 0 conversions. Static Intel/NVIDIA comparison is not pixel-identical (211,098/1,872,000 different, max difference 3). | [Installed-binary tests](r4-source/evidence/Raport-R4-NV-Dupa-20261208-013149.txt) · [BUFCOH source](r4-source/source/graphics/K1f-bc/BufCoherence.m) |
| Texture guard | First Weather texture incompatibility addressed. Same private texture passes 14/14; an independent internal GeForce pipeline failure occurs without the ABI adapter active. Weather layer switch still crashes for depth/stencil mismatch. | [Texture guard](r4-source/source/graphics/K1f-tg/TexGuard.m) · [P13b](r4-source/evidence/Raport-R4-K1f-tg-P13b-20261207-183739.txt) · [Installed tests](r4-source/evidence/Raport-R4-NV-Dupa-20261208-013149.txt) |
| Orientation | FN and Control Center 10/10 owner visual; menu-bar icons corrected; 0/900 dirty ABI reads; Dock 16/16, no errors | [Second boot](r4-source/evidence/Dupa-R4-scurt-20261208-021247.txt) · [Definitions v4](r4-source/source/definitions/26B131-4.haodefs) |
| Xcode Command-B | Native x86_64 service selected by Data adaptation; Build Succeeded in 140.1 s, three non-blocking warnings. SwiftPM, full GUI environment and translated service remain separate. | [Launcher receipt](r4-source/evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt) · [Full acceptance](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [Integration reference](r4-source/historical/scripts/GG-XCODE-SWBENV-Offline-R1.command.txt) |
| Storage | FAT32/exFAT write/read image tests; internal EFI mounted and exFAT Backup volume mounted in prior physical tests (9 PASS / 1 RAM-disk FAIL). BOOTCAMP NTFS read-write after hibernation disabled, preserved in R4. FAT USB and EFI mount in R4 user session not verified; NTFS USB hot-plug/eject open. | [FAT/exFAT receipt](r4-source/evidence/F-R1--verifica-20261207-204338.txt) · [macFUSE probe](r4-source/evidence/NTFS-MF-P1-20261207-205921.txt) · [R4 acceptance](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) |
| Calls and camera | Ordinary iPhone phone calls work according to the owner; no raw call trace in this export. FaceTime video remains limited by current HEVC path, not a universal codec claim. Camera preview without display reset; independent CMIO crash and green indicator until reboot accepted as limitations. | [Camera test in R4 receipt](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [HEVC diagnostic excerpt](r4-source/evidence/research/R20-20261207-205615-excerpt.txt) |
| AirDrop / sharingd | Transfer still fails; generic native-result Optional ABI diagnosis in progress, no installed repair. | [Diagnostic excerpt](r4-source/evidence/research/AIRDROP-R2-20261207-212932-excerpt.txt) |

## Protected components and active delta

| Artifact | Reported SHA-256 prefix | State |
|---|---|---|
| `libGGKeplerFramebuffer.dylib` | `57b07924` | K1e + TEXGUARD + BUFCOH |
| `libGGMetalABIIngress.dylib` | `c79544cf` | WSG r2 + common BUFCOH |
| `26B131-4.haodefs` | `577094c7` | Narrow-return orientation; v3 retained |
| `libhao.dylib` / identity | `d8a7b8c5` / `0c8c395f` | Reused R3 |
| AOT v10 | 958 files | Reused without regeneration |

The original pre/post transaction reports cover the enumerated 157 OCLP/PSP files and EFI fingerprint. Cryptex inventory compares SHA-256 for 16 files, metadata only for the two large OS disk images; do not claim cryptographic byte identity of those two images. No authorized change to original Apple/OCLP/PSP files, EFI or Cryptex in R4. User-approved storage/EFI work preceded this transaction and is separate. Rollback retained, not exercised end-to-end. The [source inventory](r4-source/SOURCE-INVENTORY.json) records original and public-copy SHA-256.

## Scope and next work

Installer audit accepts R4 in demonstrated scopes; it is not universal support, a completed installer, an OTA release or a certification of every service. Local executor tally: 45 issues, 19 active Golden Gate interventions; not equivalent to canonical register or public recipe families. Reference source export remains non-deployable. The exact lowerer, installed NTFS daemon preimage, generator and complete Swift Build dependencies remain gaps.

Weather depth/stencil repair and Safari archive-provider update are separate **uninstalled candidates**, with independent test and Cryptex recovery requirements; AirDrop remains open. Installer reserves 2,3,6,7,8 remain; APFS discovery is addressed on the single group tested, not a qualified shared-container implementation. Hub HDMI, separate native NVIDIA ABI admission, Wi-Fi join/wake, CMIO and general third-party kext loading retain independent scopes. No cleanup of historical recovery data without approval.

[Architecture](../governance/ARCHITECTURE.md) · [Roadmap](../governance/ROADMAP.md) · [Hardware profile](../hardware-profiles/apple/MacBookPro9,1.md).
