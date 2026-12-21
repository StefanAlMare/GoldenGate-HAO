# MacBookPro9,1 · Investigation history

[Română](HISTORY.ro.md) · [S26](README.md) · [Register](PATCHES.md) · [Build E chronology](../CHRONOLOGY.md)

We closed the investigation at S26 on 21 December 2026. Withdrawn experiments remain part of the record. The stages below cover development on this Mac, independently of installer tests.

| Stage | What changed | Records and files |
|---|---|---|
| A → B | From the first desktop to a usable interface. Some early steps have only receipts or partial source. | [History](../../ISTORIC-A-B.en.md) · [Tests](../../PROBE-A-B.en.md) · [Sources](../../etape-a/INDEX.en.md) · [B](../../REGISTRU-TEHNIC-B.en.md) |
| C | Compilers, Xcode, universal apps and MacPorts trials. | [Build C](../../build-c/CHRONOLOGY.md) · [Clang](../../build-c/TOOLCHAIN-EVIDENCE.md) · [MacPorts](../../build-c/MACPORTS.md) |
| D → E0 | Kepler graphics and AIR trials exposed limits in D. Build E started again from original inputs. | [D / E0](../CHRONOLOGY.md) · [GG-I07](../../milestones/gg-i07/rt2-reconcile-v1/README.md) · [Build E](../README.md) |
| R3 → R4 → R6E | Process identity, Metal, icons and app startup. | [R3](../r3-source/BUILD.md) · [R4](../r4-source/BUILD.md) · [R6E](../r6e-source/BUILD.md) |
| S1–S9 | Camera, Weather and graphics. The 11 December S5 refers to an earlier state with L3. | [S3](../s3-k1g-source/BUILD.md) · [S4](../s4-source/BUILD.md) · [S8](../s8-source/STATUS.md) · [S9](../s9-source/BUILD.md) |
| S10–S14 | Bidirectional AirDrop, an unsuccessful S11 run and working audio and video calls at S14. | [S10](../s10-source/STATUS.md) · [S11](../s11-source/STATUS.md) · [S14](../s14-source/STATUS.md) |
| S15–S19 | Distinct AOT files, Xcode, r5k identity and L13. S19 passed 52 checks. | [S19](../s19-source/BUILD.md) · [Results](../s19-source/STATUS.md) |
| S20–S22 | Revision 34 r3 was withdrawn. The team then applied 38 r5 and 30 r1 to reach L17. | [L17](../s23-source/REPLAY.json) · [34 r3](../s23-source/history/withdrawn-34-r3/34-GG-HAO-CODE-BUDGET-r3.patch) |
| S23 → SATA | The 20 SATA checks include the 13 S23 checks. The system moved from USB. The original register counted 68 interventions. | [SATA](../s23-source/sources/history/SATA-r6/GG-SATA-Verificare.command.txt) · [USDZ 39 · withdrawn](history/S23/withdrawn-39/39-GG-HAO-STUB-USD-WORLD-r1.patch) |
| S24 | Restored symptomsd. 17 post-boot checks. Separately, 39 integrity checks and 17 unread Preboot entries. Explicit CWF-GAP registration brought the count to 69. | [S24](../s23-source/EVIDENCE.json) · [Registry](../s23-source/REGISTRY.json) |
| S25 · 20.12 | 24 post-boot checks. Both Spotlight services and avconferenced were restored. CoreWiFi still loaded libGGCWFGap r2. A separate read of the 17 Cryptex S4 entries was reported on S25. | [S25](EVIDENCE.json) · [S24 → S25 → S5](#delta) |
| Cryptex S5 · 20.12 | Original Build E CoreWiFi without the r2 library. Three interventions moved into the cache. 118 preflight checks and 26 after boot. | [S5](evidence/S5.json) · [Source](cryptex/unelte/gg_s5_edits.py) |
| S26 · 21.12 | L18 on Cryptex S5. 27 preparation checks, 42 after boot and 41 at closure. Each set has its own scope. | [L18](REPLAY.json) · [S26](EVIDENCE.json) · [Closing check](history/S26/GG-Inchidere-S26.command.txt) |

<a name="delta"></a>

## What remained on the system

Short digest prefixes identify historical observations. Verify full files before use.

| File | S24 | S25 | Cryptex S5 → S26 |
|---|---|---|---|
| corespotlightd | 3857afa5 | 7e030636 | 7e030636 |
| managedcorespotlightd | f9915e29 | 16b1e333 | 16b1e333 |
| avconferenced | 0761d373 | 3c6e0c08 | 3c6e0c08 |
| symptomsd | 9be3af59 | 9be3af59 | 9be3af59 |
| CoreWiFi | 2b21aace | 2b21aace | 7d8694dd |
| libGGCWFGap | 966b7d38 | 2ca6d85f | — |
| libGGX86ObjCGap | e047a436 | — | — |
| libGGAVCGuard | 83589c26 | — | 2442a65f in cache only |
| libhao | 768b313b | 768b313b | 768b313b → f1c5dadb |

A dash indicates the absence of a standalone library. S25 comes from the register. The complete intermediate transaction and the r2 producer are outside this release.

## Disposition of the 88 records

The 86 original cards appear in the archive below. The two additional observations are recorded here. The 21 December decision supersedes the earlier labels.

- **063 and 080.** logd_reporter passed six modes. Both VoiceOver Utility copies have distinct .aot9 caches. The owner confirmed VoiceOver Utility and FaceTime. [Checks](history/S26/GG-S26-Dupa.command.txt)
- **076, 078 and 083.** The owner closed follow-up for calls, Messages sync and Xcode Locations. Earlier latency measurements remain historical.
- **086.** The FaceTime ringback tone was audible in headphones but inaudible through the built-in speakers at the requested level. No patch. [Audio probe](diagnostics/gg-sunet.m)
- **087.** The displaypolicyd and mediaanalysisd denials match the gmux and media options in [RestrictEvents](https://github.com/acidanthera/RestrictEvents/blob/9265e787bbd288ef6f7d5cee2cb77e751377b4ef/README.md). No GG patch. [Probe](history/S26/GG-Proba-Exit78.command.txt)

**Accepted limits.** AMFI remained disabled system-wide, SIP reduced and Authenticated Root off. Some USDZ previews and sandboxed access to the AOT cache remain limited. Memory tags aid diagnosis without proving every memory problem fixed. BOOTCAMP stays read-only if Windows left cached data. The owner controls EFI.

## Homepage archive through S24

The original results, then-open questions and references are preserved from the [20 December page](https://github.com/StefanAlMare/GoldenGate-HAO/blob/10f4aced3e1c7aa4a5d170b74bc11787557b5573/README.md#mbp). See [S26 results](README.md) for the final disposition.

### S24 summary as published

<table>
<tr>
<td width="50%" valign="top"><strong>15-inch MacBook Pro from 2012</strong><br/><sub>Apple · Intel HD 4000 · GeForce GT 650M</sub><br/><br/><strong>Video calls and file transfers</strong><br/>Both callers could see and hear each other in FaceTime. We sent and received files with AirDrop. Incoming calls still take time to appear.<br/><br/><a href="#s24">Explore MacBook Pro tests →</a></td>
<td width="50%" valign="top"><strong>MacBook Pro · S24</strong><br/><a href="../../../golden-gate/build-e/s23-source/BUILD.md">Build, verification and recovery</a><br/><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s23-source/SOURCES.json">Source files</a><br/><br/>We reconstructed the source code. With the tools we tested, the main library failed to build and the identity library differed from the one on the Mac.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.md">Earlier stages</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">S14 archive</a></td>
</tr>
</table>

<a name="s24"></a>

## 2012 MacBook Pro

**MacBookPro9,1 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**Graphics and apps.** We tested accelerated graphics on both graphics processors. We worked with files in Finder and saw maps and animated backgrounds in Weather.

**Calls and files.** The MacBook appeared once in AirDrop and transferred files both ways. FaceTime video and audio worked, but the incoming call took 15 seconds to appear in the 13 December test. A mobile call took 30.2 seconds.

**Development.** Xcode opens directly and uses its own build service. We built and ran a Swift program. We can select the tools in Terminal. Xcode still rejects the same change in its settings window.

**The MacBook Pro boots from its internal SATA drive.** We moved the existing installation and checked how it behaved after a restart. All 17 S24 checks passed. The original Apple-signed `symptomsd` network service is running again. The owner also confirmed that the Mac shuts down normally.

**Test limits.** CoreWiFi remains modified. AMFI was disabled across the entire test Mac. This configuration is experimental. A clean install and a return to the previous version on this Mac still need testing.

[Hardware profile](../../../golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [Results](../../../golden-gate/build-e/s23-source/README.md) · [Build and recovery](../../../golden-gate/build-e/s23-source/BUILD.md) · [Tests and limits](../../../golden-gate/build-e/s23-source/EVIDENCE.json) · [Recipe register](../../../golden-gate/build-e/s23-source/REGISTRY.json) · [Calls and AirDrop](../../../golden-gate/build-e/s14-source/STATUS.md)

### Development timeline

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>First startup</strong><br/>We completed setup and reached the desktop on the MacBook Pro.<br/><br/><a href="../../../golden-gate/ISTORIC-A-B.en.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Windows, icons and battery</strong><br/>We tested Finder, the Dock, the battery and both graphics processors.<br/><br/><a href="../../../golden-gate/REGISTRU-TEHNIC-B.en.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Apps and developer tools</strong><br/>We tested Xcode, MacPorts and the full-size Weather map.<br/><br/><a href="../../../golden-gate/build-c/README.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Graphics on the NVIDIA card</strong><br/>We explored how an older graphics card could display newer effects.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Icons return</strong><br/>We restored icons and Control Center after a clean installation.<br/><br/><a href="../../../golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Desktop after restart</strong><br/>S10 passed 68 tests. In S11 we checked the live log again after restarting.<br/><br/><a href="../../../golden-gate/build-e/s11-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop both ways</strong><br/>We removed the duplicate device and tested sending and receiving files.<br/><br/><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>Video and audio calls</strong><br/>After an unsuccessful S13 test, calls worked in S14. The delay remained.<br/><br/><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · S17–S18</sub><br/><strong>Preparing apps</strong><br/>S17 passed 38 tests and S18 passed 44. Each copy of VoiceOver Utility can use its own prepared data.<br/><br/><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results and limits</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · S19 · Xcode</sub><br/><strong>Xcode and a Swift program</strong><br/>All 52 S19 checks passed, along with 18 Xcode startup checks and 22 checks for tool selection in Terminal.<br/><br/><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results and limits</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>17–19.12.2026 · S20–S22</sub><br/><strong>Spotlight and Find My</strong><br/>We withdrew the change that failed in S20. In S21, Spotlight passed the second test with Safari closed. In S22, the Find My memory issue remained under observation.<br/><br/><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></td>
<td width="50%" valign="top"><sub>19–20.12.2026 · S23–S24</sub><br/><strong>Moving to the internal drive</strong><br/>S23 passed 20 SATA checks, including its 13 version checks. S24 passed 39 integrity checks. Another 17 Preboot entries remained unread.<br/><br/><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></td>
</tr>
</table>

### Issues and fixes over time

Open a group to see what happened and what we tested. Numbers identify issues in the project register. Earlier results apply to the stage shown.

<details>
<summary><strong>001–024 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>Building apps</strong> <sub>· 001</sub><br/><strong>🟢 Closed</strong><br/><br/>Routed-process DYLD policy was reconciled; genuine ARM64 LTO passed the R3 hardware test.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>Opening apps made for Apple silicon</strong> <sub>· 002</sub><br/><strong>🟢 Closed</strong><br/><br/>ROUTED-DYLD r2 restored native behavior in scoped security tests.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>Control Center</strong> <sub>· 003</sub><br/><strong>🟢 Closed</strong><br/><br/>SwiftUI ABI definitions reconcile ARM and Intel Optional representations; controls worked in the tests.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>Reversed sliders and icons</strong> <sub>· 004</sub><br/><strong>🟢 Closed</strong><br/><br/>SkyLight narrow-return extension corrects RTL direction; hardware acceptance on 8 December, register later reconciled.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>Weather in the menu bar</strong> <sub>· 005</sub><br/><strong>🟢 Closed</strong><br/><br/>WeatherKit STACKPACK definitions correct narrow ARM stack arguments; menu access was confirmed.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>Opening Weather</strong> <sub>· 006</sub><br/><strong>🟢 Closed</strong><br/><br/>The same STACKPACK family corrects the ABI boundary; the app launches and remains usable.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>Weather animations</strong> <sub>· 007</sub><br/><strong>🟢 Closed</strong><br/><br/>Legacy Metal Weather contract adaptation recovered the background; the later regression is tracked separately in 060.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>The small map in Weather</strong> <sub>· 008</sub><br/><strong>🟢 Closed</strong><br/><br/>Metal Weather adaptation recovered the thumbnail in R3; precipitation is tracked separately in 061.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>Resolving project dependencies in Xcode</strong> <sub>· 009</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Xcode found the packages required by the test project. The xcodebuild command completed without an error.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>How apps find their own files</strong> <sub>· 010</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>The S19 fix lets the app identify its own files. The Swift compiler found the libraries in Xcode.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>Building and running a Swift program</strong> <sub>· 011</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Swift Package Manager built a program for the Intel processor. The program ran on the MacBook Pro.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>On-screen feedback for Fn keys</strong> <sub>· 012</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>Behavior was verified with Control Center; no separate MenuBarAgent patch is needed.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>Dots under open apps in the Dock</strong> <sub>· 013</sub><br/><strong>🟢 Closed</strong><br/><br/>Correcting the SkyLight Boolean return recovered running indicators and Cmd+Tab in hardware tests.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>The network icon with and without Ethernet</strong> <sub>· 014</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>The primary-Ethernet interface behavior is native; the owner chose no patch.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>Blank icons after a restart</strong> <sub>· 015</sub><br/><strong>🟢 Closed</strong><br/><br/>K1c reconciled Intel/Kepler initialization and lowering; restart and cold boot were confirmed.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>Graphics acceleration on the NVIDIA card</strong> <sub>· 016</sub><br/><strong>🟢 Closed</strong><br/><br/>Identity-driven Kepler lowering and framebuffer activation passed attachment/glyph tests.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>Reusing prepared graphics effects</strong> <sub>· 017</sub><br/><strong>🟢 Closed</strong><br/><br/>A compatibility guard handles the sliceIDForDevice contract on legacy GPUs; scoped verification.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>Menu responsiveness</strong> <sub>· 018</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Upstream Swift metadata memoization reduced latency; redundant local patches were retired.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>Finding developer tools</strong> <sub>· 019</sub><br/><strong>🟢 Closed</strong><br/><br/>Typed xcrun and dyld_get_image_versions boundaries were adapted in the runtime.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>Opening projects in Xcode</strong> <sub>· 020</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Xcode now starts directly and uses its own Swift Build service. Tool selection in the settings window remains open in 083.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>Repeated restarts during startup</strong> <sub>· 021</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>Missing thunk pairs cause aborts; only the required minimal IF set is installed.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>Icons in Finder</strong> <sub>· 022</sub><br/><strong>🟢 Closed</strong><br/><br/>HAOIF definitions correct the narrow root-identity return; the agent listener worked in the verified scope.<br/><br/><sub><a href="../../../golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>Authentication prompts</strong> <sub>· 023</sub><br/><strong>🟡 Under observation</strong><br/><br/>The password dialog works; a new specific Metal compilation was not observed in the test window.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>Opening Safari settings</strong> <sub>· 024</sub><br/><strong>🟢 Closed</strong><br/><br/>The correct cached Metal provider (R5B) removed the crash; Safari Settings hardware test accepted.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>The display when the camera starts</strong> <sub>· 025</sub><br/><strong>🟢 Closed</strong><br/><br/>The QuartzCore/WindowServer guard addresses the filter boundary; Photo Booth and FaceTime were tested.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>Options in the Share menu</strong> <sub>· 026</sub><br/><strong>🟢 Closed</strong><br/><br/>AGGSPI-ORDER corrects native-boundary ordering; the Share menu recovered on hardware.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>Background transfers</strong> <sub>· 027</sub><br/><strong>🟢 Closed</strong><br/><br/>A common unresolved-import rule also covers lazy binding; the second boot confirmed scoped stability.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>Camera reliability</strong> <sub>· 028</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>The camera worked in video tests after the S3 fix. The owner confirmed it was usable.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>Starting Python with Apple’s tools</strong> <sub>· 029</sub><br/><strong>🟢 Closed</strong><br/><br/>Launch policy and architecture preference were corrected; CLT Python worked in the S3 inventory.<br/><br/><sub><a href="../../../golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>Diagnosing Python startup errors</strong> <sub>· 030</sub><br/><strong>🟢 Closed</strong><br/><br/>The S3 inventory no longer shows the prior messages; no uninstalled candidate is separately promoted.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>Updating the compatibility software</strong> <sub>· 031</sub><br/><strong>🟢 Closed</strong><br/><br/>The e0422273 base was integrated with local deltas retained and accepted on R3 hardware.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>Previewing 3D models</strong> <sub>· 032</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>L1 repaired the HAO loading boundary; the GT 650M Placement Heap limit remains.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>Switching weather map layers</strong> <sub>· 033</sub><br/><strong>🟢 Closed</strong><br/><br/>Texture and depth/stencil guards enabled layer switching and returning from the large map.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>Picture and sound in FaceTime</strong> <sub>· 034</sub><br/><strong>🟢 Confirmed in real calls</strong><br/><br/>S14: picture and sound in both directions, plus mobile-call audio. Video negotiation compatibility preserves observed quality; HEVC is not qualified, and call delay remains at 076.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>Flicker in transparent areas</strong> <sub>· 035</sub><br/><strong>🟢 Closed</strong><br/><br/>The owner confirmed that the flicker has stopped on the GeForce GT 650M.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>Sharing files between devices</strong> <sub>· 036</sub><br/><strong>🟢 Closed</strong><br/><br/>Swift-boundary corrections were integrated progressively; S10 two-way transfers provide the functional witness.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>Using disks and USB sticks</strong> <sub>· 037</sub><br/><strong>🟢 Closed</strong><br/><br/>FAT/exFAT native-driver routing and NTFS guard; read/write accepted without claiming every layout.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>Accessing the startup partition</strong> <sub>· 037B</sub><br/><strong>🟢 Closed</strong><br/><br/>FAT filesystem routing recovered mounting in the hardware test; does not authorize EFI writes.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>Resetting Control Center</strong> <sub>· 038</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>XPC verification confirmed native panel reset, not menu-bar icon reset.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>Sending files with AirDrop</strong> <sub>· 039</sub><br/><strong>🟢 Closed</strong><br/><br/>ABI and runtime corrections enabled transfer; both S10 directions had matching digests.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>Using Windows disks</strong> <sub>· 040</sub><br/><strong>🟢 Closed</strong><br/><br/>BOOTCAMP read-write mounting is confirmed through authorized macFUSE/ntfs-3g integration; not universal AuxKC support.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>Checks before installation</strong> <sub>· 041</sub><br/><strong>🟡 Follow-up needed</strong><br/><br/>We check the selected drive and recovery options before installation. Cleanup of temporary directories still needs verification.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/installer/README.md">Installation</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>Graphics processing on GeForce</strong> <sub>· 042</sub><br/><strong>🟡 Under observation</strong><br/><br/>The layouts signature did not recur in the monitored interval; reopen only on regression.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>Green camera light</strong> <sub>· 043</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>The owner confirmed that the green light goes out after the app using the camera closes.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>External display through a Thunderbolt hub</strong> <sub>· 044</sub><br/><strong>⚪ Deferred</strong><br/><br/>Direct adapter works; hub deferred until after SSD migration.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>How long apps take to open the first time</strong> <sub>· 045</sub><br/><strong>⚪ Earlier result</strong><br/><br/>S14 tests showed no clear improvement in launch times. Monitoring of Swift apps has ended. Incoming call delays are measured separately.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>Finding files with Spotlight</strong> <sub>· 046</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>Native ObjC boundary was completed; hybridsearchd remains disabled by operational decision.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>Checking startup settings</strong> <sub>· 047</sub><br/><strong>⚪ Handled separately</strong><br/><br/>Provenance verification belongs to the owner and coordinator; no agent EFI modification.<br/><br/><sub><a href="../../../golden-gate/governance/ARCHITECTURE.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>Overlapping desktop icons</strong> <sub>· 048</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>Finder behavior handled without a patch; manual workaround documented, not automated.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>Prohibition symbol on Xcode tools</strong> <sub>· 049</sub><br/><strong>🟢 Closed</strong><br/><br/>LaunchServices association and launcher slices recovered icons in the tested scope.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>Icons, widgets and Safari after an update</strong> <sub>· 050</sub><br/><strong>🟢 Closed</strong><br/><br/>Duplicate on-disk provider was retired; the single R5B cached route recovered the interface.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>Desktop wallpaper and camera</strong> <sub>· 051</sub><br/><strong>🟢 Closed</strong><br/><br/>R6E removed problematic WithObserver redirects; wallpaper and camera were confirmed.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>Repeated failures while preparing graphics</strong> <sub>· 052</sub><br/><strong>🟢 Closed</strong><br/><br/>Compiler guard accepted since S3; S9/S10 recorded no crashes in the tested window.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>Find My in the background</strong> <sub>· 053</sub><br/><strong>🟡 Monitoring</strong><br/><br/>In S22, the Find My service could still exceed its memory limit. We are watching for further stops during everyday use.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>Network computers in Finder</strong> <sub>· 054</sub><br/><strong>🟢 Closed</strong><br/><br/>Network reappeared and was confirmed on hardware; no dedicated patch.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>3D files in Preview</strong> <sub>· 055</sub><br/><strong>🔴 Known limitation</strong><br/><br/>We withdrew the change for USDZ files. Positioning 3D objects in Preview remains a problem.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>Receiving files with AirDrop</strong> <sub>· 056</sub><br/><strong>🟢 Closed</strong><br/><br/>Swift and runtime corrections retained; receive and send passed in S10.<br/><br/><sub><a href="../../../golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>Readable diagnostic messages</strong> <sub>· 057</sub><br/><strong>🔴 Partially resolved</strong><br/><br/>At the S11 restart, adapter messages were readable, but the general log had 551 unreadable messages out of 269,970. This is separate from the successful log stream check (071).<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>Graphics messages in Terminal</strong> <sub>· 058</sub><br/><strong>🟢 Closed</strong><br/><br/>DIAG-QUIET separates diagnostics from normal output; S3 integration accepted.<br/><br/><sub><a href="../../../golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>Approving remote commands</strong> <sub>· 059</sub><br/><strong>⚪ Engineering rule</strong><br/><br/>Scripts use the established authorization route; workflow rule, no HAO patch.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>Animated background in Weather</strong> <sub>· 060</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>We restored the animation in S4. The owner confirmed that Weather displays its animated background.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>Precipitation on the small map</strong> <sub>· 061</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>After the S5 graphics change, the small map in Weather displays precipitation again on this Mac.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>Network service stability</strong> <sub>· 062</sub><br/><strong>🟢 Confirmed in S24</strong><br/><br/>CoreWiFi loads a helper for the missing function. The original Apple-signed symptomsd service runs again. Wi-Fi reconnection after wake still needs testing.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s23-source/sources/wifi/gg_cwf_gap.c">Code</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>Error reporting reliability</strong> <sub>· 063</sub><br/><strong>🟡 Under observation</strong><br/><br/>The S11 receipt recorded one crash since installation and zero after restart. S12 reported no crashes in its test window. Root cause and longer-term behaviour remain to be checked.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>Xcode appeared twice in the Dock</strong> <sub>· 064</sub><br/><strong>⚪ Earlier result</strong><br/><br/>The previous fix for the duplicate icon has been retired. Xcode now opens from its usual location.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s8-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>Files needed to repeat the tests</strong> <sub>· 065</sub><br/><strong>⚪ Handled separately</strong><br/><br/>SOURCE-CLOSURE is the single register; recovery belongs to the coordinator and Current Golden.<br/><br/><sub><a href="../../../golden-gate/source-closure/SOURCE-CLOSURE.json">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>The MacBook restarted at shutdown</strong> <sub>· 066</sub><br/><strong>🟢 Closed by the owner</strong><br/><br/>The owner confirmed normal shutdown after adjusting the EFI configuration. The exact cause was not independently established. The S11 input-device observation remains in the history.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>Reliability of Swift apps</strong> <sub>· 067</sub><br/><strong>🟢 Closed</strong><br/><br/>L6 reconciliation and S8 testing closed the symptom in scope; retain useful guards.<br/><br/><sub><a href="../../../golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="../../../golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>Duplicate devices in AirDrop</strong> <sub>· 068</sub><br/><strong>🟢 Closed in S12</strong><br/><br/>SWIFT-ACFUNCS completes HAO's registration of Swift accessible functions. The MacBook appeared once on both iMac and iPhone; files transferred in both directions matched their digests.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>Graphics calculations on GeForce GT 650M</strong> <sub>· 069</sub><br/><strong>🟢 Confirmed in S12</strong><br/><br/>The AIR-I16 adaptation from Core2 research again passed the MPS checks on both GPUs: 10/10; six functions legalized, zero refusals.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s10-source/src/AirI16.mm">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>Finder menus</strong> <sub>· 070</sub><br/><strong>⚪ Monitoring ended</strong><br/><br/>The menu safeguard did not need to intervene during the S19 test. The owner ended monitoring.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>Viewing live system logs</strong> <sub>· 071</sub><br/><strong>🟢 Closed in test scope</strong><br/><br/>MAINSTACK-KEEP: log stream ran for 12 seconds after the S11 restart (1,807 timestamped messages) and again in S12. Full log decoding is a separate issue (057).<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>Starting up after updates</strong> <sub>· 072</sub><br/><strong>🔴 Open</strong><br/><br/>After an update, the startup configuration must match the installed system version. This still needs testing on this Mac.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>073–085 · 13 entries · Latest results</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>Precompiled application code</strong> <sub>· 073</sub><br/><strong>🟢 Manifest verified</strong><br/><br/>We checked all 2,875 entries in the AOT manifest. The publication review did not reread each file on the Mac.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>App access to system features</strong> <sub>· 074</sub><br/><strong>🔴 Research</strong><br/><br/>The Tahoe compatibility layer differs from Golden's. Effects on services and apps remain under investigation while preserving normal authorization and isolation.<br/><br/><sub><a href="../../../golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="../../../golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>Unlocking with Apple Watch</strong> <sub>· 075</sub><br/><strong>⚪ No public confirmation</strong><br/><br/>The code includes an adaptation. Unlocking this Mac with the watch has no public confirmation test.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Details</a> · <a href="../../../golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>Incoming call delay</strong> <sub>· 076</sub><br/><strong>🟡 Retest pending</strong><br/><br/>In S14, FaceTime calls appeared after 15 seconds and mobile calls after 30.2 seconds. We still need to measure these delays on internal SATA.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>Response times in Swift apps</strong> <sub>· 077</sub><br/><strong>⚪ Monitoring ended</strong><br/><br/>The owner ended monitoring. We have not established a link to delayed incoming calls.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-078"></a><strong>Messages in iCloud</strong> <sub>· 078</sub><br/><strong>🔴 Open</strong><br/><br/>Deletion syncing across devices still needs testing. No link to the client identity issue in Settings has been demonstrated.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-079"></a><strong>Reading older graphics files</strong> <sub>· 079</sub><br/><strong>🔵 Documented in source</strong><br/><br/>The test code checks for a safeguard used when reading Metal graphics archives. Each app still needs its own functional test.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/05-tranzactii-S17-S18-S19/S18/dupa/mkdupa18.py">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-080"></a><strong>Two copies of VoiceOver Utility</strong> <sub>· 080</sub><br/><strong>🟢 Confirmed in S19</strong><br/><br/>The two copies used separate files in S19. A further check of mapped filenames was deferred.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-081"></a><strong>Xcode opens directly</strong> <sub>· 081</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>All 18 checks passed with the original app and its own build service. The old launcher and helper service were archived.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-082"></a><strong>Choosing Xcode tools in Terminal</strong> <sub>· 082</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>All 22 checks of command-line selection and the selected tools passed. Choosing tools in the Xcode window is a separate test.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-083"></a><strong>Switching versions in Xcode settings</strong> <sub>· 083</sub><br/><strong>🔴 Open</strong><br/><br/>In Settings → Locations, the service rejects the change when checking the signature of the requesting program. Selection in Terminal works.<br/><br/><sub><a href="../../../golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="../../../golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="../../../golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Diag.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-084"></a><strong>Spotlight</strong> <sub>· 084</sub><br/><strong>🟢 Confirmed in the S21 test</strong><br/><br/>The indexing service passed the second test with Safari closed. Operation with Safari open requires a separate test.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-085"></a><strong>Application security</strong> <sub>· 085</sub><br/><strong>🔴 Open</strong><br/><br/>AMFI is disabled system-wide on the test MacBook. We do not recommend this configuration for everyday use.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">Results</a> · <a href="../../../golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### What still needs work on MacBook Pro

<table>
<tr>
<td width="50%" valign="top"><strong>Incoming calls appear late</strong><br/>The system now runs on internal SATA. We still need to measure how long it takes incoming calls to appear.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#mbp-076">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Find My reliability</strong><br/>We are checking whether memory use causes the location service to stop during everyday use.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#mbp-053">Issue details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Message syncing</strong><br/>We need to check whether deleting a message on one device removes it from the other devices connected to iCloud.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#mbp-078">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Choosing tools in Xcode</strong><br/>The settings window rejects the change during an app signature check. We can make the selection in Terminal.<br/><br/><sub><a href="../../../golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#mbp-083">Issue details</a></sub></td>
</tr>
</table>

We are also tracking [application security](#mbp-085), [startup after updates](#mbp-072) and [3D files in Preview](#mbp-055).

