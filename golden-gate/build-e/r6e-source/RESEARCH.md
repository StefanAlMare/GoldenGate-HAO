# Remaining engineering work — 9 December 2026

[Română](RESEARCH.ro.md) · [Checkpoint](../CHECKPOINT-20261209-R6E.md) · [Source index](README.md)

## USDZ / Quick Look

The translated CoreUSDEdit path crosses into native OpenUSD C++ types with incompatible libc++ layouts, including `std::string` and RTTI. The seven probes and patches 08–14 are preserved; none are installed. The [r7 receipt](export/reports/usdz/punte-20261209-164603/raport.txt) shows guest `libusd_ms+0x1223ae8`, fault address 0xd8 after 46 s. The guest dyld notification patch 13 had zero observed registrations. The broad USD domain moved 63 Preview frameworks to guest before opening USDZ; 62 native copies were reported subsequently, so reduction of ObjC duplicates alone does not establish a single C++ state. The private probe also lacked the expected Kepler library relative to its identity.

Next: symbolize the existing fault, select exact CoreUSDEdit image, inspect actual Apple 26B131 initializer sections and dyld registrations, then qualify a minimal USD scene. OpenUSD upstream [Darwin constructor implementation](https://github.com/PixarAnimationStudios/OpenUSD/blob/9b0c13b2efa6233c8a4a4af411833628c5435bde/pxr/base/arch/attributes.cpp) provides a relevant reference, not proof of Apple's implementation. Avoid uncontrolled guest closure expansion. Preserve ordinary PDF/image Preview and both GPU paths. [Research patches](export/libhao/ramura-usdz/) · [All seven reports](export/reports/usdz/) · [Instrumentation](export/tools/usdz/).

## Camera and AirDrop

The [S2 qualification](export/reports/etapa2/S2-Calificare-20261209-131845.txt) reports the GL r4 guard and identity passing private tests. S2 Cryptex was not built or installed. Keep the existing runtime unless a dependency is demonstrated; check all cache redirect/fixup paths and recovery before authorization. The current camera detection fix is not a CMIO lifecycle fix.

AirDrop still fails after acceptance; GENRES-BARE is installed but insufficient. The `(any Error)??` representation mismatch motivates [ERRBOX-XI](export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch). Preserve ownership and Optional semantics; the first fixture failed before build. The two patches numbered 08 are separate branches; reconcile before combining.

## Other open issues and qualifications

- Finder Network sidebar: [comparison](export/reports/retea/) confirms Bonjour and Go → Network work. The NetworkBrowser log message was not causal; use the prepared read-only Finder diagnosis.
- Background Swift tasks: WallpaperAgent and findmylocateagent guest crashes; read authorized diagnostics. Metal compiler: investigate the actual Weather request and GeForceAIRPlugin/LLVM path, not another speculative global repair.
- Xcode: tool icons are physically recovered, but current Command+B/xcodebuild/SwiftPM are not all working. Python stub-binder candidate 07 is uninstalled.
- SecurityAgent, native NVIDIA pipelines, USB FAT/EFI and NTFS hot-plug/eject, restart/cold boot and coherent recovery still require scoped acceptance. HEVC FaceTime video and Elgato hub are accepted/deferred limitations. Initial Metal delay was not reproduced on R6E.

No new runtime, cache or candidate has been activated by publication. Installer and native update gates remain open.
