<div align="center">


<img src="golden-gate/images/project/hero-en.svg" width="1200" alt="Golden Gate — HAO" />


**An independent, hardware-driven compatibility project built on [lythka’s HAO](https://github.com/lythka/hao-patcher).**


[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [How to build the sources](golden-gate/BUILD-GUIDE.md)

</div>


## Two computers. One architecture.

Golden Gate develops macOS 27.2.1 on real Intel hardware, preserving original macOS, OCLP and PSP as protected inputs. Compatibility work is in HAO and the separate, owner-controlled OpenCore/EFI layer. The goal is reproducible installation, updates and repair.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBookPro9,1 — Genuine Apple</strong><br/>Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX<br/><br/><strong>73 records · 50 closed</strong><br/>4 open, including 1 repair passed after boot; restart confirmation pending<br/><br/><a href="#mbp">Explore MacBook Pro progress</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300 — Hackintosh</strong><br/>ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti<br/><br/><strong>69 records · 42 closed</strong><br/>8 open · 6 awaiting confirmation<br/><br/><a href="#core">Explore Core 2 progress</a></td>
</tr>
</table>


**Documentary checkpoint: 12 December 2026.** Counts are reported register states for each platform; they include merged, historical and no-patch records. They are not compatibility percentages or independent verification of every item. The latest reported results without public original receipts are explicitly marked.

🟢 Closed in reported scope · 🔵 Reported qualified, not installed · 🔴 Open · 🟡 Confirmation/observation · ⚪ Historical, limitation or decision.


---


<a name="mbp"></a>


## MacBookPro9,1 — Genuine Apple

**Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

Accepted S10 reference: 68 PASS / 0 FAIL / 0 NOT_VERIFIED. S11/L9 is installed, not accepted: original post-boot verdict 74 PASS / 5 FAIL / 0 NOT_VERIFIED. A separate correction identifies one transfer-test false negative. L9 isolated qualification 56/0; root 27/27.

[Hardware profile](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [Accepted S10](golden-gate/build-e/s10-source/STATUS.md) · [Installed S11 and evidence](golden-gate/build-e/s11-source/STATUS.md) · [S11 build and recovery](golden-gate/build-e/s11-source/BUILD.md) · [Recovered S9 evidence](golden-gate/build-e/s9-source/STATUS.md)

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
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Consolidation and acceptance</strong><br/>S10 has 68/0/0; Weather and AirDrop transfers tested. S11/L9 installed; first-boot acceptance failed (74/5/0).<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Timeline and evidence</a></td>
</tr>
</table>


### Issues, in ascending register order

Numbers are stable register IDs, not invented dates. Cards retain the reported mechanism and result even if later superseded. Group dossiers are not proof that every patch is reproducible; missing materials remain technical gaps.

<details open>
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
<td width="50%" valign="top"><a name="mbp-034"></a><strong>034 — FaceTime video with iPhone</strong><br/><strong>⚪ Accepted limitation</strong><br/><br/>Audio works in the tested scope; video limitation accepted by decision, not described as fixed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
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
<td width="50%" valign="top"><a name="mbp-045"></a><strong>045 — Very slow first application launch</strong><br/><strong>🟡 Under observation</strong><br/><br/>Long Metal compilation was observed historically; symptom not reproduced on R6E, candidate in reserve.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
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


<details open>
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
<td width="50%" valign="top"><a name="mbp-053"></a><strong>053 — Find My and WallpaperAgent</strong><br/><strong>🔴 Open</strong><br/><br/>S11 recorded 8 Find My agent terminations after AOT and 39 since boot. Systemic HAO memory reduction remains open, without raising jetsam.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>054 — Network missing from Finder</strong><br/><strong>🟢 Closed</strong><br/><br/>Network reappeared and was confirmed on hardware; no dedicated patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>055 — Dynamic USDZ loading</strong><br/><strong>⚪ Deferred</strong><br/><br/>Further investigation deferred; retain HAO L1 repair and hardware boundary.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>056 — sharingd receive crashes</strong><br/><strong>🟢 Closed</strong><br/><br/>Swift and runtime corrections retained; receive and send passed in S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>057 — Cache log decoding</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>The S4 log-string generator and source provenance are recovered. Read-only installed-file and decoding verification remain open.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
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
<td width="50%" valign="top"><a name="mbp-063"></a><strong>063 — logd_reporter crashes</strong><br/><strong>🟡 Under observation</strong><br/><br/>One recurrence was recorded on S11. Under observation; no preventive patch.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>064 — Duplicate Xcode in Dock</strong><br/><strong>🟢 Closed</strong><br/><br/>Reversible relocation of the real app and links removed the duplicate.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>065 — Outstanding sources and documents</strong><br/><strong>⚪ Handled separately</strong><br/><br/>SOURCE-CLOSURE is the single register; recovery belongs to the coordinator and Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>066 — IOHIDFamily panic</strong><br/><strong>🟡 Under observation</strong><br/><br/>No new panic file during the S11 boot observation; the S5–S11 history check remains open. No preventive patch.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>067 — Swift values contaminated by plan words</strong><br/><strong>🟢 Closed</strong><br/><br/>L6 reconciliation and S8 testing closed the symptom in scope; retain useful guards.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>068 — Duplicate AirDrop computer/person</strong><br/><strong>🔴 Open</strong><br/><br/>XPC-USERSESSION r2 is installed in S11 but did not resolve duplicate discovery. Native bluetoothd was outside its scope. Keep Everyone mode.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/evidence/ISS-068-FOLLOWUP.json">Prior investigation</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>069 — MPS on Kepler GT 650M</strong><br/><strong>🟢 Closed</strong><br/><br/>AIR-I16, transferred from Core 2 research, legalized 6 functions with zero refusals in S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">AIR-I16 source</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>070 — Finder menu actions stalled</strong><br/><strong>🟢 Closed</strong><br/><br/>MenuGuard intervened once and no action failures were observed in the S10 test.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/CLAIM-EVIDENCE.json">Evidence matrix</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>071 — log stream crashes on first message</strong><br/><strong>🟡 Restart confirmation pending</strong><br/><br/>MAINSTACK-KEEP r1 in L9 passed after boot: 5,671 real lines in 12 seconds. Restart confirmation remains open; L8 FAIL is historical.<br/><br/><sub><a href="golden-gate/build-e/s11-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>072 — Rigid EFI–KC binding</strong><br/><strong>🔴 Open</strong><br/><br/>DYN booted on Core 2 then was withdrawn; MBP awaits a separate mandate and its own qualification.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
</table>


</details>


### Next items to close

<table>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>068 — Duplicate AirDrop computer/person</strong><br/>XPC-USERSESSION r2 is installed in S11 but did not resolve duplicate discovery. Native bluetoothd was outside its scope. Keep Everyone mode.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🟡 Restart confirmation pending</strong><br/><strong>071 — log stream crashes on first message</strong><br/>MAINSTACK-KEEP r1 in L9 passed after boot: 5,671 real lines in 12 seconds. Restart confirmation remains open; L8 FAIL is historical.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Latest public evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>053 — Find My and WallpaperAgent</strong><br/>S11 recorded 8 Find My agent terminations after AOT and 39 since boot. Systemic HAO memory reduction remains open, without raising jetsam.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>072 — Rigid EFI–KC binding</strong><br/>DYN booted on Core 2 then was withdrawn; MBP awaits a separate mandate and its own qualification.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Latest public evidence</a></td>
</tr>
</table>


New issues receive new IDs; we do not renumber or erase history.


---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

C2-L6/r5h/R6H-S4: 29 PASS / 0 FAIL / 2 INFO in isolated Swift qualification. AIR-I16 and AWDL are publicly documented. R265 and K1k-d6 were reported later; the thumbnail remains open.

[Hardware profile](golden-gate/core2/PROFILE.json) · [R6H status and evidence](golden-gate/core2/r6h-source/STATUS.md) · [Build and recovery](golden-gate/core2/r6h-source/BUILD.md)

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
<td width="50%" valign="top"><sub>12.12.2026 · R255–R265</sub><br/><strong>Weather investigation</strong><br/>DYN demonstrated at boot, withdrawn. K1k-d6 temporary diagnostics, probe 162 in progress per report.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Timeline and evidence</a></td>
</tr>
</table>


### Issues, in ascending register order

Numbers are stable register IDs, not invented dates. Cards retain the reported mechanism and result even if later superseded. Group dossiers are not proof that every patch is reproducible; missing materials remain technical gaps.

<details open>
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
<td width="50%" valign="top"><a name="core-038"></a><strong>038 — NTFS and exFAT mounting</strong><br/><strong>🟢 Closed</strong><br/><br/>Storage recipes and ntfs-3g/macFUSE integration recovered NTFS read-write; closed per R265.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>039 — JavaScriptCore JIT emitted AVX</strong><br/><strong>🟢 Closed</strong><br/><br/>JSC-AVX stage selects real capabilities; JIT re-enabled. Full DFG/FTL qualification is separate.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>040 — Background services and Find My keychain</strong><br/><strong>🔴 Open</strong><br/><br/>CoreWiFi/CoreSpotlight recovered in scope; searchpartyd and findmylocateagent memory remain under investigation with 060.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>041 — Safari Settings crashed</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Cached Metal provider fixed the symptom; residual R265 confirmations remain.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>042 — Terminal stalled on launch</strong><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Not reproduced in the current test; reopen only on demonstrated recurrence.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>043 — Development tools missing</strong><br/><strong>🟢 Closed</strong><br/><br/>Toolchain, launcher and MacPorts brought to target; build qualification documented separately.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>044 — ARM64 apps rejected by LaunchServices</strong><br/><strong>🟢 Closed</strong><br/><br/>Launch layer recovered in the accepted scope; unauthorized root cases remain separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>045 — xcrun and clang failed to start</strong><br/><strong>🟢 Closed</strong><br/><br/>Isolated native Intel toolchain and C/C++/Objective-C/Swift matrix; Xcode GUI tested separately.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>046 — dyld ENOENT on every process</strong><br/><strong>🟢 Closed</strong><br/><br/>Signature absent after the verified restart.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>047 — Open Core Configurator stalled</strong><br/><strong>🟢 Closed</strong><br/><br/>Navigation confirmed after JSC correction and shader reuse; initial JIT workaround retired.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>048–071 · 22 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>048 — USB camera not detected</strong><br/><strong>🔴 Open</strong><br/><br/>IOData also fails on Tahoe; VT-d is a hypothesis. Physical Photo Booth check next, no preventive install.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>049 — Login Items pane crashed</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Zero reported crashes; visual confirmation remains.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>050 — MTLCompilerService crashes</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Structural guard passed scoped observation; verify no new reports during use.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>051 — Menu-bar click latency</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Attributed to AppleMonitorCenter; owner chose no patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>052 — MacPorts service account missing</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Service account recovered; eight ports remained to update in the latest report.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>053 — Xcode launcher failed</strong><br/><strong>🟢 Closed</strong><br/><br/>Xcode launch and Locations confirmed; original launcher source remains under recovery.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>054 — Safari could not load pages</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Real precompilation and pipeline reuse recovered navigation; residual GPU and page-title verification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>055 — Duplicate Xcode in Dock</strong><br/><strong>🟡 Confirmation pending</strong><br/><br/>Reversible relocation passed 11/0; visual confirmation remains.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>056 — sharingd receive crashes</strong><br/><strong>⚪ Merged / superseded</strong><br/><br/>Merged into AirDrop investigation 068; does not claim RX/TX transfers are validated.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>057 — Preview USDZ on Kepler</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Accepted Placement Heap limitation; no Preview-specific emulation.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>058 — Thumbnail and newer Kepler support</strong><br/><strong>⚪ Merged / superseded</strong><br/><br/>Superseded by issue 061; not counted as a separate repair.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>059 — Intermittent Bluetooth firmware</strong><br/><strong>🔴 Open</strong><br/><br/>Updated firmware observed, but sharingd messages and bluetoothd crashes remain; observe in collector.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>060 — Find My exceeds memory budget</strong><br/><strong>🔴 Open</strong><br/><br/>Private HAO memory reduction will be shared with MBP9,1 and separately qualified on Penryn; no jetsam changes.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>061 — Weather thumbnail lacks precipitation</strong><br/><strong>🔴 Open</strong><br/><br/>Probe 160 reports all tiles correct on GPU; K1k-d6 is temporary diagnostics and 162 seeks the first failing pass.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>062 — GPU resets from mediaanalysisd</strong><br/><strong>🔴 Open</strong><br/><br/>Cause documented in monitored reports; verification of the EFI intervention remains with the owner.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>063 — Excessive GeForce compiler consumption</strong><br/><strong>🔴 Open</strong><br/><br/>Memory/time guard planned for next Cryptex rebuild; no false Metal results.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>064 — AWDL failed to recover after Wi-Fi cycling</strong><br/><strong>🟢 Closed</strong><br/><br/>AWDL guard recovers the interface in 82 and 91 seconds in reported tests; transfers remain separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/awdl/gg-awdl-guard.sh">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/awdl/com.goldengate.awdlguard.plist">AWDL integration</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>065 — Bluetooth identity missing from account</strong><br/><strong>🟢 Closed</strong><br/><br/>Identity association reported recovered; duplicate discovery remains in 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>066 — BLE announcements not sent</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>Third-party Bluetooth module limitation documented; hardware decision belongs to owner. Do not generalize to all transfers.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>067 — USB 1.1 inactive</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>USB11 intervention did not produce functionality; suspended by decision, no automatic reopening.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>068 — Duplicate AirDrop computer/person</strong><br/><strong>🔴 Open</strong><br/><br/>Awaits transfer of the identity correction from MBP9,1 after S11 acceptance; Everyone mode retained.<br/><em>The new full receipt is not yet public.</em><br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>071 — Rigid EFI–Boot collection binding</strong><br/><strong>⚪ On hold / decision</strong><br/><br/>DYN demonstrated boot but was withdrawn; E0 remains active by owner decision.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


### Next items to close

<table>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>061 — Weather thumbnail lacks precipitation</strong><br/>Probe 160 reports all tiles correct on GPU; K1k-d6 is temporary diagnostics and 162 seeks the first failing pass.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>060 — Find My exceeds memory budget</strong><br/>Private HAO memory reduction will be shared with MBP9,1 and separately qualified on Penryn; no jetsam changes.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>040 — Background services and Find My keychain</strong><br/>CoreWiFi/CoreSpotlight recovered in scope; searchpartyd and findmylocateagent memory remain under investigation with 060.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>068 — Duplicate AirDrop computer/person</strong><br/>Awaits transfer of the identity correction from MBP9,1 after S11 acceptance; Everyone mode retained.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>063 — Excessive GeForce compiler consumption</strong><br/>Memory/time guard planned for next Cryptex rebuild; no false Metal results.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>048 — USB camera not detected</strong><br/>IOData also fails on Tahoe; VT-d is a hypothesis. Physical Photo Booth check next, no preventive install.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>059 — Intermittent Bluetooth firmware</strong><br/>Updated firmware observed, but sharingd messages and bluetoothd crashes remain; observe in collector.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
<td width="50%" valign="top"><strong>🔴 Open</strong><br/><strong>062 — GPU resets from mediaanalysisd</strong><br/>Cause documented in monitored reports; verification of the EFI intervention remains with the owner.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Latest public evidence</a></td>
</tr>
</table>


New issues receive new IDs; we do not renumber or erase history.


---
## Build, verify and reproduce

Packages and guides are organized by hardware profile and shared modules. Source code, eligible artifacts, instructions, hardware acceptance and rollback remain distinct. Universal installation and OTA are not claimed until fully qualified.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · sources and fixes</strong><br/><a href="golden-gate/build-e/s8-source/RECONSTRUIRE/CONTRACTE.md">Build contracts</a> · <a href="golden-gate/build-e/s10-source/BUILD.md">S10 build</a> · <a href="golden-gate/build-e/s10-source/INSTALLED-MANIFEST.json">Installed manifest</a> · <a href="golden-gate/build-e/s8-source/RECONSTRUIRE/35-rollback/ROLLBACK.md">Rollback</a></td>
<td width="50%" valign="top"><strong>Core 2 · sources and fixes</strong><br/><a href="golden-gate/core2/BUILD.md">Build guide</a> · <a href="golden-gate/core2/r6h-source/BUILD.md">C2-L6 and integration</a> · <a href="golden-gate/core2/r6h-source/R8-COORDINATION.json">Evidence and reproduction</a></td>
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
| **[lythka](https://github.com/lythka)** | Original HAO author and foundation | [HAO Patcher](https://github.com/lythka/hao-patcher) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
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
