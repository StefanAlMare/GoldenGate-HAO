#!/bin/bash
# GG-C2-PROBE-P9 (CORE2, C2-05): the Golden libhao on the Penryn profile, on P5Q. Same tests as P8 (T1-T9) with the
# Golden Gate libhao of Build E (series R3 01-05, 06 GENRES-BARE, 07 STUB-BINDER-QUIET) rebuilt over runtime revision 2
# (core2/golden-penryn-r1 @ 9518510), plus T10: the Golden patches' own checks (GENRES client against its native x86_64
# oracle under JIT, --interp and AOT; dyld_stub_binder line quiet while a really missing import is still reported).
# Below, the P8 description:
# GG-C2-PROBE-P8 (CORE2): runtime revision 2 on P5Q. Revision 2 translates inline what the Penryn JIT used to
# send to the interpreter: X-register LDP/STP with lock cmpxchg16b (GG-C2-ISS-016, GG-C2-PATCH-004) and the
# 64-bit lane compare CMGT .2D from SSE2 (GG-C2-ISS-019, GG-C2-PATCH-003). T1-T4 requalify it on the 42 P7
# guest runs (JIT, --interp, AOT against the upstream Ivy runtime's output). T5 runs the new guest pair16 and
# ro16 on this CPU, T6 the upstream atomic16, jit_vector and helper_descriptor tests linked against it, T7 times
# the same guests under the P5-P7 runtime and under revision 2. T8 repeats the P7 census with LZCNT (runs as
# BSR on Q9300: another result) and TZCNT (runs as BSF: the same result for nonzero inputs) counted apart.
# Read-only for the system; nothing installed.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P9 CORE2 runtime=e0422273+core2/golden-penryn-r1@9518510(Golden libhao, Penryn rev2) kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
DR="$HOME/Library/Logs/DiagnosticReports"
OURS='"procName" : "(hao|c-x86_64|c-arm64|sl-arm|sb-arm|gg_c2_guest_smoke|gg_c2_guest_atomic16|gg_c2_guest_ro16|gg_c2_guest_pair16|gg_c2_guest_bench|gg_c2_guest_work|oracle-atomic|gg-c2-cpuprobe|gg_c2_jit_vector|test_helper_descriptor|test_round16|test_imm_cond|test_fork|test_gmap|test_bridge|test_jitlock|stubfollow|test_native_callback|test_x86args|test_abi_layout|gg_c2_policy|gg_c2_cpu_profile|gg_c2_isa_boundary|keypath|dyncast-O|dyncast-Onone|asyncnil-O|asyncnil-Onone|swiftmeta|f16desc|async-[0-9a-z-]+|objcmeta|objcproto|noswift|objcimp|blocks2|blocks|bitfields)"'

echo; echo "T0 traces of earlier probes (P1-P8, collector R1/R2)"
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
KIT=
( cd "$T" && shasum -a 256 -c MANIFEST.sha256 >/dev/null ) && echo "kit_manifest=OK" || { echo "kit_manifest=FAIL"; exit 1; }
export HAO_CACHE="$T/cache"; mkdir -p "$HAO_CACHE"
ORIG_TMPDIR="${TMPDIR:-/tmp}"
export TMPDIR="$T/tmp/"; mkdir -p "$TMPDIR"   # the tests' own temporary files stay inside the probe directory
export HAO_GG_C2_STATS=1
PASS=0; FAIL=0; CRASH=0; EXPECT=0; LIM=300
# watchdog: no probe process stays behind; killed with SIGKILL after LIM seconds (no crash report)
run() { "$@" & local p=$!; ( i=0; while [ $i -lt $LIM ]; do sleep 1; kill -0 $p 2>/dev/null || exit 0; i=$((i+1)); done; kill -9 $p ) >/dev/null 2>&1 & local w=$!; wait $p; local r=$?; wait $w 2>/dev/null; [ $r -ge 128 ] && CRASH=1; return $r; }
res() { if [ "$1" = ok ]; then PASS=$((PASS+1)); echo "  -> PASS"; else FAIL=$((FAIL+1)); echo "  -> FAIL ($2)"; fi; }
H="$T/p8/hao"; H7="$T/p7/hao"; G="$T/g"; E="$T/exp"; U="$T/guest"; X="$T/bin/gg_c2_isa_boundary"
stat1() { for k in jit_declined emit_unguarded jit_ldp_faults ldp_sig_bad; do grep -m1 -oE "$k=[0-9]+" "$1"; done | tr '\n' ' '; }

