<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="100%" alt="Golden Gate — HAO. A new future for Intel Macs" />

**An independent, hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao-patcher).**

[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md) · [Universal installer](golden-gate/installer/README.md) · [How to build the sources](golden-gate/BUILD-GUIDE.md)

**macOS 27.2.1 · Physical Intel development · 11 December 2026**

</div>

## Latest progress · 11 December 2026

| Platform | Progress | Next steps |
| :-- | :-- | :-- |
| **MacBookPro9,1** · Genuine Apple | **S8:** Weather passes with animated background, maps and precipitation. AirDrop reception passed with matching checksums. **S9:** installation transaction checks passed. | Publish the S9 post-boot evidence for Finder and two-way AirDrop. Resolve the Find My and modelmanagerd memory terminations and qualify full recovery. |
| **Core 2 Quad Q9300** · Hackintosh | Golden Gate starts on an ASUS P5Q with a GTX 780 Ti. Golden Gate and Tahoe boot through the same OpenCore from separate APFS containers. The original Core 2 R4 test and build records have been recovered. | Qualify camera, AirDrop, dynamic Weather, graphics and recovery. The SwiftPM Xcode build still returns code 74. |

[MacBook Pro source and evidence](golden-gate/build-e/s8-source/00-INDEX.md) · [Core 2 source and evidence](golden-gate/core2/README.md) · [How to build](golden-gate/BUILD-GUIDE.md)

**Installer and updates.** A scoped HAO runtime update has been tested. Native online macOS updates and full System/Data/Preboot recovery still need physical qualification. [Installer status and acceptance criteria](golden-gate/installer/README.md)

<!-- GG:FEATURED:CORE2:START -->
## Golden Gate reaches Core 2 — first physical boot

<img src="golden-gate/images/project/core2-milestone-20261209-en.svg" width="100%" alt="Golden Gate on Core 2 Quad Q9300: desktop, login, graphics and USB 2" />

**9 December 2026.** Golden Gate has booted on an ASUS P5Q with an Intel Core 2 Quad Q9300 and NVIDIA GeForce GTX 780 Ti, without native AVX, SSE4.2 or POPCNT. The owner confirms the physical boot; the engineering handover reports a desktop and graphics acceleration. The Penryn profile extends the shared HAO engine. Its 58/58 runtime checks were performed under Tahoe, not a full Golden acceptance test.

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed on the dedicated former Backup partition, creating its own APFS container alongside the existing macOS Tahoe installation on the same physical drive — not by erasing or restoring the whole drive. The existing partitions were reported preserved by the installation checks. The owner confirms that both macOS installations boot through the same OpenCore. This is a physical partition-scoped milestone; installing a separate System/Data group inside an already shared APFS container is still a distinct installer objective.

<div align="center">
<a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Golden Gate 27.2.1 on Q9300 and GTX 780 Ti — authentic physical desktop" /></a>
<sub>First authentic Core 2 desktop capture, 9 December 2026, 18:52:59 EET. MacCPUID, Hackintool, AppleMonitorCenter and About This Hack show the actual Q9300/Penryn, GTX 780 Ti, macOS 27.2.1 (26B131) and declared MacPro7,1 SMBIOS. The hostname alone is masked. This is not a performance benchmark.</sub>
</div>

[Partition-only installation and shared OpenCore](golden-gate/core2/INSTALLATION-LAYOUT.md) · [Visual evidence](golden-gate/core2/evidence/README.md)

[Core 2 milestone, source code and evidence](golden-gate/core2/README.md)
<!-- GG:FEATURED:CORE2:END -->

I started Golden Gate to give Intel computers a future beyond their original macOS support — not simply to make them boot, but to make them useful, reliable and capable of evolving. Our ambition is one hardware-aware HAO compatibility architecture for genuine Apple Macs and Intel Hackintosh systems.

<!-- GG:LATEST:START -->
## Archive · MacBook Pro and source recovery

<details>
<summary>Earlier results and source recovery</summary>

<img src="golden-gate/images/project/milestone-20261210-mbp91-en.svg" width="100%" alt="S3 23/0/2; K1g not accepted" />

S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED in the reported physical test. CMIO and the green camera indicator recovered; no Metal compiler, WindowServer or WallpaperAgent crash in the observed window. Finder Network reappeared without a dedicated patch. K1g is installed but not accepted: missing dynamic Weather background (17:15); reported legacy GeForce compiler metadata blocker. USDZ remains blocked by the GT 650M Placement-heap hardware limitation; AirDrop, specific authentication/service checks and coherent recovery remain open.

