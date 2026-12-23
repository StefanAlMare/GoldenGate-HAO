# Installer E3 — reproducerea selecției de sursă

[English](BUILD.md) · [Stare și limite](STATUS.ro.md) · [Dovezi](EVIDENCE.json)

**Doar laborator de sursă.** Nu porniți programul compilat, nu atașați dispozitive și nu rulați scripturile de imagine, installer, VM sau versiune. Sunt necesare Git, Go 1.27.4 / 1.27.5 și rețea pentru module.

## 1. Sursa installerului

Rulați din rădăcina acestui depozit. Opriți-vă la orice eroare sau identificator de arbore neașteptat.

```sh
set -eu
test "$(id -u)" -ne 0
ROOT="$PWD/golden-gate/installer"; E3="$ROOT/e3-source/sources"
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$ROOT/r4.1-source/sources/hao-63b057bd-installer-r4.1.patch" 63f7299b6df5b1ffa43c5033dd9f5d026b5128675828c7a8470f48366f7a27d8 "$ROOT/e2-source/sources/r41-to-e2.patch" | shasum -a 256 -c -
LAB=$(mktemp -d "${TMPDIR:-/tmp}/gg-e3.XXXXXXXX")
printf '%s  %s\n' 37840e65064652e9ceb4ef1332017b8280f22d4451d2cb06e5693e27b7a33026 "$E3/e2-to-e3.patch" \
  c38931a3148843cd13932a7db82cb608b0795e5dd35c4e6c69562bb6986b0118 "$E3/hao-runtime-d25585f7-to-e3.patch" | shasum -a 256 -c -
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
git read-tree 63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git write-tree)" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git apply --cached "$ROOT/r4.1-source/sources/hao-63b057bd-installer-r4.1.patch"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
git apply --cached "$ROOT/e2-source/sources/r41-to-e2.patch"
test "$(git write-tree)" = ea43e597eaa0cc6b300e3aac1e413889e11f2b60
git apply --cached "$E3/e2-to-e3.patch"
test "$(git write-tree)" = b69da00ba95f6f31829c5459521cfaba2d700138
git checkout-index -a
for arch in amd64 arm64; do
  GOTOOLCHAIN=local GOOS=darwin GOARCH=$arch go build -mod=readonly -trimpath -buildvcs=false \
    -o "$LAB/hao-app-$arch" ./cmd/hao-app
done
for arch in amd64 arm64; do
  GOTOOLCHAIN=local GOOS=darwin GOARCH=$arch go vet ./...
done
```

## 2. Sursa runtime

Continuați în același shell. Pasul verifică doar arborele de sursă. Compilarea runtime-ului cere macOS și Xcode.

```sh
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$LAB/hao-runtime"
cd "$LAB/hao-runtime"
git read-tree d25585f7d4ad1215953fc0ee2fe9876c339e5944
test "$(git write-tree)" = a40ebd766f2f911e7d2b12943a178903aaa25b57
git apply --cached "$E3/hao-runtime-d25585f7-to-e3.patch"
test "$(git write-tree)" = 25e41d660204b2d4871add43a696e6f29a183f0a
git checkout-index -a
```

## 3. Verificare independentă

Folosiți un director gol, un cont fără privilegii și un volum de lucru cu spațiu pentru ambele clone, module și cache-uri. Pentru această probă, rezervați orientativ 5 GiB plus istoricul Git și uneltele. Pe macOS, instalați în prealabil uneltele de linie de comandă Xcode. Pentru o probă fără rețea, folosiți oglinzi verificate și module deja disponibile.

[Ordinea](ORDER.json) documentează istoricul privat. Cele 104 poziții HAO și cele șase runtime sunt deja reprezentate de selecția cumulativă, cu excluderile din [dovezi](EVIDENCE.json). Pozițiile runtime 4–6 includ schimbări de probă. Cele trei poziții HAO WIP sunt informative. SRC-129 preia WIP 2 în poziția 95. Nu reaplicați seriile, WIP sau lanțul L18.

Pe macOS Intel cu Go 1.27.4, două compilări pentru fiecare arhitectură au produs fișiere identice pe arhitectură, cu cache comun. `go vet` a trecut pentru modulul rădăcină pe ambele ținte. Proba producătorului pe Linux cu Go 1.27.5 este separată. Runtime-ul a fost reconstruit ca sursă. Nu s-a compilat.

Au trecut 15 teste selectate pentru plan, două cazuri simulate de proprietate în scratch, 13 cazuri cu utilitar de imagine simulat și patru teste de licență. Pentru reverificare pe macOS, în aceeași sesiune, rulați numai testele de mai jos. Ultimul reproduce eșecul cunoscut de migrare, cu 124 de rânduri în loc de 122. Opriți-vă aici.

```sh
cd "$LAB/hao"
export GOTOOLCHAIN=local
go test -count=1 -run '^TestCloseRequiresLiveOwnership$' ./disk/scratch
go test -count=1 -run '^TestMigrateLegacyInputsAndPlan4Bundles$' ./plan/release
```

## 4. Limite și revenire

[Uneltele](tools/) sunt surse de cercetare. Toate cele 32 de scripturi au trecut verificarea de sintaxă. Într-o copie izolată, rezolvați căile exemplificative `/path/to/`, importurile din `hao-runtime/tools` și `hao/release`, instrumentele MacPorts și căile relative. Nu rulați în bloc aceste scripturi. Unele scriu fișiere, invocă producători sau gestionează imagini.

[resultproof_run.py](tools/resultproof_run.py) cere Python 3.14, `hao_ifunit`, `hao_macho`, LLVM MC 22, indicii de export și cache-urile x86_64 și arm64e corespunzătoare, raportul `units-26C62-report.json` și, pentru `validate`, unitățile vechi din 26B131. Acceptați explicit doar `validate` sau `redo`. Scriptul tratează orice altă valoare ca `redo`. Am testat ambele ramuri cu date simulate și patru cazuri sintetice pentru logica de verificare. Rezultatul nu validează cache-uri reale sau ISS-159.

Lipsesc profilul și intrările VM locale, intrările 26C62, derogările de versiune, amprentele construirilor locale și materialele Apple. Selecția nu produce singură un mediu instalabil. Nu integrați executabilele pe un sistem. Pentru revenire, ieșiți din laborator și păstrați sursele și rapoartele necesare. Nicio procedură de revenire fizică nu a fost probată.

Păstrați licențele și atribuirile. [HAO MIT](../../../LICENSE) · [Notices](../../../NOTICE.md) · [Runtime MIT](https://github.com/lythka/hao-runtime/blob/d25585f7d4ad1215953fc0ee2fe9876c339e5944/LICENSE) · [OCLP BSD-4-Clause](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/feef30bf3738f018cdb28cd1cb1188e6ea9910a4/LICENSE.txt) · [PSP 2.0.11](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.11)

This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.
