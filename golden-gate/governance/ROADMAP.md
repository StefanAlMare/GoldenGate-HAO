# Golden Gate — HAO | Roadmap and evidence gates

> **Binding canonical rule — 2026-12-14:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.md#gg-arch-comun-3-0-r2) and [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy is active under the Chief Architect, without Work/Codex. Direct installation with usable video, including unaccelerated video, precedes MetalPluginName research. R2 supersedes R1; GG-ARCH-2.3, E0 and GG-PUB-1.0 remain binding.

> **Binding operational addendum — GG-PUB-1.0 (2026-12-11):** apply the [publication policy](PUBLICATION-POLICY.md) and its persistent publication state before every handover or publication. The Chief Architect directs architecture and routing, independently audits technical publication, and writes, designs, publishes and verifies the exact owner-approved EN/RO homepage update. Current Golden publishes technical materials and is the sole role authorized to direct Work. Only the designated sender forwards a batch. This decision supersedes earlier conflicting operational assignments.

[Română](ROADMAP.ro.md) · [GG-ARCH-2.3](ARCHITECTURE.md) · [Agent instructions](../../AGENTS.md)

**Baseline, 2026-11-30:** public hardware evidence through Build C (2026-11-25) on MacBookPro9,1: desktop/restart, toolchain x86_64, ARM64/Universal 2 compilation, 15/173 active MacPorts inventory, Weather launch and main map, and battery/sound icon orientation. See [Build C](../build-c/README.md), [chronology](../build-c/CHRONOLOGY.md), [engineering evidence](../ENGINEERING.md). The small weather map, Wi-Fi/Bluetooth icons, some graphics/storage and Control Center paths remain open in that record. Later experimental builds require their own evidence; no claim of validated universal installation or OTA.

| Gate | Objective | Acceptance criterion | Status |
|:--|:--|:--|:--|
| GG-I00 | Contract and fix inventory | Approved bilingual rules, versioned inventory of proven vs experimental fixes | Contract published; inventory open |
| GG-I01 | Common HAO integration engine | Same deterministic recipes with dynamic target discovery and manifest reconciliation, applied installed/offline/update target; pre/post checks, safe reapplication, rollback | Open; GG-I07 candidate component published |
| GG-I02 | Hardware planning | Physical target inventory, exact compatible input matrix, optional original OCLP decision, unknown targets blocked from unsupported operations | Open |
| GG-I03 | Clean installer prototype | Boot independent Intel Recovery; assemble fresh APFS target, KC/Preboot/snapshot; no full disk clone; explicit disk authorization | Early research |
| GG-I04 | No-root Intel physical validation | Clean install, new user, restart and regression suite without OCLP root patches | Open |
| GG-I05 | MacBookPro9,1 legacy validation | Same flow with original OCLP, HD 4000/GT650M/GMUX and preserved baseline | Open |
| GG-I06 | Hackintosh validation | Physical targets with and without OCLP roots, hardware and security gates | Open |
| GG-I07 | Independent HAO update | Dynamic HAO version discovery, verified provenance, ABI compatibility, versioned replacement without historical hard-coded identities, repeatability, health check, recovery | **R3 scoped physical update reported; recovery gate open** — [RT2 Reconcile v1](../milestones/gg-i07/rt2-reconcile-v1/MILESTONE.md); gate open |
| GG-I08 | macOS update preserving Data | Two named builds, preflight, Intel/HAO prior to first normal boot, preserved accounts/data and tested rollback | Research |
| GG-I09 | Native Software Update | Prove catalog/OTA staging and complete update via macOS Software Update on Intel, with first boot and recovery | Research |
| GG-I10 | Major upgrade and support expansion | Compatible major upgrade demonstrated; additional CPU/GPU, T2 and non-AVX gates independently validated | Research |

No gate is closed by the existence of an upstream feature alone. Record exact commit/build/hardware/evidence in a checkpoint; do not invent validation. GG-I00–I02 can advance alongside runtime research without interrupting existing experiments. GG-I03 and subsequent execution require the owner's separate authorization. Update both language versions when changing gate status.

Under GG-ARCH-2.1, these criteria are acceptance gates, not a mandatory sequence for every experiment. Reuse evidence and test proportionately to changes. No technical gate is closed by this policy revision.

**2026-12-01 checkpoint:** RT2 Runtime Reconcile v1 is preserved as an implementation milestone, with 20/20 reported synthetic tests and logical/isolated-directory rollback. Physical integration into the common engine, HAO update and actual recovery remain open. No production gate is closed.

**Mandatory GG-ARCH-2.2 rule:** every material checkpoint includes the next prioritized technical action, rationale, expected result and decision criterion. For blockers, propose a repair, a discriminating test or a feasible alternative rather than merely describing the problem. Execute useful actions within authorization; otherwise prepare a concrete handover. This policy revision does not change gate status.

## Permanent development gate — Build E0 and controlled evolution (2026-12-02)

