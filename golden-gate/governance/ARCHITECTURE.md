# Golden Gate — HAO | Architecture contract

> **Binding canonical rule — 2026-12-14:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.md#gg-arch-comun-3-0-r2) and [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy is active under the Chief Architect, without Work/Codex. Direct installation with usable video, including unaccelerated video, precedes MetalPluginName research. R2 supersedes R1; GG-ARCH-2.3, E0 and GG-PUB-1.0 remain binding.

> **Binding operational addendum — GG-PUB-1.0 (2026-12-11):** apply the [publication policy](PUBLICATION-POLICY.md) and its persistent publication state before every handover or publication. The Chief Architect directs architecture and routing, independently audits technical publication, and writes, designs, publishes and verifies the exact owner-approved EN/RO homepage update. Current Golden publishes technical materials and is the sole role authorized to direct Work. Only the designated sender forwards a batch. This decision supersedes earlier conflicting operational assignments.

**GG-ARCH-2.3 · effective 2026-12-02 · E0 rule retained** · [Română](ARCHITECTURE.ro.md) · [Agent entry point](../../AGENTS.md) · [Roadmap](ROADMAP.md)

This is the normative design and working contract for the independent Golden Gate adaptation of lythka's HAO. Universal means capability-based support developed and tested across Intel hardware, not an assertion that all Intel systems already work.

## 1. Scope and invariants

- Clean bootable installer for original Intel Macs and Intel Hackintosh systems; direct assembly onto a blank target, without a finished disk clone. HAO independent of optional original OCLP. Future HAO updates and macOS updates/upgrades with user data preserved, eventually through native Software Update.
- HAO and OpenCore/EFI are the normal compatibility layers under §11. OCLP, PSP and their installed original payloads are immutable, verified inputs. Preserve original macOS by default; direct edits to original Apple files are exceptional. HAO integration wrappers and selection logic do not edit OCLP artifacts. If original OCLP cannot support a target, record the blocker. Never spoof the OS build.
- EFI is exclusively user-controlled, including installation media: report or propose configurations, no automatic writes. Do not modify known-good volumes, EFI, unrelated partitions or branches without specific authorization.
- Preserve validated Build C and later validated snapshots as independent baselines. Do not propagate experimental results or user-specific state into production recipes. Preserve attribution, licenses, and historical evidence.

## 2. Logical layers and ownership

| Layer | Responsibility |
|:--|:--|
| Intel platform foundation | Intel kernel and pinned donors, BootKC/SystemKC/AuxKC where required, boot/Preboot/Recovery and native drivers, kernel–kext–framework compatibility |
| HAO runtime | ARM64/ARM64e to x86_64 execution, loader/JIT/AOT, ABI, thunks/callbacks, dyld/HaoExec, interoperation with native Intel libraries |
| HAO system compatibility | System services/frameworks, Swift/Objective-C/C++, graphics including AIR/Metal/MPS/RenderBox, interface to native and original OCLP components |
| Hardware compatibility | Physical capability inventory, driver selection, original OCLP requirement and conditional integration |
| OpenCore/EFI | Boot/platform/kernel/driver configuration, kext blocking and injection, OpenCore patches; versioned profile, deployment specifically owner-approved |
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
- Follow current upstream HAO revisions and enable controlled independent HAO/macOS updates. Separate discovery, verified inputs, compatibility adaptation, staging, activation and rollback; refresh stale manifests dynamically within the authorized scope. Do not install unverified artifacts, modify original OCLP/PSP or change authentication policy to make a test pass. Any OpenCore/EFI deployment requires specific owner authorization.

Resolve System/Data/Preboot relationships, physical storage, mounted target and active/selected snapshot from current live or offline metadata. Resolve actual accounts and roles dynamically; privilege checks reflect the authorized operation rather than a fixed personal UID/GID. Revalidate the discovered identities before writes; stop the transaction if the target changes or becomes ambiguous. A manifest is immutable during its transaction, not across future legitimate updates. Do not establish trust by merely hashing whatever is installed. Preserve independently verified provenance and genuine format/ABI constraints (including kernel-specific stamped tables), regenerating them for new supported inputs. Permit read-only discovery, builds and isolated experiments on unvalidated configurations without treating experimental success as production acceptance.

