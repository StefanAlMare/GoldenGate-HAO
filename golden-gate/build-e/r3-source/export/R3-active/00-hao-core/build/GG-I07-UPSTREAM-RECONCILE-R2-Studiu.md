# GG-I07-UPSTREAM-RECONCILE-R2 · Studiu R3 (actualizare upstream HAO)

07.12.2026 · scris de Claude · **nimic nu a fost instalat sau rulat pe MacBook pentru acest studiu**.

Convenții: **DOVEDIT** = citit din sursă/diff/fișier, cu locul numit. **DEDUS** = concluzie din sursă, nedemonstrată pe țintă. **DE VERIFICAT ÎN PREFLIGHT** = se poate afla doar pe MacBook.

## 0. Decizia proprietarului (07.12)

- **R3** = exclusiv actualizarea upstream HAO: `lythka/hao-runtime@e0422273b6c78d35b065c903c2342cb3205b5286`, patcher asociat `lythka/hao-patcher@eb2beab7d468c1d9b96c7e028fb09da503cbbec5`. Nicio reparație Golden Gate nouă.
- **R4** = doar reparațiile care își dovedesc necesitatea pe noua bază.
- Rollback: **90FEAB55**, apoi **BE08ECE5**. EFI, OCLP, PSP, macOS neatinse. Cryptex nu se regenerează.

## 1. Ce aduce upstream f3abab48 → e0422273 (DOVEDIT, `git diff`)

106 commituri (02.12 → 06.12), 108 fișiere, +7.913 / −409. Pe teme:

| Temă | Fișiere | Efect pe MacBook |
|---|---|---|
| JIT: registrele oaspetelui ținute în registre gazdă în bloc, apeluri fuzionate spre stub-urile de import, cache pentru dispatch indirect, blocuri AOT ordonate în adâncime | `jit.c` (+1.159), `bridge_x86_64.S`, `include/hao/runtime.h` | performanță; schimbă layout-ul `hao_cpu`/`hao_thread` (intern libhao) |
| Funcții „leaf” ale oaspetelui chemate de codul nativ, rulate fără callback | `leaf.c` (nou), `runtime.c` | performanță; comutator de diagnostic `hao_no_leaf=1` (boot-arg) |
| Swift: planuri de parcurgere a valorilor per tip, enum-uri, Optional persistent, existențiale | `swiftvalue/*`, `swiftvalue.c`, `swiftobjects.c`, `swiftcc.c` | performanță + corectitudine Swift (Control Center, bară) |
| **Metadate Swift precompilate** din regiunea familiei de cache | `swmd*.c/h` (nou), `main.c` +1 linie (`hao_swmd_graph_start`) | **inactiv la noi** (vezi §3.4) |
| **Format AOT v8 → v10** (+ AOT mapat v9 acum și în build-ul normal) | `include/hao/aot.h`, `aot_policy.c`, `tools/hao-install.py` | cache-urile v8 devin invalide (vezi §3.3) |
| Semnale / stiva de eroare, contoare de metadate (`HAO_METADATA_COUNT`) | `signals.c`, `metacount.c` | diagnostic |

**Neschimbate între f3abab48 și e0422273 (DOVEDIT, `git diff --stat` gol):** `interpose.c`, `aggspi_gen.inc`, `libval.c`, `guest_sig.c`, `trust.c`, `spawn_pref.c`, `ifunit.c`, `defs.c`, `process_identity.c`, `native_bundle_identity.c`, `oslog.c`, `src/front/` (cli.c, stub.c), `kext/` (HaoExec), `contract.json` (interfața v2), `include/hao/identity.h`, `native_bundle.h`, `execfd.h`.

## 2. Discrepanța 980aaf25 ↔ e0422273 (de știut)

Patcher-ul eb2beab7 („Pin runtime 980aaf25 for family 3DB88B9F”) fixează runtime-ul **980aaf25**, care **nu există** în depozitul public hao-runtime (`git cat-file` eșuează după fetch complet). Mesajul lui („guest metadata only from the family region, without the later admission passes”) corespunde exact ultimului commit public e0422273 („Read prebuilt guest metadata only from the cache family region”, 07.12 01:00 −05). **DEDUS:** e0422273 e varianta publicată a lui 980aaf25. R3 se construiește din **e0422273**, cum a cerut proprietarul. libhao-ul upstream pentru 3DB88B9F (F7E4100D, sha256 4f11a393…, 4.822.352 B) **nu se importă**: e parte din payload-ul familiei.

