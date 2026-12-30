# Universal Intel installer — project direction

## 29–30 December 2026 · One USB drive for installation and upgrades

Golden Gate has begun developing a single installer and upgrader for compatible Intel Macs and Hackintosh systems. One USB drive will serve both purposes. The tool will detect the actual hardware and dynamically select the repairs each computer needs. One engine will handle installation, Golden Gate updates, macOS upgrades, repair and recovery.

The [hardware catalog](../hardware-profiles/index/README.md) will grow as we document more computers, repairs, compatibility information and test results. We include working configurations reported by the community and record what each report establishes. Compatibility with those configurations is not guaranteed.

**Demonstrated in a VM.** In the [scenarios tested](../../README.md#installer), we reinstalled the same version and recovered after an interruption.

**Next test.** We’re close to our first upgrade test from 27.3 to 27.3.1 while preserving user data. We expect to run it in late December 2026 or the first few days of January 2027. We’ll release a public alpha when it’s ready.

This estimate covers the test, including recovery checks. Development remains private. No alpha release date has been announced. Neither a physical upgrade nor 27.3.1 on real hardware has been qualified.

> **Do not use UPGRADE in 917 or 918. It can erase user data.**

### Four physical systems guiding development

- [MacBookPro9,1 · S26](../build-e/s26-source/README.md) — The owner accepted 27.2.1 (26B131) on internal SATA after migration from USB. A clean installation, an update and physical rollback still require separate tests.
- [ASUS P5Q · Core 2](../core2/r11-source/STATUS.md) — On 27.2.1 (26B131), the last confirmed boot used R8 and the previous USB map. R9 was reinstalled. Boot verification is still pending.
- **26–28 December 2026 · [First physical USB install on the ASUS P8Z77-V](../ivy-bridge-rx580/README.md)**

  Golden Gate 27.3 (26C62) reached the desktop on an external SSD with OpenCore and manual intervention. Six repairs were then applied on this PC. The installer used is private. Unattended installation, recovery and upgrades remain unqualified.

  [Six repairs](../ivy-bridge-rx580/REPAIRS.md) · [Build and checks](../ivy-bridge-rx580/BUILD.md) · [Evidence](../ivy-bridge-rx580/EVIDENCE.json)

- **29–30 December 2026 · [Mac Pro 5,1 with FirePro W5100](../mac-pro-5-1-w5100/README.md)**

  The second physical USB installation and the first on a genuine Mac. Installing 27.3 (26C62) on the 121 GB internal Apple SSD required manual steps in Recovery using Terminal and the owner’s EFI. The owner accepted this configuration for everyday use. All nine installed repairs are confirmed within the reported tests. For MP-9, XCTest and Swift Testing passed together after restart. The owner closed development for this Mac on 27.3 (26C62). Find My remains a known limitation (GG-ISS-392).

  [Recorded procedure](../mac-pro-5-1-w5100/INSTALL.md) · [Repairs](../mac-pro-5-1-w5100/REPAIRS.md) · [Build](../mac-pro-5-1-w5100/BUILD.md) · [Evidence](../mac-pro-5-1-w5100/EVIDENCE.json)

## Installer milestones and technical scope

[Installer E3 · macOS 27.3 in a VM](e3-source/STATUS.md) · [Build E3 source](e3-source/BUILD.md)

[Installer E2 · Virtual USB to desktop](e2-source/STATUS.md) · [Build, test and recover](e2-source/BUILD.md) · [Timeline](CHRONOLOGY.md) · [Evidence](e2-source/EVIDENCE.json)

**E7 run-13 · alpha.914** — VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

Earlier checkpoint · **R4.1-D/R3.** Scoped VM PASS for build-image. Autonomous USB and physical qualification were not executed. [Status and evidence](r4.1-d-vm/STATUS.md).

> **Binding canonical rule — 2026-12-14:** [GG-ARCH-COMUN-3.0-R2](../governance/ARCHITECTURE.md#gg-arch-comun-3-0-r2) and [GG-GOV-INSTALLER-USB-R1](../governance/PUBLICATION-POLICY.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy is active under the Chief Architect, without Work/Codex. Direct installation with usable video, including unaccelerated video, precedes MetalPluginName research. R2 supersedes R1; GG-ARCH-2.3, E0 and GG-PUB-1.0 remain binding.

[Installer R4.1 source checkpoint](r4.1-source/STATUS.md) · [Source reconstruction](r4.1-source/BUILD.md) — **SOURCE PASS DELIMITED · VM NOT EXECUTED · PHYSICAL NOT EXECUTED**.

[Step-by-step build](../BUILD-GUIDE.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [Home](../../README.md) · [Architecture](../governance/ARCHITECTURE.md) · [Roadmap](../governance/ROADMAP.md)

The objective is a **single hardware-driven installer, update and repair lifecycle** for genuine Intel Macs and Intel Hackintosh systems, using HAO for software compatibility and original OpenCore/OCLP components where appropriate. This is a research and development project, not a released installer. The first physical reference is [MacBookPro9,1](../hardware-profiles/apple/MacBookPro9,1.md).

| Stage | Objective | Current state |
|---|---|---|
| Hardware discovery | Detect actual CPU instructions, GPU topology, storage, network and driver requirements; choose compatible authorized inputs | Profile catalog and evidence; general qualification open |
| Shared recipes | Deterministic dependency order and one reusable HAO engine, with separate owner-approved EFI profiles | R4 repairs physically scoped; integration inventory not deployable |
| Bootable USB | Independent Intel recovery, offline direct assembly to disk or APFS volume group | E2 and E3 record VM tests. Two assisted physical USB installations reached the desktop on [ASUS P8Z77-V](../ivy-bridge-rx580/README.md) and [MacPro5,1](../mac-pro-5-1-w5100/INSTALL.md). Shared containers and unattended installation remain unqualified. |
| Coexist with Tahoe | Create separate Golden Gate System/Data group inside an authorized existing container; preserve the Tahoe group and shared auxiliaries | Not physically qualified |
| Verify and recover | Validate before first normal boot; retain recoverable System/Data/Preboot and independently usable recovery | R4 references and VM recovery after interruption cover specific scenarios. Full recovery remains unqualified. |
| Update HAO | Discover actual versions, reconcile recipes and derived dependencies; regenerate only affected artifacts | Scoped R3 runtime update; complete recovery still open |
| Manual macOS upgrade | Preserve data, apply HAO before first normal boot of the candidate system and qualify two real builds and rollback | The next test covers 27.3 → 27.3.1, data preservation and recovery. Rollback remains unqualified. |
| Native macOS OTA | Qualify the Software Update transition and recovery separately | Unvalidated |

Generation provenance remains open for `stub-identities`, `trusted-cdhashes` and `install.json` across Install, Update and Repair. Record the producer, versions, exact inputs, regeneration and output checks. Installed-file hashes establish the readback evidence. [Source closure register](../source-closure/SOURCE-CLOSURE.json).

The existing assembler is the starting point. Add an APFS-volume-group destination alongside image and whole-disk targets; do not erase or repartition a shared container. Resolve System/Data by APFS group identity, scope Preboot changes to the target, preserve genuine Apple/OCLP/PSP payloads and never deploy EFI automatically. Validate plan ordering for each supported hardware/build combination, including a negative test before any write.

FAT/exFAT and macFUSE/NTFS integrations must be expressed as versioned recipes with provenance, dependency and safety checks, not hardcoded machine state. NTFS write access must respect hibernation and filesystem consistency. See [R4 source and evidence](../build-e/r4-source/README.md), [hardware catalog](../hardware-profiles/README.md), [recipe registry](../patch-registry/PATCHES.md).

The acceptance gates are the [canonical roadmap](../governance/ROADMAP.md). No desktop milestone substitutes for a clean install, independent recovery or actual native macOS update.

## Physical milestone: partition-scoped destination

This earlier Core 2 result uses a different route and grants no partition support to E2.

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed exclusively on the former Backup partition in its own APFS container, beside existing macOS Tahoe on the same physical drive. The R3 installation checks report that the other partitions were retained; the owner confirms the shared OpenCore boot environment. This is not a full-disk restore. A separate volume group inside an existing shared APFS container is still a distinct, unqualified installer target.

[Core 2 installation evidence](../core2/INSTALLATION-LAYOUT.md). The common engine must distinguish an entire disk, an explicitly authorized partition with its own container, and a volume group in an existing container. Never use a whole-disk DiskTarget for partition-only authorization. Independently qualify APFSVolumeTarget and recovery.

## Modular source packages

The [hardware source package catalog](../hardware-profiles/packages/README.md) provides separate MBP9,1 and Core 2 profiles with CPU/GPU, platform, connectivity, audio, USB, storage and toolchain modules. Use the [structured index](../hardware-profiles/packages/PACKAGES.json) as input to common-engine qualification. Reconcile source closure, actual ABI, dependencies and conflicts before assembly; do not combine incompatible runtime/provider variants. These source packages are not qualified binary installers.

[Technical reproduction routes and platform gaps](../source-closure/FUNCTIONAL-REPRODUCTION.md).

## Active development contract

Reuse Assembler/HAO for DiskTarget, ImageTarget, authorized partition destination and APFSVolumeTarget. Associate System/Data with the authorized group, not first Data/System. Fail-closed preflight and mandatory finalization errors, no unauthorized EFI/NVRAM writes; semantic KC/Setup Assistant qualification and recovery. Golden-over-Golden preserving Data is the first Update function; Upgrade and OTA are distinct. Qualify virtually on disposable images before hardware. Return deltas, sources, tests, blockers and next executable action to the Chief Architect; no direct Claude mandates or Work/Codex. Platform modules are supplied through the Chief Architect; technical publication Current Golden, retention Curent Codex. Do not claim a qualified universal installer without evidence.

## Approved product contract — R4

Apply [GG-INSTALLER-PRODUCT-ENGINE-R4](../governance/ARCHITECTURE.md#gg-installer-product-r4) as binding. USB Creator reuses stock OCLP for eligible Macs, and the same original selection engine for Hackintosh with existing/imported EFI and portable hardware profile if needed. Golden Gate adds HAO, extensible catalog, common engine and GUI. USB and target EFI are distinct; staging and owner-controlled application. Go Assembler remains a candidate, not a qualified installer. Qualify the first autonomous install on an empty virtual disk without mandatory acceleration; APFS coexistence and Update follow. Do not pin historical versions or one machine's details in the permanent contract.
