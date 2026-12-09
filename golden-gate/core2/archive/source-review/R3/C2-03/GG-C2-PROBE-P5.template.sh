#!/bin/bash
# GG-C2-PROBE-P5 (CORE2, C2-04): AOT caches of the HAO Penryn runtime on P5Q. The caches this machine makes
# record CPU profile 0 and are byte for byte the ones the iMac makes with --cpu=baseline (release caches do not
# depend on the build machine); they load and run, nothing unguarded; caches made where SSE4.2 exists are
# refused by name and caches of another hao build (Ivy) are refused, the programs still running correctly;
# the upstream AOT policy test and CPU-profile test in their Penryn variants; hao_aot_load under concurrent
# translation (upstream tests/host/jitlock.c aot). Without installing anything.
# Runs from stdin over SSH. Everything lives in a temporary directory $TMPDIR/ggc2.XXXXXX, removed at the end.
# Writes nothing in /usr, /Library, EFI or another volume; HAO_CACHE points into the temporary directory.
# Rule R-C2-01: first checks the traces of the earlier probes, then checks at the end that this one left none.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P5 CORE2 runtime=e0422273+core2/penryn-p1@e1bb0f6(P1+P2+P3+C2-04 AOT) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond|test_fork|test_gmap|test_bridge|test_jitlock|stubfollow|test_native_callback|test_x86args|test_abi_layout|gg_c2_policy|gg_c2_cpu_profile)"'

echo; echo "T0 traces of earlier probes (P1-P4, collector R1/R2)"
old=0
for f in "$DR"/*.ips "$DR"/Retired/*.ips; do
  [ -f "$f" ] || continue
  if grep -qE "$OURS" "$f"; then echo "  earlier probe report: $(basename "$f") -> removed"; rm -f -- "$f"; old=$((old+1)); fi
done
for d in "${TMPDIR:-/tmp}"/ggc2.?????? /tmp/ggc2.??????; do [ -d "$d" ] && { echo "  earlier temp dir: $d -> removed"; rm -rf -- "$d"; old=$((old+1)); }; done
CACHE_PRE=no; [ -e "$HOME/Library/Caches/hao" ] && CACHE_PRE=yes && echo "  note: ~/Library/Caches/hao exists (not created by this probe; left as is)"
echo "  earlier_traces_removed=$old"

T=$(mktemp -d "${TMPDIR:-/tmp}/ggc2.XXXXXX") || { echo "FAIL mktemp"; exit 1; }
T=$(cd "$T" && pwd -P) || { echo "FAIL tempdir"; exit 1; }   # canonical: hao's trust rules refuse "//" and symlinked paths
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
H="$T/p5/hao"; G="$T/guest"; K="$T/caches"
GUESTS="gg_c2_guest_smoke gg_c2_guest_atomic16 gg_c2_guest_ro16"
EXP='crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9'
right() {  # guest last-line: the program's own answer is the correct one
  case $1 in
    gg_c2_guest_smoke) [ "$2" = "$EXP" ] ;;
    gg_c2_guest_atomic16) printf '%s' "$2" | grep -qE '^torn=0 .* PASS$' ;;
    *) printf '%s' "$2" | grep -qE ' bad=0 PASS$' ;;
  esac
}
guest_run() {  # cache-dir guest -> rc, line, err (stderr+stdout of hao), st (gg-c2 counters)
  err=$(run env HAO_CACHE="$1" HAO_VERBOSE=1 "$H" "$G/$2" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
  line=$(printf '%s\n' "$err" | grep -v '^hao' | tail -1); st=$(printf '%s\n' "$err" | grep '^hao: gg-c2' | tail -1)
}

echo; echo "T1 hao --aot on this machine: CPU profile 0 recorded, and the file is byte for byte the one the iMac"
echo "   made with --cpu=baseline (the release profile does not depend on the build machine)"
mkdir -m 700 "$T/c"
for g in $GUESTS; do
  out=$(run "$H" --aot --cache "$T/c" "$G/$g" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
  f=$(printf '%s\n' "$out" | sed -n 's|.*-> .*/\([0-9a-f]*\.aot\)$|\1|p' | tail -1)
  echo "  $g rc=$rc $(printf '%s\n' "$out" | grep -o 'CPU profile [^,]*' | head -1) file=$f"
  [ $rc = 0 ] && printf '%s\n' "$out" | grep -q 'CPU profile 0 (none)' && [ -n "$f" ] && cmp -s "$T/c/$f" "$K/base/$f" && res ok || res fail "$g: rc, profile 0 or identity with the iMac's baseline cache"
done

echo; echo "T2 the programs run from this machine's caches: loaded, correct answer, nothing unguarded"
for g in $GUESTS; do
  guest_run "$T/c" "$g"
  echo "  $g rc=$rc $(printf '%s\n' "$err" | grep -o 'loaded: [0-9]* blocks' | head -1) out=$line"; echo "  $st"
  [ $rc = 0 ] && printf '%s\n' "$err" | grep -q 'AOT cache .* loaded:' && ! printf '%s\n' "$err" | grep -q 'rejected:' && right "$g" "$line" \
    && printf '%s' "$st" | grep -q 'emit_unguarded=0' && res ok || res fail "$g with AOT"
