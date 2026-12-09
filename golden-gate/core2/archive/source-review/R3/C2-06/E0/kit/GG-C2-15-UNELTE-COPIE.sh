#!/bin/bash
# GG-C2-15-UNELTE-COPIE · CORE2 · rulat în Golden pe P5Q cu sudo (prin GG-C2-15-UNELTE-COPIE-IMAC.sh).
# Copiază de pe drive-ul extern „macOS - Data” în Golden (volumul Data, aceleași căi ca pe MBP91), fără să suprascrie nimic:
#   /Applications/Xcode-27.2.app (27B52), /Applications/Xcode.app (lansatorul GoldenGate), /opt/local (MacPorts),
#   /Library/Developer/CommandLineTools (dacă există pe drive); apoi /etc/paths.d/macports și xcode-select.
# Drive-ul extern doar se citește. --revert scoate exact ce a creat această comandă (după chitanță).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
MODE=${1:---apply}
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
[[ $(sw_vers -buildVersion) == 26B131 ]] || { echo 'OPRIT: nu e Golden 26B131'; echo 'GG_C2_15=FAIL'; exit 1; }
p(){ echo "[$(date +%H:%M:%S)] $*"; }
SRC="/Volumes/macOS - Data"; DST=/System/Volumes/Data; DB=/private/var/db/gg-c2-unelte; mkdir -p "$DB"; chmod 700 "$DB"
ITEMS=(Applications/Xcode-27.2.app Applications/Xcode.app opt/local Library/Developer/CommandLineTools)
if [[ $MODE == --revert ]]; then
  R=$(ls -t "$DB"/creat-*.txt 2>/dev/null | head -1); [[ -n $R ]] || { p 'nicio chitanță: nimic de scos'; echo 'GG_C2_15=FAIL'; exit 1; }
  while IFS= read -r x; do [[ -n $x && $x != /* ]] || continue; p "scot /$x"; rm -rf "${DST:?}/$x"; done < "$R"
  grep -q '^/etc/paths.d/macports$' "$R" && rm -f /etc/paths.d/macports && p 'scos /etc/paths.d/macports'
  xcode-select -r 2>/dev/null; mv "$R" "$R.anulat"; echo 'GG_C2_15=REVERT'; exit 0
fi
[[ -d $SRC/Applications/Xcode-27.2.app && -x $SRC/opt/local/bin/port ]] || { p "OPRIT: pe $SRC nu găsesc Xcode-27.2.app și /opt/local"; echo 'GG_C2_15=FAIL'; exit 1; }
b=$(defaults read "$SRC/Applications/Xcode-27.2.app/Contents/version" ProductBuildVersion 2>/dev/null); p "sursă: Xcode-27.2.app build $b"
need=0; COPY=()
for x in "${ITEMS[@]}"; do
  [[ -e $SRC/$x ]] || { p "pe drive nu există /$x (sar)"; continue; }
  [[ -e $DST/$x ]] && { p "în Golden există deja /$x: NU îl ating"; continue; }
  k=$(du -sk "$SRC/$x" 2>/dev/null | awk '{print $1}'); need=$((need+k)); COPY+=("$x"); p "de copiat /$x: $((k/1024)) MB"
done
free=$(df -k "$DST" | awk 'NR==2{print $4}'); p "necesar $((need/1024)) MB, liber $((free/1024)) MB"
(( need + 5242880 < free )) || { p 'OPRIT: spațiu insuficient (păstrez 5 GB rezervă)'; echo 'GG_C2_15=FAIL'; exit 1; }
R=$DB/creat-$(date +%Y%m%d-%H%M%S).txt; : > "$R"
for x in "${COPY[@]}"; do
  p "copiez /$x (poate dura minute)"; mkdir -p "$(dirname "$DST/$x")"
  if ditto "$SRC/$x" "$DST/$x.gg-new" && mv "$DST/$x.gg-new" "$DST/$x"; then echo "$x" >> "$R"; p "  gata /$x"
  else rm -rf "${DST:?}/$x.gg-new"; p "  EȘEC la /$x"; echo 'GG_C2_15=FAIL'; exit 1; fi
done
if [[ ! -e /etc/paths.d/macports ]]; then printf '/opt/local/bin\n/opt/local/sbin\n' > /etc/paths.d/macports; chmod 644 /etc/paths.d/macports; echo /etc/paths.d/macports >> "$R"; p 'creat /etc/paths.d/macports'; fi
if [[ -d /Library/Developer/CommandLineTools ]]; then xcode-select -s /Library/Developer/CommandLineTools; else xcode-select -s /Applications/Xcode-27.2.app/Contents/Developer; fi
p "xcode-select: $(xcode-select -p 2>&1)"
p "port: $(/opt/local/bin/port version 2>&1 | head -1)"
p "porturi cerute: $(/opt/local/bin/port -q installed requested 2>/dev/null | wc -l | tr -d ' ')"
p "clang: $(xcrun --find clang 2>&1)"
p "chitanță: $R"; echo 'GG_C2_15=GATA'
