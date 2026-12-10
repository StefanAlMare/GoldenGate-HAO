#!/bin/bash
# GG-C2-68-COMPILARE-IMAC · CORE2 · rulat pe iMac, P5Q în GOLDEN, fără sudo. Testele de compilare echivalente MBP91 (GG-BUILD-MATRICE/SWIFTPM/REGRESIE):
# trimite kit/compilare (matrice.sh + surse) în ~/GG-E0/c2-68, rulează matricea (C, C++17, ObjC, Swift, AppKit .app × x86_64/arm64/universal,
# rulare nativă + HAO, ISA Penryn, SwiftPM build/test/release, xcodebuild), aduce raportul și șterge tot de pe Golden. ~15-40 min.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/compilare68-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ConnectTimeout=90 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion && rm -rf ~/GG-E0/c2-68 && mkdir -p ~/GG-E0/c2-68') || { echo 'OPRIT: conectare.'; echo GG_C2_68_IMAC=FAIL; exit 1; }
[[ $v == 26B131 ]] || { echo 'OPRIT: P5Q nu e în Golden.'; echo GG_C2_68_IMAC=FAIL; exit 1; }
scp -q -r "${O[@]}" "$K/compilare/matrice.sh" "$K/compilare/src" "$T:GG-E0/c2-68/" || { echo 'OPRIT: copierea.'; echo GG_C2_68_IMAC=FAIL; exit 1; }
echo "[$(date +%T)] rulează matricea în Golden (15-40 min)"
ssh "${O[@]}" $T 'bash ~/GG-E0/c2-68/matrice.sh; rm -rf ~/GG-E0/c2-68' 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_68_IMAC=GATA
