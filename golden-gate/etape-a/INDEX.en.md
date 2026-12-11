# Golden Gate A on MacBookPro9,1

[Română — original record](INDEX.md) · [Project](../../README.md)

Initial construction used HAO `6bd75aab112d1078acd8e75180eb510672461365` and macOS Golden `26B131`. Original receipts and profile changes for steps 2–4 were recovered at `0b3d86a`. For steps 5–13, 24 historical scripts (including intermediate revisions) and two text patches were recovered.

| Step | Receipt records | Source |
|---|---|---|
| 2 | HAO recognizes 9,1, loads the profile and accepts it in the hardware builder. | `0b3d86a`, definiția țintei și profilului |
| 3 | Planner accepts operations and builder produces hardware package. | `0b3d86a`, profilul de operații hardware |
| 4 | Base EFI built and passes ocvalidate. | `0b3d86a`, integrarea EFI și OCLP |
| 5 | Apple inputs, userspace system components and kernel prepared. | `constructor/HAO-mbp91-step5.py` |
| 6 | Donor inputs and kernel/extraction tools prepared. | `constructor/HAO-mbp91-step6.py` |
| 7 | Target runtime and kernel extension before final marking built; host tests pass. | `constructor/HAO-mbp91-step7*.py` |
| 8 | Minimum boot package prepared; receipt marks full runtime package incomplete. | `constructor/HAO-mbp91-step8*.py` și `step8-packager.patch` |
| 9 | Metal components and welcome-screen graphic resource prepared. | `constructor/HAO-mbp91-step9*.py` și `step9-hello-builder.patch` |
| 10 | Display, Wi-Fi, Metal and other assembly compatibility libraries prepared. | `constructor/HAO-mbp91-step10.py` |
| 11 | KDK and drivers prepared; kernel collections and repairs built. | `constructor/HAO-mbp91-step11*.py` |
| 12 | Image A and final EFI assembled. Raw image before APFS expansion SHA-256 `52a930a84a37b3fdd3443636426503c716e723f7c781332d605f964ad3922f35`. | `constructor/HAO-mbp91-step12*.py`; bon separat al asamblorului |
| 13 | Receipt confirms write/readback, GPT relocation, APFS expansion, EFI validation and eject. Physical boot separately documented. | `constructor/HAO-mbp91-step13.py` |

[BONURI.tsv](BONURI.tsv) identifies the 15 technical records and corresponding original receipts by hash. Private reference archive `GoldenGate-Arhiva-Tehnica-MBP91.zip`: SHA-256 `9ae5180f8e9d02190e32c3093f57963aae778cd446f7cd0ea61ce8f419903603`. All 43 manifest-covered entries verified; entry 44 is the manifest.

[SURSE.tsv](SURSE.tsv) identifies each source by original and archived SHA-256. The 25 files in [probe-16-19](probe-16-19) add later log, DiskImages and automount probes. Revisions 18 and 19 are separate to trace the change from NTFS-only to both filesystems.

Archived files are documentary. Copies of sources that identified physical drives use test UUIDs and identifiers. Step 13 write target is marked `diskNECONFIGURAT`. The two hashes differ where local values were replaced. Apple inputs, full logs, disk images and captures remain in the private source archive.

**11 December source reconciliation:** [Steps 2–4 crosswalk, recovered intermediate sources, original Step 4 constructor and reproducibility guide](steps-2-4-recovered/README.md). [Step 16 observer source and scratch-build guide](probe-16-19/step16-recovered/README.md). Historical only; no new boot or deployment acceptance.

[Steps 14–15 collector source and first-boot diagnostic receipts](steps-14-15-recovered/README.md): Step 14 collected logs, root cause remained undetermined; Step 15 installation reported, no observation captured. Historical source and evidence only.
