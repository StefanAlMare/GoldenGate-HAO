# Core2 R11 — compilare, verificare și revenire

[English](BUILD.md) · [Stare](STATUS.ro.md) · [Surse și digesturi](INTAKE.json) · [Dovezi](EVIDENCE.json)

1. Pornește de la [fundația Penryn R348 și contractul bundle-urilor](../r10-source/BUILD.ro.md). Compilează într-un director temporar cu ISA Penryn. Păstrează licența MIT HAO și notificările upstream. Delta R8 este PATCH-064 peste sursa identificată prin `aae5c19d`, cu prefixul libhao așteptat `e52e2f03`. R9 adaugă PATCH-066, 067, 068 și 069 în această ordine. Prefixul instalat este `3e577cbd`. Reproducerea publică integrală de la bază la binar și acceptanța candidatului rămân deschise.
2. Sursele K1za păstrează [sincronizarea texturilor](sources/src/CpuGuard-z.m) și [încărcătorul K1za](sources/src/KeplerHAO-za.m) din kitul R8. Prefixul așteptat al rezultatului K1za este `c5df4ad6`. Martorul de acceptanță este harta dinamică a Vremii pe GTX 780 Ti. Reproducerea independentă a construirii K1za rămâne deschisă.
3. Compilează [gg-ntfsd r5](sources/ntfs/gg-ntfsd.c) conform rețetei din [CONSTRUIRE.txt](sources/ntfs/CONSTRUIRE.txt). Bonul folosește clang și ld64.lld 18, SDK macOS 15.4 și o țintă x86_64 la macOS 12.0. Rezultatul așteptat de 30.944 de octeți are prefixul digestului `69a25830`. macFUSE și ntfs-3g originale rămân intrări externe. Folosește [contractul de dependențe și revenire R10](../r10-source/BUILD.ro.md). Păstrează verificările de consistență ale volumului. Verifică separat citirea și scrierea, respectiv demontarea sigură la oprire.
4. Pentru revenire folosește identitatea R8 autorizată și originalele verificate. R8 cu harta USB anterioară este referința pornită. R9 are bon de reinstalare raportat și așteaptă citirea după pornire. Recuperarea independentă R2, reconstrucția integrală R8/R9 și calificarea portabilă Install/Update/Repair rămân deschise. Păstrează separat digesturile candidatului și ale referinței.

MacPorts, uneltele Apple, OCLP, PSP și firmware-ul se obțin din sursele upstream sau din intrări locale autorizate conform contractului R10. Sursele Golden Gate din această deltă completează fundația.

[Fișierele sursă PATCH-064/066–069 în ordine](sources/hao) păstrează codul. Indexul de proveniență consemnează digesturile din arhivă și digesturile publice după eliminarea referințelor private la sesiuni.

## Reproducerea verificată a arborelui

Procedura publică de mai jos pornește de la revizia HAO fixată și bundle-ul R10. Pentru o verificare independentă cu arhiva autorizată `hao-aae5c19d-runtime-swift.tar`, verifică digestul arhivei din dovezi, indexează arborele extras într-un director Git separat și aplică seria prin `git apply --cached`. După primul patch, `git write-tree` trebuie să dea arborele R8. După toate cele cinci, trebuie să dea arborele R9. Producătorii consemnați folosesc profilul Penryn și SDK 26.5, cu verificări ISA. Pentru K1za verifică sincronizarea texturilor Managed și martorul hărții Vremea. Califică integrarea și revenirea independentă pe copia autorizată, cu confirmarea țintei și a digesturilor, înainte să promovezi un candidat. [Dovezi](EVIDENCE.json) · [Fișe R434](R434-ISSUE-CARDS.json).

### Intrările publice pentru R8 și R9

