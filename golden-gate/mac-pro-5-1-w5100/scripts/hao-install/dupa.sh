#!/bin/bash
# Pe Mac-ul tinta, dupa repornire, fara root: swift test pornit normal, cu HAO-ul instalat, si opririle Find My de la pornire. Lucreaza numai intr-un dosar temporar.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; A="$(cd "$(dirname "$0")" && pwd -P)"; . "$A/pachet.sh"
echo "libhao_identity: $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16), pornit la $(sysctl -n kern.boottime | sed 's/.*} //')"
findmy() { /usr/bin/log show --start "$(date -r "$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\).*/\1/')" '+%Y-%m-%d %H:%M:%S')" --style compact --predicate 'process == "kernel" AND eventMessage CONTAINS "killing_specific_process" AND eventMessage CONTAINS "findmylocateagent"' 2>/dev/null | grep -aE '^20.*killing_specific_process' | sed -E 's/^([0-9-]+ [0-9:]+).* ([0-9]+KB).*/    \1 \2/'; }   # opririle Find My de la pornire, numai citire
pachet "$A/k" || exit 1; export TMPDIR="$A/tmp"
swift test --cache-path "$A/cache" > "$A/t.txt" 2>&1 </dev/null; r=$?
judeca "$A/t.txt" $r && echo GG_DUPA=PASS || echo GG_DUPA=FAIL
echo "opriri Find My de la pornire (limita 15360 KB), citit la $(date +%T):"; f=$(findmy); echo "${f:-    niciuna}"
