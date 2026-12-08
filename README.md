<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="100%" alt="Golden Gate — HAO. A new future for Intel Macs" />

**A hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao-patcher).**

[Română](README.ro.md) · [Source code & evidence](golden-gate/build-e/r4-source/README.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md) · [Universal installer](golden-gate/installer/README.md)

**macOS 27.2.1 · Physical Intel development · 8 December 2026**

</div>

I started Golden Gate to make newer macOS software useful on real Intel computers — not just to make it boot. The goal is a modular compatibility layer that can evolve independently, preserve native functionality and support future installation and updates.

<!-- GG:LATEST:START -->
## The latest milestone — 8 December 2026

<img src="golden-gate/images/project/milestone-20261208-en.svg" width="100%" alt="Stable NVIDIA graphics, corrected interface, storage access and Xcode compilation" />

| Graphics and interface | Storage and development |
|:--|:--|
| **NVIDIA flicker repaired.** Stable transparent surfaces and white-outline removal, confirmed on the reference GeForce GT 650M, including a direct external monitor. | **EFI, FAT32 and exFAT mounting recovered.** Original drivers, with integration of lythka’s FAT/exFAT work. |
| **Correct interface orientation.** Brightness and sound sliders, function-key overlays and menu-bar icons now behave correctly. | **NTFS read-write.** macFUSE 5.5.0 through OpenCore/EFI, ntfs-3g and automatic mounting of BOOTCAMP. |
| **A persistent desktop.** The new milestone starts, logs in and restarts successfully; Dock, Finder and Control Center retain the observed functionality. | **Xcode project compilation recovered.** Command-B completes using the Intel build service, with the established development-tool foundation retained. |

**Communication:** phone calls through iPhone work, as confirmed by the owner. FaceTime video remains limited by the current HEVC path. AirDrop and Safari Settings remain under development; Weather’s large map is stable in the observed scenario, but switching map layers still needs repair.

[Read the physical checkpoint](golden-gate/build-e/CHECKPOINT-20261208-R4.md) · [Original source delta, reproducibility guide and test records](golden-gate/build-e/r4-source/README.md) · [Remaining work](golden-gate/governance/ISSUES.md)
<!-- GG:LATEST:END -->

## First reference machine: a real Mac

<table>
<tr><td width="43%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Earlier physical Golden Gate desktop on the 2012 MacBook Pro" /></a><br/><sub>Authentic earlier screenshot, 20 November 2026. Not an image of the latest milestone.</sub></td><td valign="top"><h3>MacBook Pro (15-inch, Mid 2012)</h3><strong>MacBookPro9,1</strong><br/>Intel Core i7 · Intel HD 4000 · NVIDIA GeForce GT 650M · Dual graphics / GMUX<br/><br/>The first physical reference profile for Golden Gate. The current development system has completed two successful boots with the latest compatibility changes.<br/><br/><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.md">Reference machine and evidence →</a><br/><a href="golden-gate/PROJECT-JOURNEY.md">Development journey and gallery →</a></td></tr>
</table>

Other genuine Intel Macs and Hackintosh configurations will follow through measured hardware-based qualification, not assumptions of universal support.

## Our strategy: preserve, adapt, evolve

<img src="golden-gate/images/project/strategy-en.svg" width="100%" alt="Preserve original system components, adapt HAO and evolve through one lifecycle" />

**Preserve the originals.** Keep genuine macOS, OpenCore Legacy Patcher and PatcherSupportPkg inputs intact. **Adapt through HAO.** Prefer systemic, reusable repairs selected by actual hardware and compatibility requirements. **Keep EFI separate.** OpenCore remains the separately authorized startup and hardware layer. **Evolve safely.** Use one reversible lifecycle for installation, updates, verification and repair; rebuild only what has actually changed.

## The universal installer project

The next major objective is a bootable USB installer for real Intel Macs and Hackintosh systems, using common compatibility recipes and hardware-specific profiles. It will assemble a fresh system directly on an authorized destination, including a separate APFS volume group beside an existing Tahoe installation, rather than clone a finished experimental disk.

```mermaid
flowchart LR
    A[Discover actual hardware] --> B[Select common repairs and hardware profile]
    B --> C[Assemble authorized APFS target]
    C --> D[Verify before first boot]
    D --> E[Independent HAO updates and recovery]
```

The long-term goal is macOS updates and upgrades with personal data preserved. The universal installer and native macOS update path are **development objectives, not released features**.

[Installer project](golden-gate/installer/README.md) · [Architecture](golden-gate/governance/ARCHITECTURE.md) · [Development roadmap](golden-gate/governance/ROADMAP.md)

## Explore, reproduce and contribute

| Start here | What you will find |
|:--|:--|
| [Latest sources and evidence](golden-gate/build-e/r4-source/README.md) | Reviewed source files, exact dependency references, test records and integrity verification |
| [Earlier source foundation](golden-gate/build-e/r3-source/README.md) | Original core patch series and retained source modules |
| [Hardware catalog](golden-gate/hardware-profiles/README.md) | Genuine Macs, Hackintosh profiles and evidence-based compatibility research |
| [Project journey](golden-gate/PROJECT-JOURNEY.md) | From first boot to a more usable desktop and development machine |
| [Technical index](golden-gate/TECHNICAL-INDEX.md) | Engineering records, build details, patch and issue registers |

The source collection is published for study, comparison and development. Its verification tools do not install macOS; complete rebuild and deployment gaps are explicitly documented. Do not run historical scripts against an arbitrary disk or use someone else’s EFI.

## People and contributions

<table>
<tr><td width="50%" valign="top"><h3><a href="https://github.com/lythka/hao-patcher">lythka — original HAO</a></h3>The original project and foundation, including the FAT/exFAT research used in this milestone.</td><td valign="top"><h3><a href="https://github.com/StefanAlMare">StefanAlMare — Golden Gate</a></h3>Project creator and owner: strategy, decisions and physical hardware testing.</td></tr>
<tr><td valign="top"><h3>ChatGPT · OpenAI</h3>AI project coordination, technical audit, documentation and architecture.</td><td valign="top"><h3>Claude · Anthropic</h3>AI implementation and engineering, with earlier assistance from Codex (OpenAI).</td></tr>
</table>

**Open-source foundations:** [OpenCore](https://github.com/acidanthera/OpenCorePkg) · [OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher) · [macFUSE](https://github.com/macfuse/macfuse) · NTFS-3G · MacPorts · Swift Build.

**Independent research:** KGP, Moon Tran / moony-agent, Henrique, Trung Kiên, Tarek Wasfy, JulioNectar, cook0001, laobamac and other contributors credited in the [research register](golden-gate/governance/EXTERNAL-RESEARCH.md). Acknowledgement distinguishes original work, adopted contributions and research references; it does not imply code import or endorsement. See [notices and licenses](golden-gate/LEGAL.md).

---
<div align="center">
<strong>Golden Gate — built on HAO, developed to evolve.</strong><br/>
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, disk images or personal EFI are distributed.</sub>
</div>
