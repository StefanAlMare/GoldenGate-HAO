# MacBookPro9,1 S26 · How to verify and build the sources

[S26](README.md) · [English / Română](BUILD.ro.md) · [History](HISTORY.md) · [All interventions](PATCHES.md)

Start in the root of a full checkout with symlinks preserved. Use Git and Python 3.10 or later. Verification needs no administrator privileges, device access or EFI changes. Compilation requires a Mac and lawfully obtained Apple tools.

## 1. Check the published files

```bash
D=golden-gate/build-e/s26-source
python3 -I -B "$D/verify.py"
```

Expect 69 records, 68 IDs and a 55 / 11 / 3 split. The [verifier](verify.py) recomputes SHA-256 and Git blob identities for references. It checks bilingual records, patch order, the ten S5 ranges and the published readback receipt. A mismatch stops the check.

## 2. Reconstruct L18 source

Prepare the [original dependency](../../../tools/upstream/README.md) while online. If you have the verified export, use its directory directly. For compilation, choose a new temporary directory outside the checkout with an **absolute path without spaces**. The original Makefile passes `-ffile-prefix-map=$(CURDIR)=.` without quotes. A space in the path would split the option into multiple arguments.

```bash
python3 tools/upstream/prepare.py hao-runtime-e0422273
python3 tools/upstream/prepare.py --check hao-runtime-e0422273
W=$(mktemp -d /tmp/gg-l18.XXXXXXXX) || exit 1
python3 -I -B "$D/verify.py" --source .upstream-cache/hao-runtime-e0422273 --out "$W/L18"
```

Omit `--out` for an entirely in-memory replay. [REPLAY.json](REPLAY.json) pins all 37 inputs and every output tree. Apply 01–21, 26–29, 31–37, 38 r5, 30 r1, 40, 41, 42 in that order. Keep 34 r1. Exclude 34 r3, 38 r4 and 39. Do not sort the file names.

| Stage | SHA-256 |
|---|---|
| L17 | `b7500a0ab5fc02b26ba3263ebdec1cbb26296537bb3a617d2367a527bde47257` |
| L17 + 40 | `7c7414f3b232fb52cb6bddefbc9468ccde44667dfae2459e022499a738b82d23` |
| L17 + 40 + 41 | `2e97fa2d15d8a933b4fd93f7595199df55777a2505bafbeba938b977e029f0d6` |
| L18 | `2ee279e04df434e6f2c441f78bfa8c651934d69bff01d03684dcd0199e2d9314` |

The final tree has 1,094 files. The independent replay applied all 353 hunks and compared the result byte for byte with the supplied L18 export. The [generators](runtime/) document the last three changes. Do not run them over the reconstructed tree.

## 3. Compile the library in isolation

The MacBook build used GoldenGate-XCRUN-R1. A subsequent inventory identified Apple clang 21.0.0 (clang-2100.4.1.1), CLT 27.2 and SDK 27.2. The original build log does not print the compiler version. This example uses locally selected tools. Compare their versions before building.

```bash
xcrun clang --version
xcrun --sdk macosx --show-sdk-version
xcrun ld -v 2>&1 | head -n 3
mkdir "$W/priv" || exit 1
(cd "$W/L18" && make -j6 CC="$(xcrun --find clang)" B=build HAO_LIBDIR="$W/priv" build/libhao.dylib) || exit 1
shasum -a 256 "$W/L18/build/libhao.dylib"
file "$W/L18/build/libhao.dylib"
```

Two reported MacBook builds produced the same 4,898,592-byte file. See the [result](evidence/L18-calificare.txt) and [historical procedure](history/L18/corp-L18.sh.txt). Qualification reassessed two initial failures concerning warnings and tag names. On the Mac Pro, compiler 2100.1.1.101 and ld-1267 failed to link SDK 27.2 because of arm64e.x1. A fresh binary needs its own qualification.

SHA-256 · `f1c5dadbdf9c7b7e6e52b4eccfc152a6d04f806daf03f6d899312985fc881457`

## 4. Check the FaceTime guard and S5 cache

The syntax check reuses the previously published header. These commands work in the temporary directory only. The last step builds a trial x86_64 library.

```bash
mkdir "$W/avc" || exit 1
cp "$D"/cryptex/src/* "$W/avc/"
cp golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h "$W/avc/"
(cd "$W/avc" && xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -fsyntax-only gg_avc_groupguard_cache.c gg_s5_test.c)
(cd "$W/avc" && xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGAVCGuard.dylib -Wl,-not_for_dyld_shared_cache -Wl,-reproducible gg_avc_groupguard_cache.c -lobjc -o libGGAVCGuard.dylib)
```

The audit checked r4 and test harness syntax with SDK 26.5. The [comparison test](cryptex/src/gg_s5_test.sh) requires an r3 control and Python 3.14 at the path specified in the script. The library belongs in the cache. Do not copy it to System.

The producer uses authorized Apple inputs, the S4 adapter, [R7R4](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/R7R4_producer-TREE.txt), [S3](../s3-k1g-source/build-contracts/etapa2/tools/gg_s3r2_make.py), [S5](cryptex/unelte/gg_s5_make.py), [R5B](../r6e-source/export/tools/r5b/gg_r5b_pack.py) and [dyld log support](../s11-source/src/gg_dsc_uuidtext.py). The [reference builder](history/S5/GG-S5-Construire.command.txt) records the order and arguments. Check the [edits](cryptex/unelte/gg_s5_edits.py) and [readback](cryptex/unelte/gg_s5_readback.py) against the [public receipt](evidence/S5.json). The S4 reference family, original PINI.txt, full host inputs and Apple images are outside this package. End-to-end S5 image reproduction remains unconfirmed.

## 5. Integration, checks and recovery

Consult the [register](PATCHES.md) before selecting components. Identity r5k, K1q and graphics components have separate instructions. AOT files are regenerated on the target. For a local S26-format manifest, `--aot-manifest PATH` checks matching entries and digest sidecars in the list. It does not read the cache files.

Historical order is [preparation](history/S26/GG-S26-Pregatire.command.txt), [transaction](history/S26/GG-S26-motor.sh.txt), [post-boot](history/S26/GG-S26-Dupa.command.txt) and [closure](history/S26/GG-Inchidere-S26.command.txt). Files under history are references. Local identifiers have been removed and the system command wrappers are inert. Do not run the procedures on your computer.

The source replay installs nothing. For future trials, preserve recoverable System, Data, Preboot, Recovery and Cryptex state. The [reported recovery path](history/S26/GG-S26-Revenire.sh.txt) for this Mac keeps Cryptex S5 and restores L17 together with the preceding AOT set. Reboot recovery was not demonstrated. The route back to S25 is unavailable after S4 removal. These results do not qualify a clean installation, physical USB or an update.
