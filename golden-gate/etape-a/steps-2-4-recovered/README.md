# MBP9,1 historical steps 2–4 — complete source crosswalk

[Română](README.ro.md) · [Intake and receipts](INTAKE.json) · [Stage A](../INDEX.en.md)

The original Step 2–4 ZIPs were recovered from the Tahoe archive. All 55 member CRCs were checked. The ten final integration files are already preserved byte-for-byte in [historical commit 0b3d86ab](https://github.com/StefanAlMare/GoldenGate-HAO/commit/0b3d86aba06b3c0d85fc9436f4395194664e75fe), whose parent is the recorded original HAO revision 6bd75aab112d1078acd8e75180eb510672461365. They must not be copied into the current upstream tree. The earlier Step 2 and Step 3 target JSON variants and the original Step 4 constructor are now archived here, exactly as received. HAO MIT and OCLP BSD-4-Clause notices remain applicable (see [LICENSE](../../../LICENSE), [NOTICE](../../../NOTICE.md) and [historical OCLP notice](https://github.com/StefanAlMare/GoldenGate-HAO/blob/0b3d86aba06b3c0d85fc9436f4395194664e75fe/tools/oclp-hardware/LICENSE.txt)). Generated EFI/configuration, Apple binaries, private raw inventories and logs are not redistributed.

## Inspect/reproduce the source tree from a clean checkout

On a Mac with Git and Python 3, from the current GoldenGate-HAO repository root:

```sh
python3 golden-gate/etape-a/steps-2-4-recovered/verify.py
```

The verifier reads the historical Git blobs and the three newly recovered files, checks their recorded hashes and parses the target JSONs and Python constructor without executing them. If the historical commit is not available locally, fetch the exact commit from the same repository first: `git fetch origin 0b3d86aba06b3c0d85fc9436f4395194664e75fe`. This is a source integrity check, not a build or boot test.

For investigation of the original Step 3 hardware producer, create an isolated historical worktree (never overlay these files on the current checkout):

```sh
git worktree add --detach /tmp/gg-mbp91-historical 0b3d86aba06b3c0d85fc9436f4395194664e75fe
cd /tmp/gg-mbp91-historical
python3.14 -I tools/oclp-hardware/make --help
python3.14 -I pipeline/patches.py check
```

The original hardware build receipt used `tools/oclp-hardware/make build --profile tools/oclp-hardware/profiles/mbp91.json --psp-root ... --psp-archive ... --rsr-repair ... --out ...`. Supply your own verified OCLP/PSP inputs, unmodified and under their original terms. The PSP archive was Universal-Binaries-2.0.5.dmg. The pinned OCLP reference is fd83bda09bdebc6d128287f5c599b5e0d679b8de; the Step 4 receipt identifies Python 3.12.14 x86_64 and OpenCore 1.0.5. Use the original Step 4 constructor as a source reference for its pinned source reconstruction, wheel lock, hardware selection and EFI build. It expects the earlier Step 3 checkout/artifacts and is not admitted for direct execution on the current release or target. Historical Step 2 planner blocked, Step 3 hardware artifact built, Step 4 base EFI passed ocvalidate; no full image or physical boot was established in those steps.

Independent reconstruction of the hardware artifact/EFI and the complete local Step 3 generated input contract remain open. No automatic EFI deployment. Do not copy the historical EFI to hardware.

## Recovered checkout and exact integration delta

[Checkout audit](CHECKOUT-AUDIT.json) verifies the archived Git index checksum and all 2,104 stage-0 path/mode/blob entries against original HAO `6bd75aab`. All tracked paths are present. Three tracked files differ in size; eight additional source candidates were identified outside Git metadata, local records and generated store. Ten actual candidate contents match the exact historical integration commit `0b3d86a`. The remaining candidate, [initial detection profile](initial-detection-mbp91.json), is preserved as an unproven initial observation: it did not yet detect Kepler/Wi-Fi and must not replace the later target. Equal-size changes in the other tracked worktree files have not been independently ruled out. No new installer admission.
