#!/bin/bash
# GG-C2-46 · CORE2 · GG-C2-METAL-PRECOMPILE-R1 §4 prima acțiune · în Golden ca alex, DOAR CITIRE, fără Safari pornit (~1-2 min).
# Recuperează din jurnal (rulările GG-C2-41…44 de azi) cererile MTLCompilerService: BEGIN/SUCCESS/FAIL, părinte, tip, durată.
# Răspunde: aceeași cerere repetată / mai multe pipeline-uri costisitoare / compilare care nu se termină niciodată.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; O=$HOME/GG-E0/cereri; mkdir -p "$O"; rm -f "$O"/*
log show --start "$(date -v-3H '+%Y-%m-%d %H:%M:%S')" --style compact --info --predicate 'process == "MTLCompilerService"' > "$O/mtl.txt" 2>&1
echo "-- linii: $(wc -l < "$O/mtl.txt")  BEGIN: $(grep -c 'Compilation BEGIN' "$O/mtl.txt")  SUCCESS: $(grep -c 'Compilation SUCCESS' "$O/mtl.txt")  FAIL/err: $(grep -ci 'Compilation FAIL\|error' "$O/mtl.txt")"
echo "-- pe părinte și tip (BEGIN):"; grep 'Compilation BEGIN' "$O/mtl.txt" | sed -E 's/.*ParentProcessName=([^_)]+)[^)]*\).*Build request: (.*)$/\1 | \2/' | sort | uniq -c | sort -rn | head -12
echo "-- terminate (SUCCESS/FAIL), cele mai lungi 15:"; grep -E 'Compilation (SUCCESS|FAIL)' "$O/mtl.txt" | perl -ne 'if(/^(\S+ \S+).*MTLCompilerService\[(\d+):(\w+)\].*Compilation (\w+).*ParentProcessName=([^)]+)\).*Time ([\d.]+) ms/){printf "%s pid=%s tid=%s %s parinte=%s ms=%.0f\n",$1,$2,$3,$4,$5,$6}' | sort -t= -k5 -n -r | head -15
echo "-- WebKit.GPU: BEGIN fără SUCCESS pe același fir (cereri neterminate), primele 15:"
perl -ne 'if(/^(\S+ \S+).*MTLCompilerService\[(\d+):(\w+)\].*Compilation (BEGIN|SUCCESS|FAIL).*ParentProcessName=([^)]+)\)/){my $k="$2:$3"; if($4 eq "BEGIN"){push @{$o{$k}},"$1 $5"} else {shift @{$o{$k}}}} END{for $k (keys %o){print "$_ (fir $k)\n" for @{$o{$k}}}}' "$O/mtl.txt" | grep -i webkit | sort | head -15
echo "-- tipuri de mesaje (normalizate):"; awk '{$1=$2="";print}' "$O/mtl.txt" | sed -E 's/\[[0-9]+:[0-9a-f]+\]//; s/[0-9]{2,}/N/g' | sort | uniq -c | sort -rn | head -25 | cut -c1-220
echo "-- instanțe MTLCompilerService acum:"; ps -axo pid=,ppid=,pcpu=,time=,etime=,command= | grep -i '[M]TLCompilerService' | cut -c1-160
cd "$HOME/GG-E0" && tar czf cereri.tgz cereri && rm -rf "${O:?}"
echo GG_C2_46=GATA
