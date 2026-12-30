# verdict.sh FOLDER: tabelul erorilor cunoscute, din fisierele scanarii. Ruleaza pe Mac-ul de pe care se da comanda, numai citire.
O=$1; T="$(cd "$(dirname "$0")" && pwd)/semnaturi.tsv"; TAB=$(printf '\t')
rc() { sed -n "s/^$1 rc=//p" "$O/stare.txt" | tail -1; }
echo "ERORILE CUNOSCUTE, la pornirea curentă"
rau=0; bun=0; nec=0
while IFS="$TAB" read -r fel id titlu unde model; do
  if [ "$fel" = C ]; then
    n=$(for f in "$O"/ips/*; do [ -f "$f" ] || continue; b=$(basename "$f"); p=$(printf '%s' "$b" | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//')
      printf '%s\n' "$p" | grep -qE "^($unde)\$" && LC_ALL=C grep -qE "$model" "$f" && echo x; done | wc -l | tr -d ' ')
  else
    r=$(rc "$unde"); if [ ! -f "$O/$unde" ] || { [ "$r" != 0 ] && [ ! -s "$O/$unde" ]; }; then echo "  NECITIT  $titlu [$id]"; nec=$((nec+1)); continue; fi
    n=$(LC_ALL=C grep -cE "$model" "$O/$unde")
    if [ "$n" = 0 ] && [ "$r" != 0 ]; then echo "  NECITIT  $titlu [$id] (jurnal citit numai parțial)"; nec=$((nec+1)); continue; fi
  fi
  if [ "$n" -gt 0 ]; then echo "  PREZENT  $titlu [$id]: $n"; rau=$((rau+1)); else bun=$((bun+1)); fi
done <"$T"
echo "  Prezente: $rau. Fără urme: $bun. Necitite: $nec."
echo; echo "TOATE CĂDERILE de la pornirea curentă"
ls "$O/ips" | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -40
echo; echo "GRAFICA ȘI REPARAȚIA DE PÂLPÂIRE"
cat "$O/log-metal.txt" "$O/metal.txt" 2>/dev/null | LC_ALL=C grep -oE 'hao_metal .*|METAL=.*' | sort | uniq -c | sort -rn | head -20
grep -hE 'DTSDKName|DTPlatformVersion' "$O/hao.txt" | sort -u
echo; echo "PROCESE CU PESTE 40% PROCESOR"
awk 'NR>1 { c=$7; sub(",", ".", c); if (c+0 > 40) print "  " $7 "%  " $9 }' "$O/ps.txt" | head
