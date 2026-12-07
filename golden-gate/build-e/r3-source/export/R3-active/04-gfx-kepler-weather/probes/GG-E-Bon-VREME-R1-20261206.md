# GG-E · Vremea (modul C) · bon R1 · 06.12.2026

Surse citite (nimic rulat pe MacBook): `~/Desktop/Golden/Istoric-C-D` (Diagnostic/Pregătire/Corecție/Probă C, 20–21 nov; Vremea-Metal.patch 25 nov), `GG-SWIFT-CC-R5/GG-Diag-R2.txt` (crash-uri E 06.12), payload public `hao-runtime-26B131-497f12609b76-public`, upstream `lythka/hao-runtime` f3abab48 (`docs/ISSUES.md`, `src/opts.c`, `src/aot_policy.c`, `src/bridge_x86_64.S`), Work2.pdf p. 8.

## 1. Build C la prima pornire (DOVEDIT, preflight 20.11 23:38 UTC)
- libhao `761869bf` (1.651.296 B), libhao_identity `84bb5a45`, `/usr/libexec/hao` `f0865a17`; în launchd nicio variabilă HAO_*.
- `/usr/lib/hao/if` = 2 unități construite local: Foundation `5119c02f` (408 B, 1 înregistrare) și SkyLight `21acabfa` (255 B, 4 înregistrări). **Nicio unitate WeatherKit, niciun .thunks, nicio componentă async.**
- Work2 p. 8: iconița Vremea în bară corectă la prima pornire, aplicația Weather în crash.
- WeatherMenu cădea deja pe C din 20.11 23:52 (8 rapoarte până la 00:23 UTC+2), **înainte** de orice unitate WeatherKit. Deci căderea nu a pornit dintr-o schimbare de unități; iconița a mers până la primul traseu care cade (IPOTEZĂ: un refresh de date, vezi §3).
- Unitatea WeatherKit de pe C (sha `900bc8fa`, construită local) a stat instalată 11 minute (21.11 02:26 → revert 02:37). Proba C de atunci: NECONCLUDENT. Exemplarul de 2.800 B / `GoldenGate-D-WeatherKit.py` **nu** sunt în Istoric-C-D; fișierul de acolo (25.026 B, `fb1b37b5`) = unitatea publică 497f126, nu cea istorică.

## 2. Crash-urile pe E (DOVEDIT din .ips)
- **WeatherMenu** (03:11, 03:14): SIGSEGV GP în `Foundation __swift_memcpy16_8` ← `WeatherKit+0x14049b` ← `hao_native_call` ← `hao_callback_entry` ← `swift_job_run` (coadă cooperative). Același offset la fiecare cădere, sursa copierii diferă și e mereu necanonică (`0xbe54223f49ef0099`, `0x20591d90034e00f9`). = cod ARM async cheamă o funcție nativă WeatherKit care copiază 16 B dintr-o adresă greșită.
- **Weather** (03:16): altă semnătură, `_swift_getGenericMetadata` / `isCanonicalStaticallySpecializedGenericMetadata` din `WeatherKit __swift_instantiateGenericMetadata` (coada GeocodeService). **Identică cu crash-ul Weather de pe C din 20.11.** Deci aplicația și iconița sunt două frontiere diferite.
- WeatherKit pe E are UUID `e87ba82e…` = același ca pe C (26B131). Unitatea publică `e87ba82e` se potrivește exact.

