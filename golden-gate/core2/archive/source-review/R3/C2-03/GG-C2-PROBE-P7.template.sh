#!/bin/bash
# GG-C2-PROBE-P7 (CORE2): the boundary between HAO and the native foundation on P5Q. T1 runs the 42 P6 guest
# programs once more under the JIT (same runtime as P5/P6), now with blocks2 section 5, and records every
# native x86_64 image the HAO process loads for them (dyld's own list). T2 counts, in that boundary and in the
# whole dyld shared cache this CPU loads, the instructions Q9300 lacks: SSE4.2 and POPCNT (MouSSE traps and
# emulates them), LZCNT/TZCNT (run silently as BSR/BSF), AVX/BMI/AVX-512/AES/MOVBE/RDRAND/XSAVE (SIGILL), with
# the functions that hold them named for the boundary images. Static presence: code behind a CPU dispatch is
# counted too. T3 checks HAO's own files and the guests' native helpers. Read-only; nothing installed.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P7 CORE2 runtime=e0422273+core2/penryn-p1@e1bb0f6(same libhao as P5/P6) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond|test_fork|test_gmap|test_bridge|test_jitlock|stubfollow|test_native_callback|test_x86args|test_abi_layout|gg_c2_policy|gg_c2_cpu_profile|gg_c2_isa_boundary|keypath|dyncast-O|dyncast-Onone|asyncnil-O|asyncnil-Onone|swiftmeta|f16desc|async-[0-9a-z-]+|objcmeta|objcproto|noswift|objcimp|blocks2|blocks|bitfields)"'

echo; echo "T0 traces of earlier probes (P1-P6, collector R1/R2)"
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
H="$T/p6/hao"; G="$T/g"; E="$T/exp"; X="$T/bin/gg_c2_isa_boundary"

echo; echo "T1 native images HAO loads for the guests (42 programs under the JIT, dyld's list)"
ok=0; np=0; : > "$T/libs.raw"
while IFS=$'\t' read -r nm bin env args; do
  np=$((np+1)); e=(); a=(); [ "$env" != - ] && e=($env); [ "$args" != - ] && a=($args); o="$T/tmp/$nm"
  ( cd "$G" && run env ${e[@]+"${e[@]}"} DYLD_PRINT_LIBRARIES=1 HAO_NO_AOT=1 "$H" "./$bin" ${a[@]+"${a[@]}"} >"$o.raw" 2>"$o.err"; echo $? >"$o.rc" ) </dev/null
  r=$(cat "$o.rc"); [ "$r" -ge 128 ] && [ "$r" != "$(cat "$E/$nm.rc")" ] && CRASH=1
  sed -E 's/0x[0-9a-f]{8,}/0xADDR/g' "$o.raw" >"$o.out"
  if [ "$r" = "$(cat "$E/$nm.rc")" ] && cmp -s "$E/$nm.out" "$o.out" && grep -q 'emit_unguarded=0' "$o.err"; then
    ok=$((ok+1)); [ "$nm" = blocks2-t5 ] && echo "  blocks2-t5 (back after GG-C2-ISS-026): SAME"
  else echo "  $nm: DIFF rc=$r $(diff "$E/$nm.out" "$o.out" | sed -n 2p | cut -c1-110)"; fi
  grep -E '^dyld\[[0-9]+\]: <[0-9A-F-]+> /' "$o.err" | sed -E 's/^dyld\[[0-9]+\]: <[^>]*> //' >>"$T/libs.raw"
done < "$G/PROGRAMS.tsv"
sort -u "$T/libs.raw" >"$T/libs.txt"
ncache=$(grep -cE '^/(System|usr/lib)/' "$T/libs.txt"); nown=$(grep -vcE '^/(System|usr/lib)/' "$T/libs.txt")
echo "  programs as expected: $ok/$np"
[ $ok = $np ] && res ok || res fail "programs $ok/$np"
echo "  native images loaded: $((ncache + nown)) ($ncache from the system, $nown from the kit: hao and the guests' helpers)"
core=0; for l in /usr/lib/libobjc.A.dylib /usr/lib/swift/libswiftCore.dylib CoreFoundation.framework/Versions/A/CoreFoundation Foundation.framework/Versions/C/Foundation; do grep -q "$l\$" "$T/libs.txt" && core=$((core+1)); done
[ $ncache -gt 20 ] && [ $core = 4 ] && res ok || res fail "boundary list ($ncache system images, core $core/4)"

