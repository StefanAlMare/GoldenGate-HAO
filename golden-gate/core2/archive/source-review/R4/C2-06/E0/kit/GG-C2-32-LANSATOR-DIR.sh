#!/bin/bash
# GG-C2-32 · CORE2 · în Golden ca USER. GG-C2-31: GoldenGateStart → „Xcode session: No such file or directory” și ~/Library/Application Support/GoldenGate
# lipsește (pe MBP exista de la instalarea lansatorului; pe Golden contul e nou). Creez dosarele de lucru ale lansatorului (doar date de utilizator,
# niciun fișier de program), apoi îl pornesc direct și prin open. Revert: rm -rf ~/Library/Application\ Support/GoldenGate.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; A=/Applications/Xcode.app; G="$A/Contents/MacOS/GoldenGateStart"; S="$HOME/Library/Application Support/GoldenGate"
echo "-- șiruri din lansator:"; strings -a "$G" | grep -iE 'session|Locations|Application Support|\.json|\.log|%s/' | sort -u | head -20
mkdir -p "$S/Xcode-Locations/Sessions" && echo "creat: $S/Xcode-Locations/Sessions"
echo "-- GoldenGateStart direct (max 240 s, prima pornire face proiecția):"; perl -e 'alarm 240; exec @ARGV' "$G" 2>&1 | tail -25 | cut -c1-250; echo "rc=${PIPESTATUS[0]}"
sleep 20; echo "-- după:"; find "$S" -maxdepth 3 | head -20; tail -12 "$S/Xcode-Locations/Lansare.log" 2>/dev/null | cut -c1-250
pgrep -fl 'Xcode-Locations/.*/MacOS|Xcode-27.2.app/Contents/MacOS/Xcode' | cut -c1-150
pgrep -f 'Xcode-Locations/.*/MacOS|Xcode-27.2.app/Contents/MacOS/Xcode' >/dev/null && echo GG_C2_32=PASS || echo GG_C2_32=FAIL
