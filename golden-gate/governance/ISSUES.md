# Golden Gate — living issue register

**English** · [Română](ISSUES.ro.md) · [Build E](../build-e/README.md) · [Chronology](../build-e/CHRONOLOGY.md) · [Structured register](ISSUES.json)

**Checkpoint: 5 December 2026, 05:25 EET (UTC+02:00).** Physical reference: MacBookPro9,1, Golden 27.2.1 / 26B131, Build E/K1c. The register contains the 43 owner-defined main entries and 7 traceable subissues, not 43 independent defects. 3 main entries and 4 subissues are closed within their explicit evidence scope. Do not compute a percentage of “complete macOS” from these counts.

![Technical issue register status](../images/project/progress-en.svg)

Check and strike through **only** a problem confirmed on the current configuration within the measured scope. A historical PASS remains evidence, not an automatic PASS on E. Reopen the same stable ID on regression; never erase history. The tables share the bilingual data in ISSUES.json. First-documented dates are documentary checkpoints, not necessarily the first occurrence. The g2/K1/K1c physical receipts are reported by executor and owner; primary raw logs and the K1/K1c screenshot are not published in this commit.

**Order:** P0 boot/recovery → P1 desktop → P2A Metal/GPU and P2B Swift/ABI → P3 visible functions → P4 compatibility, installer and updates. A boot regression takes immediate precedence. Dependencies are investigative leads, not guaranteed causes. Now: GG-ISSUE-25, Control Center; individual R4 Boolean attribution remains GG-ISSUE-07A without unnecessarily blocking progress.

**05:25 delta — K1c:** the K1/K1b restart regression reopened 07 and 23A; owner-confirmed restart and cold-boot persistence closes them again within the tested scope. Counts remain 3 main + 4 subissues. [Technical dossier](../build-e/ICON-PERSISTENCE-K1c.md).

- **✅ Physical / scoped** — resolved on the stated target and scope
- **◐ Partial** — progress, not fully closed
- **↺ Historical PASS** — prior-build evidence, targeted recheck
- **○ Open** — unresolved
- **△ Applied, unverified** — applied, individual effect unconfirmed
- **▶ In progress** — active intervention
- **◇ Planned** — objective, not delivered functionality

## P0 — Boot and recovery

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-01 | 2026-12-03 | ~~Black screen before login~~ | ✅ Physical / scoped | E K1c passed normal restart and cold boot; preserve the working boot path. Authentication and wider stability remain separate. (R4R1 → g2 → K1 → K1c) | — |
| GG-ISSUE-02 | 2026-11-18 | Login loop / SecurityAgent / Setup Assistant | ◐ Partial | Desktop login recovered; fresh account creation and SecurityAgent regressions remain separate. (E physical login) | GG-ISSUE-01, GG-ISSUE-02A |
| GG-ISSUE-02A | 2026-12-03 | SecurityAgent failures | ○ Open | K1c handover reports 16 Metal compilation errors in SecurityAgent without HAO admission. Diagnose this separately; preserve authentication semantics. (E diagnostic / K1c handover) | GG-ISSUE-01 |
| GG-ISSUE-03 | 2026-12-03 | WindowServer instability | ◐ Partial | No crash in the reported g2 observation window; sustained dual-GPU regression testing still open. (g2 physical window) | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16 |
| GG-ISSUE-04 | 2026-12-04 | ~~Restored APFS container too small~~ | ✅ Physical / scoped | 51.3 → 255.85 GB, fsck_apfs exit 0, UUIDs preserved; subsequent boots succeeded. Installer automation is issue 39. (GG-INSTALLER-APFS-RESIZE-R1) | — |
| GG-ISSUE-05 | 2026-12-02 | Failed or redundant repair residue | ◐ Partial | Conservation/classification ongoing; retire only demonstrated redundant artifacts with rollback. (TAKEOVER-FINAL / GG-I01) | GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-06 | 2026-12-02 | Runtime, definitions and cache provenance | ◐ Partial | Physical inventory and provider identification reported; full coherent provenance remains open. (TAKEOVER-FINAL / R7) | GG-ISSUE-42 |

