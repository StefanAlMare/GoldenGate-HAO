# Sursa istorică a observatorului MBP9,1 — pasul 16

[English](README.md) · [Predare și digesturi](../../../source-closure/recovery-20261211-tahoe-files/INTAKE.json)

Recuperată din arhiva Tahoe istorică a proprietarului. Opt membri text/sursă au fost citiți integral, verificați prin CRC ZIP și SHA-256 și reprezentați aici. Observatorul C și textele nemodificate sunt exacte; UUID-urile țintei și eticheta launchd personală din scripturile istorice sunt anonimizate. Scripturile sunt înregistrări de sursă neexecutabile, cu extensia `.txt`. Pasul 16 includea modificarea istorică a unui argument de boot EFI și revenirea; **nu rula și nu reactiva acele scripturi**. Nu se autorizează scrieri EFI, rețete actuale sau calificare fizică nouă.

## Compilarea observatorului separat, într-un director temporar (comandă propusă)

Pe un Mac cu SDK macOS compatibil, checkout Git și Xcode sau Command Line Tools instalate, din rădăcina repository-ului:

```sh
set -e
scratch="$(mktemp -d)"
xcrun --sdk macosx clang -arch x86_64 -O2 -Wall -Wextra \
  golden-gate/etape-a/probe-16-19/step16-recovered/src/hao-observer.c \
  -o "$scratch/hao-observer"
file "$scratch/hao-observer"
shasum -a 256 "$scratch/hao-observer"
```

Aceasta este o comandă candidat de compilare, nu invocația originală recuperată. SHA-256 al binarului istoric este `514c61c77d7dc1c57331f62d020b963ed4d0f71044f86b09118fa96aafb9155c`. Nu se afirmă reproducere bit-identică fără concordanță. Vechiul installer cerea explicit acel digest; un binar local diferit nu este acceptat. Nu redistribuim binarul original sau utilitare Apple. Nu copia candidatul pe țintă și nu invoca installerul istoric. Instalarea actuală rămâne guvernată de GG-ARCH-2.3.
