#!/bin/bash
# GG-SECAGENT-R1 remote (MacBook) — DOAR CITIRE, fără sudo, nu scrie nimic în afara ~/Developer/GG-SECAGENT-R1.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-SECAGENT-R1"; mkdir -p "$D/rap"; cd "$D" || exit 1
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
SA=/System/Library/Frameworks/Security.framework/Versions/A/MachServices/SecurityAgent.bundle/Contents/MacOS/SecurityAgent
{ echo "uptime: $(uptime)"; sysctl -n kern.boottime; sw_vers | tr '\n' ' '; echo
  echo "--- binar SecurityAgent"; ls -la "$SA"; file "$SA"; lipo -archs "$SA" 2>&1
  codesign -dv "$SA" 2>&1 | egrep 'Identifier|flags|Platform'
  echo "--- procese SecurityAgent acum"; ps -axo pid,user,etime,command | grep -i '[S]ecurityAgent'
  echo "--- GPU"; pmset -g | egrep -i gpuswitch
} > rap/a_context.txt 2>&1
# Jurnal: ultimele 12 ore, doar SecurityAgent, plus compilatorul când lucrează pentru SecurityAgent
l1 150 log show --last 12h --style compact --info --predicate 'process == "SecurityAgent"' > rap/b_sa_tot.txt 2>&1
l1 150 log show --last 12h --style compact --info --predicate 'process == "MTLCompilerService" AND (eventMessage CONTAINS "SecurityAgent" OR eventMessage CONTAINS "air." OR eventMessage CONTAINS "rror" OR eventMessage CONTAINS "FAIL" OR eventMessage CONTAINS "Unhandled")' > rap/c_mtl.txt 2>&1
norm(){ sed -E 's/^[0-9-]+ [0-9:.]+ +//; s/\[[0-9]+:[0-9a-f]+\]//; s/0x[0-9a-f]+/0xN/g; s/[0-9]+/N/g' | cut -c1-260 | sort | uniq -c | sort -rn; }
{ echo "=== instanțe SecurityAgent (pid, prima și ultima linie)"; awk '{match($0,/SecurityAgent\[[0-9]+/); p=substr($0,RSTART+14,RLENGTH-14); if(p!=""){if(!(p in f)){f[p]=$1" "$2; o[++n]=p} l[p]=$1" "$2; c[p]++}} END{for(i=1;i<=n;i++) print o[i], f[o[i]], "->", l[o[i]], c[o[i]]" linii"}' rap/b_sa_tot.txt
  echo "=== erori/defecte SecurityAgent (normalizate)"; egrep ' (E|Ft|F) +SecurityAgent' rap/b_sa_tot.txt | norm | head -40
  echo "=== linii Metal/RenderBox/Kepler/HAO SecurityAgent"; egrep -i 'metal|renderbox|compiler|air\.|kepler|GG_|hao|precondition' rap/b_sa_tot.txt | norm | head -50
  echo "=== numărători"; for k in "Compiler failed" "precondition failure" "GG_KEPLER_ARM" "GG_E_R4_ABI PREPARED" "air.render_target" "libhao" "hao-refusal"; do printf '%-26s %s\n' "$k" "$(grep -c "$k" rap/b_sa_tot.txt)"; done
  echo "=== compilator: răspunsuri pentru SecurityAgent"; grep SecurityAgent rap/c_mtl.txt | sed -E 's/.*(Compilation [A-Z]+).*/\1/' | sort | uniq -c
  echo "=== compilator: erori (normalizate)"; egrep -v 'Compilation (BEGIN|SUCCESS)' rap/c_mtl.txt | norm | head -25
} > rap/d_rezumat.txt 2>&1
# Control: armarea Kepler și erorile de compilare pe proces, ultimele 12 ore (loginwindow e procesul HAO martor)
l1 150 log show --last 12h --style compact --predicate 'eventMessage CONTAINS "GG_KEPLER_ARM" OR eventMessage CONTAINS "Compiler failed to build request"' > rap/e_ctrl.txt 2>&1
{ echo "=== pe proces: Kepler armat / Compiler failed"; awk '{for(i=3;i<=NF;i++) if($i ~ /\[[0-9]+:/){p=$i; sub(/\[.*/,"",p); break} if($0~/GG_KEPLER_ARM/) a[p]++; if($0~/Compiler failed/) b[p]++; s[p]=1} END{for(p in s) printf "%-40s kepler=%d compiler_failed=%d\n",p,a[p],b[p]}' rap/e_ctrl.txt | sort; } > rap/f_control.txt 2>&1
{ echo "=== rapoarte crash SecurityAgent (ultimele)"; ls -lt /Library/Logs/DiagnosticReports/SecurityAgent* "$HOME"/Library/Logs/DiagnosticReports/SecurityAgent* 2>/dev/null | head; } > rap/g_crash.txt
wc -l rap/*.txt > rap/numar.txt; touch rap/GATA
