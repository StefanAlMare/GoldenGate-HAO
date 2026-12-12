# R4 — referință de compilare grafică izolată

[English](BUILD.md) · [Index surse](README.ro.md)

Folosește un calculator de dezvoltare macOS cu Xcode/CLT, SDK legitim și sursele R3/R4 din repository. Compilarea Kepler consemnată a utilizat SDK macOS 26.5 și `-mmacosx-version-min=15.0`; ingress a utilizat SDK-ul selectat și minimum 13.0. Versiunile efective ale compilatorului și linkerului influențează hash-urile binare. Nu copia în repository binare SDK sau artefacte Apple de linkare.

Scriptul R4 original verifică aceste intrări R3 (toate cele 15 corespund inventarului public de integritate R3):

| Relativ la `../r3-source/export/R3-active/` | Rol |
|---|---|
| `04-gfx-kepler-weather/K1c-kepler-src/{Encoder.m,kepler_log.h,frontend.h}` | Encoder și declarații de bază |
| `04-gfx-kepler-weather/K1e-active-src/{KeplerHAO.m,WeatherRamp.m,WeatherASTC.m,gg_at.h}` | Modul bază/Vremea |
| `06-gfx-metal-abi-ingress/WSG-r2/build-r2-exact-tree/source/{gate4.c,cache_namespace.c,ws_display_guard.c,trampoline.s,diag.h,gg_ws_profile.h,retry.h,scheduler.h}` | Fundația ingress |

Consultă [contractul original](historical/scripts/GG-R4-K1f-bc.command.txt) și [bonul](evidence/Raport-R4-K1f-bc-20261207-234953.txt). Noua referință creează doar un director de ieșire nou; nu instalează, nu execută probe pe alt calculator, nu scrie EFI și nu modifică volume de sistem.

```sh
python3 tools/upstream/prepare.py hao-runtime-e0422273 hao-runtime-f3abab48 fat-exfat
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r4-source/verify-export.py
bash golden-gate/build-e/r4-source/build-graphics-reference.sh framebuffer ./r4-framebuffer-build
```

Pentru ingress, furnizează propriul `SkyLight.link-only.dylib` autorizat și `libGGMetalABI.dylib` corespunzător proiectului (închiderea exactă a dependențelor constructorului cache rămâne o lipsă documentată):

```sh
GG_SKYLIGHT_LINK_ONLY=/cale/locala/SkyLight.link-only.dylib \
GG_METAL_ABI_PROVIDER=/cale/locala/libGGMetalABI.dylib \
  bash golden-gate/build-e/r4-source/build-graphics-reference.sh ingress ./r4-ingress-build
```

SHA-256 istorice instalate: framebuffer `57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18`; ingress `c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701`. Diferența hash-ului cere compararea intrărilor și toolchain-ului, nu reetichetarea unui binar nevalidat sau impunerea hash-ului vechi. Scriptul nou nu a fost compilat pe macOS în timpul publicării. Este doar o referință de compilare izolată. Compilează și testează ambele rute GPU și controlul negativ înaintea oricărei aplicări autorizate. Lowerer-ul exact și dependențele complete rămân deschise. Nu declarăm installer de producție.
