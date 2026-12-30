# Reconstruirea surselor

[English](BUILD.md) · [Reparațiile](REPAIRS.ro.md) · [EFI](EFI/README.md) · [Drepturi](RIGHTS.md)

**De aici ies sursele și componentele, nu un sistem care pornește.** Pentru un sistem întreg mai trebuie Golden Gate 27.3 și Tahoe 26.7.5 de la Apple, un Kernel Debug Kit, OpenCore Legacy Patcher și installerul, care nu este publicat. Pentru drumul general, porniți de la [HAO](https://github.com/lythka/hao).

| Patch | Pornește de la | Conține |
|---|---|---|
| `01-kernel-foundation-sandbox.patch` | hao `63b057bd` | Adaptorul de profiluri Sandbox din IntelCommpage |
| `02-metal-framebuffer.patch` | hao `63b057bd` | Biblioteca Metal pentru driverele AMD mai vechi, cu scriptul care construiește fișierul instalat |
| `03-cryptex-cachefix-lifs.patch` | hao `63b057bd` | Modificările cache-ului comun, adaptorul de montare |
| `04-hao-runtime.patch` | hao-runtime `d25585f7` | Runtime-ul, cu reparațiile noastre dinainte |
| `05-routed-dyld-r3.patch` | după 04 | Căutarea bibliotecilor cu `DYLD_*`, pentru `swift test` |
| `06-plugin-host-arm-r1.patch` | după 05 | Pachetele de teste numai ARM, pentru `swift test` |

Aplicați cele două serii o singură dată pe bazele originale indicate. Nu suprapuneți patch-urile ASUS sau E3. Patch-ul 04 public elimină două referințe interne numai din comentarii. [Dovezile](EVIDENCE.json) separă arborii primiți de cei publicați. Lucrați fără privilegii într-un director nou. Opriți-vă la orice eroare.

## 1. Sursa

Din rădăcina acestui repository:

```sh
set -eu
HERE="$PWD/golden-gate/mac-pro-5-1-w5100"
(cd "$HERE" && shasum -a 256 -c SHA256SUMS)
LAB=$(mktemp -d /tmp/gg-mp51.XXXXXXXX) || exit 1
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git checkout -q --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
for p in 01-kernel-foundation-sandbox 02-metal-framebuffer 03-cryptex-cachefix-lifs; do
  git apply --index "$HERE/sources/$p.patch"
done
test "$(git write-tree)" = 0e862d1c1af84e696a6f3f1c21237f137d74cf24
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git checkout -q --detach d25585f7d4ad1215953fc0ee2fe9876c339e5944
git apply --index "$HERE/sources/04-hao-runtime.patch"
test "$(git write-tree)" = c2da1b5a5f23a2a82ae748f0e825df0444455946
git apply --index "$HERE/sources/05-routed-dyld-r3.patch"
test "$(git write-tree)" = 36823c762b047d7ed51534fe284f154637caa1d9
git apply --index "$HERE/sources/06-plugin-host-arm-r1.patch"
test "$(git write-tree)" = 34c23f5b633ddc6cb07e53947a180619c9fd25f6
```

## 2. Teste care nu cer un Mac

Pe Linux, cu Python 3.13 sau mai nou, Go 1.27 și un compilator C:

```sh
cd "$LAB/hao"
export GOWORK="$PWD/go.work"
go vet ./producers/cryptex/seal/cachefix
go test ./producers/cryptex/seal/cachefix
python3 -B metal/shims/metal-framebuffer/tests/test_olderdriver.py
cd "$LAB/hao-runtime"
cc -std=gnu11 -Isrc -o "$LAB/dyld_search" tests/host/dyld_search.c && "$LAB/dyld_search"
cc -std=gnu11 -Isrc -o "$LAB/plugin_host" tests/host/plugin_host.c && "$LAB/plugin_host"
```

**Raportul autorului pe Linux, înainte de redactare.** Testele Go au trecut, `test_olderdriver` 3/3, `dyld_search` 20/20 și `plugin_host` 21/21. La profilurile Sandbox, raportul indică 28 de teste, dintre care 5 omise, cu un substitut pentru `xcrun`.

**Verificare independentă pe macOS Intel.** Au trecut `go vet`, 57 de teste cachefix (4 omise fără cache-uri reale), 3 probe de driver, 20 pentru căutarea bibliotecilor și 23 pentru profilurile Sandbox (o clasă omisă). Cu un antet de compatibilitate pentru `endian.h` din Linux, `plugin_host` a trecut 20 din 21. Ultima aserțiune a eșuat. Fișierul de probă nu avea bitul `setuid` cerut, deci cazul rămâne neconfirmat. [Confirmarea MP-9](EVIDENCE.json) provine dintr-o rulare separată `swift test` pe Mac-ul instalat, după repornire. Acolo au trecut atât XCTest, cât și Swift Testing.

## 3. Biblioteca Metal, octet cu octet

Biblioteca instalată a fost construită pe Linux cu clang 20 și lld 20, cu SDK-ul Apple pentru macOS 27.2 din Xcode:

```sh
cd "$LAB/hao"
bash metal/shims/metal-framebuffer/build-mac-pro-5-1.sh /path/to/MacOSX27.2.sdk "$LAB/metal"
```

Rezultatul este chiar fișierul instalat: SHA-256 `e4029058eebcf353d948740dd7ca213a5b4985964b0c28e58d44c10cb73efcdf`. Scriptul explică singura schimbare de care are nevoie copia SDK-ului. SDK-ul Apple nu este inclus.

## 4. Runtime-ul, pe un Mac cu Xcode 27.2

```sh
cd "$LAB/hao-runtime"
make build/libhao.dylib build/libhao_identity.dylib
```

**Runtime-ul complet nu a fost recompilat pe Mac din export.** Raportul descrie reconstruirea pe Mac a bibliotecilor precedente înaintea instalării. [Dovezile](EVIDENCE.json) dau amprentele fișierelor instalate. Reconstituirea arborilor publici nu confirmă identitatea binară.

`libhao.dylib` conține patch-urile 04 și 05; `libhao_identity.dylib` conține patch-urile 04 și 06. După schimbarea `libhao.dylib` se refac cache-urile de traducere.

## 5. Limite

- Tabelele generate ale runtime-ului numesc bibliotecile din macOS 27.3 după UUID. Pentru altă versiune trebuie refăcute.
- Pe 26C62 sunt specifice versiunii primele cinci intrări din lista de șapte patch-uri, IntelCommpage și HaoExec. Celelalte mecanisme necesită validare pentru fiecare configurație și versiune. Nicio calificare pentru 27.3.1.
- Patch-ul 01 este numai sursă. Kextul instalat, 0.1.0, a fost construit și legat de nucleu de installer.
- Pentru întoarcere, păstrați `config.plist`, fișierele și snapshoturile dinainte și un alt sistem de pe care se poate porni.
