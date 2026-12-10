#!/bin/bash
# GG-C2-52-PRECOMPILARE-IMAC · CORE2 · ISS-054 · GG-C2-METAL-PRECOMPILE-R1 · rulat pe iMac, P5Q în GOLDEN (fără sudo), ~16 min.
# GG-C2-50b: Xgc se compilează complet în 661,6 s într-un proces fără watchdog; reutilizarea din cache: 0,4 s. TimgXc: 0,6 s (aștepta doar după Xgc).
# Proba minimă: procesul auxiliar compilează cele 2 pipeline-uri DIRECT în spațiul de cache al procesului GPU Safari
# (sufix DIRHELPER com.apple.WebKit.GPU+com.apple.Safari, identitate com.apple.WebKit.GPU), cu Safari închis. Apoi Safari pe Google 60 s,
# închis și redeschis 30 s: se numără GPU unresponsive, compilările cerute de procesul GPU și durata cererii Xgc (GG_PCAP).
# Scrie numai în cache-ul Metal al utilizatorului (date regenerabile). Șterge la final helperul și bibliotecile.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/precomp-$st; mkdir -p "$W"
A=$(ls -td "$R"/airb-* | head -1); [[ -f $A/lib/run.tsv ]] || { echo "OPRIT: lipsesc bibliotecile din GG-C2-50b"; exit 1; }
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: P5Q nu e în Golden ($v)"; exit 1; }
ssh "${O[@]}" $T 'mkdir -p GG-E0/c2-52' && scp -q "${O[@]}" "$K/precompile/gg_precompile_webkitgpu" "$A/lib/run.tsv" "$A"/lib/p*.metallib "$T:GG-E0/c2-52/" || { echo 'OPRIT: copierea'; exit 1; }
ssh "${O[@]}" $T 'bash -s' <<'G' 2>&1 | grep -v -E '^dyld|^GG_E_|^GG_KEPLER|^GG_TEXGUARD|^GG_BUFCOH'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; cd ~/GG-E0/c2-52 || exit 1
NS="$(getconf DARWIN_USER_CACHE_DIR)com.apple.WebKit.GPU+com.apple.Safari/com.apple.WebKit.GPU/com.apple.metal"
cs(){ find "$NS" -type f 2>/dev/null | xargs stat -f %z 2>/dev/null | awk '{s+=$1;n++} END{printf "%d fișiere %d KB", n, s/1024}'; }
echo "== 0 cache GPU Safari înainte: $(cs)"; pkill -x Safari; sleep 3; pgrep -lf com.apple.WebKit.GPU | head -2
echo "== 1 precompilare în spațiul clientului (Xgc ~11 min)"; t0=$(date +%s)
while IFS=$'\t' read -r lib vn fn; do GG_DIR_SUFFIX=com.apple.WebKit.GPU+com.apple.Safari ./gg_precompile_webkitgpu "$lib" "$vn" "$fn" 900 1 | grep -E 'GG_XGC (bundle|END|TIMEOUT|lipsă|library FAIL)'; done < run.tsv
echo "precompilare: $(( $(date +%s)-t0 )) s; cache după: $(cs)"
for pas in "deschidere 60" "redeschidere 30"; do set -- $pas; S=$(date '+%Y-%m-%d %H:%M:%S'); open -a Safari https://www.google.com; sleep $2; pkill -x Safari; sleep 3
  echo "== 2 Safari $1 ($2 s): GPU unresponsive $(log show --start "$S" --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "unresponsive"' 2>/dev/null | grep -c unresponsive)"
  log show --start "$S" --style compact --info --predicate 'subsystem == "ro.goldengate.pipeline"' 2>/dev/null | grep -E 'WebKit.GPU.*GG_PCAP [0-9]+ (BEGIN|END)' > p.txt
  echo "   cereri pipeline GPU: BEGIN $(grep -c BEGIN p.txt) END $(grep -c ' END ' p.txt); cea mai lentă: $(grep -o 'END ok=[01] ms=[0-9]*' p.txt | sort -t= -k3 -n | tail -1)"
  echo "   compilări cerute de GPU: $(log show --start "$S" --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "WebKit_GPU" AND eventMessage CONTAINS "BEGIN"' 2>/dev/null | grep -c BEGIN)"; done
echo "-- MTLCompilerService (helper):"; log show --last 20m --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "SUCCESS" AND eventMessage CONTAINS "gg_precompile"' 2>/dev/null | grep -oE 'Time [0-9.]+ ms' | head -4
cd ~ && rm -rf "${HOME:?}/GG-E0/c2-52"; echo "curățat (helper, biblioteci); cache GPU Safari păstrat: $(cs)"
G
} 2>&1 | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_52_IMAC=GATA
