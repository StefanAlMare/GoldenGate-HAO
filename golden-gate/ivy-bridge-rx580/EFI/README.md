# OpenCore · settings and kexts / setări și kexturi

**EN** — The owner's real EFI is private. This non-bootable example was reconstructed from an earlier configuration and the recorded changes. No live EFI was read for this export. The six project entries are already present at positions 2–7. Position 1 is an inherited APFS entry. Do not duplicate them.

- [kernel-patches.plist](kernel-patches.plist) — the six project entries for comparison.
- [config-example.plist](config-example.plist) — an example rebuilt from the machine's settings. **It does not boot as it is.** ACPI tables, the USB map and the SMBIOS identifiers are yours to make. OpenCore Configurator or ProperTree opens it. Check the result with `ocvalidate` from your OpenCore version.

**RO** — EFI-ul real al proprietarului este privat. Exemplul nebootabil a fost reconstruit dintr-o configurație anterioară și modificările consemnate. EFI-ul curent nu a fost citit pentru acest export. Cele șase intrări apar deja la pozițiile 2–7. Prima poziție este o intrare APFS preexistentă. Nu le dublați.

- [kernel-patches.plist](kernel-patches.plist) — cele șase intrări ale proiectului, pentru comparație.
- [config-example.plist](config-example.plist) — un exemplu refăcut din setările calculatorului. **Nu pornește așa cum este.** Tabelele ACPI, harta USB și identificatorii SMBIOS se fac pentru calculatorul fiecăruia. Rezultatul se verifică cu `ocvalidate` din versiunea voastră de OpenCore.

## Settings that matter / Setări care contează

| Setting | Value |
|---|---|
| SMBIOS | iMacPro1,1, `UpdateSMBIOSMode` Custom, `CustomSMBIOSGuid` on |
| Booter patch | Skip Board ID check |
| `revpatch` | `sbvmm,f16c` |
| boot-args | `-v keepsyms=1 debug=0x100 amfi=0x80 -lilubetaall shdaid=1 auxKCAtBoot=false ipc_control_port_options=0` |
| `csr-active-config` | `03080000` |
| SecureBootModel, DmgLoading | Disabled, Any |
| `MinKernel` of IntelCommpage and HaoExec | `27.0.0` |

### Changed on 27.3.1 / Schimbat pe 27.3.1

**EN**

- [PC-8](../REPAIRS.md#pc-8) restored Firefox on this PC. `ipc_control_port_options=0` disables task control port hardening for the entire system. The risk extends beyond Firefox, even with SIP already reduced.
- `MinKernel` 27.0.0 keeps our two extensions away from an older kernel, such as the installer's Tahoe kernel, where IntelCommpage stops with a panic.
- **OpenCore's graphical menu.** OpenCore built from 31 December 2026 on (commit `4196499f`) needs `CapsLock.icns` in the theme named by `PickerVariant`. Without it OpenCore shows the text menu. The owner took the file from [OcBinaryData](https://github.com/acidanthera/OcBinaryData), `Resources/Image/Acidanthera/GoldenGate`. It is not included here, because that repository names no licence.

**RO**

- [PC-8](../REPAIRS.ro.md#pc-8) a restabilit funcționarea Firefox pe acest PC. `ipc_control_port_options=0` dezactivează protecția porturilor de control ale proceselor în întregul sistem. Riscul se extinde dincolo de Firefox, chiar dacă protecția SIP este deja redusă.
- `MinKernel` 27.0.0 ține cele două extensii ale noastre departe de un nucleu mai vechi, cum este cel din Tahoe cu care pornește instalatorul, unde IntelCommpage se oprește cu o panică.
- **Meniul grafic OpenCore.** OpenCore construit din 31 decembrie 2026 încoace (commit `4196499f`) cere `CapsLock.icns` în tema numită de `PickerVariant`. Fără el, OpenCore arată meniul text. Proprietarul a luat fișierul din [OcBinaryData](https://github.com/acidanthera/OcBinaryData), `Resources/Image/Acidanthera/GoldenGate`. Nu este inclus aici, fiindcă acel depozit nu numește o licență.

## Kexts

Versions are taken from the machine inventory. Repository links identify the authors. An exact release match is only claimed when recorded in [DEPENDENCIES.json](../DEPENDENCIES.json). No third-party binaries are supplied.

Versiunile provin din inventarul calculatorului. Linkurile identifică autorii. Corespondența cu o etichetă publicată este indicată numai când apare în [DEPENDENCIES.json](../DEPENDENCIES.json). Nu includem binare externe.

| Kext | Version | Source |
|---|---|---|
| Lilu | 1.7.3 | https://github.com/acidanthera/Lilu |
| VirtualSMC, SMCProcessor, SMCSuperIO | 1.3.9 | https://github.com/acidanthera/VirtualSMC |
| RestrictEvents | 1.1.7 | https://github.com/acidanthera/RestrictEvents |
| WhateverGreen | 1.7.2 | https://github.com/acidanthera/WhateverGreen |
| IntelMausi | 1.0.9 | https://github.com/acidanthera/IntelMausi |
| FeatureUnlock | 1.1.9 | https://github.com/acidanthera/FeatureUnlock |
| CryptexFixup | 1.0.6 | https://github.com/acidanthera/CryptexFixup |
| NVMeFix | 1.1.4 | https://github.com/acidanthera/NVMeFix |
| RSRHelper | 1.0.0 | https://github.com/khronokernel/RSRHelper |
| AMFIPass | 1.4.1 | OpenCore Legacy Patcher, `payloads/Kexts/Acidanthera` |
| RadeonSensor, SMCRadeonGPU | 0.3.3 | https://github.com/aluveitie/RadeonSensor |
| USBWakeFixup | 1.0 | https://github.com/osy/USBWakeFixup |
| SimpleBCM | 1.2.2 | https://github.com/laobamac/SimpleBCM |
| SimpleHDA | 1.0.3 | https://github.com/laobamac/SimpleHDA |
| AppleIntelCPUPowerManagement, …Client | 222.0.0 | Apple files. OpenCore Legacy Patcher, `payloads/Kexts/Misc` |
| USBMap | 1.0 | Your own, for example with https://github.com/corpnewt/USBMap |
| IntelCommpage, HaoExec | 0.2.1, 0.4.0 | [Build](../BUILD.md) |

If you use SimpleBCM, follow its instructions about IOSkywalkFamily. / Pentru SimpleBCM, urmați instrucțiunile lui despre IOSkywalkFamily.
