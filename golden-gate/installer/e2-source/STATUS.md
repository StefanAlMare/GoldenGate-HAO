# Installer E2 — from virtual USB to the desktop

[Română](STATUS.ro.md) · [Build and recovery](BUILD.md) · [Evidence](EVIDENCE.json) · [Timeline](../CHRONOLOGY.md)

**19 December 2026 · VM only.** A user installed macOS 27.2.1 (26B131) on an empty virtual disk from the Golden Gate button in Recovery. Starting the installed system still required separate OpenCore media. Setup stalled and needed a restart. **Do not use this checkpoint on a disk.** The cleanup safety test below fails.

## What the user saw in E7 run-13

| Step | Recorded outcome |
|---|---|
| 1. Start | OpenCore on virtual USB opened the medium's Recovery. The user chose Golden Gate and a whole blank virtual disk. This route consumes the entire disk. |
| 2. Install | The local unsigned alpha.914 reported installation complete at 18:14. USB came first in the boot order, so the VM returned to the language chooser. |
| 3. First boot | Without the installer, firmware reached a shell. The target ESP was empty. A separate virtual OpenCore drive started the installed system and Setup Assistant appeared at 18:27. |
| 4. Setup | The Liquid Glass screen stalled from about 18:47 to 20:36. A manual restart led to login in about 2 min 20 s and the user reached the desktop around 20:40. |
| 5. Recovery | The user reached stock Tahoe 26.7.3 Recovery from the installed disk and returned to login by 20:47. **Reinstall there installs Tahoe.** The Golden Gate button belongs to the installation medium. |

These observations come from the trial record. During publication we hashed the retained 64,000,000,000-byte image in place, four release files and three packaged components. The image matches `014891230e7cb4d91ea28a4d3df0484a94bf167834982718a6b69878b2c0292d`. The retained release test recorded exit 0 in 1,812 seconds. We did not boot, mount or recreate this image.

## Which sources correspond to that run?

[R4.1](../r4.1-source/STATUS.md) qualified source contracts. [D](../r4.1-d-vm/STATUS.md) used `build-image` on the host and finished in Recovery. E2 demonstrated installation from the virtual medium. The release manifest identifies workspace `e307214a`, exported as `e6de45d6`, at position 167. The packaged app is pinned to the earlier `34f94514` work. The next commit `03f5ec98` adds ISS-126 progress reporting. Its tree and the redacted public tree require their own qualification.

The VM profile was generic. No physical USB, MBP9,1, Core 2, partition, APFSVolumeTarget, Update, Upgrade, OTA or independent Golden Recovery has qualified here. The historical MBP input list and S23 do not select a target. S24 remains the separate internal SATA reference. S25 and r2 are outside this increment.

## Stop conditions and next evidence

The following IDs belong to `GG-INST-ISS-`. [Machine-readable register](EVIDENCE.json) · [Source order](ORDER.json).

| ID | Finding and next check |
|---|---|
| 027, 042 | The earlier comparison covered two alpha.906 builds. Repeat with the next cut. D used a private intermediate Boot KC. Generate the KC and its bindings from each candidate. |
| 107 | Patch 0077 creates and reconfirms a hardware plan. The install path uses transaction consent but does not require that reconfirmed plan. Bind its digest before writing and reject any mismatch. |
| 118 | The corrected report confirms real System, Data and Preboot unmounts on 18 December. The cause of later USB timeouts remains separate. The private image helper checks the recorded image against the current mapping. Eight in-memory cases passed. Its persistent record alone cannot prove ownership in this run. |
| 118 · safety test | E2's `disk/scratch.Close` requested unmount and detach after a simulated replacement. It also requested detach after an initial identity mismatch. Both [negative tests](tests/ownership_test.go) failed. Recheck live image, device, mount and run ownership before each cleanup. Ambiguity must yield **zero** cleanup requests. |
| 121, 123 | The 64 MiB threshold allows repeat reads to be skipped using a manifest and file metadata. Media health still needs a full read. Only generic and MBP9,2 targets exist. The MBP9,1 dual GPU and GMUX profile needs validation. |
| 125, 126 | After a `ditto` crash, only fresh destinations allow a retry. Overlay failures stop. The injected failure test passed. Post-image progress reporting came after .914. |
| 127–129 | Explain boot order, separate OpenCore and the empty ESP at completion. Prove an independent Golden recovery route. |
| 130–132 | The widget prompt and setup-account password request, denied launches, Setup stall and one missed picker input remain unresolved. Test focus separately. A common cause is unproven. |

Patches 0102, 0103, 0105 and 0108 prepare and consume OS and App cryptexes. They do not prove that Creator produces the common Golden Gate shared cache. Supply the producer, authorized inputs and an S4 comparison for 26B131. Require new image, boot, recovery and rollback evidence for every later release.

## Original dependencies

| OCLP | PatcherSupportPkg |
|---|---|
| [b36abba1 · b36abba1](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/opencore_legacy_patcher/constants.py) | [2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) |
| [410815b2 · 410815b2](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/opencore_legacy_patcher/constants.py) | [2.0.10](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.10) |
| [3.0.0-rc.5 · e2107e05](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/e2107e05d9ce574e9ac3fd8b223e20a2edb7ba53/opencore_legacy_patcher/constants.py) | [2.0.5](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.5) |

The table follows each official `constants.py`. The [HAO integration notes](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/host-tools/oclp-integration/README.md) identify `fd83bda09` in the .914 manifest as a derived integration based on `e2107e05` plus `target.patch`. This record cannot certify an original OCLP/PSP pair in that VM. Keep originals unchanged and require an independently verified selection and build record before promotion.
