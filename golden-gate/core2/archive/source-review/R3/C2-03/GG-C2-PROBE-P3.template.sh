#!/bin/bash
# GG-C2-PROBE-P3 (CORE2): SIMD qualification of the HAO Penryn JIT on P5Q: the upstream translator tests (JIT against
# the interpreter) on the real Q9300, and the encoder-level guard (no instruction the CPU lacks is ever emitted).
# Without installing anything.
# Runs from stdin over SSH. Everything lives in a temporary directory $TMPDIR/ggc2.XXXXXX, removed at the end.
# Writes nothing in /usr, /Library, EFI or another volume; HAO_CACHE points into the temporary directory.
# Rule R-C2-01: first checks the traces of the earlier probes, then checks at the end that this one left none.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P3 CORE2 runtime=e0422273+core2/penryn-p1@b611f45(P1+P2+P3) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond)"'

echo; echo "T0 traces of earlier probes (P1, P2, collector R1/R2)"
old=0
for f in "$DR"/*.ips "$DR"/Retired/*.ips; do
  [ -f "$f" ] || continue
  if grep -qE "$OURS" "$f"; then echo "  earlier probe report: $(basename "$f") -> removed"; rm -f -- "$f"; old=$((old+1)); fi
done
for d in "${TMPDIR:-/tmp}"/ggc2.?????? /tmp/ggc2.??????; do [ -d "$d" ] && { echo "  earlier temp dir: $d -> removed"; rm -rf -- "$d"; old=$((old+1)); }; done
CACHE_PRE=no; [ -e "$HOME/Library/Caches/hao" ] && CACHE_PRE=yes && echo "  note: ~/Library/Caches/hao exists (not created by this probe; left as is)"
echo "  earlier_traces_removed=$old"

T=$(mktemp -d "${TMPDIR:-/tmp}/ggc2.XXXXXX") || { echo "FAIL mktemp"; exit 1; }
cleanup() { [ -n "$T" ] && [ -d "$T" ] && case "$T" in */ggc2.??????) rm -rf -- "$T";; esac; }
trap cleanup EXIT
KIT='@@KIT_B64@@'
printf '%s' "$KIT" | base64 -D | tar -xzf - -C "$T" || { echo "FAIL kit extract"; exit 1; }
( cd "$T" && shasum -a 256 -c MANIFEST.sha256 >/dev/null ) && echo "kit_manifest=OK" || { echo "kit_manifest=FAIL"; exit 1; }
export HAO_CACHE="$T/cache"; mkdir -p "$HAO_CACHE"
export HAO_GG_C2_STATS=1
PASS=0; FAIL=0; CRASH=0; LIM=180
# watchdog: no probe process stays behind; killed with SIGKILL after LIM seconds (no crash report)
run() { "$@" & local p=$!; ( i=0; while [ $i -lt $LIM ]; do sleep 1; kill -0 $p 2>/dev/null || exit 0; i=$((i+1)); done; kill -9 $p ) >/dev/null 2>&1 & local w=$!; wait $p; local r=$?; wait $w 2>/dev/null; [ $r -ge 128 ] && CRASH=1; return $r; }
res() { if [ "$1" = ok ]; then PASS=$((PASS+1)); echo "  -> PASS"; else FAIL=$((FAIL+1)); echo "  -> FAIL ($2)"; fi; }
H="$T/p3/hao"; G="$T/guest"
EXP='crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9'