## 4. Reproducible recipes and regression control

Reuse upstream `pipeline/`, `patches/`, `contract.json` and their existing formats before adding extensions. Each durable fix must support controlled installed-system application, offline destination application before first boot, and the same operation on a prepared update target.

For OpenCore/EFI also retain the profile manifest, plan and deployment approval under §11.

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
- When the scope and authorization permit, carry out useful next actions in the same task and report their actual results. Otherwise deliver a concise, ready-to-use handover to the active responsible session (Chief Architect for strategic routing and technical coordination; Current Golden for designated technical publication; Curent Codex for delegated general local file operations). Preserve existing read-only monitoring, authorization, licensing, OCLP/PSP and EFI boundaries. Do not claim a handover was delivered unless confirmed.
- Prioritize changes that accelerate the current work, distinguish immediate actions from future installer/update research, and continue safe independent directions when another is blocked. Do not impose a new reporting ritual, repeat validated tests without reason or interrupt an effective investigation merely to produce a report. Conditional monitoring remains quiet when no material change or useful new action exists.

## 10. Controlled evolution and dynamic compatibility

**Permanent owner-approved strategic rule, effective 2026-12-02.** This section supplements GG-ARCH-2.2 and is mandatory across all workstreams and future builds.

### 10.1 Development zero point: Build E0

Finish assembling Build E from verified original sources and perform its first physical boot on MacBookPro9,1. Before any experimental correction, inventory and preserve the complete initial configuration as Build E0: System and Data, Preboot/Cryptex, shared cache, kernel collections and bindings, HAO runtime, stub/interface identities and AOT, installed OCLP/PSP, and a read-only record of EFI. Record the manifest, hashes, logs, actual hardware and source revisions, and an independently recoverable reference. Record the pre-boot state and first-boot results separately. If boot fails, preserve E0 and its failure evidence, identify the first demonstrated incompatibility, and keep validation open. E0 naming is not a hardware PASS. Do not preemptively import historical C/D repairs; reuse verified tools and evidence rather than their repaired payloads. Keep Build C recoverable independently and Build D as backup.

### 10.2 Integrity and native semantics

OCLP and PatcherSupportPkg, including every installed original payload, remain original byte for byte throughout the project. Verify protected content after relevant assembly stages and at final acceptance. Resolve every conflicting write before activation; Local adaptations use HAO or OpenCore/EFI under §11, without editing protected OCLP/PSP payloads. Direct edits to original Apple files are a separately explicitly approved last resort. Preserve native macOS functionality and semantics: a correction must restore expected behavior, not conceal an incompatibility by changing fundamental functionality or weakening security/authentication. EFI is exclusively owner-controlled.

### 10.3 Permanent intervention ledger and active manifest

Record every intervention, even a temporary experiment, failed or withdrawn attempt, with a stable ID/revision, problem, demonstrated cause and proposed/actual solution, affected files/hooks/dependencies and owning layer, hashes before/after (including absence or deletion), real applicability, functional and regression tests, conflicts and superseded fixes, rollback mechanism, actual result and validation stage. Mark unproven causes as hypotheses. Retain the append-only historical evidence separately from the versioned active recipe manifest. The active manifest describes only the applied, reconciled state; failed/withdrawn recipes remain historical evidence, not active inputs.

### 10.4 Differential development and retirement

Do not stack repairs without understanding their interactions. Test each correction or a justified interdependent group against its immediate recorded baseline; compare observed behavior and before/after deltas. When a new solution makes an earlier repair redundant, retire it after regression validation. Roll back failed experiments without residual changes to System, Data, Preboot, shared cache, KC, stubs or AOT, restoring dependent artifacts and verifying recovery. Keep logs, research, backups and failed evidence outside the active system. Preserve verified baselines and do not accumulate unverified modifications.

