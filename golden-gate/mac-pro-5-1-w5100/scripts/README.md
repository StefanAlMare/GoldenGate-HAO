# Scripts / Scripturi

[Licence / Licență](../RIGHTS.md) · [Golden Gate 1.0 EN](../../../LICENSE-GOLDEN-GATE.md) · [RO](../../../LICENSE-GOLDEN-GATE.ro.md)

**EN** — Historical repair and diagnostic sources for this Mac. Do not run these as a batch. Some can change EFI, snapshots or system files. Check paths, dependencies and backups first. Keep diagnostic output private. They are given as a record and as a starting point, **not as a ready installer**. They write on the System volume, so read them first. Messages are in Romanian. Several expect files that are not here: the private kit, the built libraries, or another macOS on the same Mac. None stores a password.

**RO** — Surse istorice pentru reparații și diagnostic pe acest Mac. Nu le rulați în bloc. Unele pot modifica EFI, snapshot-uri sau fișiere de sistem. Verificați întâi căile, dependențele și copiile de siguranță. Păstrați rezultatele diagnosticului private. Sunt date ca dovadă și punct de plecare, **nu ca installer gata făcut**. Scriu pe volumul System, deci se citesc întâi. Unele cer fișiere care nu sunt aici: kitul privat, bibliotecile construite sau alt macOS pe același Mac. Niciunul nu păstrează vreo parolă.

| Folder | EN | RO | Ran here / A rulat aici |
|---|---|---|---|
| `graphics-install/` | Metal library, written from another macOS, with a test on the card first | Biblioteca Metal, scrisă din alt macOS, cu probă pe placă înainte | Yes; also `--inapoi` / Da; și `--inapoi` |
| `image/` | LaunchDaemon for `displaypolicyd`; removal of `legacycoexd` | LaunchDaemon pentru `displaypolicyd`; scoaterea `legacycoexd` | Yes / Da |
| `usb/` | The two USB patches, written into the running EFI's `config.plist`, with a copy of the old one | Cele două patch-uri USB, scrise în `config.plist` din EFI-ul pornit, cu copia celui vechi | Yes / Da |
| `hao-install/` | HAO files on the running system: build, tests, one new snapshot, way back | Fișierele HAO pe sistemul pornit: construire, probe, un snapshot nou, drum de întoarcere | Yes / Da |
| `caches/` | Translation caches, made on the Mac and moved to `/usr/lib/hao/aot` | Cache-urile de traducere, făcute pe Mac și mutate în `/usr/lib/hao/aot` | Yes / Da |
| `macports/` | Official Intel MacPorts packages for Golden Gate; Data volume only | Pachetele Intel oficiale MacPorts pentru Golden Gate; numai pe volumul Data | First version only / Numai prima versiune |
| `scan/` | Read-only report with the known errors. Reports hold serial numbers: do not publish them | Raport numai citire cu erorile cunoscute. Rapoartele au numere de serie: nu se publică | Yes / Da |
| `compile-test/` | What the Mac can compile | Ce poate compila Mac-ul | Yes / Da |

`--inapoi` means “go back”. Apart from Weather, the ways back were prepared but never needed. / `--inapoi` pune la loc starea dinainte. În afară de cel pentru Vremea, drumurile de întoarcere au fost pregătite, dar nu a fost nevoie de ele.
