# Reconstrucția sursei Installer R4.1

[English](BUILD.md) · [Domeniu și calificare](STATUS.ro.md) · [Proveniență](INTAKE.json)

## Reconstruiește arborele verificat

Folosește Git și Go 1.26 sau mai nou, conform cerinței din `go.work` al HAO. Lucrează într-un director sursă separat și folosește [patch-ul sursă cumulativ](sources/hao-63b057bd-installer-r4.1.patch) din acest checkpoint.

```sh
set -eu
PATCH=/absolute/path/to/hao-63b057bd-installer-r4.1.patch
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$PATCH" | shasum -a 256 -c -
git clone https://github.com/lythka/hao.git hao-r41
cd hao-r41
git switch --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git rev-parse 'HEAD^{tree}')" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git apply --check --index "$PATCH"
git apply --index "$PATCH"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
```

Rezultatul așteptat este arborele sursă al candidatului, cu 37 de căi modificate și testele aferente. Commitul candidat și istoricul păstrat intern sunt în [INTAKE.json](INTAKE.json) pentru proveniență. Pentru a repeta de la zero, folosește un checkout nou al bazei HAO fixate. Aceasta restaurează doar arborele sursă de lucru. Revenirea unei instalări este urmărită separat în [STATUS.ro.md](STATUS.ro.md).

## Compilează și verifică fără instalare

Folosește versiunile și sumele modulelor din arborele reconstruit. Pentru pregătirea offline folosește același `GOMODCACHE` la pregătire și la verificare. Obține toolchain-ul Go și modulele fixate înainte de deconectare. Pregătește graful fiecărui modul din workspace și repetă compilarea și testele cu `GOPROXY=off GOTOOLCHAIN=local`.

```sh
for gg_module in . core disk plan producers screens; do
  (cd "$gg_module" && go mod download)
done
GOOS=darwin GOARCH=amd64 go build ./...
GOOS=darwin GOARCH=arm64 go build ./...
go test -cover ./plan/dest
go test ./plan/installplan
go vet ./plan/{dest,installplan,assemble,target,detect} ./disk/priv ./cmd/hao-app
```

Rulează comenzile în Bash sau Zsh. Folosește o gazdă macOS pentru vet și teste native. Compilarea Go verifică sursa. Nu construiește o imagine de instalare și nu verifică rezultatul instalării.

Pentru selector obține [OCLP original la revizia fixată](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/410815b2efe6a3301652bc8b741b60dd5e09f387). Pregătește un site Python cu dependențele cerute de arborele OCLP, inclusiv PyObjC, packaging și py_sip_xnu. Înainte de deconectare păstrează checkout-urile fixate, cache-ul modulelor și dependențele Python. Mediul exact Recovery Python și repetarea cu shim-ul Linux al producătorului rămân deschise. Selectorul verifică `oclp-pin.json` înainte să utilizeze OCLP.

```sh
git clone https://github.com/dortania/OpenCore-Legacy-Patcher.git /absolute/path/to/oclp
git -C /absolute/path/to/oclp switch --detach 410815b2efe6a3301652bc8b741b60dd5e09f387
cd release/host-tools/gg-installer
OCLP_SOURCE=/absolute/path/to/oclp OCLP_SITE=/absolute/path/to/python-site \
  python3 -I -B -m unittest discover -s tests
```

Exemplele de profil și selecție sunt în patch. [EXAMPLES.json](EXAMPLES.json) consemnează cele două planuri, în așteptare sau refuzate. Mediile Recovery și payload-urile Apple necesită intrări originale autorizate. Cazul de planificare arhivat folosește donorul `25G342` și buildul Golden `26B131`. Verificările de sursă nu au necesitat payload-uri Apple sau PSP. PSP ar fi o intrare externă pentru aplicarea ulterioară a patchset-urilor și nu a fost folosit în R4.1.

## Licențe și credite

HAO este realizat de lythka sub MIT. Modificările și testele Installer din patch sunt contribuția Golden Gate peste sursa HAO. OCLP aparține Dortania, are licență BSD-4-Clause și este folosit prin referință. Anathema PR #122 (`5f1b4604`) a servit ca referință pentru semantica Preboot. Constructorul APFS de acolo nu a fost importat. [Licența HAO](../../../LICENSE) · [Notificările HAO la revizia fixată](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/NOTICE.md) · [Licența OCLP la revizia fixată](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/LICENSE.txt).

Patch-ul cumulativ original păstrează mențiunea istorică BSD-3-Clause. Documentul LICENSE.txt al reviziei OCLP fixate este referința aplicabilă și conține patru condiții (BSD-4-Clause). Patch-ul este păstrat octet cu octet. Documentația din sursă va fi corectată în următoarea deltă Claude.
