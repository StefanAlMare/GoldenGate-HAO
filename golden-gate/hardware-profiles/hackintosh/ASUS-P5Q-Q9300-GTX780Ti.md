# ASUS P5Q — Core 2 Quad and Kepler

[Română](ASUS-P5Q-Q9300-GTX780Ti.ro.md) · [Catalog](../README.md)

**ASUS P5Q / Core 2 Quad Q9300 / GTX 780 Ti · 8 GB DDR2 · 26B131**

Reported Golden desktop, login, graphics acceleration, USB 2, Ethernet/SSH. Authentic Penryn HAO profile; source patch tree verified offline. 58/58 runtime checks under Tahoe, not full Golden acceptance.

R4 reports recovered Wi-Fi, NTFS read-write, xcrun/clang and Xcode launcher, and removal of the Safari Settings crash. At R4, Safari navigation and native non-AVX JavaScriptCore JIT remained open (workaround applied); camera, performance, remaining ARM64 integration and full filesystem/toolchain acceptance were also open. See R122 below for superseding scoped results. Terminal status is not closed in R4. See the exact source and receipt recovery requests. [R4 checkpoint and recovery inventory](../../core2/CHECKPOINT-20261210-R4.md).

[Core 2 dossier](../../core2/README.md) · [Chronology](../../core2/CHRONOLOGY.md) · [Sources](../../core2/SOURCE-STATUS.md) · [JSON](ASUS-P5Q-Q9300-GTX780Ti.json).

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed exclusively on the former Backup partition in its own APFS container, beside existing macOS Tahoe on the same physical drive. The R3 installation checks report that the other partitions were retained; the owner confirms the shared OpenCore boot environment. This is not a full-disk restore. A separate volume group inside an existing shared APFS container is still a distinct, unqualified installer target.

[Physical desktop screenshot](../../core2/evidence/README.md) · [Installation layout](../../core2/INSTALLATION-LAYOUT.md).

**R122 status:** Wi-Fi recovered with SimpleBCM, implementation withheld; Safari navigation and JIT recovered in the reported scope; CoreWiFi/CoreSpotlight restored, C/C++/Objective-C reported working for three output types. Actual JIT tier proof and post-update NTFS write remain open. Camera USB, Weather/Metal compiler, Find My, native Intel Swift toolchain, remaining ARM64 apps, full filesystem/recovery acceptance and reproducible fresh install remain open. R6G/C2-L1 prepared, not installed. Raw R6 receipts remain to be recovered; no independent rerun. [Dossier](../../core2/archive/source-review/R6-R122/README.md).

**R7/R163 update:** R7 reports R6G/C2-L1 installed and verification 14/0; C2-L1 qualification 18/0/1 is documented. R163 records scoped Swift Xcode build after login. R6H/C2-L3 remains a candidate; camera, AirDrop, Find My, dynamic Weather, DFG/FTL, remaining exact toolchain inputs and recovery remain open. Original R6G apply/verification receipts recovered on 11 December (GG-C2-70 PASS; GG-C2-71 14/0); original Tahoe transaction journal and physical rollback remain open. [Recovered dossier](../../core2/archive/source-review/R6.2-R7-recovery/README.md).

[Current functional baseline](../../source-closure/ACTIVE-BASELINES.md) · [Recovered R6G evidence](../../core2/archive/source-review/R4-recovery-20261211/README.md).