[Physical checkpoint](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md) · [Source intake and gaps](golden-gate/build-e/s3-k1g-source/README.md) · [R6E](golden-gate/build-e/CHECKPOINT-20261209-R6E.md)

**11 December — later owner observation (MBP9,1):** Weather is confirmed working in the observed scope: dynamic background, mini-map, full map and dynamic precipitation. AirDrop sending works; receiving remains open. The exact newer installed snapshot/runtime/recipe delta and its source/build/rollback evidence have not yet been received. This observation does not promote K1g or S4 to an accepted release. See the [current functional baselines](golden-gate/source-closure/ACTIVE-BASELINES.md).

R1: 1,161/1,161 SHA-256 verified; all 1,162 members classified (296 represented by exact files or aliases, 866 retained for review). Full source closure remains open. [R1 inventory](golden-gate/build-e/s3-k1g-source/R1-ARCHIVE-RECONCILIATION.tsv) · [Build S3/K1g](golden-gate/build-e/s3-k1g-source/BUILD.md) · [S4 candidate: source and build](golden-gate/build-e/s4-source/BUILD.md).

**11 December — source reproducibility:** Swift Build Core2 tracked source verified 1,310/1,310 against official upstream; historical MBP native build receipt identifies the same commit and seven resolved dependencies. NTFS R3 build/link and launchd template located in existing sources. Exact installed binaries and full source closure remain open. [Evidence and remaining gaps](golden-gate/source-closure/README.md) · [Contract audit](golden-gate/source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json).

**11 December — ORIENT source replay:** both historical min/fam definitions independently regenerated bit-identical (2/2 units and 2/2 complete definitions); family matches published R4 exactly. [Audit](golden-gate/source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json) · [Source-only replay tool](golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py). No new physical acceptance.

**11 December — MBP9,1 source intake R1:** 122/122 checksums, 120/120 material rows reconciled, 100 public representations and 20 private raw disk logs. RT4–RT4.4 historical source reconstruction verified 5/5; Login ABI and SkyLight link-only generation/linking and NTFS templates recovered. [Intake and remaining gaps](golden-gate/source-closure/recovery-20261211-mbp91-r1/README.md) · [Central register](golden-gate/source-closure/README.md). No new physical acceptance or installer release.

**11 December — MBP91 source delta:** 142/142 checksums, 140/140 manifest rows; 120 prior materials unchanged, 20 additional reviewed. Five lowerer source files verified against historical embedded payload; exact binary rebuild reported by Claude, raw receipt and independent macOS rebuild remain open. Swift Build 78bee270 is a binary digest prefix, not a Git revision. Historical toolchain migration/LD sources recovered. [Audit and limits](golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/README.md).

**11 December — Core 2 R4 recovered original receipts:** [Source and receipt audit](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Inventory](golden-gate/core2/archive/source-review/R4-recovery-20261211/INTAKE.json). GG-C2-70 PASS; GG-C2-71 14/0; C2-L1 exact ordered 14-patch series and build log; PCQ/Xgc original link flags; Swift Build original lock and successful build log. GG-C2-81 final 3/0 AppKit scope (SwiftPM xcodebuild rc74 still open); Xcode relocation 11/0. R163 counts unchanged. GG-C2-68 produced no results; physical rollback not executed. No new physical qualification.
</details>
<!-- GG:LATEST:END -->

## 01 — Genuine Apple hardware

<table>
<tr><td width="43%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Authentic earlier MacBookPro9,1 desktop" /></a><br/><sub>Authentic screenshot, 20 November 2026. Not presented as the latest milestone.</sub></td><td valign="top"><h3>MacBook Pro (15-inch, Mid 2012)</h3><strong>MacBookPro9,1</strong><br/>Intel Core i7 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/>First physical reference platform. Each additional computer is independently qualified.<br/><br/><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.md">Hardware profile and evidence</a><br/><a href="golden-gate/GALLERY.md">Authentic photo gallery</a></td></tr>
</table>

## From first boot to everyday usability

<img src="golden-gate/images/project/build-journey-en.svg" width="100%" alt="A–E journey: challenges, repairs and open work" />

Each stage preserves its obstacles, repairs and failures in chronological context. The trajectory is qualitative, not a compatibility percentage.

