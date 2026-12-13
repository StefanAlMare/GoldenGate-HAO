#!/bin/bash
# GG-C2N-05-URMARIRE R2 · CORE2 · rulat pe iMac: fereastră grafică (în browser) care urmărește la 3 secunde
# instalarea C2N-B pe P5Q (GG-C2N-05 --instalare): etapa, progresul asr, scrierea pe disc, procesele, jurnalul.
# DOAR CITIRE pe P5Q (tail, ps, iostat); nu oprește și nu atinge instalarea. Pe iMac scrie doar în /tmp/gg-c2n-urm.
# R2: procesele root se citesc după numele executabilului (ps nu arată argumentele proceselor root unui utilizator obișnuit).
# Parola contului de pe P5Q se cere cel mult o dată. Ctrl+C sau închiderea Terminalului = oprește doar urmărirea.
set -u
T=${1:-gg@192.0.2.10}
CP=/tmp/gg-c2n-urm-ssh.$$; W=/tmp/gg-c2n-urm; mkdir -p "$W"; H=$W/index.html
O=(-o ConnectTimeout=20 -o ControlPath="$CP" -o ServerAliveInterval=15)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }
trap 'fin; exit' EXIT INT TERM
conectare(){ echo "[$(date +%T)] conectare la P5Q ($T):"; until ssh "${O[@]}" -o ControlMaster=yes -o ControlPersist=yes -fN "$T"; do echo "reîncerc în 3 s"; sleep 3; done; echo "[$(date +%T)] conectat. Urmărirea e în browser; lasă fereastra asta deschisă."; }
read -r -d '' REM <<'EOR'
K=$HOME/GG-C2N/kit; J=$K/jurnale/instalare.txt; S=$K/stare
tail -n 60 "$J" 2>/dev/null | sed 's/^/J /'
if [ -r "$S/asr.log" ]; then tr '\r' '\n' < "$S/asr.log" | grep -v '^[[:space:]]*$' | tail -n 6 | sed 's/^/A /'; fi
ps -axo pid=,user=,etime=,pcpu=,rss=,comm= 2>/dev/null | awk '$2=="root" && $6 ~ /(^|\/)(asr|shasum|bless|mount_apfs|diskutil|bash|caffeinate|gunzip|dd)$/ {print "P " $1, $3, $4, $5, $6}'
echo "I $(iostat -d -w 1 -c 2 disk0 2>/dev/null | tail -1)"
echo "E $(cat "$S/ultima-executie.txt" 2>/dev/null)"
EOR
esc(){ sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
pagina(){ # $1 titlu  $2 culoare  $3 corp
cat > "$H.tmp" <<EOH
<!DOCTYPE html><html><head><meta charset="utf-8"><meta http-equiv="refresh" content="3">
<title>P5Q · instalare C2N-B · $1</title><style>
body{font:14px -apple-system,Helvetica;background:#111;color:#ddd;margin:18px}
.b{font-size:40px;font-weight:700;padding:18px 24px;border-radius:12px;background:$2;color:#fff}
h3{margin:18px 0 6px;color:#9cf}pre{background:#1c1c1c;padding:10px;border-radius:8px;white-space:pre-wrap;margin:0}
.bar{height:34px;background:#333;border-radius:8px;overflow:hidden;margin-top:14px}.bar div{height:100%;background:#2ea043}
.k{display:inline-block;margin:12px 26px 0 0;font-size:16px}.k b{color:#fff;font-size:20px}
.e{display:inline-block;padding:6px 12px;margin:10px 6px 0 0;border-radius:6px;background:#333;color:#999}.e.ok{background:#1a7f37;color:#fff}.e.now{background:#1f5fbf;color:#fff}
</style></head><body>$3<p style="color:#777">Actualizat $(date +%T) · CORE2 · GG-C2N-05 · doar citire · $T</p></body></html>
EOH
mv -f "$H.tmp" "$H"; }
pagina "CONECTARE" "#555" '<div class="b">CONECTARE…</div><p>Dacă se cere, scrie parola contului de pe P5Q în fereastra Terminal.</p>'
open "$H"; conectare
while :; do
  out=$(ssh "${O[@]}" -o ControlMaster=no -o BatchMode=yes "$T" "bash -s" <<<"$REM" 2>/dev/null)
  if [[ $? -ne 0 || -z $out ]]; then
    pagina "CONEXIUNE PIERDUTĂ" "#a60" '<div class="b">CONEXIUNE PIERDUTĂ</div><p>Reconectez (instalarea de pe P5Q continuă singură). Dacă se cere, scrie parola în Terminal.</p>'
    ssh "${O[@]}" -O check "$T" >/dev/null 2>&1 || conectare; sleep 3; continue
  fi
  j=$(grep '^J ' <<<"$out" | cut -c3-); a=$(grep '^A ' <<<"$out" | cut -c3-); p=$(grep '^P ' <<<"$out" | cut -c3-)
  io=$(grep '^I ' <<<"$out" | cut -c3-); mbs=$(awk '{print $3}' <<<"$io")
  pct=$(grep -E '\.\.\.\.' <<<"$a" | tail -1 | grep -oE '[0-9]+' | tail -1); pct=${pct:-0}
  e1=""; e2=""; e3=""; e4=""; e5=""; bar=""
  has(){ grep -qF -- "$1" <<<"$j"; }
  if has 'GG_C2N_05_INSTALARE=PASS'; then st="TERMINAT · PASS"; col="#1a7f37"; e1=ok; e2=ok; e3=ok; e4=ok; e5=ok
    msg="C2N-B instalat. Repornește P5Q și alege Golden din OpenCore."
  elif has 'GG_C2N_05_INSTALARE=FAIL'; then st="OPRIT · FAIL"; col="#b62324"; msg="$(grep 'OPRIT' <<<"$j" | tail -1 | esc)"
  elif has 'asr rc=0'; then st="VERIFICARE DUPĂ INSTALARE"; col="#1f5fbf"; e1=ok; e2=ok; e3=ok; e4=now
    msg="$(grep -E '✓|✗|SHA-256 integral' <<<"$j" | tail -1 | sed 's/^\[[0-9:]*\] *//' | esc)"
  elif has '=== SCRIERE'; then st="ASR SCRIE C2N-B · ${pct}%"; col="#1f5fbf"; e1=ok; e2=ok; e3=now
    bar="<div class=\"bar\"><div style=\"width:${pct}%\"></div></div>"; msg="asr restore --erase doar în partiția Golden (Tahoe, EFI și celelalte partiții neatinse)"
  elif has 'SHA-256 integral al imaginii'; then st="VERIFIC IMAGINEA (SHA-256 integral, ~6 min)"; col="#1f5fbf"; e1=ok; e2=now; msg="încă nu s-a scris nimic pe disc"
  else st="PREGĂTIRE ȘI VERIFICĂRI"; col="#555"; e1=now; msg="identitatea discului și a partiției, containerul R271, EFI"; fi
  et(){ echo "<span class=\"e $1\">$2</span>"; }
  steps="$(et "$e1" '1 verificări')$(et "$e2" '2 SHA imagine')$(et "$e3" '3 asr')$(et "$e4" '4 verificare după')$(et "$e5" '5 PASS')"
  tbl=$(printf '%s\n' "${p:-(niciunul)}" | awk 'NF>=5{c=""; for(i=5;i<=NF;i++)c=c" "$i; printf "%-6s %-11s %5s%% %7.1f MB %s\n",$1,$2,$3,$4/1024,substr(c,1,160); next}{print}' | esc)
  body="<div class=\"b\">$st</div>$bar<div>$steps</div><p style=\"font-size:16px\">$msg</p>
<div class=\"k\">Disc P5Q acum: <b>${mbs:-?} MB/s</b></div><div class=\"k\">asr: <b>${pct}%</b></div>
<h3>Procese pe P5Q (PID DURATĂ CPU MEM COMANDĂ)</h3><pre>$tbl</pre>
<h3>asr (ultimele rânduri)</h3><pre>$(printf '%s\n' "${a:-(încă nu a pornit)}" | esc)</pre>
<h3>Jurnalul instalării (ultimele 25 de rânduri)</h3><pre>$(tail -n 25 <<<"$j" | esc)</pre>"
  pagina "$st" "$col" "$body"; printf '\r[%s] %s      ' "$(date +%T)" "$st"
  if has 'GG_C2N_05_INSTALARE=PASS' || has 'GG_C2N_05_INSTALARE=FAIL'; then echo; echo "Instalarea s-a încheiat: $st. Urmărirea se oprește."; break; fi
  sleep 3
done
