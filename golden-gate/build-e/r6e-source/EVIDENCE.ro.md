# Afirmații și dovezi — R6E

[English](EVIDENCE.md) · [Surse](README.ro.md) · [Checkpoint](../CHECKPOINT-20261209-R6E.ro.md)

| Afirmație | Domeniu și limită | Dovadă / sursă |
|---|---|---|
| Configurări Safari și randarea barei/widgeturilor recuperate | Acceptanța R5B, păstrată R6E. Regresia providerului de pe disc eliminată; un singur provider în cache. | [Bon](export/reports/r5b/Acceptare-20261208-192418.txt) · [Material](export/adapter/R6C-instalat/adapter.m) |
| Vremea — schimbarea stratului hărții | Două cicluri de schimbare a stratului confirmate de proprietar în R5B; deschidere/închidere hartă reconfirmată R6E. Crash-urile compilatorului sunt distincte. Sursa completă a framebufferului activ rămâne incompletă. | [Bon](export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) · [Material](export/reports/r5b/Acceptare-20261208-192418.txt) |
| Căutare Spotlight | 819 aplicații returnate în R6E; fără crash-uri în cele două servicii testate. hybridsearchd dezactivat ca limitare reversibilă aprobată. | [Bon](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/adapter/objc-gap/gg_x86_objc_gap.c) |
| Fundal și detectarea camerei | R6E elimină redirecționarea și interpunerea WithObserver; recuperare confirmată. Crash-ul CMIO distinct rămâne. | [Bon](export/reports/r6/Construire-R6E-20261209-003007.txt) · [Material](export/reports/r6/Acceptare-20261209-021413.txt) |
| Icoane unelte Xcode și asociere documente | LS-SLICE r2/r2b confirmat vizual și verify-root 5/0. Command-B/xcodebuild rămâne problemă distinctă. | [Bon](export/reports/xcode/LSSLICE2-apply-root-20261209-025837/raport.txt) · [Material](export/tools/xcode/gg_root_install.sh) |
| Montare BOOTCAMP și garda NTFS | Montarea la boot R6E confirmată; sursa gărzii publicată; hot-plug/Eject rămân de calificat. | [Bon](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/data/ntfs-guard-r3/gg-ntfsd.c) |
| Stabilitate MenuBarAgent | Zero crash-uri în intervalul măsurat de șapte zile; închis fără patch, nu certificare generală. | [Bon](export/reports/r49/Raport-R49b-20261209-022135.txt) · [Material](export/scripts/r49/GG-R49b.command) |
| Candidat reparație serviciu cameră | GL r4 10/10 și identitate 8/8 raportat; Cryptex S2 neconstruit și neinstalat. | [Bon](export/reports/etapa2/S2-Calificare-20261209-131845.txt) · [Material](export/adapter/S2-calificat/gl_tsd_pin.h) |
| USDZ / previzualizări 3D deschise | Șapte probe, ultima cade în libusd_ms guest. Patch 13 neexersat; fără instalare. | [Bon](export/reports/usdz/punte-20261209-164603/raport.txt) · [Material](export/libhao/ramura-usdz/) |
| AirDrop rămâne deschis | GENRES-BARE instalat insuficient. ERRBOX candidat în ramură separată. | [Bon](export/reports/r6/Acceptare-20261209-021413.txt) · [Material](export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch) |
| Rețea în bara Finder rămâne deschisă | Bonjour și Go → Rețea funcționează; intrarea laterală lipsește; ipoteza NetworkBrowser retrasă. | [Bon](export/reports/retea/cauza-20261209-163458/raport.txt) · [Material](export/scripts/retea/GG-Retea-Finder.command) |
| Servicii de fundal și compilator Metal | Rămân rapoarte de crash distincte. Fără afirmație de reparare. | [Bon](export/reports/r6/Diag-R6E-20261209-024130.txt) · [Material](export/reports/r6/Date2A-20261209-030033.txt) |

Rezultatele anterioare de grafică, stocare și instrumente sunt susținute și de [checkpointul R4](../CHECKPOINT-20261208-R4.ro.md) și [dosarele A–E](../../TECHNICAL-INDEX.ro.md). Nu extrapolăm o probă istorică la toate funcțiile R6E.
