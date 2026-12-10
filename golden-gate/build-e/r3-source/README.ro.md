# R3 — surse publicate, proveniență și dovezi

[Construire pas cu pas](BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Inventar JSON](SOURCE-INVENTORY.json) · [Checkpoint fizic](../CHECKPOINT-20261207-R3.ro.md)

**Export public verificat la nivel sursă — nu pachet gata de instalare.** R3 (prefix snapshot `3E52E2F0`, macOS 27.2.1 / 26B131, MacBookPro9,1). Exportul predat de Claude la 18:45 EET, 7 decembrie 2026, acoperă cele 16 intervenții active raportate. SHA-256 al arhivei originale: `2671a66f2a25b687fba0f0a3e816c6dde442228c83e4678a3d25ef08f3106c87`; toate cele 300 de intrări au fost verificate. Seria exactă de cinci patch-uri HAO a fost aplicată offline, fără fuzz, reproducând digest-urile base/core/full consemnate. Publicarea nu pretinde recompilare macOS sau retestare fizică.

| Dovadă | Localizare |
|---|---|
| Seria R3 originală și bonurile de build | [Serie](export/R3-active/00-hao-core/series/SERIES) · [Build nucleu](export/R3-active/00-hao-core/build/) |
| Patch-ul AGGSPI original (înlocuiește referința reconstituită) | [03-AGGSPI-ORDER-r1.patch](export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) |
| Corespondență surse–reparații–dovezi | [Manifest executor](export/SOURCE-MANIFEST.json) · [Inventar public](SOURCE-INVENTORY.json) |
| Bon de acceptanță fizică | [Dupa-R3-complet](export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt) |
| Publicare și anonimizare | [Publicare](export/PUBLICATION.md) · [Redacții](export/REDACTIONS.json) |
| Limite și materiale lipsă | [MISSING.md](export/MISSING.md) |
| Registrul local și profilul hardware, 18:45 | [Registru](export/REGISTRY/GG-PATCH-REGISTRY-R1.md) · [Hardware](export/REGISTRY/GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md) |
| Atribuiri și licențe | [LICENSES](export/LICENSES/) |

## Intervenții active