## 3. Reconcilierea GG-I07: ansamblul runtime

| Componentă | Acum (90FEAB55) | În R3 | Motiv |
|---|---|---|---|
| `/usr/lib/hao/libhao.dylib` | dc4bd934 = f3abab48 + 3 reparații locale | **build curat e0422273** (privat, apoi GG-I07) | singura componentă a cărei sursă s-a schimbat |
| `/usr/libexec/hao` | d838eee0 | **neschimbat** | `src/front/cli.c` neschimbat; importă doar `hao_cli_main`, exportat și în e0422273 |
| `libhao_identity.dylib` | 0c8c395f | **neschimbat** (cu excepția din §5) | sursele upstream ale identității sunt identice; contractul cu libhao e neschimbat |
| `libhao_swift_compat.dylib` | 33.648 B | **neschimbat** | `swift_compat.swift` neschimbat |
| stub-uri `hao-stub` în programe, `stub-identities`, `trusted-cdhashes` | instalate | **neschimbate, fără re-embedding** | `stub.c` neschimbat; importă doar `hao_self_main`, exportat și în e0422273 |
| `if/` (9 fișiere) | B + C | **neschimbat** | interfața v2 și `ifunit.c` neschimbate |
| `definitions/26B131-1.haodefs` (Data) | activ, neverificat | **neschimbat** | `defs.c` neschimbat; se verifică după boot (`hao --defs-check`) |
| `aot/` | gol | gol; inventar + regenerare doar dacă există cache-uri vechi | §3.3 |
| Module hardware (Kepler FB K1c 5010f742, `libmetal-framebuffer` 50d01dad, Ingress 85bc6972, `libGGMetalABI` din Cryptex) | active | **constante** | nu folosesc structuri interne HAO: sursele Kepler (`Encoder.m`, `KeplerHAO.m`) nu includ `hao/runtime.h` și nu ating `hao_cpu`/`hao_thread`, doar `dlopen`/`dlsym` de sistem |
| Kernel/KC, HaoExec 0.3.0, EFI, OCLP, PSP, Cryptex, dyld cache 262FA161 | — | **neatinse** | `kext/` neschimbat |

### 3.1 Contractul libhao ↔ libhao_identity (DOVEDIT, `Makefile:94-117`)
libhao **nu** se leagă de identitate. Identitatea cere doar `_hao_cli_routed_start_version` (slab, `-Wl,-U`), care rămâne `1` în `main.c:889`. Antetele comune (`identity.h`, `native_bundle.h`, `execfd.h`) sunt neschimbate. Deci 0c8c395f e compatibil binar cu libhao e0422273.

### 3.2 Layout-ul intern `hao_cpu`/`hao_thread` s-a schimbat
`runtime.h`: `jit_jc` crește, apar `leaf_cpu`, `leaf_busy`, `eh_direct`. AOT v10 leagă codul generat de noul layout. Nicio componentă GG din afara libhao nu citește aceste structuri (verificat pentru Kepler; identitatea nu include `runtime.h`). **Fără risc pentru modulele noastre.**

### 3.3 AOT v10 (DOVEDIT, `aot.h:55-60`, `hao-install.py:599-680`)
- Orice cache AOT e legat de LC_UUID-ul libhao care l-a generat. Schimbarea libhao invalidează **toate** cache-urile, indiferent de format; v8 e refuzat oricum.
- Locuri: `/usr/lib/hao/aot` (gol în 90FEAB55), `/private/var/db/hao`, directorul utilizatorului. **DE VERIFICAT ÎN PREFLIGHT:** inventarul `.aot`, `.aot9`, `.swmd`, `.region`.
- La apply: cache-urile vechi se mută în chitanța tranzacției (nu se șterg). După stabilizare, se regenerează cu `hao --aot` **doar** pentru programele care aveau cache. Dacă nu era niciunul, nu e nimic de regenerat (se consemnează).
- AOT mapat v9 rulează acum și în build-ul normal, dar doar din `*.aot9` din `/usr/lib/hao/aot`. Nu avem niciunul, deci rămâne inactiv.

