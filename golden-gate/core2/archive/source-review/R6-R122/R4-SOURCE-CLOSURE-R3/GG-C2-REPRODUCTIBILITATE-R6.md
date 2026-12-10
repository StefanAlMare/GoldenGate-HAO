# [CORE2] Reproductibilitatea intervențiilor noi (de la R4) · verificată pe iMac 10.12.2026 15:30, fără nimic pe țintă

| Componentă (instalată) | sha256 instalat | Sursă | Comanda de construire | Rezultat la reconstruire |
|---|---|---|---|---|
| libGGKeplerFramebuffer **r3** (PATCH-024) | f407c800c81a7081 | `kit/pipeline-captura/src/Encoder.m` + intrările K1f-bc (`build.sh`) | `bash kit/pipeline-captura/build.sh` | **identic la octet** |
| cap2 (GG-C2-49, înlocuit de r3) | 60dd2bdccf3ff425 | `src/Encoder.cap2.m` | același build.sh, cu cap2 ca Encoder.m | **identic** |
| cap1 (GG-C2-47, retras) | cd1de90115abef77 | `src/Encoder.cap1.m` | idem | **identic** |
| baza din build.sh | 57b07924 (E0) | GG-METAL-KEPLER-R1-Candidat | build.sh, pas „baza” | diferă (d971300d): scriptul o afișează doar ca martor; în r3 intră numai Encoder.m nou + obiectele comune |
| corewifi_compat.dylib (PATCH-025) | 9ba1cc660485d947 | hao-patcher `golden-gate-userspace/src/corewifi/corewifi_compat.m` (f42c6de8, commit 14c1732) + `CoreWiFiTahoe.tbd` (5d7c7ee7, stub text, fără octeți Apple) | `xcrun clang -arch x86_64 -mmacosx-version-min=26.0 -O2 -Wall -Wextra -Werror -fobjc-arc -dynamiclib -fvisibility=hidden -Wl,-not_for_dyld_shared_cache -install_name /System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFi -compatibility_version 1.0.0 -current_version 1006.2.0 -Wl,-reexport_library,CoreWiFiTahoe.tbd -framework Foundation corewifi_compat.m` + `codesign -f -s -` | **identic** |
| corespotlight_compat.dylib (PATCH-026) | d95d380dcbcfc9c8 | hao-patcher `golden-gate-corespotlight-compat` (rev 8, commit 6bd75aab) | `python3 build/patch build --output DIR` | **identic** |
| corespotlightd / managedcorespotlightd (PATCH-026) | a59b046b / 0c72509a | binarele Apple din Golden + `gg_macho addload` (port C al `add_load_dylib.py`, ieșire identică) + `codesign -f -s - -i ID --preserve-metadata=entitlements,flags,runtime` | GG-C2-63 | deterministe din intrare; originalele sunt păstrate pe Tahoe (~/GG-E0/c2-63-orig) |
| CoreWiFiTahoe.dylib (PATCH-025) | 5362a2ce | CoreWiFi Golden (7d8694dd, donor Tahoe 25G342) + `gg_macho setid` + codesign ad-hoc | GG-C2-63 | idem |
| gg_macho | 60b8052bbe50c14a | `kit/compat63/gg_macho.c` | `clang -mmacosx-version-min=12.0 -O2 gg_macho.c -o gg_macho` | **identic** |
| gg_jscavx (PATCH-028) | c2cc28f93572e271 | `kit/jscavx/gg_jscavx.c` (+ generatorul `jscavx/sursa/gen.py`, `patch*.json`) | `clang -mmacosx-version-min=12.0 -O2 gg_jscavx.c -o gg_jscavx` | **identic** |
| Cryptex **R6F** (PATCH-028) | d7d3973f93abb6f7 | familia R6E + `gg_jscavx apply` | `R6F/GG-C2-R6F-Construire.command` | familia: .01 84d03189, .03 472a020f (deterministe); os.dmg sigilat = sha înregistrat (sigilarea APFS nu e garantat la octet identică; verificarea e citirea înapoi + gg_jscavx check) |
| gg_pcq (PATCH-023) | f1718a495b794437 | `kit/pcq/gg_pcq.m` | `clang -mmacosx-version-min=12.0 -O2 -fobjc-arc -framework Foundation -framework Metal gg_pcq.m` | `__text` **identic** (0 linii diferite la otool -tV); fișierul diferă în metadatele de legare (comanda exactă originală nu a fost înregistrată) |
| gg_xgc (GG-C2-53) | b230750b4f3fa6e8 | `kit/precompile/gg_xgc.m` | idem | `__text` **identic**; metadate diferite |
| agentul pcq: gg-pcq-agent.sh, plist, seed | MANIFEST kit/pcq | text / AIR capturat (seed = cereri reale ale WebKit.GPU, GG-C2-48) | — | copiere |
| libhao **C2-L1** (PATCH-029, PREGĂTIT) | a0ce749be6d66d57 | `R6G/src-c2l1` = hao-runtime-penryn 9518510 + L1 08..21 | `make PROFILE=penryn B=… MACOS_MIN=26.0 CC="clang -include C2-01/shim/gg_c2_sdk26_shim.h" all` cu SDKROOT=MacOSX26.5 | construit o dată; neinstalat |

Nerecuperabil: doar **GoldenGateStart** (vezi GG-C2-P2-5-GOLDENGATESTART.md). La gg_pcq și gg_xgc lipsesc doar flag-urile exacte de legare. Codul mașină e dovedit identic.
