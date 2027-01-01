# Golden Gate — build the sources, step by step

**1 January 2027 · [ASUS P8Z77-V](ivy-bridge-rx580/README.md) · Golden Gate 27.3.1 (26C91)**

Start with [section 5](ivy-bridge-rx580/BUILD.md#27-3-1) in a fresh directory. Keep patch 01. Use the 27.3.1 versions of 02–04 in place of the older ones. A separate Intel Mac reproduced both source trees and all [six library hashes](ivy-bridge-rx580/VERIFICATION-27.3.1.json). The [27.3 comparison](ivy-bridge-rx580/VERIFICATION.json) covered two kernel executables and four libraries. Neither result verifies a full system or rollback. The Installer & Upgrader remains private.

**29–30 December 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.md) · [Installation](mac-pro-5-1-w5100/INSTALL.md) · [Repairs](mac-pro-5-1-w5100/REPAIRS.md) · [Build and limits](mac-pro-5-1-w5100/BUILD.md) · [Evidence](mac-pro-5-1-w5100/EVIDENCE.json)

Apply 01–03 to HAO and 04–06 to hao-runtime in order, without stacking the ASUS or E3 series. Source trees were verified. The full runtime was not rebuilt on a Mac from this export. The image and installer remain private.

[Installer E2 · Virtual USB to desktop](installer/e2-source/STATUS.md) · [Build, test and recover](installer/e2-source/BUILD.md) · [Timeline](installer/CHRONOLOGY.md) · [Evidence](installer/e2-source/EVIDENCE.json)

VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

[MacBookPro9,1 · S26 · investigation complete](build-e/s26-source/README.md) · [Full history](build-e/s26-source/HISTORY.md) · [69 patches](build-e/s26-source/PATCHES.md) · [Build and verify](build-e/s26-source/BUILD.md) · [Evidence](build-e/s26-source/EVIDENCE.json)

The 37 patches reconstruct the exact L18 source tree. Binary reproduction on another Mac and a complete S5 image build depend on the inputs listed in the guide.

**History through S24**

[MBP9,1 S24 · internal SATA](build-e/s23-source/README.md) · [Build, integration, verification and recovery](build-e/s23-source/BUILD.md)

S24 · L17 source replay succeeded. The x86_64 Wi-Fi helper matches byte for byte. SDK 26.5 cannot build all of L17 and the local r5k binary differs from the reported one.

[Română](BUILD-GUIDE.ro.md) · [Home](../README.md)

[S10 · build, verify and use](build-e/s10-source/BUILD.md) · [MBP9,1 S8 build and artifact verification](build-e/s8-source/STATUS.md#files-and-verification) · [Offline reproduction of MBP9,1 S9 scripts](build-e/s9-source/BUILD.md)

This is the entry guide for anyone who wants to understand and compile project components, including newcomers to HAO. Compilation creates files in a new directory; it does not install macOS, modify EFI or prove physical compatibility. Historical stages stay documented even when no complete build kit exists.

[Official dependencies and offline verification](../tools/upstream/README.md)

## 1. Prepare a development computer

Use a macOS development host with Xcode or Command Line Tools, a legitimate Apple SDK, Git and Python 3.12+. Do not change the toolchain on the Golden Gate target. Open Terminal. Start in a directory you can write to.

```sh
git clone --branch golden-gate/mbp91-stage-1 https://github.com/StefanAlMare/GoldenGate-HAO.git
cd GoldenGate-HAO
ROOT="$(pwd -P)"
xcrun --find clang
xcrun --sdk macosx --show-sdk-path
python3 --version
git --version
python3 tools/upstream/prepare.py
python3 tools/upstream/prepare.py --check
```
If a tool is missing, stop and install it on the development host. For historical rebuilds, each stage guide identifies the original SDK and contract; do not assume the latest Xcode produces the same bytes.

## 2. Choose a stage

| Stage | What can be built / checked | Guide |
|---|---|---|
| A/B | Historical boot, desktop and stabilization; no fully reproducible source build | [A](ISTORIC-A-B.en.md) · [B](REGISTRU-TEHNIC-B.en.md) |
| C | Source-only livepatch/compression patch, toolchain matrix; no redistributed C image | [Build C](build-c/BUILD.md) |
| D | Regression reference; partial sources recovered in E, not a D installer | [Chronology](build-e/CHRONOLOGY.md) · [Gaps](source-closure/README.md) |
| E/R3 | HAO source replay, 5 patches, isolated compilation | [R3](build-e/r3-source/BUILD.md) |
| E/R4 | Framebuffer and ingress; ingress needs authorized local inputs | [R4](build-e/r4-source/BUILD.md) |
| E/R6E | R3 + 06 source, historical cache construction | [R6E](build-e/r6e-source/BUILD.md) |
| E/S3, K1g | L1, adapter and Kepler; scoped S3 acceptance, K1g not accepted | [S3/K1g](build-e/s3-k1g-source/BUILD.md) |
| E/S4 | L2 and candidate adapter; not installed | [S4](build-e/s4-source/BUILD.md) |
| Core 2 | R6H / C2-L6 / K1k | [R6H](core2/r6h-source/BUILD.md) |
| Installer / Update | E2 source reconstruction and virtual installation. Update and OTA remain unqualified. | [Installer](installer/README.md) · [Architecture](governance/ARCHITECTURE.md) |

## 3. Verify sources, then compile

From the checkout, run the verifier below for public R1 material and R2 aliases. An alias is a byte-identical file stored at another path to avoid duplication. SHA-256 verification is not a functional test.

```sh
python3 golden-gate/build-e/reproduction/verify_public_intake.py
```
Then follow only the guide for the selected stage. If a step fails, do not proceed to installation. Save the command, complete output, SHA-256, architecture and clang/SDK versions. `file` identifies the file type; `shasum -a 256` identifies its bytes. A different hash may result from the toolchain or signing; it does not establish equivalence.

**Standing publication rule:** every milestone must connect its claim to source, build order, inputs, output and available verification. Recovered code, reported compilation, isolated test and physical acceptance are distinct. Apple payloads, EFI, restricted SimpleBCM material and private data are not redistributed. See the [source closure register](source-closure/README.md). Never run historical scripts directly against a working disk.

**Current functional baseline:** Start at [ACTIVE-BASELINES](source-closure/ACTIVE-BASELINES.md). Check latest accepted scope, actual installed delta and open source/build/recovery gates before following component instructions. Historical-only gaps do not block unless required by the active producer.

[Reproduction routes by function](source-closure/FUNCTIONAL-REPRODUCTION.md)
