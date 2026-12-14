#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · gg-c2u-clt-scoatere.sh R1 — rulează pe P5Q ca root (prin GG-C2U-CLT-SCOATERE.command de pe iMac).
# Scoate Command Line Tools instalate din greșeală pe 13.12 seara (dialogul pornit de otool/nm din GG-C2U-03 R1). Fără resturi.
# Atinge doar: /Library/Developer/CommandLineTools, chitanțele com.apple.pkg.CLTools_*, /var/db/xcode_select_link dacă arată acolo,
# /Library/Developer dacă rămâne gol. Nu atinge volumul de sistem, Preboot, EFI, OCLP, PSP sau HAO.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D=/Library/Developer/CommandLineTools
[ "$(id -u)" = 0 ] || { echo "OPRIT: trebuie rulat cu sudo"; exit 1; }
echo "P5Q $(sw_vers -productVersion) $(sw_vers -buildVersion) · $(date)"
pk=$(pkgutil --pkgs | grep -E '^com\.apple\.pkg\.CLTools_')
lim=$(date -j -f "%Y-%m-%d %H:%M" "2026-12-13 22:00" +%s)
echo "== înainte"
for p in $pk; do t=$(pkgutil --pkg-info "$p" | awk '/^install-time/{print $2}'); echo "  $p instalat $(date -r "${t:-0}" '+%d.%m %H:%M')"; done
[ -d "$D" ] && echo "  $D: $(du -sh "$D" | cut -f1)"
[ -n "$pk" ] || [ -d "$D" ] || { echo "GG_C2U_CLT=NIMIC (nu există Command Line Tools)"; exit 0; }
for p in $pk; do
  t=$(pkgutil --pkg-info "$p" | awk '/^install-time/{print $2}')
  [ "${t:-0}" -ge "$lim" ] || { echo "OPRIT: $p e instalat înainte de 13.12 22:00; nu scot nimic"; echo "GG_C2U_CLT=FAIL"; exit 1; }
done
rm -rf "$D" || { echo "GG_C2U_CLT=FAIL (rm $D)"; exit 1; }
for p in $pk; do pkgutil --forget "$p" >/dev/null && echo "  chitanță uitată: $p"; done
l=$(readlink /var/db/xcode_select_link 2>/dev/null)
case "$l" in "$D"*) rm -f /var/db/xcode_select_link && echo "  scos /var/db/xcode_select_link -> $l";; esac
rmdir /Library/Developer 2>/dev/null && echo "  scos /Library/Developer (rămăsese gol)"
echo "== după"
n=$(pkgutil --pkgs | grep -c -E '^com\.apple\.pkg\.CLTools_'); [ -e "$D" ] && e=prezent || e=absent
echo "  chitanțe CLTools: $n · $D: $e"
[ "$n" = 0 ] && [ "$e" = absent ] && echo "GG_C2U_CLT=PASS (Command Line Tools scoase, fără resturi)" || echo "GG_C2U_CLT=FAIL"
