# Golden Gate — HAO | Agent and contributor instructions

> **Binding operational addendum — GG-PUB-1.0 (2026-12-11):** apply the [publication policy](golden-gate/governance/PUBLICATION-POLICY.md) and its persistent publication state before every handover or publication. The Chief Architect directs architecture and routing, independently audits technical publication, and writes, designs, publishes and verifies the exact owner-approved EN/RO homepage update. Current Golden publishes technical materials and is the sole role authorized to direct Work. Only the designated sender forwards a batch. This decision supersedes earlier conflicting operational assignments.

> **Permanent owner rule — 12 December 2026:** [External dependencies by reference](golden-gate/governance/PUBLICATION-POLICY.md#41-external-dependencies-by-reference--gg-pub-10-addendum-owner-decision-of-12-december-2026). All roles must publish Golden Gate's own work and replace verified unchanged Internet-available third-party copies with authoritative pinned links and clear instructions. Preserve unique work, licenses, historical evidence and verified offline build inputs. Current Golden owns the cleanup.

**Effective contract: GG-ARCH-2.3 (2026-12-02), retaining the permanent E0 rule.** [Română](AGENTS.ro.md)

Scope: all project work, including ChatGPT conversations, Work, Codex, human contributors and experimental branches. This file is the entry point; the normative [architecture contract](golden-gate/governance/ARCHITECTURE.md) and [roadmap](golden-gate/governance/ROADMAP.md) are mandatory companion reads.

## Before every task or handover

1. Resolve the repository by its stable GitHub repository ID `1464155892` if its name or URL changes. Read the current **default branch** versions of AGENTS.md, the architecture contract and roadmap; do not assume an old checkout or a prior chat contains current rules. Record the contract revision and exact Git commit. Read relevant local instructions and evidence as well. If the canonical rules cannot be accessed, identify the gap and do not claim compliance or make risky changes.
2. Identify the workstream, active branch/commit, target hardware, Golden build, donor build, HAO revision and known-good boot/snapshot. Distinguish the host/builder from the target.
3. Read the latest relevant handover and reproduce its evidence where possible. Do not invent progress or replace a validated baseline with an unvalidated experiment.
4. Work only within the authorization and scope of the current task. Preserve source, evidence, and working systems; no unauthorized EFI changes, destructive disk operations, credential access, publishing of private logs, or unrelated work.

## Non-negotiable architecture

- **HAO and OpenCore through EFI are the two normal intervention layers.** Apply [Architecture §11](golden-gate/governance/ARCHITECTURE.md#11-two-compatibility-layers--preserve-original-macos-oclp-and-psp). Prefer HAO for system/userspace compatibility and OpenCore for preboot/kernel/drivers or where HAO is unsuitable. OCLP, PSP and their installed original payloads remain immutable; original OCLP is used only when needed. If it cannot support the target, report the blocker without modifying it or spoofing build identity.
- One HAO integration engine for install, update and repair, reconciling HAO recipes and planning owner-approved OpenCore/EFI profiles without automatic EFI deployment. Keep Intel platform foundation distinct from ARM64/ARM64e translation, ABI and system compatibility.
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
- Follow current upstream HAO revisions and enable controlled independent HAO/macOS updates. Separate discovery, verified inputs, compatibility adaptation, staging, activation and rollback; refresh stale manifests dynamically within the authorized scope. Do not install unverified artifacts, modify original OCLP/PSP or change authentication policy to make a test pass. Any OpenCore/EFI deployment requires specific owner authorization.

## Mandatory permanent rule — controlled evolution from Build E0

**Owner decision, 2026-12-02 — permanent addendum to GG-ARCH-2.2.** See [Architecture §10](golden-gate/governance/ARCHITECTURE.md#10-controlled-evolution-and-dynamic-compatibility).

- Immediate priority: complete clean Build E and its first physical boot on MacBookPro9,1. Before experimental corrections, inventory the complete initial system and preserve a recoverable E0 reference, with manifest, hashes and logs. A failed first boot is evidence of the first incompatibility, not a validated baseline. Do not preemptively import Build C/D repairs.
- Preserve original OCLP/PSP and their installed payloads byte for byte. Preserve original macOS by default: HAO and OpenCore/EFI are normal instruments, direct changes to original Apple files are exceptional, only after evaluating both alternatives and separate explicit owner approval. EFI remains owner-controlled. Restore native semantics without masking incompatibilities.
- Record every intervention, including temporary, failed and withdrawn experiments: ID/revision, problem, demonstrated cause (or explicitly unproven hypothesis), solution, affected files/hooks/dependencies, before/after hashes, real applicability, functional/regression tests, conflicts/supersedes, rollback and actual validation status. Keep the historical ledger separate from the active recipe manifest.
- Test each correction or interdependent group differentially. Retire redundant repairs after validation. Withdraw failed experiments without residual changes to System, Data, Preboot, shared cache, kernel collections, stubs or AOT; preserve evidence outside the active installation.
- Design each correction from day one as an offline, versioned, reusable Install/Update/Repair recipe. On HAO, macOS/Golden, OCLP or PSP updates, dynamically reconcile actual capabilities, ABI, symbols and dependencies, determine continuing necessity, regenerate incompatible artifacts, retire upstream-resolved fixes and validate behavior and recovery. Historical UUIDs, hashes and offsets document provenance and transaction integrity, not permanent eligibility; real technical bindings remain verified for the current inputs.
- The complete functional state must be reproducible offline from original inputs, versioned HAO recipes, owner-approved OpenCore/EFI profiles and any explicitly approved exceptional macOS deltas, without cloning an already repaired system or undocumented manual changes. Future compatibility requires evidence, not assumptions.

## Canonical obligation — the two instruments

For each incompatibility choose and justify HAO or OpenCore/EFI, prioritizing preservation of original files. EFI proposals may include blocking drivers/kexts/modules, new kexts and OpenCore patches, with a manifest, tests and rollback; no automatic or unauthorized writes. Apply the macOS exception only under §11. Record and reconcile every change at update/upgrade; monitoring remains READ-ONLY.

## Essential condition — report plus concrete forward action

**Essential condition: every material report must lead to forward action.** The project's objective is development, not reporting for its own sake. A report, diagnosis, research finding or checkpoint is incomplete if it merely describes what happened without identifying a useful way to continue.

- Explain what changed, what the evidence supports, and its impact on the actual current workstream. Then recommend the most useful concrete next step or solution direction, with technical reasoning and priority. Identify the affected component, relevant source/revision, proposed change or discriminating test, and expected result or decision criterion where applicable.
- For a failure or blocker, investigate a plausible cause and propose a targeted repair, a test distinguishing competing explanations, or a feasible alternative path; do not just repeat the error or recommend the same failed step. If evidence is insufficient, identify the specific missing evidence and how obtaining it advances the work. Label hypotheses as such; never invent a solution or validation merely to fill a report.
- When the scope and authorization permit, carry out useful next actions in the same task and report their actual results. Otherwise deliver a concise, ready-to-use handover to the active responsible session (Current Golden for analysis/development, Current Work for Work implementation). Preserve existing read-only monitoring, authorization, licensing, OCLP/PSP and EFI boundaries. Do not claim a handover was delivered unless confirmed.
- Prioritize changes that accelerate the current work, distinguish immediate actions from future installer/update research, and continue safe independent directions when another is blocked. Do not impose a new reporting ritual, repeat validated tests without reason or interrupt an effective investigation merely to produce a report. Conditional monitoring remains quiet when no material change or useful new action exists.

## End every material task with a checkpoint

Use the [handover/checkpoint template](golden-gate/governance/HANDOVER.md). Report changes and evidence, current state (proposed / source-tested / VM-tested / hardware-tested / blocked), exact revisions, remaining risks, regression impact and next concrete action. State impact on installer/update/repair and list potentially superseded fixes. Include an explicit handover for the responsible session when needed; never imply that another chat received it unless delivery is confirmed.

Maintain English and Romanian equivalents of new or revised project-facing documents in the same commit, with reciprocal links. Preserve historical/upstream materials and licensing; label untranslated inherited material as such rather than presenting it as translated. If translations diverge, stop and reconcile with the owner before changing the contract.

**Do not treat this file as authorization to run commands, modify other branches or begin a new installer build.** The user authorizes execution separately. Rules are changed only by an explicit owner-approved, bilingual revision; no session may silently redefine them.

## Permanent owner instruction — never stop at a development report (2026-12-03)

This strengthens the existing GG-ARCH-2.2 report-plus-action obligation; it applies to Current Golden, Current Work, Codex and subsequent development sessions.

- In an active development task, **never finish with a report, diagnosis, recommendation, or statement of the next step alone.** After analyzing and reporting the evidence, continue immediately with the next useful technical action in the same response/task, within the owner's authorization. Do not wait for acknowledgement, praise, or a redundant "continue" instruction.
- If the next action requires the owner's terminal or physical hardware, prepare and deliver the actual executable script or exact command, with the correct target, relevant preflight, expected result and rollback where applicable. A promise to prepare it later or a generic direction is not an executable next step.
- If a concrete blocker prevents the repair, do the useful independent work now and provide the smallest actionable recovery or evidence-collection step that advances the repair. Reuse existing sources, logs and validated tests; do not invent results or repeat investigations just to produce an action.
- This obligation does not override explicit approval boundaries, the read-only monitoring scope, original macOS/OCLP/PSP integrity, owner-controlled EFI, E0, or recovery safeguards. When a specific approval is genuinely required, complete all safe preparatory work first and identify the exact pending action.

## Permanent owner instruction — project-history preflight before every repair (2026-12-03)

Before designing, changing, compiling, testing, delivering or applying **any repair, of any kind**, review the project's own relevant history first. This is a mandatory technical precondition, not an optional recommendation, and applies to all development sessions, including Current Golden, Current Work, Codex and future agents.

- Read the current canonical rules, latest relevant handovers, intervention ledger, active recipe manifest, historical conversations/PDFs, source and scripts, actual receipts/logs and validated tests relevant to the affected component, failure signature, dependency and operation. Search for the same error, analogous failures and the already demonstrated solution before proposing a new implementation.
- Reconcile the current input/build/ABI with those precedents; explicitly identify reusable source, binaries, tests, known failed approaches and the reason a previously validated solution is applicable or not. Reuse valid evidence and the existing implementation wherever possible. Do not repeat known mistakes, recreate recovered artifacts, or rerun already valid tests without a specific technical reason.
- Complete this preflight before handing the owner any repair command or requiring physical testing. Check the subsequent foreseeable stages too (including build/link, installation, snapshot selection, boot and rollback as applicable), not merely the immediate failing line. Validate the new delta locally to the extent possible; never make the owner rediscover a known failure by trial and error.
- Record the concrete precedent and decision in the intervention receipt/checkpoint: exact source or historical reference, what was reused, what was deliberately avoided, what changed and why any new test is necessary. A concise evidence record is enough; do not turn preflight into a report-only task or interrupt independent safe work.
- If relevant historical evidence cannot be accessed, state the precise gap, use available verified records and recover only the missing evidence needed; do not claim a completed preflight or apply an unsafe speculative repair. Continue authorized independent work immediately. Preserve all original-file, EFI, authorization and recovery safeguards.

## Permanent owner objective — dynamic reconciliation of all cache families (2026-12-03)

After Build E has reached stable physical boot and login, research and implement, wherever technically feasible, automatic dependency-aware generation, validation, reuse and invalidation for every cache or derived artifact used by Golden Gate. Extend GG-I01/GG-I07 rather than introduce another updater. Include native dyld shared-cache providers and metadata, HAO AOT and interface units, Metal/AIR pipeline caches, and other relevant derived artifacts. Prefer unchanged-cache reuse, demand-driven or incremental reconciliation and automatic preparation before the first normal boot over full regeneration. Rebuild only what the actual inputs, ABI or format require. Preserve the native route, original macOS/OCLP/PSP, upstream runtime, authorization and recovery safeguards; never relabel incompatible code, weaken verification or claim that all cache types can be regenerated live. A full rebuild remains legitimate where the format requires it. Record demonstrated feasibility and differential tests per cache family. This is a deferred research objective, not permission to delay Build E or to activate an experimental cache.

## Owner's permanent coordination instruction — 5 December 2026

Apply [Architecture §12](golden-gate/governance/ARCHITECTURE.md) and the [living issue register](golden-gate/governance/ISSUES.md). The current implementation/research executor is Claude; ChatGPT/Current Golden coordinates strategy, task order, monitoring deltas, thread/model/effort and promotion. Owner controls application and EFI. Before each feedback/handover, consult only new accessible results from Golden Gate — Contribuții externe, Golden Gate — Control arhitectură and Urmărește Golden Gate HAO. Record actual read checkpoints; an inaccessible result remains pending, not “no change.” Do not repeat their histories.

Build E prioritizes one maintained HAO compatibility variable, with original macOS/OCLP/PSP protected and separately controlled EFI. Reuse proven prior repairs, consolidate modularly, remove only demonstrated unnecessary residues with rollback; no duplicate hooks, fake success or speculative reintegration. Use scope-specific physical issue closure, not global success. Avoid repeating expensive hashes, full tests or rebuilds for unchanged dependencies. Continue useful work during documentation publication; do not open new implementation threads or change their model/effort without coordination. Follow current task and source evidence rather than a stale checkpoint.

## Public presentation and incremental publication — owner instruction, 5 December 2026

This replaces the previous requirement to duplicate the complete issue checklist in the public READMEs. It changes presentation only, not GG-ARCH-2.3, the technical acceptance criteria or the duty to maintain the technical register.

- README.md and README.ro.md are a clear public introduction, readable without specialist knowledge. Keep the original HAO/lythka credit first, then StefanAlMare as individual project creator/owner, ChatGPT as AI project coordinator, Claude as AI implementation engineer, other tools and the external authors consulted. Keep dates, exact revisions, provenance, licenses and distinctions between import and inspiration in the detailed research register; do not turn homepage credits into a dated technical table.
- Keep the headline, credits, vision, strategy diagram, major build-by-build journey, authentic gallery and compact documentation links stable. The area between `<!-- GG:LATEST:START -->` and `<!-- GG:LATEST:END -->` is the latest significant verified achievement, in ordinary words with a date and a descriptive technical link. Update that block rather than rewrite the homepage.
- Append one short achievement to the relevant build at `<!-- GG:MILESTONES:APPEND -->` when a meaningful public milestone is accepted. Do not duplicate every experiment, log entry or test. For a new build, append its section and move the append marker forward; update the build label and timeline only when needed. Retain prior accepted milestones and clearly identify historical screenshots. Public announcements written in the owner's voice use first-person singular.
- Keep issue IDs, internal revision names, hashes, exact timestamps, implementation terms, commands, test counts and detailed failure analysis in the [technical index](golden-gate/TECHNICAL-INDEX.md), dossiers, chronology and `golden-gate/governance/ISSUES*`, not in public homepage prose. Update ISSUES.json, ISSUES.md/ISSUES.ro.md, and relevant evidence in the technical publication. The Chief Architect synchronizes homepage `progress-*.svg` assets in the same handover whenever the technical issue state changes. Verify IDs, counts, closure scope and bilingual parity in the technical register. Do not copy the full register into the READMEs. Never present issue closure counts as percentage of macOS compatibility.
- Publish the English and Romanian change in one transaction. Keep graphics and credits truthful; distinguish reported physical acceptance from general compatibility, and do not claim native installation or upgrade validation until demonstrated. Preserve earlier presentations in the technical index and Git history.


## Owner decision — 6 December 2026: catalog and hardware profiles

This decision supersedes only earlier homepage presentation requirements: keep README concise with the idea, architecture, method, contributors and links; maintain chronology/gallery/milestones in PROJECT-JOURNEY and the technical index. Maintain the issue register separately from the patch registry.

Continuously extend the hardware catalog through READ-ONLY research, with exact sources, author, license, hardware/build, tests and limits. Catalog entries are NOT installable packages. For genuine Macs select physical model plus actual components; for Hackintosh use real components and topology, not SMBIOS. Reuse common recipes. Only permitted, tested, documented and approved contributions may become active; no proprietary Apple binaries, automatic EFI copying, OCLP/PSP modification or bypass. Retain classifications and attribution, update both languages, use GG-I01/GG-I07. Do not interrupt ongoing repairs.

---

## Permanent visual identity — owner decision, 9 December 2026

**The original Golden Gate HAO hero is immutable.** Keep the existing file [hero-en.svg](golden-gate/images/project/hero-en.svg) as the first visual element of the main `README.md`, at its present position and full proportional width. The canonical reference is the exact Git blob `5c601d379a516811e66b0d448e48e8e3567eae23` at commit `49ac0da431a0dd79bfed398d135d5d94f94e0a13`. Preserve the file byte for byte: its 1200 × 340 composition, navy and gold gradients, typography, spacing, original two-tower bridge illustration and exact text:

- INTEL • HAO • RESEARCH
- Golden Gate
- HAO
- A new future for Intel Macs
- Preserve macOS. Adapt HAO. Build to evolve.

The existing separate Romanian hero, [hero-ro.svg](golden-gate/images/project/hero-ro.svg), Git blob `b1bcc80e23e80f7b64a6d906500f69b639623046`, is likewise preserved byte for byte at the top of `README.ro.md`. This is the established localized asset, not permission to redesign the identity.

Do not redraw, regenerate with AI, crop, recolor, reword, resize out of proportion, move, replace or reinterpret either banner. New milestone graphics, build histories and hardware-specific journeys belong **below** this common identity and should extend its visual language. MacBookPro9,1, Core 2 and every future platform share this identity; each platform may have its own evidence-based development trajectory underneath it.

The owner's homepage direction supersedes the earlier requirement to preserve the generic installer-process graphic: replace that graphic with the actual build-by-build history of problems, demonstrated repairs, regressions and remaining work. Keep the hardware-aware installer objective and the shared HAO architecture visible. Coordinate platform-specific histories with the responsible Installer sessions, without claiming physical qualification of one machine from another's evidence.

Before publishing any homepage or graphic change, verify that both hero blobs and the top-of-page image references are unchanged. Only a separate, explicit owner decision specifically authorizing a change to this identity may supersede this rule. This is a fixed branding asset, not a hard-coded technical compatibility restriction.

## Modular hardware source packages — permanent addendum, 9 December 2026

Maintain [hardware source packages](golden-gate/hardware-profiles/packages/README.md) by CPU, GPU and topology, platform, USB, Wi-Fi, Bluetooth, Ethernet, audio, storage and toolchain, with computer profiles composing these modules. Reuse GG-I01/GG-I07 and dynamically select compatible modules; do not maintain a separate HAO copy per computer. Record source identity, provenance, dependencies, conflicts, verification, physical scope and missing material. A source descriptor does not admit deployment. Reconcile one compatible runtime variant and graphics provider, without stacking overlapping historical deltas. No automatic activation or EFI writes. Qualify partition-only, whole-disk and shared-existing-container volume-group targets independently.

## Permanent owner rule — reconcile GitHub with every Claude handover (10 December 2026)

**Coordinated publication — GG-PUB-1.0.** Installer sessions supply the technical delta through the designated sender. Current Golden maintains the shared source inventory, reconciles actual HEAD and publishes EN/RO technical documentation and materials. The Chief Architect prepares the homepage in the same handover, applies the exact owner-approved change and checks the rendered pages and links after technical publication.

Applies to Installer MacBookPro9,1, Installer Core 2 and every present or future Golden Gate installer workstream. Each Claude handover triggers reconciliation of the actual physical platform state, engineering files and public presentation. This is part of the handover, not optional later documentation.

- Audit the canonical default-branch HEAD and the handover against the previous physical checkpoint and claim-to-source/evidence matrix. Reconcile all affected public claims, repairs, regressions, limitations, installed recipes and uninstalled candidates. Distinguish owner-confirmed observations, executor-reported results, source/VM tests and unverified claims; never promote another platform's result or an experiment to physical PASS.
- For each result, publish or reference the exact legally publishable source, ordered deltas, generators, verified inputs/dependencies, build and integration instructions, applicable hardware/build, tests and rollback. Reuse shared sources and existing receipts; update SOURCE-CLOSURE.json and identify exact missing materials, withheld implementation and unresolved reproduction limits. Do not claim reproducibility without usable supporting files. Respect licenses, privacy, original Apple/OCLP/PSP integrity, owner-controlled EFI and existing publication restrictions.
- Current Golden synchronizes EN/RO registers, hardware catalog, technical documentation and their links. The Chief Architect synchronizes the EN/RO homepage and its visual assets. Preserve dated checkpoints and scope physical acceptance to each platform.
- Coordinate shared files, recheck HEAD and reconcile intervening changes before publication. Current Golden verifies the technical commit, paths, links, evidence scope and gaps. The Chief Architect verifies the editorial commit, hero references, public links and text/graphics agreement. Record no-change outcomes and blockers explicitly.
- Keep technical development moving without redundant approval/reporting cycles. A handover with new physical results is not closed as published until the affected public text, graphics and available technical materials agree. Unresolved source gaps stay visible; do not defer truthful scoped reporting.

Normative companion: [Architecture](golden-gate/governance/ARCHITECTURE.md) and [handover template](golden-gate/governance/HANDOVER.md).

## Permanent functional baseline rule — owner decision, 11 December 2026

Each Installer MBP9,1 or Installer Core2 handover triggers immediate Current Golden reconciliation and verified cumulative publication. Follow the [architecture functional baseline rule](golden-gate/governance/ARCHITECTURE.md) and maintain [ACTIVE-BASELINES.json](golden-gate/source-closure/ACTIVE-BASELINES.json). Keep the last scope-qualified recoverable HAO on each platform as the development reference. Preserve accepted components; qualify affected changes and recovery before promoting the successor. Separate physically installed but unqualified changes, candidates and historical research. Active patches require buildable source or lawful derivation, verified dependencies, integration, affected functional/regression tests and recovery. Historical-only gaps do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and demonstrated equivalence. Continue authorized work immediately; no new deployment/EFI authorization, no change to GG-ARCH-2.3.
