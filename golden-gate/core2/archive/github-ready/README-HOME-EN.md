## A new hardware milestone — Intel Core 2 Quad (9 December 2026)

**Golden Gate has reached a physical desktop on an ASUS P5Q with an Intel Core 2 Quad Q9300 and NVIDIA GeForce GTX 780 Ti.** The Q9300 lacks native AVX, SSE4.2 and POPCNT. Its new Penryn profile extends the shared HAO engine instead of creating a separate runtime architecture.

| Physical platform | CPU and graphics | Verified milestone |
|---|---|---|
| MacBookPro9,1 | Ivy Bridge / Intel HD 4000 + GeForce GT 650M | Existing physical reference, Build E R4 |
| ASUS P5Q | Core 2 Quad Q9300 / GTX 780 Ti | Physical boot, desktop, login, graphics acceleration and USB 2 recovery, reported 9 December 2026 |

**Core 2 development evidence:** 58/58 runtime checks on physical Q9300 under Tahoe, using interpreter, JIT and Penryn-specific AOT. Golden E0 uses build **26B131 / Darwin 27.2.0**, Tahoe donor **25G342**, and the qualified local Golden Penryn runtime **9518510**. Runtime qualification and full-system boot are separate milestones.

**Status:** experimental, physically booted; not a generally qualified installer. Wi-Fi, native JavaScriptCore JIT, Terminal, Safari Settings, removable filesystems, application compatibility, toolchain execution and performance remain under development.

[Core 2 hardware, chronology, evidence and implementation status](golden-gate/core2/README.md) · [Română](golden-gate/core2/README.ro.md)

**Credits:** lythka — original HAO; StefanAlMare — project ownership and physical validation; ChatGPT — architecture and coordination; Claude — implementation of the Core 2 profile and integration. OpenCore/OCLP and third-party work retain their respective attribution and licenses.
