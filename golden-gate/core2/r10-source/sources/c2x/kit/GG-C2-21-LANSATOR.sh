#!/bin/bash
# GG-C2-21-LANSATOR · CORE2 · rulat în Golden ca utilizator (fără sudo). Completare la LS-SLICE --apply (20:22):
# după felia x86_64, Xcode-27.2 a devenit executabil și LaunchServices deschide .xcodeproj/.xcworkspace/.swift cu el, nu cu lansatorul
# /Applications/Xcode.app (ro.goldengate.xcode-single). Cauza: handler-fix a găsit 0 tipuri (lista de tipuri/handlere a ieșit goală pe Golden).
# Aici: tipurile din AMBELE Info.plist (lansator ∪ Xcode-27.2), lansatorul reînregistrat, apoi toate tipurile → lansator; rezerva handler-elor de dinainte.
# --revert readuce lansatorul original. Nu schimbă handler-e (în Golden asta deschide dialoguri de confirmare).
set -u; export PATH="$HOME/Developer/GG-C2-TC/CommandLineTools/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin"   # C2X: lipo/strings native (TC), nu prin xcrun
A=/Applications/Xcode.app; X=/Applications/Xcode-27.2.app; LID=ro.goldengate.xcode-single
PY=/opt/local/bin/python3.14; T=$HOME/Developer/GG-LSSLICE/payload2/tools/gg_lsinv.py; D=$HOME/Developer/GG-LSSLICE/lansator-c2-21; mkdir -p "$D"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
INV(){ "$PY" -I -B "$T" "$@"; }
[[ -x $PY && -f $T ]] || { echo 'OPRIT: lipsește python MacPorts sau gg_lsinv.py (LS-SLICE --apply nu a rulat?)'; echo GG_C2_21=FAIL; exit 1; }
if [[ ${1:-} == --revert ]]; then
  [[ -f $D/lansator-rezerva/Info.plist ]] || { echo 'nimic de readus'; echo GG_C2_21=FAIL; exit 1; }
  # handler-restore NU: în macOS 26/27 fiecare schimbare de handler cere confirmare (dialog per tip)
  if [[ -f $D/lansator-rezerva/Info.plist ]]; then cp -p "$D/lansator-rezerva/Info.plist" "$A/Contents/Info.plist"
    [[ -f $D/lansator-rezerva/Assets.car ]] && cp -p "$D/lansator-rezerva/Assets.car" "$A/Contents/Resources/Assets.car" || rm -f "$A/Contents/Resources/Assets.car"
    rm -rf "$A/Contents/_CodeSignature"; [[ -d $D/lansator-rezerva/_CodeSignature ]] && cp -Rp "$D/lansator-rezerva/_CodeSignature" "$A/Contents/"
    cp -p "$D/lansator-rezerva/exec" "$A/Contents/MacOS/$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$A/Contents/Info.plist")"
    "$LS" -f "$A" >/dev/null 2>&1; echo 'lansator readus la original'; fi
  echo GG_C2_21=REVERT; exit 0; fi
bid=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$A/Contents/Info.plist" 2>/dev/null); echo "lansator: $bid ($(lipo -archs "$A/Contents/MacOS/"* 2>/dev/null | head -1))"
[[ $bid == "$LID" ]] || { echo "OPRIT: $A nu e lansatorul GoldenGate ($bid)"; echo GG_C2_21=FAIL; exit 1; }
# Cauza găsită la rularea 1 (20:36): lansatorul copiat pe CORE2 nu declară niciun tip de document (0), iar LaunchServices nu dă un tip unei
# aplicații care nu-l revendică (rc=0, dar rămâne com.apple.dt.Xcode). Pe MBP91, LS-SLICE r1 i-a copiat lansatorului CFBundleDocumentTypes și
# UTImportedTypeDeclarations din Xcode-27.2 + Assets.car și l-a semnat ad hoc; r2 (GG-C2-16) presupunea pasul acesta făcut. Îl fac aici, cu rezervă.
if [[ $(INV tipuri "$A" 2>/dev/null | grep -c .) == 0 ]]; then
  R=$D/lansator-rezerva; mkdir -p "$R"; ex=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$A/Contents/Info.plist")
  [[ -f $R/Info.plist ]] || { cp -p "$A/Contents/Info.plist" "$R/"; cp -p "$A/Contents/MacOS/$ex" "$R/exec"; [[ -f $A/Contents/Resources/Assets.car ]] && cp -p "$A/Contents/Resources/Assets.car" "$R/"; [[ -d $A/Contents/_CodeSignature ]] && cp -Rp "$A/Contents/_CodeSignature" "$R/"; }
  "$PY" -I - "$A/Contents/Info.plist" "$X/Contents/Info.plist" <<'PYE' || { echo 'OPRIT: Info.plist lansator'; echo GG_C2_21=FAIL; exit 1; }
