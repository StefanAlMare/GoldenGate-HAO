# Reproducerea scripturilor S9 pentru MacBookPro9,1

[English](BUILD.md) · [Dovezi S9](STATUS.ro.md) · [Construire și verificare artefacte S8](../s8-source/STATUS.ro.md#fișiere-și-verificare)

Rulează din rădăcina unui checkout Git cu Python 3 și Bash. Comenzile generează trei scripturi într-un director temporar, le verifică sintaxa shell și afișează sumele SHA-256. Argumentul UUID este cerut de interfața istorică și rămâne nefolosit. Compară rezultatul cu [REPRODUCTION.json](REPRODUCTION.json). Proba verifică textul generat. Scripturile rezultate sunt referințe de tranzacție pentru ținta consemnată și cer autorizare separată înainte de orice execuție pe hardware.

```bash
repo="$PWD"
s8="$repo/golden-gate/build-e/s8-source/RECONSTRUIRE"
s9="$repo/golden-gate/build-e/s9-source"
work="$(mktemp -d)"
mkdir -p "$work/GG-ISS070/S8" "$work/source/generators" "$work/out"
cp "$s8/30-instalare-tinta/S8/GG-SNAPSHOT-S8.command" \
   "$s8/30-instalare-tinta/S8/GG-S8-Instalare.command" \
   "$s8/20-probe/S8/GG-S8-Dupa.command" "$work/GG-ISS070/S8/"
cp "$s9/generators/mk9b.py" "$s9/generators/mk_dupa9b.py" "$work/source/generators/"
cd "$work/out"
r5i=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
python3 ../source/generators/mk9b.py "$r5i" 00000000-0000-0000-0000-000000000000
python3 ../source/generators/mk_dupa9b.py "$r5i"
for script in ./*.command; do bash -n "$script" || exit; done
shasum -a 256 ./*.command
```

Pentru construirea K1m sunt necesare sursa MenuGuard, delta KeplerHAO, sursa probei și Info.plist din Delta S9 R1, împreună cu intrările R8 verificate. Pentru r5i sunt necesare sursa finală, bonul original al construirii reușite și intrările verificate ale identității de bază. Compilarea bibliotecilor, probele macOS și execuția revenirii rămân în afara acestei reproduceri offline.
