#!/bin/bash
# GG-XCODE-ICON-R1-Proba — rulează pe iMac, lucrează pe MacBook (o singură parolă SSH).
# Problema GG-ISS-051: după repararea iconiței Xcode (lansatorul x86_64), elementele care pornesc din Xcode
# (aplicațiile-unelte din Xcode, documentele Xcode: proiecte, spații de lucru, fișiere Swift) apar cu semnul interzis.
# Ipoteza (DEDUSĂ): LaunchServices marchează ca „nesuportat pe acest Mac” orice program doar-arm64; lansatorul a
# reparat doar iconița principală. Versiunea sistemică = fiecare program doar-arm64 servit de HAO primește o felie
# x86_64 (mecanismul HAO existent tools/hao-embed), deci LaunchServices nu-l mai marchează nicăieri.
# Ce face: 1) recensământ doar-citire; 2) desenează iconițele reale (dovadă vizuală); 3) probă PRIVATĂ a mecanismului
# pe o COPIE în /tmp (felie x86_64 adăugată, înregistrată temporar, apoi scoasă din LaunchServices și ștearsă).
# NU modifică Xcode, lansatorul, HAO, sistemul sau EFI. Rezultatul vine pe iMac în Golden/GG-XCODE-ICON-R1/rapoarte.
set -u
GG="$HOME/Desktop/Golden"; . "$GG/GG-RETEA/gg-macbook.sh" || exit 1
gg_mb_gaseste "${1:-}" || exit 1
TS=$(date +%Y%m%d-%H%M%S); OUT="$GG/GG-XCODE-ICON-R1/rapoarte/ICON-R1-$TS"; mkdir -p "$OUT"
LOG="$OUT/raport.txt"
echo "== GG-XCODE-ICON-R1-Proba $TS  țintă $GG_MB_TINTA" | tee "$LOG"
echo "-- SSH cu cheie (BatchMode)" | tee -a "$LOG"
ssh -o BatchMode=yes -o ConnectTimeout=10 "${GG_MB_SSHID[@]}" -T "$GG_MB_TINTA" 'cat > /tmp/ggicon-r1.sh; bash /tmp/ggicon-r1.sh </dev/null; rc=$?; rm -f /tmp/ggicon-r1.sh; exit $rc' \
  2> >(tee -a "$LOG" >&2) > "$OUT/dovezi.tgz" <<'REMOTE'
set -u
exec 3>&1 1>&2            # jurnalul pe stderr; arhiva cu dovezi pe stdout (fd 3)
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
W=/tmp/ggicon-r1.$$; mkdir -p "$W/png" "$W/docs" "$W/proba"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
X=/Applications/Xcode-27.2.app; A=/Applications/Xcode.app
PROBA_REG=""
curata(){ [ -n "$PROBA_REG" ] && t 60 "$LS" -u "$PROBA_REG" >/dev/null 2>&1; rm -rf "$W/proba"; }
trap curata EXIT
arh(){ lipo -archs "$1" 2>/dev/null || echo "?"; }
execul(){ local b="$1" e; e=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$b/Contents/Info.plist" 2>/dev/null); [ -n "$e" ] && echo "$b/Contents/MacOS/$e"; }
deseneaza(){ # $1 cale, $2 nume png
  osascript -l JavaScript - "$1" "$W/png/$2.png" >/dev/null 2>&1 <<'JS'
ObjC.import('AppKit');
function run(a){ var img=$.NSWorkspace.sharedWorkspace.iconForFile(a[0]); img.setSize({width:128,height:128});
 var tiff=img.TIFFRepresentation; var rep=$.NSBitmapImageRep.imageRepWithData(tiff);
 var png=rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $()); png.writeToFileAtomically(a[1], true); }
JS
  [ -s "$W/png/$2.png" ] && echo "  png $2 ← $1" || echo "  png $2 EȘUAT ($1)"; }