### 3.4 Metadatele Swift precompilate rămân inactive (DOVEDIT, `swmd_graph_runtime.inc:493-660`)
Se activează doar dacă lângă fișierul cache-ului (`/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/` sau `/System/Library/dyld/`) există `hao-cache-provider` (root, 48 B, magic `HAOCACHE`, UUID = cache-ul încărcat) **și** cache-ul are un provider v2 cu regiune. Fără ele, runtime-ul scrie „swmd region: no family sidecar” și folosește construcția obișnuită (fail-closed). Cache-ul nostru 262FA161 nu are acest fișier (DE VERIFICAT ÎN PREFLIGHT). **Preflight-ul refuză** dacă găsește un `hao-cache-provider`, un `*.region` sau un `*.swmd`. Nu activăm nimic experimental.

### 3.5 Familia 3DB88B9F nu se importă
Nu se iau cache-ul, cele 1.892 de unități `if/`, cataloagele ControlCenter/MenuBarAgent, regiunea sau sidecar-ul. Din upstream se ia doar sursa e0422273, compilată local.

## 4. Reparațiile locale din runtime: niciuna nu e înlocuită de upstream

Verificat prin căutare în e0422273 și prin `git apply --check` pe e0422273:

| Reparație în libhao dc4bd934 | Echivalent upstream în e0422273? | Se aplică pe e0422273? | Ce pierde R3 |
|---|---|---|---|
| GG-CORE-XCRUN-MAIN r1 (`runtime.c` bundle_sym) | **Nu** (nicio mențiune `xcrun_main`) | da, offset 261 | xcrun prin HAO (ISS-019) |
| GG-CORE-DYLD-IMAGE-VERSIONS r2 (`interpose.c`) | **Nu** (`interpose.c` neschimbat) | da | xcrun / `dyld_get_image_versions` (ISS-019) |
| GG-CORE-ROUTED-DYLD r1, jumătatea din libhao (`main.c`) | **Nu** | da, offset 1 | ld + libLTO în buclă (ISS-001), SwiftPM (ISS-011) |

Candidații neinstalați, pentru R4:

| Candidat | Situația upstream | Pe e0422273 |
|---|---|---|
| MODA-R2 (ROUTED-DYLD r2) | lipsește | patch-ul R2 e în format cu context la linia 1, deci nu intră cu `git apply` peste R1. Trebuie reformatat (ADAPT mecanic) |
| AGGSPI-ORDER r1 (Partajează) | rândul `_SFProcessCanShareURL` e **tot greșit** (`aggspi_gen.inc:363`, identic) | se aplică |
| UNRESOLVED-DATA r1 (nsurlsessiond) | `lazy_bind`/`unresolved_trap` neschimbate | de reverificat în R4 |
| SPAWN-ARMPREF r1 (python3) | `spawn_pref.c` neschimbat | se aplică (offset 261) |

ISS-018 (bara lentă) era deja rezolvat upstream din f3abab48.

## 5. Compatibilitatea cu fundația E: compatibilă, cu o singură nepotrivire de contract

**Nu am găsit nicio incompatibilitate de ABI sau de format** între libhao e0422273 curat și fundația E (kernel, HaoExec, identitate, stub-uri, `if/`, module hardware, cache 262FA161).

