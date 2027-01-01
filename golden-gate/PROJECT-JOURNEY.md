[Back to project](../README.md) · [Hardware catalog](hardware-profiles/README.md)

<div align="center">

# GOLDEN GATE — HAO

[How to build the sources](BUILD-GUIDE.md) — instructions, inputs, outputs, verification and limits.


### A new future for Intel Macs

Bringing newer macOS software to Intel computers, with a clear goal: a system that can continue to evolve.

**Build E · MacBookPro9,1 S26 · Investigation complete · macOS 27.2.1**

**ENGLISH** &nbsp; | &nbsp; [**ROMÂNĂ**](PROJECT-JOURNEY.ro.md)

[Latest achievement](#latest-achievement) · [Project vision](#project-vision) · [Development journey](#development-journey) · [Gallery](#photo-gallery) · [Technical documentation](#technical-documentation)

</div>

## Credits and acknowledgements

**[lythka — original HAO](https://github.com/lythka/hao-patcher)** — the original project and foundation that made this research possible.

**[StefanAlMare — project creator and owner](https://github.com/StefanAlMare)** — the independent Golden Gate adaptation, its direction, decisions and physical hardware testing.

**ChatGPT (OpenAI) — AI project coordinator** · **Claude (Anthropic) — AI implementation engineer**

Thanks also to [Dortania / OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher), [Acidanthera / OpenCore](https://github.com/acidanthera/OpenCorePkg) and Codex (OpenAI), which assisted earlier development.

**Independent research and technical inspiration:** [KGP](https://github.com/kgp-macPro/HAO-X299), [Henrique](https://github.com/henriquejsza/hao-patcher/tree/vostro3520), [Moon Tran](https://github.com/minhnhan-tran/macOS27-HacktinMac), [Trung Kiên](https://github.com/trungkiengrxer/GoldenGateGlassBackport), [Tarek Wasfy](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) and [JulioNectar](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe).

[Original HAO runtime](https://github.com/lythka/hao-runtime) · [HAO assets](https://github.com/lythka/hao-assets) · [Detailed research credits](governance/EXTERNAL-RESEARCH.md) · [Third-party notices and licenses](../NOTICE.md)

---

<!-- GG:LATEST:START -->
## Latest achievement

**31 December 2026 – 1 January 2027 · [ASUS P8Z77-V · First physical upgrade with the Golden Gate USB installer](ivy-bridge-rx580/UPGRADE.md)**

The assisted upgrade from 27.3 to 27.3.1 preserved user data on the external SSD. The ASUS initially started with a black screen. [Four repairs](ivy-bridge-rx580/REPAIRS.md#pc-7) followed. The owner confirmed the display, camera, Weather and MacPorts.

At 19:07 after restart, the owner played YouTube in 4K simultaneously in Safari and Firefox, used Messages, unlocked the PC with an Apple Watch and compiled an Xcode project. Work on this ASUS is closed for 27.3.1. Full rollback remains untested. A [separate rebuild](ivy-bridge-rx580/VERIFICATION-27.3.1.json) reproduced six libraries on an Intel Mac.

### Previous milestone · Mac Pro 5,1

**29–30 December 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.md) · [Installation](mac-pro-5-1-w5100/INSTALL.md) · [Repairs](mac-pro-5-1-w5100/REPAIRS.md) · [Build and limits](mac-pro-5-1-w5100/BUILD.md) · [Evidence](mac-pro-5-1-w5100/EVIDENCE.json)

Second physical USB installation after the ASUS P8Z77-V and the first on a genuine Mac. Assisted installation on the 121 GB internal Apple SSD. The owner accepted the system on 30 December. All nine installed repairs are confirmed within the reported tests. For MP-9, XCTest and Swift Testing passed together after restart. The owner closed development for this Mac on 27.3 (26C62). Find My remains a known limitation (GG-ISS-392). Physical upgrade remains unqualified.

### Previous milestone · S26

[MacBookPro9,1 · S26 · investigation complete](build-e/s26-source/README.md) · [Full history](build-e/s26-source/HISTORY.md) · [69 patches](build-e/s26-source/PATCHES.md) · [Build and verify](build-e/s26-source/BUILD.md) · [Evidence](build-e/s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

### Earlier milestone · Core 2

![Core 2 first boot](images/project/core2-milestone-20261209-en.svg)

<div align="center">
<a href="images/core2/core2-first-desktop-20261209-185259.webp"><img src="images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="First Golden Gate desktop on Core 2"/></a>
<sub>Authentic owner-supplied screenshot, 9 December 2026, 18:52:59 EET. Hostname masked; not a benchmark.</sub>
</div>

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed exclusively on the former Backup partition in its own APFS container, beside existing macOS Tahoe on the same physical drive. The R3 installation checks report that the other partitions were retained; the owner confirms the shared OpenCore boot environment. This is not a full-disk restore. A separate volume group inside an existing shared APFS container is still a distinct, unqualified installer target.

[Layout and evidence](core2/INSTALLATION-LAYOUT.md).


**9 December — Core 2:** physical boot on Q9300 and GTX 780 Ti without native AVX; 58/58 runtime checks under Tahoe. [Separate Core 2 dossier](core2/README.md).

![MBP9,1 achievements](images/project/milestone-20261209-en.svg)

**9 December — MBP9,1:** Safari Settings, Weather layers, icons/widgets, scoped Spotlight, wallpaper/camera detection and Xcode icons recovered in reported scope. [R6E checkpoint](build-e/CHECKPOINT-20261209-R6E.md) · [Sources and evidence](build-e/r6e-source/README.md).

![S3 / K1g](images/project/milestone-20261210-mbp91-en.svg)

**10 December 2026 — S3 scoped acceptance; K1g installed, not accepted.** S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED in the reported physical test. CMIO and the green camera indicator recovered; no Metal compiler, WindowServer or WallpaperAgent crash in the observed window. Finder Network reappeared without a dedicated patch. K1g installed, not accepted: dynamic Weather background missing at 17:15; GeForce compiler metadata blocker reported. Seven A1 manifests verified; R1 source payload still pending. USDZ remains blocked by the GT 650M Placement-heap hardware limitation; AirDrop, specific authentication/service checks and coherent recovery remain open. [Checkpoint](build-e/CHECKPOINT-20261210-S3-K1g.md).

**11 December — later owner observation (MBP9,1):** Weather is confirmed working in the observed scope: dynamic background, mini-map, full map and dynamic precipitation. AirDrop sending works; receiving remains open. The exact newer installed snapshot/runtime/recipe delta and its source/build/rollback evidence have not yet been received. This observation does not promote K1g or S4 to an accepted release. See the [current functional baselines](source-closure/ACTIVE-BASELINES.md).

<!-- GG:LATEST:END -->

<p align="center">
  <a href="images/mbp91/01-golden-gate-desktop-h264.webp"><img src="images/mbp91/01-golden-gate-desktop-h264.webp" width="90%" alt="Golden Gate running on a physical 2012 MacBook Pro" /></a>
  <br /><em>Golden Gate on a physical Intel Mac — earlier development, 20 November 2026.</em>
</p>

---

## Project vision

The original HAO project opened a remarkable possibility: running software designed for Apple Silicon on Intel computers. Golden Gate builds on that foundation, starting with a 2012 MacBook Pro that has both Intel and NVIDIA graphics.

My goal is not simply to make a newer macOS start on an older Mac. It is to develop a sustainable way to keep the computer useful as macOS changes, while preserving the original system as much as possible.

### The strategy: preserve macOS, adapt HAO

Earlier experiments were useful, but they showed how difficult future updates could become when compatibility fixes were spread across several components. Build E takes a different approach: keep the original macOS and OCLP files intact and concentrate the project's compatibility work within HAO. OpenCore remains the separate startup and hardware-support layer.

This is why the current work matters. The aim is to move toward a straightforward installation on a blank drive, independent HAO updates, and eventually macOS updates and upgrades that preserve the user's data.

![From earlier experiments to a clean update-oriented foundation](images/project/strategy-en.svg)

[Read the project strategy](governance/ARCHITECTURE.md)

## Development journey

![A–E development journey](images/project/build-journey-en.svg)

### Build A — The first desktop

The first objective was to bring Golden Gate to a real MacBook Pro with Intel hardware. After working through startup and initial setup, the computer reached the macOS desktop and could be restarted.

[Build A history](ISTORIC-A-B.en.md)

### Build B — Making the interface usable

The focus moved from simply starting the computer to using it. Progress was made with both graphics processors, external displays, Finder, the Dock, window controls and battery settings.

[Build B details](REGISTRU-TEHNIC-B.en.md)

### Build C — Turning the Mac into a development machine

The project reached a new milestone: the computer could compile software for Intel and Apple Silicon, including applications containing both versions. Development tools and MacPorts were tested. The Weather app gained its animated background and large interactive map.

[Build C details](build-c/README.md)

### Build D — Understanding the remaining compatibility problems

Research concentrated on graphics, system services and application compatibility. This stage produced important solutions and, just as importantly, showed why changing multiple layers of the system was not the right long-term approach.

[Development history and engineering records](build-e/CHRONOLOGY.md)

### Build E — A clean foundation for future updates

Development was restarted from original inputs, retaining the knowledge and proven solutions from earlier builds. The aim is to recover everyday functionality through HAO, without carrying forward modifications to original macOS or OCLP files.

**Major achievements in Build E**

- **A fresh foundation.** Reassembled the system from original inputs and preserved an independent reference for future testing.
- **A working desktop.** Recovered the login screen and desktop, and expanded the available storage on the test drive.
- **Improved graphics and persistent icons.** Restored application icons and menu-bar symbols, with the result confirmed after both a normal restart and a cold boot.

- **Control Center and weather indicator recovered.** The new HAO package boots on the MacBook; results are scoped, not full Weather app recovery.

<!-- GG:MILESTONES:APPEND -->

[Current Build E development dossier](build-e/README.md) · [Full development history](TECHNICAL-INDEX.md)

---

### 7 December — R3

HAO e0422273 updated with reconciled local repairs; 3E52E2F0 boot and scoped physical acceptance. [R3 evidence](build-e/CHECKPOINT-20261207-R3.md).

### 8 December — R4

Two physical boots. GPU buffer coherence, control orientation and Xcode building improved without replacing the runtime. [Dossier](build-e/CHECKPOINT-20261208-R4.md).

### 9 December — R6E

Cached Metal provider removes icon regression; removing WithObserver interposition recovers wallpaper and camera detection. Safari, Weather layers, Spotlight and Xcode icons accepted within scope. [Evidence](build-e/CHECKPOINT-20261209-R6E.md).

## Second platform — Core 2 Hackintosh

![Core 2 development journey](images/project/core2-journey-en.svg)

[Core 2 dossier](core2/README.md) · [Chronology](core2/CHRONOLOGY.md) · [Penryn sources](core2/SOURCE-STATUS.md).

**10 December — R122:** Wi-Fi recovered; earlier NTFS read-write witnessed. Safari navigation recovered through Metal precompilation (96/96 reported), JIT re-enabled, CoreWiFi/CoreSpotlight restored; C/C++/Objective-C reported working for x86_64, arm64 and universal output. Swift, DFG/FTL tier proof, camera, Weather, Find My, Terminal, post-update NTFS and complete recovery remain open. C2-L1/R6G prepared, not installed; raw R6 receipts pending. [Sources and evidence](core2/archive/source-review/R6-R122/README.md).

**10 December — R7 / R163:** R6G is reported installed and verified on Core 2. C2-L1 private qualification 18/0/1 is documented; R6G 14/0 is reported. The later R163 register records Swift Xcode build success after login; the 11 December recovery includes the original R6G apply/verification receipts; exact Swift Build inputs and remaining feature-specific evidence still require reconciliation. Camera image, AirDrop, Find My, dynamic Weather, DFG/FTL and recovery remain unqualified. R6H/C2-L3 is a candidate, not an installed release. [Recovered evidence](core2/archive/source-review/R6.2-R7-recovery/README.md).

**11 December — source reproducibility:** Swift Build Core2 tracked source verified 1,310/1,310 against upstream; historical MBP native build receipt identifies the same commit and seven resolved dependencies. NTFS R3 build/link and launchd template recovered from published source. ORIENT min/fam regenerated bit-identically. [Toolchain/NTFS audit](source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) · [ORIENT audit](source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json). Exact installed binary lineage and remaining physical receipts stay open.

**11 December — expanded MBP91 source intake:** [Review](source-closure/recovery-20261211-mbp91-r1-delta/README.md) · [Lowerer source audit](source-closure/recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Toolchain and receipt crosswalk](source-closure/recovery-20261211-mbp91-r1-delta/INTAKE.json). Five lowerer sources match historical embedded payload; binary reproduction reported, not independently verified. 78bee270 is the native Swift service SHA-256 prefix, not a commit.

## Photo gallery

These are real screenshots from the test MacBook Pro during earlier stages of development, not illustrations of future functionality.

<table>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="MacBook Pro with two active displays" /></a>
  <br /><strong>Internal and external displays</strong><br />Build A/B · November 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/05-intel-hd4000-internal-display.webp"><img src="images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Intel graphics on the internal display" /></a>
  <br /><strong>Intel graphics</strong><br />Build A/B · November 2026
</td>
</tr>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/03-wifi-connected.webp"><img src="images/mbp91/03-wifi-connected.webp" width="100%" alt="Wireless networking on the test Mac" /></a>
  <br /><strong>Wireless connection</strong><br />Build A/B · November 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/11-weather-working-build-c-20261125.webp"><img src="images/mbp91/11-weather-working-build-c-20261125.webp" width="100%" alt="Weather application and its interactive map" /></a>
  <br /><strong>Weather and interactive maps</strong><br />Build C · November 2026
</td>
</tr>
</table>

**[Explore the complete photo gallery](GALLERY.md)**

## Looking ahead

The immediate goal is a responsive, reliable desktop and normal everyday use. Beyond that lies the larger objective: an installer that works on a blank drive, compatibility improvements that can be updated independently, and a safe way to move to future macOS releases without losing personal files.

The project is still experimental. Installation across different Intel computers and native macOS upgrades have not yet been validated. Results are published as they are demonstrated, rather than presented as completed features in advance.

## Technical documentation

For developers and readers who want to understand how the system works, the full engineering records, test results, development history and remaining technical issues are available separately.

| Explore | Documentation |
|---|---|
| Current development | [Build E dossier](build-e/README.md) |
| Engineering history | [All technical dossiers and earlier builds](TECHNICAL-INDEX.md) |
| Detailed progress | [Technical issue register and progress chart](governance/ISSUES.md) |
| Future installation and updates | [Development roadmap](governance/ROADMAP.md) |
| Sources and attribution | [Research and credits](governance/EXTERNAL-RESEARCH.md) |

---

<div align="center">

**Golden Gate — built on HAO, developed to evolve.**

Independent experimental research by StefanAlMare. Not affiliated with Apple. No proprietary Apple software, installers or disk images are redistributed.

</div>


---
Complete previous homepage preserved: [2026-12-05](https://github.com/StefanAlMare/GoldenGate-HAO/blob/6fdefe056a8e47332669ed74200aba6c1d4d7df4/README.md).
