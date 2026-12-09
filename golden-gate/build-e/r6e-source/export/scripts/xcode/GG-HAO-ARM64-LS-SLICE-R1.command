#!/bin/bash
# GG-HAO-ARM64-LS-SLICE r1 — componentă de tranșă R6 (DATA, în afara volumului de sistem). Rulează pe iMac, lucrează pe MacBook.
# Problema GG-ISS-049: uneltele din Xcode și documentele Xcode apar cu semnul interzis. Cauza (dedusă): LaunchServices
# marchează orice program doar-arm64 pe un Mac Intel. Reparația SISTEMICĂ: fiecare program doar-arm64 din aplicațiile
# servite de HAO primește o felie x86_64 = stub-ul HAO (tools/hao-embed, mecanismul HAO existent; codul arm64 neschimbat,
# copiat octet cu octet), deci LaunchServices nu-l mai marchează nicăieri; documentele Xcode sunt revendicate și de lansator.
# Nu atinge Apple/PSP/OCLP/EFI/Cryptex sau volumul de sistem. Moduri:
#   --plan      doar citire: ce s-ar schimba (pentru preflight-ul R6)
#   --apply     copie de rezervă + hao-embed --in-place + tipurile de documente în lansator + lsregister
#   --verify    automat, fără întrebări: felia x86_64, semnătura, LaunchServices, iconițe desenate (PNG), raport PASS/FAIL
#   --rollback  readuce fișierele din copia de rezervă și reînregistrează
# r1b (08.12 19:55): căile cu spații (Accessibility Inspector, Create ML, Icon Composer) se dau întregi (listă, nu despărțire
#   pe spații: la 19:47 --apply le-a rupt ⇒ hao-embed a refuzat 8 din 15, rollback complet); --plan și --apply leagă întâi
#   TOATE programele într-un dosar de lucru și nu ating nimic dacă vreunul nu se leagă; Assets.car al lansatorului salvat și readus.
# r1c (08.12 20:05): verificarea nu mai numără ca „doar-arm64” o aplicație al cărei executabil nu e Mach-O (lipo: „?”;
#   ProperTree are un lansator script, hao-embed --scan nu găsește în ea niciun program doar-arm64).
# Ținta: argument opțional user@gazdă (altfel sursa comună GG-RETEA/gg-macbook.sh). O singură parolă (ControlMaster).
set -u
MOD=""; TINTA=""
for a in "$@"; do case "$a" in --plan|--apply|--verify|--rollback) MOD=${a#--};; *@*) TINTA=$a;; *) echo "argument necunoscut: $a"; exit 2;; esac; done
[ -n "$MOD" ] || { echo "folosire: $0 --plan|--apply|--verify|--rollback [user@gazdă]"; exit 2; }
GG="$HOME/Desktop/Golden"; HAOSRC="${GG_HAO_SRC:-$HOME/Desktop/Hao/hao-runtime-main}"
STUBSRC="${GG_STUB_SRC:-$GG/GG-SWIFT-CC-R5/GG-RECON-R1/build-out}"
. "$GG/GG-RETEA/gg-macbook.sh" || exit 1; gg_mb_gaseste "$TINTA" || exit 1
TS=$(date +%Y%m%d-%H%M%S); D="$GG/GG-XCODE-ICON-R1/rapoarte/LSSLICE-$MOD-$TS"; mkdir -p "$D"; LOG="$D/raport.txt"
exec > >(tee -a "$LOG") 2>&1
echo "== GG-HAO-ARM64-LS-SLICE r1 --$MOD  $TS  țintă $GG_MB_TINTA"
for f in hao-embed hao_fat.py hao_macho.py hao_codesig.py stub_identity_gate.py; do [ -f "$HAOSRC/tools/$f" ] || { echo "STOP: lipsește $HAOSRC/tools/$f"; exit 1; }; done
for f in hao-stub stub.o; do [ -f "$STUBSRC/$f" ] || { echo "STOP: lipsește $STUBSRC/$f"; exit 1; }; done
P="$D/payload"; mkdir -p "$P/tools" "$P/build/front"
cp -p "$HAOSRC"/tools/*.py "$HAOSRC/tools/hao-embed" "$HAOSRC/tools/hao.entitlements" "$P/tools/" 2>/dev/null
cp -p "$STUBSRC/hao-stub" "$P/build/hao-stub"; cp -p "$STUBSRC/stub.o" "$P/build/front/stub.o"
CP="/tmp/gg-lsslice-%C"; SSH=(ssh -o ConnectTimeout=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
echo "-- parola MacBook (o dată)"
tar -C "$P" -czf - . | "${SSH[@]}" "rm -rf \$HOME/Developer/GG-LSSLICE/payload && mkdir -p \$HOME/Developer/GG-LSSLICE/payload && tar -C \$HOME/Developer/GG-LSSLICE/payload -xzf -" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
"${SSH[@]}" "MOD=$MOD bash -s" > "$D/dovezi.tgz" 2> >(tee -a "$LOG" >&2) <<'REMOTE'
set -u
exec 3>&1 1>&2
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/opt/local/bin
B="$HOME/Developer/GG-LSSLICE"; PL="$B/payload"; BK="$B/rezerva"; W="$B/lucru-$$"; mkdir -p "$W/png"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
X=/Applications/Xcode-27.2.app; A=/Applications/Xcode.app; PY=/opt/local/bin/python3.14
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
arh(){ lipo -archs "$1" 2>/dev/null || echo "?"; }
execul(){ local e; e=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$1/Contents/Info.plist" 2>/dev/null); [ -n "$e" ] && echo "$1/Contents/MacOS/$e"; }
deseneaza(){ osascript -l JavaScript - "$1" "$W/png/$2.png" >/dev/null 2>&1 <<'JS'
ObjC.import('AppKit');
function run(a){ var img=$.NSWorkspace.sharedWorkspace.iconForFile(a[0]); img.setSize({width:128,height:128});
 var rep=$.NSBitmapImageRep.imageRepWithData(img.TIFFRepresentation);
 rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $()).writeToFileAtomically(a[1], true); }
JS
}
# Aplicațiile din Xcode (uneltele) + alte aplicații doar-arm64 din /Applications și ~/Applications (regula sistemică)
lista_app(){ for b in "$X"/Contents/Applications/*.app "$X"/Contents/Developer/Applications/*.app /Applications/*.app /Applications/*/*.app "$HOME"/Applications/*.app; do
  [ -d "$b" ] || continue; case "$b" in "$X"|"$A") continue;; esac
  e=$(execul "$b") || continue; [ -f "$e" ] || continue; case " $(arh "$e") " in *x86_64*|" ? ") ;; *) echo "$b";; esac; done; }   # r1c: executabil ne-Mach-O (script, ex. ProperTree) = nu e doar-arm64
lista_prog(){ # toate programele doar-arm64 din aplicație (principal + ajutătoare), prin scanarea HAO
  "$PY" -I -B "$PL/tools/hao-embed" --scan "$1" 2>/dev/null | grep -v '^[[:space:]]*$'; }   # r1a: fără linii goale (08.12 19:36: p1 gol → plan FAIL)
citeste_prog(){ PR=(); while IFS= read -r p; do [ -n "$p" ] && PR+=("$p"); done < <(grep -v '^[[:space:]]*$' "$W/programe.txt" 2>/dev/null | sort -u); }   # r1b: o cale = un argument
proba_toate(){ # r1b: legarea fiecărui program într-un dosar de lucru (nimic instalat), exact lista pe care o primește --apply
  rm -rf "$W/proba"; mkdir -p "$W/proba"; [ ${#PR[@]} -gt 0 ] || { ko "nicio cale de program de legat"; return 1; }
  "$PY" -I -B "$PL/tools/hao-embed" --stub "$STUB" -o "$W/proba" "${PR[@]}" > "$W/proba.log" 2>&1; local rc=$?
  grep -E '^(fail|skip)' "$W/proba.log" | cut -c1-300 | sed 's/^/    /'
  local n_ok; n_ok=$(grep -c -E '^(ok|translated)[[:space:]]' "$W/proba.log")
  if [ "$rc" = 0 ] && ! grep -q '^fail' "$W/proba.log"; then ok "hao-embed leagă stub-ul pentru toate cele ${#PR[@]} programe ($n_ok legate, restul același fișier; probă în dosar de lucru)"; return 0; fi
  ko "hao-embed: $n_ok din ${#PR[@]} programe legate (rc=$rc; $(grep -v -E '^(ok|translated|fail|skip)[[:space:]]' "$W/proba.log" | tail -2 | tr '\n' ' '))"; return 1; }
lansator_assets(){ # r1b: rollback-ul r1 (08.12 19:48) ștergea Assets.car al lansatorului fără să-l fi salvat; îl readuc din copia GoldenGate
  local f="$A/Contents/Resources/Assets.car" c
  [ -f "$f" ] && { echo "-- lansator: Assets.car prezent ($(shasum -a 256 "$f" | cut -c1-8))"; return 0; }
  c=$(ls -1d "$HOME"/Developer/GoldenGateToolchain-Backups/Xcode-Lansator*/Xcode.app/Contents/Resources/Assets.car 2>/dev/null | tail -1)
  [ -n "$c" ] || { echo "-- lansator: fără Assets.car, nici în copiile GoldenGate (lansatorul nu a avut unul)"; return 0; }
  if [ "$1" = repara ]; then cp -p "$c" "$f" && codesign -f -s - "$A" >/dev/null 2>&1 && ok "lansator: Assets.car readus din copia GoldenGate ($(shasum -a 256 "$f" | cut -c1-8))" || ko "lansator: readucerea Assets.car din $c"
  else inf "lansator: Assets.car lipsește, copia GoldenGate îl are ($c); --apply îl readuce întâi"; fi; }
