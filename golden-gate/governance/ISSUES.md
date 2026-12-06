# Golden Gate — living issue register

[Română](ISSUES.ro.md) · [JSON](ISSUES.json) · [Patch registry](../patch-registry/PATCHES.md) · [Physical checkpoint](../build-e/CHECKPOINT-20261207.md)

**Checkpoint: 7 December 2026, 00:14 EET · MacBookPro9,1 · 26B131 · 90FEAB55**

Canonical register: 59 entries (46 main + 13 subissues), 9 scoped physical closures (4 + 5), 1 closed without patch, 49 in other states. This is not a macOS-completion percentage.

![Technical register status](../images/project/progress-en.svg)

Claude's handover separately reports 26 local entries (10 repaired, 5 candidate/stand-by, 7 open/study, 3 limitations/workarounds, 1 no patch) and 12 reported active interventions. Local scope and numbering differ; do not add these counts to the canonical register. The full private R1 registry and raw receipts were not available for item-level verification. Retain canonical IDs and known local cross-references.

Close only the observed physical scope. Private candidates remain open; reopen stable IDs on regression. The R1 policy-equivalence gap remains a mandatory security gate. The owner has decided not to build R3 until the tracked repairs are privately qualified.

## P0 — Boot, recovery and critical security

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-01 | 2026-12-03 | ~~Black screen before login~~ | ✅ Physical / scoped | K1c normal restart/cold boot passed historically on E. A+B+C snapshot 90FEAB55 boot and desktop reported on 6 Dec; no complete restart/cold-boot matrix for this new snapshot is claimed. (K1c; GG-SNAPSHOT-R1 boot) | — |
| GG-ISSUE-02 | 2026-11-18 | Login loop / SecurityAgent / Setup Assistant | ◐ Partial | Desktop login recovered; fresh account creation and SecurityAgent regressions remain separate. (E physical login) | GG-ISSUE-01, GG-ISSUE-02A |
| GG-ISSUE-02A | 2026-12-03 | SecurityAgent failures | ○ Open | K1c handover reports 16 Metal compilation errors in SecurityAgent without HAO admission. Diagnose this separately; preserve authentication semantics. (E diagnostic / K1c handover) | GG-ISSUE-01 |
| GG-ISSUE-03 | 2026-12-03 | WindowServer instability | ◐ Partial | Prior g2 stability window retained. FaceTime camera activation now reports a WindowServer reset; separate GG-ISSUE-45. Prior postboot crash totals were invalid due to boot-time parsing. (K1c; FACETIME R1–R8) | GG-ISSUE-01, GG-ISSUE-14, GG-ISSUE-16, GG-ISSUE-45 |
| GG-ISSUE-04 | 2026-12-04 | ~~Restored APFS container too small~~ | ✅ Physical / scoped | 51.3 → 255.85 GB, fsck_apfs exit 0, UUIDs preserved; subsequent boots succeeded. Installer automation is issue 39. (GG-INSTALLER-APFS-RESIZE-R1) | — |
| GG-ISSUE-05 | 2026-12-02 | Failed or redundant repair residue | ◐ Partial | Conservation/classification ongoing; retire only demonstrated redundant artifacts with rollback. (TAKEOVER-FINAL / GG-I01) | GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-06 | 2026-12-02 | Runtime, definitions and cache provenance | ◐ Partial | 90FEAB55 runtime, identity and nine interface/thunk files are reported. Full hashes and lineage of several graphics providers, identity/trust inputs and Data definitions still require reconciliation; no complete package manifest claimed. (R1 handover §C, D.10) | GG-ISSUE-42 |
| GG-ISSUE-43A | 2026-12-07 | Execution-policy equivalence regression | ◉ In progress | R1 policy-equivalence differential failed in reported private tests. A revised candidate passed the reported 14/14 private suite; not deployed or accepted in a combined configuration. Security qualification is mandatory before release; no exploitation claim. (A-SEC; MODA-R2) | GG-ISSUE-06 |
| GG-ISSUE-45 | 2026-12-07 | FaceTime camera triggers WindowServer reset | ◉ In progress | Owner reports repeatable display reset when camera starts. QuartzCore/SkyLight contract mismatch identified by reported crash analysis and disassembly; proposed guard is not tested yet. Preserve compositor semantics; no unsupported critical-process injection. (FACETIME R1–R8; WSG fixture pending) | GG-ISSUE-14, GG-ISSUE-16B |

