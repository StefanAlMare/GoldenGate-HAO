<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="100%" alt="Golden Gate — HAO. A new future for Intel Macs" />

**An independent, hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao-patcher).**

[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md) · [Universal installer](golden-gate/installer/README.md) · [How to build the sources](golden-gate/BUILD-GUIDE.md)

</div>

## Project status

**A new future for Intel computers.** Golden Gate develops macOS 27.2.1 compatibility for genuine Apple hardware and Hackintosh PCs, using HAO as a common engine. Two real computers have reached the desktop; we restore system features, publish eligible sources and document the steps so other users can reproduce our results.

[MacBook Pro](#macbookpro91--genuine-apple) · [Core 2](#core-2-quad-q9300--hackintosh) · [Build and use](#build-and-use) · [Installer and updates](#installer-and-updates)

**Documented status as of 12 December 2026.** Results apply to the configurations below and their tested scope. Experimental research, not a macOS distribution or a released universal installer.

## MacBookPro9,1 — Genuine Apple

**MacBook Pro 15″ Mid 2012** · Intel Core i7 · Intel HD 4000 + GeForce GT 650M · macOS 27.2.1

Our reference MacBook starts on real hardware, reaches the desktop and provides everyday features including fully functional Weather and two-way AirDrop transfers. [Current technical status and evidence](golden-gate/build-e/s10-source/STATUS.md) · [Hardware profile](golden-gate/hardware-profiles/apple/MacBookPro9,1.md)

| Feature | What we achieved | What remains | Solutions and evidence |
| :-- | :-- | :-- | :-- |
| **Startup and login** | The Mac starts and reaches the desktop. The black screen was overcome. | Long-session stability and full recovery. | [Runtime and build](golden-gate/build-e/s8-source/STATUS.md) · [Current proof](golden-gate/build-e/s10-source/STATUS.md) |
| **Graphics and displays** | Intel and NVIDIA graphics accelerated; the graphics library was rebuilt from public sources with identical output. | GPU switching and some demanding graphics operations. | [Sources, build and test](golden-gate/build-e/s10-source/BUILD.md) · [Binary](golden-gate/build-e/s10-source/artifacts/libGGKeplerFramebuffer-K1n.dylib) |
| **Dock, icons and Control Center** | Icons, keyboard controls, sound and battery indicators recovered. | Remaining Dock, widget and icon-layout issues. | [Graphics build](golden-gate/build-e/r4-source/BUILD.md) · [Tests and remaining issues](golden-gate/governance/ISSUES.md) |
| **Wi-Fi and Bluetooth** | Wi-Fi and Bluetooth work on our upgraded Broadcom card. | Different cards need separate validation; the SimpleBCM implementation is not distributed. | [Hardware and driver requirements](golden-gate/build-e/s8-source/RECONSTRUIRE/50-modul-wifi-separat/MODUL-WIFI.md) |
| **Finder and local network** | Network browsing and icons recovered; menu actions passed the latest physical test. | Occasional latency and longer regression testing. The menu repair can be rebuilt with identical output. | [Source and build](golden-gate/build-e/s10-source/BUILD.md) · [Proof](golden-gate/build-e/s10-source/STATUS.md) |
| **Weather** | Animated backgrounds, both maps and moving precipitation work. | Retest if the graphics provider changes. | [Graphics build](golden-gate/build-e/s10-source/BUILD.md) · [Physical evidence](golden-gate/build-e/s8-source/STATUS.md) |
| **AirDrop and sharing** | Sending and receiving files work; both transfers were verified for identical content. | A duplicate device/contact entry remains in the last documented test. | [Instructions and tests](golden-gate/source-closure/FUNCTIONAL-REPRODUCTION.md) · [Transfer evidence](golden-gate/build-e/s10-source/STATUS.md) |
| **Camera, audio and FaceTime** | Local camera, security dialog and audio calls work in their tests. | FaceTime video with iPhone remains limited. | [Sources and tests](golden-gate/build-e/s3-k1g-source/README.md) |
| **Safari and Spotlight** | Safari settings open; Spotlight returns results in the tested scope. | Find My location and system-service stability. | [Issues and fixes](golden-gate/governance/ISSUES.md) · [Current limits](golden-gate/build-e/s10-source/STATUS.md) |
| **Storage and file systems** | FAT32, exFAT, NTFS read/write and EFI mounting passed scoped tests. | Wider device and filesystem testing. | [Sources and installation contracts](golden-gate/build-e/r4-source/README.md) · [Proof](golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md) |
| **Xcode and developer tools** | Xcode builds, C/C++/Objective-C/Swift, LTO and Python have documented passing tests. | SwiftPM command-line builds and simulator support. | [Build guide](golden-gate/BUILD-GUIDE.md) · [Tests and limits](golden-gate/governance/ISSUES.md) |
| **Thunderbolt and 3D previews** | External display support and progress on 3D preview rendering have been observed. | HDMI through the Thunderbolt hub and the Kepler memory limitation in USDZ. | [Tests and limitations](golden-gate/governance/ISSUES.md) |

## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q** · Intel Core 2 Quad Q9300 · GeForce GTX 780 Ti · macOS 27.2.1

We brought Golden Gate to a Core 2 generation PC with a CPU that has no AVX. It boots alongside Tahoe from the same disk, without restoring the whole disk. [Current status and evidence](golden-gate/core2/r6h-source/STATUS.md) · [Configuration](golden-gate/core2/README.md)

| Feature | What we achieved | What remains | Solutions and evidence |
| :-- | :-- | :-- | :-- |
| **Startup and desktop** | Golden starts on the Q9300 and reaches login and the desktop. | Cold boot, full stability and physical recovery. | [Physical proof](golden-gate/core2/archive/source-review/R4-recovery-20261211/README.md) · [Runtime build](golden-gate/core2/BUILD.md) |
| **Older CPU compatibility** | A dedicated HAO profile supports Penryn. The current runtime is confirmed on Golden; its sources were reconstructed and compiled. | Rebuilt binary differs in metadata; functional equivalence and exact binary reproduction remain unproven. | [Patches and build](golden-gate/core2/r6h-source/BUILD.md) · [Binary comparison](golden-gate/core2/r6h-source/C2-L6-BINARY-COMPARISON.json) |
| **Graphics** | Desktop and acceleration have been reported; the graphics library was rebuilt bit for bit. Weather map tiles are visible. | Long-running graphics tests, animated Weather maps and camera image. | [Sources and build](golden-gate/core2/r6h-source/BUILD.md) · [Evidence and limits](golden-gate/core2/r6h-source/STATUS.md) |
| **USB and Ethernet** | USB 2 and wired networking/SSH work in the reported configuration. | USB 1.1 functional verification after applying the fix and further tests; platform-specific EFI. | [Hardware and proof](golden-gate/core2/README.md) |
| **Wi-Fi** | Wi-Fi restored on the Broadcom card with SimpleBCM. | The adapted driver and EFI configuration are not distributed. | [Hardware and driver requirements](golden-gate/hardware-profiles/packages/network/broadcom-wifi/PACKAGE.json) |
| **Safari and responsiveness** | Safari settings and navigation recovered in scoped tests; JavaScript engine re-enabled. | Advanced JavaScript execution and sustained graphics stability. | [Component builds](golden-gate/core2/BUILD.md) · [Tests](golden-gate/core2/CURRENT-STATUS.json) |
| **Storage and Tahoe coexistence** | Golden and Tahoe boot from one disk using one OpenCore, in separate APFS containers. Earlier NTFS read/write test passed. | FAT/exFAT and NTFS recheck; shared-container installation. | [Installation layout](golden-gate/core2/INSTALLATION-LAYOUT.md) · [Current status](golden-gate/core2/CURRENT-STATUS.json) |
| **Xcode and developer tools** | Xcode, Clang and Swift have passing scoped tests; the latest isolated Swift qualification recorded no failures. MacPorts service account repaired. | SwiftPM command-line build and exact launcher reproduction. | [Build instructions](golden-gate/core2/BUILD.md) · [Current tests](golden-gate/core2/r6h-source/READBACK.json) |
| **Spotlight and system services** | CoreWiFi/CoreSpotlight compatibility restored in the reported scope; startup warning removed. | AirDrop, Find My, Terminal hang and remaining ARM64 integration. | [Component sources and tests](golden-gate/core2/BUILD.md) · [Open issues](golden-gate/core2/CURRENT-STATUS.json) |

## Build and use

**Want to try a fix on your own computer?** Identify your real hardware, select a feature above and follow the build guide. Verify dependencies and output before installing anything. A fix validated on one computer is not automatically validated on the other.

| Start here | What you will find |
| :-- | :-- |
| [Prepare a build host](golden-gate/BUILD-GUIDE.md) | Tools, commands, inputs, verification and requirements. |
| [MacBook Pro — sources and artifacts](golden-gate/build-e/s8-source/STATUS.md) · [Graphics and updates](golden-gate/build-e/s10-source/BUILD.md) | Code, build contracts, eligible binaries, tests and rollback. |
| [Core 2 — current sources and build](golden-gate/core2/r6h-source/BUILD.md) | Penryn patches and platform modules in the documented order. |
| [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Reproducibility](golden-gate/source-closure/README.md) | Demonstrated compatibility, missing materials and restrictions. |

**Reproduction progress:** the current graphics libraries on both platforms were rebuilt bit for bit. The Core 2 runtime and identity libraries compile, but exact binary reproduction and functional validation of the rebuilt binaries remain open. Full physical rollback has not yet been demonstrated. Some inputs are missing or subject to distribution restrictions.

[Reproduction by feature — sources, build, tests and rollback](golden-gate/source-closure/FUNCTIONAL-REPRODUCTION.md) · [Full audit and remaining materials](golden-gate/source-closure/GLOBAL-AUDIT.md). Do not install historical scripts on a working system.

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
| **[Codex · OpenAI](https://openai.com)** | Engineering assistance and technical publication management | [Official site](https://openai.com) |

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