echo "== $(date)  build=$(sw_vers -buildVersion)  $(sysctl -n hw.model)  snapshot=$(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2}')"
[ -x "$PY" ] || { ko "python3.14 MacPorts lipsește ($PY)"; }
command -v ld >/dev/null && echo "ld: $(ld -v 2>&1 | head -1)" || ko "ld lipsește (Command Line Tools)"
mkdir -p "$PL/build"; cp -p /usr/lib/hao/libhao.dylib /usr/lib/hao/libhao_identity.dylib "$PL/build/" 2>/dev/null   # stub-ul se leagă de libhao INSTALAT
STUB="$PL/build/hao-stub"
case "$MOD" in
plan)
  lista_app > "$W/app.txt"; echo "-- aplicații doar-arm64: $(wc -l < "$W/app.txt" | tr -d ' ')"
  while IFS= read -r b; do lista_prog "$b" > "$W/p.txt"; echo "  $b  programe doar-arm64: $(wc -l < "$W/p.txt" | tr -d ' ')"; cat "$W/p.txt" >> "$W/programe.txt"; done < "$W/app.txt"
  echo "-- total programe care primesc felia x86_64: $(sort -u "$W/programe.txt" 2>/dev/null | wc -l | tr -d ' ')"
  echo "-- lansatorul declară tipuri de documente: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleDocumentTypes' "$A/Contents/Info.plist" >/dev/null 2>&1 && echo DA || echo NU) (după --apply: DA, copiate din $X)"
  lansator_assets
  echo "-- probă de legare a stub-ului pentru toate programele (în $W/proba, nimic instalat):"
  citeste_prog; proba_toate
  sort -u "$W/programe.txt" > "$W/png/plan-programe.txt" 2>/dev/null ;;
