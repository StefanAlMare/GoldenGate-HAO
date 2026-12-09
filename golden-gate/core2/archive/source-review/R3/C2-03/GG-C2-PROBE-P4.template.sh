#!/bin/bash
# GG-C2-PROBE-P4 (CORE2): concurrency and ABI-boundary qualification of the HAO Penryn runtime on P5Q: the upstream
# host tests for fork under held locks, lock-free tables, JIT/thunk areas under contention, the JIT <-> interpreter
# crossing when the code cache is full, entry stubs, native callbacks, x86_64 stack arguments and type layouts.
# Without installing anything.
# Runs from stdin over SSH. Everything lives in a temporary directory $TMPDIR/ggc2.XXXXXX, removed at the end.
# Writes nothing in /usr, /Library, EFI or another volume; HAO_CACHE points into the temporary directory.
# Rule R-C2-01: first checks the traces of the earlier probes, then checks at the end that this one left none.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P4 CORE2 runtime=e0422273+core2/penryn-p1@b611f45(P1+P2+P3, same libhao as P3) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond|test_fork|test_gmap|test_bridge|test_jitlock|stubfollow|test_native_callback|test_x86args|test_abi_layout)"'

echo; echo "T0 traces of earlier probes (P1-P3, collector R1/R2)"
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
ORIG_TMPDIR="${TMPDIR:-/tmp}"
export TMPDIR="$T/tmp/"; mkdir -p "$TMPDIR"   # the tests' own temporary files stay inside the probe directory
export HAO_GG_C2_STATS=1
PASS=0; FAIL=0; CRASH=0; EXPECT=0; LIM=180
# watchdog: no probe process stays behind; killed with SIGKILL after LIM seconds (no crash report)
run() { "$@" & local p=$!; ( i=0; while [ $i -lt $LIM ]; do sleep 1; kill -0 $p 2>/dev/null || exit 0; i=$((i+1)); done; kill -9 $p ) >/dev/null 2>&1 & local w=$!; wait $p; local r=$?; wait $w 2>/dev/null; [ $r -ge 128 ] && CRASH=1; return $r; }
res() { if [ "$1" = ok ]; then PASS=$((PASS+1)); echo "  -> PASS"; else FAIL=$((FAIL+1)); echo "  -> FAIL ($2)"; fi; }
H="$T/p4/hao"; G="$T/guest"
EXP='crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9'

echo; echo "T1 JIT Penryn: CRC32C + CMGT .2D + CNT + CASP (CRC32 and PCMPGTQ go to the interpreter; nothing unguarded)"
t0=$(date +%s); out=$(run "$H" "$G/gg_c2_guest_smoke" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
line=$(printf '%s\n' "$out" | grep -v '^hao: gg-c2' | tail -1); st=$(printf '%s\n' "$out" | grep '^hao: gg-c2' | tail -1)
echo "  rc=$rc secs=$((t1-t0)) out=$line"; echo "  $st"
dec=$(printf '%s' "$st" | sed -n 's/.*jit_declined=\([0-9]*\).*/\1/p'); ung=$(printf '%s' "$st" | sed -n 's/.*emit_unguarded=\([0-9]*\).*/\1/p')
[ $rc = 0 ] && [ "$line" = "$EXP" ] && [ "${dec:-0}" -ge 1 ] && [ "$ung" = 0 ] && res ok || res fail "expected: $EXP, jit_declined>=1, emit_unguarded=0"

echo; echo "T2 upstream tests/host/fork.c: 300 forks while worker threads hold the JIT, thunk, signature, bridge,"
echo "   signal-disposition and name-index locks; every child translates, makes thunks and exits 0"
LIM=600
t0=$(date +%s); out=$(run "$T/p4/test_fork" 300 all 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1 | cut -c1-200)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q 'forks=300 ok=300 hung=0 bad=0' && res ok || res fail "fork"
LIM=180

one() {  # name pattern cmd...: one upstream check, PASS when rc=0 and the last line matches
  local nm=$1 pat=$2; shift 2
  t0=$(date +%s); out=$(run "$@" 2>"$T/tmp/$nm.err"); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
  echo "  $nm rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1 | cut -c1-170)"
  [ $rc = 0 ] && printf '%s\n' "$out" | tail -1 | grep -qE -- "$pat" && { [ -z "${CHK:-}" ] || eval "$CHK"; } && res ok || res fail "$nm${CHK:+ ($CHK)}"
}

echo; echo "T3 upstream tests/host/gmap.c: lock-free reads while hao's maps grow, fork"
one gmap 'PASS' "$T/p4/test_gmap"

echo; echo "T4 upstream tests/host/bridge.c: bridge plan table, lock-free reads while it grows, nested callbacks"
one bridge 'PASS' "$T/p4/test_bridge"

echo; echo "T5 upstream tests/host/jitlock.c: signature/closure thunk pools under contention; full code cache (8 MB)"
CHK='grep -q "REFUSED callback" "$T/tmp/sigs.err" && ! grep -q "signature thunk area full" "$T/tmp/sigs.err"'
one sigs '-> PASS$' "$T/p4/test_jitlock" sigs "$T/p4/callbacks.dylib"
CHK=
EXPECT=$((EXPECT+1))   # by design the sigs check forks a child that must die of SIGABRT (inherited refusal): its crash report is awaited and removed below
echo "  note: the sigs check ends a forked child with SIGABRT on purpose; its crash report is removed at the end"
one closure-20000 '-> PASS$' "$T/p4/test_jitlock" closure 20000
one closure-60000 '-> PASS$' "$T/p4/test_jitlock" closure 60000
export HAO_JIT_CACHE_MB=8
CHK='[ "$(grep -c "code cache full (8 MB" "$T/tmp/full.err")" = 1 ]'
one full '-> PASS$' "$T/p4/test_jitlock" full 20000
CHK=
unset HAO_JIT_CACHE_MB

echo; echo "T6 upstream tests/host/stubfollow.c: every entry-stub kind"
one stubfollow 'PASS' "$T/p4/stubfollow"

echo; echo "T7 ABI boundaries: native callback contracts, x86_64 stack-argument slots, type-encoding layouts against clang"
one native_callback 'OK \(0 failures\)' "$T/p4/test_native_callback"
one x86args 'PASS' "$T/p4/test_x86args"
one abi_layout '^PASS: 0 of' "$T/p4/test_abi_layout"

TT=$T; cleanup; T=; export TMPDIR="$ORIG_TMPDIR"
echo; echo "ZERO TRACES (R-C2-01)"
n=0
cnt() { c=0; for f in "$DR"/*.ips "$DR"/Retired/*.ips; do [ -f "$f" ] || continue; [ "$(stat -f %m "$f")" -ge "$START" ] && grep -qE "$OURS" "$f" && c=$((c+1)); done; echo $c; }
if [ $CRASH = 1 ] || [ $EXPECT -gt 0 ]; then
  echo "  waiting for ReportCrash (intentional child aborts: $EXPECT; unexpected signal: $CRASH; max 40 s)"
  prev=-1; st=0; i=0
  while [ $i -lt 40 ]; do
    c=$(cnt); if [ "$c" = "$prev" ]; then st=$((st+1)); else st=0; fi; prev=$c
    [ $st -ge 3 ] && [ "$c" -ge "$EXPECT" ] && { [ $CRASH = 0 ] || [ $i -ge 12 ]; } && break
    sleep 1; i=$((i+1))
  done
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
echo; echo "SUMMARY pass=$PASS fail=$FAIL (expected: pass=12 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 12 ] && [ $n = 0 ] && echo "RESULT P4 PASS" || echo "RESULT P4 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
