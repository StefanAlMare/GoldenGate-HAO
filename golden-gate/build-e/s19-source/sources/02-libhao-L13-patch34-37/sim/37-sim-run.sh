#!/bin/sh
# 37-sim-run.sh TREE [ROUNDS]: extracts patch 37's functions from TREE/src/jit.c and runs the harness (ASan+UBSan)
set -e
D=$(cd "$(dirname "$0")" && pwd); T="$1"; R="${2:-300}"
W=$(mktemp -d)
sh "$D/37-sim-extract.sh" "$T" > "$W/ext37.inc"
gcc -std=gnu11 -O1 -g -Wall -Wextra -Wno-unused-parameter -Wno-unused-function -fsanitize=address,undefined -fno-sanitize-recover=all \
    -DROUNDS="$R" -I"$W" -I"$T/include" -o "$W/h37" "$D/37-sim-harness.c"
"$W/h37"
