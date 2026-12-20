#!/bin/bash
# New scratch directory only. Run standalone samples, never a system service.
set -euo pipefail
[[ $# == 1 ]] || { echo "usage: bash check-local.sh NEW_OUTPUT" >&2; exit 2; }
src="$(cd "$(dirname "$0")/sources" && pwd)"
mkdir "$1"
cd "$1"
bash "$src/wifi/construire.sh" "$PWD/wifi"
echo "966b7d385198fc04d2b77ae0f567691e4189beafd102c295a489130b273d8a71  wifi/libGGCWFGap.dylib" | shasum -a 256 -c -
xcrun clang -arch x86_64 -dynamiclib -Wl,-headerpad,0x600 "$src/wifi/corewifi_fals.m" -framework Foundation -o mock.dylib
cp wifi/libGGCWFGap.dylib .
codesign -f -s - -i gg.mock mock.dylib
python3 -I "$src/wifi/gg_add_weak_dylib.py" mock.dylib weak.dylib "$PWD/libGGCWFGap.dylib" --sign
if python3 -I "$src/wifi/gg_add_weak_dylib.py" weak.dylib duplicate.dylib "$PWD/libGGCWFGap.dylib"; then exit 1; fi
[[ ! -e duplicate.dylib ]]
for i in 1 2 3 4; do
    flags=()
    args=("$PWD/wifi/libGGCWFGap.dylib")
    if [[ $i == 4 ]]; then args=("$PWD/weak.dylib"); else flags+=("-DFAKE=$i"); fi
    xcrun clang -arch x86_64 ${flags[@]+"${flags[@]}"} "$src/wifi/test_gap.m" -lobjc -o "test$i"
    "./test$i" "${args[@]}" > "case$i.txt"
    grep '^dupa:' "case$i.txt"
done
grep -q 'din=libGGCWFGap.dylib valoare=0$' case1.txt
grep -q 'valoare=0 valoare_ivar_YES=1' case2.txt
grep -q 'din=test3 valoare=1' case3.txt
grep -q 'inainte: clasa=0' case4.txt
grep -q 'din=libGGCWFGap.dylib valoare=0' case4.txt
# Contrast a separately loaded class with the weak-linked fixture above.
./test4 "$PWD/libGGCWFGap.dylib" "$PWD/mock.dylib" > late.txt
grep '^dupa:' late.txt
echo 'int gg_sample(void){return 1;}' > extra.c
xcrun clang -arch x86_64 -dynamiclib extra.c -o extra.dylib
./test4 "$PWD/libGGCWFGap.dylib" "$PWD/mock.dylib" "$PWD/extra.dylib" > next.txt
grep -q 'din=libGGCWFGap.dylib valoare=0' next.txt
xcrun clang -arch x86_64 -O0 "$src/runtime/gg-mapadmit.c" -o sample
./sample | tee sample.txt
grep -qx "GG-MAPADMIT n=4000 sum=1575827304" sample.txt
xcrun clang -arch arm64e -O0 "$src/runtime/gg-mapadmit.c" -o guest.arm64e
# Only A1-A11 from the ABI test. Do not query the live service.
sed '/^    OK(gg_aks_service_kind/,$d' "$src/identity/test/test_aks57.c" > scalar.c
echo '    return fail || pass != 11; }' >> scalar.c
xcrun clang -arch x86_64 -I "$src/identity/src" scalar.c -framework IOKit -o scalar
./scalar
python3 -I "$src/comparator/gg-s23-compara-felii-r2-probe.py" --synthetic "$PWD/compare"
python3 -I "$src/l11/mk-aot.py" "$src/l11/GG-L11-Construire.command.txt" "$PWD/L11-derived.txt"
cmp "$PWD/L11-derived.txt" "$src/l11/GG-L11-AOT.command.txt"
