#!/bin/bash
# GG-C2-34-IMAC · rulează GG-C2-34 în Golden (USER, fără sudo). Argument opțional: --revert
R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S)
ssh -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q USER@192.0.2.242 "bash -s -- ${1:-}" < "$(dirname "$0")/GG-C2-34-PROIECTIE.sh" 2>&1 | grep -v '^dyld' | tee "$R/proiectie-$st.txt"
