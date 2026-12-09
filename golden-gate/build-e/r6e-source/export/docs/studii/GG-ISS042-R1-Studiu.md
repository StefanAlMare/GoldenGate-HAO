# GG-ISS042-R1 — Studiu: pipeline-ul intern GeForce cade (NVIDIA) — 08.12.2026

Stare: STUDIU ÎNCHEIAT (doar citire; nimic rulat pe MacBook, nimic instalat). Cauza DOVEDITĂ din date existente.

## 1. Concluzia pe scurt
Nu e SDK-ul și nu e „primul pipeline al programului”. Diferența dintre tgtest (cade) și tgsplit (trece) este **tipul procesului**:
- **tgsplit** (construit pe MacBook cu `xcrun clang` fără `-arch`) rulează **prin HAO** (arm64). Dovadă: în ts-nvidia-A.err apar
  `GG_KEPLER_LIFECYCLE_REGISTERED` / `GG_KEPLER_ARM` deși programul nu încarcă nicio bibliotecă GG („nicio bibliotecă GG”);
  armarea Kepler există doar în libhao_identity (gg_graphics_admit → gg_kepler_admit). În HAO, identitatea admite grafica la
  orice dlopen reușit al Metal / al driverului (HAO deschide explicit dependențele native ale oaspetelui) → prepare → adaptorul activ.
- **tgtest/tgtestc** (construite pe iMac cu `-arch x86_64`) rulează **nativ x86_64, fără libhao**. În procesele native adaptorul
  libGGMetalABI ajunge DOAR prin rețeta cache-ului dyld (R7R4/R7R4R1): `work/build/patch/patch/pointer-edits.json` rescrie
  exclusiv apelurile **din interiorul cache-ului**: `_MTLCopyAllDevices` 11 locuri (10 GOT + 1 PATCH VideoProcessing) și
  `_MTLCreateSystemDefaultDevice` 13 locuri (12 GOT + 1 PATCH) = cele „24 de sloturi”. `explicit_changed_exports = 0`: exporturile
  Metal rămân originale. Un executabil sau o bibliotecă din afara cache-ului care cere singur dispozitivul (tgtest: `MTLCopyAllDevices()`
  din main) se leagă direct de Metal → `gg_native_*` nu rulează → `gg_metal_abi_prepare` nu rulează → 0 linii GG_E_R4_ABI.
- Fără adaptor, GeForceMTLDriver citește descriptorul de pipeline cu structura veche (vertexDescriptor la 0x100 în loc de 0x110),
  primește funcția de vârfuri în loc de descriptor → „-[_MTLFunctionInternal layouts]: unrecognized selector”. Intel trece (citirea
  greșită nu-l doboară în acest caz), NVIDIA cade.
- Același tipar explică de ce Safari are adaptorul (dispozitivul e cerut de RenderBox/WebKit din cache, prin sloturi) iar programul
  de test nativ al G5 nu („adaptorul instalat nu se încarcă implicit în programul de test”, GG-G5-R1-Proba 01:43).

## 2. Impact real (dedus, neprobat fizic)
Orice proces **nativ x86_64** care își creează singur dispozitivul Metal din afara cache-ului, pe GT 650M, la primul pipeline
(al driverului la clear/resolve sau al aplicației): aplicațiile terțe Intel (jocuri, editoare 3D, browsere cu motor Metal propriu),
uneltele native, plugin-urile. Procesele HAO (aplicațiile Apple arm64) NU sunt afectate. Pe Intel HD4000 descriptorul tot nu e
convertit (fără crash vizibil în probe). Același gol de activare îl au, în procesele native terțe, garda de arhive (G5 o pune în
prepare) și armarea Kepler (doar în identitate).

## 3. De ce nu se poate repara în HAO
Stratul HAO e deja corect: în procesele HAO activarea are loc la dlopen-ul Metal/driverului, indiferent cine cere dispozitivul (tgsplit
14/14, cazurile A–F fără pipeline propriu). Procesele cu problema nu încarcă libhao (recensământ R3-Native: 272 native fără libhao),
iar DYLD_INSERT e ignorat la binarele de platformă (V3 FAIL). Singurul cod GG prezent în TOATE procesele native care folosesc Metal
este adaptorul comun din cache → acolo e locul sistemic.

## 4. Propunerea sistemică: GG-METAL-ABI-NATIVE-EXPORTS (de discutat, NEPREGĂTITĂ, nimic construit)
În aceeași construcție a cache-ului ca ruta B (R5B, G5 în locul BAC8CC00), producătorul redirecționează și **exporturile** Metal
pentru funcțiile publice de creare a dispozitivului către adaptor, nu doar sloturile din cache:
- `MTLCreateSystemDefaultDevice`, `MTLCopyAllDevices` (deja interpuse în cache) + de verificat `MTLCopyAllDevicesWithObserver`
  (azi neinterpus nicăieri);
- apelurile proprii ale adaptorului către original („interposer_own_calls_through” = 2 în result.json) rămân legate de Metal original;
- efect: orice legare din afara cache-ului (executabile native, plugin-uri, dlsym) trece prin `gg_native_*` → `gg_demand` → prepare,
  exact ca Safari azi. Aria de activare: „procesele care creează un dispozitiv Metal” (aceeași regulă ca R7R2R3), extinsă de la
  apelanții din cache la toți apelanții. Conversia rămâne doar pentru apelanții drivere legacy cu UUID exact.
- Nu atinge reparația pâlpâirii NVIDIA (BUFCOH în K1f + ingress-ul WindowServer): WindowServer își pregătește deja adaptorul prin
  ingress; prepare e idempotent (ready=1).
- Atinge cache-ul dyld din Cryptex (componentă Apple) → doar cu aprobarea lui Alex și cu lista exactă; rollback = perechea os.dmg
  anterioară. Variantă: în R5B (o singură reconstruire) sau separat după acceptarea R5B (recomandat: după, ca să nu se amestece
  dovezile R5B).
- De studiat înainte de construire (doar citire, pe iMac): dacă producătorul cc58e60b știe deja să schimbe exporturi
  (`explicit_changed_exports` există în control), și cum arată exportul în trie-ul Metal din cache.

## 5. Calificare propusă (după construire, privat, fără instalare acolo unde se poate)
tgtest/tgtestc neschimbate (x86_64) pe GT 650M: 22/22 și linii GG_E_R4_ABI PREPARED + RENDER_CONVERTED; tgsplit construit
`-arch x86_64` A–G pe ambele GPU; regresiile TEXGUARD/K1e/BUFCOH/DSGUARD; Safari → Configurări; sticla NVIDIA = Intel.

## 6. Dovezi
- GG-R4/rapoarte/Dovezi-R4-NV-Dupa-20261208-013149.tgz: ts-nvidia-A.err (PREPARED + KEPLER_ARM fără bibliotecă GG), tg.err (0 linii ABI).
- GG-R4/GG-R4-NV-Dupa.command: tgtest construit pe iMac `-arch x86_64 … -mmacosx-version-min=15.0`; tgsplit cu `xcrun clang` pe MacBook.
- GG-METAL-ADAPTER-R1/source/adapter.m + native_demand.c (prepare doar prin gg_demand / ingress).
- GG-G5-R1/r5/source/native_bundle_identity.gg.c (gg_native_open → gg_graphics_admit → prepare, Kepler).
- Golden/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/work/build/patch/patch/{pointer-edits.json,result.json} (24 sloturi, 0 exporturi schimbate).
