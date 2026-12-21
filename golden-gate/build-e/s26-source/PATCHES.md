# MacBookPro9,1 · All 69 interventions and their files

[English / Română](PATCHES.ro.md) · [S26](README.md) · [JSON](REGISTRY.json) · [SHA-256](SOURCES.json) · [L18](REPLAY.json)

Numbers follow the original table. Open a file name for the source and the guide for instructions. A component reference identifies the published implementation or its source lineage. Exact tree reproduction was verified for the L18 source.

Patch 40 extends entry 62 and patch 41 updates entry 42. Diagnostic marker 42 remains in the build chain, outside the 69. G5 and G6 are distinct entries. For entries 20, 44 and 48, the historical registry revision differs from the qualified revision in the [S8 manifest](../s8-source/MBP91/registry-current/GG-MANIFEST-MBP91-R1.json).

<a name="p01"></a>

### 01 · Launching Xcode tools

**HAO · libhao** · `GG-CORE-XCRUN-MAIN` · r1  
Lets xcrun start Xcode tools on Intel.

L18 source reproduced — [01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p02"></a>

### 02 · Library versions

**HAO · libhao** · `GG-CORE-DYLD-IMAGE-VERSIONS` · r2  
Reports the versions of libraries loaded by dyld to apps that request them.

L18 source reproduced — [01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p03"></a>

### 03 · DYLD environment variables

**HAO · libhao** · `GG-CORE-ROUTED-DYLD` · r2  
Applies the native build tools’ DYLD rules to translated processes.

L18 source reproduced — [02-MODA-R1R2-ROUTED-DYLD.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/02-MODA-R1R2-ROUTED-DYLD.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p04"></a>

### 04 · Share menu

**HAO · libhao** · `GG-CORE-AGGSPI-ORDER` · r1  
Corrects the argument order so the shortcut menu can display sharing options.

L18 source reproduced — [03-AGGSPI-ORDER-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/03-AGGSPI-ORDER-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p05"></a>

### 05 · Missing optional classes

**HAO · libhao** · `GG-CORE-UNRESOLVED-DATA` · r1  
Returns a null value for classes missing on Intel so background downloads can continue.

L18 source reproduced — [04-UNRESOLVED-DATA-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/04-UNRESOLVED-DATA-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p06"></a>

### 06 · Starting ARM programs

**HAO · libhao** · `GG-CORE-SPAWN-ARMPREF` · r1  
Routes ARM launch requests through HAO for tools such as Python and system diagnostics.

L18 source reproduced — [05-SPAWN-ARMPREF-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/05-SPAWN-ARMPREF-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p07"></a>

### 07 · Camera in FaceTime and Photo Booth

**HAO · Metal ingress** · `GG-WS-CA-DISPLAY-GUARD` · r2  
Protects WindowServer when the camera starts so the display stays active.

Component reference — [ws_display_guard.c](../../../golden-gate/build-e/r3-source/export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/source/ws_display_guard.c) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p08"></a>

### 08 · Metal archives for other GPUs

**Cryptex · Metal adapter in the dyld cache** · `GG-LEGACY-METAL-ARCHIVE-GUARD` · G5-adapter-r1  
Lets Dock and Safari reject an archive built for another GPU without quitting.

Component reference — [archive_guard.h](../../../golden-gate/build-e/r6e-source/export/adapter/S2-calificat/archive_guard.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p09"></a>

### 09 · Control Center

**HAO · definitions on the Data volume** · `GG-CORE-IF-SWIFTUI-CC` · r1  
Provides the interface descriptions for sliders and function keys.

Component reference — [0ce597f8a4db3f90a7248147a168bd48](../../../golden-gate/build-e/r3-source/export/R3-active/02-swift-if/units/0ce597f8a4db3f90a7248147a168bd48) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p10"></a>

### 10 · Opening Weather

**HAO · definitions on the Data volume** · `GG-CORE-IF-WEATHERKIT-STACKPACK` · r1  
Describes the WeatherKit data layout the app needs at launch.

Component reference — [GoldenGate-D-WeatherKit.py](../../../golden-gate/build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p11"></a>

### 11 · Interface direction

**HAO · definitions on the Data volume** · `GG-UI-RTL-NARROWRET` · r1  
Corrects reversed sliders and misplaced menu bar icons.

Component reference — [mkunit.py](../../../golden-gate/build-e/s3-k1g-source/sources/orient-r2/sursa/mkunit.py) · [Guide](../s3-k1g-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p12"></a>

### 12 · Swift asynchronous results

**HAO · libhao** · `GG-CORE-GENRES-BARE` · r1  
Converts generic results used by AirDrop and the sharing service.

L18 source reproduced — [06-GENRES-BARE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/instalat/06-GENRES-BARE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p13"></a>

### 13 · Empty Swift errors

**HAO · libhao** · `GG-CORE-ERRBOX-XI` · r1  
Preserves a null error value across ARM and Intel calls made by AirDrop.

L18 source reproduced — [08-ERRBOX-XI-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p14"></a>

### 14 · Dock interface definitions

**HAO · definitions on the Data volume** · `GG-I01-HAO-DEFINITIONS` · r4  
Connects Dock and SkyLight to the interface definitions prepared for this macOS build.

Component reference — [replay_orient.py](../../../golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py) · [Guide](../r4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p15"></a>

### 15 · Metal calls from translated apps

**HAO · Metal ingress** · `GG-METAL-ABI-INGRESS` · Scheduler-HAO  
Adapts graphics requests for the Intel HD 4000 and NVIDIA GT 650M drivers.

Component reference — [gate4.c](../../../golden-gate/build-e/r3-source/export/R3-active/06-gfx-metal-abi-ingress/Scheduler-HAO-src/source/gate4.c) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p16"></a>

### 16 · Weather animations

**HAO · K1 graphics module** · `GG-LEGACY-METAL-WEATHER` · r2  
Prepares textures and weather effects for the MacBook’s two GPUs.

Component reference — [WeatherRamp.m](../../../golden-gate/build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/WeatherRamp.m) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p17"></a>

### 17 · Texture creation

**HAO · K1 graphics module** · `GG-LEGACY-METAL-TEXGUARD` · r1  
Converts unsupported texture requests into a form the older drivers can create.

Component reference — [TexGuard.m](../../../golden-gate/build-e/r4-source/source/graphics/K1f-tg/TexGuard.m) · [Guide](../r4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p18"></a>

### 18 · OpenGL and OpenCL drivers

**Cryptex · Metal adapter in the dyld cache** · `GG-LEGACY-GL-TSD-PIN` · r5  
Prevents calls to the graphics driver’s cleanup routines after the driver has been unloaded.

The identifier is historical. In r5, [libSystem.B](../s3-k1g-source/generators/etapa2/tools/gg_s3_exports.py) routes `pthread_key_create` and `pthread_key_delete` to the adapter so it can track thread-specific keys and remove them when the driver unloads.

Component reference — [gl_tsd_pin.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/gl_tsd_pin.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p19"></a>

### 19 · Depth and stencil buffers

**HAO · K1 graphics module** · `GG-LEGACY-METAL-DSGUARD` · r3  
Combines two rendering formats so the GPU can draw the Weather map.

Component reference — [DSGuard.m](../../../golden-gate/build-e/s3-k1g-source/sources/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/DSGuard.m) · [Guide](../s3-k1g-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p20"></a>

### 20 · CPU access to textures

**HAO · K1 graphics module** · `GG-LEGACY-METAL-CPUGUARD` · historical registry r1 · qualified revision r2<br/>
Uses the GPU for transfers when the CPU cannot read or write a texture directly.

Component reference — [CpuGuard.m](../../../golden-gate/build-e/s8-source/RECONSTRUIRE/golden/GG-VREME-R5/K1h/CpuGuard.m) · [K1h build](../s8-source/RECONSTRUIRE/10-construire/kepler-K1h/GG-VREME-R5-K1h.command) · [K1q guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p21"></a>

### 21 · Spotlight search

**Cryptex S5 · dyld cache** · `GG-HAO-X86-OBJC-GAP` · r0  
Handles a missing Objective-C value on Intel so the search service can keep running.

S5 source and receipt — [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [Guide](BUILD.md) · [Evidence](evidence/S5.json)

<a name="p22"></a>

### 22 · Graphics memory synchronization

**HAO · K1 and Metal ingress** · `GG-LEGACY-METAL-BUFCOH` · r1  
Keeps the CPU and discrete GPU copies of graphics data in sync.

Component reference — [BufCoherence.m](../../../golden-gate/build-e/r4-source/source/graphics/K1f-bc/BufCoherence.m) · [Guide](../r4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p23"></a>

### 23 · NVIDIA acceleration in translated apps

**HAO · identity and K1** · `GG-KEPLER-ACTIVATION` · r1  
Lets processes running through HAO use Metal on the GT 650M.

Component reference — [gg_kepler_activation.h](../../../golden-gate/build-e/r3-source/export/R3-active/01-libhao_identity/kepler-activation-K1/source/gg_kepler_activation.h) · [Guide](../r3-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p24"></a>

### 24 · Metal feature translation

**HAO · Metal lowerer** · `GG-GFX-FB-LOWERER` · r1  
Converts newer Metal operations into instructions the older drivers understand.

Component reference — [rebuild_lowerer.py](../../../golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/lowerer/rebuild_lowerer.py) · [Guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p25"></a>

### 25 · ARM-only Xcode apps

**Data · Xcode apps** · `GG-HAO-ARM64-LS-SLICE` · r2  
Adds an Intel launch component so Finder can open the affected apps.

Component reference — [GG-HAO-ARM64-LS-SLICE-R2.command](../../../golden-gate/build-e/r6e-source/export/scripts/xcode/GG-HAO-ARM64-LS-SLICE-R2.command) · [Guide](../r6e-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p26"></a>

### 26 · FAT32 and exFAT mounting

**Data · mount settings** · `GG-DATA-FAT-KEXT-MOUNT` · r1  
Selects the compatible system driver for FAT and exFAT drives and partitions.

Component reference — [GG-FSKIT-F-R1.command.txt](../../../golden-gate/build-e/r4-source/historical/scripts/GG-FSKIT-F-R1.command.txt) · [Guide](../r4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p27"></a>

### 27 · NTFS and BOOTCAMP volumes

**Data · NTFS service and ntfs-3g** · `GG-DATA-NTFS-DA-GUARD` · r1  
Uses ntfs-3g and keeps a volume read-only when Windows has cached pending changes.

Component reference — [ggntfs_util.c](../../../golden-gate/build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_util.c) · [Guide](../r6e-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p28"></a>

### 28 · Metal in native Intel apps

**Cryptex · Metal adapter in the dyld cache** · `GG-METAL-ABI-NATIVE-EXPORTS` · r1  
Exposes the functions Safari and other Intel apps use to find the GPUs.

Component reference — [gg_iss042_exports.py](../../../golden-gate/build-e/r6e-source/export/tools/iss042/gg_iss042_exports.py) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p29"></a>

### 29 · NVIDIA in native processes

**Cryptex · Metal adapter in the dyld cache** · `GG-KEPLER-NATIVE-ADMIT` · r1  
Lets Safari and login services use the GT 650M directly.

Component reference — [kepler_native_admit.h](../../../golden-gate/build-e/r6e-source/export/adapter/R6C-instalat/kepler_native_admit.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p30"></a>

### 30 · Optional import logging

**HAO · libhao** · `GG-CORE-STUB-BINDER-QUIET` · r1  
Suppresses repetitive messages for symbols that are optional by design.

L18 source reproduced — [07-STUB-BINDER-QUIET-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/candidati/07-STUB-BINDER-QUIET-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p31"></a>

### 31 · C++ strings and vectors

**HAO · libhao** · `GG-CORE-CXXSTR-VEC` · r1  
Converts strings and vectors when ARM apps call Intel libraries.

L18 source reproduced — [08-CXXSTR-VEC-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/08-CXXSTR-VEC-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p32"></a>

### 32 · C++ type identity

**HAO · libhao** · `GG-CORE-CXX-TYPEINFO` · r1  
Lets exceptions and dynamic casts recognize a shared type across libraries.

L18 source reproduced — [09-CXX-TYPEINFO-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/09-CXX-TYPEINFO-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p33"></a>

### 33 · Swift data layouts

**HAO · libhao** · `GG-CORE-SWIFT-LAYOUT-STATE` · r1  
Corrects how Swift types are initialized to prevent startup hangs.

L18 source reproduced — [11-SWIFT-LAYOUT-STATE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/11-SWIFT-LAYOUT-STATE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p34"></a>

### 34 · 3D model previews

**HAO · libhao** · `GG-CORE-USD-GUEST` · r4  
Keeps OpenUSD components together under HAO. Some USDZ files remain unsupported.

L18 source reproduced — [10-USD-GUEST-r4.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/10-USD-GUEST-r4.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p35"></a>

### 35 · Reading Objective-C classes

**HAO · libhao** · `GG-CORE-OBJC-DATA-MASK` · r1  
Uses the runtime’s address mask to locate class data correctly.

L18 source reproduced — [12-OBJC-DATA-MASK-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/12-OBJC-DATA-MASK-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p36"></a>

### 36 · Library load notifications

**HAO · libhao** · `GG-CORE-DYLD-IMAGE-NOTIFY` · r1  
Sends one notification for each ARM library tracked through dyld.

L18 source reproduced — [13-DYLD-IMAGE-NOTIFY-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/13-DYLD-IMAGE-NOTIFY-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p37"></a>

### 37 · Objective-C class order

**HAO · libhao** · `GG-CORE-OBJC-BATCH-PREPARE` · r1  
Prepares classes in each group of libraries in the order macOS expects.

L18 source reproduced — [14-OBJC-BATCH-PREPARE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/14-OBJC-BATCH-PREPARE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p38"></a>

### 38 · Thread-local variables

**HAO · libhao** · `GG-CORE-DSC-TLV-TEMPLATE` · r2  
Initializes each thread’s local data for ARM system libraries.

L18 source reproduced — [15-DSC-TLV-TEMPLATE-r2.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/15-DSC-TLV-TEMPLATE-r2.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p39"></a>

### 39 · Dynamic library placement

**HAO · libhao** · `GG-CORE-GUEST-DLOPEN-PLACEMENT` · r2  
Places libraries requested by ARM code where dyld expects them.

L18 source reproduced — [16-GUEST-DLOPEN-PLACEMENT-r2.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p40"></a>

### 40 · Symbol lookup

**HAO · libhao** · `GG-CORE-GUEST-DLSYM-DEPENDENTS` · r1  
Searches dependent libraries in the order used by dyld.

L18 source reproduced — [18-GUEST-DLSYM-DEPENDENTS-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/18-GUEST-DLSYM-DEPENDENTS-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p41"></a>

### 41 · Reading ARM instructions

**HAO · libhao** · `GG-CORE-DSC-A64-PAC-DECODE` · r1  
Recognizes pointer authentication instructions while processing cached selectors.

L18 source reproduced — [19-DSC-A64-PAC-DECODE-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/19-DSC-A64-PAC-DECODE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p42"></a>

### 42 · Objective-C selectors across ARM and Intel

**HAO · libhao** · `GG-CORE-OBJC-SEL-BOUNDARY` · r2  
Translates only selector arguments, preserving the numeric values used by logd_reporter.

L18 source reproduced — [41-GG-HAO-SEL-BOUNDARY-TYPED-r1.patch](runtime/41-GG-HAO-SEL-BOUNDARY-TYPED-r1.patch) · [20-OBJC-SEL-BOUNDARY-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/20-OBJC-SEL-BOUNDARY-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p43"></a>

### 43 · Objective-C methods without type information

**HAO · libhao** · `GG-CORE-OBJC-IMP-EMPTY-TYPES` · r1  
Inherits the existing method’s types when an app omits a type description.

L18 source reproduced — [21-OBJC-IMP-EMPTY-TYPES-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/21-OBJC-IMP-EMPTY-TYPES-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p44"></a>

### 44 · Metal compiler errors

**Cryptex · Metal adapter in the dyld cache** · `GG-METAL-COMPILER-GUARD` · historical registry r1 · qualified revision r1c<br/>
Returns a compilation error so the calling app can keep running.

Component reference — [compiler_guard.h](../../../golden-gate/build-e/s4-source/sources/etapa2/adapter-s4/compiler_guard.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p45"></a>

### 45 · System services for the graphics adapter

**Cryptex · Metal adapter in the dyld cache** · `GG-LIVE-LIBSYSTEM` · r2  
Uses the threads and data initialized by the process that loaded the graphics adapter.

Component reference — [live_libsystem.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p46"></a>

### 46 · Metal adapter messages

**Cryptex · Metal adapter in the dyld cache** · `GG-METAL-ABI-DIAG-QUIET` · r1  
Sends diagnostics to the log and keeps Terminal output clear.

Component reference — [diag.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/diag.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p47"></a>

### 47 · Texture views

**HAO · K1 graphics module** · `GG-LEGACY-METAL-TEXVIEW` · r1  
Adapts the five-argument texture view operation for older GPUs.

Component reference — [WeatherRamp.m](../../../golden-gate/build-e/s3-k1g-source/sources/vreme-r4-k1g/K1g/WeatherRamp.m) · [Guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p48"></a>

### 48 · ASTC textures

**HAO · K1 graphics module** · `GG-LEGACY-METAL-ASTC` · historical registry r2 · qualified revision r3<br/>
Decodes ASTC textures for GPUs that lack native support.

Component reference — [WeatherASTC.m](../../../golden-gate/build-e/s8-source/RECONSTRUIRE/golden/GG-VREME-R5/K1h/WeatherASTC.m) · [Guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p49"></a>

### 49 · Finder menus

**HAO · K1 graphics module** · `GG-HAO-MENUGUARD` · r3  
Closes an orphaned menu so Finder can accept input again.

Component reference — [MenuGuard.m](../../../golden-gate/build-e/s19-source/sources/03-K1q-garda-meniuri-r3/src/MenuGuard.m) · [Guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p50"></a>

### 50 · NVIDIA texture coordinates

**HAO · K1 graphics module** · `GG-KEPLER-AIR-I16` · r1  
Adapts shaders that use 16-bit coordinates for the GT 650M.

Component reference — [AirI16.mm](../../../golden-gate/build-e/s10-source/src/AirI16.mm) · [Guide](../s10-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p51"></a>

### 51 · Stack arguments

**HAO · libhao** · `GG-HAO-STACKWORDS-L1` · r1  
Transfers arguments that do not fit in CPU registers between ARM and Intel.

L18 source reproduced — [26-HAO-STACKWORDS-L1-r1.patch](../../../golden-gate/build-e/s8-source/MBP91/patches/libhao/26-HAO-STACKWORDS-L1-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p52"></a>

### 52 · Main thread stack

**HAO · libhao** · `GG-HAO-MAINSTACK-KEEP` · r1  
Preserves the stack for tools such as log stream that keep running after the main function returns.

L18 source reproduced — [27-HAO-MAINSTACK-KEEP-r1.patch](../../../golden-gate/build-e/s10-source/candidate-s11/27-HAO-MAINSTACK-KEEP-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p53"></a>

### 53 · User session services

**HAO · libhao** · `GG-HAO-XPC-USERSESSION` · r2  
Lets system processes locate the signed-in user’s AirDrop and Rapport services.

L18 source reproduced — [28-HAO-XPC-USERSESSION-r2.patch](../../../golden-gate/build-e/s11-source/src/28-HAO-XPC-USERSESSION-r2.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p54"></a>

### 54 · Swift distributed actors

**HAO · libhao** · `GG-HAO-SWIFT-ACFUNCS` · r1  
Makes Swift functions available for device pairing and AirDrop transfers.

L18 source reproduced — [29-HAO-SWIFT-ACFUNCS-r1.patch](../../../golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p55"></a>

### 55 · FaceTime video negotiation

**Cryptex S5 · AVConference in the dyld cache** · `GG-HAO-AVC-GROUPGUARD` · r4  
Lets a call proceed when the Mac cannot decode one of the proposed video streams.

S5 source and receipt — [gg_avc_groupguard_cache.c](cryptex/src/gg_avc_groupguard_cache.c) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_test.c](cryptex/src/gg_s5_test.c) · [live_libsystem.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h) · [Guide](BUILD.md) · [Evidence](evidence/S5.json)

<a name="p56"></a>

### 56 · Weather visual effects

**Cryptex · Metal adapter in the dyld cache** · `GG-LEGACY-METAL-AIR-AMPLIFICATION` · r1  
Adapts effects that use shader amplification for the Intel HD 4000 and GT 650M.

Component reference — [air_amplification.h](../../../golden-gate/build-e/s4-source/sources/etapa2/adapter-s4/air_amplification.h) · [Guide](../s4-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p57"></a>

### 57 · Precompiled code checks

**HAO · libhao** · `GG-HAO-WX-VERIFY-ON-ENTRY` · r1  
Checks an AOT code block on first execution, avoiding repeated checks when copying it.

L18 source reproduced — [33-HAO-WX-VERIFY-ON-ENTRY-r1.patch](../../../golden-gate/build-e/s19-source/sources/01-libhao-L12-patch33/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p58"></a>

### 58 · Memory for translated code

**HAO · libhao** · `GG-HAO-CODE-BUDGET` · r1  
Limits memory reserved for translated code in processes with tight memory budgets.

L18 source reproduced — [34-GG-HAO-CODE-BUDGET-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/34-GG-HAO-CODE-BUDGET-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p59"></a>

### 59 · Protected exception handling

**HAO · libhao** · `GG-HAO-EXCPORT-NATIVE` · r5  
Routes exceptions to the native handlers expected by protected processes.

L18 source reproduced — [38-GG-HAO-EXCPORT-NATIVE-r5.patch](../../../golden-gate/build-e/s23-source/sources/runtime/38-GG-HAO-EXCPORT-NATIVE-r5.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p60"></a>

### 60 · Precompiled code index

**HAO · libhao** · `GG-HAO-AOT-GUEST-INDEX` · r2  
Stores the index in the AOT file so startup can reuse it.

L18 source reproduced — [35-GG-HAO-AOT-GUEST-INDEX-r2.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/35-GG-HAO-AOT-GUEST-INDEX-r2.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p61"></a>

### 61 · OpenUSD memory use

**HAO · libhao** · `GG-HAO-USD-TABLES-RELEASE` · r1  
Releases temporary tables when the 3D library finishes using them.

L18 source reproduced — [36-GG-HAO-USD-TABLES-RELEASE-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/36-GG-HAO-USD-TABLES-RELEASE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p62"></a>

### 62 · Separate caches for each app

**HAO · libhao** · `GG-HAO-AOT-NAME-GUESTID` · r1  
Gives each copy of VoiceOver Utility its own AOT files even when their identifiers match.

L18 source reproduced — [40-GG-HAO-AOT9-NAME-GUESTID-r1.patch](runtime/40-GG-HAO-AOT9-NAME-GUESTID-r1.patch) · [37-GG-HAO-AOT-NAME-GUESTID-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/37-GG-HAO-AOT-NAME-GUESTID-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p63"></a>

### 63 · Loading an AOT cache

**HAO · libhao** · `GG-HAO-MAPPED-ADMIT` · r1  
Uses the actual memory cost to decide whether a cache can be loaded.

L18 source reproduced — [30-HAO-MAPPED-ADMIT-r1.patch](../../../golden-gate/build-e/s23-source/sources/runtime/30-HAO-MAPPED-ADMIT-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p64"></a>

### 64 · Unlocking with Apple Watch

**HAO · libhao_identity** · `GG-HAO-IDENTITY-AKS57` · r2  
Adapts AppleKeyStore calls used to unlock the Mac from the watch.

Component reference — [gg_aks57.h](../../../golden-gate/build-e/s23-source/sources/identity/src/gg_aks57.h) · [Guide](../s23-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p65"></a>

### 65 · App name and location

**HAO · libhao_identity** · `GG-HAO-CF-IDENTITY` · r3  
Lets apps launched through HAO find their own name and location in CoreFoundation.

Component reference — [a2-GG-HAO-CF-IDENTITY-r3.patch](../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/a2-GG-HAO-CF-IDENTITY-r3.patch) · [Guide](../s23-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p66"></a>

### 66 · Writing code pages

**HAO · libhao** · `GG-HAO-WX-PAGEONCE` · r1  
Completes and checks each page before execution to prevent crashes in the Find My service.

L18 source reproduced — [31-HAO-WX-PAGEONCE-r1.patch](../../../golden-gate/build-e/s19-source/sources/continuity-s16/libhao/31-HAO-WX-PAGEONCE-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p67"></a>

### 67 · ARM cache tables

**HAO · libhao** · `GG-HAO-DSC-TABLES` · r1  
Reduces the memory each translated process uses for ARM library tables.

L18 source reproduced — [32-HAO-DSC-TABLES-r1.patch](../../../golden-gate/build-e/s19-source/sources/continuity-s16/libhao/32-HAO-DSC-TABLES-r1.patch) · [Guide](BUILD.md) · [Evidence](REPLAY.json)

<a name="p68"></a>

### 68 · Metal archives in the graphics module

**HAO · K1 graphics module** · `GG-LEGACY-METAL-ARCHIVE-GUARD` · G6-K1o-r1  
Lets K1 report an incompatible archive without terminating the process that opened it.

Component reference — [ArchiveGuard.m](../../../golden-gate/build-e/s19-source/sources/continuity-s16/K1o/src/ArchiveGuard.m) · [Guide](../s19-source/BUILD.md) · [Evidence](SOURCES.json)

<a name="p69"></a>

### 69 · Wi-Fi compatibility

**Cryptex S5 · dyld cache** · `GG-HAO-CWF-GAP` · r3  
Handles a missing Intel function used by the network service and Wi-Fi settings.

S5 source and receipt — [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [Guide](BUILD.md) · [Evidence](evidence/S5.json)
