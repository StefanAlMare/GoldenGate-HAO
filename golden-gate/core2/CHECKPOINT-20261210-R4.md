# CORE2 — R4 checkpoint, 10 December 2026

[Step-by-step build](BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](CHECKPOINT-20261210-R4.ro.md) · [Core 2 dossier](README.md) · [Chronology](CHRONOLOGY.md) · [Claim/evidence matrix](R4-CLAIM-EVIDENCE.json)

**Source and evidence intake, not a release.** Claude R4 handover, 02:35 EET. ASUS P5Q / Q9300 / GTX 780 Ti, Golden 26B131, HAO Penryn 9518510, reported Cryptex R6E and r5e identity. E0, R3 history and the P9 Tahoe qualification are preserved.

Package audit: 80/80 internal SHA-256 entries match; 75 text files archived, 5 compiled artifacts excluded. ZIP SHA-256 computed locally; no external R4 checksum supplied. The separate private diagnostic archive was not supplied. Handover confirmations are executor/owner reports, not an independent hardware rerun or full reproducibility proof. No recipe is admitted to automatic activation.

[R4 handover](archive/source-review/R4/GG-C2-HANDOVER-CHATGPT-R4.md) · [Historical R78 registry](archive/source-review/R4/GG-C2-PATCH-REGISTRY.json) · [Historical R4 profile](archive/source-review/R4/GG-C2-HARDWARE-PROFILE.json) · [Integrity inventory](archive/source-review/R4/PUBLICATION-INTEGRITY.json) · [R4 source archive](archive/source-review/R4/README.md).

## Claim → files → evidence → exact recovery request

**Rule:** each public claim has an ID and references. Historical scripts are not commands to execute; reconcile input hashes for the target build. Recovery requests identify existing Claude deliverables, not repeated hardware tests.

### ISS-037 — Owner EFI / SimpleBCM

**Wi-Fi on BCM94360 reported recovered** — `OWNER_CONFIRMED_IN_R4`.

Files: [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh) · [GG-C2-18-VERIFICA-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA-IMAC.sh) · [GG-C2-HANDOVER-CHATGPT-R3.md](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md).

**Exact recovery request:** Exact SimpleBCM 5544E0D3 source checkout/revision, original upstream revision, local diff (or entire original added source), build command/SDK/flags, license and full SHA-256 of binary starting 1239cc0c; non-private Kernel/Add fragment (dependencies/order/kernel interval, never full EFI); existing GG-C2-18 `verifica-golden-*` report including `2-wifi.txt` and recorded 19:42 connection confirmation.

### ISS-038 — PATCH-010

**NTFS read-write reported on Windows volume; FAT/exFAT/EFI separately unqualified** — `OWNER_CONFIRMED_NTFS_RW_ONLY`.

Files: [GG-C2-17-REPARA-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-17-REPARA-IMAC.sh) · [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh) · [GG-C2-12-FS-IMAC.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-12-FS-IMAC.sh) · [GG-FSKIT-F-R1.command.txt](../build-e/r4-source/historical/scripts/GG-FSKIT-F-R1.command.txt) · [GG-NTFS-GUARD-R3.command](../build-e/r6e-source/export/data/ntfs-guard-r3/GG-NTFS-GUARD-R3.command) · [gg-ntfsd.c](../build-e/r6e-source/export/data/ntfs-guard-r3/gg-ntfsd.c) · [ggntfs_core.h](../build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_core.h) · [ggntfs_util.c](../build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_util.c).

**Exact recovery request:** Exact hashes of the F-R1 and NTFS-GUARD-R3 five input files used by GG-C2-17 (reuse matching published sources), emitted fr1.sh/c2fs.sh or generation receipt, GG-C2-17 `REPARA-*` and `repara-golden-*` receipts and `chitanta-*.txt`, GG-C2-18 `1-fs-dyld.txt`, owner NTFS read-write evidence at 21:51; macFUSE 5.5.0 official provenance and approved non-private Kernel/Add fragment; ntfs-3g 2026.9.28_0 Portfile, variants, patch/source checksums and build receipt. FAT/exFAT/EFI and rollback receipts only if already observed.

### ISS-044 — PATCH-012 / PATCH-015 HOLD

**ARM64 app integration on Data, seven apps reported; protected four-app stage not applied** — `APPLIED_PARTIAL_REPORTED`.