**Nepotrivirea (DOVEDIT, `GG-MODA-R1.patch`):** GG-CORE-ROUTED-DYLD r1 are două jumătăți. Cea din identitate (0c8c395f, `process_identity.c`) pune `HAO_ROUTED_DYLD_<n>=DYLD_…` în mediul exec-ului rutat. Cea din libhao (`main.c` `routed_dyld_restore`) le scoate din mediu și le redă. Cu libhao curat, jumătatea din identitate rămâne **fără pereche**:
- variabilele `HAO_ROUTED_DYLD_<n>` ajung **vizibile** în mediul programelor ARM lansate prin exec rutat dintr-un părinte tradus care avea `DYLD_*`, iar copiii lor le moștenesc. Nimic nu se încarcă din ele și DYLD nu se reface, deci nu e o breșă. E însă o scurgere de mediu, care pe A-SEC apare ca „purtator=VIZIBIL” (confirmat de firul MODA, 07.12);
- `DYLD_*` nu se mai redau, deci bucla ld/LTO (ISS-001) revine. Comportamentul e **mai strict** decât nativul, nu mai permisiv. **Poarta de securitate nu e afectată** (nu e o regresie a politicii de execuție).

Alternativa minimă e în cardul de decizie (§9).

**Riscul pentru R4:** fără XCRUN-MAIN, DYLD-IMAGE-VERSIONS și ROUTED-DYLD, `xcrun`, ld/LTO și SwiftPM pe MacBook pot regresa. Compilările pentru R4 trebuie să folosească drumul direct la clang, nu `xcrun`. Dacă nici așa nu merg, se compilează pornind din 90FEAB55: `~/Developer` e pe Data, deci e comun ambelor snapshoturi.

## 6. Plan R3: un singur preflight și un singur apply

1. **Build privat** pe MacBook, în `~/Developer/GG-R3-UPSTREAM/` (nu instalează nimic). Sursa e0422273 e copiată de pe iMac, verificată după hash-ul arborelui git. Se compilează `libhao.dylib` (și, doar pentru comparație, `hao` și `hao-stub`) cu aceleași flaguri și același clang ca la dc4bd934. Cu fișierele noi (`jit.c`, `swmd*`) durează probabil ~70–90 min. Rulează testele host rapide (`test_identity`, `test_swmd_*`). Nu pornește dacă rulează NSURL-R2d, PYSPAWN-R2 sau o compilare lungă.
2. **Preflight unic** (doar citire, mecanismul GG-SNAPSHOT-R1/R2, cu un singur modul):
   - starea vie = 90FEAB55 (libhao dc4bd934, identitate 0c8c395f, `hao` d838eee0, Ingress 85bc6972, K1c 5010f742, `if/` 9 fișiere, EFI/OCLP/PSP);
   - candidatul are LC_UUID nou, `otool -L` identic cu dc4bd934, exporturile `hao_cli_main`/`hao_self_main`/`hao_cli_routed_start_version` prezente, `codesign --verify`;
   - absența `hao-cache-provider`, `*.region`, `*.swmd`, `*.aot9`; inventarul `.aot`;
   - procesele de probă oprite.
3. **Apply** cu tokenul aprobat: înlocuire atomică a unui singur fișier (`libhao.dylib`) + mutarea cache-urilor AOT vechi în chitanță + updatePreboot + bless snapshot nou.
4. **Rollback:** `--rollback` la 90FEAB55 (apoi BE08ECE5), cu aceeași chitanță.

## 7. Evaluarea fizică R3 (probele existente, fără instrumente noi)

**Faza A, prima pornire:** timpul până la login, încărcarea CPU, primele 10 minute, AOT/metadate („swmd region: no family sidecar” e așteptat). **Faza B, după stabilizare:** a doua pornire + 10 minute în repaus. Performanța se judecă doar în faza B.

| Zonă | Probă existentă |
|---|---|
| Control Center, slidere, overlay FN | GG-SNAPSHOT-R1-Dupa-Reluare (CC, FN) |
| Orientarea icoanelor baterie/sunet | GG-ORIENT-R1-Proba |
| WeatherMenu, Vremea, fundal, ambele hărți | Dupa-Reluare (WeatherMenu, Vremea) + pașii K1e/P11 |
| Dock, biluțe, Cmd+Tab | criteriul DOCK-R7: 5 lansări fără killall, la două porniri |
| Safari Configurări | Safari-Crash (GG-SAFARI-R1) |
| FaceTime, Photo Booth, WindowServer | GG-FACETIME-R1-Crash + recensământ WindowServer |
| Partajează | Share-R1/R2 (sharingd) |
| Xcode, CLT, SwiftPM, LTO | GG-BUILD-Regresie-HAO-R1, SwiftPM-Build-Test-R2, Dupa pas 2 (LTO arm64) |
| Wi-Fi auto-join și wake | observația lui owner + jurnalul airportd |
| Crash-uri, refuzuri HAO | GG-SNAPSHOT-R1-Crashuri |
| **Poarta de securitate** | GG-SNAP-A-SEC (oracol nativ): nicio regresie V1–V5 spre „mai permisiv” |