echo; echo "T2 x86 census of the boundary and of the whole dyld shared cache this CPU loads"
LIM=600; run "$X" -list "$T/libs.txt" -cache >"$T/census.tsv" 2>"$T/census.err"; rc=$?; LIM=300
echo "CENSUS-BEGIN"; cat "$T/census.tsv"; echo "CENSUS-END"
avx2=$(sysctl -n hw.optional.avx2_0 2>/dev/null || echo 0); want=x86_64; [ "$avx2" = 1 ] && want=x86_64h
arch=$(awk -F'\t' '$1=="C"{n=split($2,w," "); print w[n]}' "$T/census.tsv")
awk -F'\t' -v want="$want" -v arch="$arch" -v out42="$T/top42" -v outil="$T/topil" '
function cls(t, k,  a) { split(t, a, "/"); return a[k] }
$1=="T" { tag=$2; sub(/ .*/, "", tag); T[tag]=$0 }
$1=="B" { nb++; n=split($2, p, "/"); nm=p[n]; f42=cls($7,2)+cls($8,2); fil=cls($10,2)+cls($11,2)+cls($12,2)+cls($13,2)+cls($14,2)+cls($15,2)+cls($16,2)+cls($17,2)
          if (f42) { m42++; L42[m42]=sprintf("%08d %-34s sse42=%s popcnt=%s (insns/funcs)", f42, nm, $7, $8) }
          if (fil) { mil++; LIL[mil]=sprintf("%08d %-34s avx=%s bmi=%s evex=%s aes=%s movbe=%s rdrand=%s xstate=%s", fil, nm, $10, $11, $12, $13, $14, $15, $16) }
          if (cls($9,2)) { mlz++; flz+=cls($9,2) } }
END {
  printf "  dyld cache: %s (expected for this CPU: %s)\n", arch, want
  split(T["TOTAL-CACHE"], c, "\t"); split(T["TOTAL-BOUNDARY"], b, "\t")
  printf "  whole cache: %s; %.0f MB of code, %.1f M instructions, %d functions, desync %d\n", c[2], c[3]/1048576, c[4]/1e6, c[5], c[6]
  printf "    sse42=%s popcnt=%s lztz=%s avx=%s bmi=%s evex=%s aes=%s movbe=%s rdrand=%s xstate=%s adx=%s (insns/funcs)\n", c[7], c[8], c[9], c[10], c[11], c[12], c[13], c[14], c[15], c[16], c[17]
  printf "  boundary: %s; %.0f MB of code, %d functions, desync %d\n", b[2], b[3]/1048576, b[5], b[6]
  printf "    sse42=%s popcnt=%s lztz=%s avx=%s bmi=%s evex=%s aes=%s movbe=%s rdrand=%s xstate=%s adx=%s (insns/funcs)\n", b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15], b[16], b[17]
  printf "  boundary images with SSE4.2/POPCNT (MouSSE on P5Q): %d\n", m42
  for (k = 1; k <= m42; k++) print L42[k] > out42
  printf "  boundary images with AVX/BMI/AVX-512/AES/MOVBE/RDRAND/XSAVE (SIGILL if run on Q9300): %d\n", mil
  for (k = 1; k <= mil; k++) print LIL[k] > outil
  printf "  boundary images with LZCNT/TZCNT (silently BSR/BSF on Q9300): %d (%d functions)\n", mlz, flz
  bad = (c[5] > 0 && c[6] / c[5] < 0.01) ? 0 : 1
  print (arch == want && !bad && b[2] != "" ? "OK" : "BAD") > "/dev/stderr"
}' "$T/census.tsv" 2>"$T/census.sum"
touch "$T/top42" "$T/topil"
echo "  top boundary images with SSE4.2/POPCNT, by functions:"; sort -r "$T/top42" | head -12 | cut -c10- | sed 's/^/    /'
echo "  top boundary images with SIGILL classes, by functions:"; sort -r "$T/topil" | head -12 | cut -c10- | sed 's/^/    /'
[ $rc = 0 ] && [ "$(tail -1 "$T/census.sum")" = OK ] && res ok || res fail "census rc=$rc $(tail -1 "$T/census.sum") $(head -c 200 "$T/census.err")"

echo; echo "T3 HAO's own files and the guests' native helpers (Penryn builds: no SSE4.2/POPCNT)"
own=$(grep -vE '^/(System|usr/lib)/' "$T/libs.txt" | tr '\n' ' ')
"$X" -files $own >"$T/own.tsv" 2>&1
grep "^I" "$T/own.tsv" | awk -F'\t' '{n=split($2,p,"/"); printf "  %-30s sse42=%s popcnt=%s lztz=%s avx=%s evex=%s xstate=%s\n", p[n], $7, $8, $9, $10, $12, $16}'
s42=$(awk -F'\t' '$1=="T"{split($7,a,"/"); split($8,b,"/"); print a[1]+b[1]}' "$T/own.tsv")
echo "  (avx/evex/xstate/lztz in libhao: the CPU-guarded sites known since P1/P4)"
[ "$s42" = 0 ] && res ok || res fail "SSE4.2/POPCNT in own files: $s42"

echo; echo "T4 native safety nets loaded (information)"
kextstat -l 2>/dev/null | grep -iE 'mousse|telemetrap|cryptexfixup' | awk '{print "  " $6 " " $7}' | sed 's/[()]//g'
[ -z "$(kextstat -l 2>/dev/null | grep -iE 'mousse|telemetrap')" ] && echo "  (none listed)"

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
echo; echo "SUMMARY pass=$PASS fail=$FAIL (expected: pass=4 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 4 ] && [ $n = 0 ] && echo "RESULT P7 PASS" || echo "RESULT P7 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