## P1 — Desktop and interaction

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-07 | 2026-11-19 | ~~Generic or missing Finder/application icons~~ | ✅ Physical / scoped | After K1/K1b regression, K1c restored Finder, Dock, Applications and Settings icons; owner confirms persistence through restart and cold boot without further cache resets. Fresh-icon and service-relaunch tests were not run; individual R4 causality remains open. (GG-ICON-PERSISTENCE-R1 / K1c; owner acceptance 05:25) | GG-ISSUE-07A, GG-ISSUE-14A, GG-ISSUE-16A |
| GG-ISSUE-07A | 2026-12-04 | IconServices narrow Boolean return | △ Applied, unverified | Previous narrow Boolean repair remains recorded. The current Data definition's admission and individual causal proof still need checking; do not assume the previous active recipe is unchanged. (GG-ICON-XPC-R4; R1 inventory) | GG-ISSUE-16A |
| GG-ISSUE-08 | 2026-11-19 | Finder responsiveness / busy cursor | ◐ Partial | Responsive Finder reported after intervention; storage expansion and other fixes are confounders. Sustained latency not quantified. (g2/K1 owner report) | GG-ISSUE-07, GG-ISSUE-21 |
| GG-ISSUE-09 | 2026-11-20 | Dock auto-reveal failure | ◐ Partial | Dock is visually working on g2/K1; specific auto-hide/reveal interaction still needs a focused check. (B SkyLight / E K1) | GG-ISSUE-07, GG-ISSUE-10, GG-ISSUE-12 |
| GG-ISSUE-10 | 2026-11-20 | Dock labels and magnification | ↺ Historical PASS | B proved narrow SkyLight button-return correction; E revalidation only if symptom remains. (B repair ledger) | GG-ISSUE-09 |
| GG-ISSUE-11 | 2026-11-20 | Dock running indicators and Cmd+Tab | ◉ In progress | Dock running indicators and Cmd+Tab omit or misassociate apps despite correct LaunchServices list. Static analysis identifies a candidate narrow Boolean ABI boundary; private runtime reproduction and repair pending. Restart is only a temporary workaround. (Dock R1–R3 / static analysis) | GG-ISSUE-09, GG-ISSUE-14 |
| GG-ISSUE-12 | 2026-12-04 | Dock and dock.extra crashes | ◐ Partial | g2 scoped recovery retained. Dock reported functional without a new crash in the observed R1 session; old crash counts were incorrectly included and cannot establish current crash rate. Running-app model defect is GG-ISSUE-11. (g2; Dupa / Dupa-Reluare correction) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-16A |
| GG-ISSUE-13 | 2026-11-20 | Window dragging / false Option key state | ↺ Historical PASS | B SkyLight modifier-return fix was physically verified; current E behavior not isolated. (B repair ledger) | GG-ISSUE-20 |

