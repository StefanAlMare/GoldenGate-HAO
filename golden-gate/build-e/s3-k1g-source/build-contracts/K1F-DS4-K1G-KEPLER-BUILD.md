# Contract de construire · libGGKeplerFramebuffer K1f-ds4 (a2a23150) și K1g (275d24e9) · închide SRC-10

## Țintele și aplicabilitatea

| Binar | SHA-256 | Mărime | Unde e activ |
|---|---|---|---|
| K1f-ds4 | a2a23150e68be6b5da6a4986cbd38239960feb257431671e8327a518ff617c40 | 204.144 B, UUID F97D4C5A | 473967BD … CC484768 (S3); acum copia de revenire |
| K1g | 275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278 | 210.064 B, UUID D95F5B19 | 46BA8228 (pornire actuală) |

**Hardware:**
- Modul hardware MBP91 cu GPU dublu: GeForce GT 650M (Kepler) și Intel HD 4000.
- Activarea se face doar pe driverele cu UUID exact, adică GeForceMTLDriver și driverul HD 4000 ale macOS 27.2.1 26B131.
- Pe alt hardware modulul nu se armează.

**Părți comune și părți specifice:**
- Comun Kepler: `Encoder.m`, `kepler_log.h`, `frontend.h`, adică cele 10 referințe din `COMMON-BUILD-REFERENCES.json` al firului Core 2, refolosite neschimbate.
- Specific GT 650M:
  - TexGuard: limita compilatorului NVIDIA;
  - BufCoherence: pâlpâirea la compunere cu NVIDIA pe ecran (GMUX);
  - DSGUARD: umbra de adâncime/stencil, doar pe NVIDIA și pe driverele nedovedite.
- Specific HD 4000: CPUGUARD (replaceRegion în texturi Private).
- Comun ambelor GPU: rampa Vremii (WeatherRamp, inclusiv TEXVIEW din K1g) și emularea ASTC (WeatherASTC).

## Intrări (toate fixate prin SHA-256 în constructor)

