# adapter/ — adaptorul GG din cache-ul Cryptex (libGGMetalABI) și componentele înrudite

- `R6C-instalat/`: sursele adaptorului **instalat** (R6C ea40049d / UUID 41549E3B; în Cryptex R6E fără `_MTLCopyAllDevicesWithObserver`). Conține G5 (garda archive), GLPIN r2, NATIVE-EXPORTS și KEPLER-NATIVE-ADMIT r1.
- `S2-calificat/`: sursele adaptorului etapei 2 (3ad4bd55 / 17B4A9E9), **calificat 09.12 13:24, neconstruit în Cryptex**. Diferă de R6C doar în `gl_tsd_pin.h`: garda GL r4 ca trie, fără rescrierea pointerilor din cache.
- `rezerva-LPR/`: `lowpower_route.h`, candidatul ISS-045, ținut în rezervă (nereprodus pe R6E).
- `diffs/`: diferențele de la G5 la GLPIN și de la GLPIN la ISS-042.
- `retrase/`: GLPIN r3 (nu putea scrie din cache) și r1b.
- `identitate-r5e/`: furnizorul de cache al identității r5e (admite UUID-ul adaptorului).
- `objc-gap/`: `gg_x86_objc_gap.c`, reparația Spotlight (libGGX86ObjCGap d8c87c04, instalată).

## Subfoldere
- `R6C-instalat/`
- `S2-calificat/`
- `diffs/`
- `identitate-r5e/`
- `objc-gap/`
- `retrase/`
- `rezerva-LPR/`
