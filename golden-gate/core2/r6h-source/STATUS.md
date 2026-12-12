# Core 2 R6H — current scoped technical state

[Română](STATUS.ro.md) · [Build, use and recovery](BUILD.md) · [Original-receipt projections](READBACK.json)

Golden 26B131 readback shows C2-L6 `58200944` and K1k `e2c16bbb` on Core 2. r5h `3e5e48fd` and selection of `F4193AEB` come from the apply transaction. The live report has an unreliable boot clock and does not attest that exact snapshot. The isolated Swift qualification is 29 PASS / 0 FAIL / 2 INFO. The previous R6G/C2-L1/r5g has its separate historical 14/0 receipt.

| Function | Evidence and remaining work |
| --- | --- |
| Graphics and Weather | K1k rebuilt byte for byte. Weather map tiles/snapshot observed on Core 2. Dynamic Weather needs a scoped acceptance run. |
| Find My | 36 terminations in the follow-up report. Still open. |
| modelmanagerd | Disabled and absent in the observed scope, zero events. Systemic cause and repair remain open. |
| USB 1.1 and R-DINAMIC-1 | Separate apply receipts only. No final functional or recovery verdict. |
| Camera, AirDrop and EFI | No new Core 2 physical image/transfer or EFI evidence. |
| Recovery | Earlier R6G remains the reference. A complete active carrier map and physical rollback are open. |

R163 remains the last available recipe register. Its 23 active or embedded / 30 historical counts are scoped to that register. See [R6G evidence](../archive/source-review/R4-recovery-20261211/README.md).