| Rețetă | Revizie | Sursă | Dovadă / limită publicare |
|---|---|---|---|
| `GG-CORE-XCRUN-MAIN` | r1 | [Sursă](export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) | [Bon](export/R3-active/00-hao-core/build/R3-Build-20261207-130414.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-CORE-DYLD-IMAGE-VERSIONS` | r2 | [Sursă](export/R3-active/00-hao-core/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) | [Bon](export/R3-active/00-hao-core/build/R3-Build-20261207-130414.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-CORE-ROUTED-DYLD` | r2 | [Sursă](export/R3-active/00-hao-core/series/02-MODA-R1R2-ROUTED-DYLD.patch) | [Bon](export/R3-active/00-hao-core/probes/MODA/MODA-R2-20261206-220319.txt) · Serie originală; rebuild identity nerepetat. |
| `GG-CORE-AGGSPI-ORDER` | r1 | [Sursă](export/R3-active/00-hao-core/series/03-AGGSPI-ORDER-r1.patch) | [Bon](export/R3-active/00-hao-core/probes/AGGSPI/AGGSPI-R1c-20261207-093723.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-CORE-UNRESOLVED-DATA` | r1 | [Sursă](export/R3-active/00-hao-core/series/04-UNRESOLVED-DATA-r1.patch) | [Bon](export/R3-active/00-hao-core/probes/UNRESOLVED-DATA/NSURL-R2e-20261207-144001.txt) · Serie originală; observație fizică provizorie. |
| `GG-CORE-SPAWN-ARMPREF` | r1 | [Sursă](export/R3-active/00-hao-core/series/05-SPAWN-ARMPREF-r1.patch) | [Bon](export/R3-active/00-hao-core/probes/SPAWN-ARMPREF/PYSPAWN-R2t-20261207-151323.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-CORE-IF-SWIFTUI-CC` | r1 | [Sursă](export/R3-active/02-swift-if/units/) | [Bon](export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt) · Unități instalate și scripturi selecție; generator integral separat. |
| `GG-CORE-IF-WEATHERKIT-STACKPACK` | r1 | [Sursă](export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) | [Bon](export/R3-active/04-gfx-kepler-weather/probes/GG-E-Bon-VREME-R1-20261206.md) · Generator și dovadă funcțională raportată. |
| `GG-I01-HAO-DEFINITIONS` | r3 | [Sursă](export/R3-active/03-definitions-dock/defs/) | [Bon](export/R3-active/03-definitions-dock/probes/R3-Dock-20261207-151520.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-LEGACY-METAL-ARCHIVE-GUARD` | r3 | [Sursă](export/R3-active/01-libhao_identity/archive-guard-r3/) | [Bon](export/R3-active/01-libhao_identity/archive-guard-r3/doc/GG-E-Bon-General-METAL-ARCHIVE-R3-20261204.md) · Sursă recuperată; Safari nativ și G5 deschise. |
| `GG-METAL-ABI-INGRESS` | scheduler/ingress | [Sursă](export/R3-active/06-gfx-metal-abi-ingress/Scheduler-HAO-src/) | [Bon](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/Proba-WSG-R2-20261207-031621.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-WS-CA-DISPLAY-GUARD` | r2 | [Sursă](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/source/ws_display_guard.c) | [Bon](export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/Proba-WSG-R2-20261207-031621.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-KEPLER-ACTIVATION` | r1 | [Sursă](export/R3-active/01-libhao_identity/kepler-activation-K1/) | [Bon](export/R3-active/04-gfx-kepler-weather/probes/Proba-K1-20261205-021103.txt) · Sursă recuperată; rebuild identity exact restant. |
| `GG-GFX-FB-LOWERER` | r1 | [Sursă](export/R3-active/05-gfx-fb-lowerer/hao-patcher-golden-gate-metal-framebuffer/) | [Bon](export/R3-active/04-gfx-kepler-weather/probes/Aplicare--apply-20261205-015306.txt) · Doar candidat; lowerer-ul instalat nu a fost reprodus exact. |
| `GG-LEGACY-METAL-WEATHER` | r2 | [Sursă](export/R3-active/04-gfx-kepler-weather/K1e-active-src/) | [Bon](export/R3-active/04-gfx-kepler-weather/probes/Raport-VREME-K1e-20261206-221639.txt) · Sursă recuperată și dovadă delimitată raportată. |
| `GG-TOOLCHAIN-DATA` | r1 | [Sursă](export/R3-active/07-toolchain-data/) | [Bon](export/R3-active/07-toolchain-data/GG-TOOLCHAIN-E-Validare-R3.sh) · Scripturi de adaptare; arborele Swift Build integral lipsește. |

## Verificare și reconstruirea celor două arhive sursă

Copia publică are **314 fișiere logice** (313 intrări în manifest plus SHA256SUMS). GitHub stochează 312 fișiere individuale și cele două arhive mari în 20 de segmente binare ordonate: 332 obiecte blob în export. SHA-256 și amprentele Git originale sunt în [PUBLICATION-INTEGRITY.json](PUBLICATION-INTEGRITY.json). Reprezentarea nu schimbă octeții arhivelor.

Dintr-un checkout, cu Python 3.9 sau ulterior:

```sh
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r3-source/verify-export.py --restore-archives
```

A doua comandă este opțională: restaurează numai cele două arhive tar.gz fără suprascriere. Nu extrage arhive, nu execută build-uri și nu atinge volumele macOS. Verifică sursele și contractele înainte de adaptarea scripturilor istorice: valorile anonimizate sunt substituenți, iar trei wrapper-e istorice cu payload încorporat sunt dezactivate intenționat. `SERIES` și patch-urile originale sunt neschimbate.

## Domeniul fizic și pasul următor

Checkpointul fizic 16:35 rămâne referința R3: 51 PASS / 2 FAIL script explicate / 4 INFO, rerularea corectată, al doilea boot și recuperarea restante. Registrul local 18:45 enumeră 39 probleme locale și cinci candidați R4 neinstalați ([U, X97, G5, RTL, K1f-tg](export/R4-CANDIDATES-NOT-INSTALLED.md)). Nu sunt reparații R3 și sursele candidaților nu sunt admise aici. Registrul canonic numără alte domenii. Consultă [MISSING.md](export/MISSING.md) înaintea unei afirmații de reproducibilitate completă: lowerer 50d01dad, rebuild identity păstrat, arbore Swift Build integral și calificarea Install/Recovery.

Nu publicăm binare Apple, imagini macOS, EFI personală, credențiale sau jurnale brute private. Păstrăm drepturile upstream/terților, GG-ARCH-2.3/E0 și EFI sub controlul proprietarului. Identificatorii istorici și hash-urile sunt dovezi, nu criterii de eligibilitate fixe.

## Completarea colecției de surse

[Registrul recuperării surselor și al dependențelor fixate](../../source-closure/README.ro.md) inventariază lipsurile proprii și proveniența terță. Rețeta upstream FAT/exFAT completă și testele originale sunt conservate cu licența MIT. Sursele adaptorului Metal ABI și ale gărzii arhivei au fost identificate în exportul existent; bonul ulterior R5ID raportează reproducerea identității instalate. Limitele compilării exacte a lowererului și ale dependențelor locale rămân explicite.
