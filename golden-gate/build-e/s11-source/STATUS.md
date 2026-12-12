# MBP9,1 S11 · installed, not accepted

[Română](STATUS.ro.md) · [Build and rollback](BUILD.md) · [Evidence](CLAIM-EVIDENCE.json) · [Manifest](INSTALLED-MANIFEST.json)

S11 booted from snapshot `41290CA7` with L9 `666f6f2a`, K1n `a9e66d03`, and r5i `68cacc08`. The installation receipt passed. S10 `84C69357` remains the accepted reference.

| Evidence | Result and limit |
| --- | --- |
| Isolated L9 qualification | Regression 56/0/5 INFO. Root probe 27/0/20 INFO. |
| Original physical receipt | **74 PASS / 5 FAIL / 0 NOT_VERIFIED**, verdict FAIL. |
| Separate 18:50 correction | The MacBook → iMac file arrived under a different name. The exact-name check gave a false negative. The other four failures concern GG-ISS-068. |
| GG-ISS-071 | Scoped physical PASS. `log stream` emitted 5,671 lines in 12 seconds and stopped on the test timer. After restart, 1,807 timestamped messages were produced with zero log crash reports. The timer ended the probe. |
| [Separate restart receipt](RESTART-READBACK.json) | **19 PASS / 1 FAIL / 0 NOT_VERIFIED**, verdict FAIL. Both transfers matched by SHA-256. GG-ISS-057 decoded all 452 adapter messages, with 551 of 269,970 unreadable in the overall journal. |
| GG-ISS-068 | Open. Duplicate discovery recurred. Native `bluetoothd` runs outside libhao, beyond the reach of patch 28 r2 interposition. |
| GG-ISS-053 | Eight Find My terminations after AOT and 39 since boot. The allocation inventory remains open. |

The [existing register with all 73 issue sheets](../s10-source/REGISTRY.json) records 54 counted active recipes. Patches 27 and 28 r2 are installed candidates. Generator provenance reports five candidates in the 18:50 revision.
