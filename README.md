<div align="center">

# GOLDEN GATE — HAO

### macOS compatibility on Intel, built to evolve

Independent development of [lythka's HAO](https://github.com/lythka/hao-patcher) — from MacBookPro9,1 toward universal Intel compatibility.

**ENGLISH** &nbsp; | &nbsp; [**ROMÂNĂ**](README.ro.md)

![Build E](https://img.shields.io/badge/BUILD-E%20%2F%20K1c-247a5a?style=flat-square) ![macOS](https://img.shields.io/badge/macOS-27.2.1%20%2F%2026B131-315d85?style=flat-square) ![Installer](https://img.shields.io/badge/INSTALLER-NOT_VALIDATED-b77d31?style=flat-square) ![Update](https://img.shields.io/badge/OTA-NOT_VALIDATED-b77d31?style=flat-square)

**Public checkpoint: 5 December 2026 · 05:25 EET**

[**Current status**](#current-status) · [**Project philosophy**](#project-philosophy) · [**Builds A–E**](#builds-ae) · [**Chronology**](#development-chronology) · [**Issue register**](#living-issue-register) · [**Gallery**](#photo-gallery) · [**Technical dossiers**](#technical-dossiers) · [**Credits**](#people-contributors-and-acknowledgements)

</div>

## Current status

**Build E / K1c is the active development reference.** On MacBookPro9,1 (15-inch, Mid 2012, Ivy Bridge, Intel HD 4000 + NVIDIA GeForce GT 650M, GMUX), the system boots with an image and reaches the desktop. After the K1/K1b regression, the HAO GPU-initialization-order correction restored icons, with persistence through normal restart and cold boot. The K1c intervention changed a single HAO library, with no reported direct changes to original macOS, OCLP/PSP or EFI within that transaction.

| Milestone | Reported result | Remaining limit |
|---|---|---|
| Boot and login | ✅ Image and desktop; K1c restart and cold boot | SecurityAgent and extended stability |
| SSD capacity | ✅ APFS 51.3 → 255.85 GB | Installer automation |
| Binary Archive | ✅ g2: 84/84 isolated tests; IconServicesAgent stable within reported scope; g2 retained | Not certification of all Metal archives |
| Intel + NVIDIA graphics | ✅ K1c: Intel 4/4 in both load orders, NVIDIA 4/4; glyphs 341/417 alpha pixels | Scoped oracle, not complete Metal coverage |
| Desktop | ✅ Finder, Dock, Applications, Settings and wireless glyphs persist through restart and cold boot, owner confirmed | Fresh-icon/service-relaunch tests not run; Control Center, Wi-Fi accuracy and long-run stability |
| Update and upgrade | ◇ Common HAO strategy and GG-I07 prototype | No physically validated macOS OTA or upgrade |

**NOW — GG-ISSUE-25: Control Center.** Preserve K1c; investigate the reported `swift_setAtWritableKeyPath` SIGSEGV, beginning with runtime/interface/thunk/ABI/AOT coherence. Individual causal validation of the R4 Boolean fix remains open.

[Build E physical dossier](golden-gate/build-e/README.md) · [K1c icon-persistence technical dossier](golden-gate/build-e/ICON-PERSISTENCE-K1c.md) · [Detailed register](golden-gate/governance/ISSUES.md)

> K1c results are based on the executor handover and the owner's 05:25 physical acceptance. Raw receipts and the new screenshot are not published. EFI changed separately outside the HAO interventions; no claim of EFI identity across the whole interval is made. This is not an independent full-disk audit or universal compatibility claim.

---

## Project philosophy

**The goal is not only to boot Golden Gate today, but to update and evolve the system tomorrow.**

![Build D to E strategy](golden-gate/images/project/strategy-en.svg)

Build D demonstrated useful functionality through experiments across multiple layers, including HAO, macOS and OCLP/PSP components (the documented PSP 3802 example). Build E recovers those achievements from original inputs rather than reinstating the entire D modification set. The complete D and E feature matrices are not assumed identical.

- **Original macOS, OCLP and PSP:** protected inputs and payloads; no direct edits of original files in the current E workstream.
- **HAO:** the sole routinely maintained software compatibility variable. Repair common boundaries rather than patching each application. One major modular package with reconciled recipes, dependencies and rollback.
- **OpenCore/EFI:** separate owner-controlled hardware foundation. Preserve native semantics, security checks and recovery.
- **Updates:** one GG-I01/GG-I07 engine for installation, verification, repair, HAO updates and eventually macOS updates/upgrades with Data preserved. Regenerate only affected derived artifacts and retire demonstrated redundant fixes.

This is a system-level compatibility strategy, not a claim that the HAO disk is a stock Apple installation or that OTA already works.

[GG-ARCH-2.3 + E0 + 5 December addendum](golden-gate/governance/ARCHITECTURE.md) · [Roadmap](golden-gate/governance/ROADMAP.md)

---

## Builds A–E

![Build A–E evolution](golden-gate/images/project/timeline-en.svg)

| Build | Documented period | Main achievement |
|---|---|---|
| **[A](golden-gate/ISTORIC-A-B.md)** | 17–19 Nov 2026 | First Intel boot: hardware profile, Intel kernel foundation, HAO and initial external SSD; Setup Assistant and desktop recovered after the NTFS/exFAT automount workaround. |
| **[B](golden-gate/REGISTRU-TEHNIC-B.md)** | 19–20 Nov 2026 | Dual-GPU operation and direct display switching observed. Historical Finder, Dock, window-dragging and Battery fixes; 16/16 NVIDIA pixels in the simple Metal witness. |
| **[C](golden-gate/build-c/README.md)** | 21–25 Nov 2026 | 77 hardlinks recovered; Clang, LTO, Xcode CLI and MacPorts work in tested scope. Weather animation and main map recovered; mini-map incomplete. |
| **[D](golden-gate/build-e/CHRONOLOGY.md)** | 30 Nov–1 Dec 2026 | Kepler framebuffer, DestinationRead, AIR and Swift/Metal ABI research; important controlled rendering results, but modifications across HAO and protected-input layers made maintenance harder. |
| **[E](golden-gate/build-e/README.md)** | 2–5 Dec 2026 | Clean-input E0, recovered login image, APFS expansion, g2 archive fix and persistent K1c desktop recovery. Systemic HAO adaptation is the ongoing development direction. |

Earlier builds remain research and regression references, not packages to copy automatically over E.

## Development chronology

From hardware adaptation through the E/K1c checkpoint. Explicit times are Romanian local time; failed attempts are retained to avoid repeating them.

| Date | Milestone | Result |
|---|---|---|
| **17–18 Nov 2026** | **Hardware adaptation** | 9,1 target, Intel/NVIDIA/GMUX and OCLP configuration; OpenCore EFI validated |
| **17–18 Nov** | **Source and runtime work** | Golden Gate plus Tahoe donors, HAO build, 963 ARM-only program stubs, graphics assets and Intel kernel collections |
| **18 Nov** | **Image A** | 80 GiB APFS image built, written and fully read back from USB with matching SHA256; GPT/APFS expanded to the external SSD |
| **19 Nov** | **First desktop** | After investigating automount issues, Setup Assistant, account creation, desktop and login after restart succeeded |
| **19 Nov** | **GPU proof** | Internal panel identified on HD 4000; NVIDIA Metal 4 × 4 clear/readback passed **16/16 pixels** |
| **20 Nov** | **Image B / Stage 1 close** | Two Kepler ImageIO/CMPhoto overrides removed (**38 → 36** hardware operations); focused Finder, Dock, window and Battery fixes verified |
| 2026-11-21–25 | C | 77 compressed hard links recovered; 84/84 System + 3/3 Data staging verified historically. Clang/linker/LTO, x86_64/ARM64/Universal 2, Xcode CLI and 15/173 MacPorts evidence. Weather stable, animation and large map; mini-map and some menu-bar functions remained open. |
| 2026-11-30–12-01 | D / R12–R14 | Kepler attachment/DestinationRead and AIR research; controlled render oracle. D-era experimentation included modifications across layers (including PSP 3802). Useful algorithmic evidence retained, not the historical modified payload. |
| 2026-12-01 | GG-I07 RT2 | 20/20 synthetic runtime reconciliation reported; no physical update or recovery certification. |
| 2026-12-02 | E0 / strategy | Reassemble from original inputs, preserve E0 and C/D independently. GG-ARCH-2.3: HAO and separately controlled OpenCore/EFI; original OCLP/PSP, original macOS as protected inputs. New goal: system-level HAO compatibility and updates. |
| 2026-12-03 | E / login and Metal | R4R1 recovered login image via descriptor conversion. R5 premature global activation regressed boot; R5R1 corrected demand activation. Archive R6 was attempted then deliberately retired through R7/R7R1. Later native-cache/identity experiments had unresolved provenance/boot limitations; not automatically reactivated. |
| 2026-12-04, morning/afternoon | E / witnesses | Desktop B3A1398D…; graphic diagnostics separated generic icons, SwiftUI invisible glyphs, repeated service crashes and CPU pressure. Kepler controlled A/B recovered 4/4 attachments and glyphs; early activation mattered, late activation failed. Intel control measured separately. No proof all ControlCenter requests share the same cause. |
| 2026-12-04, 18:57 EET | TAKEOVER-FINAL | Claude reported read-only takeover inventory of 778 patch-related entries, confirmed R2 definitions after reboot, reconciled overwritten delivery script and identified missing evidence. No general inventory of every large file required. |
| 2026-12-04, 19:40 EET | GG-ICON-XPC-R3 | 30,718 listener rejections in 93 seconds reported for the user agent; native client also affected. __ISProcessIsRoot narrow return candidate; no physical causal proof. Earlier incomplete R1 capture invalidated as root-cause evidence. |
| 2026-12-04, before 22:20 EET | APFS / GG-ICON-XPC-R4 | Container expansion 51.3 → 255.85 GB after GPT geometry correction, preserving partition identity; integrity PASS, later boot confirmed. Definitions v2 applied; zero rejections did not prove Boolean repair while IconServicesAgent crashed in Metal. |
| 2026-12-04, 22:39 EET | GG-METAL-ARCHIVE-R1 | Both GPUs reproduced Target device architecture is nil in sliceIDForDevice with Apple-GPU-only archives. Identified actual cached adapter; not a missing disk-file problem. |
| 2026-12-04, 23:16 EET | GG-METAL-ARCHIVE-R2.1 | Compiled scoped initializer/factory guard; isolated Intel and NVIDIA tests pass. Old loadFromURL route excluded because of double-release SIGSEGV. Prefer demand identity route for physical trial, no cache rebuild. |
| 2026-12-05, 00:33–00:47 EET | g2 / GG-METAL-ARCHIVE-R3 | 84/84 isolated tests reported before application. Intermediate snapshot/Preboot finalization failed initially; completed at 00:47 without deleting historical snapshots. Boot checkpoint 8020E1F3…; no changes to protected original inputs or Cryptex reported. |
| 2026-12-05, 01:10–01:40 EET | g2 physical | User agent stable after previous repeated crashes; no sliceIDForDevice crash in reported boot, Dock functional but icons still blank. 454 RenderBox precondition and 447 compiler messages over the reported 60-min scope; residual pipeline reason private, not attributed to the guard as a whole. |
| 2026-12-05, 01:49 EET onward | GG-METAL-KEPLER-R1 / K1 | Build PASS, preflight/application PASS reported; snapshot 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A, g2 rollback preserved. Three HAO files changed, original components left untouched per receipt. |
| 2026-12-05, 02:11 EET | K1 physical oracle | Repeatable NVIDIA 4/4, 341/417 pixels; g2/kill-switch control 0/4. Intel 0/4 pre-existing on this oracle; Binary Archive behavior unchanged. No general Intel failure/pass conclusion from this test. |
| 2026-12-05, by 02:40 EET | Desktop milestone / next action | Owner-confirmed Finder, Dock, Applications, Settings, menu-bar and desktop widget imagery; Bluetooth/Wi-Fi visible, hot corners work. Control Center still fails, Wi-Fi icon incorrect, SecurityAgent separate. Next task GG-CONTROLCENTER-R1; public issue register and update-oriented strategy checkpoint. |
| 2026-12-05, after K1 restart | GG-ICON-PERSISTENCE-R1 / K1, K1b | K1 arming refused with Intel class already loaded (result=6); K1b removed the refusal but restored the Intel methods changed by the D lowerer, leaving Intel oracle 0/4. Blank images entered the caches. |
| 2026-12-05, 04:16–04:22 EET | K1c | Corrected driver initialization order and retained Intel lowering hooks; only libGGKeplerFramebuffer.dylib changed in the reported application. Intel 4/4 in both orders, NVIDIA 4/4, glyphs 341/417; g2 unchanged. Snapshot 71BD809E… |
| 2026-12-05, 04:50–05:25 EET | Icon persistence / owner acceptance | One cleanup of prior invalid icon/Dock cache artifacts; normal restart and cold boot PASS without further resets. Owner closes GG-ICON-PERSISTENCE-R1 at 05:25. Fresh-icon and service-relaunch tests not executed. Control Center Swift key-path crash is next. |

[Build E chronology dossier](golden-gate/build-e/CHRONOLOGY.md) · [Full Build C chronology](golden-gate/build-c/CHRONOLOGY.md) · [A/B history](golden-gate/ISTORIC-A-B.md)

---

## Photo gallery

Authentic dated screenshots from MacBookPro9,1 — not generated images and not screenshots of upstream's MacBookPro9,2.

<table>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="A/B desktop" /></a><br /><strong>A/B · 20 November</strong><br />Desktop and reported H.264</td>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="NVIDIA and two displays" /></a><br /><strong>A/B · 20 November</strong><br />NVIDIA, both displays</td>
</tr>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp"><img src="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Intel HD 4000" /></a><br /><strong>A/B · 20 November</strong><br />Intel HD 4000, internal display</td>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/mbp91/11-weather-working-build-c-20261125.webp"><img src="golden-gate/images/mbp91/11-weather-working-build-c-20261125.webp" width="100%" alt="Weather working on Build C" /></a><br /><strong>Build C · 25 November</strong><br />Weather, forecasts and main map</td>
</tr>
</table>

**[View all 11 authentic screenshots](golden-gate/GALLERY.md)** · The new Build E/K1c screenshot will be added when supplied. The historical screenshots above are not presented as E evidence.

---

## Living issue register

![Status of the 50 tracked entries](golden-gate/images/project/progress-en.svg)

43 main entries and 7 subissues. **7 scoped closures**, 31 active or partial items, 8 historical achievements to recheck on E, and 4 planned objectives. This is not a macOS-completion percentage. K1/K1b regression and K1c re-closure of 07/23A are recorded in the chronology. The full checklist is displayed directly below with stable IDs: strike through only what is confirmed, and reopen the same ID on regression.

### Resolved on the current configuration

| ID | Resolved issue | Scoped evidence |
|---|---|---|
| GG-ISSUE-01 | ~~Black screen before login~~ | ✅ Boot with image, normal restart and cold boot on K1c. |
| GG-ISSUE-04 | ~~Restored APFS container too small~~ | ✅ 51.3 → 255.85 GB; integrity and subsequent boot. |
| GG-ISSUE-07 | ~~Generic or missing Finder/application icons~~ | ✅ Owner-confirmed restart and cold-boot persistence, no further cache resets. |
| GG-ISSUE-14A | ~~Kepler lowering: isolated attachment and glyph oracle~~ | ✅ K1c oracle: Intel 4/4 in both orders, NVIDIA 4/4. |
| GG-ISSUE-16A | ~~Binary Archive sliceIDForDevice abort~~ | ✅ User IconServicesAgent stabilized; no recurrence in reported boot window. |
| GG-ISSUE-23A | ~~Missing Wi-Fi / Bluetooth glyph visibility~~ | ✅ Persistent glyph visibility on K1c; Wi-Fi accuracy remains open. |
| GG-ISSUE-33A | ~~Missing desktop widget images~~ | ✅ Scoped widget imagery recovery on K1; Photos remains open under 33. |

### Remaining issues — development order

P0: boot/recovery · P1: desktop · P2A: Metal/GPU · P2B: Swift/ABI · P3: visible functions · P4: compatibility/lifecycle. A boot regression preempts other work.

| ID · Priority | Issue / objective | Status |
|---|---|---|
| GG-ISSUE-02 · P0 | Login loop / SecurityAgent / Setup Assistant | ◐ Partial |
| GG-ISSUE-02A · P0 | SecurityAgent failures | ○ Open |
| GG-ISSUE-03 · P0 | WindowServer instability | ◐ Partial |
| GG-ISSUE-05 · P0 | Failed or redundant repair residue | ◐ Partial |
| GG-ISSUE-06 · P0 | Runtime, definitions and cache provenance | ◐ Partial |
| GG-ISSUE-07A · P1 | IconServices narrow Boolean return | △ Unverified |
| GG-ISSUE-08 · P1 | Finder responsiveness / busy cursor | ◐ Partial |
| GG-ISSUE-09 · P1 | Dock auto-reveal failure | ◐ Partial |
| GG-ISSUE-11 · P1 | Dock running-application indicator | ○ Open |
| GG-ISSUE-12 · P1 | Dock and dock.extra crashes | ◐ Partial |
| GG-ISSUE-14 · P2A | Metal/framebuffer lifecycle and DestinationRead | ◐ Partial |
| GG-ISSUE-15 · P2A | AIR and shader compilation compatibility | ◐ Partial |
| GG-ISSUE-16 · P2A | Metal descriptor ABI and archive compatibility | ◐ Partial |
| GG-ISSUE-16B · P2A | Shared HAO graphics provider activation | ◐ Partial |
| GG-ISSUE-17 · P2A | NVIDIA transparency / visual artifacts | ○ Open |
| GG-ISSUE-18 · P2A | GMUX switching and flicker | ◐ Partial |
| GG-ISSUE-19 · P2A | Thunderbolt HDMI hub hot-unplug blackout | ○ Open |
| GG-ISSUE-20 · P2B | Swift ABI: Optional, metadata, witnesses, callbacks | ◐ Partial |
| GG-ISSUE-21 · P2B | CPU overhead / HAO latency | ○ Open |
| GG-ISSUE-22 · P2B | Background service failures | ○ Open |
| GG-ISSUE-23 · P3 | Wi-Fi / Bluetooth menu-bar symbols | ◐ Partial |
| GG-ISSUE-25 · P3 | **Control Center failure** | ▶ In progress |
| GG-ISSUE-28 · P3 | Weather overview mini-map | ○ Open |
| GG-ISSUE-30 · P3 | Battery history charts and indicator accuracy | ○ Open |
| GG-ISSUE-31 · P3 | Wi-Fi auto-join at login | ○ Open |
| GG-ISSUE-32 · P3 | Wi-Fi reconnection after wake | ○ Open |
| GG-ISSUE-33 · P3 | Widgets and system-extension crashes | ◐ Partial |
| GG-ISSUE-34 · P4 | NTFS / exFAT mounting and boot interaction | ○ Open |
| GG-ISSUE-36 · P4 | Xcode GUI / First Launch | ◐ Partial |
| GG-ISSUE-37 · P4 | Xcode Simulator / CoreSimulatorService | ○ Open |
| GG-ISSUE-40 · P4 | Independent HAO update | ◐ Partial |

### Historical achievements — do not reinvent them

These fixes were demonstrated on earlier builds. Reuse their solutions and evidence; recheck functionality on E where necessary instead of automatically marking them resolved on the current configuration.

| ID · Priority | Issue / objective | Status |
|---|---|---|
| GG-ISSUE-10 · P1 | Dock labels and magnification | ↺ Historical PASS |
| GG-ISSUE-13 · P1 | Window dragging / false Option key state | ↺ Historical PASS |
| GG-ISSUE-24 · P3 | Battery / speaker icon orientation | ↺ Historical PASS |
| GG-ISSUE-26 · P3 | Weather launch crash | ↺ Historical PASS |
| GG-ISSUE-27 · P3 | Weather animation and main map | ↺ Historical PASS |
| GG-ISSUE-29 · P3 | Battery preferences crash | ↺ Historical PASS |
| GG-ISSUE-35 · P4 | CLT, Clang, linker and LTO | ↺ Historical PASS |
| GG-ISSUE-38 · P4 | MacPorts compatibility | ↺ Historical PASS |

### Development and distribution objectives

| ID · Priority | Issue / objective | Status |
|---|---|---|
| GG-ISSUE-39 · P4 | Universal installer / post-restore APFS expansion | ◇ Planned |
| GG-ISSUE-41 · P4 | Native macOS Software Update / OTA / upgrades | ◇ Planned |
| GG-ISSUE-42 · P4 | Dynamic reconciliation of cache families | ◇ Planned |
| GG-ISSUE-43 · P4 | Restore highest feasible security posture | ◇ Planned |

[Detailed register with evidence and dependencies](golden-gate/governance/ISSUES.md) · [Structured register](golden-gate/governance/ISSUES.json)

---

## What comes next

1. **Control Center:** the reported Swift key-path crash; first reconcile HAO interface and thunk compatibility, without losing K1c.
2. **Complete interface:** reassess Dock, windows, widgets, Weather and Battery after shared repairs; validate each issue separately.
3. **Hardware and services:** correct Wi-Fi state, auto-join and wake, GMUX/HDMI, storage, stability and performance.
4. **Lifecycle:** modular HAO consolidation, blank-SSD installer (including dynamic APFS expansion), independent HAO update, then macOS updates/upgrades with Data preserved and demonstrated rollback.

No future build should be excluded solely because of an old UUID, hash or historical identifier. Reconcile real capabilities and dependencies. Avoid full rebuilds or audits when relevant inputs have not changed.

## Technical dossiers

The front page shows project evolution and status. ABI details, hashes, inventories, commands, snapshots, tests and rollback criteria are in the dossiers below.

| Document | Contents |
|---|---|
| [A/B engineering](golden-gate/ENGINEERING.md) | Hardware, first boot and native service boundaries |
| [A/B chronology and repair ledger](golden-gate/ISTORIC-A-B.md) | [Repair ledger](golden-gate/REGISTRU-TEHNIC-B.md) · original attempts and measurements |
| [Build C dossier](golden-gate/build-c/README.md) | Clang, Xcode, LTO, MacPorts, Weather, APFS |
| [Build E dossier](golden-gate/build-e/README.md) | Current milestone, active HAO lineage, evidence scope and recovery |
| [K1c icon-persistence dossier](golden-gate/build-e/ICON-PERSISTENCE-K1c.md) | K1/K1b cause, dual-GPU initialization, HAO recipe and restart/cold-boot evidence |
| [Detailed E chronology](golden-gate/build-e/CHRONOLOGY.md) | Dated interventions, failed attempts, tests and milestones |
| [Detailed issue register](golden-gate/governance/ISSUES.md) | Evidence and dependencies per issue; [structured JSON](golden-gate/governance/ISSUES.json) |
| [Architecture contract](golden-gate/governance/ARCHITECTURE.md) | GG-ARCH-2.3 / E0 / 5 Dec addendum |
| [Roadmap](golden-gate/governance/ROADMAP.md) | Installer, update, upgrade and acceptance gates |
| [Agent instructions](AGENTS.md) | Coordination, source history, validation and rollback |
| [Handover template](golden-gate/governance/HANDOVER.md) | Receipts, issue deltas and cleanup |
| [RT2 runtime reconciliation](golden-gate/milestones/gg-i07/rt2-reconcile-v1/MILESTONE.md) | 20/20 synthetic prototype tests, physical update still open |
| [External research and credits](golden-gate/governance/EXTERNAL-RESEARCH.md) | Source revisions, provenance and license gates |
| [Original construction archive](golden-gate/etape-a/INDEX.md) | Historical scripts and construction records |
| [Previous detailed front page](golden-gate/HISTORICAL-OVERVIEW.md) | Archived presentation retained without data loss |

## People, contributors and acknowledgements

**Project ownership and attribution — updated 5 December 2026.** This is an individual project by StefanAlMare, with AI-assisted engineering and independent upstream/external research. The AI roles below describe assistance, not additional human maintainers or ownership.

| Dated record | Person or tool | Role / contribution |
|---|---|---|
| 15 Nov 2026 onward | [lythka / HAO contributors](https://github.com/lythka/hao-patcher) | **Original upstream foundation used:** HAO patcher, [runtime](https://github.com/lythka/hao-runtime), [assets](https://github.com/lythka/hao-assets), Intel execution and compatibility infrastructure. Original attribution and licenses retained. |
| 17 Nov 2026 onward | [**StefanAlMare**](https://github.com/StefanAlMare) | **Project creator and owner:** independent adaptation, strategy, decisions, hardware validation and acceptance; authorship of the project's original repairs. |
| November 2026 (A–D historical work) | [Dortania / OCLP](https://github.com/dortania/OpenCore-Legacy-Patcher) and [Acidanthera / OpenCore](https://github.com/acidanthera/OpenCorePkg) | **Upstream components used:** legacy hardware support and boot infrastructure. Their own notices and terms remain applicable. |
| November 2026 | Codex (OpenAI) | Earlier AI implementation and engineering assistance. |
| 4 Dec 2026 onward | **ChatGPT (OpenAI) — AI project coordinator** | Architecture, technical strategy, task prioritization, external/upstream research synthesis, evidence review, acceptance guidance and project documentation. |
| 4 Dec 2026 onward | **Claude (Anthropic) — AI implementation engineer** | Scoped technical research, source implementation, compilation, diagnostic tests and delivery receipts; physical application/acceptance stays with the owner. |

### Independent research consulted or used as technical inspiration

| Documented review | Author / source | Specific contribution and attribution |
|---|---|---|
| 24–30 Nov 2026 | [henriquejsza / Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c) | Iris Xe and no-root Intel assembly, mount paths and KC provenance; reference/candidate, not a local code-import claim. |
| 29–30 Nov; 5 Dec 2026 | [KGP / HAO-X299](https://github.com/kgp-macPro/HAO-X299) | X299-specific compatibility and independent evidence; [5 Dec report](https://github.com/kgp-macPro/HAO-X299/blob/555ffe724b5c8e1fdcd9ba657d7263d6b3fafcab/docs/DECEMBER-5-BREAKTHROUGH.md) motivates Control Center interface/thunk reconciliation. KGP retains attribution to StefanAlMare for the original MBP91 desktop/APFS fixes. |
| 1–4 Dec 2026 | [Moon Tran / macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) | Swift Optional ABI, Metal/AIR/framebuffer and Polaris findings consulted for differential diagnostics; no AMD payload transplant or new code import asserted. |
| 2 Dec 2026 | [Trung Kiên / GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) | Independent Metal/QuartzCore reflection and differential ABI/rendering harness; methodological reference. |
| 2–4 Dec 2026 | [Tarek Wasfy / Intel-Hao-Xcode27](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) | Swift metadata packs, embedding and XPC/toolchain compatibility; examined for future HAO reconciliation, not represented as incorporated code. |
| 3–4 Dec 2026 | [JulioNectar / XPS13Plus Iris Xe](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) | Metal private descriptor ABI and native compiler/plugin-boundary research; reference for diagnosis, no Iris Xe patch import. |

[Detailed dated research/provenance record](golden-gate/governance/EXTERNAL-RESEARCH.md) · [Third-party notices and licenses](NOTICE.md). Research acknowledgement does not imply code import, endorsement, joint ownership or reproduced hardware compatibility. Any actual future import must identify the exact source, revision, files, license and author credit. K1c is recorded as the project's own HAO repair; the X299 Control Center report is a separate later research direction, not its source.

> **Independent experimental research.** Not affiliated with Apple. No Apple IPSWs, installers, macOS images or proprietary Apple components are redistributed. Success on MacBookPro9,1 is not proof of universal Intel compatibility.

