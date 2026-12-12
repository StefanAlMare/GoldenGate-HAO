# Verified upstream inputs

[Română](README.ro.md) · [Exact sources and SHA-256](SOURCES.json) · [Publication inventory](UPSTREAM-CLEANUP.json)

Prepare on a network-connected build host. Move the prepared checkout and input cache to the offline build host using the project's normal transfer process. The build, installer, update and repair steps use local inputs. This helper downloads or verifies build inputs and performs no deployment.

```bash
python3 tools/upstream/prepare.py
python3 tools/upstream/prepare.py --check
```

Pass one or more dependency names to limit preparation. Use `--sources /path/to/inputs` to prepare offline from already downloaded inputs. In that directory put the named Git clones `hao-runtime`, `hao`, `MacKernelSDK` and `Lilu`, the pinned Rich wheel, and downloaded files in their `xnu`, `frida-gum` and `swift-remote-mirror` subdirectories using the `source` names from the manifest. Git-archived trees go into `.upstream-cache`. Verified subsets materialize under their documented tool and recipe paths, where Git ignores the prepared copies. Existing files are verified before reuse. Transfer them alongside the Git export when building offline.

| Input | Official reference |
| --- | --- |
| HAO runtime R3 to L6 | [e0422273](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286), MIT, 1,088 matching file contents and modes. The [runtime replay](../../golden-gate/build-e/reproduction/RUNTIME-REPLAY.json) uses the prepared tree. |
| HAO historical identity base | [f3abab48](https://github.com/lythka/hao-runtime/tree/f3abab48c2a6022c2bd1a24aede6ba42fdb7076e), MIT. [Golden Gate delta](../../golden-gate/build-e/reproduction/f3abab48-golden-gate.patch), with the original runtime backup regenerated from upstream. The 1,053-entry historical tree matches its file and mode hash. |
| FAT/exFAT | [HAO Patcher eb2beab7 recipe](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), MIT. Original tests can run against the prepared recipe, with Apple plutil for the byte-generation test. |
| Kernel-fixes development inputs | [MacKernelSDK 3f750085](https://github.com/acidanthera/MacKernelSDK/tree/3f750085caa17ec3a7880f11c11bf4f48cd6a164), APSL 2.0, [Lilu 0249c3a9](https://github.com/acidanthera/Lilu/tree/0249c3a918c68a43891350f35fded615b1575776), BSD 3-Clause, and [Apple XNU ac9718fb](https://github.com/apple-oss-distributions/xnu/tree/ac9718fb1af618d5ce8678d0dc6e8a58f252216f), APSL 2.0. [Notices](../kernel-fixes/NOTICE.md). |
| Shared-cache development inputs | [Swift caab90f7](https://github.com/swiftlang/swift/tree/caab90f7f930e77ac7e460151754f73cb3a848bc), Apache 2.0 with Swift runtime exception, and [Frida Gum 17.25.0](https://github.com/frida/frida-gum/tree/5ebe3aeccab8dcd4b727378dab67fb15fa8a3cca), wxWindows Library License 3.1. The Frida devkit remains a separate input. [Notices](../shared-cache/NOTICE.md). |
| Rich console | [Rich 13.9.4 wheel](https://pypi.org/project/rich/13.9.4/#files), MIT. The manifest pins the wheel SHA-256. HAO command staging includes the verified files and license. |
| OpenCore, OCLP, PSP | [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg), [OCLP fd83bda09](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/fd83bda09bdebc6d128287f5c599b5e0d679b8de) and [PSP 2.0.5](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.5). Verify the PSP binary against the [pinned digest](https://github.com/lythka/hao/blob/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/pipeline/inputs/common/psp_2.0.5). OpenCore release selection follows the authorized hardware/EFI profile. [OCLP provenance](../../pipeline/inputs/common/oclp_source). |
| Other public dependencies | [Swift Build 2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09), [macFUSE 5.5.0](https://github.com/macfuse/macfuse/releases/tag/macfuse-5.5.0), [NTFS-3G 2022.10.3 source identity](https://github.com/tuxera/ntfs-3g/tree/78414d93613532fd82f3a82aba5d4a1c32898781) and [MacPorts distribution](https://www.macports.org/install.php). Exact recorded package/build inputs and historical deployment scopes are in the [source-closure register](../../golden-gate/source-closure/SOURCE-CLOSURE.json). |

## Apple SDK 27.2 and identity

[Apple Xcode 27.2 build 27B52](https://developer.apple.com/news/releases/release-20261029a/) includes the macOS 27.2 SDK. [Apple's Command Line Tools instructions](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) explain version selection and the authenticated More Downloads catalog. Use the vendor package on an authorized preparation host.

The original r5h and r5i binaries both declare SDK **27.2**, minimum macOS **27.0** and linker **27106.1** in `LC_BUILD_VERSION`. A separate contemporary Golden Gate R24 build reports `clang-2100.4.1.1` with that SDK and a local wrapper. This establishes a candidate compiler family, while the exact wrapper and compiler used for the identity builds still need producer evidence. [Identity receipt](../../golden-gate/build-e/s9-source/evidence/IDENTITY-BUILD.json).

After selecting the official toolchain on the development host, record the SDK version/build, compiler and linker identity, then run the offline comparative build and compare both outputs against the original SHA-256 values.

```bash
xcrun --sdk macosx --show-sdk-version
xcrun --sdk macosx --show-sdk-build-version
xcrun --sdk macosx clang --version
xcrun --sdk macosx ld -v 2>&1
python3 tools/upstream/prepare.py --check identity-base
bash golden-gate/build-e/s9-source/build-identity.sh
```

## Golden Gate checkout overlay

The `hao-overlay` group restores unchanged files from [lythka/hao at eb2beab7](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5), repository ID `1453192224`. Its Git tree is pinned. Each destination has a separate SHA-256 and executable-mode pin. This includes verified relocations from the original directory layout. Golden Gate's own changes remain tracked in this checkout. Git ignores only the explicitly prepared paths. Protected artwork, preserved historical evidence, notices, and bootstrap files that must be distributed by Git remain tracked.

Prepare this group before using release-cut, pipeline tools or tutorials that need the full tree. Offline readback uses the same manifest:

```bash
python3 tools/upstream/prepare.py --sources /path/to/inputs hao-overlay
python3 tools/upstream/prepare.py --check hao-overlay
python3 pipeline/release-cut --dry-run pipeline/assemblies/mbp92-26B131.json --json
```

The `in_checkout` release record carries the prepared file's repository, commit, upstream path and digest. Release-cut reads the manifest from Git HEAD and checks local bytes and mode and any explicit input lock digest. USB source staging copies only the verified prepared file entries alongside tracked source; it does not include the development tree cache. Prepare all file dependencies before building a USB package.

## General cleanup closeout

The [closeout inventory](UPSTREAM-CLEANUP.json) records the disposition of all 23 R2 lineage questions. The same `hao-overlay` preparation now restores 21 additional pinned source files and lock declarations. The XNU APSL notice stays tracked. The empty stock patch-set selector stays at its project path because the upstream zero-byte matches have different roles. Current cleanup exceptions carry their reasons in the inventory.

The 62 inputs absent from the inherited MBP9,2 dry-run are recorded separately by release content class in the inventory. They refer to that run's local store, including vendor downloads and derived inputs. Golden Gate-owned recovery, physical evidence and reproducibility on MBP9,1 and Core 2 remain in [SOURCE-CLOSURE](../../golden-gate/source-closure/SOURCE-CLOSURE.json). [Security reporting responsibilities](../../SECURITY.md) distinguish this project and upstream HAO.
