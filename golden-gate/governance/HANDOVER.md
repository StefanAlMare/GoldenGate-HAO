# Golden Gate — HAO | Checkpoint / handover template

> **Binding canonical rule — 2026-12-14:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.md#gg-arch-comun-3-0-r2) and [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy is active under the Chief Architect, without Work/Codex. Direct installation with usable video, including unaccelerated video, precedes MetalPluginName research. R2 supersedes R1; GG-ARCH-2.3, E0 and GG-PUB-1.0 remain binding.

> **Binding operational addendum — GG-PUB-1.0 (2026-12-11):** apply the [publication policy](PUBLICATION-POLICY.md) and its persistent publication state before every handover or publication. The Chief Architect directs architecture and routing, independently audits technical publication, and writes, designs, publishes and verifies the exact owner-approved EN/RO homepage update. Current Golden publishes technical materials and is the sole role authorized to direct Work. Only the designated sender forwards a batch. This decision supersedes earlier conflicting operational assignments.

[Română](HANDOVER.ro.md) · [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md)

Use after every material task, before switching sessions or starting implementation. An authorized checkpoint may be published in the repository as a bilingual, dated record; private logs and proprietary inputs stay outside the public repository. Do not mark this template itself as a result.

## Mandatory copyable handover and receipt

**GG-HANDOVER-FORMAT-PERMANENT — owner rule.** Every handover, mandate, addendum or return receipt intended for another participant must be complete inside one copyable text block (a writing block where available, otherwise a fenced plain-text block). Put title/stable ID, **Sender**, **Recipient** (exact role/conversation name), date, status and scope/authorization at the beginning. Include result or instruction, evidence references, limitations/HOLD, decision and next concrete action. Include the explicit publication-route decision where relevant. Do not leave required instructions outside the block. The owner must be able to copy the whole handover with one action. A document explicitly designated as an executable mandate is the task itself; do not require a separate "My request" field. A receipt, proposal or draft does not grant execution authority. No handover overrides separately required physical, EFI, destructive-operation, visual or governance approval. Distinguish prepared, sent, received and executed. Follow [permanent coordination and retention](PUBLICATION-POLICY.md#42-permanent-coordination-and-succession); each material technical handover adds the input/output and retention manifest, peak storage budget when relevant, canonical active dependencies, archive references and HOLD release conditions. Keep bulky data at source.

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
| Incremental retention receipt (mandatory) | KEEP ON SSD / ARCHIVE / DELETE CANDIDATE / HOLD: only changed paths/identities, consumers, rationale, persistent restore contracts and release conditions; storage delta, eligible GitHub materials and SOURCE-CLOSURE gaps; “No retention changes” if none. Does not authorize deletion. |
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

The receiving session must re-read current canonical rules and reconcile revisions, scope and evidence before executing. Only an explicitly executable mandate is a task within its authorized scope; an informational handover is not automatic execution authorization. Preserve completed evidence and known-good snapshots. If nothing relevant changed, avoid repetitive alerts.

Do not repeat checks without a technical reason; record reused evidence, necessary focused checks and independent work that can continue. A difference from historical identities is not in itself a security blocker.

**Do not end with a report alone.** If the action is authorized, carry it out and record the actual result; otherwise provide a usable handover for the responsible role under the canonical publication and coordination policy. Avoid generic suggestions, repetitive tests and alerts without new value. Never invent causes or results.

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

**Coordinated publication — GG-PUB-1.0.** Installer sessions supply the technical delta through the designated sender. Current Golden maintains the shared source inventory, reconciles actual HEAD and publishes EN/RO technical documentation and materials. The Chief Architect prepares the homepage in the same handover, applies the exact owner-approved change and checks the rendered pages and links after technical publication.

| Field | Fill in |
|:--|:--|
| Current physical delta | Platform, prior/new checkpoint; owner-confirmed vs executor-reported; repaired, regressed, pending and uninstalled candidates |
| GitHub preflight | Canonical HEAD and affected claim/source/evidence rows; existing files reused, exact missing files and publication restrictions |
| Current Golden technical receipt | For each computer and issue: symptom, result, remaining work, configuration and evidence level. Public commit, EN/RO parity and verified direct links to source, build, use, verification, evidence and recovery. List exact gaps. |
| Homepage handover | The Chief Architect writes and prepares the EN/RO update in the same handover. After technical publication, check the links, apply the exact owner-approved change and verify rendering, heroes and the editorial commit. |
| Cross-installer coordination | Installer delivers the technical delta; Current Golden executes shared publication, coordinates common sources, avoids duplicate requests and confirms the commit; next action |
| Publication receipt | Link the technical commit and, when the homepage is affected, the verified editorial commit. Record changed paths per commit and remaining gaps. |

Follow the permanent 10 December rule in [Architecture](ARCHITECTURE.md). Publication status and physical qualification are separate.

## Required functional delta with every Installer handover (11 December 2026)

Extend this existing handover, not a second reporting ritual. For each changed active recipe/carrier include actual old/new revision and installed readback, exact ordered source/delta and dependencies or lawful derivation, compiler/SDK/build command/result, scoped functional/regression evidence and limits, integration and rollback. Reference passing unchanged evidence; list withdrawn/superseded candidates and any unqualified installed changes separately. Current Golden immediately reconciles [ACTIVE-BASELINES](../source-closure/ACTIVE-BASELINES.json), SOURCE-CLOSURE and affected public build/use instructions and verifies the commit. Advance the accepted reference only after qualification. Do not recollect historical originals unless required by an active producer.

## Mandatory batch protocol and fields — all workstreams

Current contract: GG-ARCH-2.3 + GG-ARCH-COMUN-3.0-R2 + GG-PUB-1.0, current default-branch commit. Before a Claude mandate: external checkpoints actually read, verified revisions, access gaps, decisions and acceptance tests. MBP9,1/Core2/Installer USB workstream; minimum boot dependencies vs supplementary modules; routing and explicit authorization, evidence and retention.

- LOCATE FIRST: Reader/MCP immediately; if unavailable, direct traversal of Google Drive ChatGPT Project Bridge/<category>/<date>/<batch> where authorized access exists. Strip only ChatGPT-Live/. Identify name, BYTES and available SHA-256; empty search does not prove absence.
- LOCATE RETRY: same traversal/relisting every 30 s for at most 900 s; global search only as fallback. If the environment cannot retry, disclose the actual limitation; no claim of background waiting. On stopping report the exact failure.
- ANALYZE AT SOURCE: list/find/member-info/chunk/range/read only required fragments and ZIP members at source. FULL TRANSFER only if source-side format analysis is impossible, with justification. READ CONTENT, NOT METADATA: read relevant content before responding; distinguish declared digest from actual recomputation.
- Respect DO NOT FORWARD TO CURRENT GOLDEN. Publish only authorized eligible projections; no raw private exports.
