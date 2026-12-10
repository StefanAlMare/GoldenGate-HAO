# CORE2 R4 source recovery — incremental verification

[Step-by-step build](../../../BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [R4 dossier](../../../CHECKPOINT-20261210-R4.md) · [Intake and provenance](INTAKE.json) · [SHA-256](SHA256SUMS.txt)

Claude's transfer contains 86 public members in two ZIP archives; all declared member names and sizes reconcile. The manifest additionally lists 218 private rows, 13 hash-only rows and 43 reportedly identical published references. These rows have not all been independently verified and the private archive was not supplied. This is not a release or full source closure.

## Recovered Penryn series
Seven patches exported from the existing local branch, base e0422273, historical head 951851083a0c. All seven SHA-256 digests match the manifest. Git pre/post blob-index chains for 27 files agree with the four previously verified cumulative deltas, with no broken transitions. Apply **either the incremental series or the cumulative series**, never both. No independent binary rebuild or P9 rerun was performed.

| Patch | SHA-256 |
|---|---|
| [0001-CORE2-Penryn-profile-P1-slice-interpreter-only-cmpxc.patch](penryn-series/0001-CORE2-Penryn-profile-P1-slice-interpreter-only-cmpxc.patch) | `69e6092e02b9…` |
| [0002-CORE2-Penryn-profile-P2-slice-JIT-gated-by-SSE42-ATO.patch](penryn-series/0002-CORE2-Penryn-profile-P2-slice-JIT-gated-by-SSE42-ATO.patch) | `044c50380311…` |
| [0003-CORE2-Penryn-guard-in-the-x86-encoder-systemic-emiss.patch](penryn-series/0003-CORE2-Penryn-guard-in-the-x86-encoder-systemic-emiss.patch) | `80e5ecf47374…` |
| [0004-CORE2-C2-04-AOT-caches-for-the-Penryn-profile.patch](penryn-series/0004-CORE2-C2-04-AOT-caches-for-the-Penryn-profile.patch) | `4958c21d769a…` |
| [0005-CORE2-varsniff-reads-VEX-encoded-va_start-XMM-saves-.patch](penryn-series/0005-CORE2-varsniff-reads-VEX-encoded-va_start-XMM-saves-.patch) | `1c960d376fd5…` |
| [0006-CORE2-Penryn-runtime-revision-2-inline-X-pair-atomic.patch](penryn-series/0006-CORE2-Penryn-runtime-revision-2-inline-X-pair-atomic.patch) | `66d73244fe66…` |
| [0007-CORE2-Golden-libhao-series-on-the-Penryn-profile-C2-.patch](penryn-series/0007-CORE2-Golden-libhao-series-on-the-Penryn-profile-C2-.patch) | `e57ed68c8717…` |

Upstream license: [MIT](https://github.com/lythka/hao-runtime/blob/e0422273b6c78d35b065c903c2342cb3205b5286/LICENSE). Owner email was redacted by the exporter; these digests identify exact exported files, not original Git objects.

## XCRUN
[Payload manifest](xcrun/payload-manifest.json), [embed manifest](xcrun/embed/manifest.json) and [embed log](xcrun/embed/embed.log) recovered with verified SHA-256. The three Python tools match upstream 52774882 exactly; pinned links and digests are recorded in INTAKE.json. Do not duplicate upstream code. Manifests record input/output identities, not Apple binaries or an installable payload. The actual generator invocation and private R5/R6/R7 build scripts need sanitized source recovery before reproduction acceptance.

## Remaining recovery
See the explicit inventory in INTAKE.json. SimpleBCM is held pending rights and recovery of the original alpha/EAPOL producer. P2–P9 scripts containing compiled kits and nested tar.gz archives are not blindly published. Recover individual source files and sanitized physical receipts from existing materials, without retesting. Supply the reconciled R83 registry separately. GG-C2-45 remains suspended, PATCH-015 HOLD, PATCH-016 temporary workaround; Safari navigation remains open. No automatic activation.
