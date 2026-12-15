#!/bin/bash
# 35-sim-run.sh TREE — rebuilds the patch-35 simulation from a patched libhao tree (L13: patches 34+35) and runs it.
# Extracts, unchanged: hao_aot_hash64/hao_aot_file_hash and hao_aot_check (src/aot_policy.c), the writer's file assembly
# (src/jit.c aot_generate, from "uint64_t gidx_sz" to the code memcpy); the lazy lookup in the harness is aot_lazy_take's loop.
set -eu
T=$1; P=$T/src/aot_policy.c; J=$T/src/jit.c; W=$(mktemp -d)
a=$(grep -n '^uint64_t hao_aot_hash64' "$P" | cut -d: -f1); b=$(grep -n '^uint64_t hao_aot_guest_id' "$P" | cut -d: -f1)
c=$(grep -n '^#define REJ' "$P" | cut -d: -f1); d=$(grep -n 'environment trust \*/' "$P" | cut -d: -f1)
{ echo '#include <stdio.h>'; echo '#include <string.h>'; echo '#include <stdint.h>'; echo '#include "hao/aot.h"'
  echo 'static const char *hao_cpu_names(uint64_t m, char *b, size_t n){ snprintf(b,n,"%#llx",(unsigned long long)m); return b; }'
  sed -n "${a},$((b-1))p" "$P"; sed -n "${c},$((d-1))p" "$P"; } > "$W/ext-check.c"
a=$(grep -n '    uint64_t gidx_sz = HAO_AOT_GIDX_SIZE(nents);' "$J" | cut -d: -f1); b=$(grep -n '    memcpy(q, buf, (size_t)h.code_size);' "$J" | cut -d: -f1)
sed -n "${a},${b}p" "$J" > "$W/ext-writer.inc"
cp "$(dirname "$0")/35-sim-harness.c" "$W/harness.c"
gcc -O1 -g -fsanitize=address,undefined -I"$T/include" -Wall -Wextra -Wno-unused-parameter -Wno-unused-label -Wno-misleading-indentation -o "$W/harness" "$W/harness.c"
"$W/harness"
