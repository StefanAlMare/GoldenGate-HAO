# Build E / R3 — physical checkpoint, 7 December 2026

[Step-by-step build](r3-source/BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](CHECKPOINT-20261207-R3.ro.md) · [Build E](README.md) · [Issues](../governance/ISSUES.md) · [R3 source availability](r3-source/README.md)

**MacBookPro9,1 (15-inch Mid-2012), i7-3615QM, HD 4000 + GT 650M / GMUX, macOS 27.2.1 (26B131).**

R3 first physical boot at 15:40 EET; reported snapshot **3E52E2F0**. HAO upstream [e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286) with reconciled Golden Gate repairs. OCLP, PSP, EFI and Cryptex unchanged in the reported transaction; protected original inputs preserved. This is not evidence of an original Apple stock seal. R1 90FEAB55 and BE08ECE5 retained as recovery references.

## Acceptance

Claude handover 16:35, test 16:09–16:24: **51 PASS / 2 FAIL / 4 INFO**. FAIL 1: transcribed WSG hash prefix; FAIL 2: WeatherMenu not running on demand. Script corrected, rerun not confirmed. AOT v8: 958 files / 3.6 GB reversibly retired; AOT v10: **958/958 regenerated**. Stabilized performance requires a separate second-boot measurement.

| Function | Status | Accepted scope and limits |
|---|---|---|
| Boot and desktop | PASS | First R3 boot/login; second boot pending. |
| Menu bar and Control Center | PASS / scoped | Icons visible; tested sliders do not crash; orientation and on-demand WeatherMenu recheck remain. |
| Dock / Cmd+Tab | PASS | 16/16 process comparisons; running dots and app switcher owner-confirmed. |
| Weather | PASS / scoped | Animated background, overview mini-map and ordinary large-map return; layer change still crashes. |
| Finder Share | PASS / scoped | Share targets displayed; separate sharingd crash remains. |
| Camera preview | PASS / scoped | Photo Booth and FaceTime preview without WindowServer reset in short tests; CMIO and calls open. |
| Toolchain | PASS / scoped | xcrun, genuine ARM64 LTO (42), C/ObjC and CLT Python; Xcode Cmd+B/SwiftPM retest pending. |
| HAO update | PASS / scoped | e0422273 plus retained repairs; 958 AOT v10 regenerated; full recovery still open. |
| Background downloads | PROVISIONAL | No nsurlsessiond crash in 43 minutes; actual trigger and longer observation pending. |

## Remaining work

- [ ] NVIDIA transparency/flicker and white outlines (17); GMUX/hot-unplug coverage
- [ ] Weather layer-change descriptor (27A) and Safari Settings G5 (44), separate Cryptex approval
- [ ] Slider/icon orientation (24), reassess U (25A)
- [ ] EFI/FAT/exFAT/NTFS (34/34A), Wi-Fi auto-join/wake (31/32)
- [ ] Xcode SwiftPM/X97, Cmd+B, Python diagnostic and optional Preview path
- [ ] CMIO, FaceTime calls and distinct sharingd Swift crash
- [ ] Second boot, measured performance, full rollback, clean APFS-group USB installation and native OTA research

## Inventory and reproducibility

16 local active interventions: 14 System HAO, 1 Data definition, 1 Data toolchain adaptation. Three uninstalled candidates at 16:35: U, X97 and G5. The 18:45 executor export documents two additional uninstalled candidates (RTL and K1f-tg); this does not change the R3 physical result. Upstream base and generated caches are not counted as own patches. Canonical register: 69 entries, 17 scoped physical closures; these counts are not a macOS-completion percentage.

[Patch registry](../patch-registry/PATCHES.md) · [Hardware profile](../hardware-profiles/apple/MacBookPro9,1.json) · [Source availability](r3-source/README.md).

This public record summarizes the executor handover and owner confirmations. The later [reviewed source export](r3-source/README.md) contains the original five-patch series, active module source material, and [sanitized physical acceptance receipt](r3-source/export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt), build reports and [source-to-evidence manifest](r3-source/export/SOURCE-MANIFEST.json). Full raw private logs remain excluded; [exact source and rebuild limitations](r3-source/export/MISSING.md) remain explicit. This is not a ready-to-install R3 release. No macOS image, Apple binaries, personal EFI or credentials are published. Retain the AOT receipt until coherent recovery is demonstrated and cleanup is authorized. GG-ARCH-2.3/E0/§12.

Credit: lythka and HAO; StefanAlMare — adaptation and physical testing; ChatGPT (OpenAI) — coordination; Claude (Anthropic) — implementation. External work is credited in the [research register](../governance/EXTERNAL-RESEARCH.md). [Historical R1 checkpoint](CHECKPOINT-20261207.md).
