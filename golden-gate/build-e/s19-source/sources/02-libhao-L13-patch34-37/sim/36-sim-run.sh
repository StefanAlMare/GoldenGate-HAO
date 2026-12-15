#!/bin/bash
# 36-sim-run.sh OLD_TREE NEW_TREE [N] — patch 36 simulation: the USD section of src/dsc.c (from "enum { USD_ARM, USD_FULL };"
# to hao_dsc_load) of both trees, extracted unchanged, on N random worlds (arm64e images with aliases, OpenUSD roots,
# a synthetic native cache with native-only images and aliases, every load-command kind); the outputs of the world
# decision, every closure query and the members list must be identical, and NEW must hold no table after the decision.
set -u
O=$1; N=$2; C=${3:-400}; W=$(mktemp -d); H=$(cd "$(dirname "$0")" && pwd)
for t in O N; do eval f=\$$t/src/dsc.c; a=$(grep -n "^enum { USD_ARM, USD_FULL };" "$f" | cut -d: -f1); b=$(grep -n "^hao_image \*hao_dsc_load(const char \*path" "$f" | cut -d: -f1); sed -n "${a},$((b-1))p" "$f" > "$W/usd-$t.inc"; done
cp "$H/36-sim-mock.h" "$W/mock.h"; cp "$H/36-sim-harness.c" "$W/harness.c"; cd "$W"
gcc -O1 -g -fsanitize=address,undefined -DUSD_INC='"usd-O.inc"' -o old harness.c && gcc -O1 -g -fsanitize=address,undefined -DNEW -DUSD_INC='"usd-N.inc"' -o new harness.c || exit 2
same=0; on=0
for s in $(seq 1 "$C"); do
  ./old "$s" > o.txt 2> oe.txt && ./new "$s" > n.txt 2> ne.txt || { echo "SIM FAIL seed $s (crash)"; exit 1; }
  [ -s oe.txt ] || [ -s ne.txt ] && { echo "SIM FAIL seed $s (sanitizer)"; head -3 oe.txt ne.txt; exit 1; }
  grep -q NEW-FAIL n.txt && { echo "SIM FAIL seed $s: tables live after the world decision"; exit 1; }
  cmp -s o.txt n.txt || { echo "SIM FAIL seed $s: results differ"; diff o.txt n.txt | head; exit 1; }
  same=$((same + 1)); grep -q '^world 1' o.txt && on=$((on + 1))
done
echo "SIM PASS $same/$C worlds identical (world on in $on), no table left after the world decision"
