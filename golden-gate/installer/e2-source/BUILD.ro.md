# Installer E2 — reconstrucția selecției de surse

[English](BUILD.md) · [Proba și limitele de siguranță](STATUS.ro.md) · [Dovezi](EVIDENCE.json) · [Patch](sources/r41-to-e2.patch)

**Exclusiv laborator de surse.** Folosiți un terminal fără privilegii pe macOS, Git, instrumentele de linie de comandă Xcode, Go 1.27.4 și Python 3.14. Estimați 5 GiB pentru exercițiu, plus uneltele și istoricul Git. Nu porniți aplicația compilată, nu atașați dispozitive și nu rulați scripturi pentru imagini, instalare, VM sau publicare.

## 1. Pregătiți un arbore curat

Începeți din rădăcina copiei Git a acestei revizii Golden Gate. Păstrați aceeași sesiune până la pasul 4. Offline, înlocuiți URL-ul HAO cu o copie locală verificată. Aplicați o singură dată baza publică R4.1, apoi incrementul E2. Nu combinați această rută cu bundle-ul sau seriile private de patch-uri. Opriți-vă la orice eroare sau identitate diferită.

```sh
set -eu
test "$(id -u)" -ne 0
E2="$PWD/golden-gate/installer/e2-source"
R41="$E2/../r4.1-source/sources/hao-63b057bd-installer-r4.1.patch"
DELTA="$E2/sources/r41-to-e2.patch"
printf '%s  %s\n' 7005288f89b3fcd47f292231ac7ea959d37a13669b4032b5a05bd37733410827 "$R41" \
  63f7299b6df5b1ffa43c5033dd9f5d026b5128675828c7a8470f48366f7a27d8 "$DELTA" | shasum -a 256 -c -
LAB=$(mktemp -d "$TMPDIR/gg-e2.XXXXXXXX")
git clone --no-checkout https://github.com/lythka/hao.git "$LAB/hao"
cd "$LAB/hao"
HAO=63b057bdd84307c0dba9582d0945977cafe4d1f2
test "$(git rev-parse "$HAO^{tree}")" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
git read-tree "$HAO"
git apply --cached --check "$R41"
git apply --cached "$R41"
test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
git apply --cached --check "$DELTA"
git apply --cached "$DELTA"
test "$(git write-tree)" = ea43e597eaa0cc6b300e3aac1e413889e11f2b60
git checkout-index -a
git diff --exit-code
```

E2 schimbă 242 de căi cu detectarea redenumirilor. Opt fișiere de rețete retrase dispar doar din indexul de lucru înainte de extragere. Arborele public diferă de exportul privat. [Ordine și identități](ORDER.json).

## 2. Compilați fără lansare

Folosiți `go.work` și fișierele `go.mod` și `go.sum` ale fiecărui modul. Pentru pregătirea inițială pe o gazdă conectată, executați `go mod download` în fiecare director dintre `.`, `core`, `disk`, `plan`, `producers` și `screens` cu verificarea sumelor activă. Păstrați cache-ul verificat. Lipsa unui modul sau schimbarea sumei oprește compilarea. Verificările de aici nu cer intrări Apple.

```sh
export GOPROXY=off GOTOOLCHAIN=local GOWORK=auto
export GOCACHE="$LAB/go-cache" TMPDIR="$LAB"
go version
go run ./internal/genstamp -out "$LAB/stamps.go"
cmp internal/register/stamps_gen.go "$LAB/stamps.go"
for arch in amd64 arm64; do
  GOOS=darwin GOARCH=$arch go build -mod=readonly -trimpath -buildvcs=false \
    -o "$LAB/hao-app-$arch" ./cmd/hao-app
  file "$LAB/hao-app-$arch"
  shasum -a 256 "$LAB/hao-app-$arch"
done
```

Trebuie să rezulte fișiere Mach-O x86_64 și arm64. Comparați valorile cu `tests.local_hao_app_sha256.projection` din dovezi folosind aceleași unelte. Investigați diferențele de Go, SDK și module. Amprentele locale nu autentifică aplicația din pachetul .914.

## 3. Rulați numai verificările izolate

Pe export și pe selecția publică au trecut, separat, 57 de teste Go de nivel principal, vet pe nouă pachete, patru teste de licențe și 15 teste de comparație. La rularea nativă release-test, trei cazuri au trecut și șapte au întâmpinat erori la deschiderea portului. Ultima comandă testează în memorie codul HTTP original. Acolo au trecut toate cele zece cazuri. Rețeaua reală rămâne neverificată.