## P1 — Desktop and interaction

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-07 | 2026-11-19 | ~~Generic or missing Finder/application icons~~ | ✅ Physical / scoped | After K1/K1b regression, K1c restored Finder, Dock, Applications and Settings icons; owner confirms persistence through restart and cold boot without further cache resets. Fresh-icon and service-relaunch tests were not run; individual R4 causality remains open. (GG-ICON-PERSISTENCE-R1 / K1c; owner acceptance 05:25) | GG-ISSUE-07A, GG-ISSUE-14A, GG-ISSUE-16A |
| GG-ISSUE-07A | 2026-12-04 | IconServices narrow Boolean return | △ Applied, unverified | __ISProcessIsRoot TYPED B applied in definitions v2; isolated validation, live causal A/B still open. (GG-ICON-XPC-R4) | GG-ISSUE-16A |
| GG-ISSUE-08 | 2026-11-19 | Finder responsiveness / busy cursor | ◐ Partial | Responsive Finder reported after intervention; storage expansion and other fixes are confounders. Sustained latency not quantified. (g2/K1 owner report) | GG-ISSUE-07, GG-ISSUE-21 |
| GG-ISSUE-09 | 2026-11-20 | Dock auto-reveal failure | ◐ Partial | Dock is visually working on g2/K1; specific auto-hide/reveal interaction still needs a focused check. (B SkyLight / E K1) | GG-ISSUE-07, GG-ISSUE-10, GG-ISSUE-12 |
| GG-ISSUE-10 | 2026-11-20 | Dock labels and magnification | ↺ Historical PASS | B proved narrow SkyLight button-return correction; E revalidation only if symptom remains. (B repair ledger) | GG-ISSUE-09 |
| GG-ISSUE-11 | 2026-11-20 | Dock running-application indicator | ○ Open | Current-build indicator not independently verified. (B repair ledger) | GG-ISSUE-09, GG-ISSUE-14 |
| GG-ISSUE-12 | 2026-12-04 | Dock and dock.extra crashes | ◐ Partial | Zero Dock crashes in reported g2 boot observation; long-run/rendering coverage remains open. (g2 physical reports) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-16A |
| GG-ISSUE-13 | 2026-11-20 | Window dragging / false Option key state | ↺ Historical PASS | B SkyLight modifier-return fix was physically verified; current E behavior not isolated. (B repair ledger) | GG-ISSUE-20 |

