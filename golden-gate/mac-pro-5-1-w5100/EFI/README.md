# OpenCore: settings and kexts / setări și kexturi

**EN** — The owner's real EFI is private. It was built with OpenCore Legacy Patcher for MacPro5,1, then changed as shown here.

- `kernel-patches.plist`: the seven OpenCore patches for Golden Gate, exact. **Entries 1–5 are tied to the 27.3 kernel (26C62).** Entries 6 and 7 are found by code shape on Darwin 27.0–27.99.99 and were tried on 27.3. Entry 7 needs entry 6.
- `config-example.plist`: the computer's configuration with identifiers, Bluetooth data and the hardware dump removed, brought to the state of 30 December. **It does not boot as it is:** build your own EFI with OpenCore Legacy Patcher and take the differences from here. Check the result with `ocvalidate` from your OpenCore version.

**RO** — EFI-ul real al proprietarului este privat. A fost făcut cu OpenCore Legacy Patcher pentru MacPro5,1, apoi schimbat cum se vede aici.

- `kernel-patches.plist`: cele șapte patch-uri OpenCore pentru Golden Gate, exacte. **Intrările 1–5 sunt legate de nucleul 27.3 (26C62).** Intrările 6 și 7 se găsesc după forma codului pe Darwin 27.0–27.99.99 și au fost probate pe 27.3. Intrarea 7 are nevoie de intrarea 6.
- `config-example.plist`: configurația calculatorului fără identificatori, fără datele Bluetooth și fără inventarul hardware, adusă la starea din 30 decembrie. **Nu pornește așa cum este:** faceți propriul EFI cu OpenCore Legacy Patcher și luați de aici diferențele. Rezultatul se verifică cu `ocvalidate` din versiunea voastră de OpenCore.

**EN** — The seven entries already occupy positions 7–13 in the example. Do not append them again. Compare settings only. Keep the actual W5100 PCI identity `1002:6649` distinct from `1002:665c` presented by OpenCore.

**RO** — Cele șapte intrări ocupă deja pozițiile 7–13 în exemplu. Nu le adăugați din nou. Folosiți exemplul doar pentru comparație. Identitatea PCI reală W5100 este `1002:6649`, iar cea prezentată de OpenCore este `1002:665c`.

## Settings that matter / Setări care contează

| Setting | Value |
|---|---|
| Model | MacPro5,1 kept; OCLP presents only the board ID of a MacPro7,1 (minimal) |
| Booter patch | Skip Board ID check |
| `revpatch` | `sbvmm,jsc` (`jsc`: processors without AVX / procesoare fără AVX) |
| `revblock` | `pcie` |
| boot-args | `-v keepsyms=1 debug=0x100 -lilubetaall -btlfxallowanyaddr ipc_control_port_options=0 -nokcmismatchpanic amfi=0x80 auxKCAtBoot=false` |
| `csr-active-config` | `03080000` |
| SecureBootModel, DmgLoading | Disabled, Signed. On the stick / Pe stick: Any |
| Graphics, `PciRoot(0x0)/Pci(0x3,0x0)/Pci(0x0,0x0)` | `device-id` 5c660000, `agdpmod` pikera, `no-gfx-spoof` 01000000 |
| Block | `AppleFSCompressionTypeZlib` from 25.0.0, **only** with `NoAVXFSCompressionTypeZlib-AVXpel-Tahoe` on / numai împreună |
| Block | `IOSkywalkFamily` 23.0.0–25.99.99 |

## Kexts

| Kext | Version | Darwin | Source |
|---|---|---|---|
| Lilu | 1.7.3 | | https://github.com/acidanthera/Lilu |
| WhateverGreen | 1.7.2 | | https://github.com/acidanthera/WhateverGreen |
| AppleALC | 1.9.9 | | https://github.com/acidanthera/AppleALC |
| RestrictEvents | 1.1.7 | | https://github.com/acidanthera/RestrictEvents |
| FeatureUnlock | 1.1.9 | | https://github.com/acidanthera/FeatureUnlock |
| CryptexFixup | 1.0.6 | | https://github.com/acidanthera/CryptexFixup |
| CPUFriend, CPUFriendDataProvider | 1.3.1, 1.0.0 | | https://github.com/acidanthera/CPUFriend |
| AirportBrcmFixup | 2.2.2 | ≤ 25.99.99 | https://github.com/acidanthera/AirportBrcmFixup |
| RSRHelper | 1.0.2 | ≤ 25.99.99 | https://github.com/khronokernel/RSRHelper |
| SimpleBCM | 1.2.2 | 27.0.0–27.99.99 | https://github.com/laobamac/SimpleBCM |
| AMFIPass, AppleMCEReporterDisabler, NoAVXFSCompressionTypeZlib (3), AutoPkgInstaller, Intel82574L, CatalinaIntelI210Ethernet, AppleIntelCPUPowerManagement (+Client), IOSkywalkFamily, IO80211FamilyLegacy, AirPortBrcmNIC, LegacyWiFiCompat, USB1.1-Injector, USB maps and overrides / hărți USB și ajustări | in the example / în exemplu | in the example / în exemplu | OpenCore Legacy Patcher `bc165017`, `payloads/Kexts` |
| IntelCommpage, HaoExec | 0.1.0, 0.3.0 | 27.0.0–27.99.99 | HAO; bound to 27.3 by the installer / legate de 27.3 de installer |
| RadeonSensor | 0.3.3 | off / oprit | Froze the Mac with Apple TV / A blocat Mac-ul cu Apple TV |

General forms of entries 1–5, IntelCommpage and HaoExec are in the [Ivy Bridge folder](../../ivy-bridge-rx580/EFI/README.md). They have not run on this Mac. / Formele generale sunt în folderul Ivy Bridge. Pe acest Mac nu au rulat.

If you use SimpleBCM, follow its instructions about IOSkywalkFamily. / Pentru SimpleBCM, urmați instrucțiunile lui despre IOSkywalkFamily.
