# Build E — physical checkpoint and R3 qualification

[Step-by-step build](r3-source/BUILD.md) — sources, requirements, commands, outputs and limits.


**7 December 2026, 00:14 EET · MacBookPro9,1 · 26B131**

[Română](CHECKPOINT-20261207.ro.md) · [Issue register](../governance/ISSUES.md) · [Patch registry](../patch-registry/PATCHES.md)

Source: Claude's 00:14 handover and the owner's observations recorded in it. Reported evidence, not an independent disk audit; raw receipts and complete private R1 registry are not published.

## Physical state

- GG-SNAPSHOT-R1 deployed at 18:08 on 6 December; 90FEAB55 booted. BE08ECE5 retained as recovery reference.
- Runtime dc4bd934 (reconciled f3abab48), identity 0c8c395f, K1c, nine interface/thunk files; protected macOS/OCLP/PSP/EFI originals reported unchanged. This is not proof of complete System/Data/Preboot rollback.
- Control Center: previous control-triggered crash absent in observed test, same PID. WeatherMenu and weather indicator functional, confirmed by owner. Earlier WeatherKit crash absent in observed path; Weather app remains partial due to graphics failures.
- Measurement correction: postboot scripts included historical crashes because boot time was parsed incorrectly. Those totals are invalid. No universal zero-crash or sustained-stability claim.
- R1 policy-equivalence qualification gap confirmed in reported differential test; R2 passed 14/14 privately, not installed. Security qualification and genuine LTO acceptance remain pending. Do not promote as release.

## Candidates and next direction

| Module | Reported evidence | Limit |
|---|---|---|
| A2 | MODA-R2 14/14 | uninstalled, combined and real acceptance pending |
| U | six MenuBarAgent units prepared | actual FN overlay unvalidated |
| K1e | ColorRamps + ASTC; P8/P10/P11 private PASS on both GPUs | real app, mini-map and heaps unvalidated; separate Intel logic from Kepler |
| X97 | R46 private PASS, 88 additional units | real SwiftPM error and boot with foundational libraries unvalidated |
| G4/G5 | Metal guard r4 11/0; common adapter Martor2 PASS | native Safari coverage unvalidated; Cryptex cache requires separate authorized transaction |
| CPS/AGGSPI/WSG | reported ABI/compositor analyses | incomplete tests and implementations; preserve original semantics and security |

Owner decided not to build the next snapshot until tracked repairs are privately demonstrated. R3 not built; R2 uninstalled. One modular HAO package, no competing runtime variants. Avoid duplicate Metal guards when the common provider covers the boundary correctly. Qualify common contracts by capabilities, not a historical UUID or app name alone.

## New issues and cross-reference

Dock/Cmd+Tab — existing GG-ISSUE-11 expanded. Safari Settings — 44; FaceTime/WindowServer — 45; Share — 46. Separate subissues: WeatherMenu 22A, FN overlay 25A, linker acceptance 35A, Xcode SwiftPM 36A, identity 36B, execution policy 43A. Battery/sound orientation 24 remains open. Ethernet/Wi-Fi indicator 23 closed without patch; auto-join 31 and wake 32 remain open.

The canonical register retains the previous 50 entries and adds 9 traceable entries. 59 total, 9 scoped physical closures, 1 closed without patch. The 26 issues and 12 active interventions reported locally have different scope. The public 23-family logical index is not an executable manifest.

## External reference

[KGP, 6 December — Maps/RenderBox](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/DECEMBER-6-MAPS-RENDERBOX.md): broad Radeon VII adapter activation was associated with Maps regression; narrowing restored Maps while preserving widgets. Differential reference, not directly transferable validation or import permission. [Reproducible Intel Recovery](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/INTEL-RECOVERY-VM.md): later GG-I03/I07 direction, not a reason to interrupt current repairs.

GG-ARCH-2.3/E0/§12. MacBookPro9,1 remains a development profile; no universal or OTA certification, no external code imported by this commit.