### 10.5 Dynamic evolution and reproducible target state

Every correction is designed from day one as a reusable versioned offline recipe in the common GG-I01 Install/Update/Repair engine. For each HAO, macOS/Golden, OpenCore, OCLP or PSP update, discover actual versions and hardware capabilities, check ABI/symbol/dependency compatibility, determine whether each active recipe is still necessary, regenerate affected artifacts, retire upstream-resolved fixes after validation, and validate function and rollback/recovery. Historical UUIDs, hashes or offsets are evidence and transaction-scoped integrity guards, not permanent eligibility restrictions. Genuine current ABI/format/security/kernel binding constraints still require verification and regeneration for new inputs. Future compatibility is demonstrated by reconciliation and tests, never assumed.

The entire functional Golden Gate state must be reproducible offline from authentic original components, versioned HAO recipes, owner-approved OpenCore/EFI profiles and any explicitly approved exceptional macOS deltas, with explicit inputs, order and verified outputs, without cloning an already repaired system or relying on undocumented manual interventions. Immediate priority remains clean Build E assembly, first physical boot and preserving E0 before experimental development; no acceptance gate is closed by this addendum alone.

## 11. Two compatibility layers — preserve original macOS, OCLP and PSP

**GG-ARCH-2.3 — mandatory owner decision, effective 2026-12-02.** This rule supersedes every prior formulation that made HAO the sole intervention layer. All other safeguards, acceptance gates, the E0 baseline and the controlled-evolution requirements in §10 remain in force.

- **HAO** is our normal system/userspace compatibility layer: translation, runtime, ABI, loading, service/framework interoperability, graphics and separate compatibility adapters. Prefer changes to project-owned HAO code, data and components over direct changes to original macOS files.
- **OpenCore through EFI** is our second normal compatibility instrument, particularly for preboot, platform, kernel and driver boundaries, or where HAO cannot appropriately resolve the incompatibility. Subject to specific owner authorization, plan and test appropriate OpenCore configuration, blocking incompatible drivers/kexts/modules, adding or injecting compatible kexts, and narrowly scoped OpenCore patches. Prefer a reversible boot-time adaptation over modifying original on-disk Apple binaries. Do not disable required native functionality or weaken authentication/security simply to hide a failure. Verify what the selected OpenCore version and real target actually support.
- **Original integrity:** keep OCLP and PatcherSupportPkg, including their installed original payloads, byte-identical to their authenticated versioned sources. Preserve genuine macOS source payloads and original installed Apple files wherever possible; normal authenticated Apple updates and the documented Intel donor/HAO assembly foundation are distinct from ad hoc edits to original files. The hybrid Intel/HAO system is not a stock Apple installation and must not be described as retaining an authentic Apple system seal merely because the source inputs are genuine.
- **Direct modification of original macOS content is an exceptional last resort, not a third routine intervention layer.** Before proposing it, demonstrate the actual incompatibility, evaluate HAO and OpenCore alternatives and explain why neither is sufficient. Assess semantic, security, update and recovery consequences; obtain separate explicit owner approval for the specific change. A HAO recipe that edits an original Apple binary is not exempt from this rule. Use the smallest justified, versioned, reversible delta; preserve its original preimage. Never extend this exception to OCLP or PSP, or use it to bypass the owner's authorization or falsify build identity.
- **EFI remains owner-controlled.** Maintain a versioned, offline-capable proposed EFI profile and manifest separate from actual deployment. Record OpenCore release, config schema and exact diffs, kext/driver versions and provenance, ordering, real target hardware and ABI/kernel/build applicability, interactions with HAO/OCLP/PSP, security effects, tests and rollback. Preserve the preceding bootable EFI and its independent recovery route. No automatic EFI writes or activation, including on installation media; only the owner may approve a specific deployment. Read-only monitoring may recommend a change, never execute it.
- **One lifecycle, two layers.** GG-I01 remains the common reconciliation engine for Install/Update/Repair; it verifies and plans both HAO recipes and owner-approved EFI profiles without taking control of EFI. Record every actual and proposed intervention in the permanent ledger and distinguish active HAO recipes, active approved OpenCore configuration and explicitly approved exceptional macOS deltas. Reconcile all affected layers for each compatible HAO/macOS/OpenCore/OCLP/PSP update or upgrade; regenerate version-dependent artifacts, retire redundant changes only after regression tests, preserve original inputs and prove rollback. Unknown future builds are unvalidated, not permanently excluded. No unrecorded or speculative stacking of fixes.