echo; echo "T1 AOT caches made here for every guest binary (revision 2, CPU profile 0)"
mkdir -m 700 "$T/aot"; ok=0; nb=0
for bin in $(cut -f2 "$G/PROGRAMS.tsv" | sort -u); do
  nb=$((nb+1)); out=$(run "$H" --aot --cache "$T/aot" "$G/$bin" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
  [ $rc = 0 ] && printf '%s\n' "$out" | grep -q 'CPU profile 0 (none)' && ok=$((ok+1)) || echo "  $bin rc=$rc $(printf '%s\n' "$out" | tail -1 | cut -c1-150)"
done
echo "  caches=$ok/$nb"
[ $ok = $nb ] && res ok || res fail "AOT generation $ok/$nb"

: > "$T/libs.raw"; LDPF=0; DECL=0
one() {  # name binary env args: JIT, --interp and AOT against the expected stdout and exit status
  local nm=$1 bin=$2 env=$3 args=$4 m r st="" bad=0 o e=() a=()
  [ "$env" != - ] && e=($env); [ "$args" != - ] && a=($args)
  t0=$(date +%s)
  for m in jit interp aot; do
    o="$T/tmp/$nm.$m"
    case $m in
      jit) set -- env DYLD_PRINT_LIBRARIES=1 HAO_NO_AOT=1 "$H" ;;
      interp) set -- env HAO_NO_AOT=1 "$H" --interp ;;
      aot) set -- env HAO_CACHE="$T/aot" HAO_VERBOSE=1 "$H" ;;
    esac
    ( cd "$G" && run env ${e[@]+"${e[@]}"} "$@" "./$bin" ${a[@]+"${a[@]}"} >"$o.raw" 2>"$o.err"; echo $? >"$o.rc" )
    r=$(cat "$o.rc"); [ "$r" -ge 128 ] && [ "$r" != "$(cat "$E/$nm.rc")" ] && CRASH=1
    sed -E 's/0x[0-9a-f]{8,}/0xADDR/g' "$o.raw" >"$o.out"
    if [ "$r" = "$(cat "$E/$nm.rc")" ] && cmp -s "$E/$nm.out" "$o.out" && grep -q 'emit_unguarded=0' "$o.err" && grep -q 'ldp_sig_bad=0' "$o.err" \
       && { [ $m != aot ] || grep -q 'AOT cache .* loaded' "$o.err"; }; then st="$st $m=SAME"
    else st="$st $m=DIFF(rc=$r$(diff "$E/$nm.out" "$o.out" | sed -n 2p | cut -c1-90 | sed 's/^/ /'))"; bad=1; fi
  done
  grep -E '^dyld\[[0-9]+\]: <[0-9A-F-]+> /' "$T/tmp/$nm.jit.err" | sed -E 's/^dyld\[[0-9]+\]: <[^>]*> //' >>"$T/libs.raw"
  s=$(grep -m1 -oE 'jit_ldp_faults=[0-9]+' "$T/tmp/$nm.jit.err" | cut -d= -f2); LDPF=$((LDPF + ${s:-0}))
  s=$(grep -m1 -oE 'jit_declined=[0-9]+' "$T/tmp/$nm.jit.err" | cut -d= -f2); DECL=$((DECL + ${s:-0}))
  t1=$(date +%s)
  printf '  %-26s%s secs=%s\n' "$nm" "$st" "$((t1-t0))"
  [ $bad = 0 ] && PASS=$((PASS+1)) || { FAIL=$((FAIL+1)); echo "  -> FAIL ($nm)"; }
}
sec=
while IFS=$'\t' read -r nm bin env args; do
  case $nm in async-*) s="T3 Swift concurrency: async/await, task groups, actors, continuations, cancellation, native async callers" ;;
    objc*|noswift|blocks*|bitfields) s="T4 Objective-C: metadata, protocols across images, IMPs, blocks (incl. section 5) and bit fields" ;;
    *) s="T2 Swift: key paths, dynamic casts, metadata with layout strings, Float16 descriptions, async nil" ;; esac
  [ "$s" != "$sec" ] && { echo; echo "$s"; sec=$s; }
  one "$nm" "$bin" "$env" "$args" </dev/null
