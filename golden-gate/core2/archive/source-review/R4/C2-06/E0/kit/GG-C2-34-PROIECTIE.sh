#!/bin/bash
# GG-C2-34 · CORE2 · în Golden ca USER, fără sudo. Lansatorul (prepare.py, GUEST_BUNDLE) cere proiecția fixă
# ~/Library/Application Support/GoldenGate/Xcode-Locations/v1-d82da1eaba5f8a885a4a/Xcode.app; pe MBP venea gata făcută din C/D.
# O construiesc după structura văzută pe MBP (raport Xcode-Icoana-Diag-R2): Contents/* = legături spre Xcode-27.2.app/Contents, cu excepția
# MacOS (hao = /usr/libexec/hao de pe Golden, Xcode = executabilul real) și Developer (dosar real cu legături spre fiecare intrare).
# Dosare 0700, proprietar USER (cerința private_dir). Nu atinge Xcode-27.2.app, lansatorul sau sistemul. --revert șterge proiecția.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
X=/Applications/Xcode-27.2.app/Contents; B="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"; V="$B/v1-d82da1eaba5f8a885a4a"; C="$V/Xcode.app/Contents"
if [ "${1:-}" = --revert ]; then rm -rf "${V:?}"; echo GG_C2_34=REVERT; exit 0; fi
pgrep -f 'GoldenGateStart|Xcode-27.2.app/Contents/MacOS/Xcode|Xcode-Locations/.*/MacOS' >/dev/null && { echo "STOP: Xcode rulează, închide-l"; exit 1; }
[ -x /usr/libexec/hao ] && [ -d "$X/Developer" ] || { echo "STOP: lipsește /usr/libexec/hao sau Xcode-27.2.app"; exit 1; }
[ -e "$V" ] && { echo "proiecția există deja, o refac"; rm -rf "${V:?}"; }
umask 077; mkdir -p "$C/MacOS" "$C/Developer"
for e in "$X"/*; do n=$(basename "$e"); case $n in MacOS|Developer) ;; *) ln -s "$e" "$C/$n";; esac; done
for e in "$X"/Developer/*; do ln -s "$e" "$C/Developer/$(basename "$e")"; done
cp /usr/libexec/hao "$C/MacOS/hao"; ln -s "$X/MacOS/Xcode" "$C/MacOS/Xcode"; chmod 700 "$C/MacOS/hao"
chmod 700 "$B" "$V" "$V/Xcode.app" "$C" "$C/MacOS" "$C/Developer"
echo "proiecție: $(ls "$C" | tr '\n' ' ')"; echo "Developer: $(ls "$C/Developer" | tr '\n' ' ')"
echo "-- xcodebuild -version prin proiecție:"; perl -e 'alarm 300; exec @ARGV' env -i HOME="$HOME" PATH=/usr/bin:/bin DEVELOPER_DIR="$C/Developer" "$C/MacOS/hao" -- "$C/Developer/usr/bin/xcodebuild" -version 2>&1 | grep -v '^hao:' | head -3
echo "-- pornire din Aplicații:"; open -a /Applications/Xcode.app; sleep 60
tail -5 "$(ls -td "$B"/Sessions/Single-* | head -1)/Lansare.log" 2>/dev/null | cut -c1-250
pgrep -fl 'Xcode-Locations/.*/MacOS|Xcode-27.2.app/Contents/MacOS/Xcode' | cut -c1-160
pgrep -f 'Xcode-Locations/.*/MacOS' >/dev/null && echo GG_C2_34=PASS || echo "GG_C2_34=FAIL"
