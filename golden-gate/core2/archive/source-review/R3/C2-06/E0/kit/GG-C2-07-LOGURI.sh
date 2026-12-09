#!/bin/bash
# GG-C2-07-LOGURI · CORE2 · rulat din Tahoe pe P5Q cu sudo · DOAR CITIRE pe volumele Golden
# Strânge din Golden (Data) jurnalul unificat, rapoartele de crash/panic, /var/log și starea HAO într-o arhivă în ~/GG-E0.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
U=${SUDO_USER:-REDACTED_USER}; H=$(eval echo "~$U")
OUT="$H/GG-E0/loguri-golden"; TGZ="$H/GG-E0/loguri-golden.tgz"
rm -rf "${OUT:?}"; mkdir -p "$OUT"
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUT/raport.txt"; }

vol(){ # nume -> identificator
  /usr/sbin/diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'
}
mnt(){ # id -> punct de montare (montez doar-citire dacă nu e montat)
  local id=$1 mp
  mp=$(/usr/sbin/diskutil info "$id" | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then /usr/sbin/diskutil mount readOnly -mountOptions nobrowse "$id" >/dev/null 2>&1 && echo "$id" >> "$OUT/.montate-de-mine"
    mp=$(/usr/sbin/diskutil info "$id" | awk -F': *' '/Mount Point/{print $2}'); fi
  echo "$mp"
}

DATA=$(vol "GoldenGate-E-R6 - Data"); SYS=$(vol "GoldenGate-E-R6")
log "Golden Data=$DATA System=$SYS"
[[ -n $DATA ]] || { log "OPRIT: nu găsesc volumul Golden Data"; exit 1; }
D=$(mnt "$DATA"); S=$(mnt "$SYS")
log "montat: Data=$D System=$S"
/sbin/mount | grep -E "$DATA|$SYS" >> "$OUT/raport.txt"

# 1. jurnal unificat (arhivă .logarchive din diagnostics + uuidtext)
A="$OUT/golden.logarchive"; mkdir -p "$A"
cp -Rp "$D/private/var/db/diagnostics/." "$A/" 2>>"$OUT/erori.txt"
cp -Rp "$D/private/var/db/uuidtext/." "$A/" 2>>"$OUT/erori.txt"
log "logarchive: $(du -sh "$A" | cut -f1)"

# 2. crash / panic / spin
for d in Library/Logs/DiagnosticReports private/var/db/DiagnosticReports Library/Logs/CrashReporter private/var/log private/var/db/hao; do
  [[ -e "$D/$d" ]] && { mkdir -p "$OUT/data/$d"; cp -Rp "$D/$d/." "$OUT/data/$d/" 2>>"$OUT/erori.txt"; }
done
ls -laR "$D/private/var/db/hao" > "$OUT/hao-aot-listare.txt" 2>&1
find "$D/Users" -maxdepth 1 > "$OUT/utilizatori.txt" 2>&1
ls -la "$D/private/var/db/.AppleSetupDone" >> "$OUT/raport.txt" 2>&1

# 3. NVRAM (panic de la ultima pornire, dacă a rămas)
/usr/sbin/nvram -p 2>/dev/null | grep -i -E 'panic|boot-args|csr' > "$OUT/nvram.txt"
ls -la /Library/Logs/DiagnosticReports 2>/dev/null | grep -i -E 'panic|Kernel' > "$OUT/tahoe-panic-listare.txt"

# 4. extrase rapide din jurnal (ultima pornire Golden)
if /usr/bin/log show --archive "$A" --last boot --style compact --predicate 'process == "kernel"' > "$OUT/kernel.txt" 2>>"$OUT/erori.txt"; then
  /usr/bin/log show --archive "$A" --last boot --style compact --predicate 'process IN {"WindowServer","loginwindow","launchd","Setup Assistant","mbsetupuser"} OR subsystem CONTAINS "hao" OR eventMessage CONTAINS[c] "hao"' > "$OUT/ui.txt" 2>>"$OUT/erori.txt"
  log "extrase: kernel $(wc -l < "$OUT/kernel.txt") linii, ui $(wc -l < "$OUT/ui.txt") linii"
else log "log show pe Tahoe nu citește arhiva Golden (o citesc pe iMac)"; fi

# demontez doar ce am montat eu
[[ -f $OUT/.montate-de-mine ]] && while read -r id; do /usr/sbin/diskutil unmount "$id" >/dev/null 2>&1; done < "$OUT/.montate-de-mine"
rm -f "$OUT/.montate-de-mine"
chown -R "$U" "$OUT"
tar -czf "$TGZ" -C "$H/GG-E0" loguri-golden && chown "$U" "$TGZ"
log "arhivă: $TGZ ($(du -h "$TGZ" | cut -f1))"
echo "GG_C2_07_LOGURI=GATA"
