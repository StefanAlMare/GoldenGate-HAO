# Golden Gate — HAO | Architecture contract

**GG-ARCH-2.2 · effective 2026-12-01** · [Română](ARCHITECTURE.ro.md) · [Agent entry point](../../AGENTS.md) · [Roadmap](ROADMAP.md)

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

Maintain and dynamically refresh a versioned compatibility matrix for each supported combination: Golden build, Intel donor, HAO runtime and ABI contract, original OCLP and PatcherSupportPkg, KDK and MetallibSupportPkg where applicable, required instruction sets, boot/security conditions and artifact hashes/provenance. Do not assume compatibility across builds or copy arbitrary donor binaries.

### 3.1 Dynamic security and updates

**Mandatory policy: dynamic security, updates and development velocity.** Security must enable legitimate development and updates, not freeze a historical machine state.

- Discover the actual authorized target, OS/build, runtime/ABI, hardware, volume group, snapshot, paths and account/role at run time. Do not hard-code a developer's UID/GID, UUID, disk identifier, machine, old snapshot, runtime hash or upstream revision as a permanent eligibility gate. Keep exact identities and hashes as evidence, provenance and transaction-scoped guards. Put real version-specific constraints in versioned manifests/contracts.
- For an authorized update, discover current and candidate versions, verify provenance and integrity against trusted sources, evaluate actual ABI/capability changes, regenerate dependent artifacts and reconcile the plan/receipt. A historical mismatch alone calls for reconciliation, not a forced downgrade, a newly hand-written script or another redundant confirmation. Do not silently trust arbitrary bytes. Preserve real authorization, authentication, code identity, access controls and technical compatibility checks; do not weaken a kernel-specific UUID/offset binding, regenerate it for the actual kernel instead.
- Checks must be proportionate to the risk and the changed interface. Reuse valid passing evidence; do not repeat entire test matrices without a concrete reason. Do not impose an artificial serial chain on independent work. Continue safe authorized diagnostics, source work, builds and isolated tests while another path is blocked. Suspend only the affected unsafe write or activation for a concrete trust, target, integrity or compatibility risk, explain the exact condition and pursue a safe way forward. Production and first-boot acceptance gates remain in force.
- Follow current upstream HAO revisions and enable controlled independent HAO/macOS updates. Separate discovery, verified inputs, compatibility adaptation, staging, activation and rollback; refresh stale manifests dynamically within the authorized scope. Do not install unverified artifacts or modify original OCLP/PSP, EFI or authentication policy to make a test pass.

Resolve System/Data/Preboot relationships, physical storage, mounted target and active/selected snapshot from current live or offline metadata. Resolve actual accounts and roles dynamically; privilege checks reflect the authorized operation rather than a fixed personal UID/GID. Revalidate the discovered identities before writes; stop the transaction if the target changes or becomes ambiguous. A manifest is immutable during its transaction, not across future legitimate updates. Do not establish trust by merely hashing whatever is installed. Preserve independently verified provenance and genuine format/ABI constraints (including kernel-specific stamped tables), regenerating them for new supported inputs. Permit read-only discovery, builds and isolated experiments on unvalidated configurations without treating experimental success as production acceptance.

## 4. Reproducible recipes and regression control

Reuse upstream `pipeline/`, `patches/`, `contract.json` and their existing formats before adding extensions. Each durable fix must support controlled installed-system application, offline destination application before first boot, and the same operation on a prepared update target.

Record stable recipe ID/revision, demonstrated cause, source commit, exact input/output checksums and affected System/Data paths, applicability, file/hook ownership, dependencies/order, conflicts and superseded fixes, preconditions, postconditions, tests, cache/KC/snapshot regeneration, rollback. Safe reapplication is required; preserve APFS metadata, compressed files and hardlink groups. Separate temporary probes, generated caches and user-specific data. Use the existing validation metadata correctly; source tests, VM tests and real boot tests are distinct.

Reevaluate older symptom-level fixes when a general correction lands. Remove only after a controlled comparison shows no regression on relevant CPU/GPU/hardware paths. Prefer cause-level fixes over increasing workaround count. Protect known-good baselines.

### 4.1 Development velocity

Use the smallest meaningful check set for the changed boundary. Independent work may proceed concurrently within authorization. A failed test or stale historical pin is not a blanket stop for safe diagnostics. Repeat broader tests only when dependencies changed, evidence is insufficient or risk warrants it. Production gates are not a mandatory sequence for every experiment.

## 5. Installer

Investigate and reuse upstream `hao create-installer`, `hao install`, `golden-assemble.sh`, Recovery, manifests, build contracts and shared-cache reconstruction where available for the pinned upstream revision. The common flow is **Detect → Plan → Prepare → Apply → Verify → Commit → Boot → Health Check**.

