#!/bin/bash
# GG-C2-PROBE-P6 (CORE2): Objective-C and Swift guests on P5Q through the HAO Penryn runtime (the same runtime
# as P5). 41 programs built from the upstream sources (tests/guest, tests/objc): Swift key paths, dynamic casts,
# metadata with layout strings, Float16 descriptions (65536 lines), Swift concurrency (async/await, task groups,
# actors, continuations, cancellation, native async callers), Objective-C metadata and protocols across
# images, IMP manipulation, blocks and bit fields across the guest/native bridge. Each runs under the JIT,
# --interp and an AOT cache made here; stdout and exit status must equal those of the upstream Ivy runtime on
# the iMac (addresses masked). Without installing anything.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P6 (diagnostic: full detail for a failing case) CORE2 runtime=e0422273+core2/penryn-p1@e1bb0f6(same libhao as P5) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond|test_fork|test_gmap|test_bridge|test_jitlock|stubfollow|test_native_callback|test_x86args|test_abi_layout|gg_c2_policy|gg_c2_cpu_profile|keypath|dyncast-O|dyncast-Onone|asyncnil-O|asyncnil-Onone|swiftmeta|f16desc|async-[0-9a-z-]+|objcmeta|objcproto|noswift|objcimp|blocks2|blocks|bitfields)"'

echo; echo "T0 traces of earlier probes (P1-P5, collector R1/R2)"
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
PASS=0; FAIL=0; CRASH=0; EXPECT=0; LIM=300
# watchdog: no probe process stays behind; killed with SIGKILL after LIM seconds (no crash report)
run() { "$@" & local p=$!; ( i=0; while [ $i -lt $LIM ]; do sleep 1; kill -0 $p 2>/dev/null || exit 0; i=$((i+1)); done; kill -9 $p ) >/dev/null 2>&1 & local w=$!; wait $p; local r=$?; wait $w 2>/dev/null; [ $r -ge 128 ] && CRASH=1; return $r; }
res() { if [ "$1" = ok ]; then PASS=$((PASS+1)); echo "  -> PASS"; else FAIL=$((FAIL+1)); echo "  -> FAIL ($2)"; fi; }
H="$T/p6/hao"; G="$T/g"; E="$T/exp"

echo; echo "T1 AOT caches made here for every guest binary (CPU profile 0)"
mkdir -m 700 "$T/aot"; ok=0; nb=0
for bin in $(cut -f2 "$G/PROGRAMS.tsv" | sort -u); do
  nb=$((nb+1)); out=$(run "$H" --aot --cache "$T/aot" "$G/$bin" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
  [ $rc = 0 ] && printf '%s\n' "$out" | grep -q 'CPU profile 0 (none)' && ok=$((ok+1)) || { echo "  $bin rc=$rc:"; printf '%s\n' "$out" | tail -8 | cut -c1-200 | sed 's/^/      /'; }
done
echo "  caches=$ok/$nb"
[ $ok = $nb ] && res ok || res fail "AOT generation $ok/$nb"

one() {  # name binary env args: JIT, --interp and AOT against the expected stdout and exit status
  local nm=$1 bin=$2 env=$3 args=$4 m r st="" bad=0 o e=() a=() det=""
  [ "$env" != - ] && e=($env); [ "$args" != - ] && a=($args)
  t0=$(date +%s)
  for m in jit interp aot; do
    o="$T/tmp/$nm.$m"
    case $m in
      jit) set -- env HAO_NO_AOT=1 "$H" ;;
      interp) set -- env HAO_NO_AOT=1 "$H" --interp ;;
      aot) set -- env HAO_CACHE="$T/aot" HAO_VERBOSE=1 "$H" ;;
    esac
    ( cd "$G" && run env ${e[@]+"${e[@]}"} "$@" "./$bin" ${a[@]+"${a[@]}"} >"$o.raw" 2>"$o.err"; echo $? >"$o.rc" )
    r=$(cat "$o.rc"); [ "$r" -ge 128 ] && [ "$r" != "$(cat "$E/$nm.rc")" ] && CRASH=1
    sed -E 's/0x[0-9a-f]{8,}/0xADDR/g' "$o.raw" >"$o.out"
    if [ "$r" = "$(cat "$E/$nm.rc")" ] && cmp -s "$E/$nm.out" "$o.out" && grep -q 'emit_unguarded=0' "$o.err" \
       && { [ $m != aot ] || grep -q 'AOT cache .* loaded' "$o.err"; }; then st="$st $m=SAME"
    else st="$st $m=DIFF(rc=$r)"; bad=1
      det="$det
    --- $nm $m: rc=$r (expected $(cat "$E/$nm.rc")), stdout lines $(wc -l < "$o.out" | tr -d ' ') (expected $(wc -l < "$E/$nm.out" | tr -d ' '))
    diff expected/got (first 14 lines):
$(diff "$E/$nm.out" "$o.out" | head -14 | cut -c1-170 | sed 's/^/      /')
    hao stderr (last 25 lines):
$(grep -v '^hao: AOT cache' "$o.err" | tail -25 | cut -c1-220 | sed 's/^/      /')"
    fi
  done
  t1=$(date +%s)
  printf '  %-26s%s secs=%s\n' "$nm" "$st" "$((t1-t0))"
  [ -n "$det" ] && printf '%s\n' "$det"
  [ $bad = 0 ] && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "  -> FAIL ($nm)"; }
}
export HAO_GG_C2_STATS=1
sec=
while IFS=$'\t' read -r nm bin env args; do
  case $nm in async-*) s="T3 Swift concurrency: async/await, task groups, actors, continuations, cancellation, native async callers" ;;
    objc*|noswift|blocks*|bitfields) s="T4 Objective-C: metadata, protocols across images, IMPs, blocks and bit fields across the bridge" ;;
    *) s="T2 Swift: key paths, dynamic casts, metadata with layout strings, Float16 descriptions, async nil" ;; esac
  [ "$s" != "$sec" ] && { echo; echo "$s"; sec=$s; }
  one "$nm" "$bin" "$env" "$args" </dev/null
done < "$G/PROGRAMS.tsv"
echo "  (each line: JIT, --interp and AOT against the upstream Ivy runtime's output on the iMac; nothing unguarded)"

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
echo; echo "SUMMARY pass=$PASS fail=$FAIL (expected: pass=42 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 42 ] && [ $n = 0 ] && echo "RESULT P6 PASS" || echo "RESULT P6 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
