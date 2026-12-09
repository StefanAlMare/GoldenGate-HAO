# Claims and evidence — R6E

[Română](EVIDENCE.ro.md) · [Sources](README.md) · [Checkpoint](../CHECKPOINT-20261209-R6E.md)

| Claim | Scope and limitation | Evidence / source |
|---|---|---|
| Safari Settings and restored menu-bar/widget rendering | R5B owner acceptance, retained in R6E. Disk provider regression removed; single cached provider. | [Receipt](export/reports/r5b/Acceptare-20261208-192418.txt) · [Material](export/adapter/R6C-instalat/adapter.m) |
| Weather map layer switching | Owner-confirmed two layer cycles in R5B; R6E large-map opening/closing confirmed. Remaining compiler-service crashes are separate. Exact active framebuffer source still incomplete. | [Receipt](export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) · [Material](export/reports/r5b/Acceptare-20261208-192418.txt) |
| Spotlight search | 819 applications returned in R6E; no crashes of two tested daemons. hybridsearchd disabled by owner-approved reversible limitation. | [Receipt](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/adapter/objc-gap/gg_x86_objc_gap.c) |
| Wallpaper and camera detection | R6E removes WithObserver redirect and interposition; owner confirms recovery. Independent CMIO crash remains. | [Receipt](export/reports/r6/Construire-R6E-20261209-003007.txt) · [Material](export/reports/r6/Acceptare-20261209-021413.txt) |
| Xcode tool icons and document association | LS-SLICE r2/r2b visual confirmation and root verify 5/0. Command-B/xcodebuild is a separate open issue. | [Receipt](export/reports/xcode/LSSLICE2-apply-root-20261209-025837/raport.txt) · [Material](export/tools/xcode/gg_root_install.sh) |
| BOOTCAMP mounting and NTFS guard | R6E boot mount confirmed; guard source published; hot-plug/eject still to qualify. | [Receipt](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/data/ntfs-guard-r3/gg-ntfsd.c) |
| MenuBarAgent stability | No crashes in the measured seven-day interval; closed without patch, not general service certification. | [Receipt](export/reports/r49/Raport-R49b-20261209-022135.txt) · [Material](export/scripts/r49/GG-R49b.command) |
| Camera-service repair candidate | GL r4 10/10 and identity 8/8 reported; Cryptex S2 unbuilt and uninstalled. | [Receipt](export/reports/etapa2/S2-Calificare-20261209-131845.txt) · [Material](export/adapter/S2-calificat/gl_tsd_pin.h) |
| USDZ / 3D preview remains open | Seven probes, latest guest libusd_ms crash. Patch 13 was not exercised; no deployment. | [Receipt](export/reports/usdz/punte-20261209-164603/raport.txt) · [Material](export/libhao/ramura-usdz/) |
| AirDrop remains open | Installed GENRES-BARE insufficient. ERRBOX candidate is a separate branch. | [Receipt](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch) |
| Finder Network sidebar remains open | Bonjour and Go → Network work; missing sidebar entry; incorrect NetworkBrowser hypothesis withdrawn. | [Receipt](export/reports/retea/cauza-20261209-163458/raport.txt) · [Material](export/scripts/retea/GG-Retea-Finder.command) |
| Background services and Metal compiler | Independent crash reports remain. No claimed repairs. | [Receipt](export/reports/r6/Diag-R6E-20261209-024130.txt) · [Material](export/reports/r6/Date2A-20261209-030033.txt) |

Earlier graphics, storage and development-tool results are also supported by the [R4 checkpoint](../CHECKPOINT-20261208-R4.md) and [A–E engineering dossiers](../../TECHNICAL-INDEX.md). A historical result is not a full R6E retest.