Project owner approves architecture revisions; update the English and Romanian versions together. This contract does not authorize implementation work by itself.

## 12. Owner's 5 December 2026 strategy checkpoint — one maintained HAO compatibility variable

This addendum preserves GG-ARCH-2.3 and E0, not a new exception to §11. Build D's broader experiments demonstrated useful functionality but made independent evolution of macOS, OCLP/PSP and HAO harder. Build E is the new development reference: recover functionality through **system-level HAO compatibility**, not edits per application or per binary. Original macOS, OCLP and PSP (including original payloads) are protected inputs; no direct edits are authorized for the current E workstream. OpenCore/EFI remains the separately owner-controlled platform mechanism under §11. Treat changes to HAO-derived caches and APFS/boot metadata as distinct, attributable transaction effects; do not equate an HAO-wrapped system with a stock Apple boot image.

Consolidate useful, demonstrated repairs into one modular, versioned HAO package and a single GG-I01/GG-I07 lifecycle. Reconcile active recipes with hardware, ABI and upstream capabilities dynamically. Retire demonstrated redundant/failed artifacts with dependency checks and reversible transactions; preserve historical sources and evidence outside active paths. Never replace a functional configuration with a speculative collection of historical fixes. Use system boundaries (typed ABI, Metal/provider lifecycle, service contracts) as the unit of repair; avoid app-specific workarounds when a common defect is demonstrated. Do not weaken original security or fabricate success.

Maintain the [living issue register](ISSUES.md) and [Build E chronology](../build-e/CHRONOLOGY.md). Keep stable IDs, scope-specific physical closure, explicit historical PASS and open subissues. Reopen a closed ID on regression. After each meaningful intervention, update only affected issue states and check dependent symptoms separately. Prioritize a bootable, usable, stable desktop before distribution milestones; a boot regression preempts other work. Reuse earlier proofs; expensive rehashes, full builds and cache regeneration are justified only by a real dependency change or concrete integrity concern. Distinguish a reported receipt from independent verification.

The owner directs the project; the Chief Architect (Installer MBP9,1) coordinates priorities, incremental review of the three monitoring streams, architecture and promotion decisions; Claude is the current implementation/research executor. Agent thread/model/effort changes are coordinated rather than opened speculatively. The owner retains physical application/EFI authority. Do not duplicate tasks or claim cross-chat delivery without evidence.

The intended future is independent HAO updates plus macOS updates/upgrades with Data preserved. Universal installer, native Software Update/OTA and upgrade acceptance still require their own physical tests and recovery. No completion claim follows from the present desktop milestone.

---

## Permanent visual identity — owner decision, 9 December 2026

**The original Golden Gate HAO hero is immutable.** Keep the existing file [hero-en.svg](../images/project/hero-en.svg) as the first visual element of the main `README.md`, at its present position and full proportional width. The canonical reference is the exact Git blob `5c601d379a516811e66b0d448e48e8e3567eae23` at commit `49ac0da431a0dd79bfed398d135d5d94f94e0a13`. Preserve the file byte for byte: its 1200 × 340 composition, navy and gold gradients, typography, spacing, original two-tower bridge illustration and exact text:

- INTEL • HAO • RESEARCH
- Golden Gate
- HAO
- A new future for Intel Macs
- Preserve macOS. Adapt HAO. Build to evolve.

The existing separate Romanian hero, [hero-ro.svg](../images/project/hero-ro.svg), Git blob `b1bcc80e23e80f7b64a6d906500f69b639623046`, is likewise preserved byte for byte at the top of `README.ro.md`. This is the established localized asset, not permission to redesign the identity.