[Bundle-ul Penryn din R10](../r10-source/sources/upstream-r1/surse/hao-63b057bd-c2u-penryn.bundle) conține commitul `aae5c19d`. Acesta necesită [HAO 63b057bd](https://github.com/lythka/hao/tree/63b057bdd84307c0dba9582d0945977cafe4d1f2). Folosește doar prima intrare din [BUNDLES.json](../r10-source/BUNDLES.json). Kitul preia doar directoarele `runtime` și `cryptex/swift` din acel commit. Folosirea întregului repository schimbă identitatea arborelui.

Pornește din `golden-gate/core2/r11-source`, în Bash, cu Git, Python 3 și shasum. Setează `GG_WORK` la o cale absolută din spațiul temporar autorizat. Comenzile creează acolo o bază izolată de obiecte Git pentru HAO și un index separat. Ele descarcă sursa upstream în etapa de pregătire și lasă instalarea activă intactă. Arhivele autorizate existente rămân o cale separată de recuperare.

```bash
(
  set -euo pipefail
  : "${GG_WORK:?Set GG_WORK to an authorized absolute scratch directory}"
  [[ "$GG_WORK" = /* && -d "$GG_WORK" ]]
  export TMPDIR="$GG_WORK"
  src="$PWD"
  bundle="$src/../r10-source/sources/upstream-r1/surse/hao-63b057bd-c2u-penryn.bundle"
  printf '%s  %s\n' 51200b02ef8a102b7cc585ce47c29c0bfda4a6c5d5522f7038171d0723fddcf3 "$bundle" | shasum -a 256 -c -
  python3 -B - <<'PY'
import hashlib, json, pathlib
entries = json.loads(pathlib.Path("INTAKE.json").read_text(encoding="utf-8"))["sources"]
files = {e["path"]: e["public_sha256"] for e in entries if e["path"].startswith("sources/hao/")}
paths = sorted(pathlib.Path("sources/hao").glob("*.patch"))
if len(paths) != 5 or set(map(str, paths)) != set(files):
    raise SystemExit("Unexpected patch set")
for path in paths:
    if hashlib.sha256(path.read_bytes()).hexdigest() != files[str(path)]:
        raise SystemExit(str(path))
PY
  repo=$(mktemp -d "$GG_WORK/penryn.XXXXXXXX")
  printf '%s\n' "$repo"
  git init --bare --object-format=sha1 "$repo"
  cd "$repo"
  upstream=63b057bdd84307c0dba9582d0945977cafe4d1f2
  tip=aae5c19d2109e606311991bfcd621abcdf1a119d
  git fetch --no-tags https://github.com/lythka/hao.git "$upstream:refs/heads/input"
  git bundle verify "$bundle"
  git bundle unbundle "$bundle"
  test "$(git rev-parse "$tip^{tree}")" = 6ada63a55f5d0c4b4e0a27f5fa09958133ae838c
  git ls-tree -r -z "$tip" -- runtime cryptex/swift | git update-index -z --index-info
  test "$(git write-tree)" = ac10c2946944704ae8a85b6d9147800533523fac
  set -- "$src"/sources/hao/*.patch
  test "$#" -eq 5
  git apply --cached "$1"
  test "$(git write-tree)" = 1a8149c3794f5d2a4370df0ad0bc7c4c5b338dc0
  shift
  for patch in "$@"
  do
    git apply --cached "$patch"
  done
  test "$(git write-tree)" = 0594f57cac35e6a1eb06d8fdab6896bf53c703df
  printf '%s\n' 'R8 + R9 source trees PASS'
)
```

[Dovezile pentru surse](EVIDENCE.json) consemnează arborele intermediar după fiecare patch. Reconstrucția independentă în memorie a confirmat arborii R8 și R9 obținuți anterior din arhivă, inclusiv permisiunile de execuție. Comenzile de mai sus descriu procedura echivalentă în Git. Dacă o verificare eșuează, păstrează directorul temporar pentru diagnostic și oprește-te înainte de compilare. Reproducerea binarelor, calificarea K1za, acceptanța R9 după pornire și revenirea independentă rămân deschise.