done < "$G/PROGRAMS.tsv"
echo "  (each line: JIT, --interp and AOT against the upstream Ivy runtime's output on the iMac; nothing unguarded)"
echo "  JIT, all programs: jit_declined=$DECL read-only LDP faults recovered=$LDPF"
sort -u "$T/libs.raw" >"$T/libs.txt"

echo; echo "T5 revision 2 on this CPU: guest pair16 (pair atomicity, writeback, read-only pages, CMGT .2D) and ro16"
for m in jit interp; do
  [ $m = jit ] && set -- "$H" || set -- "$H" --interp
  ( cd "$T/tmp" && run env HAO_NO_AOT=1 "$@" "$U/gg_c2_guest_pair16" >"$T/tmp/pair16.$m.out" 2>"$T/tmp/pair16.$m.err"; echo $? >"$T/tmp/pair16.$m.rc" ) </dev/null
  r=$(cat "$T/tmp/pair16.$m.rc"); echo "  pair16 $m: rc=$r $(stat1 "$T/tmp/pair16.$m.err")"; sed 's/^/    /' "$T/tmp/pair16.$m.out"
  [ "$r" = 0 ] && [ "$(tail -1 "$T/tmp/pair16.$m.out")" = "pair16 PASS" ] && [ "$(grep -c 'FAIL$' "$T/tmp/pair16.$m.out")" = 0 ] \
    && grep -q 'emit_unguarded=0' "$T/tmp/pair16.$m.err" && grep -q 'ldp_sig_bad=0' "$T/tmp/pair16.$m.err" && res ok || res fail "pair16 $m"
done
( cd "$T/tmp" && run env HAO_NO_AOT=1 "$H" "$U/gg_c2_guest_ro16" >"$T/tmp/ro16.out" 2>"$T/tmp/ro16.err"; echo $? >"$T/tmp/ro16.rc" ) </dev/null
r=$(cat "$T/tmp/ro16.rc"); echo "  ro16 jit: rc=$r $(stat1 "$T/tmp/ro16.err")"; sed 's/^/    /' "$T/tmp/ro16.out"
[ "$r" = 0 ] && grep -q 'PASS$' "$T/tmp/ro16.out" && grep -q 'ldp_sig_bad=0' "$T/tmp/ro16.err" && res ok || res fail "ro16"

echo; echo "T6 upstream translator tests linked against revision 2, on this CPU's features"
t0=$(date +%s); out=$(ATOMIC16_SECONDS=10 run "$T/lab/oracle-atomic" 2>&1); rc=$?; t1=$(date +%s)
printf '%s\n' "$out" | grep -E '^(control|jit|interp)|recovered|^atomic16:' | sed 's/^/  /'
rec=$(printf '%s\n' "$out" | grep -oE 'translated code: [0-9]+' | grep -oE '[0-9]+$')
echo "  oracle-atomic rc=$rc secs=$((t1-t0))   (SKIP = the race was not established, not a failure)"
[ $rc = 0 ] && printf '%s\n' "$out" | grep -q '^atomic16: OK' && [ "${rec:-0}" -ge 1 ] && res ok || res fail "oracle-atomic"
t0=$(date +%s); out=$(run "$T/lab/gg_c2_jit_vector" 2>&1); rc=$?; t1=$(date +%s)
printf '%s\n' "$out" | grep -E 'mismatches|gg-c2' | tail -2 | sed 's/^/  /'
echo "  jit_vector rc=$rc secs=$((t1-t0))   (iMac, Penryn feature word: 0 mismatches, helper routing 1028; before revision 2: 56824)"
[ $rc = 0 ] && printf '%s' "$out" | grep -q 'result mismatches (interpreter vs JIT) 0;' && res ok || res fail "jit_vector"
t0=$(date +%s); out=$(run "$T/lab/test_helper_descriptor" 2>&1); rc=$?; t1=$(date +%s)
printf '%s\n' "$out" | tail -1 | sed 's/^/  /'; echo "  helper_descriptor rc=$rc secs=$((t1-t0))"
[ $rc = 0 ] && printf '%s' "$out" | grep -q 'PASS$' && res ok || res fail "helper_descriptor"

