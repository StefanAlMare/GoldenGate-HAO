# Core 2 R6H — current scoped technical state

[Română](STATUS.ro.md) · [Build, use and recovery](BUILD.md) · [Original-receipt projections](READBACK.json) · [R8 coordination](R8-COORDINATION.json) · [R255 register and R6.6 profile](R255-PUBLIC-STATE.json)

Golden 26B131 readback confirms installed C2-L6 `58200944`. Isolated Swift qualification returned 29 PASS / 0 FAIL / 2 INFO. Earlier live readback identified K1k `e2c16bbb`. The apply receipt records r5h `3e5e48fd` and selection of `F4193AEB`. R6G/C2-L1/r5g retains its separate historical 14/0 receipt.

| Function | Evidence and remaining work |
| --- | --- |
| Native Penryn compilation | Isolated CLT 26.6 passed 7/7 checks, including C, C++ and Objective-C. The expanded matrices returned 33/36 and 6/7. |
| Xcode and Swift Build | Xcode 27.2 (27B52) showed Build Succeeded in 227.9 seconds on P5Q according to the R8 handover. The native Intel Swift Build service using Swift 6.4.2 passed all 3 AppKit checks. SwiftPM dependency resolution via xcodebuild remained at rc=74 in the available test. |
| AWDL | On P5Q, the interface recovered in 82 seconds from the initial state and 91 seconds after a Wi-Fi power cycle. Physical two-way AirDrop transfers remain open. |
| AIR-I16 on Kepler | Functional in the Core 2 K1j probe. The control had 17 failures. With AIR-I16 enabled the probe had zero failures, 17 transformations and zero refusals. The installed K1j MPS probe passed. |
| Weather mini-map | A scoped observation showed tiles. The mini-map remains unresolved. K1k-d4 is a temporary diagnostic with an apply receipt in R8. |
| Withdrawn or rejected | R8 records a successful Golden boot on DYN collection `85824996` and subsequent withdrawal to E0. USB 1.1 remained nonfunctional. K1l was rejected and remained uninstalled. |
| C2-L6 reproduction | Relinking the 65 original objects reproduces the installed digest. Full source-to-binary reproduction remains open. |
| Find My | 36 terminations in the follow-up report. Still open. |
| modelmanagerd | Disabled and absent in the observed scope, zero events. Systemic cause and repair remain open. |
| Camera, AirDrop and EFI | No new Core 2 physical image/transfer or EFI evidence. |
| Recovery | Earlier R6G remains the reference. A complete active carrier map and physical rollback are open. |

R163 is the historical reference with 23 active or embedded entries out of 30. The published R255 projection records 69 issues and 39 recipes. The 24 active or active-in-runtime labels describe the register. [R6G evidence](../archive/source-review/R4-recovery-20261211/README.md)

The later R265 situation report retains 69 issues and describes K1k-d6 as a temporary diagnostic. Revision reconciliation awaits the original R265 register. [Technical index by ID](../CURRENT-STATUS.json) · [Swift Build producer](SWIFTBUILD-PROVENANCE.json).
