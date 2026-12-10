#!/bin/bash
# GG-C2-33-URMARIRE-SELFUPDATE · CORE2 · rulat pe iMac (dublu clic).
# Fereastră grafică (în browser) care urmărește la 2 secunde `port selfupdate` și procesele port din Golden (P5Q).
# Doar citire în Golden. Parola contului se cere o singură dată în acest Terminal. Închide Terminalul = oprește urmărirea.
set -u
T=${1:-USER@192.0.2.242}
KH=$HOME/.ssh/known_hosts_gg_golden_p5q
CP=/tmp/gg-c2-33-ssh.$$
W=/tmp/gg-c2-33; mkdir -p "$W"; H=$W/index.html
O=(-o ConnectTimeout=20 -o ControlPath="$CP" -o ServerAliveInterval=15 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }
trap 'fin; exit' EXIT INT TERM
conectare(){ echo "[$(date +%T)] conectare la $T (parola contului din Golden):"; until ssh "${O[@]}" -o ControlMaster=yes -o ControlPersist=yes -fN "$T"; do echo "reîncerc în 3 s"; sleep 3; done; echo "[$(date +%T)] conectat. Urmărirea e în browser. Lasă fereastra asta deschisă."; }

read -r -d '' REM <<'EOR'
ps -axo pid=,ppid=,etime=,pcpu=,rss=,command= 2>/dev/null | awk '
 {pid[NR]=$1; pp[NR]=$2; line[NR]=$0; if ($0 ~ /port[^ ]* +selfupdate/ || ($0 ~ /(^| |\/)port( |$)/ && $0 ~ /\/opt\/local/)) root[$1]=1}
 END{ ch=1; while(ch){ch=0; for(i=1;i<=NR;i++) if((pp[i] in root)&&!(pid[i] in root)){root[pid[i]]=1;ch=1}}
      for(i=1;i<=NR;i++) if(pid[i] in root) print "P " line[i] }'
