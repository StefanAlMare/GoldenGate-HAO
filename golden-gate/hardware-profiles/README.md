# Golden Gate hardware catalog

[Intel inventory · 23 December 2026](index/README.md) · [Shared Installer and Repair index](index/index.json) · [External evidence](index/external.json)

121 Intel models, 16 variants and 3 separate VMs. Automatic selection remains off. The three matching digests concern only MacBookPro9,2 on 26B131.

[MacBookPro9,1 · S26 · investigation complete](../build-e/s26-source/README.md) · [Full history](../build-e/s26-source/HISTORY.md) · [69 patches](../build-e/s26-source/PATCHES.md) · [Build and verify](../build-e/s26-source/BUILD.md) · [Evidence](../build-e/s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

**History through S24**

**20 December 2026 · S24.** The owner accepted S24 on one MacBookPro9,1 with internal SATA. S23 is the previous reference. All 17 post-boot checks passed. Separately, 39 integrity checks passed with 0 differences and 17 unread Preboot entries. **AMFI is disabled on the tested system.**

[MBP9,1 S24 · internal SATA](../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../build-e/s23-source/BUILD.md)

**2026-12-09 — evidence inventory, NOT installable packages.**

[Română](README.ro.md) · [Structured data](CATALOG.json) · [Patch registry](../patch-registry/PATCHES.md) · [Architecture](../governance/ARCHITECTURE.md)

This catalog collects physical configurations with documented evidence, including external results and limitations. A catalog entry is not a Golden Gate support claim. Select genuine Apple profiles by physical model and components; select Hackintosh profiles by real hardware, not SMBIOS. Reuse common recipes across models.

## Genuine Apple Macs

### [MacBookPro9,1](apple/MacBookPro9,1.md)

**StefanAlMare / Golden Gate** · `OWN_PROFILE_DRAFT` · 26B131 / macOS 27.2.1

Ivy Bridge i7-3615QM; Intel HD 4000 + GeForce GT 650M / GMUX.

S3 23 PASS/0 FAIL/2 NOT_VERIFIED reported physical acceptance: CMIO, green camera indicator and Metal compiler recovered in observed window; Finder Network reappeared without patch. K1g installed but not accepted: dynamic Weather background missing at 17:15, reported AIR metadata rejection in legacy GeForce compiler.

[S3/K1g](../build-e/CHECKPOINT-20261210-S3-K1g.md) · [Source intake](../build-e/s3-k1g-source/README.md) · [JSON](apple/MacBookPro9,1.json).

**S10 · 11.12.2026.** Physical receipt 68 PASS / 0 FAIL / 0 NOT_VERIFIED, K1n/L6/r5i. AirDrop TX and RX passed with receiver SHA-256 matching. Duplicate discovery in Everyone mode (GG-ISS-068) remains open. Dynamic Weather passed in the earlier recorded scope. Find My and physical rollback remain open. [S10](../build-e/s10-source/STATUS.md)

### [MacBookPro9,2](apple/MacBookPro9,2.json)

**lythka / HAO** · `UPSTREAM_REFERENCE` · 26B131 / macOS 27.2.1

Ivy Bridge; Intel HD 4000.

Upstream reports laptop boot, accelerated HD4000 including argument-buffer/ASTC work, Wi-Fi remembered joins, Bluetooth pairing, audio and sleep/wake. External displays, headphone jack, Thunderbolt and updates were not tested in the cited progress report. Upstream result is not our own test.

[Test evidence](https://github.com/lythka/hao/blob/dde50c388e6e87c9dc7d1c97c12ddd36e74bc3fc/docs/progress.md) · [License](https://github.com/lythka/hao/blob/dde50c388e6e87c9dc7d1c97c12ddd36e74bc3fc/LICENSE).
MIT for original HAO source, not a grant for Apple donor files. Reuse upstream first; no additional import in this commit.

### [MacPro6,1](apple/MacPro6,1.json)

**cook0001 / OpenCore-Patcher-GoldenGate** · `REFERENCE_ONLY_ARCHITECTURE_CONFLICT` · 26B131 / macOS 27.2.1

Xeon E5-1680 v2; 2 × AMD FirePro D500 / GCN (1002:679e).

Author reports physical USB boot, live desktop at 2560×1440, and 9/9 discrete-GCN bridge pixel tests. Different native x86_64 research path, modified system and OCLP fork; not evidence of HAO compatibility. Preserve only observations and test methodology. No security bypass, Apple patch or fork admission.

[Test evidence](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/blob/6cecdac4630d0c04eeef5634b96aa06f010c6358/docs/GOLDENGATE-RD.md) · [License](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/blob/6cecdac4630d0c04eeef5634b96aa06f010c6358/LICENSE.txt).
Repository LICENSE.txt contains Dortania four-clause BSD terms. Separate rights on new work and proprietary dependencies require review.

### MacPro5,1 · 2 × Xeon E5645 · FirePro W5100

[Mac Pro 5,1 · FirePro W5100](../mac-pro-5-1-w5100/README.md) · [Installation](../mac-pro-5-1-w5100/INSTALL.md) · [Repairs](../mac-pro-5-1-w5100/REPAIRS.md) · [Build and limits](../mac-pro-5-1-w5100/BUILD.md) · [Evidence](../mac-pro-5-1-w5100/EVIDENCE.json)

**[Physical profile](apple/MacPro5,1-2xE5645-W5100.json) · 26C62.** Westmere at 2.40 GHz without AVX, 16 GB. The 4 GB FirePro W5100 has physical ID `1002:6649`. OpenCore presents `1002:665c`. This observed configuration supplements the historical MacPro5,1 entry. Automatic activation stays off.

Second physical USB installation after the ASUS P8Z77-V and the first on a genuine Mac. Assisted installation on the 121 GB internal Apple SSD. The owner accepted the system on 30 December. All nine installed repairs are confirmed within the reported tests. For MP-9, XCTest and Swift Testing passed together after restart. The owner closed development for this Mac on 27.3 (26C62). Find My remains a known limitation (GG-ISS-392). Physical upgrade remains unqualified.

## Hackintosh

### [ASUS P8Z77-V / Core i7-3770K / RX 580 8 GB](../ivy-bridge-rx580/README.md)

**StefanAlMare / Golden Gate** · `PHYSICAL_USE_CONFIRMED_EXPERIMENTAL` · 26C62 → 26C91

Ivy Bridge without AVX2, 16 GB DDR3, Polaris, DisplayPort at 144 Hz, Broadcom BCM4360. The original 27.3 installation on a 256 GB external SSD covered Metal graphics, USB 2, automatic Wi-Fi reconnection and Apple Watch unlock after wake.

The assisted [USB upgrade to 27.3.1](../ivy-bridge-rx580/UPGRADE.md) preserved user data. The owner confirmed the display, Logitech C930e on USB 2, Weather, MacPorts and OpenCore’s graphical menu. At 19:07 on 1 January 2027, after restart, Safari and Firefox played YouTube in 4K simultaneously. The owner also confirmed Messages, Apple Watch unlock and an Xcode project build. Work on this PC is closed for 27.3.1. Cold-start mounting with the new adapter remains untested. Automatic activation stays off.

[Hardware](hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [PC-1–PC-6 on 27.3](../ivy-bridge-rx580/REPAIRS.md#pc-1) · [PC-7–PC-10 on 27.3.1](../ivy-bridge-rx580/REPAIRS.md#pc-7) · [Build guide](../ivy-bridge-rx580/BUILD.md) · [Evidence](../ivy-bridge-rx580/EVIDENCE.json)

### [ASUS P5Q / Q9300 / GTX 780 Ti](hackintosh/ASUS-P5Q-Q9300-GTX780Ti.md)

**StefanAlMare / Golden Gate** · `PHYSICAL_BOOT_CONFIRMED_EXPERIMENTAL` · 26B131

Core 2 Penryn without native AVX/SSE4.2/POPCNT; 8 GB DDR2; Kepler GK110B. Shared Penryn HAO profile, 58/58 runtime checks under Tahoe, owner-confirmed Golden boot. Desktop, acceleration, USB 2 and Ethernet/SSH reported. R4 reports Wi-Fi, NTFS read-write, xcrun/clang and Safari Settings recovered. R122 adds scoped Safari navigation, JIT re-enabled, CoreWiFi/CoreSpotlight and reported C/C++/Objective-C compilation. Full qualification remains open; R6.2 receipts recovered. [R122 dossier](../core2/archive/source-review/R6-R122/README.md).

[Core 2 dossier](../core2/README.md) · [Sources](../core2/SOURCE-STATUS.md) · [JSON](hackintosh/ASUS-P5Q-Q9300-GTX780Ti.json).

### [Dell Vostro 3520](hackintosh/Dell-Vostro-3520.json)

**Henrique / henriquejsza** · `REFERENCE_ONLY_PENDING_RECIPE_REVIEW` · 26B131 / macOS 27.2.1

Intel Core i5-1235U / Alder Lake; Intel Iris Xe 8086:46a8 (80 EU). 

Bare-metal safe-mode desktop and Iris Xe Metal 2 reported with NootedGreen/VostroXe lineage. Recipe marked experimental/validated=false; graphics workaround and modified Apple TGL drivers conflict with E0. No automatic EFI/driver import.

[Test evidence](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md) · [License](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/LICENSE).
MIT root notice inherited from HAO. Exact independent additions and all dependencies need licensing review; Apple files excluded.

### [MSI B460M PRO / RX580](hackintosh/MSI-B460M-RX580.json)

**Moon Tran / moony-agent** · `REFERENCE_ONLY_PENDING_RECIPE_REVIEW` · 26B131 / macOS 27.2.1

Intel Core i5-10400 / Comet Lake; AMD Radeon RX 580 / Polaris + Intel UHD 630 (listed). Intel AX210 / AirportItlwm; Intel AX210 / IntelBluetoothFirmware, IntelBTPatcher, BlueToolFixup; Realtek ALC892; Realtek 8168

CPU 19/19 instruction tests, RX580 native and translated Metal/OpenGL/OpenCL, H.264/HEVC media and analog audio reported; network components documented. Fresh-install peripheral and full desktop validation remains open in the cited README. Do not equate reported MacPro7,1 SMBIOS with a genuine MacPro7,1. No wholesale runtime or EFI import.

[Test evidence](https://github.com/minhnhan-tran/macOS27-HacktinMac/blob/d120d2f616de3ca1b69821f82cb3184e6e36fcf6/README.md) · [License](https://github.com/minhnhan-tran/macOS27-HacktinMac/blob/d120d2f616de3ca1b69821f82cb3184e6e36fcf6/LICENSE).
MIT root notice from lythka; exact Moon Tran changes and separate kext/donor licenses must be checked.

### [ASUS WS X299 Sage/10G / Radeon VII](hackintosh/ASUS-X299-RadeonVII.json)

**KGP / kgp-macPro / Codex** · `REFERENCE_ONLY_PERMISSION_AND_ARCHITECTURE` · 26B131 / macOS 27.2.1

Intel Core i9-7980XE; AMD Radeon VII / Vega 20. BCM943602CDP / SimpleBCM; BCM_20703A1 (native reported); Realtek ALC S1220A / SimpleHDA 1.0.2 (optical audio test); Intel X550-AT2 / IntelLucy

Physical desktop, Control Center, Weather, dynamic icons/widgets and Radeon VII media/graphics milestones; Wi-Fi and optical audio already reported by experimental.3. Experimental.4 not released in cited revision; flicker remains. Separate shader A/B was negative. RenderBox framework modifications are outside our permitted E0 route. No external binaries or copied EFI.

[Test evidence](https://github.com/kgp-macPro/HAO-X299/blob/6201de8664a70b6173fef0a8ebb56af12b9c3376/README.md).
No general project-wide license verified; upstream HAO MIT applies to its original source. Permission required for ambiguous new material. Proprietary payloads excluded.

## Component catalog

| Family / component | Evidence and limits | State |
|---|---|---|
| graphics: Intel HD 4000 / Ivy Bridge | Shared legacy Metal capability; dual-GPU initialization remains profile-specific. | `OWN_AND_UPSTREAM_SCOPED` |
| graphics: NVIDIA GT 650M / Kepler + GMUX | R4 scoped physical flicker closure on GT650M; separate GPU/topology contracts. | `OWN_SCOPED` |
| graphics: AMD FirePro D500 / GCN | External pixel tests on a different architecture; do not adopt modified Apple driver. | `REFERENCE_ONLY` |
| graphics: Intel Iris Xe 8086:46a8 | Experimental desktop report; no driver import. | `REFERENCE_ONLY` |
| graphics: AMD RX580 / Polaris | Documented render/compute/media tests; isolate actual provider and test on exact hardware. | `REFERENCE_ONLY` |
| graphics: AMD Radeon VII / Vega 20 | Documented graphics/media and remaining flicker; use differential evidence, not modified framework. | `REFERENCE_ONLY` |
| wifi: Broadcom / SimpleBCM | Exact PCI ID, firmware, OS/build and actual driver release required. KGP reports connected Broadcom; no new local auto-join proof. | `DEPENDENCY_REFERENCE` |
| wifi: Intel AX210 / AirportItlwm | Documented component; exact modified fork and real association/wake validation pending. | `REFERENCE_ONLY` |
| bluetooth: Broadcom BCM_20703A1 | Native controller reported; verify transport, firmware, pairing and wake independently. | `REFERENCE_ONLY` |
| bluetooth: Intel AX210 Bluetooth | Separate firmware, USB routing and Bluetooth compatibility from Wi-Fi. | `REFERENCE_ONLY` |
| audio: SimpleHDA / Realtek ALC S1220A | Physical optical output reported using 1.0.2; exact version only, newer releases are not accepted by association. | `DEPENDENCY_REFERENCE` |
| audio: Realtek ALC892 / AppleALC | Analog audio reported; donor AppleHDA proprietary and separate; validate codec/layout. | `REFERENCE_ONLY` |
| ethernet: Intel X550-AT2 / IntelLucy | Documented network controller; verify exact source, revision and traffic/sleep tests. | `REFERENCE_ONLY` |
| ethernet: Realtek 8168 | Listed hardware; independent function evidence required before admission. | `REFERENCE_ONLY` |

[Components and dependency manifest](components/COMPONENTS.json)

## Licenses and dependencies

| Source | Decision |
|---|---|
| [HAO](https://github.com/lythka/hao) | Upstream foundation; MIT source, Apple inputs separate. |
| [OCLP — matrice modele](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/docs/MODELS.md) | Hardware discovery inventory, not HAO/macOS 27 evidence. Keep official original inputs. |
| [SimpleBCM — NOTICE](https://github.com/laobamac/SimpleBCM/blob/fcec84c2afb00d28ff85d33e241afd826dfb5ae0/NOTICE.md) | External dependency reference; reserved rights and proprietary Apple components; no unauthorized redistribution. |
| [SimpleHDA — NOTICE](https://github.com/laobamac/SimpleHDA/blob/0748ca787d049bc75ef1e4ea46701ddc92f552b4/NOTICE.md) | External reference; 1.0.2 reported on X299, newer releases need separate tests; no unauthorized redistribution. |

## Admission policy

Evaluate author, revision, exact license, physical hardware, build, positive and negative tests, dependencies and rollback. Prefer upstream solutions where available. Integrate only permitted, adapted, tested and approved code; external references do not automatically become recipes. Do not distribute proprietary Apple files or personal EFI. Keep original OCLP/PSP and owner-controlled EFI. Reconcile through GG-I01/GG-I07. Preserve negative results without promotion.

This first edition is not exhaustive. No new external executable contribution has been admitted.

## Coexisting systems on one drive

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed exclusively on the former Backup partition in its own APFS container, beside existing macOS Tahoe on the same physical drive. The R3 installation checks report that the other partitions were retained; the owner confirms the shared OpenCore boot environment. This is not a full-disk restore. A separate volume group inside an existing shared APFS container is still a distinct, unqualified installer target.

[Core 2 evidence](../core2/INSTALLATION-LAYOUT.md).

## Hardware source packages for the installer

[18 modules and two platform source bundles](packages/README.md) · [Structured manifest](packages/PACKAGES.json). Source references are verified; automatic installation is not authorized.

**Current state — Core 2 R6H.** Live Golden 26B131 readback confirms C2-L6 and K1k. The transaction records r5h and selection of `F4193AEB`; this snapshot was not certified by the live readback. C2-L6 has 29 PASS / 0 FAIL / 2 INFO in Swift qualification. R6G/C2-L1/r5g and its 14/0 receipt remain the prior broader qualified reference. Camera, AirDrop, dynamic Weather and physical rollback remain open. [R6H](../core2/r6h-source/STATUS.md)