echo; echo "T1 JIT Penryn: CRC32C + CMGT .2D + CNT + CASP (CRC32 and PCMPGTQ go to the interpreter; nothing unguarded)"
t0=$(date +%s); out=$(run "$H" "$G/gg_c2_guest_smoke" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
line=$(printf '%s\n' "$out" | grep -v '^hao: gg-c2' | tail -1); st=$(printf '%s\n' "$out" | grep '^hao: gg-c2' | tail -1)
echo "  rc=$rc secs=$((t1-t0)) out=$line"; echo "  $st"
dec=$(printf '%s' "$st" | sed -n 's/.*jit_declined=\([0-9]*\).*/\1/p'); ung=$(printf '%s' "$st" | sed -n 's/.*emit_unguarded=\([0-9]*\).*/\1/p')
[ $rc = 0 ] && [ "$line" = "$EXP" ] && [ "${dec:-0}" -ge 1 ] && [ "$ung" = 0 ] && res ok || res fail "expected: $EXP, jit_declined>=1, emit_unguarded=0"

echo; echo "T2 interpreter Penryn, same program"
export HAO_INTERP=1
t0=$(date +%s); out=$(run "$H" "$G/gg_c2_guest_smoke" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
unset HAO_INTERP
line=$(printf '%s\n' "$out" | grep -v '^hao: gg-c2' | tail -1)
echo "  rc=$rc secs=$((t1-t0)) out=$line"
[ $rc = 0 ] && [ "$line" = "$EXP" ] && res ok || res fail "expected: $EXP"

echo; echo "T3 JIT: 128-bit atomics (LDP/STP pair + CASPAL), 4 threads, 2 times"
for i in 1 2; do
  t0=$(date +%s); out=$(run "$H" "$G/gg_c2_guest_atomic16" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
  line=$(printf '%s\n' "$out" | grep -v '^hao: gg-c2' | tail -1); echo "  run$i rc=$rc secs=$((t1-t0)) $line"
  [ $rc = 0 ] && printf '%s' "$line" | grep -q ' PASS$' && res ok || res fail "run$i"
done

echo; echo "T4 read-only memory: LDP/LDXP from __TEXT constants and an mprotect'ed page; PROT_NONE still faults"
for m in jit interp; do
  if [ $m = interp ]; then export HAO_INTERP=1; else unset HAO_INTERP; fi
  t0=$(date +%s); out=$(run "$H" "$G/gg_c2_guest_ro16" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
  line=$(printf '%s\n' "$out" | grep -v '^hao: gg-c2' | tail -1); st=$(printf '%s\n' "$out" | grep '^hao: gg-c2' | tail -1)
  echo "  $m rc=$rc secs=$((t1-t0)) $line"; echo "  $st"
  [ $rc = 0 ] && printf '%s' "$line" | grep -q ' PASS$' && printf '%s' "$st" | grep -q 'emit_unguarded=0' && res ok || res fail "$m"
done
unset HAO_INTERP

echo; echo "T5 upstream oracle (tests/oracle/atomic16.c): LSE2 pair atomicity, interpreter and JIT, register and SP base, read-only pages"
LIM=420
export ATOMIC16_SECONDS=15
t0=$(date +%s); out=$(run "$T/p3/oracle-atomic" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
unset ATOMIC16_SECONDS
printf '%s\n' "$out" | sed 's/^/  /' | tail -16; echo "  rc=$rc secs=$((t1-t0))"
[ $rc = 0 ] && printf '%s' "$out" | grep -q '^atomic16: OK' && res ok || res fail "oracle"

echo; echo "T6 upstream tests/aot/jit_vector.c (lab copy, cases unchanged): 1.25 M vector FP, shift, narrow/widen, tbl/ext,"
echo "   load/store cases, JIT against the interpreter on this CPU; result mismatches must be 0 (helper routing: informational)"
LIM=900
t0=$(date +%s); out=$(run "$T/p3/gg_c2_jit_vector" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
printf '%s\n' "$out" | grep -E '^jit vector:|^gg-c2:' | sed 's/^/  /'; printf '%s\n' "$out" | grep -E '^MISMATCH [0-9a-f]{8} ' | head -5 | sed 's/^/  /'
echo "  rc=$rc secs=$((t1-t0))   (iMac, Penryn feature word: result mismatches 0, helper-routing 56824)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q 'result mismatches (interpreter vs JIT) 0;' && res ok || res fail "jit_vector"
LIM=300

echo; echo "T7 upstream tests/aot/helper_descriptor.c: helper routing with full CPU/FP state"
t0=$(date +%s); out=$(run "$T/p3/test_helper_descriptor" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q 'PASS$' && res ok || res fail "helper_descriptor"

echo; echo "T8 upstream tests/aot/round16.c: half-precision rounding (2.58 M cases)"
t0=$(date +%s); out=$(run "$T/p3/test_round16" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q ', 0 mismatches' && res ok || res fail "round16"

echo; echo "T9 upstream tests/a64/test_imm_cond.c: immediate and condition decoding"
t0=$(date +%s); out=$(run "$T/p3/test_imm_cond" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q '^OK (0 failures)' && res ok || res fail "imm_cond"
LIM=180

TT=$T; cleanup; T=
echo; echo "ZERO TRACES (R-C2-01)"
n=0
cnt() { c=0; for f in "$DR"/*.ips "$DR"/Retired/*.ips; do [ -f "$f" ] || continue; [ "$(stat -f %m "$f")" -ge "$START" ] && grep -qE "$OURS" "$f" && c=$((c+1)); done; echo $c; }
if [ $CRASH = 1 ]; then
  echo "  a probe process ended by signal; waiting for ReportCrash (max 30 s)"
  prev=-1; st=0; i=0
  while [ $i -lt 30 ]; do c=$(cnt); if [ "$c" = "$prev" ]; then st=$((st+1)); else st=0; fi; prev=$c; [ $st -ge 5 ] && { [ "$c" -gt 0 ] || [ $i -ge 12 ]; } && break; sleep 1; i=$((i+1)); done
fi
for f in "$DR"/*.ips "$DR"/Retired/*.ips; do
  [ -f "$f" ] || continue
  [ "$(stat -f %m "$f")" -ge "$START" ] || continue
  if grep -qE "$OURS" "$f"; then
    echo "  crash report of this probe: $(basename "$f") $(grep -m1 -oE '"signal":"[A-Z]+"' "$f") -> removed"
    rm -f -- "$f"
  fi
done
[ "$(cnt)" = 0 ] || n=$((n+1))
if [ "$CACHE_PRE" = no ] && [ -e "$HOME/Library/Caches/hao" ]; then echo "  ~/Library/Caches/hao created by the probe -> removed"; rm -rf -- "$HOME/Library/Caches/hao"; fi
[ "$CACHE_PRE" = no ] && [ -e "$HOME/Library/Caches/hao" ] && n=$((n+1))
ls -d "${TMPDIR:-/tmp}"/ggc2.?????? /tmp/ggc2.?????? >/dev/null 2>&1 && n=$((n+1))
pgrep -f "$TT/" >/dev/null 2>&1 && { echo "  probe process still running"; n=$((n+1)); }   # only processes started from the kit
echo "  leftovers=$n"; [ $n = 0 ] && echo "  ZERO_TRACES_PASS" || echo "  ZERO_TRACES_FAIL"
echo; echo "SUMMARY pass=$PASS fail=$FAIL (expected: pass=11 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 11 ] && [ $n = 0 ] && echo "RESULT P3 PASS" || echo "RESULT P3 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
