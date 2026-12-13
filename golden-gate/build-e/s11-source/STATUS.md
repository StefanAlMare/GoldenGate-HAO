# MBP9,1 S11 · installed, not accepted

[Română](STATUS.ro.md) · [Build and rollback](BUILD.md) · [Evidence](CLAIM-EVIDENCE.json) · [Manifest](INSTALLED-MANIFEST.json)

S11 booted from snapshot `41290CA7` with L9 `666f6f2a`, K1n `a9e66d03`, and r5i `68cacc08`. The installation receipt passed. S10 `84C69357` was the accepted reference at S11. [Current S12–S14 status](../s14-source/STATUS.md).

| Evidence | Result and limit |
| --- | --- |
| Isolated L9 qualification | Regression 56/0/5 INFO. Root probe 27/0/20 INFO. |
| Original physical receipt | **74 PASS / 5 FAIL / 0 NOT_VERIFIED**, verdict FAIL. |
| Separate 18:50 correction | The MacBook → iMac file arrived under a different name. The exact-name check gave a false negative. The other four failures concern GG-ISS-068. |
| GG-ISS-071 | Scoped physical PASS. `log stream` emitted 5,671 lines in 12 seconds and stopped on the test timer. After restart, 1,807 timestamped messages were produced with zero log crash reports. The timer ended the probe. |
| [Separate restart receipt](RESTART-READBACK.json) | **19 PASS / 1 FAIL / 0 NOT_VERIFIED**, verdict FAIL. Both transfers matched by SHA-256. GG-ISS-057 decoded all 452 adapter messages, with 551 of 269,970 unreadable in the overall journal. |
| GG-ISS-068 | Open. Duplicate discovery recurred. Native `bluetoothd` runs outside libhao, beyond the reach of patch 28 r2 interposition. |
| GG-ISS-053 | Open. Eight Find My terminations after the AOT marker and 39 since boot. [Differential evidence](#find-my--gg-iss-053). |

The [existing register with all 73 issue sheets](../s10-source/REGISTRY.json) records 54 counted active recipes. Patches 27 and 28 r2 are installed candidates. Generator provenance reports five candidates in the 18:50 revision.

## Find My — GG-ISS-053

| Stage | Minutes since boot / since AOT marker, as reported | Kernel terminations before / after marker | First 10 min from the later of boot and marker |
| --- | --- | --- | --- |
| S9 / L6 | 27 / 192 | 0 / 9 | 3 |
| S10 / L6 | 17 / 360 | 0 / 29 | 10 |
| S11 / L9 | 55 / 29 | 31 / 8 | 8 |

S9 and S10 reused a marker from before boot with zero new AOT caches. Their zero pre-marker events reflect the boot-scoped capture. S11 generated 958 caches. All three involved interactive Find My, AirDrop and Weather checks. S10 and S11 added GPU probes and differed in when `modelmanagerd` was disabled. The equal-duration counts leave these conditions uncontrolled.

A pre-S9 `vmmap` sample recorded a 26.7M physical footprint, 27.6M peak and 8,707 KB allocated across 42,476 allocations in its malloc-zone summary. Per-site attribution remains open. S7/L5 recorded 45 terminations, 22 after its AOT marker, with LOWLIMIT-LAZY active in the process. That candidate was withdrawn from L6. [Measurements, source digests and limits](ISS-053-DIFFERENTIAL.json)