Owner-approved addendum to [GG-ARCH-2.2 §10](ARCHITECTURE.md#10-controlled-evolution-and-dynamic-compatibility). Immediate priority: complete Build E from original inputs, validate its offline assembly, protect C/D and EFI, and attempt its first physical boot on MacBookPro9,1. Preserve the full E0 inventory, manifest, hashes, logs and independent recovery reference before experimental corrections. A boot failure is a preserved diagnostic baseline, not a hardware PASS.

| Milestone | Required evidence | Status at adoption |
|:--|:--|:--|
| E assembly | Verified original inputs, complete manifest, no unresolved active PSP collisions, regenerated dependent artifacts, offline verification and recoverable authorized target | Open |
| E0 reference | Complete pre-correction inventory and recoverable state; separate first physical boot result and failure evidence if applicable | Open |
| Controlled evolution (GG-I00/I01/I05) | Every intervention in permanent history; active recipes separate; differential functional/regression tests and residue-free rollback across all affected layers | Mandatory, ongoing |
| Dynamic reconciliation (GG-I07/I08/I09/I10) | Actual version/capability/ABI/symbol/dependency checks, recipe necessity and retirement, regenerated artifacts, behavior and recovery validation; reproducible offline Install/Update/Repair | Mandatory, open |

Original OCLP/PSP including installed payloads must remain byte-identical; HAO and OpenCore/EFI are the two normal adaptation layers; preserve original macOS, including native semantics, and keep EFI owner-controlled. Do not preemptively restore C/D experiments. This strategic rule adds evidence requirements, not a claim of completed technical validation.

## Permanent GG-ARCH-2.3 gate — HAO and OpenCore/EFI (2026-12-02)

Apply [Architecture §11](ARCHITECTURE.md#11-two-compatibility-layers--preserve-original-macos-oclp-and-psp). For GG-I00/I01/I02/I03/I05/I06/I07–I10, inventory and reconcile HAO recipes and OpenCore/EFI profiles separately, with versions, provenance, hardware/kernel/ABI applicability, conflicts, tests and independent recovery. Plan blocking, kext injection and OpenCore patches without automatic EFI writes. Confirm OCLP/PSP integrity and preservation of original macOS files. Every macOS exception requires proof that both layers are insufficient, separate explicit approval, minimal delta and demonstrated rollback. Update/upgrade reconciliation must include OpenCore and dependent artifacts. These requirements are mandatory; no technical gate is closed by this policy revision.

## Permanent owner objective — dynamic reconciliation of all cache families (2026-12-03)

After Build E has reached stable physical boot and login, research and implement, wherever technically feasible, automatic dependency-aware generation, validation, reuse and invalidation for every cache or derived artifact used by Golden Gate. Extend GG-I01/GG-I07 rather than introduce another updater. Include native dyld shared-cache providers and metadata, HAO AOT and interface units, Metal/AIR pipeline caches, and other relevant derived artifacts. Prefer unchanged-cache reuse, demand-driven or incremental reconciliation and automatic preparation before the first normal boot over full regeneration. Rebuild only what the actual inputs, ABI or format require. Preserve the native route, original macOS/OCLP/PSP, upstream runtime, authorization and recovery safeguards; never relabel incompatible code, weaken verification or claim that all cache types can be regenerated live. A full rebuild remains legitimate where the format requires it. Record demonstrated feasibility and differential tests per cache family. This is a deferred research objective, not permission to delay Build E or to activate an experimental cache.

## 5 December 2026 — historical physical development order

At that checkpoint, Build E/K1c was the desktop reference, not a production or universal installer release. See [Build E checkpoint](../build-e/README.md), [chronology](../build-e/CHRONOLOGY.md) and [living issue register](ISSUES.md). Scoped successes: boot with image, expanded APFS, recovered application-icon visibility, g2 Binary Archive crash elimination and K1c Intel/NVIDIA witness with icon persistence through restart/cold boot; desktop widget imagery now reported. The old 30 November reference above is historical.

1. Preserve the bootable g2/K1c references and source evidence; regressions in boot/authentication preempt other work.
2. **Now — GG-CONTROLCENTER-R1 / GG-ISSUE-25:** check HAO runtime/interface/thunk coherence first, then isolate the reported Swift key-path failure from separate Metal/AIR failures. Reconcile R4's individual Boolean effect only through a safe, proportionate comparison.
3. Recheck actual remaining Dock/window interactions, menu-bar indicators, Weather mini-map, battery charts and widget/service failure families after shared repairs. Close each separately.
4. Wi-Fi correct state, auto-join and wake; independent SecurityAgent, GMUX/hot-unplug, filesystem and performance issues according to measured impact. Security invariants apply throughout.
5. GG-I01/I07 consolidate the demonstrated HAO modules and reconcile caches; GG-I03 installer includes **GG-INSTALLER-APFS-RESIZE-R1** after restoration. Dynamic physical geometry/target checks, off-target GPT backup, conditional GPT repair only on demonstrated inconsistency, normal APFS expansion, preservation of identifiers/other partitions, integrity and boot checks. Do not shrink an expanded APFS container by blindly restoring an old GPT.
6. GG-I08/I09/I10 independent update/upgrade tests with Data preservation, authorization and recovery. No OTA/upgrade PASS from a desktop milestone.

The previously published installer/update gates remain open as listed. The current issue status is the living register rather than the historical build narrative.

## 7 December 2026 — R3 and R4 priorities

[R3 checkpoint](../build-e/CHECKPOINT-20261207-R3.md). R3 second boot and coherent recovery first; NVIDIA/Kepler transparency is the immediate graphics priority. Measure Weather layer-change descriptor, reconcile G5 and preserve original Metal semantics. Then orientation, EFI/FAT/exFAT/NTFS, Xcode/SwiftPM, independent CMIO and sharingd, calls; parallel safe research allowed. USB/APFSVolumeTarget strategy proceeds without touching internal Tahoe.

GG-I03: APFSVolumeTarget in the existing assembler, separate Golden Gate group beside Tahoe, no container erase; virtual qualification before physical test. Runtime, recipe and USB payload closure; scoped Preboot/Recovery and rollback. Native OTA remains unvalidated.

## 8 December 2026 — R4 checkpoint and next steps

R4: two physical boots, NVIDIA flicker correction, control orientation, Command+B and AOT retention. [Checkpoint](../build-e/CHECKPOINT-20261208-R4.md) · [Sources](../build-e/r4-source/README.md). This scoped acceptance does not close GG-I01/I03/I07, the universal installer or OTA.

R5: qualify DSGUARD, combined G5 + identity, Cryptex integrity and rollback independently; no unauthorized deployment. AirDrop/GENRES-BARE and SwiftPM remain research directions. Protect R4 and Tahoe. Expand recipe-order tests to supported hardware/set/donor combinations. [Universal installer strategy](../installer/README.md).

## 9 December 2026 — R6E and first Core 2 physical boot

MBP9,1: retain R6E; continue USDZ, S2 camera, AirDrop, Finder and remaining service work. [Checkpoint](../build-e/CHECKPOINT-20261209-R6E.md).

Core 2: physical boot confirmed, common Penryn profile; peripheral, native JIT, application, performance and toolchain qualification continue separately. [Dossier](../core2/README.md). GG-I06/GG-I10 and universal installer gates are not automatically closed; recovery and updates remain independent.

**Core 2 addendum:** a dedicated partition destination demonstrated physically; retained Tahoe on the same disk and shared OpenCore owner-confirmed. This does not qualify a target within an existing APFS container or release the universal USB installer. [Layout and evidence](../core2/INSTALLATION-LAYOUT.md).

**10 December — Core 2 R122 (historical, superseded by R7/R163 below):** Wi-Fi and earlier NTFS read-write, scoped Safari navigation/Metal precompilation, JIT re-enabled, CoreWiFi/CoreSpotlight and C/C++/Objective-C results reported. Raw receipts, native JIT tier proof, Swift, peripherals, full recovery and reproducible installation remain open; C2-L1/R6G uninstalled. [Evidence](../core2/archive/source-review/R6-R122/README.md). No installer/update gate is closed by this checkpoint.

**10 December — Core 2 R7/R163 (later checkpoint):** R6G/C2-L1/r5g reported installed (GG-C2-70 r2); GG-C2-71 verification 14/0 reported, raw receipts pending. C2-L1 private qualification 18/0/1 recovered; Swift Xcode build after logout/login reported in R163, raw build matrix and SwiftPM xcodebuild still open. R6H/C2-L3 remains a candidate; physical rollback, camera, AirDrop, Find My, dynamic Weather, DFG/FTL and full recovery remain open. [Current evidence](../core2/archive/source-review/R6.2-R7-recovery/README.md) · [R163 projection](../core2/archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). No installer/update gate is closed.

**11 December — source closure, not installer admission:** [ORIENT min/fam replay](../source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json) verifies exact historical definitions. [Swift Build and NTFS audit](../source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) reuses already published receipts and sources. Remaining installed source-to-binary proof, rollback and physical qualification gates stay open.

**11 December — Core 2 R4 receipt recovery:** [Reviewed sources and original receipts](../core2/archive/source-review/R4-recovery-20261211/README.md). GG-C2-70 PASS, 71 14/0, 14 ordered C2-L1 patches and build log, PCQ/Xgc link flags, original Swift lock/build log and Xcode matrices recovered. AppKit xcodebuild final 3/0; SwiftPM xcodebuild rc74 open. GG-C2-68 aborted with no results; rollback never executed. No new physical or installer/update qualification.

## 2026-12-14 — Active USB installer, minimum gate before acceleration

Apply [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.md#gg-arch-comun-3-0-r2) and [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.md#gg-gov-installer-usb-r1). Product order, with parallel work permitted: 1) direct USB install, boot, usable video even unaccelerated, input, Setup Assistant, desktop/restart and recovery; 2) GUI over the engine; 3) supplementary hardware modules; 4) Golden-over-Golden preserving Data; 5) macOS upgrade; 6) maintenance/Repair/Recovery and separately qualified OTA. Virtual before hardware qualification. No technical gate closes through this strategy decision; retain GG-I01–I10 and historical evidence. MetalPluginName does not block the first phase. Installer USB & Update — Strategy owns this active workstream under the Chief Architect, without Work/Codex.
