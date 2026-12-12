# R4 — isolated graphics build reference

[Română](BUILD.ro.md) · [Source index](README.md)

Use a macOS development host with Xcode/CLT, a legitimate SDK and the checked-out R3/R4 sources. The recorded Kepler build used the macOS 26.5 SDK and `-mmacosx-version-min=15.0`; ingress used the selected SDK and minimum 13.0. Actual compiler and linker versions affect binary hashes. Do not copy SDK binaries or link-only Apple artifacts into the public repo.

The original R4 script checked these exact R3 source inputs (all 15 match the published R3 integrity inventory):

| Relative to `../r3-source/export/R3-active/` | Role |
|---|---|
| `04-gfx-kepler-weather/K1c-kepler-src/{Encoder.m,kepler_log.h,frontend.h}` | Base encoder and declarations |
| `04-gfx-kepler-weather/K1e-active-src/{KeplerHAO.m,WeatherRamp.m,WeatherASTC.m,gg_at.h}` | Weather/base module |
| `06-gfx-metal-abi-ingress/WSG-r2/build-r2-exact-tree/source/{gate4.c,cache_namespace.c,ws_display_guard.c,trampoline.s,diag.h,gg_ws_profile.h,retry.h,scheduler.h}` | Ingress foundation |

See the [original build contract](historical/scripts/GG-R4-K1f-bc.command.txt) and [receipt](evidence/Raport-R4-K1f-bc-20261207-234953.txt). The new reference script creates only a new output directory; it does not install, execute a probe on a remote computer, write EFI or modify a system volume.

```sh
python3 tools/upstream/prepare.py hao-runtime-e0422273 hao-runtime-f3abab48 fat-exfat
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r4-source/verify-export.py
bash golden-gate/build-e/r4-source/build-graphics-reference.sh framebuffer ./r4-framebuffer-build
```

To build ingress, supply your own authorized `SkyLight.link-only.dylib` and the matching project `libGGMetalABI.dylib` (the latter's exact cache-builder closure is still a documented gap):

```sh
GG_SKYLIGHT_LINK_ONLY=/path/to/local/SkyLight.link-only.dylib \
GG_METAL_ABI_PROVIDER=/path/to/local/libGGMetalABI.dylib \
  bash golden-gate/build-e/r4-source/build-graphics-reference.sh ingress ./r4-ingress-build
```

Expected historical installed output SHA-256: framebuffer `57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18`; ingress `c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701`. An output digest difference is a reason to compare inputs/toolchains, not to relabel an unvalidated binary or force an old hash. The new script has not been compiled on macOS during publication. It is an isolated source-build reference only. Build/test both GPU paths and the negative control before any owner-authorized deployment. The exact lowerer and complete dependency closure remain open. No production installer is claimed.
