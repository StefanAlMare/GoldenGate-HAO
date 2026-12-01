# Golden Gate — HAO | Checkpoint / handover template

[Română](HANDOVER.ro.md) · [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md)

Use after every material task, before switching sessions or starting implementation. An authorized checkpoint may be published in the repository as a bilingual, dated record; private logs and proprietary inputs stay outside the public repository. Do not mark this template itself as a result.

| Field | Fill in |
|:--|:--|
| Contract / canonical commit | GG-ARCH-2.2 / exact SHA read from default branch |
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

The receiving session must re-read current canonical rules and reconcile revisions, scope and evidence before executing. A handover is not automatic execution authorization. Preserve completed evidence and known-good snapshots. If nothing relevant changed, avoid repetitive alerts.

Do not repeat checks without a technical reason; record reused evidence, necessary focused checks and independent work that can continue. A difference from historical identities is not in itself a security blocker.

**Do not end with a report alone.** If the action is authorized, carry it out and record the actual result; otherwise provide a usable handover for Current Golden or Current Work according to responsibility. Avoid generic suggestions, repetitive tests and alerts without new value. Never invent causes or results.