Do not redraw, regenerate with AI, crop, recolor, reword, resize out of proportion, move, replace or reinterpret either banner. New milestone graphics, build histories and hardware-specific journeys belong **below** this common identity and should extend its visual language. MacBookPro9,1, Core 2 and every future platform share this identity; each platform may have its own evidence-based development trajectory underneath it.

The owner's homepage direction supersedes the earlier requirement to preserve the generic installer-process graphic: replace that graphic with the actual build-by-build history of problems, demonstrated repairs, regressions and remaining work. Keep the hardware-aware installer objective and the shared HAO architecture visible. Coordinate platform-specific histories with the responsible Installer sessions, without claiming physical qualification of one machine from another's evidence.

Before publishing any homepage or graphic change, verify that both hero blobs and the top-of-page image references are unchanged. Only a separate, explicit owner decision specifically authorizing a change to this identity may supersede this rule. This is a fixed branding asset, not a hard-coded technical compatibility restriction.

## Permanent owner rule — reconcile GitHub with every Claude handover (10 December 2026)

**Coordinated publication — GG-PUB-1.0.** Installer sessions supply the technical delta through the designated sender. Current Golden maintains the shared source inventory, reconciles actual HEAD and publishes EN/RO technical documentation and materials. The Chief Architect prepares the homepage in the same handover, applies the exact owner-approved change and checks the rendered pages and links after technical publication.

Applies to Installer MacBookPro9,1, Installer Core 2 and every present or future Golden Gate installer workstream. Each Claude handover triggers reconciliation of the actual physical platform state, engineering files and public presentation. This is part of the handover, not optional later documentation.

- Audit the canonical default-branch HEAD and the handover against the previous physical checkpoint and claim-to-source/evidence matrix. Reconcile all affected public claims, repairs, regressions, limitations, installed recipes and uninstalled candidates. Distinguish owner-confirmed observations, executor-reported results, source/VM tests and unverified claims; never promote another platform's result or an experiment to physical PASS.
- For each result, publish or reference the exact legally publishable source, ordered deltas, generators, verified inputs/dependencies, build and integration instructions, applicable hardware/build, tests and rollback. Reuse shared sources and existing receipts; update SOURCE-CLOSURE.json and identify exact missing materials, withheld implementation and unresolved reproduction limits. Do not claim reproducibility without usable supporting files. Respect licenses, privacy, original Apple/OCLP/PSP integrity, owner-controlled EFI and existing publication restrictions.
- Current Golden synchronizes EN/RO registers, hardware catalog, technical documentation and their links. The Chief Architect synchronizes the EN/RO homepage and its visual assets. Preserve dated checkpoints and scope physical acceptance to each platform.
- Coordinate shared files, recheck HEAD and reconcile intervening changes before publication. Current Golden verifies the technical commit, paths, links, evidence scope and gaps. The Chief Architect verifies the editorial commit, hero references, public links and text/graphics agreement. Record no-change outcomes and blockers explicitly.
- Keep technical development moving without redundant approval/reporting cycles. A handover with new physical results is not closed as published until the affected public text, graphics and available technical materials agree. Unresolved source gaps stay visible; do not defer truthful scoped reporting.

## Permanent owner decision — maintain a functional baseline for each platform (11 December 2026)

The objective is a complete, usable, reproducible **current HAO** for MBP9,1, Core2 and future platforms, not recreation of every historical experiment. Preserve historical records separately. Missing historical files are not current release blockers unless required by an active component. Explicitly labeled functional reconstruction may replace unavailable originals only with verified equivalent ABI/contract behavior, compilation, integration and scoped regression acceptance.

