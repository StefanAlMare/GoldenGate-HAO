#!/bin/bash
# GG-C2-33 · CORE2 · în Golden ca USER, DOAR CITIRE (2 s). Lansatorul cere proiecția fixă v1-d82da1eaba5f8a885a4a (pe MBP venea din C/D);
# aduc jurnalele sesiunii și prepare.py, ca să construiesc proiecția exact cum o face el.
S="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"
for f in "$S"/Sessions/*/* "$S"/*.log; do [ -f "$f" ] && { echo "== $f"; tail -30 "$f" | cut -c1-300; }; done
echo "== prepare.py"; cat /Applications/Xcode.app/Contents/Resources/GoldenGate/prepare.py
echo GG_C2_33=GATA
