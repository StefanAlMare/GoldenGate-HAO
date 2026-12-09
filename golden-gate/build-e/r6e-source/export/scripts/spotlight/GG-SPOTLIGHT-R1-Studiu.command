#!/bin/bash
# GG-SPOTLIGHT-R1 — studiu DOAR-CITIRE pentru GG-ISS-046 (Spotlight cade în buclă). Rulează pe iMac, MacBook-ul pornit.
# Pe MacBook: fără sudo, nu oprește/repornește nimic, nu instalează nimic; pachetul temporar din ~/Developer/GG-SPOTLIGHT-R1
# se șterge la final. Poate rula în paralel cu calificarea camerei (≈2 min, un singur proces de probă de câteva secunde).
#   pas 1 iMac:    compilez proba x86_64 (gg_spot_probe)
#   pas 2 MacBook: proba in-proces + stare servicii + jurnale hybridsearchd/corespotlightd
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; R="$G/GG-SPOTLIGHT-R1"; S=$(date +%Y%m%d-%H%M%S)
W="$R/work-$S"; RP="$R/rapoarte/SPOT-R1-$S"; OUT="$R/rapoarte/SPOT-R1-$S.txt"
mkdir -p "$W/pkg" "$RP"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-spot-%C"
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_SPOTLIGHT_R1 start $(date '+%F %T')"
CL=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$CL" ] && [ -d "$SDK" ] || { echo "STOP: clang/SDK lipsesc pe iMac"; exit 1; }
echo "=== pas 1: compilare pe iMac"
"$CL" -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 -O1 -Wall -Wno-unused-variable "$R/source/gg_spot_probe.c" -lobjc -o "$W/pkg/gg_spot_probe" 2>"$W/cc.log" \
  && { codesign --force --sign - --timestamp=none "$W/pkg/gg_spot_probe" 2>/dev/null; echo "  probă OK"; } || { echo "  probă EȘUATĂ"; tail -12 "$W/cc.log"; exit 1; }
cp "$R/source/remote.sh" "$W/pkg/" && tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook negăsit"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m "${GG_MB_SSHID[@]}" "$T")
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
echo "=== pas 2: MacBook $T (≈2 min)"
RCMD='D="$HOME/Developer/GG-SPOTLIGHT-R1"; rm -rf "$D"; mkdir -p "$D"; tar xzf - -C "$D" && /bin/bash "$D/remote.sh"'
lim 300 "${SSH[@]}" "$RCMD" < "$W/pkg.tgz" | tar xzf - -C "$RP"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-SPOTLIGHT-R1"' >/dev/null 2>&1
"${SSH[@]}" -O exit >/dev/null 2>&1
[ -f "$RP/rap/raport.txt" ] || { echo "STOP: nu a venit raportul"; exit 1; }
cat "$RP/rap/raport.txt"
echo "GG_SPOTLIGHT_R1_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
