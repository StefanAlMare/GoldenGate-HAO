#!/bin/bash
# GG-C2 (CORE2) laboratory, iMac only: links the upstream host-only translator tests against the Penryn
# build with gg_c2_oracle_clear.c and runs them with the host's features and with the Penryn feature word.
# Usage: gg_c2_lab_p3.sh [build|run|all]
set -u
G=/Users/REDACTED/Desktop/Golden/GG-CORE2
R=$G/C2-02/hao-runtime-penryn; B=$G/C2-03/build/macos-26.0; L=$G/C2-03/build/lab; P=$G/C2-03/probe-src
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
CF=(-arch x86_64 -mmacosx-version-min=26.0 -march=penryn -include $G/C2-01/shim/gg_c2_sdk26_shim.h -std=gnu11 -O2
    -ffp-contract=off -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I$R/include -I$R/src -I$R/tests -mcx16 -DHAO_PROFILE_PENRYN)
build() {
  mkdir -p $L
  clang "${CF[@]}" -o $L/gg_c2_jit_vector $P/gg_c2_jit_vector_lab.c $P/gg_c2_oracle_clear.c $B/jit-vector.o $B/stubs_oracle.o $B/libhaocore.a &&
  clang "${CF[@]}" -o $L/test_helper_descriptor $R/tests/aot/helper_descriptor.c $P/gg_c2_oracle_clear.c $B/jit.o $B/stubs_oracle.o $B/libhaocore.a &&
  clang "${CF[@]}" -o $L/test_round16 $R/tests/aot/round16.c $P/gg_c2_oracle_clear.c $B/libhaocore.a &&
  clang "${CF[@]}" -o $L/oracle-atomic $R/tests/oracle/atomic16.c $P/gg_c2_oracle_clear.c $B/jit.o $B/stubs_oracle.o $B/libhaocore.a -lpthread || return 1
  for f in gg_c2_jit_vector test_helper_descriptor test_round16 oracle-atomic; do codesign -s - -f $L/$f 2>/dev/null; done
  rm -rf $L/*.dSYM; echo "lab build OK"
}
run() {
  for m in host penryn; do
    echo "== features: $m"
    for t in test_round16 test_helper_descriptor gg_c2_jit_vector; do
      s=$(date +%s); out=$(GG_C2_CLEAR=$m $L/$t 2>&1); rc=$?
      echo "$t rc=$rc secs=$(( $(date +%s)-s )) $(printf '%s\n' "$out" | grep -E 'gg-c2|round16:|helper descriptor:' | tail -1)"
    done
    GG_C2_CLEAR=$m ATOMIC16_SECONDS=10 $L/oracle-atomic 2>&1 | tail -1
  done
}
case "${1:-all}" in build) build;; run) run;; *) build && run;; esac
