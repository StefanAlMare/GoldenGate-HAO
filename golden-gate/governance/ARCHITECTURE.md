# Golden Gate — HAO | Architecture contract

**GG-ARCH-2.0 · effective 2026-11-30** · [Română](ARCHITECTURE.ro.md) · [Agent entry point](../../AGENTS.md) · [Roadmap](ROADMAP.md)

This is the normative design and working contract for the independent Golden Gate adaptation of lythka's HAO. Universal means capability-based support developed and tested across Intel hardware, not an assertion that all Intel systems already work.

## 1. Scope and invariants

- Clean bootable installer for original Intel Macs and Intel Hackintosh systems; direct assembly onto a blank target, without a finished disk clone. HAO independent of optional original OCLP. Future HAO updates and macOS updates/upgrades with user data preserved, eventually through native Software Update.
- HAO owns our compatibility changes at system level. OCLP, PatcherSupportPkg and original OCLP binaries/payloads are immutable, verified inputs. Integration wrappers and selection logic belong to HAO; no edits to OCLP artifacts. If original OCLP cannot operate on a target, record the blocker. Never fake an OS build to conceal incompatibility.
- EFI is exclusively user-controlled, including installation media: report or propose configurations, no automatic writes. Do not modify known-good volumes, EFI, unrelated partitions or branches without specific authorization.
- Preserve validated Build C and later validated snapshots as independent baselines. Do not propagate experimental results or user-specific state into production recipes. Preserve attribution, licenses, and historical evidence.

## 2. Logical layers and ownership

| Layer | Responsibility |
|:--|:--|
| Intel platform foundation | Intel kernel and pinned donors, BootKC/SystemKC/AuxKC where required, boot/Preboot/Recovery and native drivers, kernel–kext–framework compatibility |
| HAO runtime | ARM64/ARM64e to x86_64 execution, loader/JIT/AOT, ABI, thunks/callbacks, dyld/HaoExec, interoperation with native Intel libraries |
| HAO system compatibility | System services/frameworks, Swift/Objective-C/C++, graphics including AIR/Metal/MPS/RenderBox, interface to native and original OCLP components |
| Hardware compatibility | Physical capability inventory, driver selection, original OCLP requirement and conditional integration |
| Lifecycle | One integration engine for Install, Update, Repair, Verify, Recovery |

Define ownership of each modified file/hook; detect conflicts and specify deterministic ordering. These layers are conceptual boundaries, not instructions to restructure all source immediately. An ARM userspace translator does not itself translate the kernel and all drivers.

## 3. Target detection and compatibility

Inventory on the destination: CPUID and instruction sets (including AVX requirements of the chosen backend), GPU PCI IDs and topology/GMUX, storage, USB, audio, network, ACPI, real platform and declared SMBIOS/Board-ID separately, T2 and boot environment. Evidence-based conditions are mandatory; remove only unjustified model restrictions. Unknown profile = unvalidated. No OCLP root patch does not mean no Intel foundation.

Pin a compatibility matrix for each supported combination: Golden build, Intel donor, HAO runtime and ABI contract, original OCLP and PatcherSupportPkg, KDK and MetallibSupportPkg where applicable, required instruction sets, boot/security conditions and artifact hashes/provenance. Do not assume compatibility across builds or copy arbitrary donor binaries.

## 4. Reproducible recipes and regression control

Reuse upstream `pipeline/`, `patches/`, `contract.json` and their existing formats before adding extensions. Each durable fix must support controlled installed-system application, offline destination application before first boot, and the same operation on a prepared update target.

Record stable recipe ID/revision, demonstrated cause, source commit, exact input/output checksums and affected System/Data paths, applicability, file/hook ownership, dependencies/order, conflicts and superseded fixes, preconditions, postconditions, tests, cache/KC/snapshot regeneration, rollback. Safe reapplication is required; preserve APFS metadata, compressed files and hardlink groups. Separate temporary probes, generated caches and user-specific data. Use the existing validation metadata correctly; source tests, VM tests and real boot tests are distinct.

Reevaluate older symptom-level fixes when a general correction lands. Remove only after a controlled comparison shows no regression on relevant CPU/GPU/hardware paths. Prefer cause-level fixes over increasing workaround count. Protect known-good baselines.

## 5. Installer

Investigate and reuse upstream `hao create-installer`, `hao install`, `golden-assemble.sh`, Recovery, manifests, build contracts and shared-cache reconstruction where available for the pinned upstream revision. The common flow is **Detect → Plan → Prepare → Apply → Verify → Commit → Boot → Health Check**.

A target disk must be identified unambiguously; no destructive write without authorization. Assemble System/Data and required APFS/Preboot/Recovery structures directly from authorized sources on the destination; HAO compiled artifacts and reusable KC artifacts may be supplied. A prebuilt complete disk clone is not the final installer. Local Intel KC generation is a research gate, not a validated result. Use native Intel-capable independent Recovery when needed; evaluate integration with the Apple installer after the direct assembly path works.

## 6. Update lifecycle

Separate discovery/offering of Apple updates, compatibility preflight **before any staging**, payload download/authentication, staging, update boot and data migration, offline HAO/Intel integration, conditional original OCLP, regeneration of caches/KC/Preboot/snapshot, pre-boot verification, first boot and health check. Retain the previous system until the new one is validated where feasible.

The new target must be compatible before its first normal boot. Do not rely solely on a post-login helper. Research catalog/offering, architecture-specific OTA payload applicability, installer execution and migration separately. Recommend avoiding automatic or uncontrolled staging until validated. A full installer upgrade preserving Data is a useful milestone, **not proof of native OTA**. No assertion of OTA support until demonstrated between two named compatible builds.

## 7. Recovery, integrity and security

Recovery must not depend on the HAO installation being repaired. Rollback must address System snapshots, Data/migrations, Preboot/KCs and HAO receipts; a System snapshot alone does not guarantee recoverability. Test the actual recovery procedure. Preserve file integrity, record hashes; project verification is not Apple's original cryptographic system seal. Document SIP, AMFI, authenticated-root, Secure Boot, T2, FileVault, firmware and other security implications separately. Do not conceal reduced protections. Use authorized Apple sources; do not redistribute Apple proprietary artifacts or private evidence.

## 8. Validation order and gates

Start with an Intel target without OCLP root patches to isolate HAO. Then validate MacBookPro9,1 (HD 4000, GT 650M, GMUX), an Intel Hackintosh without root patches and one requiring them, and additional CPU/GPU families. T2 and CPUs without AVX require separate explicit feasibility/validation gates. For each configuration: clean install, Setup Assistant/new account, restart, basic hardware/system functionality, regression checks. For update: two compatible builds, preserve accounts/data, verify first boot and exercise recovery. Do not claim universal support from one result.

## 9. Cross-session working protocol

Read the canonical contract at the start of every task. Use [AGENTS.md](../../AGENTS.md), the [roadmap](ROADMAP.md) and the [checkpoint template](HANDOVER.md). Keep a verified chronology and provide focused handovers with the exact source revision, changes, evidence, unresolved risks and next step. For work in progress, compare upstream AIR/ASTC/argument-buffer/Metal solutions against both Intel and NVIDIA paths, not automatic imports. Preserve Build C and any independently verified later baselines; continue ongoing runtime investigations unless a concrete risk requires intervention.

Project owner approves architecture revisions; update the English and Romanian versions together. This contract does not authorize implementation work by itself.