```sh
go vet ./plan/dest ./plan/installplan ./disk/scratch ./disk/usb ./plan/assemble ./plan/target ./producers/cryptex/seal ./cmd/hao-app ./plan/sys
go test -count=1 ./plan/dest ./plan/installplan ./disk/scratch
go test -count=1 -run '^Test(ABigFileIsReadAgainOnlyWhenItChanged|ACrashedDittoCopiesAgainFromNothing|TheStickAndTheInstallNameThePrebuiltCryptexesAlike|TheInstallNamesTheKitsPrebuiltCryptexes|TheInstallCopiesThePrebuiltCryptexes|PrebuiltCryptexesThatDoNotMatchAreBuiltAgain|PrebuildRefusals|TechnicalDigestIsTheInputsOnly|PreWriteNeedsConsentToThisTransaction|ADryRunShowsThePlanAndTWithoutConsent|TheConsentScreenTakesTheOwnersNameForThisT|CheckStick.*)$' ./disk/usb ./plan/assemble ./plan/target ./producers/cryptex/seal
go test -count=1 -run '^Test(TheInstallationPlanIsMadeAndReconfirmed|TheConsentScreenShowsTheTransactionAndReadsTheName|TemporaryFilesGoInTheHaoFolder)$' ./cmd/hao-app
go test -count=1 -run '^Test(PlanSpace|OnDriveCountsThePrebuiltCryptexes)$' ./plan/sys
python3.14 -I -B -m unittest discover -s ci/tests -p test_licenses.py
python3.14 -I -B -m unittest discover -s release/tests -p test_installer_compare.py
python3.14 -I -B "$E2/tests/offline_http.py"
```

## 4. Verificați revenirea într-un index separat

Inversați mai întâi E2. Inversarea fișierului R4.1 cu patru mesaje dintr-o dată lasă șase căi de surse. Inversați mesajele individual, de la ultimul la primul. Exercițiul schimbă doar un index Git separat.

```sh
(
  set -eu
  export GIT_INDEX_FILE="$LAB/rollback-index"
  git read-tree ea43e597eaa0cc6b300e3aac1e413889e11f2b60
  git apply --cached -R "$DELTA"
  test "$(git write-tree)" = 95f9126922ea8f8eac63269449c82ca0bc9998eb
  mkdir "$LAB/messages"
  git mailsplit --keep-cr -o"$LAB/messages" "$R41"
  for n in 4 3 2 1; do git apply --cached -R "$LAB/messages/000$n"; done
  test "$(git write-tree)" = 0933c16d8d12fea59da67b2afe56c21c2c76a037
)
```

La orice neconcordanță păstrați dovezile și reluați dintr-o clonă nouă. Nu folosiți acești pași pentru recuperarea unui disc. Păstrați ruta existentă de pornire, copiile de siguranță independente și mediile de recuperare. Recovery original de pe disc reinstalează Tahoe.

## 5. Verificați separat blocajul de siguranță

Rulați într-o sesiune secundară. Testul folosește exclusiv un simulator de dispozitive. **Ambele cazuri eșuează în versiunea curentă.** Opriți-vă după testarea surselor. Acceptarea cere zero solicitări de demontare sau detașare după substituire ori după o verificare de apartenență eșuată și eliberarea corectă a imaginii proprii neschimbate.

```sh
(
python3.14 -I -B - "$E2" "$LAB/overlay.json" <<'PY'
from pathlib import Path
import json,sys
p = Path.cwd() / 'disk/scratch/ownership_test.go'
assert not p.exists()
src = Path(sys.argv[1]) / 'tests/ownership_test.go'
Path(sys.argv[2]).write_text(json.dumps({'Replace': {str(p): str(src)}}))
PY
go test -count=1 -overlay "$LAB/overlay.json" -run '^TestCloseRequiresLiveOwnership$' ./disk/scratch
)
```

## Eșecuri istorice

Rulați individual în laborator. Folosiți un director nou de ieșire pentru fiecare test al kitului.

```sh
go test -count=1 -v -run '^TestSignAsPythonDoes$' ./plan/make
HAO_KIT_PROOF="$LAB/kit-proof" go test -count=1 -v -run '^TestRealKitRecords$' ./plan/kit
python3.14 -I -B -m unittest discover -s release/tests -p test_release_cut.py -k region_ships_for_the_9_2 -v
```

Pe HAO original, export și selecție, testul de semnare a raportat 0 în loc de 18.000 de octeți suplimentari rezervați și o eroare de încredere la verificarea strictă. Toate cele trei cazuri ale kitului au căutat fișierul absent `release/kit.py`. Testul pentru regiune se omite fără depozit. Cu un director sintetic gol `store/artifacts` am reprodus lipsa fișierului așteptat pe toți cei trei arbori. Depozitul istoric populat și catalogul corespunzător rămân neverificate.

## Spațiu și intrări pentru o imagine viitoare

Exemplul de calcul estimează un vârf de 75,21 GB pe gazdă, plus o marjă de 3 GB și aproximativ 45 GB pe mediu. Estimatorul separat pentru discul de lucru adaugă 60 GB la mărimea imaginii și încă 55 GB la reconstruirea cache-ului. Măsurați intrările reale și rezervați spațiu pentru copiile de recuperare. Run-13 a folosit o imagine de 64 GB și o țintă virtuală de 128 GiB. Pragul raportat de 110 GB pentru discul întreg nu garantează spațiul necesar unei versiuni noi.

Păstrați [licența MIT a HAO](../../../LICENSE) și [notificările terților](../../../NOTICE.md). Obțineți OCLP original sub [BSD-4-Clause](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/LICENSE.txt) și PSP corespunzător din [sursele fixate](STATUS.ro.md). Verificați amprentele versiunilor din dovezi. Imaginea instalabilă mai cere originale autorizate, runtime și intrări auditate, impunerea planului hardware, producători dinamici pentru KC și cache-ul comun, corectarea eliberării dispozitivelor și dovada recuperării independente. Nu se autorizează instalare sau scrieri pe medii.
