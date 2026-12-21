# Build E — the update-oriented compatibility baseline

[MacBookPro9,1 · S26 · investigation complete](s26-source/README.md) · [Full history](s26-source/HISTORY.md) · [69 patches](s26-source/PATCHES.md) · [Build and verify](s26-source/BUILD.md) · [Evidence](s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

**History through S24**

**20 December 2026 · S24.** The owner accepted S24 on one MacBookPro9,1 with internal SATA. S23 is the previous reference. All 17 post-boot checks passed. Separately, 39 integrity checks passed with 0 differences and 17 unread Preboot entries. **AMFI is disabled on the tested system.**

[MBP9,1 S24 · internal SATA](s23-source/README.md) · [Build, integration, verification and recovery](s23-source/BUILD.md)

**15 December 2026.** S19 installed, scoped acceptance 52/0/0. Xcode NORMAL 18/0 and Locations 22/0. [Status and evidence](s19-source/STATUS.md).

[How to build the sources](../BUILD-GUIDE.md) — instructions, inputs, outputs, verification and limits.


**11 December 2026 · MBP9,1 · 26B131**

[Română](README.ro.md) · [Chronology](CHRONOLOGY.md) · [Issue register](../governance/ISSUES.md) · [Home](../../README.md)

## Previous checkpoints

**S10 · 11.12.2026.** Physical receipt 68 PASS / 0 FAIL / 0 NOT_VERIFIED, K1n/L6/r5i. AirDrop TX and RX passed with receiver SHA-256 matching. Duplicate discovery in Everyone mode (GG-ISS-068) remains open. Dynamic Weather passed in the earlier recorded scope. Find My and physical rollback remain open. [S10](s10-source/STATUS.md) · [S9 52/0/0](s9-source/STATUS.md)

## Historical S3 / K1g checkpoint — 10 December

S3: 23 PASS / 0 FAIL / 2 NOT_VERIFIED in the reported physical test. CMIO and the green camera indicator recovered; no Metal compiler, WindowServer or WallpaperAgent crash in the observed window. Finder Network reappeared without a dedicated patch. K1g installed, not accepted: dynamic Weather background missing at 17:15; GeForce compiler metadata blocker reported. Seven A1 manifests verified; R1 source payload still pending. USDZ remains blocked by the GT 650M Placement-heap hardware limitation; AirDrop, specific authentication/service checks and coherent recovery remain open.

Four executor documents were read; the reciprocal archive audit is reported by Installer Core 2. Installer MBP9,1 could not directly read the original ZIP, its nested receipts, FILE-INVENTORY.tsv or REDACTIONS.json. No independent reproduction, raw source intake or deployable certification is claimed.

[S3 / K1g](CHECKPOINT-20261210-S3-K1g.md) · [Source intake](s3-k1g-source/README.md) · [R6E](CHECKPOINT-20261209-R6E.md) · [Core 2](../core2/README.md).

## Why E replaces D as the development direction

Builds A/B/C established the first desktop, dual-GPU observations, ABI fixes, toolchain and application milestones. D extended graphics and ABI research toward a comparable usable desktop. The owner explicitly chose not to preserve the earlier cross-layer modification strategy: D-era experiments included HAO and changes to original macOS/OCLP-related inputs; the historical 3802 PSP library modification is a documented example. The exact feature matrix of D and E is not asserted identical.

E was assembled from verified original inputs, retaining E0 as an immutable experimental zero point. **The sole routinely maintained software adaptation variable should be HAO.** OCLP and its Patch Support Package (PSP), including original installed payloads, remain original; direct edits of original macOS files are prohibited for this workstream. Original stock OCLP can still apply its original support payloads when hardware needs them. OpenCore/EFI remains a separately versioned owner-approved hardware foundation, never an automatically written layer. HAO owns wrappers, translations, ABI interfaces, activation and derived artifacts; this is not a claim that the resulting APFS disk is a bitwise stock Apple installation.

A single versioned, modular HAO compatibility package should support install, verify, repair, independent HAO update and ultimately macOS update/upgrade. Recover proven earlier fixes, retire unsuccessful/redundant variants without residues, and reconcile dependencies dynamically. Do not import an experimental D snapshot wholesale. Preserve genuine native semantics, security and rollback. See [GG-ARCH-2.3 and the 5 December addendum](../governance/ARCHITECTURE.md).

## Historical K1c physical milestone

| Scope | Reported result | Remaining limit |
|---|---|---|
| Boot and login | Image and desktop recovered; current K1c snapshot 71BD809E…; normal restart and cold boot PASS | Future boot/GMUX and SecurityAgent regression coverage |
| Disk capacity | APFS 51.3 GB → 255.85 GB; 204.6 GB free immediately after expansion; fsck_apfs exit 0, UUIDs preserved; subsequent boot | Automatic safe resize in installer |
| Boolean ABI / IconServices | Definitions v2 applied, zero refusal count reported before g2 but the agent was crashing | Individual causal R4 A/B not established |
| Binary Archive | g2 activates a legitimate incompatible-archive failure at the existing graphics frontier; 84/84 isolated tests, then stable user agent and no sliceIDForDevice crash in reported boot window | Not full Binary Archive compatibility or proof of rendering alone |
| Intel + NVIDIA framebuffer | K1c: Intel 4/4 in both orders, NVIDIA 4/4, glyphs 341/417; g2 unchanged | Scoped oracle; general graphics coverage remains open |
| Desktop | Owner confirms Finder, Dock, Applications, Settings and wireless glyph persistence through restart and cold boot without further resets | Control Center FAIL; inaccurate Wi-Fi glyph; Photos widget missing; fresh-icon/relaunch tests not run |

K1 regressed after restart; K1b did not repair Intel rendering. K1c corrects driver order and preserves the D lowerer's Intel hooks. Only HAO `libGGKeplerFramebuffer.dylib` was changed in the reported application. After one removal of invalid cache artifacts generated earlier, persistence was confirmed physically. [K1c evidence, lineage and limits](ICON-PERSISTENCE-K1c.md). OCLP/PSP, Cryptex and EFI were reported unchanged within the K1c transaction; EFI changed separately outside HAO commands. This is not an independent full-disk audit.

## Scoped active repair checkpoint (not an exhaustive production manifest)

| Recipe / reference | Function | State |
|---|---|---|
| R4R1 lineage / cached Metal provider | Correct descriptor layout across legacy native boundaries; preserve login | Earlier physical recovery and active lineage reported |
| GG-ICON-XPC-R4 | Narrow Boolean result for __ISProcessIsRoot; 26B131-2.haodefs | Applied, individual causal verification open |
| GG-METAL-ARCHIVE-R3 / g2 | Honest error before incompatible Apple-GPU archive deserialization; existing identity demand frontier | Physical scoped PASS; snapshot 8020E1F3… preserved as K1 rollback |
| GG-METAL-KEPLER-R1 / K1 | Demand activation and Kepler lowering through HAO-owned components; NVIDIA-specific hooks | Physical scoped PASS for NVIDIA witness and owner-observed desktop improvement |
| GG-ICON-PERSISTENCE-R1 / K1c | Ensure Intel driver image is present when needed; preserve Intel lowering hooks and unchanged NVIDIA encoder | Owner-accepted restart/cold boot; K1/K1b retained as history/rollback |

The g2 installation initially reached an intermediate state because snapshot/Preboot finalization was incomplete, then was finalized successfully; do not treat intermediate write success as boot success. A System snapshot alone does not roll back Data or independent Preboot/Cryptex changes. Preserve exact receipts and the currently bootable reference, not an older failed snapshot merely because its name matches. No physical rollback trial of the whole K1c configuration is claimed here.

## Next step at K1c checkpoint (historical)

**Control Center (GG-ISSUE-25 / GG-CONTROLCENTER-R1)** is now the next development task. Keep g2/K1c constant, first check HAO interface/thunk/runtime coherence, then distinguish AIR/Metal compilation from Swift ABI, reuse earlier evidence, close the R4 causal gap only where a safe targeted comparison is feasible, and validate remaining symptoms separately. The [living register](../governance/ISSUES.md) gives the ordered dependencies and explicit open items.

The manual APFS correction is a new installer requirement (GG-INSTALLER-APFS-RESIZE-R1): detect geometry and physical store dynamically, back up GPT, use ordinary APFS expansion where possible, repair GPT only after proving the inconsistency, preserve identifiers and other partitions, verify integrity, and never blindly shrink an already-expanded container during rollback.

## Evidence and publication

This checkpoint summarizes the owner's and executor's dated physical reports; the raw K1/K1c receipts, full protected-file inventory and new screenshot are not included here. Existing public [Build C evidence](../build-c/README.md), [A/B repair ledger](../REGISTRU-TEHNIC-B.md), [engineering dossier](../ENGINEERING.md) and [gallery](../GALLERY.md) remain historical evidence. New photographs will be added to the gallery only when actual supplied images have been reviewed for private identifiers. No Apple binaries, disk images, private logs, credentials or copyrighted donor payloads are published in this documentation commit. No universal installer, OTA or major-upgrade completion is claimed.

Original HAO: [lythka](https://github.com/lythka/hao-patcher). Project direction, physical hardware tests and adaptation: [StefanAlMare](https://github.com/StefanAlMare). Prior implementation assistance: Codex (OpenAI); AI project coordinator: ChatGPT (OpenAI); AI implementation engineer: Claude (Anthropic), from 4 December 2026. Preserve upstream and third-party credits and licenses.
