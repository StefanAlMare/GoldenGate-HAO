# Installer E3 — macOS 27.3 reaches the desktop in a VM

[Română](STATUS.ro.md) · [Build](BUILD.md) · [Registry delta](REGISTRY-DELTA.json) · [Evidence](EVIDENCE.json)

**23 December 2026 · MBP91 · VM only.** macOS 27.3 (26C62), installed by the Golden Gate button in Recovery, reached the desktop at 02:03 local time. Setup Assistant stalled on its last screen and the VM had to be restarted by hand. **Do not use this checkpoint on a disk.**

The VM results are reported observations. MBP91 labels the workstream. [S26 acceptance on SATA](../../build-e/s26-source/README.md) applies only to that Mac on 26B131. The clean code at `65333688` has no end-to-end confirmation. [E2](../e2-source/STATUS.md) · [Timeline](../CHRONOLOGY.md) · [Technical notes](docs/README.md)

## Evidence by stage

| Claim | State |
|---|---|
| 26C62 image build | PASS on run 6. Runs 1 to 5 failed. |
| alpha.915 release test | PASS. Unsigned, VM only. |
| Install from Recovery, run-15 | Completed after `libffi` was supplied by hand. |
| First start to desktop | Reached on a virtual disk that carried trial repairs, after a manual restart. |
| Clean source branch | Repairs re-implemented and package tests run. Three earlier failures remain. |
| Release cut from the clean branch | **Not made.** No end-to-end confirmation exists. |
| Graphics acceleration | Not testable in this VM. |
| Physical USB, physical Mac, partition, APFS volume, upgrade, OTA | Not executed. |

## What changed since E2

| Area | Change | Register |
|---|---|---|
| Safety | The source requires plan acceptance before writing. Live disk ownership is checked before cleanup. The public ownership test that failed at E2 now passes in simulation. Device use stays on hold. | SRC-096, 098, 099 |
| Detection | PCI devices behind bridges are now visible, including the GT 650M. | SRC-095 |
| Inputs | macOS 27.3, hao-runtime `d25585f7`, OCLP `feef30bf`, PatcherSupportPkg 2.0.11. | SRC-107, 108, 112 |
| Runtime | 37 MBP91 patches ported to the newer runtime. AOT format v12. | SRC-108 |
| Kernel | Repairs re-measured on the 26C62 kernel. The producer reports repeating the Boot KC build. Independent reproduction remains open. | SRC-119, 121 |
| First boot | A shared memory length error caused a panic. Result and aggregate ABI tables fixed MenuBarAgent crashes. | ISS-154, 155 |
| Setup | The language chooser ends in a Metal screen that stays black without a GPU. OpenCore now supplies `prev-lang:kbd=en-US:0`. | SRC-129 |
| OCLP files | The overlay is generated from the OCLP engine's own selection. For MBP91 it equals the reviewed row byte for byte. | SRC-134, 135 |

## Open before the next cut

- Remove fixed per-model profiles and targets. Of 43 links tied to one macOS build, 41 still need generators.
- Generate the MBP91 narrow-result repairs on the target. They do not apply on 27.3 today (ISS-159).
- Integrate the Golden Gate shared cache step after first boot (ISS-158).
- Move from OCLP `feef30bf` to `bc165017` with PatcherSupportPkg 2.0.12, as the owner decided.
- Confirm the new Setup Assistant safety net and the start-up disk step in a VM. Both exist in source only (SRC-137, 138).
- Cut once from the clean branch and confirm in a VM.

## Upstream change to review

OCLP main moved to [`bc165017`](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/bc1650174849c0ff09a462b8bf1e997524d27d13) on 22 December and requests PatcherSupportPkg 2.0.12. Commit [`567d4361`](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/567d4361dcb220806b72b0bbddc291dd3214785f) replaces the modern Broadcom wireless system patches with a coexistence daemon and a new `LegacyWiFiCompat` kext. The BCM43602 card fitted in the reference MacBookPro9,1 belongs to that group, so the recorded selection of 8 sets and 31 operations applies to `feef30bf` only. Root patches and EFI must come from the same OCLP commit. This was read from the source and not executed.