A target disk must be identified unambiguously; no destructive write without authorization. Assemble System/Data and required APFS/Preboot/Recovery structures directly from authorized sources on the destination; HAO compiled artifacts and reusable KC artifacts may be supplied. A prebuilt complete disk clone is not the final installer. Local Intel KC generation is a research gate, not a validated result. Use native Intel-capable independent Recovery when needed; evaluate integration with the Apple installer after the direct assembly path works.

## 6. Update lifecycle

Separate discovery/offering of Apple updates, compatibility preflight **before any staging**, payload download/authentication, staging, update boot and data migration, offline HAO/Intel integration, conditional original OCLP, regeneration of caches/KC/Preboot/snapshot, pre-boot verification, first boot and health check. Retain the previous system until the new one is validated where feasible.

Before an authorized update, dynamically resolve installed and candidate versions and identities, verify provenance and contract differences, rebuild dependent inputs and generate the current plan. A transaction manifest stays stable during execution but does not freeze the next update.

The new target must be compatible before its first normal boot. Do not rely solely on a post-login helper. Research catalog/offering, architecture-specific OTA payload applicability, installer execution and migration separately. Recommend avoiding automatic or uncontrolled staging until validated. A full installer upgrade preserving Data is a useful milestone, **not proof of native OTA**. No assertion of OTA support until demonstrated between two named compatible builds.

## 7. Recovery, integrity and security

Recovery must not depend on the HAO installation being repaired. Rollback must address System snapshots, Data/migrations, Preboot/KCs and HAO receipts; a System snapshot alone does not guarantee recoverability. Test the actual recovery procedure. Preserve file integrity, record hashes; project verification is not Apple's original cryptographic system seal. Document SIP, AMFI, authenticated-root, Secure Boot, T2, FileVault, firmware and other security implications separately. Do not conceal reduced protections. Use authorized Apple sources; do not redistribute Apple proprietary artifacts or private evidence.

**Dynamic security:** apply section 3.1. Distinguish authorization, integrity and real compatibility from historical values. Do not turn experimental restrictions into global policy.

## 8. Validation order and gates

Start with an Intel target without OCLP root patches to isolate HAO. Then validate MacBookPro9,1 (HD 4000, GT 650M, GMUX), an Intel Hackintosh without root patches and one requiring them, and additional CPU/GPU families. T2 and CPUs without AVX require separate explicit feasibility/validation gates. For each configuration: clean install, Setup Assistant/new account, restart, basic hardware/system functionality, regression checks. For update: two compatible builds, preserve accounts/data, verify first boot and exercise recovery. Do not claim universal support from one result.

## 9. Cross-session working protocol

Read the canonical contract at the start of every task. Use [AGENTS.md](../../AGENTS.md), the [roadmap](ROADMAP.md) and the [checkpoint template](HANDOVER.md). Keep a verified chronology and provide focused handovers with the exact source revision, changes, evidence, unresolved risks and next step. For work in progress, compare upstream AIR/ASTC/argument-buffer/Metal solutions against both Intel and NVIDIA paths, not automatic imports. Preserve Build C and any independently verified later baselines; continue ongoing runtime investigations unless a concrete risk requires intervention.

### 9.1 Reporting must accelerate development

**Essential condition: every material report must lead to forward action.** The project's objective is development, not reporting for its own sake. A report, diagnosis, research finding or checkpoint is incomplete if it merely describes what happened without identifying a useful way to continue.

- Explain what changed, what the evidence supports, and its impact on the actual current workstream. Then recommend the most useful concrete next step or solution direction, with technical reasoning and priority. Identify the affected component, relevant source/revision, proposed change or discriminating test, and expected result or decision criterion where applicable.
- For a failure or blocker, investigate a plausible cause and propose a targeted repair, a test distinguishing competing explanations, or a feasible alternative path; do not just repeat the error or recommend the same failed step. If evidence is insufficient, identify the specific missing evidence and how obtaining it advances the work. Label hypotheses as such; never invent a solution or validation merely to fill a report.
- When the scope and authorization permit, carry out useful next actions in the same task and report their actual results. Otherwise deliver a concise, ready-to-use handover to the active responsible session (Current Golden for analysis/development, Current Work for Work implementation). Preserve existing read-only monitoring, authorization, licensing, OCLP/PSP and EFI boundaries. Do not claim a handover was delivered unless confirmed.
- Prioritize changes that accelerate the current work, distinguish immediate actions from future installer/update research, and continue safe independent directions when another is blocked. Do not impose a new reporting ritual, repeat validated tests without reason or interrupt an effective investigation merely to produce a report. Conditional monitoring remains quiet when no material change or useful new action exists.

Project owner approves architecture revisions; update the English and Romanian versions together. This contract does not authorize implementation work by itself.
