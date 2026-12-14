# Core 2 R9 build, integration and recovery

This contract preserves the R9 checkpoint. [Current R348 build and recovery contract](../r10-source/BUILD.md).

[Română](BUILD.ro.md) · [Status](STATUS.md) · [Evidence and output digests](EVIDENCE.json) · [File-level identities](INTAKE.json)

## Identity and preparation

Use `INTAKE.json` to resolve each source path and compare SHA-256. `SOURCE_EXACT` preserves archived bytes. `SOURCE_REDACTED` removes local account, network or machine identifiers. UUIDs in redacted sources use synthetic fixture values. Preserve the same fixture mapping across simulator files. For an authorized build, obtain genuine input bindings from its operator and generate a new kit manifest for the new outputs. The published review tree carries no local deployment configuration, raw reports, private package, Apple/OCLP/PSP payloads or EFI.

| Input | Acquisition and identity gate |
| --- | --- |
| Golden E0 and donor | Obtain the authorized Core 2 E0 reference and Apple sources for Golden `26B131` and Tahoe `25G342`. The latter KDK is pinned by handover SHA-256 `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0`. Use the source and artifact pins in the C2N constructors when preparing the inputs. [Apple Developer downloads](https://developer.apple.com/download/all/) |
| OCLP / PSP | Use the official OCLP source and PSP release **2.0.9**, handover SHA-256 `daf61d26539b074c8e0478b564b964eca76d580f685ec0bb5e14ed6ed1b28897`, with the 17-entry Kepler map (Metal 3802 Common, Monterey OpenCL, NVIDIA Kepler). The producer records a custom signature on its PSP input. The public release is the vendor reference and its bytes require separate comparison. The exact OCLP package/version identity for this R9 route remains to be bound. [OCLP source](https://github.com/dortania/OpenCore-Legacy-Patcher) · [PSP 2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) |
| Golden Gate lowerer and HAO bases | Reuse the [accepted exact lowerer replay](../../source-closure/recovery-20261211-mbp91-r1-delta/lowerer/MACOS-REPLAY.json) and pinned upstream HAO through the [existing preparation tool](../../../tools/upstream/prepare.py). C2N-02 records the macOS 26.5 SDK path and compiler detection policy. Match the retained compiler and linker identities before comparing binary output. |
| Simulator Bash | GNU Bash 3.2 with patches 001 through 039 reconstructs 3.2.39. The historical comparison also used Bash 5, patchlevel unrecorded in the shared summary. [GNU sources](https://ftp.gnu.org/gnu/bash/) · [Bash 3.2 patches](https://ftp.gnu.org/gnu/bash/bash-3.2-patches/) |

## Build and verification sequence

1. C2N-01 builds C2N-A on a copy of E0. Check the Kepler map and System collection identity. C2N-02 builds the NVIDIA variants and checks the lowerer, ingress and Kepler source pins, export/dependency lists and Penryn ISA. C2N-03 assembles C2N-B and checks the allowed changed set and image/Cryptex digests.
2. C2N-04 qualifies the C2N-B kit on a disposable disk image. Gate on source and kit identity, exact target selection, preservation of adjacent partitions, byte-identical restore and successful recovery from a separate verified copy. The historical physical exception applied only to PROBA-174.
3. C2N-06 builds R2 from C2N-B. Gate on exact base K1n and ingress N, the nine interface units, revised N2/K1nb, the three permitted Cryptex changes, and the 21 promised kit members. Confirm that AWDL is disabled in the installed selection. Use the existing source pins and the [R2 builder](sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command).
4. Restore the review-source layout into a new workspace with `python3 golden-gate/core2/r9-source/prepare-sources.py NEW_DIRECTORY`. The command verifies public digests and creates only source files. Inspect the B and R2 simulator dependencies. Use disposable isolated Linux environments because the historical simulators reset fixed temporary directories and R2 expects GNU utilities. The R2 suite entry point is `c2n/07-trecerea-R2/simulare/test6.sh` with `GG_BASH` selecting the interpreter. The recorded 29/29 result applies to the original suite; replay of the public copy is pending.

## Recovery

C2N-B virtual rollback restores the pre-install partition from an independently checked image. R2 rollback restores the C2N-B Cryptex, System and Data originals, and Preboot state using the R2 transaction contract. An independently restorable copy of the pre-R2 state and owner-authorized target bindings are required for physical recovery. Replay on a disposable image and compare the restored System/Data/Preboot inventories before considering a physical execution. The original backups stay with the owner. Physical recovery remains unverified. The public tree alone cannot recreate the complete private installed image and does not qualify the universal installer.