echo; echo "T7 timings on this CPU: the same guests under the P5-P7 runtime and under revision 2 (JIT, best of 2, ms)"
ok=1
for g in bench work; do
  for rt in p7 p8; do
    best=; for k in 1 2; do
      o="$T/tmp/$g.$rt.$k"; a=(); [ $g = bench ] && a=(3)
      ( cd "$T/tmp" && run env HAO_NO_AOT=1 "$T/$rt/hao" "$U/gg_c2_guest_$g" ${a[@]+"${a[@]}"} >"$o.out" 2>"$o.err"; echo $? >"$o.rc" ) </dev/null
      [ "$(cat "$o.rc")" = 0 ] && cmp -s "$o.out" "$U/gg_c2_guest_$g.exp" || { ok=0; echo "  $g $rt run $k: rc=$(cat "$o.rc") output differs"; }
      ms=$(grep -m1 '^ms ' "$o.err")
      if [ $g = bench ]; then v=$(printf '%s' "$ms" | awk '{print $3+$5+$7}'); else v=$(printf '%s' "$ms" | awk '{print $2}'); fi
      if [ -z "$best" ] || awk -v a="$v" -v b="$best" 'BEGIN{exit !(a<b)}'; then best=$v; bl=$ms; bs=$o.err; fi
    done
    printf '  %-6s %-15s %-36s %s\n' "$g" "$([ $rt = p7 ] && echo 'P5-P7 runtime' || echo 'Golden+Penryn')" "$bl" "$(stat1 "$bs" | grep -oE '(jit_declined|jit_ldp_faults)=[0-9]+' | tr '\n' ' ')"
  done
done
echo "  (iMac, Penryn feature word: bench fib 26 -> 9 ms, pair 80 -> 32 ms, cmgt2d 1.4 -> 0.2 ms; work 283 -> 215 ms)"
[ $ok = 1 ] && res ok || res fail "timing runs: output"

echo; echo "T8 x86 census of the boundary (T2-T4, dyld's list) and of the whole dyld shared cache, LZCNT and TZCNT apart"
ncache=$(grep -cE '^/(System|usr/lib)/' "$T/libs.txt"); nown=$(grep -vcE '^/(System|usr/lib)/' "$T/libs.txt")
echo "  native images loaded: $((ncache + nown)) ($ncache from the system, $nown from the kit)"
LIM=600; run "$X" -list "$T/libs.txt" -cache >"$T/census.tsv" 2>"$T/census.err"; rc=$?; LIM=300
echo "CENSUS-BEGIN"; cat "$T/census.tsv"; echo "CENSUS-END"
avx2=$(sysctl -n hw.optional.avx2_0 2>/dev/null || echo 0); want=x86_64; [ "$avx2" = 1 ] && want=x86_64h
arch=$(awk -F'\t' '$1=="C"{n=split($2,w," "); print w[n]}' "$T/census.tsv")
awk -F'\t' -v want="$want" -v arch="$arch" -v outlz="$T/toplz" -v outtz="$T/toptz" '
function cls(t, k,  a) { split(t, a, "/"); return a[k] }
$1=="T" { tag=$2; sub(/ .*/, "", tag); T[tag]=$0 }
$1=="B" { n=split($2, p, "/"); nm=p[n]
          if (cls($18,2)) { mlz++; LZ[mlz]=sprintf("%08d %-34s lzcnt=%s tzcnt=%s (insns/funcs)", cls($18,2), nm, $18, $19) }
          if (cls($19,2)) { mtz++; TZ[mtz]=sprintf("%08d %-34s tzcnt=%s", cls($19,2), nm, $19) } }
