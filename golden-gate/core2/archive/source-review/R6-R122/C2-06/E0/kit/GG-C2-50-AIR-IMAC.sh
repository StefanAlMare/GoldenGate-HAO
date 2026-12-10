#!/bin/bash
# GG-C2-50-AIR-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în GOLDEN după GG-C2-49 (fără sudo). GG-C2-METAL-PRECOMPILE-R1:
# 1) Golden: Safari pe Google 60 s, citește captura r2 (AIR hex)  2) iMac: reface .air și le împachetează metallib (xcrun metallib)
# 3) Golden: procesul auxiliar nativ gg_xgc (fără HAO, fără watchdog) compilează fiecare pipeline blocant până la capăt (limită 15 min),
#    apoi a doua oară (reutilizare din cache). La final șterge din Golden helperul, fișierele și cache-ul Metal propriu al helperului.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/air-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: P5Q nu e în Golden ($v)"; exit 1; }
echo "== 1 captura (Golden, ~70 s)"; ssh "${O[@]}" $T 'bash -s' < "$K/GG-C2-50-AIR.sh" 2>&1 | grep -v '^dyld'
scp -q "${O[@]}" "$T:GG-E0/air.tgz" "$W/air.tgz" && ssh "${O[@]}" $T 'rm -f GG-E0/air.tgz' && tar xzf "$W/air.tgz" -C "$W" || { echo 'OPRIT: arhiva air'; exit 1; }
echo "== 2 AIR → metallib (iMac)"; python3 -I "$K/precompile/air2metallib.py" "$W/air/pcap.txt" "$W/lib" || exit 1
n=0; : > "$W/lib/run.tsv"
while IFS=$'\t' read -r vn fn; do n=$((n+1)); xcrun metallib "$W/lib/$vn.v.air" "$W/lib/$fn.f.air" -o "$W/lib/p$n.metallib" 2>&1 | head -5
  [[ -s $W/lib/p$n.metallib ]] && printf 'p%s.metallib\t%s\t%s\n' $n "$vn" "$fn" >> "$W/lib/run.tsv" && echo "p$n: $vn + $fn ($(stat -f %z "$W/lib/p$n.metallib") B)"; done < "$W/lib/pairs.tsv"
[[ -s $W/lib/run.tsv ]] || { echo 'OPRIT: nicio pereche împachetată'; exit 1; }
echo "== 3 recompilare în procesul auxiliar (Golden; până la 15 min pe pipeline)"
ssh "${O[@]}" $T 'mkdir -p GG-E0/c2-50' && scp -q "${O[@]}" "$K/precompile/gg_xgc" "$W/lib/run.tsv" "$W"/lib/p*.metallib "$T:GG-E0/c2-50/" || { echo 'OPRIT: copierea'; exit 1; }
ssh "${O[@]}" $T 'bash -s' <<'G' 2>&1 | grep -v '^dyld'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; cd ~/GG-E0/c2-50 || exit 1; S=$(date '+%Y-%m-%d %H:%M:%S')
while IFS=$'\t' read -r lib vn fn; do echo "-- $lib $vn+$fn: prima compilare"; ./gg_xgc "$lib" "$vn" "$fn" 900 1; rc=$?
  [[ $rc == 0 ]] && { echo "-- $lib: a doua (reutilizare)"; ./gg_xgc "$lib" "$vn" "$fn" 60 1; }; done < run.tsv
echo "-- MTLCompilerService pentru gg_xgc:"; log show --start "$S" --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "gg_xgc"' 2>/dev/null | grep -oE 'Compilation (BEGIN|SUCCESS|FAIL)[^:]*(: Time [0-9.]+ ms)?' | sed -E 's/\(ParentProcessName=[^)]*\)//; s/<private>//g' | head -12
C=$(getconf DARWIN_USER_CACHE_DIR); rm -rf "${C:?}/gg_xgc" ~/GG-E0/c2-50; echo "curățat (helper, fișiere, cache gg_xgc)"
G
} 2>&1 | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_50_IMAC=GATA