| Fișier | SHA-256 (prefix) | Unde |
|---|---|---|
| kepler/Encoder.m | b28f1da0 | publicat: r3-source/…/K1c-kepler-src/ |
| kepler/kepler_log.h | 7275a0b5 | publicat: K1c-kepler-src |
| kepler/frontend.h | 3c16f895 | publicat: K1c-kepler-src |
| K1e/WeatherRamp.m | a5104000 | publicat: K1e-active-src |
| K1e/WeatherASTC.m | d9f2ae0f | publicat: K1e-active-src |
| K1e/KeplerHAO.m | 3fa000cf | publicat (aceiași octeți): K1d-src/KeplerHAO.m |
| K1e/gg_at.h | 05e9af79 | publicat: K1e-active-src |
| K1f-tg/TexGuard.m, KeplerHAO.m, tgtest.m, k1etest.m | bca114e4, 58b2be9e, 0e549181, e115b689 | publicat: r4-source/source/graphics/K1f-tg/ |
| K1f-bc/BufCoherence.m, KeplerHAO.m, bc_k1f.h, bcshim.c, p12.m, nv7.m, nv11.m | f7029790, a06d0514, b779349e, 73b59183, 11bcd7d9, ac2c683b, e29320e0 | publicat: r4-source/source/graphics/K1f-bc/ |
| K1f-ds4/DSGuard.m (DSGUARD r3) | 42b99d7b | **NOU: sources/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/** |
| K1f-ds4/CpuGuard.m (CPUGUARD r1) | 7f50fa2f | **NOU: același dosar** |
| K1f-ds4/KeplerHAO.m | cea43af5 | **NOU: același dosar** (= K1f-bc + 4 rânduri: declarațiile și apelurile gg_hao_dsguard_install și gg_hao_cpuguard_install; nimic șters) |
| CPUGUARD/cpuprobe.m (doar probă) | d20168c0 | **NOU: sources/vreme-r3-cpuguard/CPUGUARD/** |
| DSGUARD/dsprobe.m, focus.inc (doar probă) | d44213e5, 435ae82e | **NOU: evidence/vreme-r2-dsguard/DSGUARD/ (focus.inc) și sources/vreme-r2-dsguard/DSGUARD/ (dsprobe.m)** |
| K1g/WeatherRamp.m (TEXVIEW r1) | 9bd04032 | **NOU: sources/vreme-r4-k1g/K1g/** |
| K1g/WeatherASTC.m (ASTC r2) | 83a279db | **NOU: același dosar** |
| K1g/KeplerHAO.m | 5a062c14 | **NOU: același dosar** (= K1f-ds4 cu 1 rând schimbat: gg_hao_weather_ramp_install(2)) |
| K1g/k1gtest.m (doar probă) | 001272e8 | **NOU: același dosar** |

## Comenzi (din `sources/vreme-r4-k1g/GG-VREME-R4-K1g.command`, pasul 1)

```
KF=(-arch x86_64 -isysroot <MacOSX SDK> -mmacosx-version-min=15.0 -O2 -fobjc-arc  -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot <MacOSX SDK> -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include kepler/kepler_log.h -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I kepler)
clang KF EF -c kepler/Encoder.m                  -> encoder.o
clang KF    -c <KeplerHAO.m al treptei>           -> kh.o
clang MF -Wall -Wextra -Wno-unused-parameter -c WeatherRamp.m -> wr.o
clang MF -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I K1e -c WeatherASTC.m -> astc.o
(+ TexGuard.m -> tgd.o, BufCoherence.m -> bcm.o, DSGuard.m -> dsg.o, CpuGuard.m -> cpg.o, după treaptă)
clang KF -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib encoder.o kh.o wr.o astc.o tgd.o bcm.o dsg.o cpg.o -framework Foundation -framework Metal -lobjc
codesign --force --sign - libGGKeplerFramebuffer.dylib
```

Treptele refăcute în aceeași rulare, cu verificarea hash-ului:
- K1e c3d4a1cd;
- K1f-tg 2e6543bc;
- K1f-bc 57b07924;
- K1f-ds4 a2a23150;
- K1g 275d24e9.

Toolchain: Xcode-ul stației de lucru (clang din `xcrun --find clang`) și SDK-ul `MacOSX26.5.sdk`. Versiunea exactă a clang-ului apare în prima linie a raportului probei.

## Dovezi (reconstruirea binarului)

- `K1f-ds4/build/SHA256SUMS.txt` (evidence) dă baza K1f-bc refăcută = 57b07924, identică.
- `K1g/build/SHA256SUMS.txt` dă **K1f-ds4 refăcut = a2a23150, identic cu cel instalat**, și K1g = 275d24e9.
- Concluzie: binarul activ în S3 se reproduce bit cu bit din sursele de mai sus, pe toolchain-ul stației de lucru din 10.12.

## Testare izolată (privată, pe MacBook, cu biblioteca instalată oprită prin GG_KEPLER_DISABLE=1)

Raportul `evidence/vreme-r4-k1g/rapoarte/Raport-VREME-R4-K1g-20261210-161855.txt` dă `GG_VREME_R4_VERDICT=PASS`:
- izolare 0;
- DSGUARD 29/2/0;
- CPUGUARD 14/0;
- TEXGUARD 22/0 (și cu Cocoa);
- K1e PASS;
- k1gtest PASS (ASTC: 16 texturi, 0 eșecuri, 7 drumuri).

Rulările care au picat, 155033 și 160807, sunt păstrate ca istoric (artefacte ale probei: co-încărcare, apoi un prag vechi).

## Integrare offline, acceptanță, revenire

- Integrare: `install-recipes/vreme-r4-k1g/GG-K1g-Instalare.command`, care rulează `GG-SNAPSHOT-K1g` (un singur fișier).
- Instalarea din 10.12 16:52 a dat PASS: diferența completă ALTELE 0, snapshotul 46BA8228.
- Acceptanța fizică e ÎN CURS: privirea lui Alex în Vremea, apoi `GG-K1g-Dupa.command`, doar citire.
- Revenire: `GG-K1g-Instalare.command --revert`.
