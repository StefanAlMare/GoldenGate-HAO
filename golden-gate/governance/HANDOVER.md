# Golden Gate — HAO | Checkpoint / handover template

> **Binding operational addendum — GG-PUB-1.0 (2026-12-11):** apply the [publication policy](PUBLICATION-POLICY.md) and its persistent publication state before every handover or publication. Chief Architect directs architecture, routing and owner-approved visual/editorial changes and independently audits publication. Current Golden alone coordinates and directly invokes Work when justified, and remains the sole operational publisher. Only the sender explicitly designated for each batch forwards it. Work cannot design, edit protected presentation autonomously, run Claude technical development or self-approve. This decision supersedes conflicting older operational role/routing instructions, not GG-ARCH-2.3, E0 or authorization boundaries.

[Română](HANDOVER.ro.md) · [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md)

Use after every material task, before switching sessions or starting implementation. An authorized checkpoint may be published in the repository as a bilingual, dated record; private logs and proprietary inputs stay outside the public repository. Do not mark this template itself as a result.

| Field | Fill in |
|:--|:--|
| Contract / canonical commit | GG-ARCH-2.3 / exact SHA read from default branch |
| Date and responsible workstream / receiving session | UTC or offset-aware date; HAO / installer / update / validation |
| Scope and authorization | What is allowed, what must remain unchanged |
| Source branch / commits | Before and after SHAs; upstream revisions |
| Target / host | Physical hardware, declared SMBIOS separately, CPU/GPU; builder if applicable |
| Build matrix | Golden, donor, HAO, original OCLP/PSP, KDK/metallib where relevant |
| Dynamic discovery and security | Discovered target/roles, provenance, legitimate UID/UUID/hash/revision changes, reconciled plan, transaction-scoped checks and concrete risk if blocked |
| Baseline and rollback | Known-good snapshot and recoverable System/Data/Preboot |
| Result status | Proposed / source-tested / VM-tested / hardware-tested / blocked |
| Changes | Recipe IDs/revisions, file ownership, dependencies, conflicts, supersedes |
| Evidence | Commands/test IDs, exact outputs/hashes and evidence links; redact private data |
| Regression and limits | What passed, failed or was not tested; no unsupported PASS |
| Installer / update / repair impact | Offline applicability, before-first-boot requirements, migration/rollback implications |
| Next concrete action (mandatory) | Prioritized technical recommendation; component, change/test or alternative, rationale, expected result and decision criterion; if blocked, specific missing evidence and how to obtain it |
| Handover destination | Responsible session or person; deliverable to copy if no direct delivery |

## Mandatory E0 / controlled-evolution fields (2026-12-02)