[Build A](golden-gate/ISTORIC-A-B.en.md) · [Build B](golden-gate/REGISTRU-TEHNIC-B.en.md) · [Build C](golden-gate/build-c/README.md) · [Build D](golden-gate/build-e/CHRONOLOGY.md) · [Build E](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md) · [Full project journey](golden-gate/PROJECT-JOURNEY.md)

## R6E status · 9 December

Historical view of the MacBook Pro validation.

<img src="golden-gate/images/project/status-working-en.svg" width="100%" alt="Demonstrated physical working features" />

<img src="golden-gate/images/project/status-remaining-en.svg" width="100%" alt="Remaining research and qualification" />

**Communication:** ordinary iPhone phone calls work, as confirmed by the owner; FaceTime video remains limited by HEVC. **Storage:** FAT/exFAT use native drivers; BOOTCAMP NTFS uses macFUSE 5.5.0 through owner-controlled OpenCore and NTFS-3G. Hot-plug/eject and complete recovery still need qualification.

[Full issue register](golden-gate/governance/ISSUES.md) · [Current research](golden-gate/build-e/r6e-source/RESEARCH.md)

## 02 — Intel Core 2 Hackintosh

**ASUS P5Q · Core 2 Quad Q9300 · 8 GB DDR2 · GTX 780 Ti (Kepler).** The second physical platform journey, with an authentic non-AVX CPU profile, not a copy of the MacBook's qualification.

<img src="golden-gate/images/project/core2-journey-en.svg" width="100%" alt="Core 2 journey through 10 December: runtime, desktop, Wi-Fi, Safari, Metal, JIT and development tools" />

| Working in the reported scope | Still to qualify |
|:--|:--|
| Boot, login, desktop, reported graphics acceleration; USB 2, Ethernet/SSH | Full graphics and recovery qualification |
| Wi-Fi recovered with SimpleBCM; earlier NTFS read-write witness | FAT/exFAT, USB camera; post-upgrade RW witness |
| Scoped Safari navigation recovery; R6.2 receipts recovered; JIT re-enabled | One GPU-unresponsive event; DFG/FTL proof and general Metal reuse |
| CoreWiFi/CoreSpotlight restored; Swift Xcode build after login reported in R163 | Raw toolchain receipts; SwiftPM xcodebuild, remaining ARM64 and Find My |
| R6G/C2-L1 reported installed; R163: 23 active/integrated IDs of 30 historical | R6H/C2-L3 candidate; camera, AirDrop, dynamic Weather and recovery |

