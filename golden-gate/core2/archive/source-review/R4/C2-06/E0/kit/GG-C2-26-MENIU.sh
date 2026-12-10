#!/bin/bash
# GG-C2-26-MENIU · CORE2 · în Golden cu sudo, DOAR CITIRE. ISS-051: întârziere la FIECARE clic în bara de meniu (meniuri de aplicație și iconițe).
# Lecția MBP91 (ISS-018) e deja în libhao ⇒ altă cauză. Spindump pe tot sistemul 15 s cât USER dă clic pe meniuri + jurnalul acelor secunde.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); O=$H/GG-E0/meniu-$(date +%H%M%S); mkdir -p "$O"
echo '>>> ACUM: 15 secunde, dă clic pe meniuri (File, View, apoi iconițe din dreapta), unul după altul, închizându-le cu Esc.'
t0=$(date '+%Y-%m-%d %H:%M:%S')
spindump -notarget 15 10 -file "$O/spindump-sistem.txt" >/dev/null 2>&1
echo '>>> gata cu clicurile.'
log show --start "$t0" --style compact --predicate 'process == "WindowServer" OR process == "ControlCenter" OR process == "SystemUIServer" OR subsystem CONTAINS "Metal" OR eventMessage CONTAINS[c] "menu"' 2>/dev/null | tail -400 > "$O/jurnal.txt"
ps -axo pid,%cpu,rss,command | sort -k2 -rn | head -25 > "$O/ps.txt"
for p in WindowServer ControlCenter SystemUIServer Finder; do echo "$p: $(vmmap --summary $(pgrep -x $p | head -1) 2>/dev/null | grep -m1 -i 'hao' | cut -c1-80)"; done > "$O/hao.txt"
cd "$H/GG-E0" && tar czf meniu-golden.tgz "$(basename "$O")" && rm -rf "${O:?}"; chown "$U" "$H/GG-E0/meniu-golden.tgz"
echo GG_C2_26_MENIU=GATA
