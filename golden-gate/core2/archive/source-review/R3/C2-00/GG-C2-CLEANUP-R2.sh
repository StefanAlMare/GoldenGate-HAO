#!/bin/bash
# GG-C2-CLEANUP-R2 (CORE2) — removes ONLY what GG-C2-COLLECTOR-R1 left on the target.
# R1 fix: .ips files escape "/" as "\/" and redact path parts, so R1's '/ggc2.' match never hit.
# A file is the probe's when ALL hold: name p-2026-12-08-1916*.ips (collector window 19:16:30-19:19:46),
# "procName" : "p", and the exception is SIGILL. Verification counts by name alone, so a miss cannot pass.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "GG-C2-CLEANUP-R2 CORE2"
n=0
for d in "$HOME/Library/Logs/DiagnosticReports" "$HOME/Library/Logs/DiagnosticReports/Retired"; do
  [ -d "$d" ] || continue
  for f in "$d"/p-2026-12-08-1916*.ips; do
    [ -f "$f" ] || continue
    path=$(grep -m1 -oE '"procPath" : "[^"]*"' "$f")
    if grep -q '"procName" : "p"' "$f" && grep -q 'SIGILL' "$f"; then
      echo "DELETE $f  [$path]"; rm -f -- "$f" && n=$((n+1))
    else
      echo "KEEP   $f  [$path] (does not match the probe)"
    fi
  done
done
for t in "${TMPDIR:-/tmp}"/ggc2.* /tmp/ggc2.*; do
  [ -e "$t" ] || continue
  echo "DELETE $t"; rm -rf -- "$t" && n=$((n+1))
done
left=$( { ls "$HOME"/Library/Logs/DiagnosticReports/p-2026-12-08-1916*.ips "$HOME"/Library/Logs/DiagnosticReports/Retired/p-2026-12-08-1916*.ips 2>/dev/null; ls -d "${TMPDIR:-/tmp}"/ggc2.* /tmp/ggc2.* 2>/dev/null; } | wc -l | tr -d ' ')
echo "deleted=$n remaining=$left"
[ "$left" = 0 ] && echo "RESULT PASS: no GG-C2 leftovers" || echo "RESULT FAIL: $left leftovers remain"
