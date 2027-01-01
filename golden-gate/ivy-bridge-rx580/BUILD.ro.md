# Refacerea surselor

[English](BUILD.md) · [Reparații](REPAIRS.ro.md) · [EFI](EFI/README.md) · [Drepturi](RIGHTS.md)

**Secțiunile 1–4 privesc 27.3. Pentru 27.3.1, mergeți la [secțiunea 5](#27-3-1).**

**De aici rezultă sursele și componentele, nu un sistem care pornește.** Pentru un sistem mai sunt necesare Golden Gate 27.3 și Tahoe 26.7.5 de la Apple, un Kernel Debug Kit, OpenCore Legacy Patcher și installerul, care nu este publicat. Pentru drumul general, porniți de la [HAO](https://github.com/lythka/hao).

| Patch | Pornește de la | Conține |
|---|---|---|
| `01-kernel-foundation-haoexec.patch` | hao `63b057bd` | IntelCommpage 0.2.1, HaoExec 0.4.0, generatorul celor cinci patch-uri OpenCore |
| `02-metal-framebuffer.patch` | hao `63b057bd` | Biblioteca Metal pentru drivere AMD mai vechi |
| `03-cryptex-cachefix-lifs.patch` | hao `63b057bd` | Modificările din cache, adaptorul de montare |
| `04-hao-runtime.patch` | hao-runtime `d25585f7` | Runtime-ul acestui calculator, cu reparațiile noastre anterioare |

## 1. Sursele

Porniți din rădăcina depozitului.

```sh
set -eu
HERE="$PWD/golden-gate/ivy-bridge-rx580"
(cd "$HERE" && shasum -a 256 -c SHA256SUMS)
LAB=$(mktemp -d "${TMPDIR:-/tmp}/gg-ivy.XXXXXXXX")
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git checkout -q --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
for p in 01-kernel-foundation-haoexec 02-metal-framebuffer 03-cryptex-cachefix-lifs; do
  git apply --index "$HERE/sources/$p.patch"
done
test "$(git write-tree)" = 119c4feda55f6b6f7ae4df2d94c0697880c7f677
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git checkout -q --detach d25585f7d4ad1215953fc0ee2fe9876c339e5944
git apply --index "$HERE/sources/04-hao-runtime.patch"
test "$(git write-tree)" = 8727e68179ffb261eca3772751b48c4d4870f2e2
```

## 2. Probe care nu cer un Mac

Folosiți Python 3.13 sau mai nou și Go 1.27.

```sh
cd "$LAB/hao"
python3 -B intel/kernel/foundation/tests/test_general.py
python3 -B intel/kernel/kc-binder/tests/test_facts.py
python3 -B intel/kernel/kc-binder/tests/test_kcbind.py
go vet ./producers/cryptex/seal/cachefix
go test -count=1 -v ./producers/cryptex/seal/cachefix
GOOS=darwin GOARCH=amd64 go build -mod=readonly -trimpath -buildvcs=false ./producers/cryptex/seal/cachefix
```

Au trecut pe Linux, exact pe arborii de mai sus. Probele care cer fișiere Apple se sar singure. Programul Go se compilează și pentru macOS pe Intel.

## 3. Recompilare pe un Mac Intel

**6/6 amprente identice pentru executabile.** Verificarea din 28 decembrie a folosit Xcode 26.6 (17F113), Python 3.14.11 și Go 1.27.4. La Python au trecut 28 de teste și 6 au fost omise. În Go au trecut 15 teste principale și 4 au fost omise. Verificarea go vet și compilarea darwin/amd64 au trecut. [Identități și limite](VERIFICATION.json)

Continuați în același terminal, în directorul temporar `$LAB` de la pasul 1. Folosiți reviziile fixate în HAO. Compilarea locală a folosit subseturile de antete corespunzătoare, inclusiv `Headers/mach-o/nlist.h` din MacKernelSDK. Comenzile de mai jos aduc submodulele complete. Adaptorul de montare se reproduce doar pentru comparație istorică. **Nu îl instalați.**

```bash
cd "$LAB/hao-runtime"
make -j4 all
cd "$LAB/hao"
git submodule update --init -- third_party/xnu third_party/Lilu third_party/MacKernelSDK
sh intel/shims/lifs-compat/build "$LAB/liblifs_compat.dylib"
/bin/bash runtime/kext/build.sh "$LAB/kext"
python3.14 intel/kernel/foundation/commpage_build.py \
  --donor-source "$PWD/third_party/xnu" --lilu "$PWD/third_party/Lilu" \
  --sdk "$PWD/third_party/MacKernelSDK" --out "$LAB/commpage"
```

### Compilarea separată a bibliotecii de sistem

Proba completă pentru framebuffer s-a oprit deoarece pe acest Mac lipsea componenta opțională Metal Toolchain. Comenzile reproduc partea pentru biblioteca de sistem din `metal/shims/metal-framebuffer/metal-framebuffer`, cu aceleași opțiuni și aceeași ordine la legare. Nu compilează shaderele de test și nu verifică placa video.

```bash
cd "$LAB/hao"
/bin/bash -s -- "$LAB/fb" <<'SYSTEM_LIBRARY'
#!/bin/bash
set -eu
src="$PWD/metal/shims/metal-framebuffer/src"
outdir="${1:?new output directory required}"
mkdir "$outdir"
flags=(-arch x86_64 -mmacosx-version-min=26.0 -O2)
warn=(-Wall -Wextra -Werror -Wno-deprecated-declarations)
system=("${flags[@]}" -fobjc-arc "${warn[@]}" -DFB_SYSTEM=1)
objs=()
for name in encoder gate coherence legacy; do
    obj="$outdir/$name.o"
    if [ "$name" = encoder ]; then obj="$outdir/system.o"; fi
    xcrun clang "${system[@]}" -c "$src/$name.m" -o "$obj"
    objs+=("$obj")
done
for name in WeatherASTC TexGuard DSGuard CpuGuard; do
    xcrun clang "${flags[@]}" -fno-objc-arc "${warn[@]}" -Wno-unused-parameter \
      -Wno-unguarded-availability-new -I "$src/legacy" \
      -c "$src/legacy/$name.m" -o "$outdir/$name.o"
    objs+=("$outdir/$name.o")
done
xcrun clang++ -std=c++17 "${system[@]}" -dynamiclib -framework Foundation \
    -framework Metal -install_name /usr/lib/hao/libmetal-framebuffer.dylib \
    "${objs[@]}" "$src/frontend.mm" "$src/lower.cpp" -o "$outdir/libmetal-framebuffer.dylib"
codesign -s - "$outdir/libmetal-framebuffer.dylib"
shasum -a 256 "$outdir/libmetal-framebuffer.dylib"
SYSTEM_LIBRARY
```

### Compararea cu fișierele înregistrate pe ASUS

Pentru o comparație octet cu octet folosiți aceleași versiuni ale uneltelor. O amprentă diferită cere verificare. Comparația acoperă executabilele celor două extensii de nucleu și patru biblioteci. Sunt excluse metadatele pachetelor, restul cache-ului și imaginea completă a sistemului.

```sh
(cd "$LAB" && shasum -a 256 -c - <<'MATCH'
199941e6a6fae719e4c5818b1cabe9a66c4d1a34303649107443c70a0d15263e  kext/HaoExec.kext/Contents/MacOS/HaoExec
0fd5f4aad7c7b1b3787daf024ce915a279cdc2ec5d72036cb7f0d59e550b94fd  commpage/IntelCommpage.kext/Contents/MacOS/IntelCommpage
6955721391bf94a630e6717857419194fb519419b9d2aa86fed505a741533a3e  fb/libmetal-framebuffer.dylib
0ea5e248694ca79bdc1cacbaf61eacb895713f450cb2dcd5f19d2fa06dafb201  hao-runtime/build/libhao.dylib
63d9a4e5c738f3b83223d15d58427151f922d1a72c296413fc8af452e865cba9  hao-runtime/build/libhao_identity.dylib
98020db87f61bf82226db980222c5ae906064a9bdcf2171541b17358803533f0  liblifs_compat.dylib
MATCH
)
```

### Compilarea opțională a shaderelor cu Metal Toolchain

```sh
cd "$LAB/hao"
python3.14 -I metal/shims/metal-framebuffer/metal-framebuffer build "$LAB/metal-framebuffer"
```

## 4. Limite

- Extensiile de nucleu și patch-urile 1–5 nu conțin nicio valoare legată de un anumit nucleu. Tabelele generate ale runtime-ului identifică bibliotecile din macOS 27.3 după UUID și se refac pentru altă versiune.
- Din `sources/01` lipsește rețeta mai veche, legată de 27.3. README-ul din `kc-binder` încă o pomenește.
- Rezultatul fizic privește acest ASUS cu 26C62. Recompilarea pe un alt Mac nu a inclus instalarea.
- Recuperarea completă rămâne neprobată. Păstrați o cale independentă de pornire și o copie completă. Restaurarea EFI nu readuce runtime-ul sau Cryptex-ul anterior.

<a name="27-3-1"></a>

## 5. Sursele pentru 27.3.1

Utilitarele HAO din aceste patch-uri pregătesc fișierele runtime-ului și verifică tabelele de traducere în raport cu memoria cache partajată. Aplicația privată Installer & Upgrader, fluxul de lucru USB și codul de migrare a datelor sunt excluse.

Patch-ul 01 rămâne același. Cele trei din `sources/27.3.1` pornesc de la aceleași commituri publice și **înlocuiesc** 02, 03 și 04. Nu aplicați ambele seturi.

| Patch | Conține |
|---|---|
| `27.3.1/02-metal-framebuffer.patch` | Biblioteca Metal și cele două piese care o încarcă, cu reparația PC-7 |
| `27.3.1/03-cryptex-cachefix-shims.patch` | Toate modificările din cache-ul comun, bibliotecile lor mici, noul adaptor de montare și codul care calculează tabelele HAO |
| `27.3.1/04-hao-runtime.patch` | Runtime-ul, cu PC-9 și PC-10 |

Din rădăcina depozitului, într-un shell nou:

```sh
set -eu
HERE="$PWD/golden-gate/ivy-bridge-rx580"
(cd "$HERE" && shasum -a 256 -c SHA256SUMS)
LAB=$(mktemp -d "${TMPDIR:-/tmp}/gg-ivy.XXXXXXXX")
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git checkout -q --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
git apply --index "$HERE/sources/01-kernel-foundation-haoexec.patch"
git apply --index "$HERE/sources/27.3.1/02-metal-framebuffer.patch"
git apply --index "$HERE/sources/27.3.1/03-cryptex-cachefix-shims.patch"
test "$(git write-tree)" = 3d73d740e0d3409ec57669d5522e30a50fb68c10
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git checkout -q --detach d25585f7d4ad1215953fc0ee2fe9876c339e5944
git apply --index "$HERE/sources/27.3.1/04-hao-runtime.patch"
test "$(git write-tree)" = 22947e09166321c81a2c016414f92e4f2f626ec1
```

Aceste probe nu cer un Mac:

```sh
cd "$LAB/hao"
python3 -B intel/kernel/foundation/tests/test_general.py
python3 -B intel/kernel/kc-binder/tests/test_facts.py
python3 -B intel/kernel/kc-binder/tests/test_kcbind.py
python3 -B metal/shims/metal-framebuffer/tests/test_kepler.py
python3 -B metal/shims/metal-framebuffer/tests/test_legacy_graphics.py
python3 -B metal/shims/metal-framebuffer/tests/test_olderdriver.py
python3 -B intel/shims/stream-groups/tests/test_loader.py
go vet ./producers/cryptex/seal/cachefix
go test -count=1 ./producers/cryptex/seal/cachefix
(cd core && go test -count=1 ./haotables ./haotab)
```

Aceste probe au trecut pe Linux pe 1 ianuarie 2027. [Rezultatele](VERIFICATION-27.3.1.json) includ cazurile omise și probele care mai cer Xcode.

### Șase biblioteci recompilate pe un Mac Intel

Pe 1 ianuarie 2027 am reprodus ambii arbori și am obținut toate cele șase valori SHA-256 înregistrate pe ASUS. Am folosit un alt Mac, cu macOS 26.7.5 (25G450), Xcode 26.6 (17F113), SDK 26.5 și Python 3.14.11. Păstrați același `LAB` din secțiunea 5.

```sh
cd "$LAB/hao-runtime"
make -j4 build/libhao.dylib build/libhao_identity.dylib
cd "$LAB/hao"
for n in lifs-compat:lifs_compat stream-groups:stream_groups battery-pack:battery_pack; do
  sh "intel/shims/${n%%:*}/build" "$LAB/lib${n##*:}.dylib"
done
python3.14 -I -c "import runpy,sys,pathlib; runpy.run_path('metal/shims/metal-framebuffer/metal-framebuffer')['system'](pathlib.Path(sys.argv[1]))" "$LAB/fb"
cd "$LAB"
shasum -a 256 hao-runtime/build/libhao.dylib hao-runtime/build/libhao_identity.dylib \
  fb/libmetal-framebuffer.dylib liblifs_compat.dylib libstream_groups.dylib libbattery_pack.dylib
```

Funcția `system` compilează biblioteca de sistem Metal fără shaderele de test. Comparați valorile celor șase fișiere cu tabelul de mai jos. [Fișa de verificare](VERIFICATION-27.3.1.json) conține ambele serii de amprente.

| Fișier | SHA-256 pe PC |
|---|---|
| `libhao.dylib` | `991c1067bdb53696d6956ed8193952aea97d1f4afd1ebc2d1915b2f3f245503c` |
| `libhao_identity.dylib` | `6e383ba6f75ba1e46a702c82f43025a993cc5e0406f01cbc14131fcd8feb609e` |
| `libmetal-framebuffer.dylib` | `9cb8dac4fb75f8238ea3c1a90530bd81d6545aa52275be17430bd47d79d4dc98` |
| `liblifs_compat.dylib` | `aef605b44688edb742ab06227830e489509b48cd40ae60820325a9a6634391b6` |
| `libstream_groups.dylib` | `baa7ef2dd63f659a4e3c839a5043e0525d755201677220a33649088d6966e456` |
| `libbattery_pack.dylib` | `e59671ff48faf9c725a8f7293f31cc13821568f35f5f9bdda0c1761d1f4ab2c0` |

**Limitele verificării.** Am comparat doar cele șase biblioteci. Restul runtime-ului de pe PC, inclusiv `/usr/libexec/hao`, provine dintr-un commit anterior. Recompilarea nu a verificat runtime-ul complet, Cryptex, GPU, sistemul de operare, instalarea de pe USB sau revenirea.

### Limite pe 27.3.1

- O parte din tabelele runtime-ului nu mai țin de un singur macOS. Instalatorul privat le calculează din cache-ul pe care îl instalează, cu `core/haotables` din patch-ul 03, și le pune în Cryptex ca `hao-tables`. Fără acest fișier, HAO raportează `stale-tables` și lucrează fără ele.
- Celelalte tabele, `src/*_gen.inc`, au fost generate din 27.3 și numesc bibliotecile după UUID. Generatoarele lor nu sunt publice.
- Construirea întregului Cryptex, instalatorul și unealta care a înlocuit Cryptex-ul pe PC nu sunt aici.
