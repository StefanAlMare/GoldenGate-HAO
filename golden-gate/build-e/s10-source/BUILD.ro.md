# MacBookPro9,1 S10 — compilare, verificare și folosire

[English](BUILD.md) · [Stare S10](STATUS.ro.md) · [Intrări K1n cu hash](BUILD-INPUTS.json) · [Manifestul reproducerii scripturilor](REPRODUCTION.json)

## Verifică biblioteca publicată

Din rădăcina repository-ului, verifică binarul arhivat. Pe macOS poți inspecta arhitectura, numele de instalare și semnătura fără a încărca biblioteca.

```bash
cd golden-gate/build-e/s10-source/artifacts
shasum -a 256 -c SHA256SUMS.txt
file libGGKeplerFramebuffer-K1n.dylib
otool -D libGGKeplerFramebuffer-K1n.dylib
codesign --verify --strict libGGKeplerFramebuffer-K1n.dylib
```

[Binar și proveniență](artifacts/INDEX.json) · [Referința instalată S10](INSTALLED-MANIFEST.json). K1n este biblioteca framebuffer Kepler pentru această configurație. L6 și r5i sunt runtime-ul și identitatea corespunzătoare. Un terț poate verifica artefactul și citi sursele fără instalare. Integrarea pe hardware cere profilul MBP9,1 și build-ul țintă corespunzătoare, mediul L6/r5i verificat, dependențe locale autorizate separat, probe fizice delimitate și o bază recuperabilă.

## Contract de compilare K1n

Construirea istorică a folosit SDK macOS 26.5, arhitectură x86_64, țintă minimă macOS 15.0, `-O2` și blocks. A compilat `AirI16.mm` în Objective-C++17 cu ARC, a legat Foundation, Metal, Objective-C și C++, apoi a semnat biblioteca ad hoc. [Hook-ul K1n](src/KeplerHAO.m) · [AIR-I16](src/AirI16.mm) · [Sursa probei MPS](src/gg_kepler_i16k.m). Lista intrărilor cu hash trimite la sursele publice și marchează cele două surse S9 lipsă, `MenuGuard.m` și `KeplerHAO.m` K1m folosit în comparația cu predecesorul. Binarul arhivat și bonul construirii stabilesc proveniența. Recompilarea identică rămâne deschisă.

Compilarea izolată a fișierului AIR-I16 se poate porni din rădăcina repository-ului pe macOS cu SDK 26.5, într-un director nou. Rezultatul este un obiect intermediar.

```bash
src="$PWD/golden-gate/build-e/s10-source/src"
sdk="$(xcrun --sdk macosx26.5 --show-sdk-path)"
out="$(mktemp -d)"
xcrun clang -x objective-c++ -arch x86_64 -isysroot "$sdk"   -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -std=c++17   -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations   -c "$src/AirI16.mm" -o "$out/airi16.o"
```

## Reproduce offline scripturile istorice

Rulează cu Python 3 și Bash din rădăcina repository-ului. Pașii regenerează textul într-un director nou și verifică SHA-256 și sintaxa shell. Păstrează comenzile rezultate ca referințe pentru ținta originală. Pașii de mai jos execută numai generatoarele Python.
```bash
repo="$PWD"
s8="$repo/golden-gate/build-e/s8-source/RECONSTRUIRE"
s9="$repo/golden-gate/build-e/s9-source"
s10="$repo/golden-gate/build-e/s10-source"
work="$(mktemp -d)"
mkdir -p "$work/GG-ISS070/S8" "$work/GG-S9/tranzactie" \
  "$work/GG-S10/tranzactie" "$work/generators/s9" "$work/generators/s10" "$work/s11"
cp "$s8/30-instalare-tinta/S8/GG-SNAPSHOT-S8.command" \
  "$s8/30-instalare-tinta/S8/GG-S8-Instalare.command" \
  "$s8/20-probe/S8/GG-S8-Dupa.command" "$work/GG-ISS070/S8/"
cp "$s9/generators/"*.py "$work/generators/s9/"
cp "$s10/generators/"*.py "$work/generators/s10/"
r5i=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
set -e
(cd "$work/GG-S9/tranzactie"
 python3 ../../generators/s9/mk9b.py "$r5i" 00000000-0000-0000-0000-000000000000
 python3 ../../generators/s9/mk_dupa9b.py "$r5i")
(cd "$work/GG-S10/tranzactie"
 python3 ../../generators/s10/mk10.py
 python3 ../../generators/s10/mk_dupa10.py)
(cd "$work/s11"
 python3 ../generators/s10/mk11.py
 python3 ../generators/s10/mk_dupa11.py)
python3 - "$work" "$s10/REPRODUCTION.json" <<'PY'
import hashlib
import json
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])
expected = json.loads(Path(sys.argv[2]).read_text())
for name, digests in [
    ('GG-S9/tranzactie', expected['s9_inputs_regenerated']),
    ('GG-S10/tranzactie', expected['outputs_verified_against_original_members']['S10']),
    ('s11', expected['outputs_verified_against_original_members']['S11']),
]:
    for filename, digest in digests.items():
        path = root / name / filename
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise SystemExit(f'SHA-256 mismatch: {path}')
        subprocess.run(['bash', '-n', str(path)], check=True)
        print(f'PASS {path}')
PY
```

## Revenire

Înainte de probe, consemnează snapshotul S10, starea System/Data/Preboot și identitățile fișierelor. Planul arhivat restaurează conținutul S9 cu K1m și păstrează L6/r5i. Pentru calificare sunt necesare arhiva K1m originală, bonul de revenire fizică și verificarea separată a stării `modelmanagerd` pe Data. Confirmă snapshotul din care a pornit sistemul, hash-urile componentelor încărcate, starea daemonului și probele Finder și AirDrop înainte de a declara revenirea. [Dovezi și limite](CLAIM-EVIDENCE.json) · [Referința S9](../s9-source/STATUS.ro.md)