**10 December — Core 2 R6/R6.1 (R122).** [Source and evidence dossier](golden-gate/core2/archive/source-review/R6-R122/README.md) · [Claim-to-file matrix](golden-gate/core2/archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Historical checkpoint, supplemented by R6.2 recovery and R7/R163. No EFI or SimpleBCM implementation is distributed.

**10 December — R7 / R163:** R6G is reported installed and verified on Core 2. C2-L1 private qualification 18/0/1 is documented; R6G 14/0 is reported. The later R163 register records Swift Xcode build success after login; the 11 December recovery includes the original R6G apply/verification receipts; exact Swift Build inputs and remaining feature-specific evidence still require reconciliation. Camera image, AirDrop, Find My, dynamic Weather, DFG/FTL and recovery remain unqualified. R6H/C2-L3 is a candidate, not an installed release. [Recovered dossier](golden-gate/core2/archive/source-review/R6.2-R7-recovery/README.md).

Experimental system. No general installer or full binary reproduction claim. [Hardware profile, chronology, sources and evidence](golden-gate/core2/README.md) · [Penryn source verification](golden-gate/core2/SOURCE-STATUS.md). · [Build Core 2](golden-gate/core2/BUILD.md).

## One HAO. Many Intel computers.

<img src="golden-gate/images/project/hardware-architecture-en.svg" width="100%" alt="Shared HAO foundation and hardware modules" />

Preserve genuine macOS inputs and original OCLP/PatcherSupportPkg; prefer systemic HAO repairs, with owner-controlled OpenCore/EFI as the separate startup layer. Exceptional Apple-file adaptations are individually authorized and documented. Select modules by actual CPU, GPU, connectivity and topology rather than maintaining a separate HAO for each computer. MacBookPro9,1 and Core 2 now have distinct journeys; future platforms follow the same evidence-based qualification model.

[Modular hardware source packages — CPU, GPU, connectivity and platforms](golden-gate/hardware-profiles/packages/README.md)

## The universal installer project

<img src="golden-gate/images/project/installer-vision-en.svg" width="100%" alt="USB installer, APFS, HAO and future macOS updates" />

The goal is a bootable USB installer that assembles a clean system directly, including a separate APFS group beside Tahoe, without cloning an experimental disk. Independent HAO updates and future macOS upgrades must preserve personal data and verified recovery. These are development objectives, not released universal features.

[Installer project](golden-gate/installer/README.md) · [Architecture](golden-gate/governance/ARCHITECTURE.md) · [Roadmap](golden-gate/governance/ROADMAP.md)

## Explore. Reproduce. Contribute.

| Start here | What you will find |
|:--|:--|
| [MacBook Pro S8 sources and evidence](golden-gate/build-e/s8-source/00-INDEX.md) | Reviewed source archive, build references, tests and integrity |
| [Source completeness](golden-gate/source-closure/README.md) | Recovery inventory and exact dependency gaps |
| [Current functional baselines](golden-gate/source-closure/ACTIVE-BASELINES.md) | Platform-specific installed/accepted state and build/qualification gaps |
| [Hardware catalog](golden-gate/hardware-profiles/README.md) | Individual profiles and evidence-based compatibility |
| [Engineering records](golden-gate/TECHNICAL-INDEX.md) | Chronology, patch families and issues |
| [Real hardware gallery](golden-gate/GALLERY.md) | Authentic earlier physical screenshots |

Source code, negative results and reproducibility gaps remain visible. The archive is not a ready-to-install package; do not run historical scripts against arbitrary disks.

## The people behind Golden Gate

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Original HAO author and foundation | [HAO Patcher](https://github.com/lythka/hao-patcher) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Golden Gate creator, project owner, strategy and physical hardware validation | [Official site](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | AI project coordination, architecture, technical research, audit and documentation | [Official site](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | AI implementation engineer, diagnostics, code and qualification | [Official site](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Earlier implementation and engineering assistance | [Official site](https://openai.com) |

### Independent researchers and technical contributions

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | X299, Radeon graphics and compatibility research | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Hackintosh, Swift ABI and system integration research | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Intel Iris Xe and Dell Vostro research | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Graphics and Liquid Glass research | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Intel Xcode compatibility research | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Intel Iris Xe and Hackintosh research | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Native Intel Golden Gate and Recovery research | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Broadcom Wi-Fi and native audio research | [SimpleBCM](https://github.com/laobamac/SimpleBCM) · [SimpleHDA](https://github.com/laobamac/SimpleHDA) |

Attribution distinguishes original work, adopted contributions and research references; it does not imply code adoption, endorsement or qualification on our hardware.

### Open-source foundations and dependencies

| Author / project | Material |
|:--|:--|
| [Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher) | OpenCore Legacy Patcher |
| [Acidanthera](https://github.com/acidanthera) | OpenCore / Lilu / MacKernelSDK |
| [macFUSE](https://github.com/macfuse/macfuse) | macFUSE |
| [NTFS-3G](https://github.com/tuxera/ntfs-3g) | NTFS-3G |
| [MacPorts](https://github.com/macports) | MacPorts |
| [Swift Build](https://github.com/swiftlang/swift-build) | Swift Build |

[Detailed research credits](golden-gate/governance/EXTERNAL-RESEARCH.md) · [Licences and notices](golden-gate/LEGAL.md)

## Use, sharing and commercial permissions

Golden Gate encourages personal use, education, independent research and the sharing of technical knowledge. For original Golden Gate materials expressly designated non-commercial, resale, commercial redistribution and incorporation into commercial products require prior written permission from [StefanAlMare](https://github.com/StefanAlMare). Rights already granted under MIT and other applicable licences remain unchanged.

[Use and sharing policy](golden-gate/USE-AND-SHARING.md) · [MIT](LICENSE) · [Notices](NOTICE.md)

AI-assisted development is subject to the applicable service terms: [OpenAI Europe Terms of Use](https://openai.com/policies/eu-terms-of-use/) and [Anthropic Consumer Terms](https://www.anthropic.com/legal/consumer-terms). These terms do not replace software licences.

---
<div align="center">
<strong>Golden Gate — built on HAO, developed to evolve.</strong><br/>
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, macOS images, EFI configurations or SimpleBCM implementation are distributed.</sub>
</div>
