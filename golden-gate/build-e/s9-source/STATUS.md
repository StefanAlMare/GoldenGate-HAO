# MacBookPro9,1 S9 technical evidence

[Română](STATUS.ro.md) · [S8 physical checkpoint](../s8-source/STATUS.md) · [State](CURRENT-STATE.json) · [Claim-to-file matrix](CLAIM-EVIDENCE.json) · [Build and reproduction](BUILD.md)

| Stage | Evidence |
| --- | --- |
| Apply transaction | The source receipt ends in `GG_SNAP_S9_APLICARE=PASS`. S9 `C717523B` was selected for boot. K1m `a03a3876` and identity r5i `68cacc08` were staged, with L6 `1758a308` retained. The transaction records EFI readback as `NOT_VERIFIED`. |
| MenuGuard, GG-ISS-070 | Five isolated guarded cases passed. All three unguarded controls remained stuck until the test harness released them. These probe results apply to the isolated test. |
| AirDrop | Both 3 MiB synthetic S9 inputs match their source SHA-256. Transfer directions and receiver checks need the original S9 post-boot receipt. The last verified S8 record shows RX PASS, with TX last confirmed in S6. |
| Post-boot and issues | DOVEZI-R1 indexes 52 PASS / 0 FAIL / 0 NOT_VERIFIED, physical GG-ISS-070 acceptance and jetsam observations for GG-ISS-053/071. Original post-boot and diagnostic receipts are pending. |
| Recipe registry | The count export reports 53 of 70. The last verified canonical count is 51 in S8. FAT-KEXT-MOUNT and NTFS-DA-GUARD are listed as distinct interventions pending a check of the S9 registry. |
| L7 | Rejected and never installed. The archived test ended at 42 PASS / 4 FAIL / 3 INFO. All four failures were in GENRES after removing GENRES-BARE. |
| Rollback | The recorded plan restores S8 content from reference `77A5E856`, including K1h and r5h with L6 retained. Execution and post-rollback readback are pending. [S8 artifacts and checksums](../s8-source/artifacts/INDEX.json). |

The current source intake covers DOVEZI-R1. Required next evidence includes the Delta S9 R1 archive (SHA-256 prefix `06313ab5`), its `Dupa-S9-20261211-204712.txt`, the canonical S9 registry (prefix `27f66542`), the exact K1m/r5i source and binary receipts, and a rollback receipt when executed. Check for an isolated diagnostic extract before publishing jetsam counts. Apple payloads, EFI, authorization tokens, private hosts and real-location logs remain outside the public evidence.

For installer lifecycle status, see [Install, Update and Repair](../../installer/README.md). [Core 2](../../core2/README.md) maintains its own hardware evidence.
