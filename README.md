<div align="center">


<img src="golden-gate/images/project/hero-en.svg" width="1200" alt="Golden Gate — HAO" />


**An independent, hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao).**


[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [How to build the sources](golden-gate/BUILD-GUIDE.md)

</div>


## Two computers. One architecture.

**A second life for Intel computers.** Golden Gate aims to make modern macOS usable on hardware that is no longer officially supported. Booting is just the beginning: we test applications, graphics, communications and everyday use on real computers.

The project develops compatibility on top of HAO, with original macOS, OCLP and PSP as protected inputs. Hardware-specific modules are designed for reproducible building, updating and repair.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBookPro9,1 — Genuine Apple (2012)</strong><br/>Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/><strong>AirDrop, FaceTime and accelerated graphics</strong><br/>S12 accepted: 81/0/0. S14 confirms two-way video and sound; call latency remains open.<br/><br/>78 issue records · 56 locally counted recipes.<br/><br/><a href="#mbp">See what works on MacBook Pro →</a><br/><a href="golden-gate/build-e/s14-source/STATUS.md">Verified results and limits</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300 — Hackintosh</strong><br/>ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti<br/><br/><strong>Updated HAO, NTFS and Xcode</strong><br/>The updated Penryn foundation is running. The camera indicator works correctly; Weather launches, NTFS mounts read/write on the tested volume, and Xcode 27.2 opens.<br/><br/>89 issue records · full R348 acceptance open.<br/><br/><a href="#core">See what works on Core 2 →</a><br/><a href="golden-gate/core2/r10-source/STATUS.md">Verified results and limits</a></td>
</tr>
</table>

**Updated: 14 December 2026.** Both platforms run Golden 27.2.1 (26B131). These numbers describe registers and tests, not a compatibility percentage. A tested feature does not mean the entire installation has been accepted.

[Source code, evidence and instructions](#construieste) · [What remains on MacBook Pro](#mbp-next) · [What remains on Core 2](#core-next)

🟢 Confirmed in stated scope · 🟡 Candidate, observation or pending verification · 🔴 Open · 🔵 Qualified, not installed · ⚪ Historical, limitation or decision.


---


<a name="mbp"></a>


## MacBookPro9,1 — Genuine Apple

**Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**What works:** S12 confirmed single-entry AirDrop discovery and two-way transfers, Weather maps and animated backgrounds, Control Center, Finder, Preview and Metal tests on both GPUs. S14 added confirmation of real two-way FaceTime video with picture and sound, plus audio in the mobile-call test.

**Current state:** S12 remains the accepted reference (81 PASS / 0 FAIL / 0 NOT_VERIFIED). S14 is installed but has 44 PASS / 2 FAIL / 0 NOT_VERIFIED: both failures are call delays. The unqualified HEVC capability does not negate the observed video result.

**Next direction:** stabilize calls and the remaining features, then update OCLP, PSP and HAO in a separate phase before migration to the internal SSD.

[Hardware profile](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [S12–S14 status](golden-gate/build-e/s14-source/STATUS.md) · [Build and recovery](golden-gate/build-e/s14-source/BUILD.md) · [Complete register](golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json)

### Development timeline

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>First desktop</strong><br/>Boot and initial setup; demonstration on a genuine MacBook Pro.<br/><br/><a href="golden-gate/ISTORIC-A-B.en.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Usable interface</strong><br/>Dual-GPU, Finder, Dock and battery experiments; retained as history.<br/><br/><a href="golden-gate/REGISTRU-TEHNIC-B.en.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Development environment</strong><br/>Clang, LTO, Xcode and MacPorts; large Weather map and background.<br/><br/><a href="golden-gate/build-c/README.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Graphics research</strong><br/>Kepler lowering and AIR; algorithmic findings, not redistributed modified payload.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Clean foundation, desktop and Metal</strong><br/>Login, icons, Control Center and graphics provider; differential testing.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Desktop consolidation</strong><br/>S10 accepted 68/0/0; S11 installed without full acceptance. The log stream check passes after restart.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop recovered</strong><br/>Single-entry discovery, two-way transfers and 81/0/0 in acceptance.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>FaceTime and calls</strong><br/>Failed S13 followed by S14: picture and sound in real calls; latency remains the priority.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
</tr>
</table>


### Issues, in ascending register order

Cards preserve the chronological issues, mechanisms and results without renumbering. Check the stated stage: an earlier repair is not automatically qualified on the new foundation. Expand the details for source code and evidence.

<details>
<summary><strong>001–024 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>001 — Linker and LTO</strong><br/><strong>🟢 Closed</strong><br/><br/>Routed-process DYLD policy was reconciled; genuine ARM64 LTO passed the R3 hardware test.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>002 — DYLD policy for translated apps</strong><br/><strong>🟢 Closed</strong><br/><br/>ROUTED-DYLD r2 restored native behavior in scoped security tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>003 — Control Center crashed</strong><br/><strong>🟢 Closed</strong><br/><br/>SwiftUI ABI definitions reconcile ARM and Intel Optional representations; controls worked in the tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>004 — Reversed sliders and icons</strong><br/><strong>🟢 Closed</strong><br/><br/>SkyLight narrow-return extension corrects RTL direction; hardware acceptance on 8 December, register later reconciled.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>005 — Weather menu crashed</strong><br/><strong>🟢 Closed</strong><br/><br/>WeatherKit STACKPACK definitions correct narrow ARM stack arguments; menu access was confirmed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>006 — Weather failed to launch</strong><br/><strong>🟢 Closed</strong><br/><br/>The same STACKPACK family corrects the ABI boundary; the app launches and remains usable.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>007 — Animated background crash</strong><br/><strong>🟢 Closed</strong><br/><br/>Legacy Metal Weather contract adaptation recovered the background; the later regression is tracked separately in 060.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>008 — Small map crash</strong><br/><strong>🟢 Closed</strong><br/><br/>Metal Weather adaptation recovered the thumbnail in R3; precipitation is tracked separately in 061.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>009 — xcodebuild cannot resolve SwiftPM</strong><br/><strong>⚪ Deferred</strong><br/><br/>The limitation remains documented; resume after the final snapshot and SSD migration.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>010 — NSBundle executable path</strong><br/><strong>⚪ Accepted limitation</strong><br/><br/>Routed processes may report the HAO executable; accepted limitation, no new patch.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>011 — SwiftPM build/test without workaround</strong><br/><strong>⚪ Deferred</strong><br/><br/>Full workflow deferred by the 11 December decision; distinct from working Xcode builds.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>012 — Fn-key overlays</strong><br/><strong>⚪ Closed without patch</strong><br/><br/>Behavior was verified with Control Center; no separate MenuBarAgent patch is needed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>013 — Dock running indicators</strong><br/><strong>🟢 Closed</strong><br/><br/>Correcting the SkyLight Boolean return recovered running indicators and Cmd+Tab in hardware tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>014 — Wi-Fi/Ethernet indicator</strong><br/><strong>⚪ Closed without patch</strong><br/><br/>The primary-Ethernet interface behavior is native; the owner chose no patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>015 — Blank icons after restart</strong><br/><strong>🟢 Closed</strong><br/><br/>K1c reconciled Intel/Kepler initialization and lowering; restart and cold boot were confirmed.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>016 — GT 650M Metal acceleration</strong><br/><strong>🟢 Closed</strong><br/><br/>Identity-driven Kepler lowering and framebuffer activation passed attachment/glyph tests.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>017 — Incompatible Metal binary archives</strong><br/><strong>🟢 Closed</strong><br/><br/>A compatibility guard handles the sliceIDForDevice contract on legacy GPUs; scoped verification.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>018 — Slow menu bar</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Upstream Swift metadata memoization reduced latency; redundant local patches were retired.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>019 — xcrun failed</strong><br/><strong>🟢 Closed</strong><br/><br/>Typed xcrun and dyld_get_image_versions boundaries were adapted in the runtime.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>020 — Xcode launcher and GUI builds</strong><br/><strong>🟢 Closed</strong><br/><br/>Toolchain and launcher integration enabled Locations and Command+B; the build matrix is documented.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>021 — Boot loop with complete IF set</strong><br/><strong>⚪ Accepted limitation</strong><br/><br/>Missing thunk pairs cause aborts; only the required minimal IF set is installed.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>022 — Finder and IconServices</strong><br/><strong>🟢 Closed</strong><br/><br/>HAOIF definitions correct the narrow root-identity return; the agent listener worked in the verified scope.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>023 — SecurityAgent dialogs</strong><br/><strong>🟡 Under observation</strong><br/><br/>The password dialog works; a new specific Metal compilation was not observed in the test window.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>024 — Safari Settings crashed</strong><br/><strong>🟢 Closed</strong><br/><br/>The correct cached Metal provider (R5B) removed the crash; Safari Settings hardware test accepted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>025 — Camera reset WindowServer</strong><br/><strong>🟢 Closed</strong><br/><br/>The QuartzCore/WindowServer guard addresses the filter boundary; Photo Booth and FaceTime were tested.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>026 — Empty Share menu</strong><br/><strong>🟢 Closed</strong><br/><br/>AGGSPI-ORDER corrects native-boundary ordering; the Share menu recovered on hardware.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>027 — nsurlsessiond crashes</strong><br/><strong>🟢 Closed</strong><br/><br/>A common unresolved-import rule also covers lazy binding; the second boot confirmed scoped stability.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>028 — Camera service crashed</strong><br/><strong>🟢 Closed</strong><br/><br/>GL/TSD key guard and provider integration received S3 hardware acceptance.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>029 — CLT Python failed to start</strong><br/><strong>🟢 Closed</strong><br/><br/>Launch policy and architecture preference were corrected; CLT Python worked in the S3 inventory.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>030 — Python dyld_stub_binder diagnostics</strong><br/><strong>🟢 Closed</strong><br/><br/>The S3 inventory no longer shows the prior messages; no uninstalled candidate is separately promoted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>031 — Upstream runtime reconciliation</strong><br/><strong>🟢 Closed</strong><br/><br/>The e0422273 base was integrated with local deltas retained and accepted on R3 hardware.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>032 — Preview and CoreUSDEdit</strong><br/><strong>⚪ Accepted limitation</strong><br/><br/>L1 repaired the HAO loading boundary; the GT 650M Placement Heap limit remains.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>033 — Weather layer-switch crash</strong><br/><strong>🟢 Closed</strong><br/><br/>Texture and depth/stencil guards enabled layer switching and returning from the large map.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>034 — FaceTime video and audio</strong><br/><strong>🟢 Confirmed in real calls</strong><br/><br/>S14: picture and sound in both directions, plus mobile-call audio. Video negotiation compatibility preserves observed quality; HEVC is not qualified, and call delay remains at 076.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>035 — NVIDIA transparency flicker</strong><br/><strong>🟢 Closed</strong><br/><br/>BUFCOH handles discrete-GPU buffer coherence; R4 hardware test passed in the observed window.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>036 — sharingd and Swift Error values</strong><br/><strong>🟢 Closed</strong><br/><br/>Swift-boundary corrections were integrated progressively; S10 two-way transfers provide the functional witness.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>037 — FAT, exFAT and NTFS mounting</strong><br/><strong>🟢 Closed</strong><br/><br/>FAT/exFAT native-driver routing and NTFS guard; read/write accepted without claiming every layout.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>037B — EFI partition mounting</strong><br/><strong>🟢 Closed</strong><br/><br/>FAT filesystem routing recovered mounting in the hardware test; does not authorize EFI writes.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>038 — Control Center reset</strong><br/><strong>⚪ Closed without patch</strong><br/><br/>XPC verification confirmed native panel reset, not menu-bar icon reset.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>039 — AirDrop sending</strong><br/><strong>🟢 Closed</strong><br/><br/>ABI and runtime corrections enabled transfer; both S10 directions had matching digests.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>040 — NTFS and third-party components</strong><br/><strong>🟢 Closed</strong><br/><br/>BOOTCAMP read-write mounting is confirmed through authorized macFUSE/ntfs-3g integration; not universal AuxKC support.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>041 — Installer engine reservations</strong><br/><strong>⚪ Engineering rule</strong><br/><br/>Preflight, dynamic target and recovery requirements; engineering rule, not a usability defect.<br/><br/><sub><a href="golden-gate/installer/README.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>042 — Internal GeForce pipeline</strong><br/><strong>🟡 Under observation</strong><br/><br/>The layouts signature did not recur in the monitored interval; reopen only on regression.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>043 — Camera indicator remained on</strong><br/><strong>🟢 Closed</strong><br/><br/>Camera integration and GL/TSD guard allowed the indicator to clear after quitting in S3.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>044 — HDMI through Thunderbolt hub</strong><br/><strong>⚪ Deferred</strong><br/><br/>Direct adapter works; hub deferred until after SSD migration.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>045 — Slow first launch</strong><br/><strong>🟡 Under investigation</strong><br/><br/>S14 measurements show no clear startup gain from AOT. Investigation continues under 076 and 077; no unproven speedup is claimed.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>046 — Spotlight crash loop</strong><br/><strong>⚪ Accepted limitation</strong><br/><br/>Native ObjC boundary was completed; hybridsearchd remains disabled by operational decision.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>047 — EFI fingerprint difference</strong><br/><strong>⚪ Handled separately</strong><br/><br/>Provenance verification belongs to the owner and coordinator; no agent EFI modification.<br/><br/><sub><a href="golden-gate/governance/ARCHITECTURE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>048 — Overlapping desktop icons</strong><br/><strong>⚪ Closed without patch</strong><br/><br/>Finder behavior handled without a patch; manual workaround documented, not automated.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>049 — Prohibited icon on Xcode tools</strong><br/><strong>🟢 Closed</strong><br/><br/>LaunchServices association and launcher slices recovered icons in the tested scope.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>050 — Icon, widget and Safari regression</strong><br/><strong>🟢 Closed</strong><br/><br/>Duplicate on-disk provider was retired; the single R5B cached route recovered the interface.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>051 — R6C wallpaper and camera regression</strong><br/><strong>🟢 Closed</strong><br/><br/>R6E removed problematic WithObserver redirects; wallpaper and camera were confirmed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>052 — Repeated MTLCompilerService crashes</strong><br/><strong>🟢 Closed</strong><br/><br/>Compiler guard accepted since S3; S9/S10 recorded no crashes in the tested window.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>053 — Find My and HAO memory</strong><br/><strong>🔴 Open</strong><br/><br/>Find My launched on S12; its agent had 13 terminations since boot, one after AOT preparation. Actual allocations remain under investigation without relaxing memory limits.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/ISS-053-DIFFERENTIAL.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>054 — Network missing from Finder</strong><br/><strong>🟢 Closed</strong><br/><br/>Network reappeared and was confirmed on hardware; no dedicated patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>055 — Dynamic USDZ loading</strong><br/><strong>⚪ Deferred</strong><br/><br/>Further investigation deferred; retain HAO L1 repair and hardware boundary.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>056 — sharingd receive crashes</strong><br/><strong>🟢 Closed</strong><br/><br/>Swift and runtime corrections retained; receive and send passed in S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>057 — System log decoding</strong><br/><strong>🔴 Partially resolved</strong><br/><br/>At the S11 restart, adapter messages were readable, but the general log had 551 unreadable messages out of 269,970. This is separate from the successful log stream check (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>058 — Unwanted Metal messages in stderr</strong><br/><strong>🟢 Closed</strong><br/><br/>DIAG-QUIET separates diagnostics from normal output; S3 integration accepted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>059 — sudo over shared SSH connection</strong><br/><strong>⚪ Engineering rule</strong><br/><br/>Scripts use the established authorization route; workflow rule, no HAO patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>060 — Dynamic Weather background missing</strong><br/><strong>🟢 Closed</strong><br/><br/>AIR amplification in S4 recovered the animated, fluid background in the reported hardware test.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>061 — Weather thumbnail lacked precipitation</strong><br/><strong>🟢 Closed</strong><br/><br/>ASTC/Metal adaptation was accepted on S5 hardware; Weather works in the qualified MBP scope.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>062 — symptomsd crash loop</strong><br/><strong>🟢 Closed</strong><br/><br/>Common ObjC layer provides the missing Wi-Fi profile selector; S4 result is recorded.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>063 — logd_reporter crashes</strong><br/><strong>🟡 Under observation</strong><br/><br/>The S11 receipt recorded one crash since installation and zero after restart. S12 reported no crashes in its test window. Root cause and longer-term behaviour remain to be checked.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>064 — Duplicate Xcode in Dock</strong><br/><strong>🟢 Closed</strong><br/><br/>Reversible relocation of the real app and links removed the duplicate.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>065 — Outstanding sources and documents</strong><br/><strong>⚪ Handled separately</strong><br/><br/>SOURCE-CLOSURE is the single register; recovery belongs to the coordinator and Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>066 — IOHIDFamily panic</strong><br/><strong>⚪ Observation closed</strong><br/><br/>The S11 restart recorded no new panics since S5. No new repair is claimed; reopen if the issue recurs.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>067 — Swift values contaminated by plan words</strong><br/><strong>🟢 Closed</strong><br/><br/>L6 reconciliation and S8 testing closed the symptom in scope; retain useful guards.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>068 — Duplicate AirDrop computer/person</strong><br/><strong>🟢 Closed in S12</strong><br/><br/>SWIFT-ACFUNCS completes HAO's registration of Swift accessible functions. The MacBook appeared once on both iMac and iPhone; files transferred in both directions matched their digests.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>069 — MPS on Kepler GT 650M</strong><br/><strong>🟢 Confirmed in S12</strong><br/><br/>The AIR-I16 adaptation from Core2 research again passed the MPS checks on both GPUs: 10/10; six functions legalized, zero refusals.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>070 — Finder menus could stall</strong><br/><strong>🟢 Confirmed in S12</strong><br/><br/>The systemic guard closes stuck menu sessions without disturbing normal menus. In S12 it intervened once; no menu session remained stuck.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>071 — log stream crashes on first message</strong><br/><strong>🟢 Closed in test scope</strong><br/><br/>MAINSTACK-KEEP: log stream ran for 12 seconds after the S11 restart (1,807 timestamped messages) and again in S12. Full log decoding is a separate issue (057).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>072 — Rigid EFI–KC binding</strong><br/><strong>🔴 Open</strong><br/><br/>DYN booted on Core 2 then was withdrawn; MBP awaits a separate mandate and its own qualification.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>073–077 · 5 records · Latest progress</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>073 — Application access to AOT caches</strong><br/><strong>🟢 Access confirmed in S14</strong><br/><br/>All 958 caches for the L10 generation are available on System. S14 recorded zero access denials; this repair does not demonstrate reduced call latency.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/E-S14-AOT/aot/GG-S14-AOT-manifest-791127ab.txt">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>074 — Sandbox compatibility</strong><br/><strong>🔴 Research</strong><br/><br/>The Tahoe compatibility layer differs from Golden's. Effects on services and apps remain under investigation while preserving normal authorization and isolation.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>075 — Apple Watch Unlock</strong><br/><strong>🔴 Open</strong><br/><br/>The feature is not yet verified on this MacBook. A diagnostic probe and an external X299 reference exist; no fix has been validated here.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>076 — Delayed incoming calls</strong><br/><strong>🔴 Top priority</strong><br/><br/>In S14, call display lagged by 15.0 s for FaceTime and 30.2 s for mobile calls. We are investigating app startup and notifications; no call should be missed.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>077 — Swift conformance lookup</strong><br/><strong>🔴 Under study</strong><br/><br/>Static analysis identifies a possible Swift runtime optimization. Conformance correctness must be preserved; performance gain has not been measured.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/G-ISS077/conf_index.py">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### Next items to close

<table>
<tr>
<td width="50%" valign="top"><strong>076 — Delayed incoming calls</strong><br/><strong>🔴 Top priority</strong><br/><br/>In S14, call display lagged by 15.0 s for FaceTime and 30.2 s for mobile calls. We are investigating app startup and notifications; no call should be missed.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>077 — Swift conformance lookup</strong><br/><strong>🔴 Under study</strong><br/><br/>Static analysis identifies a possible Swift runtime optimization. Conformance correctness must be preserved; performance gain has not been measured.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/G-ISS077/conf_index.py">Source / details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>075 — Apple Watch Unlock</strong><br/><strong>🔴 Open</strong><br/><br/>The feature is not yet verified on this MacBook. A diagnostic probe and an external X299 reference exist; no fix has been validated here.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>053 — Find My and HAO memory</strong><br/><strong>🔴 Open</strong><br/><br/>Find My launched on S12; its agent had 13 terminations since boot, one after AOT preparation. Actual allocations remain under investigation without relaxing memory limits.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/ISS-053-DIFFERENTIAL.json">Source / details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>057 — System log decoding</strong><br/><strong>🔴 Partially resolved</strong><br/><br/>At the S11 restart, adapter messages were readable, but the general log had 551 unreadable messages out of 269,970. This is separate from the successful log stream check (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a></sub></td>
<td width="50%" valign="top"><strong>063 — logd_reporter crashes</strong><br/><strong>🟡 Under observation</strong><br/><br/>The S11 receipt recorded one crash since installation and zero after restart. S12 reported no crashes in its test window. Root cause and longer-term behaviour remain to be checked.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>074 — Sandbox compatibility</strong><br/><strong>🔴 Research</strong><br/><br/>The Tahoe compatibility layer differs from Golden's. Effects on services and apps remain under investigation while preserving normal authorization and isolation.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>072 — Dynamic foundation updates</strong><br/><strong>🔴 Open</strong><br/><br/>The update and recovery mechanism needs qualification on this platform, without automatic EFI changes.<br/><br/><a href="#mbp-072">Details</a></td>
</tr>
</table>

Goal: notifications and ringing without unnecessary delay, missed calls or reduced picture quality. The foundation update is a later phase, not a completed result.

New issues receive new IDs; we do not renumber or erase history.


---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**What works now:** the HAO foundation has been updated and adapted to the Penryn CPU. K1v restores Weather launch (10/10 in the ASTC test), and the camera indicator clears normally after FaceTime and Photo Booth. NTFS mounts read/write on the tested Windows volume. Minimal MacPorts and native development tools work; Xcode 27.2 launches.

**Current state:** R348 / R6.28, C2N-B + R2 with UPSTREAM-R1 and applied C2X steps. GeForceAIRPlugin was integrated from PSP 2.0.10, the only Kepler file with a code change among the 134 compared files. The other 133 retain PSP 2.0.9 bytes. HAO Penryn adaptations remain necessary. Full qualification, independent binary reproduction and physical rollback remain open.

**Measured results:** 10/10 ASTC, 7/0 native toolchain, bridge and 23/23 x86_64 unit commands; the AOT suite has 112 PASS and one remaining unqualified failure. Tests requiring a different execution environment are not marked PASS. These results have distinct scopes.

**Next direction:** FAT/exFAT, Safari, Terminal and Login Items, completion of Xcode and xcrun integration, then Kepler Metal libraries for Weather's animated background and thumbnail. We preserve confirmed results without layering preventive repairs.

[Hardware profile](golden-gate/core2/r10-source/R6.28-PROFILE.json) · [R348 status](golden-gate/core2/r10-source/STATUS.md) · [Build and recovery](golden-gate/core2/r10-source/BUILD.md) · [Complete register](golden-gate/core2/r10-source/R348-PUBLIC-STATE.json) · [Runtime qualification](golden-gate/core2/r10-source/RUNTIME-QUALIFICATION.json) · [PSP differential](golden-gate/core2/r10-source/PSP-DIFFERENTIAL.json)

### Development timeline

<table>
<tr>
<td width="50%" valign="top"><sub>08–09.12.2026 · P1–P9</sub><br/><strong>Penryn foundation</strong><br/>CPU profile, JIT, SIMD, AOT and atomicity; 58/58 under Tahoe.<br/><br/><a href="golden-gate/core2/CHRONOLOGY.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>09.12.2026 · E0</sub><br/><strong>First Golden on P5Q</strong><br/>Boot on the dedicated partition, login, desktop, USB 2 and Tahoe retained.<br/><br/><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>09–10.12.2026 · R4–R6</sub><br/><strong>Storage, Safari and JSC</strong><br/>Wi-Fi with SimpleBCM, NTFS read-write, non-AVX JIT and Metal provider.<br/><br/><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>10–11.12.2026 · R6G / R6H-S4</sub><br/><strong>Toolchain and runtime</strong><br/>R6G 14/0; later C2-L6 qualified 29/0/2 INFO in isolated Swift scope.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>11.12.2026 · K1j / AWDL</sub><br/><strong>Kepler MPS and discovery</strong><br/>AIR-I16 and AWDL recovery demonstrated; AirDrop transfers are separate.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>12.12.2026 · R255–R271</sub><br/><strong>Weather thumbnail research</strong><br/>The experimental R6H line was stopped in favour of a new foundation; thumbnail research remains open.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>12–13.12.2026 · C2N-A / B</sub><br/><strong>NVIDIA-focused rebuild</strong><br/>OCLP Kepler selection and Penryn-adapted HAO without Intel GPU branches. Virtual installation qualified; first physical login succeeded.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · R2</sub><br/><strong>Stable desktop and camera</strong><br/>BUFCOH, WindowServer, Control Center, camera and background compatibility show scoped results; full acceptance remains open.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Updated HAO/Penryn foundation</strong><br/>Updated runtime, selected PSP 2.0.10 Kepler component and K1v installed. Camera indicator restored.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Storage and development environment</strong><br/>NTFS read/write, minimal MacPorts, native toolchain 7/0 and Xcode 27.2 launched. Remaining integration is in progress.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.md">Timeline and evidence</a></td>
</tr>
</table>


### Issues, in ascending register order

Cards preserve the chronological issues, mechanisms and results without renumbering. Check the stated stage: an earlier repair is not automatically qualified on the new foundation. Expand the details for source code and evidence.

<details>
<summary><strong>001–023 · 23 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>001 — Runtime rejected Penryn CPUs</strong><br/><strong>🟢 Closed</strong><br/><br/>The Penryn CPU profile accepts actual capabilities without claiming absent AVX, SSE4.2 or POPCNT; P1 passed on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-002"></a><strong>002 — JIT emitted incompatible CRC32C</strong><br/><strong>🟢 Closed</strong><br/><br/>ISA guard and routing to a compatible implementation; P2/P3 hardware qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-003"></a><strong>003 — Incompatible PCMPGTQ comparisons</strong><br/><strong>🟢 Closed</strong><br/><br/>Emitter respects the CPU profile and avoids SSE4.2; optimized lowering is tracked in 019.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-004"></a><strong>004 — Incorrect 16-byte atomicity</strong><br/><strong>🟢 Closed</strong><br/><br/>Register pairs use CMPXCHG16B and atomicity tests; P1/P2 qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-005"></a><strong>005 — AOT cache lacked full CPU identity</strong><br/><strong>🟢 Closed</strong><br/><br/>Incompatible caches are rejected; the CPU-profile-dependent format is documented.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-006"></a><strong>006 — libhao built for x86-64-v2</strong><br/><strong>🟢 Closed</strong><br/><br/>Penryn compilation and ISA validation enabled runtime execution on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-007"></a><strong>007 — Native component compatibility</strong><br/><strong>🟢 Closed</strong><br/><br/>Inventory separated compatible components from libhao requiring adaptation; P9 qualified the runtime.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-008"></a><strong>008 — Modern SDK lacked Intel linking</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>SDK 26.5 laboratory shim; not a universal release SDK.<br/><br/><sub><a href="golden-gate/core2/BUILD.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-009"></a><strong>009 — Probe collector leftovers</strong><br/><strong>🟢 Closed</strong><br/><br/>Controlled cleanup of the probe&#x27;s own reports passed R2; not a system patch.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-010"></a><strong>010 — Full Kepler reuse on GK110B</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>General R4 qualification is incomplete; retain only separately demonstrated functions, including AIR-I16.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-011"></a><strong>011 — Tahoe donor selection</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Assembly decision fixed donor 25G342; the working P5Q Tahoe remains separate.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-012"></a><strong>012 — HaoExec and Darwin 27 kernel</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>MouSSE/telemetrap cases are not fully qualified; no new visible symptom in R265.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-013"></a><strong>013 — Atomic reads on read-only pages</strong><br/><strong>🟢 Closed</strong><br/><br/>Fault recovery handles page reads; P2 checked interpreter and JIT.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-014"></a><strong>014 — Read-only LDP/LDXP regression</strong><br/><strong>🟢 Closed</strong><br/><br/>Latent P1 defect reproduced and fixed in P2, with a Q9300 witness.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-015"></a><strong>015 — Residual 16-byte read risks</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Statistics and remapping cases documented; additional laboratory qualification, not a visible defect.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-016"></a><strong>016 — Slow JIT LDP/STP pairs</strong><br/><strong>🟢 Closed</strong><br/><br/>Optimized compatible emission; fib 90.7 → 23.6 ms and copying 239 → 95 ms in P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-017"></a><strong>017 — Incomplete ISA guard</strong><br/><strong>🟢 Closed</strong><br/><br/>Rule centralized in the emitter; P3 reported zero unguarded emissions in tests.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-018"></a><strong>018 — AOT oracle assumed x86-64-v2</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Penryn witness checks intended CRC32C fallback behavior; P5 accepted.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-019"></a><strong>019 — Slow SIMD lowerings</strong><br/><strong>🟢 Closed</strong><br/><br/>Compatible SSE2 comparisons reduce interpreter routes from 56,824 to 1,028 in P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-020"></a><strong>020 — Crash reports from intentional tests</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Intentional fatal post-fork test handled in collector; P4 requires zero owned leftovers.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-021"></a><strong>021 — Statistics read outside startup snapshot</strong><br/><strong>🟢 Closed</strong><br/><br/>Diagnostic switch is read with startup options; P5 checked the contract.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-022"></a><strong>022 — xbuf ABI with mixed profiles</strong><br/><strong>🟢 Closed</strong><br/><br/>Interface distinguishes the Penryn profile to prevent incompatible linking; P5 qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-023"></a><strong>023 — Noncanonical temporary paths</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Path normalization recovered the P5 AOT policy test.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>024–047 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-024"></a><strong>024 — AOT setgid test</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Laboratory failure also observed on Ivy reference; not automatically attributed to Penryn.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-025"></a><strong>025 — Upstream Objective-C cases</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>blocks2 corrected via varsniff; weak-library test remains.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-026"></a><strong>026 — Different Objective-C oracle on iMac</strong><br/><strong>🟢 Closed</strong><br/><br/>varsniff recognizes the VEX prologue; P6 was reassessed as passed on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-027"></a><strong>027 — Stack atomicity cost</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Optional optimization without weakening atomicity; only if real applications justify investigation.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-028"></a><strong>028 — Golden runtime built for Ivy</strong><br/><strong>🟢 Closed</strong><br/><br/>Penryn profile integrated and P9 reached 58/58 under Tahoe; not full Golden qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-029"></a><strong>029 — Complete Tahoe donor unavailable</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>E0 assembly uses documented donor and KDK; external dependencies are obtained through authorized sources.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-030"></a><strong>030 — Golden and Tahoe coexistence in OpenCore</strong><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Same-disk topology and boot via the same OpenCore are confirmed; EFI remains owner-controlled.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>031 — Zlib compression without AVX</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Loading under the Golden kernel remains to be qualified; no preventive intervention.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>032 — Inconsistent installer EFI fingerprinting</strong><br/><strong>🟢 Closed</strong><br/><br/>Checks use the same readback format; audit mechanism, not an EFI modification.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>033 — USB 2 blocked boot</strong><br/><strong>🟢 Closed</strong><br/><br/>Owner-applied OpenCore DMA allocation correction; USB 2 confirmed on P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-034"></a><strong>034 — Non-root processes could not load HAO</strong><br/><strong>🟢 Closed</strong><br/><br/>Directory permissions corrected; access errors did not recur in the boot test.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-035"></a><strong>035 — WindowServer failed to initialize Metal</strong><br/><strong>🟢 Closed</strong><br/><br/>Metal ingress and carrier reconciled; layouts signature absent in the boot test.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-036"></a><strong>036 — WindowServer watchdog before login</strong><br/><strong>🟢 Closed</strong><br/><br/>Classic Metal scheduler recovered login; graphics qualification is separate.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-037"></a><strong>037 — Wi-Fi unavailable</strong><br/><strong>🟢 Closed</strong><br/><br/>Connection recovered with SimpleBCM (laobamac); restricted implementation is not redistributed.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-038"></a><strong>038 — Mounting NTFS and exFAT</strong><br/><strong>🟡 Partial R10 recovery</strong><br/><br/>Historical storage repairs needed reintegration after C2N-B. NTFS is again mounted read/write on the tested volume; FAT/exFAT awaits hardware testing (089).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>039 — JavaScriptCore JIT emitted AVX</strong><br/><strong>🟡 Scoped R2 confirmation</strong><br/><br/>The Penryn adaptation respects actual CPU capabilities. Reinstalled in R2: zero softwareupdated reports in the observed window; complete JIT-tier qualification remains open (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>040 — Background services and Find My</strong><br/><strong>🔴 Open</strong><br/><br/>CoreWiFi and CoreSpotlight show favourable scoped R2 results. hybridsearchd and searchpartyd still crash; Find My remains under investigation at 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>041 — Safari Settings crash</strong><br/><strong>🔴 Open</strong><br/><br/>The symptom persists after the foundation update. The Metal archive guard is prepared but not installed (080).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>042 — Terminal stalled at launch</strong><br/><strong>🔴 Open</strong><br/><br/>The problem recurred in R2 and remains open in R10. Terminal functionality is tested separately from Metal compiler crashes (085).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>043 — Development tools missing</strong><br/><strong>🟡 Scoped R10 recovery</strong><br/><br/>Minimal MacPorts and native tools are installed again; Xcode 27.2 launches. Full Xcode integration remains in progress (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>044 — ARM64 apps rejected by LaunchServices</strong><br/><strong>🟢 Closed</strong><br/><br/>Launch layer recovered in the accepted scope; unauthorized root cases remain separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>045 — xcrun and clang failed to start</strong><br/><strong>🟡 Native toolchain confirmed</strong><br/><br/>The isolated toolchain passed 7/0, including compiling and running C/C++/Objective-C/Swift. HAO xcrun integration remains pending.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>046 — dyld ENOENT on every process</strong><br/><strong>🟡 Repair reinstalled</strong><br/><br/>PATCH-013 was reinstalled in R2. Post-install readback for this symptom remains open (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>047 — Open Core Configurator stalled</strong><br/><strong>🟢 Closed</strong><br/><br/>Navigation confirmed after JSC correction and shader reuse; initial JIT workaround retired.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>048 — USB camera was not recognized</strong><br/><strong>🟡 Picture confirmed</strong><br/><br/>R2 restored USB and Continuity Camera picture. R10 confirms the green indicator clears in FaceTime and Photo Booth (086). Full build acceptance remains open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>049 — Login Items crashed</strong><br/><strong>🔴 Recurs</strong><br/><br/>The Login Items settings crash recurred in R10. The prepared guard is tracked at 091; hardware validation remains open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>050 — MTLCompilerService crashes</strong><br/><strong>🔴 Open</strong><br/><br/>The PSP serializer update did not resolve the existing crashes. Compatibility work is prepared and root-cause investigation continues (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>051 — Menu-bar click latency</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Attributed to AppleMonitorCenter; owner chose no patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>052 — MacPorts service account missing</strong><br/><strong>🟢 Confirmed in R10</strong><br/><br/>The minimal MacPorts 2.12.7 environment was restored, including its service account and 69 ports in the copied set. Python, pip, git and zstd checks are recorded in the handover.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>053 — Xcode launcher failed</strong><br/><strong>🟢 Launch confirmed in R10</strong><br/><br/>After the R2 launcher correction, Xcode 27.2 launched on P5Q. Full application qualification remains separate (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>054 — Safari could not load pages</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Real precompilation and pipeline reuse recovered navigation; residual GPU and page-title verification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>055 — Duplicate Xcode in Dock</strong><br/><strong>🟡 Pending</strong><br/><br/>Reversible relocation on the previous build is historical. In the new C2X, icon correction and Xcode-Real relocation await execution and visual confirmation.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>056 — sharingd receive crashes</strong><br/><strong>⚪ Merged / superseded</strong><br/><br/>Merged into AirDrop investigation 068; does not claim RX/TX transfers are validated.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>057 — Preview USDZ on Kepler</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Accepted Placement Heap limitation; no Preview-specific emulation.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>058 — Thumbnail and newer Kepler support</strong><br/><strong>⚪ Merged / superseded</strong><br/><br/>Superseded by issue 061; not counted as a separate repair.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>059 — Intermittent Bluetooth firmware</strong><br/><strong>🔴 Open</strong><br/><br/>The pre-R2 readback found AWDL active but limitations in the third-party Bluetooth module. Diagnosis and AirDrop transfers remain separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>060 — Find My exceeds memory budget</strong><br/><strong>🔴 Open</strong><br/><br/>R2: two memory events for findmylocateagent and three searchpartyd crashes. Systemic allocation reduction is under study without relaxing memory limits.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>061 — Weather thumbnail missing precipitation</strong><br/><strong>🔴 Open</strong><br/><br/>K1v enables Weather to launch. The thumbnail and animated background still depend on Kepler Metal library qualification (079, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>062 — GPU resets from mediaanalysisd</strong><br/><strong>🟡 Under observation</strong><br/><br/>Historical cause remains documented. No GPU resets were observed on C2N-B + R2 since installation; longer-term qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>063 — Excessive GeForce compiler resource use</strong><br/><strong>🔴 Open</strong><br/><br/>Crashes and resource consumption are separate issues. Compiler remedies must be qualified before measuring load and compilation time again.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>064 — AWDL failed to return after Wi-Fi cycle</strong><br/><strong>⚪ Historical repair</strong><br/><br/>The AWDL guard worked on the earlier build. On C2N-B, pre-R2 readback found AWDL active and a peer; the guard was not reinstalled. Transfers are not implicitly qualified.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>065 — Bluetooth identity missing from account</strong><br/><strong>🟢 Closed</strong><br/><br/>Identity association reported recovered; duplicate discovery remains in 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>066 — BLE announcements not sent</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Third-party Bluetooth module limitation documented; hardware decision belongs to owner. Do not generalize to all transfers.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>067 — USB 1.1 inactive</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>USB11 intervention did not produce functionality; suspended by decision, no automatic reopening.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>068 — Duplicate AirDrop computer/person</strong><br/><strong>🔴 Open</strong><br/><br/>MBP9,1 resolved duplicate discovery through SWIFT-ACFUNCS in S12. Core2 will compare the cause and requalify source on Penryn; the MacBook binary is not imported (081).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>071 — Rigid EFI–Boot collection binding</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>DYN demonstrated boot but was withdrawn; E0 remains active by owner decision.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>072–086 · 15 records · Latest progress</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-072"></a><strong>072 — NVIDIA-only graphics foundation</strong><br/><strong>🟢 Build installed</strong><br/><br/>The NVIDIA-focused C2N-B foundation is retained. The updated HAO runtime was ported to Penryn and installed; laboratory results do not imply full acceptance.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Sources</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-073"></a><strong>073 — NVIDIA display flicker</strong><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>BUFCOH-N preserves buffer coherence; flicker cleared in the owner's test. PATCH-043 remains an installed candidate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/kit-20261213-181253/surse/BufCoherence.m">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-074"></a><strong>074 — Crash at Sound &gt; Input</strong><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>The ingress display guard restored access to Sound Input settings without a WindowServer crash. PATCH-044 remains a candidate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-075"></a><strong>075 — Menu bar Weather and Control Center</strong><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>Nine HAO interface units were restored. Menu bar Weather and Control Center work in the R2 test; PATCH-045 awaits full acceptance.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-076"></a><strong>076 — dyld lookup error</strong><br/><strong>🟡 Installed · readback pending</strong><br/><br/>The lookup-path repair was reinstalled. Its specific outcome needs post-boot verification; it is separate from the Terminal stall (085).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-077"></a><strong>077 — USB camera and Continuity Camera</strong><br/><strong>🟡 Picture confirmed · candidate</strong><br/><br/>USB and iPhone camera picture was restored in R2. The green-indicator issue was resolved in the R10 test (086); PATCH-046 remains an installed candidate in the earlier register.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>078 — System load</strong><br/><strong>🔴 Open</strong><br/><br/>High load after login declined, but indexing, service crashes and memory use need to be separated through comparable measurements.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>079 — Weather app and VFX effects</strong><br/><strong>🟡 Launch recovered</strong><br/><br/>K1v adds texture-view and ASTC compatibility; the ASTC test passed 10/10. The app launched without the earlier crash, but the animated background and thumbnail remain open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/sources/upstream-r1/surse/kepler-v">Sources</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>080 — Safari Settings</strong><br/><strong>🔴 Open</strong><br/><br/>The new foundation did not eliminate the Metal archive crash. PATCH-049 is prepared in GG-C2U-10, with physical validation pending.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>081 — AirDrop discovery</strong><br/><strong>🔴 Open</strong><br/><br/>AWDL was observed active on C2N-B. Discovery and transfers are qualified separately, informed by the MBP9,1 SWIFT-ACFUNCS result.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>082 — symptomsd crash loops</strong><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreWiFi compatibility was reinstalled. No symptomsd reports during the observed post-R2 window; broader qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>083 — CoreSpotlight crash loops</strong><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreSpotlight compatibility was reinstalled. Zero corespotlightd reports during the observed post-install window.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>084 — JavaScriptCore on Penryn</strong><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>The non-AVX JIT repair was reinstalled. Zero softwareupdated reports in the observed window; this does not certify every JIT tier.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>085 — Terminal and Metal compiler</strong><br/><strong>🔴 Open</strong><br/><br/>Compiler crashes persist after the Kepler update. PATCH-050 remains an uninstalled candidate; isolating a failed request does not automatically resolve its cause or restore Terminal.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>086 — Camera indicator after Photo Booth</strong><br/><strong>🟢 Closed in test scope</strong><br/><br/>Loaded-library lifetime compatibility was corrected. The owner confirmed normal indicator shutdown after FaceTime and Photo Booth, without masking the privacy indicator.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details open>
<summary><strong>087–091 · 5 records · Latest progress</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>087 — Unintended Command Line Tools installation</strong><br/><strong>🟢 Remediated</strong><br/><br/>Development commands inadvertently triggered CLT installation. The folder and receipts were removed in a controlled manner. The subsequently authorized C2X tools are distinct.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>088 — Metal libraries for Weather</strong><br/><strong>🔴 Build and qualification pending</strong><br/><br/>New graphics libraries need adaptation for the Kepler 3802 compiler. Research targets complete visual effects and correct graphics output; Intel HD 4000 caches are not imported.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>089 — FAT, exFAT and NTFS</strong><br/><strong>🟡 NTFS confirmed · remainder pending</strong><br/><br/>NTFS R4, using ntfs-3g and macFUSE 5.5.0, mounted the tested Windows volume read/write. FAT/exFAT has a kit with 21/0 simulated results, not yet installed.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>090 — MacPorts, Xcode and native tools</strong><br/><strong>🟡 Partially functional</strong><br/><br/>MacPorts 2.12.7, Python 3.14, pip, git and zstd show favourable results. The native toolchain passed 7/0 and Xcode 27.2 launches. Icons, application relocation, GUI builds and xcrun remain to be completed.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>091 — Login Items</strong><br/><strong>🔴 Open</strong><br/><br/>The Login Items settings crash is being investigated with the Metal archive path. The guard prepared in GG-C2U-10 has not yet been validated on hardware.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="core-next"></a>

### Next items to close

<table>
<tr>
<td width="50%" valign="top"><strong>089 — FAT, exFAT and NTFS</strong><br/><strong>🟡 NTFS confirmed · remainder pending</strong><br/><br/>NTFS R4, using ntfs-3g and macFUSE 5.5.0, mounted the tested Windows volume read/write. FAT/exFAT has a kit with 21/0 simulated results, not yet installed.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>080 — Safari Settings</strong><br/><strong>🔴 Open</strong><br/><br/>The new foundation did not eliminate the Metal archive crash. PATCH-049 is prepared in GG-C2U-10, with physical validation pending.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>085 — Terminal and Metal compiler</strong><br/><strong>🔴 Open</strong><br/><br/>Compiler crashes persist after the Kepler update. PATCH-050 remains an uninstalled candidate; isolating a failed request does not automatically resolve its cause or restore Terminal.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>091 — Login Items</strong><br/><strong>🔴 Open</strong><br/><br/>The Login Items settings crash is being investigated with the Metal archive path. The guard prepared in GG-C2U-10 has not yet been validated on hardware.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>090 — MacPorts, Xcode and native tools</strong><br/><strong>🟡 Partially functional</strong><br/><br/>MacPorts 2.12.7, Python 3.14, pip, git and zstd show favourable results. The native toolchain passed 7/0 and Xcode 27.2 launches. Icons, application relocation, GUI builds and xcrun remain to be completed.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>045 — xcrun and clang failed to start</strong><br/><strong>🟡 Native toolchain confirmed</strong><br/><br/>The isolated toolchain passed 7/0, including compiling and running C/C++/Objective-C/Swift. HAO xcrun integration remains pending.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>088 — Metal libraries for Weather</strong><br/><strong>🔴 Build and qualification pending</strong><br/><br/>New graphics libraries need adaptation for the Kepler 3802 compiler. Research targets complete visual effects and correct graphics output; Intel HD 4000 caches are not imported.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><strong>079 — Weather app and VFX effects</strong><br/><strong>🟡 Launch recovered</strong><br/><br/>K1v adds texture-view and ASTC compatibility; the ASTC test passed 10/10. The app launched without the earlier crash, but the animated background and thumbnail remain open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/sources/upstream-r1/surse/kepler-v">Sources</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>078 — System load</strong><br/><strong>🔴 Open</strong><br/><br/>Separate post-login load, Metal compilation and service activity; results remain to be measured.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Status and evidence</a> · <a href="#core-078">History</a></sub></td>
<td width="50%" valign="top"><strong>060 — Find My and memory</strong><br/><strong>🔴 Open</strong><br/><br/>Reducing HAO memory use remains shared research with MacBook Pro, without relaxing memory limits.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Status and evidence</a> · <a href="#core-060">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>081 — AirDrop discovery</strong><br/><strong>🔴 Open</strong><br/><br/>Test discovery, transfers and applicability of the MBP9,1 SWIFT-ACFUNCS lesson separately.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Status and evidence</a> · <a href="#core-081">History</a></sub></td>
<td width="50%" valign="top"><strong>061 — Weather thumbnail missing precipitation</strong><br/><strong>🔴 Open</strong><br/><br/>K1v enables Weather to launch. The thumbnail and animated background still depend on Kepler Metal library qualification (079, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>

hybridsearchd diagnostics, Bluetooth, mediaanalysisd and log decoding also remain open. Prepared kits are not confirmed installations. Independent R2 recovery and physical rollback remain unqualified.

New issues receive new IDs; we do not renumber or erase history.


---
<a name="construieste"></a>

## Build, verify and reproduce

Choose your hardware profile and consult its build guide, source code and evidence. We document real hardware results rather than distribute a prebuilt macOS image. Independent binary reproduction, physical rollback and the universal installer still require qualification.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · sources and fixes</strong><br/><a href="golden-gate/build-e/s14-source/BUILD.md">S12–S14 build and recovery</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">Installed manifest</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a></td>
<td width="50%" valign="top"><strong>Core 2 · sources and fixes</strong><br/><a href="golden-gate/core2/r10-source/BUILD.md">R348 build and recovery</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">HAO/Penryn sources</a> · <a href="golden-gate/core2/r10-source/INTAKE.json">Provenance</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Installer, Update, Repair</strong><br/><a href="golden-gate/installer/README.md">Shared engine</a> · <a href="golden-gate/governance/ARCHITECTURE.md">Architecture</a></td>
<td width="50%" valign="top"><strong>Documentation still missing</strong><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">SOURCE-CLOSURE</a> · <a href="golden-gate/source-closure/ACTIVE-BASELINES.md">Functional baselines</a></td>
</tr>
</table>


## Gallery and history

<table>
<tr>
<td width="50%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="MacBook Pro desktop" /></a><br/><strong>MacBookPro9,1</strong><br/><sub>Authentic development capture</sub></td>
<td width="50%" valign="top"><a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Core 2 desktop" /></a><br/><strong>Core 2 Q9300</strong><br/><sub>First authentic capture, 9 December</sub></td>
</tr>
</table>


[Full gallery](golden-gate/GALLERY.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md)


## The people behind Golden Gate

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Original HAO author and foundation | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Golden Gate creator, project owner, strategy and physical hardware validation | [Official site](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | AI project coordination, architecture, technical research, audit and documentation | [Official site](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | AI implementation engineer, diagnostics, code and qualification | [Official site](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Earlier implementation and engineering assistance | [Official site](https://openai.com) |

### Independent researchers and technical contributions

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | X299, Radeon graphics and compatibility research | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Hackintosh, Swift ABI and system integration research | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Intel Iris Xe and Dell Vostro research | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Graphics and Liquid Glass research | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Intel Xcode compatibility research | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Intel Iris Xe and Hackintosh research | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Native Intel Golden Gate and Recovery research | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Broadcom Wi-Fi and native audio research | [SimpleBCM](https://github.com/laobamac/SimpleBCM) · [SimpleHDA](https://github.com/laobamac/SimpleHDA) |

Attribution distinguishes original work, adopted contributions and research references; it does not imply code adoption, endorsement or qualification on our hardware.

### Open-source foundations and dependencies

| Author / project | Material |
|:--|:--|
| [Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher) | OpenCore Legacy Patcher |
| [Acidanthera](https://github.com/acidanthera) | OpenCore / Lilu / MacKernelSDK |
| [macFUSE](https://github.com/macfuse/macfuse) | macFUSE |
| [NTFS-3G](https://github.com/tuxera/ntfs-3g) | NTFS-3G |
| [MacPorts](https://github.com/macports) | MacPorts |
| [Swift Build](https://github.com/swiftlang/swift-build) | Swift Build |

[Detailed research credits](golden-gate/governance/EXTERNAL-RESEARCH.md) · [Licences and notices](golden-gate/LEGAL.md)

## Use, sharing and commercial permissions

Golden Gate encourages personal use, education, independent research and the sharing of technical knowledge. For original Golden Gate materials expressly designated non-commercial, resale, commercial redistribution and incorporation into commercial products require prior written permission from [StefanAlMare](https://github.com/StefanAlMare). Rights already granted under MIT and other applicable licences remain unchanged.

[Use and sharing policy](golden-gate/USE-AND-SHARING.md) · [MIT](LICENSE) · [Notices](NOTICE.md)

AI-assisted development is subject to the applicable service terms: [OpenAI Europe Terms of Use](https://openai.com/policies/eu-terms-of-use/) and [Anthropic Consumer Terms](https://www.anthropic.com/legal/consumer-terms). These terms do not replace software licences.

---
<div align="center">
<strong>Golden Gate — built on HAO, developed to evolve.</strong><br/>
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, macOS images, EFI configurations or SimpleBCM implementation are distributed.</sub>
</div>