echo "L $(sysctl -n vm.loadavg)"
netstat -ibn 2>/dev/null | awk '$1 ~ /^en[0-9]/ && $3 ~ /Link/ && $4 ~ /:/ {i+=$7; o+=$10} END{print "N", i+0, o+0}'
S=/opt/local/var/macports/sources
echo "S $(du -sk "$S" 2>/dev/null | awk '{print $1}')"
find /opt/local/var/macports /opt/local/libexec/macports /opt/local/bin -type f -mtime -60s 2>/dev/null | head -400 | xargs stat -f '%m %z %N' 2>/dev/null | sort -rn | head -15 | while read -r m z n; do echo "F $(date -r "$m" +%T) $z $n"; done
if ! ps -axo command= | grep -E 'port[^ ]* +selfupdate' | grep -vq grep; then echo "V $(/opt/local/bin/port version 2>&1 | tail -1)"; ls -lT "$S"/rsync.macports.org/macports/release/tarballs/PortIndex* "$S"/*/*/*/*/ports/PortIndex 2>/dev/null | awk '{print "X", $6, $7, $8, $9, $NF}' | head -3; fi
EOR

esc(){ sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
pagina(){ # $1 stare  $2 culoare  $3 corp
cat > "$H.tmp" <<EOH
<!DOCTYPE html><html><head><meta charset="utf-8"><meta http-equiv="refresh" content="2">
<title>Golden P5Q · port selfupdate · $1</title><style>
body{font:14px -apple-system,Helvetica;background:#111;color:#ddd;margin:18px}
.b{font-size:44px;font-weight:700;padding:18px 24px;border-radius:12px;background:$2;color:#fff}
h3{margin:18px 0 6px;color:#9cf}pre{background:#1c1c1c;padding:10px;border-radius:8px;white-space:pre-wrap;margin:0}
.k{display:inline-block;margin:10px 22px 0 0;font-size:16px}.k b{color:#fff;font-size:20px}
</style></head><body>$3<p style="color:#777">Actualizat $(date +%T) · CORE2 · GG-C2-33 · doar citire · $T</p></body></html>
EOH
mv -f "$H.tmp" "$H"; }

pagina "CONECTARE" "#555" '<div class="b">CONECTARE…</div><p>Scrie parola contului din Golden în fereastra Terminal.</p>'
open "$H"
conectare
ib0=0; ob0=0; t0=0; s0=0; prim=1
while :; do
  out=$(ssh "${O[@]}" -o ControlMaster=no -o BatchMode=yes "$T" "bash -s" <<<"$REM" 2>/dev/null)
  if [[ $? -ne 0 || -z $out ]]; then
    pagina "CONEXIUNE PIERDUTĂ" "#a60" '<div class="b">CONEXIUNE PIERDUTĂ</div><p>Reconectez; dacă se cere, scrie parola în Terminal.</p>'
    ssh "${O[@]}" -O check "$T" >/dev/null 2>&1 || conectare; sleep 2; continue
  fi
  t=$(date +%s)
  procs=$(grep '^P ' <<<"$out" | cut -c3-)
  read -r _ ib ob <<<"$(grep '^N ' <<<"$out")"; ib=${ib:-0}; ob=${ob:-0}
  sk=$(grep '^S ' <<<"$out" | cut -c3-); sk=${sk:-0}
  net="–"; dsk=""
  if (( !prim && t>t0 )); then dt=$((t-t0)); net="↓ $(( (ib-ib0)/dt/1024 )) KB/s · ↑ $(( (ob-ob0)/dt/1024 )) KB/s"; dsk=" ($(( (sk-s0)/1024 )) MB față de proba anterioară)"; fi
  ib0=$ib; ob0=$ob; t0=$t; s0=$sk; prim=0
  load=$(grep '^L ' <<<"$out" | cut -c3- | tr -d '{}')
  files=$(grep '^F ' <<<"$out" | cut -c3- | esc)
  if grep -qE 'port[^ ]* +selfupdate' <<<"$procs"; then
    sp=$(grep -E 'port[^ ]* +selfupdate' <<<"$procs" | tail -1)
    st="RULEAZĂ"; col="#1a7f37"; head="<div class=\"b\">RULEAZĂ · port selfupdate · pid $(awk '{print $1}' <<<"$sp") · de $(awk '{print $3}' <<<"$sp")</div>"
  elif [[ -n $procs ]]; then st="ALT PROCES PORT"; col="#1f5fbf"; head='<div class="b">port RULEAZĂ (altă comandă decât selfupdate)</div>'
  else
    st="TERMINAT"; col="#666"; head="<div class=\"b\">TERMINAT · nu mai rulează niciun proces port</div><h3>port version / PortIndex</h3><pre>$(grep -E '^(V|X) ' <<<"$out" | cut -c3- | esc)</pre>"
  fi
  tbl=$(printf '%s\n' "${procs:-(niciunul)}" | awk 'NF>=6{c=""; for(i=6;i<=NF;i++)c=c" "$i; printf "%-6s %-6s %-11s %5s%% %7.1f MB %s\n",$1,$2,$3,$4,$5/1024,substr(c,1,170); next}{print}' | esc)
  body="$head
<div class=\"k\">Încărcare CPU: <b>$load</b></div><div class=\"k\">Rețea: <b>$net</b></div><div class=\"k\">sources: <b>$((sk/1024)) MB</b>$dsk</div>
<h3>Procese port și fiii lor (PID PPID DURATĂ CPU MEM COMANDĂ)</h3><pre>$tbl</pre>
<h3>Fișiere modificate în ultimul minut (/opt/local/var/macports, libexec, bin)</h3><pre>${files:-(niciunul)}</pre>"
  pagina "$st" "$col" "$body"
  printf '\r[%s] %s   ' "$(date +%T)" "$st"
  sleep 2
done
