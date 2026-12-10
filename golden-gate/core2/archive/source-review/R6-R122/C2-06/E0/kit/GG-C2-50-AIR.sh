#!/bin/bash
# GG-C2-50 · CORE2 · în Golden ca alex, după GG-C2-49 (~90 s): Safari pe Google 60 s (o singură dată), apoi scoate din jurnal captura r2
# (descriptori + bitcode AIR hex pentru Xgc/TimgXc… și cererile lente). Nimic scris în afară de ~/GG-E0/air (șters după arhivare).
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; O=$HOME/GG-E0/air; mkdir -p "$O"; rm -f "$O"/*
h=$(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib | cut -c1-16); echo "biblioteca Kepler: $h (captura r2 = 60dd2bdccf3ff425)"
S=$(date '+%Y-%m-%d %H:%M:%S'); pkill -x Safari; sleep 2; open -a Safari https://www.google.com; sleep 60; pkill -x Safari; sleep 3
log show --start "$S" --style compact --info --predicate 'subsystem == "ro.goldengate.pipeline"' > "$O/pcap.txt" 2>&1
log show --start "$S" --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "Compilation"' > "$O/mtl.txt" 2>&1
log show --start "$S" --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "unresponsive"' > "$O/unresp.txt" 2>&1
echo "-- BEGIN $(grep -c ' BEGIN ' "$O/pcap.txt")  END $(grep -c ' END ' "$O/pcap.txt")  AIR scrise: $(grep -c 'GG_PAIR .* len=' "$O/pcap.txt")  linii hex: $(grep -c GG_PAIRHEX "$O/pcap.txt")  GPU unresponsive: $(grep -c unresponsive "$O/unresp.txt")"
grep -E 'scriu AIR|GG_PAIR .* len=' "$O/pcap.txt" | sed -E 's/^([0-9-]+ [0-9:.]+).*WebKit.GPU\[([0-9]+)[^]]*\].*(GG_P)/\1 gpu=\2 \3/' | cut -c1-160 | head -20
cd "$HOME/GG-E0" && tar czf air.tgz air && rm -rf "${O:?}"; echo GG_C2_50_GOLDEN=GATA
