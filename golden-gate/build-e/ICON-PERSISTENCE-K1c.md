# GG-ICON-PERSISTENCE-R1 — K1c technical checkpoint

**5 December 2026, 05:25 EET · Owner-accepted, scoped physical result** · [Română](ICON-PERSISTENCE-K1c.ro.md) · [Build E](README.md) · [Chronology](CHRONOLOGY.md) · [Issue register](../governance/ISSUES.md)

Target: MacBookPro9,1, Golden 27.2.1 / 26B131, Ivy Bridge, Intel HD 4000 + NVIDIA GT 650M, automatic GMUX. Contract GG-ARCH-2.3 / E0 / 5 December addendum. Source of this document: executor handover and owner visual confirmation, not an independent rerun or publication of raw primary receipts.

## Failure analysis and intervention ledger

| Revision | Demonstrated observation / reported cause | Disposition |
|---|---|---|
| K1 | Kepler arming returned result=6 when MTLIGAccelDevice was already loaded; reboot changed the load order. Blank icons entered the caches. | Superseded, snapshot retained |
| K1b | Removed the refusal but restored Intel methods altered by the D lowerer. Intel framebuffer-fetch oracle remained 0/4; IconServices caller observed as AppleIntelHD4000GraphicsMTLDriver. | Superseded, snapshot retained |
| K1c | The D lowerer's _install installs its Intel path only if Intel is present when the lowerer is loaded. At demand arming, load the HD 4000 driver image first if absent, retain the Intel hooks, keep NVIDIA Encoder.m unchanged. Modify only KeplerHAO.m in the reported source delta. | Active, owner accepted |
| Prior cache artifacts | Blank icon/Dock entries had been generated under K1b; K1c initially served them without new rendering. One cleanup moved the invalid artifacts out of active paths and preserved evidence. Regeneration then succeeded on Intel. | One-time migration, **not** a recurring reset or a distributed per-user cache |

K1c addresses an initialization-order dependency in shared HAO graphics infrastructure, not an application-specific icon workaround. It does not force the Intel GPU as the rendering device; it loads the Intel driver image when needed at Metal arming. Each Metal process loading that image is a reported limitation; no adverse effect was observed within the reported tests, not a general performance claim.

## Reported installed delta

| Item | Recorded state |
|---|---|
| Active System snapshot | 71BD809E… (K1c) |
| Retained snapshots | C3DFCA4C… (K1b), 89B73D94… (K1), 8020E1F3… (g2), B3A1398D… (R7R7) |
| Changed installed file | `/usr/lib/hao/libGGKeplerFramebuffer.dylib` — SHA-256 prefix 5010f742… |
| Preserved HAO components | K1 identity prefix 2de9bb6b…; D lowerer prefix 50d01dad… |
| Protected inputs | No reported change to OCLP/PSP, original macOS files or Cryptex in K1c; no EFI write by the intervention |
| External EFI observation | EFI identity changed outside these commands; record as a separate owner-controlled event, not an HAO change. Do not infer identity across the entire testing interval. |

Full hashes, original source, exact preimage/receipt and physical rollback trial are not published in this dossier. Retained snapshots are evidence of recovery options, not proof of a complete System/Data/Preboot rollback.

## Evidence and acceptance

| Reported receipt | Result |
|---|---|
| Diagnostic-Repornire-031859 | K1 order-dependent refusal |
| Diagnostic-Icoane-040416 | Intel icon-agent caller, Intel 0/4 under earlier path |
| Proba-K1c-041640 | Intel 4/4 in both orders, NVIDIA 4/4; 341/417 alpha pixels; g2 archive behavior unchanged; kill control reported 0/0 |
| Aplicare-K1c--apply-042226 | One changed HAO library; protected OCLP/PSP/EFI/Cryptex unchanged within the transaction |
| Proba-GPU-nvidia-044628 | No new rendering while stale blank icons served from cache |
| Icoane-Curatare-K1c-045058 | One cleanup; regenerated icons on Intel, zero reported compiler errors and zero transparent icons in the icon-agent scope |
| Persistenta-restart-050449 | PASS; no cache reset; 30 armings, all Intel handled, zero refusals; no “Compiler failed” outside SecurityAgent |
| Persistenta-coldboot-051917 | PASS with the same reported values; no cache reset |
| Owner acceptance, 05:25 | Finder, Dock, Applications, Settings and wireless glyph persistence confirmed; close GG-ICON-PERSISTENCE-R1 in this scope |

The g2 UNSUPPORTED_LEGACY / RenderBox precondition pair also occurs when icons work; it is not shown to be the cause of the icon regression. The g2 guard is unchanged. Individual R4 Boolean causality remains unproven.

**Not run, owner closed the subject:** explicit service relaunch, generation of a new uncached icon independently on Intel/NVIDIA. The prepared Proba-GPU and Icoana-noua commands are retained locally according to the handover. This is not blanket Metal, widget or system certification. Photos widget missing, WeatherMenu relaunch loop, inaccurate Wi-Fi symbol, SecurityAgent compilation failures and Control Center Swift key-path crash remain separate.

## Installer / update implication

Record K1c as the active candidate recipe and K1/K1b as superseded, preserving the original evidence. Resolve actual hardware, driver/provider availability, ABI and source/compiled artifact provenance dynamically; preserve the demand-driven activation boundary. Reuse the GPU order oracle and scoped boot evidence, test any materially changed dependencies, and validate fresh installation and update without copied user cache state. If prior invalid cache artifacts are detected, reconcile only those affected artifacts with backup; never impose a reset on every login or boot. Preserve authentic macOS and OCLP/PSP, owner-controlled EFI and independent recovery. No claim that GG-I01/GG-I03/GG-I07 or native OTA is completed.

Next: GG-CONTROLCENTER-R1. Preserve K1c; inspect runtime/interface/thunk/ABI/AOT coherence and the reported swift_setAtWritableKeyPath failure. The [5 December X299 report](../governance/EXTERNAL-RESEARCH.md) is a distinct research reference for this next task, not the source of K1c.

**Attribution:** StefanAlMare — project owner and physical acceptance; ChatGPT (OpenAI) — AI project coordination; Claude (Anthropic) — AI implementation and reported engineering evidence. Original HAO foundation: lythka and contributors. No third-party code import is claimed for K1c. No proprietary Apple binaries, private logs, or new code payloads are published here.