handler(){ osascript -l JavaScript - "$1" 2>/dev/null <<'JS'
ObjC.import('AppKit');
function run(a){ var u=$.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL($.NSURL.fileURLWithPath(a[0])); return u.isNil()? "(niciuna)" : ObjC.unwrap(u.path); }
JS
}
echo "== $(date)  build=$(sw_vers -buildVersion)  model=$(sysctl -n hw.model)  arch=$(uname -m)"
echo "== 1 RECENSĂMÂNT (doar citire)"
echo "-- 1a Xcode: lansator vs real"
for b in "$A" "$X"; do e=$(execul "$b"); echo "  $b  id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$b/Contents/Info.plist" 2>&1)  arh=[$(arh "$e")]  ascuns=$(ls -ldO "$b" | awk '{print $5}')"; done
echo "  lansatorul declară tipuri de documente: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleDocumentTypes' "$A/Contents/Info.plist" >/dev/null 2>&1 && echo DA || echo NU)"
echo "  Xcode real declară: $(plutil -extract CFBundleDocumentTypes raw "$X/Contents/Info.plist" 2>/dev/null) tipuri de documente, $(plutil -extract UTExportedTypeDeclarations raw "$X/Contents/Info.plist" 2>/dev/null) UTI exportate"
plutil -extract CFBundleDocumentTypes json -o - "$X/Contents/Info.plist" > "$W/xcode-doctypes.json" 2>/dev/null
plutil -extract UTExportedTypeDeclarations json -o - "$X/Contents/Info.plist" > "$W/xcode-uti.json" 2>/dev/null
echo "  iconițe generate de sistem (CFBundleTypeIconSystemGenerated): $(grep -o '"CFBundleTypeIconSystemGenerated":[^,}]*' "$W/xcode-doctypes.json" | sort | uniq -c | tr '\n' ' ')"
echo "-- 1b Aplicațiile din Xcode (unelte) și arhitectura lor"
: > "$W/nested.tsv"
for d in "$X/Contents/Applications" "$X/Contents/Developer/Applications"; do
  for b in "$d"/*.app; do [ -d "$b" ] || continue; e=$(execul "$b"); a=$(arh "$e"); s=$(du -sk "$b" 2>/dev/null | cut -f1)
    printf '%s\t%s\t%s\n' "$a" "$s" "$b" >> "$W/nested.tsv"; printf '  [%s] %6s KB  %s\n' "$a" "$s" "${b#$X/}"; done; done
echo "-- 1c Alte aplicații doar-arm64 pe acest Mac (efectul sistemic, nu doar Xcode)"
for b in /Applications/*.app /Applications/*/*.app "$HOME"/Applications/*.app; do [ -d "$b" ] || continue; e=$(execul "$b") || continue; [ -n "$e" ] || continue
  a=$(arh "$e"); case " $a " in *x86_64*) ;; *) echo "  doar-ARM [$a] $b";; esac; done
echo "-- 1d Unealta HAO pentru felia x86_64 (hao-embed / stub)"
ls -la /usr/lib/hao 2>/dev/null | grep -iE 'stub|embed' ; ls /usr/libexec 2>/dev/null | grep -i hao; ls -d /usr/local/lib/hao* "$HOME"/Developer/*hao* 2>/dev/null | head
command -v clang >/dev/null && echo "  clang: $(clang --version 2>/dev/null | head -1)"; echo "  ld: $(ld -v 2>&1 | head -1)"
echo "-- 1e Ce spune LaunchServices despre Xcode și unelte (extras din lsregister -dump)"
t 180 "$LS" -dump 2>/dev/null > "$W/ls-dump.txt"
awk -v X="$X" '/^------/{if(keep)print blk; blk=""; keep=0; next} {blk=blk $0 "\n"} /^path:/ && index($0,X)>0 {keep=1} END{if(keep)print blk}' "$W/ls-dump.txt" \
  | grep -E '^(path|identifier|executable|flags|platform|arch|plistCommon|.*[Ss]upport|.*[Ii]ncompat)' | sort | uniq -c | sort -rn | head -40
grep -E '^flags:' "$W/ls-dump.txt" | tr ' ' '\n' | sort | uniq -c | sort -rn | head -40 > "$W/ls-flags.txt"
awk -v X="$X" '/^------/{if(keep)print blk; blk=""; keep=0; next} {blk=blk $0 "\n"} /^path:/ && index($0,X)>0 {keep=1}' "$W/ls-dump.txt" > "$W/ls-xcode.txt"
echo "  înregistrări LS sub Xcode-27.2: $(grep -c '^path:' "$W/ls-xcode.txt")  (toate în dovezi/ls-xcode.txt)"
echo "== 2 ICOANELE REALE (desenate prin NSWorkspace, ca în Finder și în Xcode)"
deseneaza "$A" lansator-Xcode
deseneaza "$X" Xcode-27.2-real
i=0; while IFS=$'\t' read -r a s b; do i=$((i+1)); deseneaza "$b" "unealta-$i-$(basename "$b" .app | tr ' ' '_')"; done < "$W/nested.tsv"
mkdir -p "$W/docs/Proba.xcodeproj" "$W/docs/Proba.xcworkspace" "$W/docs/Proba.playground" "$W/docs/Media.xcassets"
: > "$W/docs/Proba.xcodeproj/project.pbxproj"; echo '<?xml version="1.0"?><Workspace version="1.0"></Workspace>' > "$W/docs/Proba.xcworkspace/contents.xcworkspacedata"
echo 'print("GG")' > "$W/docs/main.swift"; echo '// GG' > "$W/docs/proba.h"; echo '<?xml version="1.0"?><plist version="1.0"><dict/></plist>' > "$W/docs/Proba.plist"; : > "$W/docs/Proba.xcconfig"
for f in "$W"/docs/*; do n=$(basename "$f"); echo "  $n → se deschide cu: $(handler "$f")"; deseneaza "$f" "doc-$n"; done
echo "== 3 PROBA PRIVATĂ a mecanismului sistemic (copie în /tmp; nimic din Xcode atins)"
PICK=$(awk -F'\t' '$1!~/x86_64/ {print $2"\t"$3}' "$W/nested.tsv" | sort -n | head -1 | cut -f2)
if [ -z "$PICK" ]; then echo "  INFO: nicio unealtă doar-arm64 în Xcode; proba se sare"; else
  C="$W/proba/$(basename "$PICK")"; echo "  unealta aleasă (cea mai mică doar-arm64): ${PICK#$X/}"
  ditto "$PICK" "$C" && E=$(execul "$C")
  printf 'int main(void){return 0;}\n' > "$W/stub.c"
  if clang -arch x86_64 -mmacosx-version-min=11.0 -o "$W/stub" "$W/stub.c" 2>"$W/clang.err"; then
    ARMS=$(arh "$E"); if lipo -info "$E" 2>/dev/null | grep -q 'Non-fat'; then cp "$E" "$W/arm"; else lipo -thin "$(echo $ARMS | awk '{print $1}')" "$E" -output "$W/arm"; fi
    lipo -create "$W/arm" "$W/stub" -output "$E.gg" && mv -f "$E.gg" "$E" && chmod 755 "$E"
    codesign --remove-signature "$E" 2>/dev/null; codesign -f -s - "$C" >/dev/null 2>&1
    echo "  copia are acum: [$(arh "$E")] (originalul: [$ARMS])"
    deseneaza "$C" "proba-INAINTE-inregistrare"
    t 60 "$LS" -f "$C" >/dev/null 2>&1 && PROBA_REG="$C"; sleep 3
    deseneaza "$C" "proba-DUPA-felie-x86_64"; deseneaza "$PICK" "proba-ORIGINAL-neatins"
    echo "  GG_ICON_PROBA=PREGATIT (verdictul se citește din cele 3 png-uri proba-*)"
  else echo "  NOT_VERIFIED: clang x86_64 a eșuat: $(head -2 "$W/clang.err")"; fi
fi
echo "== 4 CURĂȚARE: copia scoasă din LaunchServices și ștearsă; nimic altceva atins"
cp "$W/ls-xcode.txt" "$W/ls-flags.txt" "$W/xcode-doctypes.json" "$W/xcode-uti.json" "$W/nested.tsv" "$W/png/" 2>/dev/null
tar -C "$W" -czf - png >&3
curata; PROBA_REG=""; rm -rf "$W"
echo "GG_XCODE_ICON_R1=TERMINAT"
REMOTE
rc=$?
( cd "$OUT" && tar -xzf dovezi.tgz 2>/dev/null )
echo "rc=$rc  raport: $LOG   iconițe: $OUT/png" | tee -a "$LOG"
: # fără ferestre deschise pe iMac (rulare automată)