Every incremental technical Installer handover is first reconciled by the Chief Architect, who enables continued development and designates one publication route; the authorized delta triggers immediate Current Golden reconciliation and verified cumulative publication. Compare the actual installed delta (recipe revisions, carriers, dependencies, source/build receipts, feature and regression evidence) against the last scope-qualified recoverable baseline. Preserve accepted components; integrate the qualified delta into the existing HAO install/update/repair mechanism, separately for each platform. Reuse unchanged PASS evidence, qualify affected functionality and recovery, and never replace the accepted reference with an unqualified installed change, candidate, obsolete patch or probe. If a necessary active source is restricted, supply a lawful local derivation or expose the remaining gap. Current Golden checks sources, builds and tests where possible, updates bilingual instructions and registers, verifies technical publication and hands the facts to the Chief Architect for the homepage. Installer sessions retain technical management; owner retains physical acceptance and deployment/EFI authorization. Keep originals macOS/OCLP/PSP unchanged; re-evaluate compatibility dynamically on HAO/macOS updates, not by freezing historical hashes/UUIDs. If a test fails, preserve the accepted baseline and pursue targeted repair/recovery, continuing independent safe work.

Maintain the [active baseline index](../source-closure/ACTIVE-BASELINES.json) with SOURCE-CLOSURE and existing registers. Publication, installed readback, scoped functionality and complete reproducibility are separate. No change to GG-ARCH-2.3 or authorization boundaries.

## Permanent material lifecycle and continuity

