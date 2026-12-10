#!/bin/bash
R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); T=OWNER@HOST
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
ssh "${O[@]}" $T 'bash -s' < "$(dirname "$0")/GG-C2-48-CITIRE.sh" 2>&1 | grep -v '^dyld' | tee "$R/captura-$st.txt"
scp -q "${O[@]}" "$T:GG-E0/captura.tgz" "$R/captura-$st.tgz" && ssh "${O[@]}" $T 'rm -f GG-E0/captura.tgz'; ssh "${O[@]}" -O exit $T 2>/dev/null; echo GG_C2_48_IMAC=GATA
