# Core 2 R6H — current scoped technical state

[Română](STATUS.ro.md) · [Build, use and recovery](BUILD.md) · [Original-receipt projections](READBACK.json) · [R8 coordination](R8-COORDINATION.json)

Golden 26B131 readback confirms installed C2-L6 `58200944`. Isolated Swift qualification returned 29 PASS / 0 FAIL / 2 INFO. Earlier live readback identified K1k `e2c16bbb`. The apply receipt records r5h `3e5e48fd` and selection of `F4193AEB`. R6G/C2-L1/r5g retains its separate historical 14/0 receipt.

| Function | Evidence and remaining work |
| --- | --- |
| AIR-I16 on Kepler | Functional in the Core 2 K1j probe. The control had 17 failures. With AIR-I16 enabled the probe had zero failures, 17 transformations and zero refusals. The installed K1j MPS probe passed. |
| Weather mini-map | A scoped observation showed tiles. The mini-map remains unresolved. K1k-d4 is a temporary diagnostic with an apply receipt in R8. |
| Withdrawn or rejected | R8 records withdrawal of R-DINAMIC-1 and the USB 1.1 experiment. K1l was rejected and remained uninstalled. |
| C2-L6 reproduction | Relinking the 65 original objects reproduces the installed digest. Full source-to-binary reproduction remains open. |
| Find My | 36 terminations in the follow-up report. Still open. |
| modelmanagerd | Disabled and absent in the observed scope, zero events. Systemic cause and repair remain open. |
| Camera, AirDrop and EFI | No new Core 2 physical image/transfer or EFI evidence. |
| Recovery | Earlier R6G remains the reference. A complete active carrier map and physical rollback are open. |

R163 is the historical reference with 23 active or embedded entries out of 30. The recovered successor R255 is under coordinated review. [R6G evidence](../archive/source-review/R4-recovery-20261211/README.md)