Apply [GG-STORAGE-LIFECYCLE-R1 and the permanent coordination rules](PUBLICATION-POLICY.md#42-permanent-coordination-and-succession) at each material checkpoint. Preserve active dependency closure, authentic original inputs, source/build evidence and recovery; separate shared inputs, private staging and outputs. No retention operation changes the architecture contract, original-file protection, accepted baselines or EFI/deployment authority.

## 13. Common architecture and USB-first installer — 2026-12-14

<a name="gg-arch-comun-3-0-r2"></a>

**GG-ARCH-COMUN-3.0-R2 — binding permanent owner decision.** Fully supersedes mandate R1 of the same subject, including any requirement to complete MetalPluginName research first. Supplements GG-ARCH-2.3, E0 and GG-PUB-1.0 without removing previous safeguards. Only the owner approves canonical amendments.

### 13.1. Installation before acceleration

Installer USB & Update — Strategy is an active workstream parallel to MBP9,1 and Core2 under the Chief Architect. Immediate objective: bootable USB, installation directly on the target, including an authorized empty drive, without preinstalled Golden or dependency on a second computer via SSH. Reuse HAO/Assembler and Intel Recovery through OpenCore, not a finished-system clone. Minimum gate: USB boot, actual hardware and destination discovery, compatible runtime/Intel foundation, storage, keyboard/mouse, usable video **including unaccelerated video**, installation, Setup Assistant, desktop, restart and independent recovery. Virtual before hardware qualification; separate SOURCE PASS, VM PASS and PHYSICAL PASS.

Full accelerated Metal, advanced OpenGL, Continuity, Apple Watch, AirDrop, Weather and Xcode are supplementary modules, not first-install gates. Reuse compatible qualified modules; do not arbitrarily disable verified features. **MetalPluginName / MetalPluginClassName is deferred research, not an installer blocker or general development prerequisite.** Probe 0 only when justified by a concrete issue, on the relevant platform, read-only. Driver loading does not prove coverage of every native process, OpenGL, MTLCompilerService, WindowServer or GMUX.

Research is permissive for new genuine Intel Macs and Hackintoshes, while operations are strict: no artificial rejection by model/SMBIOS, no spoofing of capabilities or promotion of unqualified profiles. MBP9,1 and Core2 are the first references, not already qualified USB installations.

### 13.2. One engine, destination and interface

One Install/Update/Upgrade/Repair/Recovery engine for USB and assisted installation. Reuse HAO producers, detection, recipe applicability and conflicts; qualify the Assembler successor before replacing the existing builder, no two permanent engines. Separate development/CI, simulator and target: verified artifacts and HAO producers needed for local inputs, without imposing Xcode/CLT or a full development environment on the user.

Distinguish ImageTarget (laboratory), DiskTarget (authorized empty whole drive), authorized partition with its own container, and APFSVolumeTarget (separate Golden volume group in an existing container). Resolve System/Data by authorized APFS volume-group identity, never the first volume with Data or System role or by name alone. Verify store/container/group/roles before writes and finalization. No DiskTarget for partition/group-only authorization, shared-container erase, firmlink traversal into unauthorized volumes, or touching Tahoe/Windows/Linux or other installations. Scope Preboot/Recovery and prove preservation of neighbouring systems.

EFI generation/verification in staging only; application, including on USB, remains with the owner. No automatic EFI/NVRAM writes or unauthorized destructive operations. Read-only preflight: identity, capabilities, space, integrity, dependencies and semantic KC/Preboot/Setup Assistant completeness. Exit 0, file size and presence do not prove completeness. Refuse before writing on nonconformity; propagate mandatory finalization errors without false PASS.

GUI is phase two on the same engine: native Intel interface usable without accelerated Metal, displaying hardware, disks/volumes, existing installations, operation, space, confirmations, progress and result. Qualify initial prototype without writes.

### 13.3. Update and maintenance

The first Update function is Golden-over-Golden preserving Data, accounts, applications, documents and settings. Separate HAO/OCLP/PSP updates from changing the macOS build. Dynamically classify reusable, regenerable, upstream-absorbed, incompatible and withdrawn modules. macOS Upgrade and native OTA have their own gates. Incremental USB update: candidate manifest, staging, verification before promotion, recoverable active candidate, no unnecessary reformatting or automatic EFI rewrite.

Verify interruption, insufficient space, same-size corruption, symlinks and repeated application. Coherently reconcile System/Data, Preboot, Cryptex, KCs, runtime and dependencies before first normal boot. A System snapshot alone does not guarantee complete rollback; demonstrate resume, rollback and recovery including Data migration. Do not promote kits, proposals or simulations to physical installations.

### 13.4. Common architecture, originals and security

HAO remains the common foundation; OCLP, PSP and their original payloads are immutable. Original Apple components are protected inputs; prefer solutions without changing them. Inventory existing approved interventions and reevaluate at final stabilization for minimal maintenance; preserve until qualified replacement. Historical exceptions do not authorize new ones. If original HAO requires Cryptex and no feasible alternative exists, use its reproducible producer. For unavoidable additional interventions compare HAO/Cryptex by coverage, performance, security, update and recovery within §11 and separate approval boundaries. No manual post-build cache editing as a production mechanism.

Identity and libhao remain HAO-process entry points. HAO companions/recipes and a separate driver package are evidence-gated options; moving native guards and redirecting out-of-cache callers require demonstration. New kexts only with justification and separate qualification, no preventive generalized memory-patching mechanism or expanded security policy. Do not relax AOT admission or authentication protections for compatibility. Common source where mechanisms are identical, separate artifacts and tests for Penryn/Ivy Bridge, Intel/Kepler/GMUX. No automatic binary import across profiles. Detect actual capabilities and ABI/build/donor/CPU/GPU/firmware contracts. Preserve integrity, provenance and ABI; UUIDs/hashes identify artifacts, not permanently pin a machine, and path and root ownership alone are insufficient trust.

### 13.5. Mandatory coordination

Apply [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.md#gg-gov-installer-usb-r1), [installer strategy](../installer/README.md) and [handover](HANDOVER.md). Installer USB consumes incremental platform profiles, minimum dependencies, supplementary modules, sources/producers, integrity contracts, evidence and recovery through the Chief Architect. Do not duplicate HAO or completed research. No new physical/EFI/deletion authorization and no newly qualified feature claimed by this rule.

### 13.6. Product contract — OCLP integration and portable hardware profiles (2026-12-14)

<a name="gg-installer-product-r4"></a>

**GG-INSTALLER-PRODUCT-ENGINE-R4 — owner-approved direction.** Supersedes conflicting R3 product proposals and earlier installer mandates while retaining qualified technical results and all authorization boundaries of §13. This is the target architecture, not proof of a functioning product.

**One product, two environments:** Golden Gate USB Creator on modern macOS (Intel or Apple silicon) and autonomous Golden Gate Installer in Recovery on the target. Tahoe is a convenient first host, not a permanent requirement. Building USB from Golden itself is a distinct qualification goal; do not artificially remove upstream refusals. Creator dynamically selects the latest authentic, compatible and qualified inputs (macOS, HAO, OCLP, PSP, OpenCore, Golden Gate modules and eligible external contributions), records a coherent manifest, explicitly displays incompatibilities and separates candidates from qualified versions. Do not force a macOS upgrade during engine qualification.

**Genuine Mac:** for eligible models reuse the original OCLP macOS installer builder and EFI generator. Golden Gate augments their outputs with HAO, compatibility recipes, necessary Golden EFI components, the interface and direct assembly of Golden. Verify whether the Apple medium produced by OCLP can host installation of the chosen Golden build; otherwise reuse compatible Intel Recovery and authorized Golden payload. Do not require prior Tahoe installation on the target or assume stock OCLP already supports the Golden build or that all root patches are applied before boot. Do not build a second OCLP.

**Hackintosh:** reuse the same original OCLP selection engine and applicable original PSP payloads. Do not require a universal EFI generator. Boot options: existing working EFI if it can boot Recovery, or manually imported USB EFI (needed when an empty target lacks another qualified boot path). After target detection prepare Golden EFI additions in staging. Explicitly warn of required changes; show differences, retain the original, validate dependencies and conflicts, permit assisted application only through an explicitly authorized owner action or manual integration by the owner. Distinguish USB EFI (before Recovery) from target EFI, boot selection and NVRAM. No automatic overwrite, no physical EFI writes by agents.

**Hardware profile and installation plan:** reuse OCLP/HAO probing and original OCLP selection source without editing OCLP/PSP or duplicating selection tables. First verify how much actual hardware Recovery can see. A target running macOS may export a read-only portable hardware profile to USB (e.g. GG-Hardware-Profile.json), separating actual hardware from declared SMBIOS, without secrets or unnecessary personal identifiers. Include CPU/ISA, PCI/USB, GPU, connectivity, storage, firmware and relevant EFI contracts, source and observation completeness. Where Recovery detection is incomplete, supplement with the verified profile or operator-declared and validated hardware facts; an empty disk does not imply prior macOS access. Reuse existing HAO profile adapters, detector and offline OCLP producer where consistent with original-input protection. If the stock app cannot import the file, an external Golden Gate adapter supplies typed facts to the original selection code without modifying it. Select against the relevant destination build/donor, not blindly against the host/Recovery OS. The resulting plan (e.g. GG-Installation-Plan.json) identifies OCLP patch sets, operations and original inputs, order, HAO modules and EFI delta. Reconfirm identity and differences at boot; where critical facts are missing or conflict exists, refuse the affected operation before writing. Separate offline selection/planning from actual validation and application; do not disable security validations to obtain a plan. Upstream variants containing modified OCLP do not become authorized under this contract.

**One extensible catalog:** reuse HAO schema/recipes and Golden Gate registers. Version kexts, kernel patches, Kernel Add/Patch, drivers/quirks, boot arguments and HAO modules with provenance/licence, producer, hardware, CPU/ISA, kernel/build/donor, dependencies/order/conflicts, integrity, qualification status and recovery. Extend the catalog without rewriting the engine; make eligible contributions available, install only applicable qualified modules. Distinguish minimum boot requirements from acceleration and optional features. Do not promote candidates as active patches.

**Continuity:** retain Go Assembler as the candidate successor to the existing builder until native and VM qualification. Do not require resolution of every graphics issue or destination mode before the first isolated install onto an empty virtual disk. Subsequently qualify APFS coexistence and Golden-over-Golden with Data preserved. The GUI is part of the final product on the same engine, usable without accelerated Metal. Responsibilities and routing remain governed by GG-GOV-INSTALLER-USB-R1. No new approval for physical intervention, security relaxation, technical publication or cleanup.
