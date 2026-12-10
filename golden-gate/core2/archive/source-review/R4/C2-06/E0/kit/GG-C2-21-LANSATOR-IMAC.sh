#!/bin/bash
# GG-C2-21-LANSATOR-IMAC · CORE2 · pe iMac, P5Q pornit în Golden. Rulează GG-C2-21-LANSATOR.sh ca utilizator (fără sudo). Argument: [--revert].
set -u; T=USER@192.0.2.242; MODE=${1:-}
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
KH=$HOME/.ssh/known_hosts_gg_golden_p5q
O=(-o ConnectTimeout=90 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new)
st=$(date +%Y%m%d-%H%M%S)
cat "$K/GG-C2-21-LANSATOR.sh" | ssh "${O[@]}" "$T" "[ \"\$(sw_vers -buildVersion)\" = 26B131 ] || { echo 'OPRIT: nu e Golden'; echo GG_C2_21=FAIL; exit 1; }; mkdir -p ~/GG-E0 && cat > ~/GG-E0/GG-C2-21-LANSATOR.sh && bash ~/GG-E0/GG-C2-21-LANSATOR.sh $MODE" 2>&1 | grep -v '^dyld' | tee "$R/lansator-$st.txt"
grep -q 'GG_C2_21=\(PASS\|REVERT\)' "$R/lansator-$st.txt" && echo GG_C2_21_IMAC=GATA || echo GG_C2_21_IMAC=FAIL
