#!/bin/bash
# GG-BUILD-SWIFTPM-PROGRES-R1 — DOAR CITIRE: afiseaza in timp real progresul jobului GG-BUILD-SwiftPM-Diag-R1 (pasul curent, timp, bara, CPU, ultimele linii).
# Se opreste cu Ctrl+C si nu afecteaza jobul. Foloseste conexiunea ssh deja deschisa de job (fara parola); daca nu exista, cere parola o data.
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-spm-%r@%h -o ControlPersist=4h -o ConnectTimeout=10 -o ServerAliveInterval=30"
trap 'echo; echo "Oprit. Jobul continua pe MacBook."; exit 0' INT
S(){ ssh $CM -T $MB "$@"; }
S 'echo ok' >/dev/null || { echo "ssh indisponibil"; exit 1; }
while :; do
  OUT=$(S bash -s 2>&1 <<'R'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D=$(ls -dt $HOME/Developer/GG-Build-SwiftPM/*/ 2>/dev/null | head -1); D=${D%/}
[ -z "$D" ] && { echo "Nu exista job SwiftPM."; exit 0; }
NAMES="1-xcrun-find 2-version 3-describe 4-resolve 5-build"; TO="300 600 900 900 1500"
now=$(date +%s); start=$(stat -f %B "$D"); echo "JOB $(basename $D)  timp total: $(( (now-start)/60 )) min $(( (now-start)%60 )) s"
prev=$start; i=0; cur=""; curto=0
for n in $NAMES; do i=$((i+1)); to=$(echo $TO | cut -d' ' -f$i); f="$D/$n.out"
  if grep -q "^\[$n\] rc=" /tmp/ggspm.log 2>/dev/null; then line=$(grep "^\[$n\] rc=" /tmp/ggspm.log | head -1 | cut -c1-70); echo "  [x] $line"; prev=$(stat -f %m "$f" 2>/dev/null || echo $now)
  elif [ -z "$cur" ]; then cur=$n; curto=$to; echo "  [>] $n  (in lucru, limita $((to/60)) min)"
  else echo "  [ ] $n"; fi
done
if grep -q GG_SPM_DONE /tmp/ggspm.log 2>/dev/null; then echo; echo "TERMINAT. Rezumatul e in raportul de pe iMac."; exit 0; fi
if [ -n "$cur" ]; then el=$((now-prev)); pct=$((el*100/curto)); [ $pct -gt 100 ] && pct=100; fill=$((pct/4)); bar=$(printf '%*s' $fill '' | tr ' ' '#')$(printf '%*s' $((25-fill)) '' | tr ' ' '.')
  echo; echo "Pas curent: $cur  scurs $((el/60)) min $((el%60)) s din max $((curto/60)) min"; echo "[$bar] ${pct}% din limita (nu din lucru total, durata reala e necunoscuta)"
  f="$D/$cur.out"; [ -f "$f" ] && echo "Iesire pana acum: $(wc -c < $f) octeti"; fi
echo; echo "Procese (CPU%, timp):"; ps -axo pcpu=,etime=,comm= | sort -rn | grep -i -E "swift|hao|xcodebuild|clang|ld$" | head -6 | cut -c1-110
echo; echo "Ultimele linii din iesire (fara avertismentele hao):"; [ -n "$cur" ] && [ -f "$D/$cur.out" ] && grep -v -E '^(hao-swift-audit|GG_E_R4_ABI|GG_KEPLER|hao: unresolved import|hao\[)' "$D/$cur.out" | tail -5 | cut -c1-150
echo; uptime | sed 's/.*load/load/'
R
)
  clear; echo "=== Progres SwiftPM pe MacBook (actualizat la 5 s, Ctrl+C = iesire) $(date +%H:%M:%S) ==="; echo "$OUT"
  echo "$OUT" | grep -q '^TERMINAT' && break
  sleep 5
done
