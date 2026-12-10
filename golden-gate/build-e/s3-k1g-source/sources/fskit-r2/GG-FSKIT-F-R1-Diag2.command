#!/bin/bash
# GG-FSKIT-F-R1-Diag2 — al doilea blocaj după repornire (20:23). Arată ora pornirii, ce dispozitiv ține LiveFS (UVFSService / fskitd în mount),
# jurnalul diskarbitrationd de la boot pentru exFAT/msdos (kext sau UserFS?), apoi readuce protecția noauto DOAR pentru volumul pe care e blocat.
# Rețeta FAT/exFAT (3 chei) rămâne. Rollback complet: GG-FSKIT-F-R1.command --rollback.
set -u; export LC_ALL=C
D="$HOME/Desktop/Golden/GG-FSKIT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/F-R1-Diag2-$STAMP.txt"
read -r -d '' BODY <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; export LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
[ "$(id -u)" = 0 ] || { echo "STOP: cere sudo"; echo GG_DIAG_END; exec >&- 2>&-; sleep 2; exit 1; }
echo "pornire: $(sysctl -n kern.boottime) · acum $(date)"
ps -axo pid,stat,etime,command | grep -E 'fskitd|UVFSService|userfsd|diskarbitrationd|mount_' | grep -v grep | cut -c1-200 | sed 's/^/   ps: /'
echo "== dispozitive ținute de LiveFS"
HELD=""
for p in $(pgrep -f UVFSService) $(pgrep -x fskitd) $(pgrep -f 'com.apple.fskit\.'); do
  for d in $(t 20 lsof -p $p 2>/dev/null | grep -oE '/dev/r?disk[0-9]+s[0-9]+' | sed 's|/dev/r\{0,1\}||' | sort -u); do echo "   pid $p ține $d"; HELD="$HELD $d"; done; done
echo "== jurnal diskarbitrationd + fskitd de la boot (exfat/msdos/ntfs, kext/UserFS)"
t 120 log show --last boot --style compact --predicate '(process == "diskarbitrationd" OR process == "fskitd" OR process CONTAINS "UVFS") AND (eventMessage CONTAINS[c] "exfat" OR eventMessage CONTAINS[c] "msdos" OR eventMessage CONTAINS[c] "ntfs" OR eventMessage CONTAINS[c] "UserFS" OR eventMessage CONTAINS[c] "kext" OR eventMessage CONTAINS[c] "mount")' 2>/dev/null | awk '!s[substr($0,25)]++' | head -60 | cut -c1-230 | sed 's/^/   log: /'
echo "== decizie"
for d in $(echo $HELD | tr ' ' '\n' | sort -u); do
  u=$(t 10 /usr/sbin/diskutil info $d 2>/dev/null </dev/null | awk -F: '/Volume UUID/{gsub(/ /,"",$2);print $2}')
  [ -z "$u" ] && { [ $d = disk0s6 ] && u=28514C67-1C4D-3F6C-BB37-0FA209634600; [ $d = disk0s3 ] && u=E5B6F154-825F-4B20-9B18-F131D68D5629; }
  L="UUID=$u none auto ro,noauto 0 0"
  if [ -n "$u" ] && grep -q "^#GG-F-R1 $L\$" /private/etc/fstab; then
    awk -v l="$L" '$0=="#GG-F-R1 " l {print l; next} {print}' /private/etc/fstab > /private/etc/fstab.gg-new && chown root:wheel /private/etc/fstab.gg-new && chmod 0644 /private/etc/fstab.gg-new && mv /private/etc/fstab.gg-new /private/etc/fstab
    echo "DECIZIE: blocat pe $d ($u). Readusă protecția noauto pentru el. REPORNEȘTE, apoi --verifica."
  else echo "INFO: $d ținut, dar fără linie suspendată de readus (deja protejat?)"; fi
done
[ -z "$HELD" ] && echo "DECIZIE: niciun dispozitiv ținut de LiveFS; nu schimb nimic."
grep -v '^[[:space:]]*$' /private/etc/fstab | sed 's/^/   fstab: /'
echo GG_DIAG_END
exec >&- 2>&-; sleep 2
EOF
echo "GG-FSKIT-F-R1-Diag2 · $(date '+%F %T') · raport $OUT · cere parola de sudo pe MacBook"
TMPS="/tmp/gg-f-diag2-$STAMP.sh"
printf '%s\n' "$BODY" | ssh -o ConnectTimeout=30 "$TARGET" "cat > $TMPS" || { echo "STOP: copiere eșuată"; exit 1; }
ssh -t -o ConnectTimeout=30 -o ServerAliveInterval=30 "$TARGET" "sudo /bin/bash $TMPS; rm -f $TMPS" 2>&1 | tee "$OUT"
grep -q GG_DIAG_END "$OUT" && echo "GATA. Raport: $OUT" || echo "ATENȚIE: nu a ajuns la final. Raport parțial: $OUT"
