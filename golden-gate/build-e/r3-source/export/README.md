# GoldenGate-E — export surse R3 (GG-R3-SOURCE-EXPORT-R1)

07.12.2026 · Claude → ChatGPT · răspuns la handover-ul GG-R3-SOURCE-PUBLICATION-R1

Snapshot fizic: **3E52E2F0** (GG-SNAPSHOT-R3, aplicat 07.12 15:40; acceptanță Dupa-R3-complet PASS 51 / FAIL 2 / INFO 4, ambele FAIL erori de script). Rollback: 90FEAB55, apoi BE08ECE5. Checkpoint public de completat: `StefanAlMare/GoldenGate-HAO@b5a499dc` (ramura `golden-gate/mbp91-stage-1`).

Operațiune exclusiv de recuperare și inventariere. Fișierele sunt copiile originale existente (iMac `Desktop/Golden`, `Downloads`, folderul proiectului), neschimbate. Nimic nu a fost recompilat sau recreat, nimic nu s-a schimbat pe MacBook, nu s-a făcut niciun snapshot, R4 nu a fost întrerupt.

## Ce trebuie știut întâi
- **AGGSPI: patch-ul original a fost găsit.** `~/Desktop/Golden/GG-AGGSPI-R1/GG-AGGSPI-R1.patch` (07.12 01:25, 868 B, sha256 `64ec82fb093fca1ed47130d040b7b5e31f75b22f4d70d002ee52718e7d544376`) este byte-identic cu `R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch`. Înlocuiți delta marcată „reconstituită” cu acest fișier. `R1b-GG-AGGSPI-R1.patch` (551e35d5) diferă doar prin data din antet.
- **libhao R3 (d8a7b8c5, UUID 62007FA8)** = `hao-runtime-e0422273.tar.gz` (sha256 be131f4c…) + `SERIES` 01–05 aplicate cu `patch -p1`, în ordine. Fiecare patch din serie a fost comparat cu originalul lui (vezi `originalitate` în manifest).
- **O singură sursă rămâne candidată, nu verificată:** lowerer-ul `libmetal-framebuffer.dylib` 50d01dad. Vezi `MISSING.md`.
- **Candidații R4 (U, X97, G5, RTL, K1f-tg) nu sunt în `R3-active/`.** Lista lor e în `R4-CANDIDATES-NOT-INSTALLED.md`. Niciunul nu e validat fizic.

## Structura
| Director | Conținut |
|---|---|
| `R3-active/00-hao-core/` | upstream e0422273, seria R3 (SERIES + 5 patch-uri + generatorul 04), patch-urile originale din care provin, scriptul și jurnalele de build R3, rapoartele probelor MODA/AGGSPI/NSURL/PYSPAWN |
| `R3-active/01-libhao_identity/` | baza f3abab48-gg-r1, `identity/native_bundle_identity.gg.c` (b71492d7, îmbinarea în 3 căi), ARCHIVE-GUARD r3, activarea Kepler K1, scripturile de integrare SNAPSHOT-R1/RECON |
| `R3-active/02-swift-if/` | cele 8 fișiere `if/` instalate (Control Center/SwiftUI + swift.thunks), scripturile de selecție R32–R37b, generatorul WeatherKit |
| `R3-active/03-definitions-dock/` | 26B131-3.haodefs (activ) + 26B131-2 (predecesor), unitatea Dock 21acabfa, generatorii (GG-R3-Dock, GG-DOCK-R7, GG-I01 Reparatie-Cumulativa-R2), rapoartele |
| `R3-active/04-gfx-kepler-weather/` | sursele K1c (kepler/), K1d, K1e (activ, ColorRamps + ASTC), scripturile genealogiei K1→K1b→K1c→K1d→K1e, rapoartele |
| `R3-active/05-gfx-fb-lowerer/` | pipeline-ul candidat hao-patcher golden-gate-metal-framebuffer (sursă neverificată bit cu bit) |
| `R3-active/06-gfx-metal-abi-ingress/` | Scheduler-HAO-src (reproduce 85bc6972), Cache-GPU-src, scripturile originale, WSG r2 (sursa, arborele exact al build-ului 97dc51c7, proba) |
| `R3-active/07-toolchain-data/` | adaptarea Toolchain Data (lansatorul Xcode, interpretorul, build GUI, publicarea toolchain-ului) |
| `R3-active/08-integration-GG-I07-R3/` | tranzacția GG-I07 R3 efectiv folosită: GG-SNAPSHOT-R3.command, reconcilierea, rapoartele preflight/apply, jurnalul tranzacției, acceptanța Dupa-R3 |
| `REGISTRY/` | GG-PATCH-REGISTRY-R1 (MD + JSON), GG-HW-PROFILE-APPLE-MacBookPro9,1-R1 (MD + JSON), GG-MANIFEST-MBP91-R1, generatorul (versiunea curentă, 07.12 18:45) |
| `LICENSES/` | MIT hao-runtime și hao-patcher, ATTRIBUTION.md |

