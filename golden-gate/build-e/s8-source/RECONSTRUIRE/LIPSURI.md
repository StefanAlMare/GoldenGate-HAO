# [MBP91] LIPSURI — ce NU se poate reface doar din fișierele acestui pachet

Spus direct: **sursele tuturor patch-urilor active sunt în pachet.** Ce lipsește sunt intrări care nu sunt patch-uri GG (Apple, toolchain) și două dovezi bit cu bit care nu s-au făcut încă.

| # | Ce lipsește | De ce | Unde e | Impact |
|---|---|---|---|---|
| 1 | Imaginea Apple de bază a Cryptex-ului (os.dmg 26B131, 14.295.236.608 B) și familia de cache R7R4R1 (28 GB, 79 fișiere, digest 386c7cd3…) | Binare Apple, nedistribuibile | iMac `GoldenGate-BuildE-R0/R4-Foundation-…/cryptex-cache/in/…/os.dmg`, `GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868/` | Cryptex S4 7cf929cb se reface doar cu ele; în pachet sunt Result.json, hash-urile și scriptul. Oricine are 26B131 își poate extrage baza |
| 2 | Vederea de sistem 26B131 (dyld 2fc4e0d5…, SystemVersion.plist fa02f033…) | Fișiere Apple | iMac `GG-ETAPA2/inputs/system-view-26B131` | doar hash-urile sunt în pachet |
| 3 | Arborele complet „producer” (hao-patcher, 2.402 fișiere, 34 MB, digest 2935b7e6…) și host-tools (dyld-1378 Apple OSS fd8d0c4d, AvailabilityVersions-157.2 149b1777, dyld-toolchain 120 MB) | Upstream/OSS, prea mari; nu sunt patch-uri GG | iMac `GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/` | În pachet: `tools/shared-cache/make` bf30d515, `toolchain/source.patch`, `project-semantic-changes.json`, `pointer-edits.json` 19a7ea5e, `LocalHostTools.json`, plus digest-urile pe directoare (`golden/…/PRODUCER-DIGESTS.txt`). ChatGPT: comparați digest-ul cu hao-patcher eb2beab7 public |
| 4 | Binarele instalate (libhao L6, identitate, adaptor, K1h, ingress, ObjC gap, symptomsd) | Regula: fără binare mari, doar hash-uri; symptomsd e binar Apple modificat și NU se publică (nici originalul) | MacBook (instalat) și iMac `GG-ETAPA2/build`, `run-*` | Se refac din surse cu scripturile; hash-urile țintă sunt în MANIFEST-ACTIV |
| 5 | Dovada bit cu bit pentru libhao L6, identitatea r5h, adaptorul S4 și ingress | Compilarea depinde de clang/SDK-ul exact (MacBook CLT MacOSX27, iMac Xcode 26.6) | — | Arborele sursă L6 e dovedit offline aici; r5g a fost reprodusă identic la construirea r5h; lowerer-ul și K1 (K1f-ds4, K1g) au fost reproduse identic. Pentru restul, potrivirea se confirmă recompilând pe aceeași mașină |
| 6 | Hash-ul fișierului SimpleBCM 1.2.2 (modulul Wi-Fi, separat) | E în EFI, la proprietar; EFI nu se citește din GG | EFI-ul lui Alex | Identitatea artefactului încărcat e completată (UUID 2F86F97E-E1A6-342A-BA0C-029CE3AC4203, 1.2.2, 0xcc6000 B în nucleu; `50-modul-wifi-separat/MODUL-WIFI.md`). Lipsește doar sha256 al fișierului |
| 7 | Ghidul nu atinge EFI, OCLP, PSP | Regula proiectului (al proprietarului / Apple-OCLP) | — | — |

Ce NU mai lipsește față de exportul R3 din 07.12 (`00-baza-R3/MISSING.md`): sursa exactă a lowerer-ului (rezolvat, reconstruit bit cu bit, SRC-01) și baza identității (hao-runtime-f3abab48-gg-r1.tar.gz + identity, acum în `golden/GG-SWIFT-CC-R5/GG-RECON-R1`).
