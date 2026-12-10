# CORE2 — R6 / R6.1 / R122

[Step-by-step build](../../../BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [Integrity inventory](PUBLICATION-INTEGRITY.json) · [Public state register](R122-PUBLIC-STATE.json) · [Full claim/source/evidence matrix](CLAIM-EVIDENCE.json)

**10 December 2026.** R6 and R6.1: 95/95 and 7/7 SHA-256 entries checked, including the outer archive digests. R122 records 54 issues, 29 historical recipes, 24 active/integrated recipes and 26 probes. These are not deployable module counts. Sources below are historical review copies, with personal paths redacted where necessary. Original and public hashes are recorded. No operational scripts were executed, no independent system rebuild performed, and no changes were made to hardware.

## Results and files

| Achievement | Evidence level | Sources / receipts |
|---|---|---|
| Penryn runtime on Q9300: P9 58/58 under Tahoe, physical Golden boot | PREVIOUS_PHYSICAL_EVIDENCE | [README.md](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure/README.md) · [P9-VERDICT-EXCERPT.txt](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/07-P2-P9/P9-VERDICT-EXCERPT.txt) · [SCREENSHOT-20261209-185259.json](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/evidence/SCREENSHOT-20261209-185259.json) |
| Wi-Fi recovered with SimpleBCM adapted for Golden Gate | OWNER_CONFIRMED_IMPLEMENTATION_WITHHELD | Outcome only; implementation withheld. |
| NTFS read-write witnessed earlier; active ntfs-3g Portfile recovered | RECEIPT_AND_PORTFILE_VERIFIED | [GG-C2-P2-2-NTFS-BON.md](R4-SOURCE-CLOSURE-R3/GG-C2-P2-2-NTFS-BON.md) · [F-R1-corp-rulat.sh](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/04-NTFS/F-R1-corp-rulat.sh) · [ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt) · [gg-ntfsd.c](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/build-e/r6e-source/export/data/ntfs-guard-r3/gg-ntfsd.c) |
| Safari navigation recovered by genuine Metal precompilation and cache reuse; 96/96 pipelines reported | OWNER_CONFIRMED_SCOPED_RAW_RECEIPTS_PENDING | [gg_pcq.m](C2-06/E0/kit/pcq/gg_pcq.m) · [gg-pcq-agent.sh](C2-06/E0/kit/pcq/gg-pcq-agent.sh) · [ro.goldengate.pcq.plist](C2-06/E0/kit/pcq/ro.goldengate.pcq.plist) · [MANIFEST.sha256](C2-06/E0/kit/pcq/MANIFEST.sha256) · [Encoder.m](C2-06/E0/kit/pipeline-captura/src/Encoder.m) |
| CoreWiFi and CoreSpotlight compatibility layers restored; zero relevant crashes reported in the observed boot window | EXECUTOR_REPORTED_RAW_RECEIPTS_PENDING | [gg_macho.c](C2-06/E0/kit/compat63/gg_macho.c) · [MANIFEST.sha256](C2-06/E0/kit/compat63/MANIFEST.sha256) · [GG-C2-63-COMPAT.sh](C2-06/E0/kit/GG-C2-63-COMPAT.sh) · [GG-C2-65-VERIFICA-IMAC.sh](C2-06/E0/kit/GG-C2-65-VERIFICA-IMAC.sh) · [corewifi_compat.m](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/patches/golden-gate-userspace/src/corewifi/corewifi_compat.m) |
| Penryn JSC-AVX repair reported; JIT re-enabled, previous workaround withdrawn | EXECUTOR_REPORTED_RAW_RECEIPTS_PENDING | [gg_jscavx.c](C2-06/E0/kit/jscavx/gg_jscavx.c) · [gen.py](C2-06/E0/kit/jscavx/sursa/gen.py) · [patch.json](C2-06/E0/kit/jscavx/sursa/patch.json) · [patch_ios.json](C2-06/E0/kit/jscavx/sursa/patch_ios.json) · [GG-C2-66-JSCAVX.sh](C2-06/E0/kit/GG-C2-66-JSCAVX.sh) |
| C/C++17/Objective-C compilation and execution reported for x86_64, arm64 and universal output; Swift incomplete | PARTIAL_REPORTED_SOURCE_GAPS | [GG-C2-68-COMPILARE-IMAC.sh](C2-06/E0/kit/GG-C2-68-COMPILARE-IMAC.sh) · [GG-C2-68-OPRIRE-IMAC.sh](C2-06/E0/kit/GG-C2-68-OPRIRE-IMAC.sh) · [GG-C2-P2-5-GOLDENGATESTART.md](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART.md) · [GG-C2-P2-5-GOLDENGATESTART-DEZASAMBLARE.txt](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART-DEZASAMBLARE.txt) · [GG-C2-P2-5-GOLDENGATESTART-SIRURI.txt](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART-SIRURI.txt) |
| C2-L1 built; 14 patches over Penryn, prepared only | PREPARED_NOT_INSTALLED | [C2-L1-peste-9518510.diff](R6G/C2-L1-peste-9518510.diff) · [C2-L1-serie.txt](R6G/C2-L1-serie.txt) · [build-c2l1.sha256](R6G/build-c2l1.sha256) · [GG-C2-69-L1-CALIFICARE-IMAC.sh](R6G/kit/GG-C2-69-L1-CALIFICARE-IMAC.sh) · [GG-C2-R6G-STUDIU.md](R6G/GG-C2-R6G-STUDIU.md) |
| R122 explicit state reconciliation; 24 active of 29 historical recipes | REGISTRY_ACTIVE_ID_SET_VERIFIED | [R122-PUBLIC-STATE.json](R122-PUBLIC-STATE.json) · [PUBLICATION-INTEGRITY.json](PUBLICATION-INTEGRITY.json) · [active_manifest.py](R4-SOURCE-CLOSURE-R3/active_manifest.py) · [INDEX.txt](R4-SOURCE-CLOSURE-R3/P2-4-cryptex-text/INDEX.txt) |

## Safari / Kepler

R6 reports Xgc compilation in 661 s on an idle system and 1256 s under load, then reuse in 516 ms. GG-C2-53 reports 29/29 pipelines with an 82 ms maximum; GG-C2-54 reports 96/96 with a 610 ms maximum. Owner visual confirmation is recorded. These numbers come from the handover, not independent review of the full raw receipts. Actual PCQ agent and r3 adapter sources are published here. No fabricated pipeline objects; WebKit watchdog unchanged. Generalized cache identity and validation remain open.

[Common Kepler source references](COMMON-BUILD-REFERENCES.json) · [Reported rebuild table (Romanian)](R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) · [Receipt index — hashes, not contents](evidence/R6-RECEIPT-INDEX-EXCERPT.txt).

## Exact remaining recovery

- R5 LS-SLICE ISA receipt for hao-stub and stub.o.
- Redacted physical receipts GG-C2-53/54/55/56, 63/65, 66/67 and reported rebuild receipts; private R6 evidence archive not supplied.
- Exact common-input manifest and gg_pcq/gg_xgc link flags, C2-L1 build/fixture generation and ISA receipt.
- GG-C2-68 matrice.sh and src/, existing output; no new Swift runs before native Intel toolchain admission.
- GoldenGateStart: contract and disassembly recovered, original source unavailable; separate reconstructed source and equivalence needed, no replacement of the installed launcher.

Do not re-export material already available. EFI and SimpleBCM implementation are withheld at the owner's instruction; only the Wi-Fi result and SimpleBCM/laobamac attribution are retained. No Apple images, binaries, captured AIR or private configurations distributed. R6G/C2-L1 remain uninstalled; PATCH-015 HOLD, PATCH-022 suspended, PATCH-016 withdrawn. Not a release or installable manifest.
