# GG-C2-06-E0 · Revenirea la Tahoe · CORE2 · R1

Golden stă într-un container APFS separat, pe fosta partiție Backup. Tahoe (disk0s2), Windows, Windows Recovery, Linux și EFI nu sunt scrise de instalare (scriptul verifică asta după scriere).

1. **Pornire Tahoe din meniul OpenCore**: alegi „P5Q” (Tahoe). Kexturile și patch-urile Golden au MinKernel 27, deci Tahoe nu le încarcă.
2. **Dacă vrei EFI-ul exact de dinainte**: pui înapoi copia config.plist păstrată înainte de schimbare (sau scoți din boot-args `amfi=0x80 amfi_force_policy=8 auxKCAtBoot=false`) și scoți IntelCommpage/HaoExec. NVRAM-ul se rescrie la pornire (WriteFlash + Delete boot-args).
3. **Dacă OpenCore nu mai pornește nimic**: stick-ul USB cu EFI-ul vechi (NOT_VERIFIED că există; recomandat înainte de schimbare), apoi pasul 2.
4. **Ștergerea lui Golden și refacerea Backup** (doar dacă vrei, din Tahoe): `diskutil apfs deleteContainer <containerul Golden>` apoi `diskutil eraseVolume ExFAT Backup <partiția>` — comenzile exacte le dau atunci, după identificare.
5. **Imaginea de referință** rămâne pe iMac: R13 neatinsă + GG-E0-CORE2.img (doar citire) + GG-E0-CORE2.dmg.
