#!/bin/bash
# GG-C2-27 · CORE2 · în Golden ca utilizator, ~60 s, doar citire + o pornire. USER 23:05: o iconiță din Aplicații nu pornește nimic.
# Suspectul: lansatorul Xcode.app (atins azi de GG-C2-21: tipuri de documente, Assets.car, semnat ad hoc). Pornire prin open, apoi ce a rulat.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; A=/Applications/Xcode.app
ex=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$A/Contents/Info.plist"); echo "executabil: $ex ($(file -b "$A/Contents/MacOS/$ex" | cut -c1-80))"
head -c 300 "$A/Contents/MacOS/$ex" | head -5 | grep -a '^#!' ; codesign -dv "$A" 2>&1 | grep -E 'Signature|flags|Identifier' | tr '\n' ' '; echo
codesign --verify --deep "$A" 2>&1 | head -2; spctl -a -vv "$A" 2>&1 | head -2
t0=$(date '+%Y-%m-%d %H:%M:%S'); o=$(open -a "$A" 2>&1); echo "open rc=$? $o"; sleep 40
ps -axo pid,etime,command | grep -E 'Xcode|xcode-single|python3' | grep -v grep | cut -c1-200
log show --start "$t0" --style compact --predicate 'process == "launchd" AND eventMessage CONTAINS[c] "xcode" OR process CONTAINS[c] "Xcode" OR eventMessage CONTAINS[c] "ro.goldengate.xcode" OR (process == "amfid") OR (sender == "AppleSystemPolicy")' 2>/dev/null | grep -v '^Timestamp' | tail -25 | cut -c1-260
ls -t ~/Library/Logs/DiagnosticReports/ 2>/dev/null | head -4
echo GG_C2_27=GATA
