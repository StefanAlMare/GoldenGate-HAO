#!/bin/bash
# GG-C2X-03b R1 · CORE2 · rulat pe iMac, P5Q în Golden (C2N-B). Partea de copiere din GG-C2-81 (fără matricea de test, care a trecut pe 10.12):
# serviciul Swift Build 6.4.2 nativ Intel construit pentru CORE2 (a6ae5aa5, aprobat de gg-user 10.12 18:19) → ~/Developer/GG-C2-SWB
# și Swift 6.4.2 swift.org (semnat Apple, nedespachetat în sistem) → ~/Developer/GG-C2-SW642. Fără sudo, nimic în sistem.
set -u; T=${GG_P5Q:-gg-user@192.0.2.10}; C=$(cd "$(dirname "$0")/.." && pwd); R=$C/rapoarte; mkdir -p "$R"
TCD="$HOME/Desktop/Golden/GG-CORE2/C2-07-TOOLCHAIN"; st=$(date +%Y%m%d-%H%M%S); OUT=$R/swb03b-$st.txt
CP=${GG_CP:-$(mktemp -u /tmp/gg-c2x-ssh.XXXXXX)}; O=(-o ConnectTimeout=60 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_c2nb_p5q -o StrictHostKeyChecking=accept-new)
fin(){ [[ -n ${GG_CP:-} ]] && return; ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
exec > >(tee "$OUT") 2>&1
fail(){ echo "OPRIT: $*"; echo GG_C2X_03B=FAIL; exit 1; }
[[ $(ssh "${O[@]}" $T 'sw_vers -buildVersion') == 26B131 ]] || fail 'P5Q nu e în Golden.'
SH=$(cut -c1-64 "$TCD/swb/SWBBuildServiceBundle.sha256"); [[ $(shasum -a 256 "$TCD/swb/pachet/SWBBuildServiceBundle" | cut -c1-64) == "$SH" ]] || fail 'serviciul de pe iMac nu are SHA-ul aprobat (a6ae5aa5).'
if [[ $(ssh "${O[@]}" $T 'shasum -a 256 ~/Developer/GG-C2-SWB/SWBBuildServiceBundle 2>/dev/null | cut -c1-64') == "$SH" ]]; then echo "  serviciul Swift Build există deja pe P5Q"; else
  echo "[$(date +%T)] copiez serviciul Swift Build (${SH:0:16}, 43 MB) în ~/Developer/GG-C2-SWB"
  tar -C "$TCD/swb/pachet" -cf - . | ssh "${O[@]}" $T 'rm -rf ~/Developer/GG-C2-SWB && mkdir -p ~/Developer/GG-C2-SWB && tar -C ~/Developer/GG-C2-SWB -xf -' || fail 'copierea serviciului.'
fi
[[ $(ssh "${O[@]}" $T 'shasum -a 256 ~/Developer/GG-C2-SWB/SWBBuildServiceBundle | cut -c1-64') == "$SH" ]] && echo "  PASS serviciul pe P5Q = ${SH:0:16}" || fail 'serviciul de pe P5Q diferă.'
SF=$(cat "$TCD/swift642/swift-frontend.sha16"); PL="$TCD/swift642/x/swift-6.4.2-RELEASE-osx-package.pkg/Payload"
if [[ $(ssh "${O[@]}" $T 'shasum -a 256 ~/Developer/GG-C2-SW642/usr/bin/swift-frontend 2>/dev/null | cut -c1-16') == "$SF" ]]; then echo "  Swift 6.4.2 există deja pe P5Q"; else
  [[ -d $PL ]] || fail "lipsește pe iMac $PL"
  fr=$(ssh "${O[@]}" $T "df -k ~ | awk 'NR==2{print int(\$4/1048576)}'"); echo "[$(date +%T)] copiez Swift 6.4.2 (4,9 GB) în ~/Developer/GG-C2-SW642; liber pe P5Q: ${fr} GB"
  (( ${fr:-0} >= 12 )) || fail 'sub 12 GB liberi pe P5Q'
  tar -C "$PL" -cf - . | ssh "${O[@]}" $T 'rm -rf ~/Developer/GG-C2-SW642.part && mkdir -p ~/Developer/GG-C2-SW642.part && tar -C ~/Developer/GG-C2-SW642.part -xf - && rm -rf ~/Developer/GG-C2-SW642 && mv ~/Developer/GG-C2-SW642.part ~/Developer/GG-C2-SW642' || fail 'copierea Swift 6.4.2.'
fi
[[ $(ssh "${O[@]}" $T 'shasum -a 256 ~/Developer/GG-C2-SW642/usr/bin/swift-frontend | cut -c1-16') == "$SF" ]] && echo "  PASS Swift 6.4.2 pe P5Q = $SF" || fail 'Swift 6.4.2 de pe P5Q diferă.'
v=$(ssh "${O[@]}" $T 'perl -e "alarm 120; exec @ARGV" ~/Developer/GG-C2-SW642/usr/bin/swiftc --version 2>&1 | grep -v ^dyld | head -1'); echo "  swiftc 6.4.2 pe Q9300: ${v:-nimic}"
[[ $v == *"6.4.2"* ]] || fail 'swiftc 6.4.2 nu rulează pe P5Q.'
echo GG_C2X_03B=PASS; echo "raport: $OUT"
