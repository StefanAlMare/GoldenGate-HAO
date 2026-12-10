#!/bin/bash
R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); T=USER@192.0.2.242
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
ssh "${O[@]}" $T 'bash -s' < "$(dirname "$0")/GG-C2-41-GPU-SAMPLE.sh" 2>&1 | grep -v '^dyld' | tee "$R/gpu-sample-$st.txt"
scp -q "${O[@]}" "$T:GG-E0/gpu-sample.tgz" "$R/gpu-sample-$st.tgz" && ssh "${O[@]}" $T 'rm -f GG-E0/gpu-sample.tgz'; ssh "${O[@]}" -O exit $T 2>/dev/null; echo GG_C2_41_IMAC=GATA
