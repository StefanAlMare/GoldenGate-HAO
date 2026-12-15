# Core2 R11 — build, verification and recovery

[Română](BUILD.ro.md) · [Status](STATUS.md) · [Sources and digests](INTAKE.json) · [Evidence](EVIDENCE.json)

1. Start with the [R348 Penryn foundation and bundle contract](../r10-source/BUILD.md). Build in a scratch directory with the Penryn ISA. Retain the HAO MIT license and upstream notices. The R8 delta is PATCH-064 over source identity `aae5c19d`, with expected libhao prefix `e52e2f03`. R9 adds PATCH-066, 067, 068 and 069 in that order. Its installed prefix is `3e577cbd`. The complete public base-to-binary replay and candidate acceptance are open.
2. The K1za source preserves the [texture synchronization change](sources/src/CpuGuard-z.m) and [K1za loader](sources/src/KeplerHAO-za.m) from the R8 kit. The expected K1za output prefix is `c5df4ad6`. The acceptance witness is the dynamic Weather map on GTX 780 Ti. A complete independently replayed K1za build remains open.
3. Build [gg-ntfsd r5](sources/ntfs/gg-ntfsd.c) with the pinned recipe in [CONSTRUIRE.txt](sources/ntfs/CONSTRUIRE.txt). That receipt uses clang and ld64.lld 18, macOS SDK 15.4 and an x86_64 target at macOS 12.0. The expected 30,944-byte output begins with digest `69a25830`. The original macFUSE and ntfs-3g remain external. Use the existing [R10 dependency and recovery contract](../r10-source/BUILD.md). Preserve volume consistency checks. Verify read/write separately from safe unmount at shutdown.
4. For recovery, use the authorized R8 identity and verified rollback originals. R8 with the previous USB map is the booted reference. R9 has a reported reinstall receipt and remains pending post-boot readback. Independent R2 recovery, complete R8/R9 rebuild, and portable Install/Update/Repair qualification are open. Keep the candidate build and payload digests separate from the reference.

MacPorts, Apple tools, OCLP, PSP and firmware are obtained through their upstream or authorized local inputs under the R10 contract. Golden Gate sources in this increment supplement that foundation.

The [ordered PATCH-064/066–069 source files](sources/hao) retain their code. Their intake records the original archive hashes and the published hashes after removal of private session references.

## Verified replay of the source tree

Check the authorized `hao-aae5c19d-runtime-swift.tar` base against the digest in the evidence. In a separate Git directory, stage the extracted tree and apply the series with `git apply --cached`. After the first patch, `git write-tree` should match R8. After all five it should match R9. The producer uses the Penryn profile and SDK 26.5 with ISA checks. For K1za verify the Managed-texture synchronization and the Weather-map witness. Qualify integration and independent rollback in an authorized copy, with target and digest confirmation, before promoting a candidate. [Evidence](EVIDENCE.json) · [R434 issue cards](R434-ISSUE-CARDS.json).
