#!/bin/bash
# GG-XCODE-LANSATOR-REPARATIE-R1 — ruleaza pe iMac; se executa pe MacBook (utilizator gg-user, fara sudo). Scrie DOAR pe Data, in contul lui gg-user:
#   (1) opreste testul Swift ramas agatat (swift-frontend ... -primary-file s.swift), pentru ca masina sa nu mai fie incarcata de el;
#   (2) inlocuieste executabilul HAO din proiectia Xcode-Locations existenta (v1-d82da…, pastrata) cu /usr/libexec/hao curent (f0865a17 -> d838eee0);
#       copia veche ramane in ~/Developer/GoldenGateToolchain-Backups; la esec proba readuce automat copia veche;
#   (3) reinregistreaza lansatorul /Applications/Xcode.app in Launch Services (lsregister -f, doar acest bundle);
#   (4) proba fara GUI: xcodebuild -version PRIN proiectie, cu HAO-ul din proiectie.
# NU atinge macOS, OCLP, PSP, EFI, /Applications/Xcode-27.2.app, lansatorul (nu se re-semneaza: nu se modifica nimic in el).
set -u
MB=gg-user@192.0.2.10; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Xcode-Lansator-Reparatie-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -T $MB 'cat > /tmp/ggxl.sh; bash /tmp/ggxl.sh </dev/null; rm -f /tmp/ggxl.sh' <<'REMOTE'
set -u
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
A=/Applications/Xcode.app; X=/Applications/Xcode-27.2.app; L="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"
HAO=/usr/libexec/hao
echo "== Reparatie lansator Xcode $(date)  build=$(sw_vers -buildVersion) boot=$(mount | grep ' / ' | awk '{print $1}')"
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(sysctl -n hw.model)" = MacBookPro9,1 ] || { echo "STOP: alta masina/build"; exit 1; }
[ "$(id -u)" = 501 ] || { echo "STOP: nu e gg-user"; exit 1; }
V=$(ls -d "$L"/v1-* 2>/dev/null); [ "$(echo "$V" | grep -c .)" = 1 ] || { echo "STOP: proiectii v1-*: $(echo "$V" | grep -c .) (asteptat 1)"; exit 1; }
M="$V/Xcode.app/Contents/MacOS"; [ -f "$M/hao" ] && [ -f "$M/Xcode" ] || { echo "STOP: lipsesc fisiere in proiectie"; exit 1; }
codesign --verify --strict "$A" 2>/dev/null || { echo "STOP: lansatorul nu are semnatura valida"; exit 1; }
ps -axo pid,command | grep -E 'GoldenGateStart|/Xcode-27.2.app/Contents/MacOS/Xcode|Xcode-Locations/.*/MacOS/(Xcode|hao)' | grep -v grep && { echo "STOP: Xcode/lansatorul ruleaza; inchide-l (Cmd-Q) si ruleaza din nou"; exit 1; }
echo "-- 1 test Swift ramas agatat"
P=$(ps -axo pid,command | grep -E 'swift-frontend -frontend -c -primary-file s\.swift' | grep -v grep | awk '{print $1}')
if [ -n "$P" ]; then kill $P; sleep 2; ps -p $P >/dev/null 2>&1 && kill -9 $P; echo "oprit: $P"; else echo "niciunul"; fi
echo "-- 2 HAO din proiectie: $(shasum -a 256 "$M/hao" | cut -c1-16) -> curent $(shasum -a 256 $HAO | cut -c1-16)"
B="$HOME/Developer/GoldenGateToolchain-Backups/Xcode-Lansator-E-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$B" || exit 1
MODE=$(stat -f %Lp "$M/hao"); cp -p "$M/hao" "$B/hao.proiectie-veche" && echo "backup: $B/hao.proiectie-veche (mod $MODE)"
if [ "$(shasum -a 256 "$M/hao" | cut -d' ' -f1)" = "$(shasum -a 256 $HAO | cut -d' ' -f1)" ]; then echo "deja identic"; else
  T=$(mktemp "$M/.hao-nou.XXXXXX") && cat $HAO > "$T" && chmod "$MODE" "$T" && mv -f "$T" "$M/hao" || { echo "STOP: nu pot inlocui hao"; rm -f "$T"; exit 1; }
fi
[ "$(shasum -a 256 "$M/hao" | cut -d' ' -f1)" = "$(shasum -a 256 $HAO | cut -d' ' -f1)" ] && echo "hao proiectie = hao curent ✓" || { echo "STOP: copia difera"; exit 1; }
echo "-- 3 Launch Services: reinregistrez doar lansatorul"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
t 60 $LS -f "$A" 2>&1 | tail -2; echo "lsregister rc=$?"
echo "-- 4 proba fara GUI: xcodebuild -version prin proiectie (cu HAO din proiectie; pana la 5 minute la prima rulare)"
DEV="$V/Xcode.app/Contents/Developer"
OUT=$(t 300 env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin DEVELOPER_DIR="$DEV" XCODE_DEVELOPER_DIR_PATH="$DEV" "$M/hao" -- "$DEV/usr/bin/xcodebuild" -version 2>&1 | head -5)
echo "$OUT"
if echo "$OUT" | grep -q 'Build version 27B52'; then
  echo "PASS proba xcodebuild prin proiectie"
  echo "GG_XCODE_LANSATOR=PASS. Acum, pe MacBook: Finder -> Applications -> Xcode (un singur Xcode, fara semn interzis) -> deschide-l; apoi Settings -> Locations."
  echo "Rollback hao: cp -p \"$B/hao.proiectie-veche\" \"$M/hao\""
else
  echo "FAIL proba -> readuc hao vechi"; cp -p "$B/hao.proiectie-veche" "$M/hao" && echo "restaurat: $(shasum -a 256 "$M/hao" | cut -c1-16)"
  echo "GG_XCODE_LANSATOR=FAIL (nimic altceva modificat)"
fi
REMOTE
echo "rc=$?  jurnal: $LOG"
