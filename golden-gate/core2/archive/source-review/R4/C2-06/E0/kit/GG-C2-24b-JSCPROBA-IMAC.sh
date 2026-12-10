#!/bin/bash
# GG-C2-24b-IMAC · rulat pe iMac, P5Q în Golden. Doar citire, fără sudo.
R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S)
ssh -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q USER@192.0.2.242 'bash -s' < "$(dirname "$0")/GG-C2-24b-JSCPROBA.sh" 2>&1 | grep -v '^dyld' | tee "$R/jscproba-$st.txt"