Files: [GG-C2-21-LANSATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-21-LANSATOR.sh) · [GG-C2-21-LANSATOR-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-21-LANSATOR-IMAC.sh) · [GG-C2-22-SIP4.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-22-SIP4.sh) · [GG-C2-16-LSSLICE-IMAC.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-16-LSSLICE-IMAC.sh) · [GG-HAO-ARM64-LS-SLICE-R2.command](../build-e/r6e-source/export/scripts/xcode/GG-HAO-ARM64-LS-SLICE-R2.command) · [gg_lsinv.py](../build-e/r6e-source/export/tools/xcode/gg_lsinv.py) · [gg_root_install.sh](../build-e/r6e-source/export/tools/xcode/gg_root_install.sh).

**Exact recovery request:** Exact LS-SLICE r2b source/payload2 tree manifest, generator and compile/signing receipt for x86_64 HAO slice (verify Penryn), exact script hashes, GG-C2-16 --apply and GG-C2-21 `lansator-*.txt`, `tipuri.txt` / handler before/after TSV, affected app list and launch/rollback observations. Do not apply PATCH-015; request only its retained plan and receipt of non-application, not modified protected Apple binaries.

### ISS-045 — PATCH-014

**xcrun and clang reported working; not full Xcode qualification** — `OWNER_CONFIRMED_IN_R4`.

Files: [GG-C2-20-XCRUN.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-20-XCRUN.sh) · [GG-C2-20-XCRUN-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-20-XCRUN-IMAC.sh) · [linii.txt](archive/source-review/R4/C2-06/E0/kit/xcrun-r1/linii.txt) · [xcrun_main-typed-entry-R1.diff](../build-e/r3-source/export/R3-active/00-hao-core/original-patches/xcrun_main-typed-entry-R1.diff) · [CORE2-PENRYN-SOURCE.manifest](CORE2-PENRYN-SOURCE.manifest).

**Exact recovery request:** Exact XCRUN-HAO R5 stub generator/build source and invocation producing xcrun/ar/actool (including 78 ar and 16 actool aliases), SDK/compiler/flags/signing, generator for linii.txt, original authorized local-input hashes and produced hashes/CDHashes. GG-C2-20 `xcrun-*.txt` transaction with snapshot/bless and actual xcrun/clang witness at 20:22, plus approval/rollback receipt. Do not send original or modified Apple binaries; recover generation contract.

### ISS-046 — PATCH-013

**Repeated dyld ENOENT message reported removed** — `REPORTED_CONFIRMED_AFTER_REBOOT`.

Files: [GG-C2-17-EXTRA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-17-EXTRA.sh) · [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh).

**Exact recovery request:** GG-C2-17 `repara-golden-*` including `dyld-xcrun.txt` and the existing before/after fs_usage and link readback; GG-C2-18 `1-fs-dyld.txt` after reboot; exact scope of rollback and link target. No new test if the receipt exists.

### ISS-039 / ISS-047 — PATCH-016

**JavaScriptCore JIT and RegExp JIT disabled as a workaround; OCC reported recovered** — `WORKAROUND_APPLIED_NOT_NATIVE_JIT_FIX`.

Files: [GG-C2-23-OCC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-23-OCC.sh) · [GG-C2-24-JSC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-24-JSC.sh) · [GG-C2-24b-JSCPROBA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-24b-JSCPROBA.sh) · [gg-jschost.c](archive/source-review/R4/C2-06/E0/kit/jsc-host/gg-jschost.c).

**Exact recovery request:** GG-C2-24 `jsc-*.txt`, `jscproba-*.txt`, exact gg-jschost compile receipt and applied plist/script hashes; existing OCC cache/launch report `occ-golden-*`, `rez.txt`, `2-mers-*`, `3-cache-occ.txt` and 22:35 owner confirmation. Keep native non-AVX JIT issue open; no permanent success label.

### ISS-051 — No patch

**Menu click delay attributed to third-party AppleMonitorCenter event tap** — `OWNER_CONFIRMED_IN_R4`.

Files: [GG-C2-26-MENIU.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-26-MENIU.sh).

**Exact recovery request:** GG-C2-26 `meniu-golden-*`, `spindump-sistem.txt`, `jurnal.txt`, `ps.txt`, `hao.txt` and the existing owner before/after observation with third-party app state. No system patch.

### ISS-052 — PATCH-018

**MacPorts system account repaired; port/Python/pip/Git command output supplied by owner** — `REPORTED_REPAIRED`.

Files: [GG-C2-28-MACPORTS-USER.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-28-MACPORTS-USER.sh) · [GG-C2-28-MACPORTS-USER-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-28-MACPORTS-USER-IMAC.sh) · [MACPORTS-20261210-OWNER-EXCERPT.txt](evidence/MACPORTS-20261210-OWNER-EXCERPT.txt).

