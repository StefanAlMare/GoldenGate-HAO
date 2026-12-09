#!/bin/bash
# GG-C2-CLEANUP-R1 (CORE2) — removes ONLY what GG-C2-COLLECTOR-R1 left on the target:
#   crash reports written by ReportCrash for the SIGILL children of the CPU probe
#   (procPath inside a ggc2.* temp dir), and any leftover ggc2.* temp dir.
# Lists first, deletes only files that prove they came from the probe, then verifies 0 remain.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "GG-C2-CLEANUP-R1 CORE2"
n=0
for d in "$HOME/Library/Logs/DiagnosticReports" "$HOME/Library/Logs/DiagnosticReports/Retired"; do
  [ -d "$d" ] || continue
  for f in "$d"/p-*.ips; do
    [ -f "$f" ] || continue
    if grep -q '"procName" : "p"' "$f" && grep -q '/ggc2\.' "$f" && grep -q 'SIGILL' "$f"; then
      echo "DELETE $f"; rm -f -- "$f" && n=$((n+1))
    else
      echo "KEEP   $f (not from the GG-C2 probe)"
    fi
  done
done
for t in "${TMPDIR:-/tmp}"/ggc2.* /tmp/ggc2.*; do
  [ -e "$t" ] || continue
  echo "DELETE $t"; rm -rf -- "$t" && n=$((n+1))
done
left=$( { grep -l '/ggc2\.' "$HOME"/Library/Logs/DiagnosticReports/*.ips "$HOME"/Library/Logs/DiagnosticReports/Retired/*.ips 2>/dev/null; ls -d "${TMPDIR:-/tmp}"/ggc2.* /tmp/ggc2.* 2>/dev/null; } | wc -l | tr -d ' ')
echo "deleted=$n remaining=$left"
[ "$left" = 0 ] && echo "RESULT PASS: no GG-C2 leftovers" || echo "RESULT FAIL: leftovers remain"
