#!/bin/bash
R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S)
ssh -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q USER@192.0.2.242 'bash -s' < "$(dirname "$0")/GG-C2-31-LANSATOR-DIRECT.sh" 2>&1 | grep -v '^dyld' | tee "$R/lansator-direct-$st.txt"