**Exact recovery request:** GG-C2-28 `macports-user-*.txt` and original account/group/ownership state before/after (redacted), transaction-specific assigned IDs, exact source hash and rollback evidence if already present. Do not update ports or rerun selfupdate; owner handles maintenance.

### ISS-053 — PATCH-019

**Xcode launcher reported working, not complete build-system qualification** — `OWNER_CONFIRMED_LAUNCH_ONLY`.

Files: [GG-C2-30-XCODE-LANSATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-30-XCODE-LANSATOR.sh) · [GG-C2-32-LANSATOR-DIR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-32-LANSATOR-DIR.sh) · [GG-C2-34-PROIECTIE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-34-PROIECTIE.sh) · [GG-C2-35-LICENTA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-35-LICENTA.sh) · [GG-C2-15-UNELTE-COPIE.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-15-UNELTE-COPIE.sh) · [GG-XCODE-LANSATOR-Interpretor-R1.sh](../build-e/r3-source/export/R3-active/07-toolchain-data/GG-XCODE-LANSATOR-Interpretor-R1.sh) · [GG-XCODE-LANSATOR-Reparatie-R1.sh](../build-e/r3-source/export/R3-active/07-toolchain-data/GG-XCODE-LANSATOR-Reparatie-R1.sh).

**Exact recovery request:** Exact GoldenGateStart/prepare.py and launcher source tree, projection v1-d82da1eaba5f8a885a4a generator/manifest/inputs, build receipt with versioned SDK and launcher executable digest; hash/name/version list of the four original Apple packages and native license/first-launch receipt (no package bytes). GG-C2-30/32/34/35 reports `xcode-lansator-*`, `lansator-dir-*`, `proiectie-*`, `licenta-*` and owner launch confirmation 00:03; existing pre/post/rollback receipts.

### ISS-041 / ISS-049 — PATCH-020; PATCH-017 withdrawn

**Safari Settings and Login Items archive crashes reported removed; navigation remains open** — `OWNER_CONFIRMED_SETTINGS_NOT_NAVIGATION`.

Files: [GG-C2-36-CRYPTEX.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-36-CRYPTEX.sh) · [GG-C2-36-CRYPTEX-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-36-CRYPTEX-IMAC.sh) · [GG-C2-37-DUPA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-37-DUPA.sh) · [GG-C2-25-ARHIVA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-25-ARHIVA.sh) · [gg_mtlarchive.c](archive/source-review/R4/C2-06/E0/kit/mtlarchive/gg_mtlarchive.c) · [archive_guard.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_guard.h) · [archive_policy.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_policy.h) · [gg_cache_provider.h](../build-e/r6e-source/export/adapter/identitate-r5e/gg_cache_provider.h) · [gg_r6e_cryptex.py](../build-e/r6e-source/export/tools/r6/gg_r6e_cryptex.py) · [Construire-R6E-20261209-003007.txt](../build-e/r6e-source/export/reports/r6/Construire-R6E-20261209-003007.txt).

**Exact recovery request:** Exact R6E producer chain and original authorized inputs for a7708f62 (existing adapter/identity/cache tools can be referenced; recover missing R7R4 producer/build inputs, full lowerer/K1f-ds4 source dependencies where used); full SHA-256/UUID and build receipt for both libhao_identity-r5e/E0 artifacts; CORE2 GG-C2-36 `cryptex-*.txt` / `c2-36-*.txt` (os/clone + identity + bless rc + actual booted snapshot) and GG-C2-37 `dupa-36-*.txt`, owner confirmation of Settings/Login Items, PATCH-017 withdrawal receipt and rollback/recovery record if existing. No Apple DMG/binaries; include derivation instructions. Historical GG-C2-36 is not approved for replay: atomicity and bless error handling are open.

### PATCH-021 — Unified-log strings

**Unified-log strings generated for R6E cache** — `REPORTED_APPLIED`.

Files: [GG-C2-40-JURNAL-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB.sh) · [GG-C2-40-JURNAL-WEB-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB-IMAC.sh) · [gg_dsc_uuidtext.py](archive/source-review/R4/C2-06/E0/kit/jurnal-r6e/gg_dsc_uuidtext.py) · [65AAF8BCC21A34738D00C7D140F89B39.sha](archive/source-review/R4/C2-06/E0/kit/jurnal-r6e/65AAF8BCC21A34738D00C7D140F89B39.sha).