`python3` nu pornește sub HAO pe MacBook, deci probele rămân în shell/perl/plutil.

## 8. Clasificarea patch-urilor după R3 (prognoză, de confirmat prin probe diferențiale)

| Patch | Prognoză | Proba care decide |
|---|---|---|
| XCRUN-MAIN r1 | RETAIN | `xcrun --show-sdk-path` sub R3 |
| DYLD-IMAGE-VERSIONS r2 | RETAIN | xcrun + matricea XCRUN |
| ROUTED-DYLD r1 (+ r2 MODA) | RETAIN → ADAPT (port pe e0422273) | LTO arm64 + A-SEC |
| AGGSPI-ORDER r1 | RETAIN (rândul e tot greșit upstream) | Share-R1 |
| UNRESOLVED-DATA r1, SPAWN-ARMPREF r1 | rămân candidați (R2d / PYSPAWN-R2) | probele lor |
| IF-SWIFTUI-CC r1 (unități CC) | **de testat**: posibil UPSTREAM_RESOLVED (upstream a lucrat intens pe valorile Swift/Optional pentru Control Center) | CC fără unitățile B, în probă privată |
| IF-WEATHERKIT-STACKPACK r1 | RETAIN probabil (stackpack neschimbat) | WeatherMenu/Vremea |
| IF-MENUBARAGENT, IF-XCODEBUILD | se reevaluează | OSD-R3 / R46 |
| HAO-DEFINITIONS r2 | de verificat | `hao --defs-check` |
| Garda Metal r3, activarea Kepler (identitate) | RETAIN (în afara libhao) | Dock / Safari / icoane |
| Kepler FB K1c, lowerer, Ingress, K1e, WSG r2, G5 | RETAIN / candidați neschimbați | probele lor |
| TOOLCHAIN-DATA r1 | RETAIN, depinde de XCRUN | ⌘B Xcode |

Regula: o problemă nu se trece la UPSTREAM_RESOLVED cât timp depinde de un patch local încă activ.

## 9. Decizie cerută lui owner

Ce facem cu jumătatea ROUTED-DYLD din identitate (§5):
- **(1, recomandat) Identitatea 0c8c395f rămâne constantă.** R3 rămâne pur upstream (un singur fișier schimbat). Efectele (variabile text inerte, LTO/xcrun regresează) sunt consemnate și devin dovezi pentru R4.
- (2) Identitatea fără modulul A: **5280938b** (preimaginea lui 0c8c395f din tranzacția SNAPSHOT-R1, deja instalată și folosită înainte de 90FEAB55: garda Metal r3 + activarea Kepler, fără ROUTED-DYLD). Perechea e consecventă și nu cere o compilare nouă, dar R3 schimbă două fișiere. Binarul trebuie recuperat bit cu bit din chitanța SNAPSHOT-R1 sau din BE08ECE5.
- (3) Cele trei reparații locale portate pe e0422273 (se aplică curat). Fără regresie de toolchain, dar R3 nu mai e upstream curat.

## 10. Surse

- Clone: `github.com/lythka/hao-runtime` (e0422273, f3abab48), `github.com/lythka/hao-patcher` (eb2beab7).
- Local: `GG-SWIFT-CC-R5/GG-RECON-R1/gg-local-on-f3abab48.diff`, `GG-SWIFT-CC-R5/GG-MODA-R1.patch`, `GG-MODA-R2/GG-MODA-R2.patch`, `GG-PYSPAWN-R1/GG-SPAWN-ARMPREF-R1.patch`, `GG-PATCH-REGISTRY-R1/*`, iMac `~/Desktop/Golden/GG-METAL-KEPLER-R1-Candidat/kepler/`.
