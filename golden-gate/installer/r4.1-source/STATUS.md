# Installer R4.1 source checkpoint

[Română](STATUS.ro.md) · [Installer](../README.md) · [Rebuild the source](BUILD.md) · [Intake and digests](INTAKE.json) · [Evidence](EVIDENCE.json) · [Registry R2](GG-INSTALLER-REGISTRY-R2.json) · [Plan examples](EXAMPLES.json)

**SOURCE PASS DELIMITED · VM NOT EXECUTED · PHYSICAL NOT EXECUTED**

| Area | Source result and open qualification |
|---|---|
| Destination and Preboot (C) | The binding compares the container, group, System/Data and all Preboot, Recovery and VM volumes. Fake-backend tests cover changed auxiliary volumes, scoping writes on shared volumes to the target group's folder, and refusing destructive Data operations in attach-group mode. A production Partition/VolumeGroup layout (ISS-008) and recovery across System, Data, Preboot/Cryptex, Recovery and KC (ISS-010) remain open. |
| Plan integration (B) | The package builds `GG-Installation-Plan.json` and provides `Reconfirm` for live hardware and selection. The installer entry point and Assembler have no consumer that requires this plan and reconfirmation before writing. There is no end-to-end plan gate. |
| Authorization (C) | The digest binds destination identifiers, mode, subject and operation switches in the authorization manifest. For whole-disk installs the subject comes from disk identity. It does not bind the installation-plan digest. Where EFI, startup selection or NVRAM switches require an approval, the name and matching digest check are an integrity binding, not authentication of the operator. |
| Validation (B) | The Python selector checks the pinned OCLP Python tree. The Go plan checks selection schema, declared original/commit (against a pin when supplied), profile digest, donor, CPU, HAO support, operator and destination. FAIL and PENDING block plan acceptance. Go does not independently verify the OCLP source tree. The MBP9,1 example awaits operator validation and uses a synthetic Image destination. P5Q fails CPU and HAO support checks and has pending operator and destination checks. The PC composition, Wireless discrepancy and Kepler deferral remain tracked. |
| USB and target EFI (A/C) | The source test exercises refusal before erase when the enumerated medium bears recognized macOS installer volume labels. It does not qualify USB creation, OCLP-generated or imported USB EFI, or boot. Target ESP staging and permissions for target EFI, startup selection and NVRAM are distinct from USB EFI. |
| Image and shell (ISS-022/023) | The Assembler command guard is wired for Disk. Image lacks the same guard, and the guard cannot observe filesystem writes by child processes of shell recipes. Volume-root handling and destination rechecks cover separate parts of the write path. |

The producer's source receipt records 16 destination tests (85% statement coverage), four installation-plan tests and four selector tests. It records successful Darwin amd64/arm64 builds and vet of touched packages. The Linux shim comparison retained pre-existing failures and an Image erase test was skipped. The exact shim was not supplied in the handover. Selector tests used import stubs outside Recovery.

Next qualification requires a mandatory validated-plan and authorization handoff at the write entry point, then checks of the Image and shell write boundaries. After those source checks, run the authorized Intel VM milestone with disposable media, including USB boot, Recovery selection, direct assembly, first boot with usable display, restart and recovery. Hardware and EFI qualification are separate.