END {
  printf "  dyld cache: %s (expected for this CPU: %s)\n", arch, want
  split(T["TOTAL-CACHE"], c, "\t"); split(T["TOTAL-BOUNDARY"], b, "\t")
  printf "  whole cache: %s; %d functions, desync %d\n", c[2], c[5], c[6]
  printf "    lzcnt=%s tzcnt=%s (P7 lztz=%s) sse42=%s popcnt=%s (insns/funcs)\n", c[18], c[19], c[9], c[7], c[8]
  printf "  boundary: %s; %d functions, desync %d\n", b[2], b[5], b[6]
  printf "    lzcnt=%s tzcnt=%s (P7 lztz=%s) sse42=%s popcnt=%s (insns/funcs)\n", b[18], b[19], b[9], b[7], b[8]
  printf "  boundary images with LZCNT (runs as BSR on Q9300: another result unless behind a CPU check): %d\n", mlz
  for (k = 1; k <= mlz; k++) print LZ[k] > outlz
  printf "  boundary images with TZCNT (runs as BSF: same result for nonzero inputs): %d\n", mtz
  for (k = 1; k <= mtz; k++) print TZ[k] > outtz
  split(c[9], l, "/"); split(c[18], z, "/"); split(c[19], y, "/")
  bad = (c[5] > 0 && c[6] / c[5] < 0.01) ? 0 : 1
  if (l[1] != z[1] + y[1]) bad = 1
  print (arch == want && !bad && b[2] != "" ? "OK" : "BAD") > "/dev/stderr"
}' "$T/census.tsv" 2>"$T/census.sum"
touch "$T/toplz" "$T/toptz"
echo "  boundary images with LZCNT, by functions:"; sort -r "$T/toplz" | head -15 | cut -c10- | sed 's/^/    /'
echo "  boundary functions with LZCNT (first 40 by count):"
awk -F'\t' '$1=="F" && $5 ~ /lzcnt=/ { s=$5; sub(/.*lzcnt=/, "", s); sub(/ .*/, "", s); printf "%06d %-30s %s\n", s, $2, $4 }' "$T/census.tsv" \
  | sort -r | head -40 | awk '{ n=$1+0; $1=""; printf "    lzcnt=%-4d%s\n", n, $0 }'
echo "  boundary images with TZCNT, by functions (first 8):"; sort -r "$T/toptz" | head -8 | cut -c10- | sed 's/^/    /'
[ $rc = 0 ] && [ "$(tail -1 "$T/census.sum")" = OK ] && res ok || res fail "census rc=$rc $(tail -1 "$T/census.sum") $(head -c 200 "$T/census.err")"

echo; echo "T9 HAO's own files (revision 2) and the guests' native helpers (Penryn builds: no SSE4.2/POPCNT)"
own=$(grep -vE '^/(System|usr/lib)/' "$T/libs.txt" | tr '\n' ' ')
"$X" -files $own "$T/p8/hao" "$T/p8/libhao.dylib" "$T/p8/libhao_identity.dylib" "$T/p8/libhao_swift_compat.dylib" >"$T/own.tsv" 2>&1
grep "^I" "$T/own.tsv" | sort -u -t$'\t' -k2,2 | awk -F'\t' '{n=split($2,p,"/"); printf "  %-30s sse42=%s popcnt=%s lzcnt=%s tzcnt=%s avx=%s evex=%s xstate=%s\n", p[n], $7, $8, $18, $19, $10, $12, $16}'
s42=$(awk -F'\t' '$1=="T"{split($7,a,"/"); split($8,b,"/"); print a[1]+b[1]}' "$T/own.tsv")
echo "  (avx/evex/xstate/lzcnt/tzcnt in libhao: the CPU-guarded sites known since P1/P4)"
[ "$s42" = 0 ] && res ok || res fail "SSE4.2/POPCNT in own files: $s42"

