#!/bin/bash
# GG-C2-PROBE-P1 (CORE2) — prima probă controlată HAO pe P5Q, sub Tahoe, fără instalare.
# Rulează din stdin peste SSH. Totul stă într-un director temporar $TMPDIR/ggc2.XXXXXX, șters la final.
# Nu scrie în /usr, /Library, EFI sau pe alt volum; HAO_CACHE e redirecționat în directorul temporar.
# Regula R-C2-01: la final verifică zero urme (rapoarte de crash ale proceselor probei, cache hao, temp).
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
echo "GG-C2-PROBE-P1 CORE2 runtime=e0422273+core2/penryn-p1 kit_sha256=@@KIT_SHA@@"
echo "start_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ) host=$(hostname) os=$(sw_vers -productVersion)/$(sw_vers -buildVersion)"
START=$(date +%s)
CACHE_PRE=no; [ -e "$HOME/Library/Caches/hao" ] && CACHE_PRE=yes
T=$(mktemp -d "${TMPDIR:-/tmp}/ggc2.XXXXXX") || { echo "FAIL mktemp"; exit 1; }
cleanup() { [ -n "$T" ] && [ -d "$T" ] && case "$T" in */ggc2.??????) rm -rf -- "$T";; esac; }
trap cleanup EXIT
KIT='@@KIT_B64@@'
printf '%s' "$KIT" | base64 -D | tar -xzf - -C "$T" || { echo "FAIL kit extract"; exit 1; }
( cd "$T" && shasum -a 256 -c MANIFEST.sha256 >/dev/null ) && echo "kit_manifest=OK" || { echo "kit_manifest=FAIL"; exit 1; }
export HAO_CACHE="$T/cache"; mkdir -p "$HAO_CACHE"
PASS=0; FAIL=0; CRASH=0; LIM=180
# watchdog: niciun proces al probei nu rămâne agățat; ucis cu SIGKILL după LIM secunde (fără raport de crash)
run() { "$@" & local p=$!; ( i=0; while [ $i -lt $LIM ]; do sleep 1; kill -0 $p 2>/dev/null || exit 0; i=$((i+1)); done; kill -9 $p ) >/dev/null 2>&1 & local w=$!; wait $p; local r=$?; wait $w 2>/dev/null; [ $r -ge 128 ] && CRASH=1; return $r; }
res() { if [ "$1" = ok ]; then PASS=$((PASS+1)); echo "  -> PASS"; else FAIL=$((FAIL+1)); echo "  -> FAIL ($2)"; fi; }

echo; echo "T1 negativ: runtime x86-64-v2 neschimbat trebuie să refuze Penryn (cod 126, lipsă SSE4.2)"
out=$(run "$T/v2/hao" "$T/guest/gg_c2_guest_smoke" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc out=$(printf '%s' "$out" | tail -1)"
[ $rc = 126 ] && printf '%s' "$out" | grep -q 'lacks SSE4.2' && res ok || res fail "expected rc 126 + lacks SSE4.2"

echo; echo "T2 pozitiv: runtime Penryn (interpretor), CRC32C + CMGT .2D + CNT + CASP"
EXP='crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9'
t0=$(date +%s); out=$(run "$T/p1/hao" "$T/guest/gg_c2_guest_smoke" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc secs=$((t1-t0)) out=$(printf '%s' "$out" | tail -1)"
[ $rc = 0 ] && [ "$(printf '%s' "$out" | tail -1)" = "$EXP" ] && res ok || res fail "expected: $EXP (iMac reference)"

echo; echo "T3 concurență: atomice 128 biți (LDP/STP pereche + CASPAL), 4 fire, de 5 ori"
for i in 1 2 3 4 5; do
  t0=$(date +%s); out=$(run "$T/p1/hao" "$T/guest/gg_c2_guest_atomic16" 2>&1); rc=$?; t1=$(date +%s); [ $rc -ge 128 ] && CRASH=1
  line=$(printf '%s' "$out" | tail -1); echo "  run$i rc=$rc secs=$((t1-t0)) $line"
  [ $rc = 0 ] && printf '%s' "$line" | grep -q ' PASS$' && res ok || res fail "run$i"
done

echo; echo "T4 diferențial: aceeași probă, runtime Penryn cu -v (profil și calea interpretorului)"
out=$(run "$T/p1/hao" -v "$T/guest/gg_c2_guest_smoke" 2>&1); rc=$?; [ $rc -ge 128 ] && CRASH=1
echo "  rc=$rc"; printf '%s\n' "$out" | grep -iE 'cpu|profile|interp|jit|lacks' | head -5

cleanup; T=
echo; echo "ZERO URME (R-C2-01)"
n=0
cnt() { c=0; for f in "$HOME"/Library/Logs/DiagnosticReports/*.ips "$HOME"/Library/Logs/DiagnosticReports/Retired/*.ips; do [ -f "$f" ] || continue; [ "$(stat -f %m "$f")" -ge "$START" ] && grep -qE '"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16)"' "$f" && c=$((c+1)); done; echo $c; }
if [ $CRASH = 1 ]; then
  # un proces al probei a căzut sau a fost oprit: ReportCrash scrie raportul asincron; așteptăm să se stabilizeze (max 30 s)
  echo "  a probe process ended by signal; waiting for ReportCrash (max 30 s)"
  prev=-1; st=0; i=0
  while [ $i -lt 30 ]; do c=$(cnt); if [ "$c" = "$prev" ]; then st=$((st+1)); else st=0; fi; prev=$c; [ $st -ge 5 ] && { [ "$c" -gt 0 ] || [ $i -ge 12 ]; } && break; sleep 1; i=$((i+1)); done
fi
for f in "$HOME"/Library/Logs/DiagnosticReports/*.ips "$HOME"/Library/Logs/DiagnosticReports/Retired/*.ips; do
  [ -f "$f" ] || continue
  [ "$(stat -f %m "$f")" -ge "$START" ] || continue
  if grep -qE '"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16)"' "$f"; then
    echo "  crash report of this probe: $(basename "$f") $(grep -m1 -oE '"signal":"[A-Z]+"' "$f") -> removed"
    rm -f -- "$f"
  fi
done
for f in "$HOME"/Library/Logs/DiagnosticReports/*.ips "$HOME"/Library/Logs/DiagnosticReports/Retired/*.ips; do
  [ -f "$f" ] || continue
  [ "$(stat -f %m "$f")" -ge "$START" ] && grep -qE '"procName" : "(hao|gg_c2_guest_smoke|gg_c2_guest_atomic16)"' "$f" && n=$((n+1))
done
if [ "$CACHE_PRE" = no ] && [ -e "$HOME/Library/Caches/hao" ]; then echo "  ~/Library/Caches/hao created by the probe -> removed"; rm -rf -- "$HOME/Library/Caches/hao"; fi
[ "$CACHE_PRE" = no ] && [ -e "$HOME/Library/Caches/hao" ] && n=$((n+1))
ls -d "${TMPDIR:-/tmp}"/ggc2.?????? /tmp/ggc2.?????? >/dev/null 2>&1 && n=$((n+1))
echo "  leftovers=$n"; [ $n = 0 ] && echo "  ZERO_TRACES_PASS" || echo "  ZERO_TRACES_FAIL"
echo; echo "SUMAR pass=$PASS fail=$FAIL (așteptat: pass=7 fail=0)"
[ $FAIL = 0 ] && [ $PASS = 7 ] && echo "RESULT P1 PASS" || echo "RESULT P1 FAIL"
echo "end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