In addition to the fields above, apply the permanent owner-approved [GG-ARCH-2.2 §10](ARCHITECTURE.md#10-controlled-evolution-and-dynamic-compatibility) rule to every intervention, including failed, temporary and withdrawn experiments.

| Field | Fill in |
|:--|:--|
| E0 / immediate baseline | Full pre-correction inventory, manifest/hash/log references and independent recovery; first physical boot result separately, first demonstrated failure if not bootable |
| Permanent ledger | Stable intervention ID/revision, problem, demonstrated cause or unproven hypothesis, proposed/actual solution, files/hooks/dependencies and owner |
| Differential delta | Before/after hashes including absent/deleted paths; actual applicability; exact change set relative to preceding baseline |
| Active manifest | Recipe versions and order, active/held/withdrawn/superseded status; separate historical ledger; conflicts resolved before activation |
| Original integrity / native semantics | OCLP/PSP including installed payload verification before and after; native macOS behavior restored; EFI unchanged unless separately owner-authorized |
| Functional and regression evidence | Differential tests, actual results and stage of validation; distinguish preflight, offline assembly, first physical boot and production acceptance |
| Withdrawal / recovery | Rollback procedure and verification of no residual changes in System, Data, Preboot/Cryptex, cache, KC, stubs or AOT; preserve historical evidence independently |
| Update reconciliation | Actual versions/capabilities/ABI/symbols/dependencies, ongoing recipe necessity, incompatible artifacts regenerated, upstream-resolved and redundant recipes retired after tests; verified recovery |
| Reproducibility | Versioned original inputs and HAO recipe manifest, owner-approved OpenCore/EFI profiles and any explicitly approved exceptional macOS deltas for the shared offline Install/Update/Repair engine, no repaired-system clone or undocumented manual changes |

Immediate priority: complete Build E and conserve E0 before experimental correction. First boot failure must be preserved and diagnosed, not reported as validation. Record and retire failed/redundant experiments without residuals; do not promote historical UUID/hash/offset values to permanent eligibility gates.

## Mandatory GG-ARCH-2.3 fields — the two layers

| Field | Fill in |
|:--|:--|
| Layer selection | HAO or OpenCore/EFI; rationale, alternatives, native semantics preserved |
| OpenCore/EFI profile | Release/config schema, diffs/hashes, kexts/drivers, order, applicability, conflicts, bootable EFI backup, test and specific approval; no automatic writes |
| macOS/OCLP/PSP integrity | Originals and provenance before/after; distinguish authentic inputs from assembled hybrid state |
| macOS exception | Only if necessary: proof both layers are insufficient, separate explicit approval, minimal delta, original preimage, security/update impact and rollback; never OCLP/PSP |
| Reconciliation | Ledger and active manifest for both layers, OpenCore/HAO/macOS/OCLP/PSP revisions, regenerated dependencies, retirement and regression verification |

The receiving session must re-read current canonical rules and reconcile revisions, scope and evidence before executing. A handover is not automatic execution authorization. Preserve completed evidence and known-good snapshots. If nothing relevant changed, avoid repetitive alerts.

Do not repeat checks without a technical reason; record reused evidence, necessary focused checks and independent work that can continue. A difference from historical identities is not in itself a security blocker.

**Do not end with a report alone.** If the action is authorized, carry it out and record the actual result; otherwise provide a usable handover for Current Golden or Current Work according to responsibility. Avoid generic suggestions, repetitive tests and alerts without new value. Never invent causes or results.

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

## Mandatory problem-register and cleanup delta — 5 December 2026

| Field | Required content |
|---|---|
| Issue IDs | Before/after status for affected GG-ISSUE IDs, scope, physical/isolated/historical distinction; reopen on regression |
| Shared cause / dependencies | Proven boundary and separately measured dependent symptoms; unresolved attribution |
| Residual artifacts & cleanup | Active necessary / superseded / failed / rollback / unknown, path, evidence, dependency check, withdrawal and rollback; retain useful historical sources off active paths |
| Proportional verification | Reused receipts, actual changed dependencies, reason for any expensive rehash/rebuild or repeated test |
| Coordination | Existing/new Claude thread, general chat model, thread model, Effort, Ultracode ON/OFF; actual incremental monitoring read checkpoints and pending gaps |
| Publication | Bilingual chronology and register delta; no unsupported status, private raw logs or Apple payloads |

Keep working toward the next executable action. Do not use documentation or a full audit to interrupt a safe, active intervention.

## Mandatory publication reconciliation — every Claude handover (10 December 2026)

**Centralized execution — owner decision, 10 December 2026.** Current Golden alone coordinates and executes repository reconciliation and publication for both platforms. Installer MBP9,1 and Installer Core2 remain responsible for their respective technical management and Claude development, and send each incremental handover, source and evidence delta to Current Golden without independently duplicating publication. Current Golden maintains one shared source-closure inventory, coordinates common dependencies, audits the actual canonical HEAD and publishes the bilingual written, visual and technical delta atomically. The obligation of reconciliation after each Claude handover remains unchanged; only the operational responsibility for publication changes. The owner retains strategic decisions, physical validation and all authorization boundaries. This assignment does not authorize implementation, EFI writes, or publication of restricted materials.

| Field | Fill in |
|:--|:--|
| Current physical delta | Platform, prior/new checkpoint; owner-confirmed vs executor-reported; repaired, regressed, pending and uninstalled candidates |
| GitHub preflight | Canonical HEAD and affected claim/source/evidence rows; existing files reused, exact missing files and publication restrictions |
| Technical publication | Source, generator, build/integration, dependencies, tests, rollback, registry and source-closure links; scoped limits |
| Visual and written reconciliation | Bilingual homepage, achievement lists, journey, chronology, registers, profiles/modules and affected SVGs checked against the same physical state |
| Cross-installer coordination | Installer delivers the technical delta; Current Golden executes shared publication, coordinates common sources, avoids duplicate requests and confirms the commit; next action |
| Publication receipt | Previous/new commit or no-change/blocked reason; changed paths; bilingual parity, references/counts, text/graphic consistency; original hero blob checks |

Follow the permanent 10 December rule in [Architecture](ARCHITECTURE.md). Publication status and physical qualification are separate.

## Required functional delta with every Installer handover (11 December 2026)

Extend this existing handover, not a second reporting ritual. For each changed active recipe/carrier include actual old/new revision and installed readback, exact ordered source/delta and dependencies or lawful derivation, compiler/SDK/build command/result, scoped functional/regression evidence and limits, integration and rollback. Reference passing unchanged evidence; list withdrawn/superseded candidates and any unqualified installed changes separately. Current Golden immediately reconciles [ACTIVE-BASELINES](../source-closure/ACTIVE-BASELINES.json), SOURCE-CLOSURE and affected public build/use instructions and verifies the commit. Advance the accepted reference only after qualification. Do not recollect historical originals unless required by an active producer.
