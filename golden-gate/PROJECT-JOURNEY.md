[Back to project](../README.md) · [Hardware catalog](hardware-profiles/README.md)

<div align="center">

# GOLDEN GATE — HAO

### A new future for Intel Macs

Bringing newer macOS software to Intel computers, with a clear goal: a system that can continue to evolve.

**Current stage: Build E / R3 · macOS 27.2.1 · Experimental development**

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

**Physical first boot and scoped acceptance on MacBookPro9,1 (2012).** macOS 27.2.1 / 26B131, Intel HD 4000 + NVIDIA GT 650M, HAO e0422273 with reconciled Golden Gate repairs.

| Working in the reported R3 tests | Still to qualify |
|---|---|
| Menu bar icons, Control Center controls | Slider/icon orientation, NVIDIA transparency/flicker |
| Dock indicators and Cmd+Tab (16/16) | Weather large-map layer changes, Safari Settings |
| Weather animated background and mini-map | EFI/FAT/exFAT/NTFS, Wi-Fi auto-join/wake |
| Share menu, camera preview without display reset | CMIO service, FaceTime calls, distinct sharingd crash |
| xcrun, genuine ARM64 LTO, CLT Python | Xcode Cmd+B / SwiftPM, second boot and recovery |
| Independent HAO update, 958 AOT v10 caches regenerated | USB installer / APFS coexistence and native OTA |

**51 PASS / 2 FAIL / 4 INFO** (both failures attributed to test-script errors; corrected rerun pending). **16 local active interventions**, 3 uninstalled candidates at 16:35; 69 canonical tracked entries, 17 scoped physical closures, not a compatibility percentage. OCLP, PSP, EFI and Cryptex unchanged in the reported R3 transaction.

**R3 source publication:** the reviewed export is now available in the repository: original five-patch HAO series, modules, interface data, definitions, build/integration scripts, and sanitized acceptance receipts, mapped to all 16 active interventions. 300/300 original file hashes passed; offline base/core/full tree digests match. The exact lowerer source and some rebuild/dependency evidence remain open. No installer or new physical acceptance is claimed.

[Full R3 checkpoint](build-e/CHECKPOINT-20261207-R3.md) · [R3 original sources and evidence](build-e/r3-source/README.md) · [What is still open](governance/ISSUES.md)

![R3 register](images/project/progress-en.svg)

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

![The five main stages of Golden Gate development](images/project/timeline-en.svg)

### Build A — The first desktop

The first objective was to bring Golden Gate to a real MacBook Pro with Intel hardware. After working through startup and initial setup, the computer reached the macOS desktop and could be restarted.

[Build A history](ISTORIC-A-B.md)

### Build B — Making the interface usable

The focus moved from simply starting the computer to using it. Progress was made with both graphics processors, external displays, Finder, the Dock, window controls and battery settings.

[Build B details](REGISTRU-TEHNIC-B.md)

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