## Cele 16 intervenții active din 3E52E2F0
Detaliile complete (proveniență, dependențe, artefact, dovadă, rollback) sunt în `SOURCE-MANIFEST.json`.

| # | Intervenție | Rev | Surse în arhivă | Artefact în 3E52E2F0 | Dovada funcțională | Rollback |
|---|---|---|---|---|---|---|
| 1 | **GG-CORE-XCRUN-MAIN** | r1 | `00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff`, `00-hao-core/original-patches/gg-local-on-f3abab48.diff`, `00-hao-core/original-patches/xcrun_main-typed-entry-R1.diff` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356 | `R3-Build-20261207-130414.txt`, `Dupa-R3-complet-20261207-160907.txt` | libhao anterior din snapshotul de referință (tranzacție GG-I07) |
| 2 | **GG-CORE-DYLD-IMAGE-VERSIONS** | r2 | `00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff`, `00-hao-core/original-patches/GG-XCRUN-apply-versions-patch-R2.py` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356 | `R3-Build-20261207-130414.txt` | libhao anterior (GG-I07) |
| 3 | **GG-CORE-ROUTED-DYLD** | r2 | `00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch`, `00-hao-core/original-patches/GG-MODA-R1.patch`, `00-hao-core/original-patches/GG-MODA-R2.patch`, `00-hao-core/original-patches/GG-MODA-R1R2-complet.patch` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356; `/usr/lib/hao/libhao_identity.dylib` 0c8c395f7f5b69c2 | `MODA-R2-20261206-220319.txt`, `MODA-R3T-20261207-143424.txt`, `Dupa-R3-complet-20261207-160907.txt` | tranzacție GG-SNAPSHOT-R3, rollback selectiv --module A2 sau complet la 90FEAB55 |
| 4 | **GG-CORE-AGGSPI-ORDER** | r1 | `00-hao-core/series/03-AGGSPI-ORDER-r1.patch`, `00-hao-core/original-patches/GG-AGGSPI-R1.patch`, `00-hao-core/original-patches/R1b-GG-AGGSPI-R1.patch` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356 | `AGGSPI-R1c-20261207-093723.txt`, `AGGSPI-R3-Calificare-20261207-143721.txt`, `Dupa-R3-complet-20261207-160907.txt` | tranzacție GG-SNAPSHOT-R3, rollback selectiv --module A2 (aceeași imagine libhao) sau complet la 90FEAB55 |
| 5 | **GG-CORE-UNRESOLVED-DATA** | r1 | `00-hao-core/series/04-UNRESOLVED-DATA-r1.patch`, `00-hao-core/series/04-UNRESOLVED-DATA-r1.generator.pl`, `00-hao-core/original-patches/GG-UNRESOLVED-DATA-R1.patch` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356 | `NSURL-R2e-20261207-144001.txt` | tranzacție GG-SNAPSHOT-R3, rollback selectiv --module A2 (aceeași imagine libhao) sau complet la 90FEAB55 |
| 6 | **GG-CORE-SPAWN-ARMPREF** | r1 | `00-hao-core/series/05-SPAWN-ARMPREF-r1.patch`, `00-hao-core/original-patches/GG-SPAWN-ARMPREF-R1.patch` | `/usr/lib/hao/libhao.dylib` d8a7b8c54ca0d356 | `PYSPAWN-R2t-20261207-151323.txt`, `PYSPAWN-R1-20261207-094942.txt` | tranzacție GG-SNAPSHOT-R3, rollback selectiv --module A2 (aceeași imagine libhao) sau complet la 90FEAB55 |
| 7 | **GG-WS-CA-DISPLAY-GUARD** | r2 | `06-gfx-metal-abi-ingress/WSG-r2/source/ws_display_guard.c`, `06-gfx-metal-abi-ingress/WSG-r2/build-r2-exact-tree/`, `06-gfx-metal-abi-ingress/WSG-r2/tests/gg_wsg2_probe.c` | `/usr/lib/hao/libGGMetalABIIngress.dylib` r2 97dc51c765677 | `Proba-WSG-R2-20261207-031621.txt`, `Dupa-R3-complet-20261207-160907.txt` | GG-I07: preimaginea ingress 85bc6972 (sursa ei reproductibilă) sau snapshotul anterior |
| 8 | **GG-CORE-IF-SWIFTUI-CC** | r1 | `02-swift-if/units/`, `02-swift-if/selection-scripts/` | `/usr/lib/hao/if/0ce597f8a4db3f90a7248147a168bd48 (AppKit)` 62820710be17de97; `/usr/lib/hao/if/3825ddec72013b968fe9ab77c58742cf` 6b44bd768c101bd0; `/usr/lib/hao/if/49108603ba403392aba48e7815296603` 5b92e3a3373a3fed; `/usr/lib/hao/if/54f671eeb22d3f02930c2cc027116e14 (libswiftCore)` c0b2cc8db6845973; `/usr/lib/hao/if/710e7a8a45ae3a1ead5fbaac223c3dee` 1761838cc0b3ddf1; `/usr/lib/hao/if/a56d71461c963bb99fe47fa8b6a66c69` 50bad45f0647f19e; `/usr/lib/hao/if/e6ffda98360b399e801cfb42cba208d6` 1848ef4ed10a402e; `/usr/lib/hao/if/swift.thunks` de64ffaaa10d1de0 | `Dupa-R3-complet-20261207-160907.txt` | GG-SNAPSHOT-R1 --rollback (scoate if/) sau rollback selectiv; referință BE08ECE5 |
| 9 | **GG-CORE-IF-WEATHERKIT-STACKPACK** | r1 | `02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py` | `/usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d` c1d7ccf983d239d0 | `GG-E-Bon-VREME-R1-20261206.md` | GG-SNAPSHOT-R1 --rollback sau --module A,B (fără C) pe referința BE08ECE5 |
| 10 | **GG-I01-HAO-DEFINITIONS** | r3 (R3) | `03-definitions-dock/defs/`, `03-definitions-dock/unit-21acabfa/`, `03-definitions-dock/generator/` | `/Library/Application Support/hao/definitions/26B131-3.haodefs` 9560842e132c516c | `R3-Dock-20261207-151520.txt`, `Dock-R7-20261207-024314.txt` | tranzacția R3 --rollback (26B131-3 retras în chitanță; 26B131-2 redevine activ) |
| 11 | **GG-LEGACY-METAL-ARCHIVE-GUARD** | r3 | `01-libhao_identity/archive-guard-r3/`, `01-libhao_identity/base/` | `/usr/lib/hao/libhao_identity.dylib` 0c8c395f… (conți | `GG-E-Bon-General-METAL-ARCHIVE-R3-20261204.md` | identitatea anterioară din snapshot (GG-I07) |
| 12 | **GG-METAL-ABI-INGRESS** | Scheduler-HAO (R4 + Cache-GPU + planificator clasic) | `06-gfx-metal-abi-ingress/Scheduler-HAO-src/`, `06-gfx-metal-abi-ingress/Cache-GPU-src/`, `06-gfx-metal-abi-ingress/scripts/` | `/usr/lib/hao/libGGMetalABIIngress.dylib` 97dc51c765677741 | `Proba-WSG-R2-20261207-031621.txt` | snapshot anterior |
| 13 | **GG-LEGACY-METAL-WEATHER** | r2 (K1e) | `04-gfx-kepler-weather/K1e-active-src/`, `04-gfx-kepler-weather/K1c-kepler-src/`, `04-gfx-kepler-weather/genealogy-scripts/GG-VREME-K1e.command` | `/usr/lib/hao/libGGKeplerFramebuffer.dylib` c3d4a1cdadd842d3 | `Raport-VREME-K1e-20261206-221639.txt`, `Raport-VREME-P10-20261206-220243.txt`, `Dupa-R3-complet-20261207-160907.txt` | K1c 5010f742 din snapshotul de referință (--module K) |
| 14 | **GG-KEPLER-ACTIVATION** | r1 (K1) | `01-libhao_identity/kepler-activation-K1/`, `01-libhao_identity/base/identity/native_bundle_identity.gg.c` | `/usr/lib/hao/libhao_identity.dylib` 0c8c395f… (conți | `Proba-K1-20261205-021103.txt`, `Aplicare--apply-20261205-015306.txt` | identitatea anterioară (GG-I07) |
| 15 | **GG-GFX-FB-LOWERER** | r1 (lowerer D) | `05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/` | `/usr/lib/hao/libmetal-framebuffer.dylib` 50d01dadc4be… (3 | `Aplicare--apply-20261205-015306.txt` | snapshot 8020E1F3 (g2) |
| 16 | **GG-TOOLCHAIN-DATA** | r1 | `07-toolchain-data/` | `/Applications/Xcode.app (lansator)` vezi GG-XCODE-LA; `~/Developer/GoldenGateToolchain (Swift Build 78bee270)` — | `GG-TOOLCHAIN-E-Validare-R3.sh` | copiile originale păstrate de scripturile lansatorului |

## Cum se reproduce libhao R3
```
tar xzf R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz
cd hao-runtime-e0422273
for p in 01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff 02-MODA-R1R2-ROUTED-DYLD.patch 03-AGGSPI-ORDER-r1.patch 04-UNRESOLVED-DATA-r1.patch 05-SPAWN-ARMPREF-r1.patch; do patch -p1 < ../R3-active/00-hao-core/series/$p; done
```
Digest-urile de arbore base/core/full din `SERIES` verifică rezultatul. Compilarea folosită efectiv (core complet, apoi full incremental, pe MacBook, prin clang tradus) e în `00-hao-core/build/GG-R3-Build.command` și jurnalele `R3-*-make-*.log`.

## Confidențialitate
- Excluse: imagini macOS, binare Apple, orice Mach-O (inclusiv dylib-urile GG construite; se identifică prin sha256), EFI, listări preboot/OCLP/Cryptex, `.ips`, pachetele `Dovezi-*.tgz`, chei, parole. Nicio parolă nu apare în fișiere (doar textul „cere parola”).
- **De curățat înainte de publicare:** scripturile conțin adresa LAN privată și utilizatorul local ai MacBook-ului (`gg-user@192.168.x.x`, 37 de apariții) și căi `/Users/gg-user/...`. Înlocuiți-le cu un substituent (de exemplu `user@MACBOOK`) în copia publică; originalele din arhivă rămân neschimbate ca să își păstreze sha256.
- Unele rapoarte conțin UUID-uri de volum (Preboot) și numele de host; nu sunt secrete, dar pot fi mascate la publicare.

## Acces alternativ
Dacă arhiva nu ajunge întreagă: toate sursele sunt pe iMac sub `~/Desktop/Golden/` în directoarele numite în `SOURCE-MANIFEST.json` (`provenienta_registru`), plus `~/Downloads/GoldenGate-D-WeatherKit.py`. Pentru TrueNAS Reader sau Google Drive se expune doar directorul `~/Desktop/Golden/GG-R3-SOURCE-EXPORT/` (arhiva + fișierele de mai sus), cu drept de citire, nu întregul `Golden` (450 GB, conține backup-uri și jurnale private).