## P2A — Metal and GPU

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-14 | 2026-11-30 | Metal/framebuffer lifecycle and DestinationRead | ◐ Partial | K1c addresses Intel/NVIDIA initialization ordering in the HAO framebuffer path; Intel 4/4 in both orders and NVIDIA 4/4 in the reported oracle. General Metal coverage remains open. (GG-METAL-KEPLER-R1 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-14A, GG-ISSUE-16B |
| GG-ISSUE-14A | 2026-11-30 | ~~Kepler lowering: isolated attachment and glyph oracle~~ | ✅ Physical / scoped | K1 established NVIDIA 4/4 and 341/417 alpha pixels (g2/disabled 0/4); K1c reports Intel 4/4 in both load orders and NVIDIA 4/4, with g2 archive behavior unchanged. This supersedes the earlier Intel 0/4 only for this oracle. (R12 / Dec 4 A/B / Proba-K1c-041640) | GG-ISSUE-16B |
| GG-ISSUE-15 | 2026-11-30 | AIR and shader compilation compatibility | ◐ Partial | Kepler case validated; ControlCenter pipeline/request attribution and remaining compiler failures unresolved. (R12/R13 / activity 74314) | GG-ISSUE-14, GG-ISSUE-25 |
| GG-ISSUE-16 | 2026-12-03 | Metal descriptor ABI and archive compatibility | ◐ Partial | Descriptor path recovered; scoped archive fix g2; preserve native semantics and coverage. (R4R1 / g2) | GG-ISSUE-16A, GG-ISSUE-16B |
| GG-ISSUE-16A | 2026-12-03 | ~~Binary Archive sliceIDForDevice abort~~ | ✅ Physical / scoped | Both legacy GPUs reproduced the nil architecture assertion; g2 84/84 isolated, then stable user agent in the observed boot. K1c leaves g2 unchanged; the reported UNSUPPORTED_LEGACY / RenderBox precondition pair also occurs when icons work. Not full archive support. (GG-METAL-ARCHIVE-R1–R3/g2 / K1c) | — |
| GG-ISSUE-16B | 2026-12-03 | Shared HAO graphics provider activation | ◐ Partial | K1c preserves the Intel lowering hooks and ensures the Intel driver image is present at Metal demand arming, avoiding the K1 order-dependent refusal. Restart/cold boot passed; broader provider admission including SecurityAgent remains open. (R5/R5R1 / R7R7 / g2 / K1c) | GG-ISSUE-14A |
| GG-ISSUE-17 | 2026-11-20 | NVIDIA transparency / visual artifacts | ○ Open | Recheck remaining actual visual artifacts after K1; no blanket claim. (A/B engineering) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-18 | 2026-11-20 | GMUX switching and flicker | ◐ Partial | Direct switching demonstrated historically; K1c returns gpuswitch to automatic (2). Sustained switching, flicker and hot-unplug matrix remain open. (A/B engineering / K1c handover) | GG-ISSUE-03, GG-ISSUE-14 |
| GG-ISSUE-19 | 2026-11-20 | Thunderbolt HDMI hub hot-unplug blackout | ○ Open | Historical failure; validate exact route separately from direct adapter. (A/B engineering) | GG-ISSUE-18 |

## P2B — Swift, ABI and stability

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-20 | 2026-11-20 | Swift ABI: Optional, metadata, witnesses, callbacks | ◐ Partial | Multiple prior corrections and upstream research; remaining exact typed boundary must be demonstrated. (B Foundation / E ABI) | GG-ISSUE-25, GG-ISSUE-29, GG-ISSUE-33 |
| GG-ISSUE-21 | 2026-12-04 | CPU overhead / HAO latency | ○ Open | Measure after stable desktop; separate service crash/retry storms, graphics and Swift hot paths. (Dec 4 diagnostic / Swift hotpath) | GG-ISSUE-07, GG-ISSUE-16A, GG-ISSUE-25 |
| GG-ISSUE-22 | 2026-12-04 | Background service failures | ○ Open | Separate selector, WeatherKit copy, callback and other crash families. K1c handover reports WeatherMenu relaunching 10 times in 7 minutes; no single-cause assumption. (Dec 4 diagnostic / K1c handover) | GG-ISSUE-20 |

## P3 — Visible functions

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-23 | 2026-11-20 | Wi-Fi / Bluetooth menu-bar symbols | ◐ Partial | Glyph visibility persists in the accepted K1c scope; Wi-Fi symbol remains incorrect. Test identity/state separately from rendering and reconnection. (GG-ICON-PERSISTENCE-R1 / K1c) | GG-ISSUE-23A, GG-ISSUE-31, GG-ISSUE-32 |
| GG-ISSUE-23A | 2026-11-20 | ~~Missing Wi-Fi / Bluetooth glyph visibility~~ | ✅ Physical / scoped | Owner confirms recovered Bluetooth/Wi-Fi glyph visibility after restart and cold boot on K1c; Wi-Fi accuracy is still issue 23. (GG-ICON-PERSISTENCE-R1 / K1c owner acceptance) | GG-ISSUE-14A |
| GG-ISSUE-24 | 2026-11-25 | Battery / speaker icon orientation | ↺ Historical PASS | Confirmed on C; do not infer battery accuracy or current E orientation from general bar visibility. (Build C Weather/menubar) | GG-ISSUE-30 |
| GG-ISSUE-25 | 2026-11-20 | Control Center failure | ▶ In progress | Active task after K1c: reported SIGSEGV at swift_setAtWritableKeyPath. Check actual HAO runtime/interface/thunk/ABI/AOT coherence, then the demonstrated Swift boundary; distinguish separate Metal failures. (GG-CONTROLCENTER-R1 / K1c handover; X299 Dec 5 reference) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-20 |
| GG-ISSUE-26 | 2026-11-19 | Weather launch crash | ↺ Historical PASS | C proved stable launch; E requires targeted recheck. (Build C Weather) | GG-ISSUE-20 |
| GG-ISSUE-27 | 2026-11-25 | Weather animation and main map | ↺ Historical PASS | C owner-confirmed; E not yet certified. (Build C Weather) | GG-ISSUE-14, GG-ISSUE-20 |
| GG-ISSUE-28 | 2026-11-25 | Weather overview mini-map | ○ Open | Historically incomplete on both GPUs; test after common graphics fixes. (Build C Weather) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-29 | 2026-11-20 | Battery preferences crash | ↺ Historical PASS | B Calendar/DateComponents bridge fix allowed panel opening; E recurrence must be checked. (B repair ledger) | GG-ISSUE-20 |
| GG-ISSUE-30 | 2026-11-20 | Battery history charts and indicator accuracy | ○ Open | Panel opening does not prove correct PowerLog/Charts rendering or values. (B/C battery evidence) | GG-ISSUE-14, GG-ISSUE-20, GG-ISSUE-29 |
| GG-ISSUE-31 | 2026-12-02 | Wi-Fi auto-join at login | ○ Open | Manual link works; automatic association not validated. (GG-WIFI / E reports) | GG-ISSUE-23 |
| GG-ISSUE-32 | 2026-12-02 | Wi-Fi reconnection after wake | ○ Open | Test natural reconnection, without artificial reconnect service. (GG-WIFI / E reports) | GG-ISSUE-31 |
| GG-ISSUE-33 | 2026-12-04 | Widgets and system-extension crashes | ◐ Partial | Some desktop widget imagery restored historically on K1, but Photos widget is reported missing on K1c; remaining widget callback/crash families are open. (K1 owner report / K1c handover) | GG-ISSUE-33A, GG-ISSUE-20, GG-ISSUE-22 |
| GG-ISSUE-33A | 2026-12-05 | ~~Missing desktop widget images~~ | ✅ Physical / scoped | Scoped owner-confirmed recovery of desktop widget imagery on K1, not every widget; Photos is explicitly outside this closure (issue 33). No new general widget certification from K1c. (K1 owner confirmation / K1c limits) | GG-ISSUE-14A, GG-ISSUE-16A |

## P4 — Compatibility and lifecycle

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-34 | 2026-11-19 | NTFS / exFAT mounting and boot interaction | ○ Open | Reversible automount exclusion historically enabled Setup Assistant; actual filesystem mounting still unvalidated. (A/B engineering) | GG-ISSUE-02 |
| GG-ISSUE-35 | 2026-11-21 | CLT, Clang, linker and LTO | ↺ Historical PASS | C verified x86_64, ARM64/Universal 2 builds and LTO; retain source recipes, recheck E when needed. (C toolchain evidence) | GG-ISSUE-06 |
| GG-ISSUE-36 | 2026-11-22 | Xcode GUI / First Launch | ◐ Partial | CLI project builds on C verified; GUI and current E regressions open. (C Xcode) | GG-ISSUE-35, GG-ISSUE-20 |
| GG-ISSUE-37 | 2026-11-23 | Xcode Simulator / CoreSimulatorService | ○ Open | Actual native service and simulator workflow not validated. (C Xcode / external references) | GG-ISSUE-36 |
| GG-ISSUE-38 | 2026-11-24 | MacPorts compatibility | ↺ Historical PASS | C: 15/15 selected active, 173 distinct active; no claim every port compiled/tested on E. (C MacPorts evidence) | GG-ISSUE-35 |
| GG-ISSUE-39 | 2026-12-04 | Universal installer / post-restore APFS expansion | ◇ Planned | Physical resize proved; dynamic geometry, conditional GPT repair, backup and validation must be integrated; installer not validated. (GG-INSTALLER-APFS-RESIZE-R1 / GG-I03) | GG-ISSUE-04, GG-ISSUE-05, GG-ISSUE-06 |
| GG-ISSUE-40 | 2026-12-01 | Independent HAO update | ◐ Partial | RT2 reconcile prototype 20/20 synthetic; physical transaction/recovery not validated. (GG-I07) | GG-ISSUE-05, GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-41 | 2026-11-30 | Native macOS Software Update / OTA / upgrades | ◇ Planned | Design objective, not delivered compatibility; preserve Data and demonstrate full update/rollback. (GG-I08/I09/I10) | GG-ISSUE-39, GG-ISSUE-40, GG-ISSUE-42 |
| GG-ISSUE-42 | 2026-12-03 | Dynamic reconciliation of cache families | ◇ Planned | K1c required one removal of prior invalid icon/Dock cache artifacts; no repeated reset after boot. General dependency-aware cache reconciliation remains planned; regenerate only affected artifacts. (GG-I01/I07 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-06 |
| GG-ISSUE-43 | 2026-11-30 | Restore highest feasible security posture | ◇ Planned | Permanent goal; no weakening of authorization to obtain a pass; separately validate platform policy. (GG-ARCH-2.3 / security) | GG-ISSUE-02, GG-ISSUE-06, GG-ISSUE-40 |