**Exact recovery request:** Exact generator command and input cache identity, existing verify 3946/3946 images output, full output hash and GG-C2-40 `jurnal-web-*.txt` with readable messages. Do not supply the 187 MB Apple-derived file; generate locally from authorized cache.

### ISS-054 — OPEN / GG-C2-METAL-PRECOMPILE-R1

**Safari navigation: GPUProcess termination loop; precompilation is a research direction, not a repair** — `OPEN_RESEARCH`.

Files: [GG-C2-38-WEB-CAMERA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-38-WEB-CAMERA.sh) · [GG-C2-39-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-39-WEB.sh) · [GG-C2-40-JURNAL-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB.sh) · [GG-C2-41-GPU-SAMPLE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-41-GPU-SAMPLE.sh) · [GG-C2-42-METALCACHE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-42-METALCACHE.sh) · [GG-C2-43-PREINCALZIRE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-43-PREINCALZIRE.sh) · [gg_gpuwarm.c](archive/source-review/R4/C2-06/E0/kit/gpuwarm/gg_gpuwarm.c) · [GG-C2-44-COMPILATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-44-COMPILATOR.sh) · [archive_guard.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_guard.h).

**Exact recovery request:** Recover existing `web-camera-*`, `web-*`, `jurnal-web-*`, `gpu-sample-*.txt` and the `gpu-sample-*.tgz` members (especially 7-second sample), `metalcache-*.txt`, `preincalzire-*.txt`, `compilator-*.txt`. Identify exact pipeline and request/reply evidence in subsequent research. GG-C2-43 PT_ATTACH failed, GG-C2-45 suspended/not installed; preserve their records, do not promote. No retest of known failure. New implementation and evidence only after a real solution.

### ISS-048 / ISS-050 / ISS-040 — OPEN

**Camera, compiler crash and performance remain open** — `OPEN_RESEARCH`.

Files: [GG-C2-38-WEB-CAMERA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-38-WEB-CAMERA.sh) · [GG-C2-44-COMPILATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-44-COMPILATOR.sh).

**Exact recovery request:** Existing camera/Photo Booth and CMIO crash excerpt; photolibraryd/MTLCompilerService diagnostic report and any existing CPU/performance samples. No new acceptance tests; camera S3 is not assumed qualified. Terminal was not listed as closed in R4; recover its existing spindump and status if available.

## Publication conditions and next action

R78 contains 55 problem-list entries (54 issue IDs plus misclassified PATCH-018) and 20 recipe-list entries (21 patch IDs in total), including prepared/withdrawn variants. These are not 21 accepted active fixes. Stale profile fields are historical only. Final reconciliation requires an active System/Data/Cryptex/Preboot manifest, authentic inputs, specific Apple-file exception approvals, pre/post hashes and rollback, including original OCLP/PSP verification.

Claude is requested to provide `GG-C2-R4-SOURCE-CLOSURE-EXPORT.zip` with SHA-256 manifest, existing redacted sources and receipts, per-ID index, and exact identities of already published sources. Keep private evidence separate and do not redistribute Apple or personal EFI. Identify a missing witness explicitly; never fabricate a test. Do not interrupt Safari research for this export. The next technical action remains real pipeline precompilation and proof of reuse; GG-C2-45 must not be run.

## Incremental recovery — 10 December 2026

[Original seven-patch Penryn series and XCRUN manifests](archive/source-review/R4-closure/README.md) · [Intake and remaining requests](archive/source-review/R4-closure/INTAKE.json). SHA-256 verified for ten selected recovered files. Penryn incremental chain agrees with the previously verified cumulative series at the Git identity level for 27 files; use only one series. Three XCRUN helpers match upstream 52774882 exactly. This is not an independent rebuild, new physical acceptance or complete source closure; private receipts, producers and rights remain to be recovered. No recipe is admitted to automatic activation.

## R2 recovery — registry R85, 10 December 2026

[Source and receipt dossier](archive/source-review/R4-closure-r2/README.md) · [Per-file disposition inventory](archive/source-review/R4-closure-r2/R2-INVENTORY.json) · [Active-manifest reconciliation](archive/source-review/R4-closure-r2/09-Registru/R85-STATE-RECONCILIATION.json). SimpleBCM/XCRUN/LS-SLICE generators, R7R4 producer and selected receipts recovered. LS-SLICE 7+2 adaptations, four SIP-protected apps untouched; NTFS RW post-restart receipt. Registry has 54 issues and 22 historical recipes, not 22 active patches. Safari navigation remains open; capture r1 is a probe, not a repair. No complete reproduction or automatic activation claim.