echo; echo "T10 the Golden patches on this CPU: GENRES (06) against the native oracle, STUB-BINDER-QUIET (07)"
FX="$T/fx"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
gr() { local w=$1 k=$2; shift 2; local c=()
  case $w in oracle) c=("$FX/c-x86_64");; jit) c=(env HAO_NO_AOT=1 "$H" -- "$FX/c-arm64");; interp) c=(env HAO_NO_AOT=1 "$H" --interp -- "$FX/c-arm64");;
    aot) c=(env HAO_CACHE="$T/aotfx" "$H" -- "$FX/c-arm64");; esac
  ( cd "$T/tmp" && run "${c[@]}" "$@" >"$T/tmp/g-$w-$k.raw" 2>"$T/tmp/g-$w-$k.err"; echo $? >"$T/tmp/g-$w-$k.rc" ) </dev/null; grep '^REZ' "$T/tmp/g-$w-$k.raw" >"$T/tmp/g-$w-$k.txt"; }
gs() { [ "$(cat "$T/tmp/g-$1-$2.rc")" = 0 ] && [ -s "$T/tmp/g-$1-$2.txt" ] && cmp -s "$T/tmp/g-oracle-$2.txt" "$T/tmp/g-$1-$2.txt"; }
gr oracle all $ALL; gr oracle d d $DEC
echo "  native oracle: rc=$(cat "$T/tmp/g-oracle-all.rc") $(grep -c . "$T/tmp/g-oracle-all.txt") lines, last: $(tail -1 "$T/tmp/g-oracle-all.txt")"
for m in "jit all" "jit d" "interp all"; do set -- $m; a=($ALL); [ $2 = d ] && a=(d $DEC); gr $1 $2 "${a[@]}"
  gs $1 $2 && { echo "  GENRES $1/$2: = native"; res ok; } || { echo "  GENRES $1/$2: rc=$(cat "$T/tmp/g-$1-$2.rc") $(diff "$T/tmp/g-oracle-$2.txt" "$T/tmp/g-$1-$2.txt" | sed -n 2p | cut -c1-100)"; res fail "GENRES $1/$2"; }; done
mkdir -m 700 "$T/aotfx"; run "$H" --aot --cache "$T/aotfx" "$FX/c-arm64" >"$T/tmp/g-aotgen.log" 2>&1
gr aot all $ALL; gs aot all && { echo "  GENRES aot/all ($(find "$T/aotfx" -type f | wc -l | tr -d ' ') cache files): = native"; res ok; } || { echo "  GENRES aot: rc=$(cat "$T/tmp/g-aot-all.rc") $(tail -1 "$T/tmp/g-aotgen.log" | cut -c1-120)"; res fail "GENRES aot"; }
for b in sl sb; do ( cd "$T/tmp" && run env HAO_NO_AOT=1 "$H" -- "$FX/$b-arm" >"$T/tmp/$b.out" 2>"$T/tmp/$b.err"; echo $? >"$T/tmp/$b.rc" ) </dev/null; done
echo "  sl-arm (imports dyld_stub_binder): rc=$(cat "$T/tmp/sl.rc") out=$(cat "$T/tmp/sl.out") stderr=[$(head -2 "$T/tmp/sl.err" | tr '\n' ' ' | cut -c1-120)]"
[ "$(cat "$T/tmp/sl.rc")" = 0 ] && [ "$(cat "$T/tmp/sl.out")" = GG-C-OK ] && ! grep -q dyld_stub_binder "$T/tmp/sl.err" && res ok || res fail "07 dyld_stub_binder line"
echo "  sb-arm (a really missing import): rc=$(cat "$T/tmp/sb.rc") stderr=[$(grep -m1 gg_absent_fn "$T/tmp/sb.err" | cut -c1-80)]"
[ "$(cat "$T/tmp/sb.rc")" = 0 ] && grep -q 'unresolved import _gg_absent_fn' "$T/tmp/sb.err" && res ok || res fail "07 missing import must still be reported"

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
echo; echo "SUMMARY pass=$PASS fail=$FAIL (expected: pass=58 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 58 ] && [ $n = 0 ] && echo "RESULT P9 PASS" || echo "RESULT P9 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