done

echo; echo "T3 hao --aot --check: this machine's caches are valid"
ok=0
for g in $GUESTS; do
  out=$(run env HAO_CACHE="$T/c" "$H" --aot --check "$G/$g" 2>&1); rc=$?
  echo "  $g rc=$rc $(printf '%s\n' "$out" | grep -o ': valid\|: stale.*\|: missing' | head -1 | cut -c1-120)"
  [ $rc = 0 ] && printf '%s\n' "$out" | grep -q ': valid (' && ok=$((ok+1))
done
[ $ok = 3 ] && res ok || res fail "--check $ok/3"

echo; echo "T4 caches the iMac made for its own CPU (aes,pclmul,sse42,atom16): refused by name, the programs run correctly"
ok=0
for g in $GUESTS; do
  guest_run "$K/host" "$g"
  why=$(printf '%s\n' "$err" | grep -o 'rejected: .*' | head -1)
  echo "  $g rc=$rc $why | out=$line"
  [ $rc = 0 ] && [ "$why" = "rejected: translated for CPU features this machine lacks: aes,pclmul,sse42,atom16" ] \
    && ! printf '%s\n' "$err" | grep -q 'loaded:' && right "$g" "$line" && printf '%s' "$st" | grep -q 'emit_unguarded=0' && ok=$((ok+1))
done
[ $ok = 3 ] && res ok || res fail "host-profile caches $ok/3"

echo; echo "T5 caches of another hao build (Ivy, x86-64-v2): refused, the programs run correctly"
ok=0
for g in $GUESTS; do
  guest_run "$K/ivy" "$g"
  why=$(printf '%s\n' "$err" | grep -o 'rejected: .*' | head -1)
  echo "  $g rc=$rc $why | out=$line"
  [ $rc = 0 ] && [ "$why" = "rejected: generated by another hao build" ] && ! printf '%s\n' "$err" | grep -q 'loaded:' && right "$g" "$line" && ok=$((ok+1))
done
[ $ok = 3 ] && res ok || res fail "Ivy-build caches $ok/3"

one() {  # name pattern cmd...: PASS when rc=0 and the last line matches
  local nm=$1 pat=$2; shift 2
  t0=$(date +%s); out=$(run "$@" 2>"$T/tmp/$nm.err"); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
  echo "  $nm rc=$rc secs=$((t1-t0)) $(printf '%s\n' "$out" | tail -1 | cut -c1-190)"
  [ $rc = 0 ] && printf '%s\n' "$out" | tail -1 | grep -qE -- "$pat" && res ok || res fail "$nm"
}

echo; echo "T6 upstream tests/aot/policy.c, Penryn variant: cache validation, directory trust, CPU words (Q9300 = baseline = none),"
echo "   200000 mutated cache headers"
mkdir -m 755 "$T/ut"
one policy '^PASS policy: [0-9]+ checks passed, 0 failed$' "$T/p5/gg_c2_policy" "$T/ut"

echo; echo "T7 upstream tests/aot/cpu_profile.c, Penryn variant: CRC32/CRC32C/CMGT .2D in the helper with the same state;"
echo "   the same bytes in JIT, AOT and fault-recovery emission; re-emission under the cache's profile"
one cpu_profile '^GG-C2 Penryn CPU profile: .* PASS$' "$T/p5/gg_c2_cpu_profile"

echo; echo "T8 upstream tests/host/jitlock.c aot: hao_aot_load of 40 copies of a program while 4 threads translate (3 runs)"
AG=/usr/bin/awk; file "$AG" 2>/dev/null | grep -q 'arm64' || AG="$G/gg_c2_guest_atomic16"
mkdir -m 700 "$T/aotc"
out=$(run "$H" --aot --cache "$T/aotc" "$AG" 2>&1); echo "  cache: $(printf '%s\n' "$out" | grep -o '[0-9]* blocks, .*CPU profile [^,]*' | head -1 | cut -c1-150)"
ok=0
for i in 1 2 3; do
  out=$(run env HAO_CACHE="$T/aotc" "$T/p5/test_jitlock" aot 40000 "$AG" 2>>"$T/tmp/aot.err"); rc=$?; [ $rc -ge 128 ] && CRASH=1
  echo "  run $i rc=$rc $(printf '%s\n' "$out" | tail -1 | cut -c1-170)"
  [ $rc = 0 ] && printf '%s\n' "$out" | tail -1 | grep -q -- '-> PASS$' && ok=$((ok+1))
done
[ $ok = 3 ] && res ok || res fail "aot $ok/3"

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
[ $FAIL = 0 ] && [ $PASS = 12 ] && [ $n = 0 ] && echo "RESULT P5 PASS" || echo "RESULT P5 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
