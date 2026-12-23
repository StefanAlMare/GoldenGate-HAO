# Inventar pinuri: installer R4.1/hao + runtime rt-26c62 (22.12.2026)

Inventar făcut doar prin citire: grep/sed pe `R4.1/hao` (fără third_party/ și store/), `r2-26c62` (rt-26c62, tools, RUNTIME-26C62.md) și o trecere scurtă prin celelalte `r2-*`. Nu am rulat și nu am modificat nimic.

## Rezumat

- **54 de rânduri: 11 A, 43 B** (dintre B, #53 și #54 sunt deja dinamice, deci 41 B de lucrat). A = pin de integritate care rămâne (descărcări, semnătura Apple, artefactele noastre A=B, donorul Tahoe fix, dovezi de calificare). B = legătură care trebuie înlocuită cu un generator rulat pe macOS-ul țintă, plus o verificare de invariant semantic.
- **Cele mai mari familii B:**
  - tabelele runtime legate de UUID/cache: mpenum 2593, frozenstruct 704, archdiff 42, swiftwalk/swiftcall, plus 1896 unități de interfață `if/<LC_UUID>` cu 50730 de rânduri;
  - cele 10 operații `dsc.replace` din `golden-gate-userspace.patch.json`: ~207 editări la offset absolut, legate de sha256-ul cache-ului 26B131, fără nicio intrare pentru 26C62;
  - profilele de kernel și rețetele kc-binder pe build;
  - shim-urile legate de LC_UUID: `profiles.h`, `dss_builds.h`, guards ControlCenter, `ids.c`;
  - folderele de rânduri `golden/<BUILD>` și overlay-urile scrise de mână.
- **Generatoare care există deja:**
  - kc-binder, cu mod `binder-only` (`producers/efi/opencore/bind.go`): liniile care sunt „fapte de cod” trebuie să țină. Previzualizarea îl refuză;
  - `port_profile.py` (portează profilul de kernel de la build-ul anterior, cu toleranțe la vm flags);
  - `make prespecialization-overrides` + `prespecialization-recipe.py`;
  - în `r2-26c62/tools`: `mpenum_{dump,calc,gen,check}.py`, `archdiff_{dump,gen}.py`, `regvar_gen.py`, `variants_gen.py`, `vc_regen.py`, `units_regen.py`, `resultproof.py`, `codeid_x86.py`, `abi_footprint.py`, `live-text-26c62.py`;
  - `derive.py` pentru `profiles.h`, dar numai în `r2-metal/producer-r7r4` (nu e în R4.1);
  - `gg_s5_locate.py` (găsește editările S5 după funcție);
  - `stamp_identity.py` (HaoExec, deja dinamic);
  - `donor-inputs`, `commpage_build.py`, `release/guest-region`.
- **Fără generator:**
  - guards ControlCenter;
  - `dss_builds.h`;
  - `ids.c`;
  - `programs.txt` (valorile pe build);
  - tabelele SDK/import (sigdb etc.) și tabelele „Carried” (generatorul original nu e în repo);
  - capturile `swift_guest_catalog_*` și rândurile harvested.
- **Codul Go din plan/disk/cmd** e aproape curat: build-urile apar doar în comentarii. Pinurile stau în date (JSON/TSV/.h/.inc) și în valorile implicite ale scripturilor din `release/`.

Legendă coloane:
- **A/B**: clasa pinului, ca mai sus.
- **Generator**: generatorul existent, pentru rândurile B.
- **Efort**: S (zile), M (1–2 săptămâni), L (mai mult).

## 1. Installer (plan / disk / release)

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 1 | Profiluri de produs `vm-qual-26B131`, `vm-qual-26C62` (id + candidates): `release/host-tools/gg-installer/product-catalog.json:6,17`, citite de `plan/installplan/product.go` | build OS în id | B | niciunul | un singur profil VM, cu candidatul derivat din build-ul IPSW detectat | S |
| 2 | Assembly-uri pe build: `profiles/*-26B131.json` (10 fișiere), `profiles/vm-qual-26C62.json`, `release/profiles/golden-gate-26B131.json`, `release/qemu-boot.json` | build în nume și în câmpul golden | B | niciunul | assembly parametrizat (`golden=detectat`), cu `install_space` calculat | S |
| 3 | Folderele de rânduri `release/inputs/golden/26B131/` (34 de rânduri), `golden/26C62/` (18) și overlay-ul `release/overlays/vm-qual-26C62/` (23) + `vm-qual-26C62.classes.json`. Selecția e făcută în `plan/recipe/rows.go:41-45` (`repoRows(build, golden, overlay)`) | build ca folder; ce rând există e ales de mână | B | parțial: `release/make-on-mac`, `r2-26c62/tools/run-make-on-mac.py`, `plan/job/job.go` (runApple27File) | un pas „derive BUILD” care face toate rândurile golden din IPSW și scrie fișierele de rând automat. Overlay-ul dispare | M |
| 4 | sha256 din fișierele de rând (`<sha> store/...`) și `pins{}` din `release/inputs/*.json` (122 de definiții: 55 ours, 20 made-on-mac etc.) | sha256 al artefactului nostru | A | — | rămân, dar se scriu în ledger-ul rulării, nu de mână în repo | — |
| 5 | Descărcări: `ipsw_27_0`, `installer`, `kdk`, OpenCore, Python, pypi (pins sha + size; `producers/inputs/apple27/apple27.go:157`, `plan/fetch/cache.go:207`) | sha256 + size | A | — | intrarea per build pentru IPSW ar putea veni din catalogul Apple semnat (azi e scrisă de mână) | S |
| 6 | Hartă build→nume: `release/data/names.json` (`macos`: 26B131, 25G342; lipsește 26C62) | build | B | niciunul | citire din `SystemVersion.plist` / BuildManifest al IPSW-ului | S |
| 7 | Valori implicite în tooling:<br>- `release/candidate-cut:202,250-256` (`--assembly mbp92-26B131…`)<br>- `release/patches.py:703` (`TRACKED_SETS golden-gate-26B131`) și `:2411` (`--golden 26B131 --donor 25G342`)<br>- `release/manifest.py:47`<br>- `release/guest-region:204-212` (`--build 26B131`)<br>- `release/latest` | build hard-codat | B | — | build-ul vine dintr-o singură sursă (detectat sau `HAO_GOLDEN_BUILD`) | S |
| 8 | Build gate: `core/producer/buildgate.go:22-60` + `internal/register/register.go:178-179` (`display_state_shim`, `windowserver_filter_shim`). Preflight refuză dacă biblioteca nu conține șirul build-ului | șir de build în dylib | B | — | dispare când #24/#25 derivă pe țintă (gate pe „profil derivat valid”) | S |
| 9 | `proven_on` în 31 de rețete `patches/*/*.patch.json` + poarta de release `plan/schema3/plan.go:271` (cere un record pentru os+donor) | os + donor + digest | A | — | rămâne ca dovadă, dar recordul trebuie scris automat de rularea de calificare VM, nu de mână | M |
| 10 | Familia cache rebuild: `release/cache-rebuild/26B131.json` (source/cache UUID, `space_bytes`, sha pe subcache), `26B131-inputs.json` (2854 de fișiere sha+size), `26B131-guests.txt` (14 cataloage) | build + cache UUID + sha/size | B | parțial (`release/family_store.py` citește; nu am găsit generatorul listei) | generator de listă de intrări din sistemul țintă + `fold-in-<build>` derivat | M |
| 11 | Estimări măsurate pe 26B131: `release/data/space-plan.json`, `image-layers.json`, `build-steps.json` (origin „Apple 26B131”) | build (măsurători) | B | — | recalcul din dimensiunile reale ale IPSW-ului; nu blochează | S |
| 12 | Selecția donorilor Tahoe per golden: rândurile `tahoe_{boot,driverkit,extensions,native,recovery}_donors` din `golden/<BUILD>` | golden build | B | da: `release/unpack/donor-inputs`, `release/host-tools/tahoe-donors/make` (păstrează rădăcina Tahoe doar unde Golden nu are x86_64) | rulat automat pentru golden-ul detectat (azi e rulat manual, cu arbore „dirty”) | S |
| 13 | Donorul fix Tahoe: `release/inputs/25G342/`, `25G332/`, `oclp-hardware/models.json` (`build 25G332`), `profiles/mbp91-selection.json` (25G342), `gg-oclp-select` | build donor | A | — | rămâne (donorul e ales, nu urmează ținta) | — |

## 2. Tabelele runtime (libhao, rt-26c62)

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 14 | `src/mpenum_gen.inc` (2593 de rânduri), `src/archdiff_gen.inc` (42): regenerate din cache-urile 26C62 | LC_UUID x86_64 + offset de descriptor | B | da: `r2-26c62/tools/mpenum_{dump,calc,gen,check}.py`, `archdiff_{dump,gen}.py` (în afara repo-ului) | mutate în repo și rulate pe cache-urile țintă la instalare. Invariant: `mpenum_check` + `tests/host/swift_table_rows.c` | M |
| 15 | `src/frozenstruct_gen.inc` (704): remapat 26B131→26C62 după nume (`tools/remap.py`) | LC_UUID + offset | B | doar remap (`remap.py`, `fields.py`, `drop-changed.py`); generatorul original nu e în repo | generator din `__swift5_types` + interfața @frozen pe țintă | M |
| 16 | `src/swiftwalk_gen.inc`, `src/swiftcall_gen.inc`: export 26B131 (7359475e…, 88df4cd9…) mutat pe UUID-urile 26C62 | UUID-ul cache-ului x86_64 + LC_UUID-urile bibliotecilor | B | doar `swiftwalk_remap.py`, `fields.py` | regenerare după refacerea cryptex-ului 27.3 (singurele care pică încă în `hao_catalog_gate`) | L |
| 17 | `src/swiftguest_gen.inc`, `src/enumabi_gen.inc` (0 rânduri, purtate) | LC_UUID + slice cdhash / cache UUID | B | niciunul („generator is not part of this repository”) | generator sau un contract explicit „gol” | S |
| 18 | `src/regvar_gen.inc` (154), `src/variants_gen.inc` (50) | nume de simbol (cache UUID în antet) | B | da: `regvar_gen.py`, `variants_gen.py` | în repo și rulate pe țintă | S |
| 19 | Tabelele „Carried” `aggspi` (525), `cxxstr` (21), `fmtfamily` (78), `vlist` (20): păstrate pentru că codul x86_64 e identic instrucțiune cu instrucțiune | nume; dovadă pe 26B131 | B | invariant da (`codeid_x86.py`, `abi_footprint.py`); generatorul original nu | generator de clasificare din cod pe țintă sau o poartă automată „cod identic, altfel recalcul” | M |
| 20 | Tabele SDK/import: `sigdb`, `narrowret`, `stackargs`, `varargs`, `intvarargs`, `fmtattr` (importurile 26B131 + SDK 26B118); `gss`, `varcb`, `vecfn`, `vecmeth` (SDK 26B118) | build SDK + recensământul importurilor 26B131 | B | niciunul în repo | recensământul importurilor rulat pe țintă; tabelele SDK rămân legate de SDK (risc mic) | M |
| 21 | `include/hao/gen_stamp.h:25` (`HAO_GEN_OS_BUILD "26C62"`) + `generated.lock` (cache_uuid pe tabel) + mecanismul `.haodefs` (`include/hao/defs.h`, `build=<kern.osversion>`) | build / cache UUID | B | da: `r2-26c62/tools/assemble_runtime.py` | stamp + lock scrise de pasul derive. `.haodefs` devine purtătorul pentru tabelele derivate pe țintă | S |
| 22 | Unități de interfață `/usr/lib/hao/if/<LC_UUID>` (1896 de unități, 50730 de rânduri; `r2-26c62/units-26C62/if`, `tools/hao_ifunit.py`) | numele fișierului = LC_UUID | B | da, ca port: `units_regen.py` (reguli: același cod / aceleași argumente / inert), `resultproof.py`. Generatorul original nu e în repo | port automat pe țintă; rândurile scoase (74) se recalculează cu `resultproof` | L |
| 23 | Contracte de valoare `tools/value-contracts/optional-data-{26A428,26B131,26B131-7c4bc5cb,26B131-b3c88154,26C62}.json` | UUID cache/imagine + regiuni de cod hash-uite | B | da: `r2-26c62/tools/vc_regen.py` (ancore după relații; reface exact 26B131) | în repo; rulat pe țintă, cu `hao_catalog_gate` ca invariant | S |
| 24 | `src/ids.c:69-80`: AuthKit `AKAbsintheSigner`. UUID guest/host + 5 perechi (offset, mărime, sha256 guest, sha256 host) | LC_UUID + offset + sha256 | B | niciunul | localizare după clasă/selector + verificare de formă (prolog, apeluri) | M |
| 25 | `releases/dropped-constraints.txt` (`xpcproxy self <cdhash> <blob sha>` pentru 26B131 și 26C62) | cdhash pe build | B | — (`stub_identity_gate.py` verifică) | cheie pe sha256-ul blob-ului + categorie (blob-ul e identic pe 26B131 și 26C62) | S |
| 26 | `aot-26C62/aot-list.txt` (969 de programe), `absent.txt` | listă de căi pe build | B | parțial: `tools/hao-app-inventory`, `hao-aot-extend` | listă derivată din sistemul țintă (programele x86_64 prezente) | S |
| 27 | Providerul async `libhao_async_contract.dylib`: construit și numit pentru 26B131, sursa nu e aici | build | B | niciunul | sursă + generator, sau lăsat opțional (azi lipsește pe 27.3, fără refuz) | M |

## 3. Payload / rânduri (patches, producers)

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 28 | `patches/system/golden-gate-userspace.patch.json`, 10 operații `dsc.replace` (liniile 346, 381, 415, 462, 485, 513, 530, 654, 862, 1053), ~207 editări `{at, before, after}`:<br>- code-identity-carrier<br>- prespecialization-overrides<br>- legacy-trackpad-v3<br>- core-routine-console-uid<br>- audio-no-console-notification<br>- mps-matrix-initializer<br>- swift-conformance-types<br>- endpoint-security-selectors<br>Nicio intrare pentru 26C62. | sha256-ul subcache-ului 26B131 (1ea9…, 2992…, 6324…, 9774…, fcb3…) + offset absolut | B | parțial: `compat-locators.json` (pattern mascat), `gg_s5_locate.py`, generatorul de prespecializare | fiecare editare exprimată ca localizator (simbol/selector/pattern mascat, „exact o potrivire”), rezolvat pe cache-ul țintă | L |
| 29 | `cryptex/seal/cachefix/data/prespecialization-262FA161….json` (26B131) și `-2FAF0E8B….json` (26C62), plus lista hard-codată din `producers/cryptex/seal/producer.go:50-52`; `r2-metal/prespecialization-26C62-mbp91.json` | UUID-ul cache-ului x86_64 | B | da: `make prespecialization-overrides CACHE_MAIN --overridden LIST` + `cryptex/rebuild/tools/prespecialization-recipe.py` | rulat în pasul seal pe cache-ul țintă; lista Src dispare | S |
| 30 | Guards ControlCenter: `producers/runtime/controlcenter/data/guards.json` (26B131, UUID 885273CF…, original_sha256, adrese) și `guards-48BB29ED….json` (26C62, portat de mână „după cuvintele din jur”). Aleși în `spec.go:68-89` după sha256 | LC_UUID + sha256 + adrese | B | niciunul | localizator: funcțiile de pas `_BentoTransitionCoordinator`, perechile ADRP/ADD, cave-ul din padding. Invariantul există deja în `check()` | M |
| 31 | `producers/runtime/identity/programs.txt` (22 de linii): lista de programe (politică, revizuită) + valorile pe build `=cdhash ~digest %ents !policy` | cdhash + digest pe build | B | niciunul, dar valorile se pot „calcula din input + edit spec” (`programs.go`) | valorile calculate pe țintă. Invariant: load commands diferă doar prin `+LIB`, semnătura se verifică. Lista de căi rămâne de mână (revizuire) | M |
| 32 | `intel/display/windowserver-filter/profiles.h:26-31` (SKYLIGHT/QUARTZCORE_PROFILE pentru 26A428/26B131/26C62), aplicat de `filter_shim.c:93,100` | LC_UUID | B | da, dar în afara R4.1: `r2-metal/producer-r7r4/patches/golden-gate-windowserver-filter/src/derive.py` (după simboluri, verificat pe instrucțiune) | adus în repo și rulat pe țintă; profilul scris ca fișier de date pe care shim-ul îl citește | M |
| 33 | `intel/display/display-state/src/dss_builds.h:7-12` (SKYLIGHT_BUILD/COREDISPLAY_BUILD), aplicat de `dss_shim.c:81` | LC_UUID | B | niciunul (README „Builds”: verificare manuală) | un detector: decoderul citește u8 la 0x20, encoderul omite flag-ul, versiunea 3 a înregistrărilor | M |
| 34 | Cryptex rebuild:<br>- `cryptex/rebuild/features/{fold-in,graphics-in,fold-in-metal27}-26B131.json`<br>- `recipes/replaced-images.tsv` (LC_UUID-uri Apple 26B131)<br>- `providers.txt` (42 de linii) | build + LC_UUID | B | parțial | features fără build în nume; UUID-urile citite din cache-ul țintă | M |
| 35 | dyld `PrebuiltLoaderSet versionHash 0x9593b355` în 5 locuri:<br>- `src/dyld_rebuild/pbl.py:6`<br>- `native/prepare/baselines.cpp:11`<br>- `native/loaders/sets.cpp:10`<br>- `native/programs/inventory.cpp:84`<br>- `tools/loader-generator/generator.cpp:169` | dyld-ul 26B131 | B | — | citit din dyld-ul / cache-ul țintă, cu verificare de layout | S |
| 36 | Rânduri harvested:<br>- `font_registry_golden_gate`, `icon_caches_golden_gate`, `user_template_golden_gate` (lipsesc pe 26C62)<br>- `swift_guest_catalog_*` (12, capturate pe un Mac de test 26B131)<br>- `swift_guest_region_26B131`<br>- `swift_metadata_catalog` | build (captură live) | B | parțial: `release/guest-region` (scrie regiunea); captura cere boot pe un Mac de test | captură automată în VM-ul de calificare sau generare statică | L |
| 37 | Artefactele noastre (`ours` 55) și `release/reproductions.json`, `proof-outputs.json`, `RETENTIE-SHA256.txt` | sha256 A=B | A | — | rămân | — |
| 38 | Live Text: `release/inputs/golden/<BUILD>/live_text_inputs`; `metal/live-text/src/policy.mm`, `input_coherence.mm` (simbolurile e5rt din 26B131) | build | B | da: `r2-26c62/tools/live-text-26c62.py` (în afara repo-ului) | în repo, rulat pe țintă | S |
| 39 | Metal adapter: `metal/adapter/inputs.json` (UUID-ul cache-ului 26B131 + sha256 subcache), `src/shim.c:145,165` (`EXPECTED_OFFSET 0x1a72d8`, „not at the 26B131 offset”), `metal/wrapper/spec/gap-26B131.json` | UUID + sha + offset | A | `make_gap.py` există | A cât timp Metal27 rămâne artefactul nostru tăiat din 26B131. Dacă Metal27 urmează ținta, devine B: se scoate `EXPECTED_OFFSET` (pattern-ul unic ajunge) | S |
| 40 | `metal/shaders/metallib/lib/runtime/compat.c:17-18` (`COMPAT_PLUGIN_UUID`, `COMPAT_LLVM_UUID`, pluginul MTLCompiler 3802 fixat) | LC_UUID donor | A | — | rămâne (componentă OCLP fixată) | — |
| 41 | `intel/shims/corespotlight/component.json` (`target_builds [26A428, 26B131]`); `intel/wifi/io80211/io80211_compat.c:108-127` (hartă de erori per build: 0xe0822410 = 26B131) | listă de build-uri / cod pe build | B | niciunul | condiție pe ivar/selector prezent (constructorul face deja asta), nu pe build; harta de erori citită din tabelul IO80211 țintă | S |

## 4. Recovery

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 42 | `internal/install/recovery/gg-recovery/a0:26-27` (`GOLDEN = inputs/golden/26B131`, `DEFAULT_IMAGE …mbp92-26B131-tested`), `qemu_esp_hao (26B131)`; `src/guest_a0.py` („26B131 tree”) | build hard-codat | B | — | build-ul ca parametru, din detecție | S |
| 43 | `golden_gate_basesystem`, `golden_gate_installer_art` per golden (`plan/job/job.go:364-374`; `rows.go:43`: rândul 26B131 a ascuns rândul 26C62) | folderul golden/<BUILD> | B | da: `runApple27File` (din IPSW), `release/unpack/installer-art` | intră automat în pasul derive (#3); niciun rând de mână | S |
| 44 | `patches/recovery/rec-reinstall.patch.json` (42 de editări pe BaseSystem-ul Tahoe 25G342) | build donor | A | — | rămâne (donor fix) | — |

## 5. Kernel / KC

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 45 | `intel/kernel/fixes/profiles/{26A428,26B131,26C62}/`:<br>- `profile.json`: kernel uuid+sha256, `fixed_beyond_max`, `map_jit_flag` (= „harta vm flags pe UUID-ul de kernel”), `ported_from`<br>- `kc-recipe.json`<br>- `port.json`<br>- `amfi-layout`, `commpage-*-entry`, `endpoint-port-policy`, `sandbox-*-layout` | UUID + sha256 kernel, offseturi | B | da: `intel/kernel/fixes/port_profile.py` (portează de la profilul anterior; `vm_flags()` cu `require_same` + toleranța „+8 uniform”), `kdk_donors.py` | derivare pe BootKC-ul țintă fără profilul anterior ca bază; invarianți semantici în loc de „la fel ca build-ul vechi” | L |
| 46 | `intel/kernel/kc-binder/recipes/{26B131,26C62}.json` (măști, masked_sha256, ținte segment+offset; cheie kernel uuid+sha, `kc_recipe` sha). Selecția e făcută în `src/kcbind.py:190` | UUID + sha256 kernel | B | da:<br>- `src/make_recipe.py` (la release: kernel standalone, clang/objdump)<br>- modul `binder-only` (`producers/efi/opencore/bind.go:28-66`: liniile de cod trebuie să țină), refuzat în previzualizare (`CheckBinding`) | legare fără rețetă: puncte găsite după simbol/pattern în KC, invarianți ca în binder-only, acceptat și în previzualizare | L |
| 47 | Rândurile `darwin27_boot_kc`, `darwin27_kernel`, `kernel_repair_efi`, `kernel_repair_binding`, `intel_commpage_abi` per golden (azi din overlay-ul `vm-qual-26C62`) | build / KC sha | B | da: `kernel-foundation`, `commpage_build.py`, `kc-binder bind/stamp` | produse automat de pasul derive după #45/#46 | S |
| 48 | `commpage_abi.hpp` compilat per kernel (kext-ul refuză alt kernel UUID; `kcbind.CODE_LINES` trebuie să egaleze antetul) | UUID kernel | B | parțial: `kc-binder stamp` scrie tabelul în kext | kext fără UUID compilat; doar tabelul ștampilat + liniile de cod verificate | M |
| 49 | HaoExec `kext/stamp_identity.py` (UUID, adrese de funcții, offseturi citite din KC; reverificate la load) | derivat din KC-ul țintă | A | — (deja dinamic, model de urmat) | — | — |
| 50 | `kdk` (KDK 25G342), `tahoe_kc_builder`, `tahoe_kmutil` | sha256 descărcare/donor | A | — | rămân | — |

## 6. Altele

| # | Pin (ce, unde) | Cheie | A/B | Generator existent | Ce lipsește | Efort |
|---|---|---|---|---|---|---|
| 51 | `r2-metal`: `s5-avc-b131.json`, `s5-avc-c62.json`, `precheck-26c62.json`, `overridden-oclp300-mbp91-26C62.txt` | adrese / UUID pe build | B | da: `cryptex/rebuild/stages/mbp91/gg_s5_locate.py --show` (găsește după ce sunt, refuză altfel) | rulate în pipeline, nu păstrate ca fișiere | S |
| 52 | `release/live-swaps.tsv` (sha256-urile fișierelor schimbate pe laptop) | sha256 | A | — | rămâne (jurnal) | — |
| 53 | `cryptex/seal/cachefix/data/compat-locators.json` (pattern mascat + offset), `model-gates.json` (căi + căutare de șir) | pattern / cale | B | deja dinamice (model de urmat) | nimic; păstrate ca model pentru #28 | — |
| 54 | `metal/adapter/make.py:205` (`-DMETAL27_UUID` derivat la build din bundle) | UUID derivat | B | deja derivat | nimic | — |

Numărătoare: A = #4, 5, 9, 13, 37, 39, 40, 44, 49, 50, 52 (11; #39 în starea de azi). B = 43, dintre care #53 și #54 sunt deja rezolvate (41 de lucrat).

## Simulare macOS următor

Scopul: pipeline-ul rulat pe 27.2.1 (26B131) și pe 27.3 (26C62) să nu adauge niciun fișier de date scris de mână pe build. Ce trebuie:

1. **O singură intrare.** IPSW-ul (pin A din catalogul Apple) și hardware-ul. Build-ul, versiunea și numele se citesc din BuildManifest/SystemVersion (#6, #7, #42). Assembly-urile și profilurile de produs sunt parametrizate (#1, #2).
2. **Pasul „derive BUILD”, pe țintă.** Rulează toate generatoarele pe fișierele Apple ale build-ului:
   - KC și kernel: profilul (#45), legarea kc-binder fără rețetă (#46), rândurile de kernel (#47, #48);
   - shim-uri: `derive.py` pentru `profiles.h` (#32), detectorul DSS (#33), localizatorul de guards (#30), `ids.c` (#24), Live Text (#38), donori (#12);
   - payload: prespecializarea (#29), `dsc.replace` ca localizatori (#28), versionHash dyld (#35), familia cache rebuild (#10, #34), valorile din `programs.txt` (#31);
   - runtime: mpenum/archdiff/frozenstruct/regvar/variants (#14, #15, #18), unitățile (#22), contractele (#23), `dropped-constraints` (#25), lista AOT (#26).

   Ieșirea merge într-un folder de date derivate, adresat după conținut, nu în repo. `gen_stamp`/lock/`.haodefs` sunt scrise de pas (#21).
3. **Invariant semantic pe fiecare generator.** Exact o potrivire, forma instrucțiunii, ținta fiecărui câmp relativ, round-trip (de exemplu `mpenum_check`, `hao_catalog_gate`, `check()` din guards, faptele de cod din binder-only). Orice abatere oprește rularea, cu numele punctului.
4. **Testul de acceptare.** Generatorul rulat pe 26B131 trebuie să reproducă byte cu byte fișierele de mână 26B131 de azi. Rulat pe 26C62, trebuie să reproducă fișierele 26C62 (guards-48BB…, `prespecialization-2FAF…`, `recipes/26C62.json`, `profiles/26C62`, liniile 26C62 din `profiles.h`/`dss_builds.h`, `optional-data-26C62`, `mpenum`/`archdiff` 26C62). Abia după aceea fișierele de mână se șterg.
5. **Pinurile A se scriu automat.** sha256 al fiecărui artefact produs merge în ledger-ul rulării (#4, #37), nu de mână în `golden/<BUILD>`. Recordul `proven_on` / calificarea VM se scrie automat de rularea de calificare (#9).

**Ce blochează azi** (pe 27.3 ar trebui adăugate fișiere de mână):

- **Fără generator:** #28 (nicio intrare 26C62 în `dsc.replace`), #30, #33, #24, #31, #36 (rândurile harvested lipsesc pe 26C62), #16 (swiftwalk/swiftcall așteaptă cryptex-ul), #17, #19, #20, #27.
- **Generator există, dar e portare de la build-ul anterior sau doar la release:** #45, #46 (binder-only refuzat în previzualizare), #22, #15.
- **Generator există, dar în afara repo-ului sau nerulat automat:** #14, #18, #23, #29, #32 (`derive.py` doar în `r2-metal`), #38, #12, #51.
- **Structurale, simple:** #1, #2, #3, #7, #8, #42, #43 (folderele `golden/<BUILD>`, overlay-ul și valorile implicite 26B131).

## Țintă finală pentru tabelele ABI ale runtime-ului: derivarea la bind în libhao (zero tabele)

Adăugat de INSTALLER (22.12, E7 run-15), la cererea coordonatorului.

- **Treapta 1 (acum):** `xres_gen.inc`, rezultate indirecte (x8 pe arm64, rdi ascuns pe x86_64).
  - Generatorul `tools/xres_gen.py` din repo-ul runtime citește cache-urile arm64e și x86_64 ale țintei, după nume de simbol și după cod.
  - Nu se leagă de UUID sau de sha.
  - release-cut trebuie să-l ruleze din nou și să refuze dacă `.inc` diferă.
- **Treapta 2:** același generator rulat de installer pe macOS-ul țintă, la instalare, pentru toate tabelele „din cache-uri” (aggspi, narrowret, stackargs, mpenum, archdiff, xres).
- **Treapta 3 (ținta):** libhao derivă la bind, din codul celor două felii, pentru fiecare import pe care nimic nu-l tipizează:
  - intrarea arm64 citește x8 → kind R;
  - extinderea rezultatelor înguste;
  - amprenta argumentelor pe stivă.
  - Cost estimat:
    - un decodor arm64 minimal (~300–500 linii C, doar clasele de instrucțiuni din prolog);
    - același lucru pe x86_64 (există deja un decodor x86 în jit.c);
    - un cache al planului per imagine, ca să nu se decodeze la fiecare pornire.
  - Efort: L (2–4 zile de lucru și teste).
  - Risc: un timp de bind mai lung la primul apel al fiecărui import netipizat. Se plătește doar pentru importurile UNKNOWN.
