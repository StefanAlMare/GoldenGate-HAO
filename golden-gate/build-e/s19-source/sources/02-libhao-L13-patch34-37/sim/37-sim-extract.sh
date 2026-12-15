#!/bin/sh
# 37-sim: extracts, unchanged, the four functions of patch 37 from src/jit.c (argument: the tree)
J="$1/src/jit.c"
for f in aot_name aot_name_guest aot_name_for_output aot_put_file; do
  awk -v f="$f" '
    !on && $0 ~ ("^static [a-z0-9_ ]*[ *]" f "\\(") && $0 !~ /;$/ { on = 1 }
    on { print } on && /^}/ { exit }' "$J"
  echo
done | sed '/^static void aot_name_guest(/i static uint64_t aot_hdr_avail(const hao_image *im);'
