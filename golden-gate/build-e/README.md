# Build E — the update-oriented compatibility baseline

**5 December 2026 · 02:40 EET · physical reference: MacBookPro9,1 (Mid 2012, 15-inch), Intel HD 4000 + GeForce GT 650M, Golden 27.2.1 (26B131)**

**English** · [Română](README.ro.md) · [Chronology](CHRONOLOGY.md) · [Issue register](../governance/ISSUES.md) · [Project homepage](../../README.md)

## Why E replaces D as the development direction

Builds A/B/C established the first desktop, dual-GPU observations, ABI fixes, toolchain and application milestones. D extended graphics and ABI research toward a comparable usable desktop. The owner explicitly chose not to preserve the earlier cross-layer modification strategy: D-era experiments included HAO and changes to original macOS/OCLP-related inputs; the historical 3802 PSP library modification is a documented example. The exact feature matrix of D and E is not asserted identical.

E was assembled from verified original inputs, retaining E0 as an immutable experimental zero point. **The sole routinely maintained software adaptation variable should be HAO.** OCLP and its Patch Support Package (PSP), including original installed payloads, remain original; direct edits of original macOS files are prohibited for this workstream. Original stock OCLP can still apply its original support payloads when hardware needs them. OpenCore/EFI remains a separately versioned owner-approved hardware foundation, never an automatically written layer. HAO owns wrappers, translations, ABI interfaces, activation and derived artifacts; this is not a claim that the resulting APFS disk is a bitwise stock Apple installation.

A single versioned, modular HAO compatibility package should support install, verify, repair, independent HAO update and ultimately macOS update/upgrade. Recover proven earlier fixes, retire unsuccessful/redundant variants without residues, and reconcile dependencies dynamically. Do not import an experimental D snapshot wholesale. Preserve genuine native semantics, security and rollback. See [GG-ARCH-2.3 and the 5 December addendum](../governance/ARCHITECTURE.md).

## Current physical milestone

| Scope | Reported result | Remaining limit |
|---|---|---|
| Boot and login | Image and desktop recovered; current K1 snapshot 89B73D94-33AA-4ACE-AEEB-6F25F4ADE73A | Future boot/GMUX and SecurityAgent regression coverage |
| Disk capacity | APFS 51.3 GB → 255.85 GB; 204.6 GB free immediately after expansion; fsck_apfs exit 0, UUIDs preserved; subsequent boot | Automatic safe resize in installer |
| Boolean ABI / IconServices | Definitions v2 applied, zero refusal count reported before g2 but the agent was crashing | Individual causal R4 A/B not established |
| Binary Archive | g2 activates a legitimate incompatible-archive failure at the existing graphics frontier; 84/84 isolated tests, then stable user agent and no sliceIDForDevice crash in reported boot window | Not full Binary Archive compatibility or proof of rendering alone |
| Kepler | K1 reports physical controlled GT 650M oracle 4/4, Bluetooth/Wi-Fi 341/417 alpha pixels; g2/disable comparison 0/4 | Intel oracle 0/4 was already present; general GPU coverage open |
| Desktop | Owner reports restored Finder, Dock, Applications and Settings icons; menu-bar symbols and desktop widget imagery visible; hot corners working | Control Center FAIL; Wi-Fi icon/state inaccurate; individual interactive and long-run checks remain |

The latest owner-provided observations supersede earlier g2-only reports of blank icons. The K1 checkpoint was built and installed with the g2 rollback preserved. The executor reported only three HAO files changed for K1. The g2/K1 transactions report no changes to original macOS files, OCLP, PSP or EFI, and no new shared-cache/Cryptex/KC rebuild. The protected-input and transaction results are reported receipts, not an independent full-disk byte audit by this publication.

## Scoped active repair checkpoint (not an exhaustive production manifest)

| Recipe / reference | Function | State |
|---|---|---|
| R4R1 lineage / cached Metal provider | Correct descriptor layout across legacy native boundaries; preserve login | Earlier physical recovery and active lineage reported |
| GG-ICON-XPC-R4 | Narrow Boolean result for __ISProcessIsRoot; 26B131-2.haodefs | Applied, individual causal verification open |
| GG-METAL-ARCHIVE-R3 / g2 | Honest error before incompatible Apple-GPU archive deserialization; existing identity demand frontier | Physical scoped PASS; snapshot 8020E1F3… preserved as K1 rollback |
| GG-METAL-KEPLER-R1 / K1 | Demand activation and Kepler lowering through HAO-owned components; NVIDIA-specific hooks | Physical scoped PASS for NVIDIA witness and owner-observed desktop improvement |

The g2 installation initially reached an intermediate state because snapshot/Preboot finalization was incomplete, then was finalized successfully; do not treat intermediate write success as boot success. A System snapshot alone does not roll back Data or independent Preboot/Cryptex changes. Preserve exact receipts and the currently bootable reference, not an older failed snapshot merely because its name matches. No physical rollback trial of the whole new K1 configuration is claimed here.

## Next step

**Control Center (GG-ISSUE-25 / GG-CONTROLCENTER-R1)** is now the next development task. Keep g2/K1 constant, distinguish AIR/Metal compilation from Swift ABI, reuse earlier evidence, close the R4 causal gap only where a safe targeted comparison is feasible, and validate remaining symptoms separately. The [living register](../governance/ISSUES.md) gives the ordered dependencies and explicit open items.

The manual APFS correction is a new installer requirement (GG-INSTALLER-APFS-RESIZE-R1): detect geometry and physical store dynamically, back up GPT, use ordinary APFS expansion where possible, repair GPT only after proving the inconsistency, preserve identifiers and other partitions, verify integrity, and never blindly shrink an already-expanded container during rollback.

## Evidence and publication

This checkpoint summarizes the owner's and executor's dated physical reports; the raw K1 receipt, full protected-file inventory and new screenshot are not included here. Existing public [Build C evidence](../build-c/README.md), [A/B repair ledger](../REGISTRU-TEHNIC-B.md), [engineering dossier](../ENGINEERING.md) and [gallery](../GALLERY.md) remain historical evidence. New photographs will be added to the gallery only when actual supplied images have been reviewed for private identifiers. No Apple binaries, disk images, private logs, credentials or copyrighted donor payloads are published in this documentation commit. No universal installer, OTA or major-upgrade completion is claimed.

Original HAO: [lythka](https://github.com/lythka/hao-patcher). Project direction, physical hardware tests and adaptation: [StefanAlMare](https://github.com/StefanAlMare). Prior implementation assistance: Codex (OpenAI); current project coordination: ChatGPT; current scoped implementation and research: Claude. Preserve upstream and third-party credits and licenses.
