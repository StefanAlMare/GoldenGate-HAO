# Golden Gate — HAO | Agent and contributor instructions

**Effective contract: GG-ARCH-2.1 (2026-12-01).** [Română](AGENTS.ro.md)

Scope: all project work, including ChatGPT conversations, Work, Codex, human contributors and experimental branches. This file is the entry point; the normative [architecture contract](golden-gate/governance/ARCHITECTURE.md) and [roadmap](golden-gate/governance/ROADMAP.md) are mandatory companion reads.

## Before every task or handover

1. Resolve the repository by its stable GitHub repository ID `1464155892` if its name or URL changes. Read the current **default branch** versions of AGENTS.md, the architecture contract and roadmap; do not assume an old checkout or a prior chat contains current rules. Record the contract revision and exact Git commit. Read relevant local instructions and evidence as well. If the canonical rules cannot be accessed, identify the gap and do not claim compliance or make risky changes.
2. Identify the workstream, active branch/commit, target hardware, Golden build, donor build, HAO revision and known-good boot/snapshot. Distinguish the host/builder from the target.
3. Read the latest relevant handover and reproduce its evidence where possible. Do not invent progress or replace a validated baseline with an unvalidated experiment.
4. Work only within the authorization and scope of the current task. Preserve source, evidence, and working systems; no unauthorized EFI changes, destructive disk operations, credential access, publishing of private logs, or unrelated work.

## Non-negotiable architecture

- **HAO is the sole locus for our compatibility adaptations.** Keep OCLP, PatcherSupportPkg and original upstream OCLP payloads immutable; version and verify them. Original OCLP may be invoked only when required. Conflicts belong in the HAO integration layer; if original OCLP cannot support a target, report a blocker rather than patching it or spoofing build identity.
- One HAO integration engine for install, update and repair. Keep Intel platform foundation distinct from ARM64/ARM64e translation, ABI and system compatibility.
- Detect actual target hardware and capabilities, not only declared SMBIOS. No artificial model restrictions; keep evidence-based CPU/instruction, GPU, boot, donor and driver checks. Unknown means unvalidated.
- All production fixes must be reproducible and usable offline against a destination system before first boot. Use existing upstream pipeline/recipe/contract mechanisms before adding parallel tooling.
- Every fix has inputs and SHA-256, revision, applicability, ownership, dependencies/order, conflicts, supersedes, pre/post checks, rollback and evidence. Repeated application must be safe. Separate diagnostics and local cache seeds from durable fixes.
- Preserve Build C as regression reference and subsequent verified snapshots. Never promote source-only or test-only results to physical-boot PASS. Reevaluate redundant fixes only after regression tests.
- Installer is direct assembly on the target disk, not a cloned finished image. No automatic EFI writes. Native Software Update is a research goal, not a delivered feature: preflight before staging, HAO and Intel foundation before normal first boot, independently recoverable System/Data/Preboot.
- Use only authorized Apple sources; do not redistribute proprietary Apple payloads, private logs, serials or disk images. Document security reductions and license/credit obligations.

## Mandatory development policy

**Mandatory policy: dynamic security, updates and development velocity.** Security must enable legitimate development and updates, not freeze a historical machine state.

- Discover the actual authorized target, OS/build, runtime/ABI, hardware, volume group, snapshot, paths and account/role at run time. Do not hard-code a developer's UID/GID, UUID, disk identifier, machine, old snapshot, runtime hash or upstream revision as a permanent eligibility gate. Keep exact identities and hashes as evidence, provenance and transaction-scoped guards. Put real version-specific constraints in versioned manifests/contracts.
- For an authorized update, discover current and candidate versions, verify provenance and integrity against trusted sources, evaluate actual ABI/capability changes, regenerate dependent artifacts and reconcile the plan/receipt. A historical mismatch alone calls for reconciliation, not a forced downgrade, a newly hand-written script or another redundant confirmation. Do not silently trust arbitrary bytes. Preserve real authorization, authentication, code identity, access controls and technical compatibility checks; do not weaken a kernel-specific UUID/offset binding, regenerate it for the actual kernel instead.
- Checks must be proportionate to the risk and the changed interface. Reuse valid passing evidence; do not repeat entire test matrices without a concrete reason. Do not impose an artificial serial chain on independent work. Continue safe authorized diagnostics, source work, builds and isolated tests while another path is blocked. Suspend only the affected unsafe write or activation for a concrete trust, target, integrity or compatibility risk, explain the exact condition and pursue a safe way forward. Production and first-boot acceptance gates remain in force.
- Follow current upstream HAO revisions and enable controlled independent HAO/macOS updates. Separate discovery, verified inputs, compatibility adaptation, staging, activation and rollback; refresh stale manifests dynamically within the authorized scope. Do not install unverified artifacts or modify original OCLP/PSP, EFI or authentication policy to make a test pass.

## End every material task with a checkpoint

Use the [handover/checkpoint template](golden-gate/governance/HANDOVER.md). Report changes and evidence, current state (proposed / source-tested / VM-tested / hardware-tested / blocked), exact revisions, remaining risks, regression impact and next concrete action. State impact on installer/update/repair and list potentially superseded fixes. Include an explicit handover for the responsible session when needed; never imply that another chat received it unless delivery is confirmed.

Maintain English and Romanian equivalents of new or revised project-facing documents in the same commit, with reciprocal links. Preserve historical/upstream materials and licensing; label untranslated inherited material as such rather than presenting it as translated. If translations diverge, stop and reconcile with the owner before changing the contract.

**Do not treat this file as authorization to run commands, modify other branches or begin a new installer build.** The user authorizes execution separately. Rules are changed only by an explicit owner-approved, bilingual revision; no session may silently redefine them.