import plistlib,sys
a,x=sys.argv[1],sys.argv[2]; A=plistlib.load(open(a,'rb')); X=plistlib.load(open(x,'rb'))
A['CFBundleDocumentTypes']=X['CFBundleDocumentTypes']
if 'UTExportedTypeDeclarations' in X and 'UTImportedTypeDeclarations' not in A: A['UTImportedTypeDeclarations']=X['UTExportedTypeDeclarations']
plistlib.dump(A,open(a,'wb'),fmt=plistlib.FMT_XML); print('lansator: %d tipuri de documente copiate din Xcode-27.2'%len(A['CFBundleDocumentTypes']))
PYE
  [[ -f $X/Contents/Resources/Assets.car ]] && cp -p "$X/Contents/Resources/Assets.car" "$A/Contents/Resources/Assets.car"
  codesign -f -s - "$A" >/dev/null 2>&1 && echo 'lansator semnat ad hoc' || { echo 'OPRIT: semnarea lansatorului (--revert readuce originalul)'; echo GG_C2_21=FAIL; exit 1; }
  "$LS" -f "$A" >/dev/null 2>&1; "$LS" -f "$X" >/dev/null 2>&1
fi
{ INV tipuri "$A" 2>&1; INV tipuri "$X" 2>&1; } | grep -E '^[A-Za-z0-9.-]+$' | sort -u > "$D/tipuri.txt"
echo "tipuri: $(INV tipuri "$A" 2>/dev/null | grep -c .) din lansator, $(INV tipuri "$X" 2>/dev/null | grep -c .) din Xcode-27.2, $(wc -l < "$D/tipuri.txt" | tr -d ' ') unice"
[[ -s $D/tipuri.txt ]] || { echo 'OPRIT: nicio listă de tipuri'; INV tipuri "$X" 2>&1 | tail -3; echo GG_C2_21=FAIL; exit 1; }
"$LS" -f "$A" >/dev/null 2>&1
[[ -s $D/handlere-inainte.tsv ]] || INV handler-get "$D/tipuri.txt" > "$D/handlere-inainte.tsv" 2>"$D/err.txt"
echo "înainte: $(grep -c -i $'\tcom.apple.dt.xcode' "$D/handlere-inainte.tsv") la Xcode-27.2, $(grep -c -i -F "$LID" "$D/handlere-inainte.tsv") la lansator; erori: $(head -2 "$D/err.txt" | tr '\n' ' ')"
# FĂRĂ handler-set: în Golden fiecare LSSetDefaultRoleHandlerForContentType deschide un dialog de confirmare per tip (rularea 1: 143 de dialoguri).
# Lansatorul care revendică tipurile + reînregistrarea ajung; LaunchServices alege apoi singur. Verificarea de mai jos spune dacă e destul.
F=0; mkdir -p "$D/d/Proba.xcodeproj" "$D/d/Proba.xcworkspace"; : > "$D/d/Proba.xcodeproj/project.pbxproj"; echo 'print(1)' > "$D/d/main.swift"
for f in "$D"/d/*; do h=$(osascript -l JavaScript -e "ObjC.import('AppKit'); var u=\$.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL(\$.NSURL.fileURLWithPath('$f')); u.isNil()?'-':ObjC.unwrap(u.path)" 2>/dev/null)
  [[ $h == "$A" ]] && echo "PASS  $(basename "$f") → lansator" || { echo "FAIL  $(basename "$f") → $h"; F=1; }; done
rm -rf "${D:?}/d"
(( F )) && echo GG_C2_21=FAIL || echo GG_C2_21=PASS