## P2A — Metal and GPU

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-14 | 2026-11-30 | Metal/framebuffer lifecycle and DestinationRead | ◐ Partial | K1c addresses Intel/NVIDIA initialization ordering in the HAO framebuffer path; Intel 4/4 in both orders and NVIDIA 4/4 in the reported oracle. General Metal coverage remains open. (GG-METAL-KEPLER-R1 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-14A, GG-ISSUE-16B |
| GG-ISSUE-14A | 2026-11-30 | ~~Kepler lowering: isolated attachment and glyph oracle~~ | ✅ Physical / scoped | K1 established NVIDIA 4/4 and 341/417 alpha pixels (g2/disabled 0/4); K1c reports Intel 4/4 in both load orders and NVIDIA 4/4, with g2 archive behavior unchanged. This supersedes the earlier Intel 0/4 only for this oracle. (R12 / Dec 4 A/B / Proba-K1c-041640) | GG-ISSUE-16B |
| GG-ISSUE-15 | 2026-11-30 | AIR and shader compilation compatibility | ◐ Partial | Kepler case validated; ControlCenter pipeline/request attribution and remaining compiler failures unresolved. (R12/R13 / activity 74314) | GG-ISSUE-14, GG-ISSUE-25 |
| GG-ISSUE-16 | 2026-12-03 | Metal descriptor ABI and archive compatibility | ◐ Partial | Descriptor path recovered; scoped archive fix g2; preserve native semantics and coverage. (R4R1 / g2) | GG-ISSUE-16A, GG-ISSUE-16B |
| GG-ISSUE-16A | 2026-12-03 | ~~Binary Archive sliceIDForDevice abort~~ | ✅ Physical / scoped | Existing archive guard prevents the observed g2/Dock-agent failure in its admitted scope. This is not a universal archive repair: native Safari remains uncovered, tracked separately in GG-ISSUE-44. (g2 84/84; R1 report) | — |
| GG-ISSUE-16B | 2026-12-03 | Shared HAO graphics provider activation | ◉ In progress | Preserve K1c. New Metal guard candidate r4 passes private coverage tests for HAO processes; candidate common adapter covers the intended native route only after separate cache admission and physical validation. No broad activation or Apple framework modification is approved. (Proba-R4 11/0; Martor2) | GG-ISSUE-14A |
| GG-ISSUE-17 | 2026-11-20 | NVIDIA transparency / visual artifacts | ○ Open | Recheck remaining actual visual artifacts after K1; no blanket claim. (A/B engineering) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-18 | 2026-11-20 | GMUX switching and flicker | ◐ Partial | Direct switching demonstrated historically; K1c returns gpuswitch to automatic (2). Sustained switching, flicker and hot-unplug matrix remain open. (A/B engineering / K1c handover) | GG-ISSUE-03, GG-ISSUE-14 |
| GG-ISSUE-19 | 2026-11-20 | Thunderbolt HDMI hub hot-unplug blackout | ○ Open | Historical failure; validate exact route separately from direct adapter. (A/B engineering) | GG-ISSUE-18 |
| GG-ISSUE-44 | 2026-12-07 | Safari Settings crash | ◉ In progress | Browsing works; Settings reproduces native Metal Binary Archive abort outside the existing HAO guard coverage. Private r4 and common-adapter candidates are not a physical Safari fix. Validate native/HAO routes independently and retain correct archive behavior. (Owner report; Safari crash; Proba-R4; Martor2) | GG-ISSUE-16A, GG-ISSUE-16B |

## P2B — Swift and ABI

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-20 | 2026-11-20 | Swift ABI: Optional, metadata, witnesses, callbacks | ◐ Partial | SwiftUI interface/thunk coherence recovered Control Center crash path; WeatherKit stackpack recovered the observed weather-service path. Other signature, ownership and representation cases remain separate; no blanket ABI completion. (GG-SNAPSHOT-R1; module B/C) | GG-ISSUE-25, GG-ISSUE-29, GG-ISSUE-33 |
| GG-ISSUE-21 | 2026-12-04 | CPU overhead / HAO latency | ◐ Partial | Owner reports a substantially faster menu bar after upstream runtime reconciliation; ten menu-bar relaunch rounds returned promptly without a reported crash. Full comparable CPU/AOT-warm performance and remaining orientations are not measured. (R31 owner; MBAR-R1) | GG-ISSUE-07, GG-ISSUE-16A, GG-ISSUE-25 |
| GG-ISSUE-22 | 2026-12-04 | Background service failures | ◐ Partial | WeatherMenu functional in observed R1 session (GG-ISSUE-22A). Other services remain under investigation. Historical crash census including nsurlsessiond is a lead, not proof of a new current defect. (R1 handover; background-service census) | GG-ISSUE-20 |
| GG-ISSUE-46 | 2026-12-07 | Share menu empty / sharingd crash | ◉ In progress | Repeated crash at a typed HAO/native Sharing boundary reported. A generated argument-order contract is under review. Audit only evidence-backed signatures and preserve all authorization semantics; no implementation or physical PASS yet. (Share-R1/R2; ABI table review) | GG-ISSUE-20 |

## P3 — Visible functions

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-22A | 2026-12-07 | ~~WeatherMenu and menu-bar weather indicator~~ | ✅ Physical / scoped | Owner confirms weather indicator and opened menu on 90FEAB55. Earlier script's absent-process result was invalid. Scope is observed function; longer-duration stability and app graphics remain separate. (GG-SNAPSHOT-R1 module C; owner confirmation) | GG-ISSUE-20, GG-ISSUE-26 |
| GG-ISSUE-23 | 2026-11-20 | Wi-Fi/Ethernet indicator behavior | — Closed, no patch | Owner accepted the native macOS 27 primary-network indicator behavior and cancelled the icon personalization. Preserve the visibility result in 23A. Auto-join and wake remain independent functional issues. (Owner decision 2026-12-06 17:25 / R38) | GG-ISSUE-23A |
| GG-ISSUE-23A | 2026-11-20 | ~~Missing Wi-Fi / Bluetooth glyph visibility~~ | ✅ Physical / scoped | K1c recovered visibility through restart/cold boot. Display of Ethernet as the primary route is not a HAO defect; do not alter native presentation. (K1c; owner decision) | GG-ISSUE-14A |
| GG-ISSUE-24 | 2026-11-25 | Battery / speaker icon orientation | ◉ In progress | Battery orientation varies across menu-bar relaunches; sound orientation was wrong after initial boot and normalized after relaunch. Generic LTR tests passed; the actual cause remains unknown. Preserve historical C evidence. (R38; MBAR-R1; VOL-R1) | GG-ISSUE-30 |
| GG-ISSUE-25 | 2026-11-20 | ~~Control Center crash on controls~~ | ✅ Physical / scoped | On 90FEAB55, slider/FN interactions no longer reproduce the reported Control Center crash in Dupa-Reluare (same PID). Scope is the previous crash; orientation and FN overlay behavior are separate open issues, not whole Control Center certification. (GG-SNAPSHOT-R1 module B; Dupa-Reluare 21:41) | GG-ISSUE-14, GG-ISSUE-15, GG-ISSUE-20 |
| GG-ISSUE-25A | 2026-12-07 | FN on-screen control overlay | ◉ In progress | Six-interface MenuBarAgent candidate prepared, not installed. Separate from resolved Control Center crash and unresolved orientation; validate actual FN overlay. (OSD-R1–R3; module U) | GG-ISSUE-20, GG-ISSUE-25 |
| GG-ISSUE-26 | 2026-11-19 | Weather launch crash | ◐ Partial | On 90FEAB55, the earlier WeatherKit stackpack failure was absent in the reported launch path; Weather starts but subsequently fails at graphics boundaries. No full Weather recovery is claimed. (Module C; Weather VFX crash 18:17) | GG-ISSUE-20 |
| GG-ISSUE-27 | 2026-11-25 | Weather animation and main map | ◐ Partial | C animation and large map are historical PASS. K1e contains a scoped ColorRamps candidate with private dual-GPU tests; neither animation nor map navigation has current physical acceptance. (P5–P8, P11; K1e candidate) | GG-ISSUE-14, GG-ISSUE-20 |
| GG-ISSUE-28 | 2026-11-25 | Weather overview mini-map | ◉ In progress | The mini-map path reports unsupported ASTC format; K1e candidate passes isolated decoding/readback on both legacy GPUs. Actual Weather map, heaps and end-to-end rendering remain unvalidated; old AIR shader experiment is historical, not the current repair. (P9–P11; K1e candidate) | GG-ISSUE-14, GG-ISSUE-15 |
| GG-ISSUE-29 | 2026-11-20 | Battery preferences crash | ↺ Historical PASS | B Calendar/DateComponents bridge fix allowed panel opening; E recurrence must be checked. (B repair ledger) | GG-ISSUE-20 |
| GG-ISSUE-30 | 2026-11-20 | Battery history charts and indicator accuracy | ○ Open | Panel opening does not prove correct PowerLog/Charts rendering or values. (B/C battery evidence) | GG-ISSUE-14, GG-ISSUE-20, GG-ISSUE-29 |
| GG-ISSUE-31 | 2026-12-02 | Wi-Fi auto-join at login | ○ Open | Manual Wi-Fi connection is reported; auto-join at login is still open, independently of native menu-bar icon behavior. (R38; owner decision) | — |
| GG-ISSUE-32 | 2026-12-02 | Wi-Fi reconnection after wake | ○ Open | Test natural reconnection, without artificial reconnect service. (GG-WIFI / E reports) | GG-ISSUE-31 |
| GG-ISSUE-33 | 2026-12-04 | Widgets and system-extension crashes | ◐ Partial | Some desktop widget imagery restored historically on K1, but Photos widget is reported missing on K1c; remaining widget callback/crash families are open. (K1 owner report / K1c handover) | GG-ISSUE-33A, GG-ISSUE-20, GG-ISSUE-22 |
| GG-ISSUE-33A | 2026-12-05 | ~~Missing desktop widget images~~ | ✅ Physical / scoped | Scoped owner-confirmed recovery of desktop widget imagery on K1, not every widget; Photos is explicitly outside this closure (issue 33). No new general widget certification from K1c. (K1 owner confirmation / K1c limits) | GG-ISSUE-14A, GG-ISSUE-16A |

## P4 — Compatibility and lifecycle

| ID | First documented | Issue | Status | Evidence and limit | Dependencies |
|---|---|---|---|---|---|
| GG-ISSUE-34 | 2026-11-19 | NTFS / exFAT mounting and boot interaction | ○ Open | Reversible automount exclusion historically enabled Setup Assistant; actual filesystem mounting still unvalidated. (A/B engineering) | GG-ISSUE-02 |
| GG-ISSUE-35 | 2026-11-21 | CLT, Clang, linker and LTO | ◐ Partial | Previous E matrix 15/15, release 3/3 and CLT-assisted SwiftPM retained as scoped evidence. On 90FEAB55 self-exec repair installed, genuine LTO acceptance not yet rerun; policy follow-up in 43A. Do not equate workaround with full native-toolchain closure. (Build matrix / R1; MODA-R2) | GG-ISSUE-06, GG-ISSUE-35A |
| GG-ISSUE-35A | 2026-12-07 | Translated linker self-exec and genuine LTO acceptance | △ Applied, unverified | Module A deployed on R1; genuine translated LTO acceptance on installed system pending. Revised policy candidate passes isolated tests. Preserve compiler semantics and qualification gate. (MODA-R1/R2; postboot acceptance pending) | GG-ISSUE-43A |
| GG-ISSUE-36 | 2026-11-22 | Xcode GUI / First Launch | ◐ Partial | Xcode project builds and Command-B with adapted service/linker environment reported PASS before R1. Normal launcher consolidation and package resolution remain separate; do not close Xcode as a whole. (Build-ProbaC-E-R1, GUI and release receipts) | GG-ISSUE-35, GG-ISSUE-20, GG-ISSUE-36A, GG-ISSUE-36B |
| GG-ISSUE-36A | 2026-12-07 | Xcode SwiftPM package resolution | ◉ In progress | Package-resolution error persists; 88 additional interface units are candidate, private suite passes but actual package resolution and boot not demonstrated. Foundational-library dependency risk requires integrated qualification. (R39–R46 / X97 candidate) | GG-ISSUE-20, GG-ISSUE-36B |
| GG-ISSUE-36B | 2026-12-07 | Routed executable identity limitation | ○ Open | Mixed executable identity is reported in routed programs; its causal role in package lookup is unproven. Keep code identity, trust and authorization intact; no workaround that falsifies identity. (R39b–R43) | GG-ISSUE-06 |
| GG-ISSUE-37 | 2026-11-23 | Xcode Simulator / CoreSimulatorService | ○ Open | Actual native service and simulator workflow not validated. (C Xcode / external references) | GG-ISSUE-36 |
| GG-ISSUE-38 | 2026-11-24 | MacPorts compatibility | ↺ Historical PASS | C: 15/15 selected active, 173 distinct active. E migration and port availability reported, but every port's current compilation and behavior are not individually demonstrated. (C MacPorts; E Toolchain) | GG-ISSUE-35 |
| GG-ISSUE-39 | 2026-12-04 | Universal installer / post-restore APFS expansion | ◇ Planned | Physical resize proved; dynamic geometry, conditional GPT repair, backup and validation must be integrated; installer not validated. (GG-INSTALLER-APFS-RESIZE-R1 / GG-I03) | GG-ISSUE-04, GG-ISSUE-05, GG-ISSUE-06 |
| GG-ISSUE-40 | 2026-12-01 | Independent HAO update | ◐ Partial | Synthetic GG-I07 evidence retained; independent upstream runtime reconciliation and R1 deployment/boot are reported physically. Complete recovery trial and install/update/repair lifecycle remain unvalidated. (GG-I07; R30/R31; GG-SNAPSHOT-R1) | GG-ISSUE-05, GG-ISSUE-06, GG-ISSUE-42 |
| GG-ISSUE-41 | 2026-11-30 | Native macOS Software Update / OTA / upgrades | ◇ Planned | Design objective, not delivered compatibility; preserve Data and demonstrate full update/rollback. (GG-I08/I09/I10) | GG-ISSUE-39, GG-ISSUE-40, GG-ISSUE-42 |
| GG-ISSUE-42 | 2026-12-03 | Dynamic reconciliation of cache families | ◇ Planned | K1c required one removal of prior invalid icon/Dock cache artifacts; no repeated reset after boot. General dependency-aware cache reconciliation remains planned; regenerate only affected artifacts. (GG-I01/I07 / GG-ICON-PERSISTENCE-R1) | GG-ISSUE-06 |
| GG-ISSUE-43 | 2026-11-30 | Restore highest feasible security posture | ◐ Partial | Permanent security objective. R1 execution-policy differential has a known qualification gap; R2 private follow-up passed, not deployed. Maintain separate active security gate GG-ISSUE-43A; no release or promotion of unqualified policy. (A-SEC / MODA-R2) | GG-ISSUE-02, GG-ISSUE-06, GG-ISSUE-40, GG-ISSUE-43A |

Complete preceding register: [2026-12-06](https://github.com/StefanAlMare/GoldenGate-HAO/blob/60c8af2d953deb376858c5b68e74a0baa8e305f4/golden-gate/governance/ISSUES.md).
