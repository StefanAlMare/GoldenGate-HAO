# MacBookPro9,1 S9 technical evidence

[Română](STATUS.ro.md) · [S8 physical checkpoint](../s8-source/STATUS.md) · [State](CURRENT-STATE.json) · [Claim-to-file matrix](CLAIM-EVIDENCE.json) · [Build and reproduction](BUILD.md)

| Stage | Evidence |
| --- | --- |
| Apply transaction | S9 C717523B applied and confirmed at boot. K1m a03a3876, L6 1758a308 and r5i 68cacc08. EFI unverified. |
| MenuGuard, GG-ISS-070 | Five isolated guarded cases passed. All three unguarded controls remained stuck until the test harness released them. These probe results apply to the isolated test. |
| AirDrop | Original physical receipt confirms both transfer directions and receiver integrity. |
| Post-boot and issues | 52 PASS / 0 FAIL / 0 NOT_VERIFIED. Finder GG-ISS-070: one intervention, zero failures. 9 Find My and 402 modelmanagerd terminations after AOT. [Projection](evidence/POST-BOOT.json). |
| Recipe registry | Export reports 53/70. The exact canonical S9 registry remains unavailable. S10 has its own verified 54/72 registry. |
| L7 | Rejected and never installed. The archived test ended at 42 PASS / 4 FAIL / 3 INFO. All four failures were in GENRES after removing GENRES-BARE. |
| Rollback | The recorded plan restores S8 content from reference `77A5E856`, including K1h and r5h with L6 retained. Execution and post-rollback readback are pending. [S8 artifacts and checksums](../s8-source/artifacts/INDEX.json). |

The S9 Delta was recovered. All 42 manifest entries matched, including two encoded path aliases. The delivered redacted register confirms 53 counted recipes and records a separate declared original digest. [Intake](evidence/S9-DELTA-INTAKE.json) · [Eligible public archive](evidence/GG-S9-DELTA-R1-public.zip).

For installer lifecycle status, see [Install, Update and Repair](../../installer/README.md). [Core 2](../../core2/README.md) maintains its own hardware evidence.