## 3. Aceeași familie cu Control Center? (DEDUS)
- Aceeași familie: E rulează procesele Weather fără nicio unitate `if/`, iar pentru TOATE imaginile din traseu există unități publice cu UUID identic: WeatherKit `e87ba82e` (25.026 B), WeatherUI `fda05f9c`, WeatherCore `841b2a9b`, WeatherDaemon `246a9841`, TeaFoundation `c4896272`, TeaDB `09a28790`, libswift_Concurrency `c0eb1eab`, libswiftCore `54f671ee`, Foundation `5119c02f` (118.525 B, nu 408 B ca pe C), SwiftUI, SwiftUICore, AttributeGraph, CFNetwork. Lipsesc doar executabilele Weather/WeatherMenu și RenderBox.
- Altă frontieră decât CC: nu e nil-ul Optional din `View.body`, ci un **apel async ARM → funcție nativă WeatherKit**. Unitatea `e87ba82e` conține exact: înregistrarea witness-ului `___swift_memcpy16_8`, funcția async `WeatherService.weather(for:including:)` (swiftcc async), ~260 de getteri `DayWeather/CurrentWeather/HourWeather…` (swiftcc, „both targets”) și machete `stackpack` (argumente pe stivă ARM împachetate). Fără ele, HAO face apelul cu regula generică (x20→r13, x22→r14, x8→rax), fără împachetarea stivei și fără descrierea rezultatului.
- `svtuplexi` (ISSUES.md L250–263, „Weather's WeatherData at each refresh”) e deja în runtime-ul de pe E (f3abab48 → 680bbd02) și WeatherMenu tot cade → singur nu rezolvă. Se potrivește însă cu „merge la început, cade la refresh” (IPOTEZĂ).
- IPOTEZĂ PRINCIPALĂ: lipsa unității WeatherKit (+ `swift.thunks`, + posibil contractul async experimental `swift-async-optional-object`) face ca un argument/rezultat de la granița async să fie citit greșit. NEDOVEDIT care funcție anume e la +0x14049b (WeatherKit e fără simboluri locale).

## 4. Limita probei private (DOVEDIT din sursă)
HAO ignoră `HAO_IF_DIR` și `HAO_ASYNC_CONTRACT_LIBRARY` pentru procesele protejate (cu entitlements / platformă = tier „guarded”, `src/aot_policy.c`, `src/opts.c`, ISSUES ~L820). WeatherMenu e un astfel de proces → **unitățile nu pot fi testate privat pe WeatherMenu real**, doar pe un program de probă propriu (metoda R34–R36) sau prin snapshot. Sunt permise doar diagnozele `HAO_VERBOSE`, `HAO_CRASH_TRACE` (+ NX_STATS, BRIDGE_STATS, SWIFT_KEYS).

## 5. Grafica, separat (din istoric, neatinsă acum)
- Fundal animat / ColorRamps = `metalold-selectors` (Vremea-Metal.patch, 25.11): extensie legată de UUID-urile Weather x86_64 `7144EBAE`, driver Kepler `DC9E7EE8`, IvyBridge `D5CE0008`; textura 1D RGBA16Float. E în stratul Metal, nu în HAO. Pe E stratul Metal e libGGMetalABI + K1c (libGGKeplerFramebuffer, KeplerHeapCompat). De reconciliat ca modul grafic separat.
- Mini-harta (`air.render_target`, 3 shadere refuzate pe NVIDIA) rămâne nerezolvată; nu ține de crash-uri.
- Niciunul dintre crash-urile de acum nu e grafic.

## 6. Propunere modul C (demonstrabil)
1. **Proba1 (doar citire, după R37 al thread-ului Control Center)** — `GG-VREME-R1-Proba1.command`: o instanță separată de WeatherMenu cu `HAO_VERBOSE=1 HAO_CRASH_TRACE=1`, 3 min, apoi oprită; colectează funcția nativă chemată și linia de fault. Nimic instalat; curățare la final.
2. **Proba2 (după Proba1)** — program ARM propriu care cheamă exact funcția WeatherKit găsită în Proba1, încorporat cu stub-ul privat (metoda R36), rulat fără unități, cu `e87ba82e`, cu `e87ba82e`+`swift.thunks`, și cu contractul async privat; oracol x86_64 nativ. PASS = crash fără unitate, egal cu nativul cu unitatea.
3. **Modul C în snapshot** = unitățile Weather de mai sus + ce cere R38, instalate cu ACELAȘI mecanism ca modulul B (`if/` pe E a blocat boot-ul în R14/R16, deci C depinde de soluția B pentru instalarea sigură a unităților). Weather (aplicația, metadata generică) se urmărește separat după ce WeatherMenu e stabil.

## 7. Actualizare 06.12 ~17:35 — după R37b (thread Control Center)
- R37b: cele mai apropiate simboluri sunt departe (`block_destroy_helper.3 +0x2e1b`, `__swift_closure_destructor +0x21ab`), deci funcțiile de la +0x14049b și +0xa45c8 sunt nenumite și **nu apar în nicio unitate**. Programul ARM WeatherKit trece identic nativ și prin HAO, cu sau fără unități. Cererea meteo cade peste tot cu `xpcConnectionFailed` (authservice, din lipsa entitlements), deci traseul async cu date reale nu a fost atins. Ipoteza „unitate lipsă = cauză” slăbește. Rămâne deschisă o frontieră din închideri/blocuri (destructor de bloc sau de închidere chemat de pe guest).
- Proba1 e înlocuită de **GG-VREME-P2.command**: octeții din jurul celor două adrese (îi dezasamblez eu), WeatherMenu real cu HAO_CRASH_TRACE și Weather real cu miniatura hărții (răspunsul lui owner plus jurnalul Metal/MapKit). Totul e privat, cu limite pe pași, test de viață și puls.

## 8. P2 (06.12 17:39) — cauza Swift DOVEDITĂ + istoricul D
- **WeatherMenu:** `host fault … __swift_memcpy16_8 guest pc=0x7ffa18381140` (WeatherKit+0x140140), apelat din WeatherMenu+0x43964. HAO a raportat pentru acel apel: `call-site layout … not packed: word copy; callee read, 21 slots [8×12, 1, 8×8]`. Deci un argument de 1 octet e pe stiva ARM64, iar HAO copiază stiva în sloturi de 8 octeți și argumentele de după el se decalează.
- **Weather:** fault la adresa 0x6b, în `__swift_instantiateGenericMetadata` din funcția WeatherKit+0xa4552, cu `call-site layout … 22 slots`.
- **Potrivire exactă cu unitatea D (2.800 B, GoldenGate-D-WeatherKit.py, sha c1d7ccf9):** 4 rânduri stackpack. (1) `CurrentWeather.init`: „19 ARM64 stack inputs, with isDaylight a byte at offset 80; Intel consumes visibility, wind and metadata at native slots 18–20”. (2–4) `WeatherService.fetchWeather` cu 11/12/13 interogări („12-query overload; native code reads 22 aligned 8-byte stack words”). Istoricul confirmă și „WeatherKit copia valoarea vizibilității” (Work4 p.7/9).
- **Pe D unitatea a funcționat** (Work4 p.71–73): după instalare, aplicația a trecut de cererea de prognoză și a căzut abia la fundal (VFX, reparat apoi prin D-Vremea-VFX), iar pictograma din bară a rămas.
- Unitatea publică `fb1b37b5` (25.026 B) conține stackpack pentru `CurrentWeather.init` și pentru fetch cu 12 și 13 interogări, nu și pentru 11, plus 260 de rânduri în plus.
- **Miniatura:** neobservată în P2 (Weather a căzut în primele 20 s). Istoric (Work3 p.166–183, Work4 p.3–13): `air.render_target` (3 shadere rescrise la Metal 1.2: PASS izolat, cerc în aplicație), GT 650M respinge textura comprimată de precipitații, blocaj la `composeFetchFrames`, cerc și pe Intel. Nerezolvată. Se lucrează după ce aplicația nu mai cade.
- **Modulul C pentru snapshot:** un singur fișier, `/usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d`. Varianta se alege după P3. Precedent: C și D au pornit cu `if/` de 2–3 unități mici, inclusiv aceasta, deci problema de boot din R14/R16 ține de alte unități (de semnalat thread-ului B).

## 9. P3 (06.12 17:45): unitatea acceptată de libhao 680bbd02 pe E
- Unitatea D (2.800 B, c1d7ccf9): **4 înregistrări, toate 4 la adresele lor** în WeatherKit-ul de pe E. Programul de probă: rc=0, identic cu rularea fără unitate.
- Unitatea publică (25.026 B, fb1b37b5): 263 de înregistrări, 231 la adresele lor, rc=0. (Liniile „RESPINS” din raport sunt fals pozitive: filtrul meu a prins „Versions” din cale.)
- **Decizie pentru snapshot: unitatea D.** Motive: e minimă, are exact rândurile stackpack pentru cele două apeluri dovedite în P2 (plus fetch cu 11 și 13 interogări), toate se leagă la adrese și a mers deja pe D. Varianta publică rămâne opțiune ulterioară.
- Miniatura hărții: proba **GG-VREME-P4** e pregătită pentru după snapshot. Se oprește singură dacă unitatea lipsește.

## 10. Reparațiile grafice Vremea care au mers în build-urile vechi (pentru candidatul de snapshot)
| Ce | Build / dovadă | Fișiere | Unde sunt acum |
|---|---|---|---|
| Fundal animat (ColorRamps 1D RGBA16Float, metoda Metal cu 5 argumente adaptată la 4) | C 25.11: PASS izolat pe HD4000 + GT650M (Work3 p.178–179), apoi în aplicație pe ecranul intern (Work4 p.8–9) | `usr/lib/libmetalold-selectors.dylib` cu extensia legată de UUID-urile Weather `7144EBAE` / Kepler / IvyBridge | sursa: `Istoric-C-D/GoldenGate-C-Vremea-Metal.patch`; binar încorporat în `GoldenGate-C-Vremea-Pasul3.command` (set „fileset”) |
| Fundal pe D | D 27.11: „fundalul e ok” (Work4 p.73–75), aceeași reparație ca C | o bibliotecă înlocuită (`GoldenGate-D-Vremea-VFX.command`) | doar în `~/Documents/Codex/2026-11-25/new-chat-2/outputs/`, nerecuperat aici |
| Set Metal/Intel „13 modificări” (hartă mare, VFX, MapKit) | C 22–25.11: 11/11 PASS privat (Work3 p.123–126); harta mare cu date pe Intel și NVIDIA (Work3 p.160–162, Work4 p.5) | 10× `default.metallib` (MetalFX, MPSImage, MPSNeuralNetwork, SceneKit ×2, CoreRE, RenderBox, Tungsten, VFX, VectorKit) + Intel `libargbuf.dylib`, `iCBE.dylib`; hash-urile original→C sunt în `GoldenGate-C-Vremea-Pasul2.command` (manifest GG_MANIFEST) | P4 verifică pe E care există ca original sau ca în C |
| Ocolire fundal (fără reparație) | C: `open -a Weather --args -weather_vfx_animatedBackgrounds_enabled NO` (Work3 p.159–161) | — | — |
| Miniatura hărții | **Niciodată reparată**: shadere rescrise Metal 1.2 (PASS izolat), cerc pe Intel și pe NVIDIA | `GoldenGate-C-Miniatura-*.command` în ~/Downloads | — |
Pe E stratul Metal e altul (libGGMetalABI + K1c), deci aceste fișiere nu se copiază orbește. P4 arată ce lipsește.

## 11. P4 (06.12 17:54): reparațiile grafice din C, verificate pe E
- 11 din cele 12 fișiere Metal/Intel din C au pe E alt hash decât originalul C și decât varianta C (`?`): `iCBE.dylib` și cele 10 `default.metallib`. `libargbuf.dylib` lipsește.
- `libmetalold-selectors.dylib` (fundalul ColorRamps din C) **lipsește**. Pe E nu se încarcă nici `MetalOld.dylib`; stratul Metal e libGGMetalABI + libMTL3802DriverCompat + K1c.
- Concluzie: reparațiile grafice din C nu se pot copia pe E. Extensia ColorRamps trebuie portată în stratul Metal de pe E, iar asta se poate demonstra doar după ce Vremea trece de prognoză.
- Propunere pentru candidat: modulul C = doar unitatea D. Grafica nu intră nedemonstrată. După snapshot, P4 (cu unitatea) arată dacă și unde cade fundalul. Ocolire provizorie cunoscută: `open -a Weather --args -weather_vfx_animatedBackgrounds_enabled NO`.

## 12. Snapshot cu unitatea D (06.12 18:17): Swift reparat, Vremea cade acum în fundal (ColorRamps)
- DOVEDIT (.ips 18:17): EXC_CRASH SIGABRT pe firul `com.apple.vfx.runtime-thread`, excepție `newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:]: unrecognized selector`, aruncată din VFX+448024. Nu mai apare nicio cădere WeatherKit, deci unitatea D își face treaba.
- DOVEDIT: în proces sunt încărcate GeForceMTLDriver 16.0.14 (UUID **8eca20a6**, altul decât cel din C, dc9e7ee8), KeplerHeapCompat, libMTL3802DriverCompat, `/usr/lib/hao/libGGKeplerFramebuffer.dylib` (K1c) și driverul Intel HD4000 (d5ce0008).
- DEDUS: este exact metoda pe care C o adăuga prin `libmetalold-selectors` („Weather color ramp v1”). Driverele Kepler/Intel din 2019 au doar varianta cu 4 argumente. Adaptorul acceptă numai swizzle identitate, RGBA16Float, vedere 1D dintr-un 1DArray, un nivel și o felie, și cheamă metoda cu 4 argumente.
- P5 (`GG-VREME-P5.command`, privat): construiește pe iMac un program x86_64, îl rulează pe MacBook și creează textura ColorRamps pe ambele GPU-uri. Arată clasa texturii, metodele 4/5, pixelii pentru native4/native5/bridge5 și UUID-urile driverelor. Adaptorul e adăugat doar în procesul testului.
- PLAN de portare (după P5 PASS), ca parte din patch-ul HAO comun:
  1. `kepler/WeatherRamp.m` nou în libGGKeplerFramebuffer (K1d). Se apelează din `gg_kepler_ready` (KeplerHAO.m), care e deja deschis de `gg_kepler_admit` după încărcarea Metal, o dată pe proces.
  2. Poartă: executabilul `/System/Applications/Weather.app/Contents/MacOS/Weather` și UUID-ul Weather 7144EBAE (de reverificat pe E).
  3. GeForce 8eca20a6: `class_addMethod` pe clasa texturii NVIDIA doar dacă metoda cu 4 argumente există și cea cu 5 lipsește. Intel d5ce0008: doar dacă P5 arată native5 FAIL (ca în C, rezervă după metoda nativă).
  4. Metoda întoarce +1 (familia „new”), altfel apare o eliberare dublă.
  5. Construire și verificare pe iMac ca la K1c. Snapshot nou cu un singur fișier schimbat (`/usr/lib/hao/libGGKeplerFramebuffer.dylib`), cu rollback la K1c. OCLP, PSP și macOS rămân neatinse.
  6. Apoi P4: fundal, miniatura hărții, hartă mare și înapoi.
- Ocolire provizorie: `open -a Weather --args -weather_vfx_animatedBackgrounds_enabled NO`.

## 13. P5 (21:29) și P6 (21:32): adaptorul pe E
- DOVEDIT, GeForce GT 650M: clasa NVMTLTexture are metoda cu 4 argumente, dar nu și pe cea cu 5. Adaptorul din C, adăugat clasei, dă 1024/1024 valori corecte, indiferent de modul de încărcare (Managed sau Shared). Deci crash-ul de la 18:17 (selector necunoscut) are reparație dovedită.
- DOVEDIT, Intel HD4000: clasa MTLIGAccelTexture are metoda cu 5 argumente, dar ea întoarce nil. Sursa e corectă (felia 1 = 4000), însă vederile feliei 1 (1D și 1DArray), citite prin blit, dau felia 0 (3c00). Nu se știe încă dacă și shaderul vede felia greșită, de aceea urmează P7 (read și sample în shader, plus rezerva cu o copie 1D).
- Identitatea Vremii: x86_64 7144ebae (aceeași ca în C), arm64 e4c0f7d8 și e68a2c31.
- Baza de rollback, adică ce e instalat acum în /usr/lib/hao: libhao dc4bd9346b93, libhao_identity 0c8c395f7f5b, libGGKeplerFramebuffer 5010f7426be5, libmetal-framebuffer 50d01dadc4be.

## 14. Stare la 06.12 21:47 și a doua problemă Metal (harta mică)
- **WeatherMenu (iconița din bara de meniu): REPARAT de unitatea D.** owner a confirmat că e vizibilă și arată meniul. Raportul Reluare („nu rulează”) a greșit, iar 0 crash-uri după pornire înseamnă că totul e în regulă. WeatherMenu iese din lista de lucru, din planul K1d și din probele următoare.
- **Rămâne doar aplicația Vremea:** (a) crash-ul VFX ColorRamps, cu reparația K1d (§12–13) aflată acum la construire și P8; (b) crash-ul de la harta mică.
- **DOVEDIT** din Weather-2026-12-06-214425.ips, cu fundalul animat oprit:
  - Prognoza apare. După ~45 s, SIGABRT pe firul `com.apple.weather.overlay_manager_overlay_container`.
  - Lanțul: WeatherMaps (iOSSupport, x86_64) → `-[MTLIGAccelDevice newTextureWithDescriptor:]` (Intel HD4000) → `validateTextureDescriptor` → `-[MTLTextureDescriptorInternal validateWithDevice:]` → `MTLReportFailure` → aserție.
  - Procesul Vremii rulează nativ x86_64 (Weather 7144ebae, WeatherMaps 9361ddfe). Adaptorul K1d se aplică deci direct, fără punte ARM.
- **IPOTEZĂ** (din istoricul C, cu probele Miniatura-Precipitatii/Intel/Activa): textura refuzată e dala de precipitații ASTC 8×8 (512×512). HD4000 și GT650M nu au ASTC. În C, stratul MetalOld/AGB o decoda în RGBA („ASTC decode”, „CPU upload into Private texture”), iar acel strat lipsește pe E (§11). Adaptorul ColorRamps nu acoperă acest caz; e nevoie de o a doua reparație (decodare ASTC→RGBA la crearea texturii) în același strat HAO.
- **P9** (`GG-VREME-P9.command`): citește mesajul exact al aserției (format/usage/storage/dimensiuni), întâi din jurnalul unificat. Dacă nu îl găsește acolo, pornește o instanță separată a Vremii fără fundal animat și cu stderr salvat, iar owner derulează la miniatură.

## 15. K1d construit și probat (06.12 21:52): PASS
- K1c refăcut pe iMac = 5010f7426be5, adică identic cu cel instalat, deci construirea e reproductibilă.
- K1d = `libGGKeplerFramebuffer.dylib` **f503128cca12db432fd37826469ddb6b5bfd3eed4ee39aa625b92f73f76597bb** (98.064 octeți).
  - Are aceleași 6 dependențe ca K1c, 0 constructori și 2 exporturi noi (`gg_hao_weather_ramp_install`, `gg_hao_weather_ramp_stats`).
  - Păstrat în `~/Desktop/Golden/GG-VREME-R1/K1d/`, cu surse și SHA256SUMS. Rollback: K1c 5010f742.
- P8 (MacBook, program de test): **PASS**.
  - Poarta refuză orice alt proces decât Vremea.
  - GeForce: metoda e adăugată pe NVMTLTexture. Felia 1 și felia 0 sunt corecte în shader (read și sample) și o cerere în afara ColorRamps dă nil, fără excepție.
  - Intel: metoda MTLIGAccelTexture e învelită, cu aceleași rezultate.
- Inventar: singurele crash-uri cu acest selector pe MacBook sunt 3, toate ale Vremii. Poarta rămâne doar pentru Vremea.
- Gata pentru snapshotul comun: un singur fișier HAO, `/usr/lib/hao/libGGKeplerFramebuffer.dylib` 5010f742 → f503128c. Verificarea finală se face în Vremea, după snapshot: fundalul și P4.

## 16. P9 (06.12 21:58): eroarea exactă la harta mică (DOVEDIT)
- stderr Vremea (fără fundal animat, crash la ~39 s după derularea la miniatură): `-[MTLTextureDescriptorInternal validateWithDevice:]:1421: failed assertion 'Texture Descriptor Validation — MTLTextureDescriptor has invalid pixelFormat (212)'`.
- 212 = `MTLPixelFormatASTC_8x8_LDR`, adică dala de precipitații ASTC 8×8 din istoricul C. HD4000 și GT650M nu au ASTC. Ipoteza din §14 e confirmată.
- Jurnalul confirmă și crash-ul fundalului: `-[NVMTLTexture newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:]: unrecognized selector`, exact cazul reparat de K1d.
- PROPUNERE (a doua reparație, aceeași bibliotecă HAO, doar în Vremea): emularea ASTC 8×8.
  1. La `newTextureWithDescriptor:` (Intel și GeForce), formatul 212 (și varianta sRGB 196) se înlocuiește cu RGBA8Unorm (respectiv RGBA8Unorm_sRGB), cu aceleași dimensiuni și niveluri.
  2. Datele ASTC care vin prin `replaceRegion:` sau prin blit din buffer se decodează pe CPU în RGBA8 cu biblioteca de sistem AppleTextureEncoder (`at_encoder_decompress_texels`), apoi se încarcă.
  3. Shaderele citesc la fel (float normalizat), deci nu se modifică.
- De dovedit înainte (P10, privat): AppleTextureEncoder decodează ASTC 8×8 pe E (x86_64), iar textura RGBA8 înlocuitoare dă pixelii corecți în shader pe ambele GPU-uri. În Vremea se mai află dacă dala vine prin `replaceRegion` sau prin blit (K1e o va jurnaliza).

## 17. P10 (22:02) și K1e/P11 (22:16): harta mică — PASS privat
- **P10:** decodorul de sistem `/usr/lib/libate.dylib` (AppleTextureEncoder) decodează o dală ASTC 8×8 de 512×512 în ~1 ms. Textura RGBA8 cu pixelii decodați e citită exact în shader pe GeForce și Intel, încărcată atât prin blit (Private), cât și prin replaceRegion (Managed).
- **K1e** = K1d + `WeatherASTC.m`.
  - `libGGKeplerFramebuffer.dylib` **c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643** (108.592 octeți).
  - Are aceleași 6 dependențe ca K1c, iar libate se deschide doar la prima dală. Nu are constructori.
  - Păstrat în `GG-VREME-R1/K1e/`. Rollback: K1c 5010f742. K1c refăcut e identic cu cel instalat.
- **P11: PASS pe ambele GPU-uri.**
  - Poarta refuză orice alt proces.
  - Textura 212 e creată fără aserție (devine RGBA8).
  - Dala ASTC încărcată prin replaceRegion, prin blit (encodere NVMTLBlitCommandEncoder_KEPLER_A și MTLIGAccelBlitCommandEncoder) și ca vedere 212 e citită exact ca decodarea de referință.
  - Textura RGBA8 obișnuită rămâne neatinsă, iar rampa VFX (K1d) merge în continuare. 0 eșecuri.
- **Rămâne de văzut doar în Vremea, după snapshot:**
  - Dacă WeatherMaps creează dale și din heap-uri Metal (neacoperite; s-ar vedea ca o aserție nouă).
  - Dacă mai sunt alte formate sau blocaje în miniatură (în C: composeFetchFrames, cercul).
  - Verificare: P4 (fundal, miniatură, hartă mare și înapoi), plus jurnalul `GG_WEATHER_ASTC` / `GG_WEATHER_RAMP`.
- **Pentru snapshotul comun:** K1e înlocuiește K1d: un singur fișier HAO, `/usr/lib/hao/libGGKeplerFramebuffer.dylib` 5010f742 → c3d4a1cd.

## 18. Aliniere la handoverul R3 (07.12): ce rămâne valabil pentru Vremea
- **Conservat:** K1e (c3d4a1cd) și K1d (f503128c), cu surse, SHA256 și rapoartele P8/P10/P11, sunt în `GG-VREME-R1/K1e/` și `K1d/` (project files și iMac). Nu se aplică nimic înainte de R3 autorizat.
- **Harta mică nu e declarată reparată.** E calificată doar privat (P11). Criteriul de acceptanță fizică, în Vremea reală cu K1e instalat, are 6 puncte:
  1. Pornire normală (cu fundal animat), fără crash, cel puțin 60 s.
  2. Fundalul e animat.
  3. Miniatura hărții afișează harta, cu precipitații.
  4. Miniatura → hartă mare → înapoi, de 3 ori, fără crash.
  5. Niciun raport de crash Weather nou după ora reală de pornire.
  6. Jurnalul arată `GG_WEATHER_RAMP armed` și `GG_WEATHER_ASTC texture fmt=212` în procesul Vremii.
- **Activare restrânsă** (lecția KGP Maps/RenderBox): ambele adaptări se armează doar în procesul Vremii și doar pe driverele cu UUID exact. Nu există blacklist și nu se schimbă nimic în celelalte procese.
- **De făcut după calificarea curentă, fără s-o întârzie:** separarea adaptărilor pe profil hardware.
  - Partea Kepler (GeForce 8eca20a6: metoda 5-arg adăugată) și partea Intel (HD4000 d5ce0008: învelirea 5-arg) devin reguli separate, fiecare cu UUID-ul driverului.
  - Emularea ASTC e comună tuturor GPU-urilor fără ASTC și se activează după capacitatea dispozitivului (`supportsFamily`), nu după numele driverului.
  - Locul potrivit e adaptorul comun libGGMetalABI, reconciliat cu G4/G5, fără două gărzi concurente.
- **Corespondență:** problemele Vremii nu au încă ID canonic în registrul GoldenGate-HAO (59 de intrări). Le păstrez în inventarul local, fără ID nou.
