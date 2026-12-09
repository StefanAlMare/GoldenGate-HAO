# GG-HAO-X86-OBJC-GAP r0 + GG-LAUNCHD-ASONLY-OFF r0 — predare către tranșa R5 (08.12.2026)

**Problema:** GG-ISS-046 (Spotlight cade în buclă). Cauză DOVEDITĂ în `GG-SPOTLIGHT-R1/rapoarte/SPOT-R1-20261208-180317.txt` (doar citire).
- (A) corespotlightd + managedcorespotlightd (x86_64 nativ): SpotlightDaemon `_makeSIQueryWithQueryString:queryContext:+0x14ba` trimite `compiledRankingFactsConfiguration`; CoreSpotlight x86_64 nu are metoda (ivarul există) → SIGSEGV la fiecare interogare.
- (B) hybridsearchd: `HybridIndex.swift:5736 Fatal error: Not supported on non-Apple silicon device` → oprire deliberată Apple pe Intel. Fără reparație de cod.

## Componenta 1 — GG-HAO-X86-OBJC-GAP r0 (sistem, /usr/lib/hao)
- Sursa: `source/gg_x86_objc_gap.c` (tabelă clasă/selector, se adaugă DOAR dacă metoda lipsește; getter din ivarul omonim ca pe arm64e; jurnal `GG_X86_OBJC_GAP ADDED|NATIVE|REFUSED`).
- Build (iMac): `clang -arch x86_64 -dynamiclib -mmacosx-version-min=13.0 -O2 -Wall -Werror -install_name /usr/lib/hao/libGGX86ObjCGap.dylib -framework CoreSpotlight -lobjc source/gg_x86_objc_gap.c -o libGGX86ObjCGap.dylib && codesign -s - --timestamp=none` (CoreSpotlight legat ⇒ clasele sunt mapate când rulează constructorul).
- Încărcare: **ALES DE ALEX 08.12 18:08 (card: „Două comenzi de încărcare”)**: `LC_LOAD_DYLIB /usr/lib/hao/libGGX86ObjCGap.dylib` doar în felia x86_64 a `corespotlightd` și `managedcorespotlightd` (sha înainte 7e0306362f0c… / 16b1e3339000…), resemnare ad hoc cu identificatorul, entitlement-urile și flag-urile păstrate — exact mecanismul rețetei Build E nr. 12 (`hao-patcher-mbp91/patches/golden-gate-corespotlight-compat`: `src/add_load_dylib.py`, `edits/*.json`, dovedit pe MacBookPro9,2 11.11), dar cu codul în /usr/lib/hao. Aprobat pentru tranșa R5.
- Preflight: ambele daemonuri cu sha-ul de mai sus; felia x86_64 fără LC_LOAD_DYLIB GG; `/usr/lib/hao/libGGX86ObjCGap.dylib` absent.
- Acceptanță (automată, după boot): jurnal `GG_X86_OBJC_GAP ADDED -[CSSearchQueryContext compiledRankingFactsConfiguration]`; 0 rapoarte noi corespotlightd/managedcorespotlightd în 15 min; `mdfind -interpret` / o căutare CoreSpotlight întoarce rezultate; PID-urile rămân stabile.
- Rollback: snapshotul anterior (tranzacția GG-I07) sau restaurarea celor 2 daemonuri din preimagine + ștergerea bibliotecii.

## Componenta 2 — GG-LAUNCHD-ASONLY-OFF r0 (Data, fără fișiere Apple)
- Pentru fiecare job launchd ale cărui procese au căzut cu „Not supported on non-Apple silicon device” (azi: doar `com.apple.hybridsearchd`, gui/501): `launchctl disable gui/501/<job>` + `launchctl bootout gui/501/<job>` (setare în baza disabled a launchd de pe Data).
- Rollback: `launchctl enable gui/501/<job>`.
- Statut: LIMITARE ACCEPTATĂ (căutarea semantică Apple Intelligence), nu patch contabilizat ca HAO.

## Registru
GG-ISS-046 actualizat (cauză DOVEDITĂ 18:03); rețeta Build E nr. 12 marcată ca preluată funcțional de GG-HAO-X86-OBJC-GAP; profilul `cpu-intel-ivybridge` notat.
