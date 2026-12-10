#!/bin/bash
# GG-C2-68-OPRIRE · CORE2 · oprește pe Golden DOAR procesele testului de compilare GG-C2-68 (matrice.sh și compilatoarele Swift
# pornite de el, rămase după limita de timp) și șterge directoarele lui de lucru. Fără sudo. Rulat pe iMac, P5Q în Golden.
T=OWNER@HOST
ssh -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q $T 'bash -s' <<'G'
pkill -f "GG-E0/c2-68/matrice.sh"; pkill -f "swift-frontend -frontend -c -primary-file src/"; pkill -f "swift-build -c debug --arch x86_64"; pkill -f "swift-build -c release"; pkill -f "swift test --arch"; pkill -f "xcodebuild -scheme GGPkg"
sleep 3; rest=$(ps -axo pid,command | grep -E "GG-E0/c2-68|primary-file src/|GG-C2-Compilare" | grep -v grep | wc -l | tr -d " ")
rm -rf "${HOME:?}/Developer/GG-C2-Compilare" "${HOME:?}/GG-E0/c2-68"
echo "procese rămase: $rest; directoare: $(ls -d ~/Developer/GG-C2-Compilare ~/GG-E0/c2-68 2>/dev/null | wc -l | tr -d " ") rămase"; uptime
G
echo GG_C2_68_OPRIRE=GATA
