#!/bin/bash
# GG-C2-48 · CORE2 · în Golden ca alex, după GG-C2-47 (~90 s): deschide Safari pe Google 60 s, apoi citește captura GG_PCAP și cererile
# MTLCompilerService din acest interval. O singură rulare (§4), fără buclă. Închide Safari la final.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; O=$HOME/GG-E0/captura; mkdir -p "$O"; rm -f "$O"/*
echo "biblioteca Kepler: $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib | cut -c1-16) (captura = cd1de901)"
S=$(date '+%Y-%m-%d %H:%M:%S'); pkill -x Safari; sleep 2; open -a Safari https://www.google.com; sleep 60; pkill -x Safari; sleep 3
log show --start "$S" --style compact --info --predicate 'subsystem == "ro.goldengate.pipeline"' > "$O/pcap.txt" 2>&1
log show --start "$S" --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "Compilation"' > "$O/mtl.txt" 2>&1
log show --start "$S" --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "unresponsive"' > "$O/unresp.txt" 2>&1
echo "-- cereri capturate: BEGIN $(grep -c ' BEGIN ' "$O/pcap.txt")  END $(grep -c ' END ' "$O/pcap.txt")  GPU unresponsive: $(grep -c unresponsive "$O/unresp.txt")"
echo "-- BEGIN/END/LOWERING (primele 40):"; grep -E 'GG_PCAP [0-9]+ (BEGIN|END|LOWERING)|GG_PCAP PRE' "$O/pcap.txt" | sed -E 's/^([0-9-]+ [0-9:.]+).*com.apple.WebKit.GPU\[([0-9]+)[^]]*\]/\1 gpu=\2/' | cut -c1-200 | head -40
echo "-- cereri fără END (cele care blochează), cu funcțiile:"
for k in $(perl -ne '/GPU\[(\d+).*GG_PCAP (\d+) (BEGIN|END)/ and $s{"$1:$2"}.=$3; END{for(keys %s){print "$_\n" if $s{$_}!~/END/}}' "$O/pcap.txt" | sort -u | head -3); do p=${k%:*}; n=${k#*:}
  echo "== gpu $p cererea $n"; grep "GPU\[$p" "$O/pcap.txt" | grep -E "GG_PCAP $n (VERT|FRAG|FRAGLOW|DESC)" | sed -E 's/.*GG_PCAP [0-9]+ //' | cut -c1-900 | head -14; done
echo "-- MTLCompilerService în interval:"; grep -c BEGIN "$O/mtl.txt"; grep SUCCESS "$O/mtl.txt" | grep -o 'Time [0-9.]* ms' | sort -t' ' -k2 -n -r | head -3
cd "$HOME/GG-E0" && tar czf captura.tgz captura && rm -rf "${O:?}"
echo GG_C2_48=GATA
