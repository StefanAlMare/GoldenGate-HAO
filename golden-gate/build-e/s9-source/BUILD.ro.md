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

K1m se reproduce bit cu bit cu [tutorialul comun](../s10-source/BUILD.ro.md). Verificarea istorică izolată MenuGuard a dat 5/5 și 3/3 blocări în control. Intrările de test originale lipsă, proveniența r5i și revenirea fizică rămân în [fișa S9](STATUS.ro.md).

[Artefacte K1m/r5i](artifacts/SHA256SUMS.txt) · [Sursă r5i](src/native_bundle_identity-r5i.gg.c) · [Probă MenuGuard](src/menutest.m) · [Info.plist](src/Info.plist).

## Compilarea producătorilor r5h și r5i recuperați

Din rădăcina repository-ului, pregătește intrările cu `python3 tools/upstream/prepare.py identity-base`, apoi rulează `bash golden-gate/build-e/s9-source/build-identity.sh` cu Xcode/Command Line Tools, SDK macOS, Git, Python 3 și Bash. Scriptul verifică toate hash-urile sursă, aplică patch-ul MODA original, compilează pentru x86_64, semnează ad hoc și verifică bibliotecile într-un director temporar nou. Poți indica toolchain-ul original autorizat prin `SDKROOT` și `IDENTITY_CLANG`. Compară rezultatele cu [bonul](evidence/IDENTITY-BUILD.json).

Delta a regenerat independent fișierul sursă r5i identic. Bonul S9 original consemnează reproducerea r5h și producerea r5i instalată. Compilarea comparativă cu SDK 26.5 a semnat și verificat ambele biblioteci, cu SHA-256 diferite. Artefactele instalate consemnează SDK 27.2 și linker 27106.1. [Distribuția Apple și bonul toolchain](../../../tools/upstream/README.ro.md#sdk-apple-272-și-identitate) arată ce este public și ce rămâne de confirmat la wrapperul local.

[Invocarea originală recuperată](../../source-closure/recovery-20261212/EVIDENCE.json) consemnează opțiunile de compilare, ordinea obiectelor la legare, semnarea ad hoc și cele două ramuri de selecție a compilatorului. Bonul PASS original lasă deschise ramura folosită și amprenta wrapperului.
