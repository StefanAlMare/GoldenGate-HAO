#!/bin/bash
# GG-C2-31 · CORE2 · în Golden ca USER, ~1-3 min, nu modifică nimic. GG-C2-30: interpretorul e reparat, dar lansatorul tot iese fără Lansare.log
# și fără proiecție. Rulez GoldenGateStart direct din terminal, ca să-i văd ieșirea, și citesc ce cere prepare.py.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; A=/Applications/Xcode.app; G="$A/Contents/MacOS/GoldenGateStart"; S="$HOME/Library/Application Support/GoldenGate"
echo "-- Resources/GoldenGate:"; ls -la "$A/Contents/Resources/GoldenGate" 2>&1 | head -15
P="$A/Contents/Resources/GoldenGate/prepare.py"
echo "-- căi din prepare.py:"; grep -oE '"/(Applications|usr|opt|System|Library)[^"]*"|Path\.home\(\)[^)]*\)|Lansare[^"]*|Xcode-27[^"/]*' "$P" 2>/dev/null | sort -u | head -25
for p in $(grep -oE '"/(Applications|usr|opt)[^"]*"' "$P" 2>/dev/null | tr -d '"' | sort -u); do [ -e "$p" ] || echo "LIPSEȘTE: $p"; done
echo "-- Xcode-27.2.app: $(ls -d /Applications/Xcode-27.2.app 2>&1) $(lipo -archs /Applications/Xcode-27.2.app/Contents/MacOS/Xcode 2>&1)"
echo "-- GoldenGateStart direct (max 90 s):"; perl -e 'alarm 90; exec @ARGV' "$G" 2>&1 | tail -30 | cut -c1-250; echo "rc=${PIPESTATUS[0]}"
echo "-- după:"; ls "$S" 2>&1; ls "$S/Xcode-Locations" 2>&1 | head; tail -15 "$S/Xcode-Locations/Lansare.log" 2>/dev/null | cut -c1-250
pgrep -fl 'Xcode-Locations/.*/MacOS|Xcode-27.2.app/Contents/MacOS/Xcode' | cut -c1-150
echo GG_C2_31=GATA
