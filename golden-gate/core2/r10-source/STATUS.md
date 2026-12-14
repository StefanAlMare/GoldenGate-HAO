# Core 2 R10 · R348 / R6.28

[Română](STATUS.ro.md) · [Build and recovery](BUILD.md) · [Registry](R348-PUBLIC-STATE.json) · [Hardware profile](R6.28-PROFILE.json) · [R318–R348 delta](DELTA-R318-R348.json) · [Evidence](EVIDENCE.json)

**Installed on P5Q:** C2N-B + R2 with UPSTREAM-R1 and the applied C2X steps. Boot snapshot `C57D92A6`, Cryptex `415cc752`, libhao Penryn `09a74d68`, K1v `a6e84d17`, and dyld r2 `f9529714`. R9 remains the previous documented reference. Full R348 qualification and physical recovery remain open.

| Stage | Result and scope |
| --- | --- |
| HAO/Penryn | Ported to `lythka/hao@63b057bd`, installed revision `aae5c19d`. The branch adds 27 changed files (+1,311/−28) relative to upstream. The handover reports 896 → 921 exports with none removed. |
| OCLP and PSP | Historical OCLP source pin `b36abba19ce8494ae0e3e036df23b960ed61e56c`; new OCLP source reference `410815b2` was recorded in the handover. The Kepler PSP delta is 116 identical, 17 signature-only and one code change. The installed PSP change was the single `GeForceAIRPlugin` file from 2.0.10; the other 133 Kepler files retain their 2.0.9 bytes. |
| GG-C2U-06 and -08 | Installed. -06 simulation 34 PASS / 0 FAIL, first snapshot `71CF5AEB`. -08 simulation 37/37, installed snapshot `C57D92A6`. The earlier dyld r1 was ineffective and was replaced by r2. The camera indicator cleared in FaceTime and Photo Booth in the recorded post-install observation (ISS-086). |
| K1v / Weather | The ASTC witness reported 10/10 on a GPU without hardware ASTC. Two retained builds match the installed kit byte for byte. Weather opened without the previous crash in the user observation. Dynamic background, mini-map and the remaining VFX/compiler route stay open. |
| MacPorts, Xcode, NTFS | MacPorts 2.12.7: 69 ports in the minimal copied set. Xcode 27.2 (27B52) launched after the R2 launcher correction. The native C/C++/ObjC/Swift toolchain probe was 7/0. NTFS R4 installed with MacPorts `ntfs-3g @2026.9.28_0` and macFUSE 5.5.0. The guard reported 5/0 and read/write was observed on the tested volume. |
| Queued kits | GG-C2U-10 Metal guards (44/0 simulated) and -11 FAT/exFAT (21/0 simulated) await physical qualification. GG-C2U-12 NTFS R4 is installed (39/0 simulated); R1 failed, and R2/R3 were withdrawn without execution. C2X icons and relocation, and PATCH-014, remain queued. |

PATCH-047 r2, 052 and 054 are active with scoped confirmation. PATCH-048 is installed with partial confirmation and remains outside the active count. PATCH-053 is partially applied. PATCH-049…051 are uninstalled candidates. The launcher's R1 false PASS came from the tool path: target CLT shims did not provide the intended native tools. The R2 launch and native toolchain qualification have separate evidence.

**Five new issues.** ISS-087, the accidental CLT installation, closed after folder and receipt removal. ISS-088 tracks Kepler Metal libraries for Weather and remains open. ISS-089 has scoped NTFS read/write evidence, with FAT/exFAT still queued. ISS-090 has MacPorts and Xcode launch evidence, with remaining Xcode integration open. ISS-091, Login Items, awaits the queued archive guard. System load, Find My, duplicate AirDrop, mediaanalysisd and Golden log decoding remain open.

The R348 projection preserves **89 issues, 44 historical recipe rows, 11 candidate rows and 140 probe rows**. The 22 counted flags describe the historical recipe array. [Archive, kits and publication provenance](INTAKE.json)
