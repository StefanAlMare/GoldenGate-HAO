# MacBookPro9,1 on internal SATA · S24

[Română](README.ro.md) · [Build and recovery](BUILD.md) · [Evidence](EVIDENCE.json) · [Recipe register](REGISTRY.json) · [Source hashes](SOURCES.json) · [Chronology](../CHRONOLOGY.md)

On 20 December 2026 the owner accepted **S24** on one MacBookPro9,1 running Golden 26B131. S23 was the previous accepted internal SATA configuration. The directory keeps its original `s23-source` name so that the reviewed source paths remain stable. S24 retains libhao L17, K1q and identity r5k.

**Security warning.** The owner’s test system had AMFI disabled system-wide. This reduces protection for the whole Mac. Treat these results as research evidence only. No installation, production use or change to security settings follows from this checkpoint.

## What changed

The earlier Wi-Fi workaround affected `symptomsd`. S23 added a weak dependency to CoreWiFi for the missing `CWFNetworkProfile` method. [The helper](sources/wifi/gg_cwf_gap.c) leaves an existing method alone, reads a supported Boolean field when present and returns false otherwise. S24 r1 stopped before writing. The reported r2 transaction restored **Apple-signed symptomsd** and removed the `libGGGap` link. **CoreWiFi remains modified** and loads `libGGCWFGap`. The separate `libGGX86ObjCGap` r1 remains for `corespotlightd` and `managedcorespotlightd` only. Auto-join, wake and universal binary support have separate acceptance criteria.

| Reported test | Passed | Failed or different | Unverified | Scope |
|---|---:|---:|---:|---|
| S20 · L14 | 57 | 1 | 0 | Negative result. Code budget 34 r3 withdrawn. |
| S21 · L16 | 59 | 0 | 1 | Scoped acceptance of native exception delivery. Safari closed in the second test. |
| S22 · L17 | 61 | 1 | 1 | Owner accepted the remaining Find My issue. Safari unverified. |
| S23 · L17 | 13 | 0 | 0 | Included in the SATA total below. |
| S23 SATA | 20 | 0 | 0 | One observation reached WindowServer in 43 seconds. |
| **S24 post-boot** | **17** | **0** | **0** | Apple signature, process, method and link checks in the reported boot window. |
| **S24 integrity** | **39** | **0** | **17** | All 17 unread entries belong to Preboot. |

The 39 results cover 32 named files, the active snapshot, four retained snapshots, the build and the AOT manifest. Four additional bless names are labels. The last two associations are inferred. No independent physical test or EFI readback was performed here. [The preceding S19 evidence](../s19-source/EVIDENCE.json) remains available.

## Which sources correspond to S24?

The [ordered manifest](REPLAY.json) keeps 34 r1 in L13. Apply [38 r5](sources/runtime/38-GG-HAO-EXCPORT-NATIVE-r5.patch) for L16, then [30 r1](sources/runtime/30-HAO-MAPPED-ADMIT-r1.patch) for L17. The first adapts exception handling for native callers in translated processes. The second counts the additional cost of mapping without charging every possible hot entry up front. It does not guarantee that Find My stays within its memory limit. Exclude [withdrawn 34 r3](history/withdrawn-34-r3), superseded 38 r4 and withdrawn 39. The archived [SATA](sources/history/SATA-r6), [S23](sources/history/S23) and [S24](sources/history/S24) text is for review only. Never run these historical procedures or remove their stops.

The register covers 69 counted records among 96 recipes, 68 names and 68 distinct paths. Records 3 and 4 share one patch. G5 belongs to the cached adapter and G6 to the framebuffer, under the same archive-guard name. The two candidates remain inactive. Classification labels convey the current assessment. Binary identity comes from a measured digest.

| Record | Historical label | Current classification |
|---|---|---|
| CPU guard | r1 | r2 |
| x86 Objective-C gap | r0 | r1, two Spotlight services |
| NTFS DA guard | r1 | r3, reconcile before use |
| ASTC | r2 | r3 |

The prior source map contains 45 selected originals checked by the architect, 27 pinned GitHub inputs rechecked here and 18 derivative positions covering 13 distinct contents. Only the derivative contents were checked for the last group. Original exports, inventories and private logs stay at source.

<a name="issues"></a>

## Issue changes on this Mac

The platform inventory has 86 issues. Its `GG-ISS` numbers are separate from the [common issue register](../../governance/ISSUES.md). The full delta is in [EVIDENCE.json](EVIDENCE.json).

| Local IDs | Result and boundary |
|---|---|
| 028, 035, 043, 060, 061 | The owner confirmed camera operation, flicker resolution, the camera indicator and both Weather views. |
| 062, 066 | The missing method was observed in S23/S24. The owner closed the shutdown/restart issue after their EFI change. The cause was not independently isolated. |
| 053, 055, 080 | Monitor Find My in use. USD placement remains limited. Follow-up on mapped names is deferred. |
| 070, 076, 077 | The owner closed Finder menu and Swift monitoring. Incoming call delay still needs measurement. |
| 078, 082, 083 | Messages remains unresolved with no proven connection to client identity. Xcode selection is confirmed at the command line only. Settings client identity remains open. |
| 041, 047, 072, 084, 085 | Temporary-directory cleanup remains open. EFI stays owner-controlled. Exception handling has S21 scope. System-wide AMFI remains an open security issue. |

**Next evidence needed.** Compare an authorized read-only report for the 17 Preboot entries with the expected S4 inputs. Keep missing entries unverified. Separately reproduce the two libraries with the recorded toolchain and compare their full digests before any promotion.

## Credits and terms

StefanAlMare leads Golden Gate. Claude supplied the implementation and Current Golden performed this source replay. [lythka and contributors](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286) provide HAO runtime under its [MIT license](../r3-source/export/LICENSES/hao-runtime-e0422273.LICENSE). [KGP / HAO-X299](https://github.com/kgp-macPro/HAO-X299/commit/5f82c2ee) documented the selector 57 diagnosis and first unlock. [The Golden Gate adaptation](sources/identity/src/gg_aks57.h) keeps that attribution. See [license](../../../LICENSE), [notices](../../../NOTICE.md) and [third-party terms](../../LEGAL.md). Source comments and historical records retain their original languages. Apple software, private EFI, SDKs and inventories are excluded.
