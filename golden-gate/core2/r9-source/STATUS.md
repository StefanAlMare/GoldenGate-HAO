# Core 2 R9 · C2N-B + R2 on P5Q

See the [current R348 / R6.28 state](../r10-source/STATUS.md).

[Română](STATUS.ro.md) · [Build, integration and recovery](BUILD.md) · [R318 registry](R318-PUBLIC-STATE.json) · [R6.13 profile](R6.13-PROFILE.json) · [Provenance](INTAKE.json)

At R9, R2 was the installed functional reference, snapshot `5F1B9AA3`, Cryptex `415cc752`, on Golden build `26B131`. Login and display stability were observed. Full R2 acceptance is open. R6H, C2N-A and the pre-R2 C2N-B are historical or recovery references.

| Stage | Reported result |
| --- | --- |
| C2N-A | Builder r4 passed after storage, compressed-file restoration and parent-directory checks were corrected. System collection `35621c21`, snapshot `31B6E009`. |
| C2N-B | NVIDIA-only Golden Gate HAO sources and assembly passed the staged checks. Image snapshot `790E855F`, Cryptex `be2d21b2`. PATCH-042 is installed. |
| Virtual installer | PROBA-171 qualified restore to a P5Q-layout virtual disk, byte-identical rollback and recovery using an independent copy. 10/10 iMac negative gates and 30 simulator negatives. |
| Physical C2N-B and first boot | PROBA-174 restored only the authorized Golden partition. The original owner exception omitted the physical R271 backup. First login completed; pre-R2 boot snapshot `881A7438`. SCAN-R1 was partial and SCAN-R2 reported 502 lines and 64 reports. |
| R2 | A preflight stopped before writing when Tahoe auto-mounted Data. A later Bash 3.2 interruption stopped before snapshot selection. PROBA-185 reported 29/29 with Bash 3.2.39 and Bash 5, with resumed and clean simulated trees identical. PROBA-186 installed R2. Physical rollback remains unverified. |

PATCH-043 (flicker), PATCH-044 (Sound Input/WindowServer), PATCH-045 (menu bar and Control Center Weather) and PATCH-046 (camera picture, including Continuity Camera) are installed candidates with scoped physical observations. All four are outside the active count pending final acceptance. PATCH-013/025/026/028 were reinstated. PATCH-033 remained inactive. The R318 R3 proposal was unbuilt and uninstalled. The owner selected an OCLP/PSP/HAO foundation update as the next direction.

PROBA-188 counted reports from **installation of R2 across reboots**. Metal compiler 25, hybridsearchd 12, searchpartyd 3, JetsamEvent for Find My 2, camera service 2, Weather 1 and Safari 1. Zero reports for symptomsd, corespotlightd, softwareupdated and WindowServer within that sample. Open issues include Safari Settings, Terminal/Metal compiler, Weather VFX, hybridsearchd, the Photo Booth green indicator, Find My, system load, duplicate AirDrop discovery and shared-cache log decoding. The camera-indicator mechanism remains a hypothesis. The R6H mini-map effort was abandoned and its D7 experiments were unrun.

R318 contains **84 issue rows, 41 recipe rows, 5 candidate rows and 137 probe rows**. The 21 flags marked counted in the historical recipe array describe that array. The delta list sections contain 85 entries. [Machine-readable evidence](EVIDENCE.json)
