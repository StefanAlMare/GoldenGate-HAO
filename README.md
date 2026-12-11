<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="100%" alt="Golden Gate — HAO. A new future for Intel Macs" />

**An independent, hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao-patcher).**

[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md) · [Universal installer](golden-gate/installer/README.md) · [How to build the sources](golden-gate/BUILD-GUIDE.md)

</div>

## Project status

Golden Gate brings macOS 27.2.1 to genuine Intel Macs and Intel Hackintosh systems through a shared HAO engine. See what works on each computer, what remains open, and what you can reproduce from public files. The latest evidence reflected here is from **12 December 2026**.

[MacBook Pro](#macbookpro91--genuine-apple) · [Core 2](#core-2-quad-q9300--hackintosh) · [Build and use](#build-and-use) · [Installer and updates](#installer-and-updates)

## MacBookPro9,1 — Genuine Apple

**MacBook Pro 15″ Mid 2012** · Intel HD 4000 · GeForce GT 650M · GMUX

Tested configuration: macOS `26B131`, HAO `e0422273` + L6, hao-patcher `eb2beab7`, OCLP `b36abba`, PSP 2.0.9. The S10 hardware receipt on `84C69357`, with K1n, records 68 PASS, 0 FAIL and 0 unverified checks. [S10 evidence](golden-gate/build-e/s10-source/STATUS.md)

[Hardware profile](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [MBP9,1 register](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json)

| Issue or feature | What works | What remains | Evidence |
| :-- | :-- | :-- | :-- |
| **Boot, login and HAO runtime** | The pre-login black screen was cleared. The system booted on hardware after runtime reconciliation, and translated programs passed the reported DYLD behavior checks. | Login loops and incomplete interface bundles still need qualification. Full recovery remains open. | [Evidence](golden-gate/build-e/CHECKPOINT-20261207-R3.md) · [Register and checks](golden-gate/build-e/s8-source/STATUS.md) |
| **Dock, Control Center and icons** | Dock running indicators and ⌘Tab recovered. Sliders, Fn keys and the battery, sound, Wi‑Fi and Bluetooth indicators passed scoped checks. Control Center reset and the network indicator follow native behavior. | Dock edge reveal, sporadic crashes, widgets and battery chart accuracy remain under review. Overlapping desktop icons have a documented workaround. | [Evidence](golden-gate/governance/ISSUES.md) · [Register and checks](golden-gate/build-e/CHECKPOINT-20261208-R4.md) |
| **Finder → Network and icons** | Network lists computers in Finder. Alexandru confirmed it on 10 December, and the 11 December hardware receipt confirms it again. Finder icons passed the IconServices check. | Finder latency is tracked separately. | [Evidence](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) · [Register and checks](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) |
| **Finder menus** | MenuGuard intervened once and no failed menu actions were recorded in the S10 hardware test. | Longer sessions remain to be checked. | [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) |
| **Weather and WeatherMenu** | Weather opens with an animated background, working small and large maps, and precipitation that passed the hardware check. Map-layer switching and WeatherMenu access have separate confirmations. | Repeat the graphics checks after the next Metal provider change. | [Evidence](golden-gate/build-e/s8-source/STATUS.md) |
| **Graphics acceleration, Metal compiler and Kepler** | NVIDIA acceleration, transparency and flicker repairs passed scoped checks. K1n passed AIR i16 probes on Intel HD 4000 and GeForce GT 650M. The booted system recorded six functions legalized and zero rejected. | GPU switching across all paths, the first-run compilation delay and other MPS operations remain open. | [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) · [Build and reproduction](golden-gate/build-e/s10-source/BUILD.md) |
| **Camera, authentication and calls** | Photo Booth and FaceTime use the camera in local tests, and the green indicator clears on exit. The SecurityAgent dialog and audio calls passed their scoped checks. | FaceTime video with an iPhone remains limited by HEVC. | [Evidence](golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md) · [Register and checks](golden-gate/governance/ISSUES.md) |
| **Share, AirDrop and transfer services** | The Share menu lists destinations. AirDrop passed in both directions on the same S10 boot, with matching SHA-256 for each transfer. | The computer-plus-person duplicate remains open. The test showed two entries in Everyone mode and one in Contacts Only after restarting the service. | [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) |
| **FAT, exFAT, NTFS and EFI** | FAT32 and exFAT passed scoped mount, write, read and eject tests. BOOTCAMP NTFS mounted automatically read-write, and EFI mounting was confirmed. | Hot-plug and eject on other layouts still need qualification. The receipt only covers EFI mounting. | [Evidence](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) · [Register and checks](golden-gate/source-closure/ACTIVE-BASELINES.md) |
| **Xcode, Clang, LTO and Python** | Xcode ⌘B, Xcode tool launch, the C/C++/Objective‑C/Swift matrix for x86_64, arm64 and Universal, genuine LTO, and CLT Python startup have documented results. The duplicate Xcode application entry was removed. | The simulator and executable identity edge cases need separate checks. | [Evidence](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) · [Register and checks](golden-gate/governance/ISSUES.md) |
| **SwiftPM, USDZ Preview and Thunderbolt** | In-app Xcode builds passed the recorded scope. Preview gets past the HAO loading issue and reaches rendering. | SwiftPM `xcodebuild` still exits with 74. USDZ Preview hits the GT 650M placement heap limit. HDMI via the Thunderbolt hub still needs qualification. | [Evidence](golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json) · [Register and checks](golden-gate/governance/ISSUES.md) |
| **Safari, Spotlight, Find My and logs** | Safari Settings opens, Spotlight returns results in its scoped test, and updated metadata improved log decoding. The test system recorded no further `modelmanagerd` terminations after the service was persistently disabled. | The Mac’s own location in Find My remains open. `findmylocateagent` had 29 post-AOT terminations. The `log stream` fix is part of the uninstalled S11/L8 candidate. | [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) |
| **Update, recovery and reproduction** | The same-build update passed the S10 hardware test. S10 transaction scripts and the S11 candidate scripts were regenerated with identical SHA-256. | The S9 rollback is documented and still needs a hardware receipt. Cryptex inputs and independent library rebuilds remain incomplete. | [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) · [Build and reproduction](golden-gate/build-e/s10-source/BUILD.md) |

## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q** · Q9300 Penryn · GeForce GTX 780 Ti

Tested configuration: macOS `26B131`, HAO Penryn C2-L1 `a0ce749b`, identity r5g, Tahoe donor and KDK `25G342`.

[Core 2 profile and evidence](golden-gate/core2/README.md) · [Core 2 public register](golden-gate/core2/CURRENT-STATUS.json) · [Evidence gallery](golden-gate/core2/evidence/README.md)

| Issue or feature | What works | What remains | Evidence |
| :-- | :-- | :-- | :-- |
| **Boot, desktop and Penryn** | Golden Gate boots on the Q9300 without native AVX, SSE4.2 or POPCNT. Login and desktop recovered. The 58/58 Penryn checks ran under Tahoe. The latest recovered Golden post-boot receipt records 14/14 checks. | Full Golden qualification, cold boot and physical recovery remain open. | [Evidence](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Register and checks](golden-gate/core2/README.md) |
| **Penryn instructions and atomic operations** | The CRC32C fallback, PCMPGTQ exclusion on Q9300, 16-byte atomic operations and read-only page handling passed their checks. Penryn builds and the ABI safeguard for profile mismatches are documented. | Full Golden qualification for these paths remains separate from the Tahoe runtime checks. | [Penryn test register](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **AOT cache, JIT and performance** | Cache compatibility is checked against the CPU profile. Q9300 tests documented faster paired accesses and fewer interpreter fallbacks. Penryn statistics use the startup configuration snapshot. | Residual 16-byte read behavior and further stack-access optimization remain open. | [Penryn test register](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **SDK, tools and lab checks** | The SDK 26.5 shim enabled lab builds. Report collection, child-process cleanup and temporary path handling have test records. The ObjC reference was corrected, and Xcode, CLT and MacPorts tools were brought to the target. | The AOT `setgid` case and some upstream ObjC tests still lack full qualification. | [Penryn test register](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **Boot foundation and installer inputs** | Golden uses the Tahoe `25G342` donor. EFI verification uses the same readback format before and after. Hardware boot was demonstrated on the P5Q. | The kernel/KC/HaoExec matrix, boot combinations and full Kepler reuse on GK110B need their own checks. Restricted boot-layer details follow the project’s publication policy. | [Penryn test register](golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json) |
| **USB, networking and Wi‑Fi** | USB 2, Ethernet/SSH and Wi‑Fi are documented. The owner confirmed Wi‑Fi recovery with the SimpleBCM adaptation. | The SimpleBCM implementation is restricted. USB camera output has a separate test. | [Evidence](golden-gate/core2/README.md) · [Register and checks](golden-gate/core2/CURRENT-STATUS.json) |
| **Tahoe coexistence and storage** | Golden Gate and Tahoe boot from one drive through the same OpenCore, in separate APFS containers. An earlier NTFS read-write result is documented. | Qualify FAT/exFAT and reconfirm NTFS after update. A separate System/Data group in an existing APFS container still needs its own qualification. | [Evidence](golden-gate/core2/INSTALLATION-LAYOUT.md) · [Register and checks](golden-gate/core2/CURRENT-STATUS.json) |
| **Safari, JIT and precompilation** | Safari Settings opens and navigation passed a scoped check. PCQ/Xgc and cache reuse are documented. JSC JIT was re-enabled, and OCC has a confirmed workaround. | Prove DFG/FTL execution and longer GPU stability after one unresponsive event. | [Evidence](golden-gate/core2/CURRENT-STATUS.json) · [Register and checks](golden-gate/core2/archive/source-review/R6.2-R7-recovery/README.md) |
| **Metal, Weather and camera output** | Desktop and graphics acceleration are reported. Weather and Photo Booth stayed running for the 60-second observation window without the monitored crashes. | Qualify animated Weather, camera image output, AIR i16 and broader graphics behavior. USDZ Preview hits the Kepler placement heap limit. | [Evidence](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Register and checks](golden-gate/core2/CURRENT-STATUS.json) |
| **Developer tools, Xcode and MacPorts** | `xcrun` and `clang` have test records. Swift built in Xcode after login in the AppKit scope. The Xcode relocation passed 11/0, and the MacPorts service account was repaired. | SwiftPM `xcodebuild` still exits with 74. Exact reproduction of the original launcher and the Dock item check remain open. | [Evidence](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Register and checks](golden-gate/core2/BUILD.md) |
| **Spotlight, AirDrop and system services** | CoreWiFi/CoreSpotlight are recorded in the booted inventory. The dyld ENOENT message cleared in the restart check. A menu delay was traced to a third-party app. | AirDrop, Find My, the Terminal hang and remaining ARM64 integration are open. The original Login Items crash receipt is still missing. | [Evidence](golden-gate/core2/CURRENT-STATUS.json) |
| **HAO update and rollback** | The revised runtime, identity and cache were installed on the same macOS build and verified after boot. | Full rollback has no hardware receipt. C2-L3, automatic HAO delivery over the internet and native macOS OTA still need qualification. | [Evidence](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Register and checks](golden-gate/installer/README.md) |

## Build and use

Start with the [build host setup guide](golden-gate/BUILD-GUIDE.md). Select the matching component and hardware, verify inputs and checksums, and build in a separate directory. The guides identify available usage tests and rollback instructions. Restricted or missing inputs are listed next to the affected component.

| Component | What a third party can do | Files and instructions |
| :-- | :-- | :-- |
| **HAO L6 · MacBook Pro** | Source tree independently reproduced. The build contract and public binary are available. An independent binary rebuild on macOS remains open. | [Build and verification](golden-gate/build-e/s8-source/STATUS.md) · [Files and checks](golden-gate/build-e/s8-source/artifacts/INDEX.json) |
| **MacBook Pro libraries** | Seven Golden Gate binaries with checksums and provenance, including L6, identity, Metal adapter, Kepler framebuffer, lowerer, ingress and ObjC gap. The contracts describe inputs, checks and rollback. Some Cryptex inputs remain missing. | [Build and verification](golden-gate/build-e/s8-source/RECONSTRUIRE/CONTRACTE.md) · [Files and checks](golden-gate/build-e/s8-source/artifacts/MANIFEST-BINARE.md) · [Rollback](golden-gate/build-e/s8-source/RECONSTRUIRE/35-rollback/ROLLBACK.md) |
| **Kepler K1n · AIR i16** | K1n sources and receipts cover the build and both GPU checks. The guide lists dependencies from earlier handovers and how to verify the binary. | [Build and reproduction](golden-gate/build-e/s10-source/BUILD.md) · [S10 evidence](golden-gate/build-e/s10-source/STATUS.md) |
| **MenuGuard K1m and r5i** | All three S9 scripts can be regenerated from a checkout. Final sources and build receipts for the two libraries are still needed from the S9 delta. | [Build and verification](golden-gate/build-e/s9-source/BUILD.md) · [Files and checks](golden-gate/build-e/s9-source/STATUS.md) |
| **HAO Penryn / C2-L1** | The guide gives the upstream revision, patch order, CPU profile, SDK and build commands. Original receipts cover application and verification. Full independent reproduction and physical rollback remain open. | [Build and verification](golden-gate/core2/BUILD.md) · [Files and checks](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) |
| **Core 2 components** | Commands and contracts for PCQ, Xgc, JSC, framebuffer, CoreWiFi and CoreSpotlight. The guide identifies missing inputs and restrictions on SimpleBCM and Apple files. | [Build and verification](golden-gate/core2/BUILD.md) · [Files and checks](golden-gate/core2/archive/source-review/R6-R122/R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) · [Rollback](golden-gate/core2/SOURCE-STATUS.md) |

## Installer and updates

Scoped HAO updates have hardware receipts on both platforms on the same macOS build. Native online updates between Golden builds, installation into a shared APFS container and full System/Data/Preboot recovery still need qualification.

[Installer project](golden-gate/installer/README.md) · [Roadmap](golden-gate/governance/ROADMAP.md) · [Hardware packages](golden-gate/hardware-profiles/packages/README.md)

## History and engineering evidence

<details>
<summary>Photographs from both computers</summary>

![MacBookPro9,1 desktop, reference capture](golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp)

![First Core 2 Q9300 and GTX 780 Ti desktop](golden-gate/images/core2/core2-first-desktop-20261209-185259.webp)

</details>

[Project journey](golden-gate/PROJECT-JOURNEY.md) · [Core 2 chronology](golden-gate/core2/CHRONOLOGY.md) · [Hardware gallery](golden-gate/GALLERY.md) · [Engineering index](golden-gate/TECHNICAL-INDEX.md) · [Source closure](golden-gate/source-closure/README.md)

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