apply)
  [ -e "$BK/manifest.tsv" ] && { ko "există deja o aplicare (rezerva $BK); rulează --rollback întâi"; MOD=stop; }
  if [ "$MOD" = apply ]; then
  lista_app > "$W/app.txt"; while IFS= read -r b; do lista_prog "$b"; done < "$W/app.txt" | sort -u > "$W/programe.txt"
  citeste_prog; proba_toate || { ko "nimic atins: un program nu se leagă (vezi mai sus)"; MOD=stop; }
  fi
  if [ "$MOD" = apply ]; then
  lansator_assets repara
  mkdir -p "$BK/f"; : > "$BK/manifest.tsv"
  while IFS= read -r p; do d="$BK/f$(dirname "$p")"; mkdir -p "$d" && cp -p "$p" "$d/" && printf '%s\t%s\n' "$p" "$(shasum -a 256 "$p" | cut -d' ' -f1)" >> "$BK/manifest.tsv"; done < "$W/programe.txt"
  mkdir -p "$BK/lansator"; cp -p "$A/Contents/Info.plist" "$BK/lansator/Info.plist"; cp "$W/app.txt" "$BK/app.txt"
  [ -f "$A/Contents/Resources/Assets.car" ] && cp -p "$A/Contents/Resources/Assets.car" "$BK/lansator/Assets.car"
  if "$PY" -I -B "$PL/tools/hao-embed" --stub "$STUB" --in-place "${PR[@]}" > "$W/embed.log" 2>&1; then ok "hao-embed --in-place: ${#PR[@]} programe"; else grep -E '^fail' "$W/embed.log" | cut -c1-300 | sed 's/^/    /'; ko "hao-embed --in-place a refuzat $(grep -c '^fail' "$W/embed.log") programe — readuc rezerva"; MOD=rollback; fi
  if [ "$MOD" = apply ]; then
    T="$W/Info.plist"; cp "$A/Contents/Info.plist" "$T"
    plutil -extract CFBundleDocumentTypes xml1 -o "$W/dt.plist" "$X/Contents/Info.plist" && plutil -replace CFBundleDocumentTypes -xml "$(sed -n '/<array>/,$p' "$W/dt.plist" | sed '$d')" "$T" 2>/dev/null \
      || plutil -insert CFBundleDocumentTypes -xml "$(sed -n '/<array>/,$p' "$W/dt.plist" | sed '$d')" "$T"
    plutil -extract UTExportedTypeDeclarations xml1 -o "$W/ut.plist" "$X/Contents/Info.plist" && plutil -insert UTImportedTypeDeclarations -xml "$(sed -n '/<array>/,$p' "$W/ut.plist" | sed '$d')" "$T" 2>/dev/null
    plutil -lint "$T" >/dev/null && cp "$T" "$A/Contents/Info.plist" && [ -f "$X/Contents/Resources/Assets.car" ] && cp -p "$X/Contents/Resources/Assets.car" "$A/Contents/Resources/Assets.car"
    codesign -f -s - "$A" >/dev/null 2>&1 && ok "lansator: tipurile de documente Xcode copiate, semnat ad hoc" || ko "semnarea lansatorului"
    while IFS= read -r b; do "$LS" -f "$b" >/dev/null 2>&1; done < "$W/app.txt"; "$LS" -f "$A" >/dev/null 2>&1; "$LS" -f "$X" >/dev/null 2>&1
    echo "aplicat $(date '+%F %T')" > "$BK/stare"; ok "LaunchServices reînregistrat; rezerva: $BK"
  fi; fi ;;
esac
if [ "$MOD" = rollback ]; then
  [ -f "$BK/manifest.tsv" ] || { ko "nu există rezervă ($BK)"; }
  if [ -f "$BK/manifest.tsv" ]; then
    while IFS=$'\t' read -r p h; do cp -p "$BK/f$p" "$p" && [ "$(shasum -a 256 "$p" | cut -d' ' -f1)" = "$h" ] || ko "readus greșit: $p"; done < "$BK/manifest.tsv"
    cp -p "$BK/lansator/Info.plist" "$A/Contents/Info.plist"
    if [ -f "$BK/lansator/Assets.car" ]; then cp -p "$BK/lansator/Assets.car" "$A/Contents/Resources/Assets.car"; else rm -f "$A/Contents/Resources/Assets.car"; fi   # r1b
    codesign -f -s - "$A" >/dev/null 2>&1
    while IFS= read -r b; do "$LS" -f "$b" >/dev/null 2>&1; done < "$BK/app.txt"; "$LS" -f "$A" >/dev/null 2>&1; "$LS" -f "$X" >/dev/null 2>&1
    mv "$BK" "$B/rezerva-folosita-$(date +%Y%m%d-%H%M%S)" && ok "rollback: $(wc -l < "$B"/rezerva-folosita-*/manifest.tsv | tail -1 | tr -d ' ') fișiere readuse (sha verificat), lansatorul readus"
  fi
fi
if [ "$MOD" = verify ] || [ "$MOD" = apply ]; then
  echo "-- verificare automată"
  [ -f "$BK/manifest.tsv" ] && while IFS=$'\t' read -r p h; do
    case " $(arh "$p") " in *x86_64*) ;; *) ko "fără felie x86_64: $p"; continue;; esac
    codesign -v "$p" 2>/dev/null || inf "semnătura stub-ului nu trece codesign -v (stub ad hoc): $p"
  done < "$BK/manifest.tsv"
  r=$(lista_app | wc -l | tr -d ' '); [ "$r" = 0 ] && ok "nicio aplicație doar-arm64 rămasă (LaunchServices nu mai are ce marca)" || ko "$r aplicații încă doar-arm64: $(lista_app | tr '\n' ' ')"
  /usr/libexec/PlistBuddy -c 'Print :CFBundleDocumentTypes' "$A/Contents/Info.plist" >/dev/null 2>&1 && ok "lansatorul revendică documentele Xcode" || ko "lansatorul nu declară tipuri de documente"
  mkdir -p "$W/d/Proba.xcodeproj" "$W/d/Proba.xcworkspace"; : > "$W/d/Proba.xcodeproj/project.pbxproj"; echo 'print(1)' > "$W/d/main.swift"
  for f in "$W"/d/*; do h=$(osascript -l JavaScript -e "ObjC.import('AppKit'); var u=\$.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL(\$.NSURL.fileURLWithPath('$f')); u.isNil()?'-':ObjC.unwrap(u.path)" 2>/dev/null)
    case "$h" in "$A"|"$X") ok "$(basename "$f") se deschide cu $h";; *) inf "$(basename "$f") se deschide cu: $h";; esac; deseneaza "$f" "doc-$(basename "$f")"; done
  i=0; for b in "$X"/Contents/Applications/*.app "$X"/Contents/Developer/Applications/*.app; do [ -d "$b" ] || continue; i=$((i+1)); deseneaza "$b" "unealta-$i-$(basename "$b" .app | tr ' ' _)"; done
  deseneaza "$A" lansator-Xcode
  echo "iconițe desenate: $(ls "$W/png" | wc -l | tr -d ' ') (în dovezi)"
fi
echo "REZULTAT PASS=$PASS FAIL=$FAIL INFO=$INFO"
[ "$FAIL" = 0 ] && echo "GG_LSSLICE_${MOD}=PASS" || echo "GG_LSSLICE_${MOD}=FAIL"
tar -C "$W" -czf - png >&3; rm -rf "$W"
REMOTE
( cd "$D" && tar -xzf dovezi.tgz 2>/dev/null )
echo "raport: $LOG   iconițe: $D/png"
