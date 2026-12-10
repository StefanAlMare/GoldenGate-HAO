#!/bin/bash
# GG-FSKIT-F-R1-Diag — investigarea blocajului LIVE după F-R1 (07.12 20:03), apoi reparația țintită dacă dovezile o susțin.
# Faza 1 (doar citire, sudo): ce montare ține fskitd în starea U: stive spindump fskitd/diskarbitrationd (inclusiv kernel), dispozitivele deschise
#   de fskitd și de extensiile FSKit (lsof), jurnalul ultimelor 30 min (fskitd, com.apple.fskit.*, diskarbitrationd, kernel lifs/msdosfs/exfat), kext-uri.
# Faza 2 (doar dacă dovezile arată NTFS): readuce NUMAI linia fstab noauto pentru BOOTCAMP NTFS (E5B6F154…). Rețeta FAT/exFAT (3 chei) și
#   exFAT natural rămân, ca să fie calificate la repornire. Altfel: nu schimbă nimic și spune ce a găsit.
# Rollback complet rămâne disponibil: GG-FSKIT-F-R1.command --rollback.
set -u; export LC_ALL=C
D="$HOME/Desktop/Golden/GG-FSKIT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/F-R1-Diag-$STAMP.txt"
read -r -d '' BODY <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; export LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
[ "$(id -u)" = 0 ] || { echo "STOP: cere sudo"; echo GG_DIAG_END; exec >&- 2>&-; sleep 2; exit 1; }
W=/private/var/tmp/gg-f-diag-$(date +%Y%m%d-%H%M%S); mkdir -p $W; chmod 700 $W
echo "== 1 · procese și stări (U = așteptare necontrolabilă în kernel)"
ps -axo pid,ppid,stat,etime,wchan,command | grep -E 'fskit|diskarbitrationd|diskimages|hdiutil|mount|lifs|diskutil|ESPMounter|Disk Utility' | grep -v grep | cut -c1-220 | sed 's/^/   /'
FK=$(pgrep -x fskitd | head -1); DA=$(pgrep -x diskarbitrationd | head -1)
echo "fskitd=$FK diskarbitrationd=$DA"; [ -n "$FK" ] && ps -M -p $FK | head -30 | sed 's/^/   fskitd thr: /'
echo "== 2 · dispozitive deschise"
for p in $FK $(pgrep -f 'com.apple.fskit\.' ) $(pgrep -x fskit_helper); do t 20 lsof -p $p 2>/dev/null | grep -E '/dev/|disk[0-9]' | sed "s/^/   lsof[$p]: /"; done
for d in disk0s1 disk0s3 disk0s6 disk2s1; do t 10 lsof /dev/$d /dev/r$d 2>/dev/null | sed "s/^/   $d: /"; done
echo "== 3 · stive (spindump 3 s; secțiunile fskitd, diskarbitrationd, extensiile FSKit)"
for p in $FK $DA; do t 90 spindump $p 3 -noProcessingWhileSampling -file $W/spin-$p.txt >/dev/null 2>&1; echo "   spindump $p rc=$?"
  grep -n -i -E 'lifs|msdos|exfat|ntfs|mount|livefs|FSKit|fsctl|vnode|msleep|DADisk|FSModule|probe' $W/spin-$p.txt 2>/dev/null | awk '!s[$0]++' | head -70 | cut -c1-200 | sed "s/^/   stack[$p]: /"; done
echo "== 4 · jurnal (ultimele 30 min)"
t 150 log show --last 30m --style compact --predicate 'process == "fskitd" OR process BEGINSWITH "com.apple.fskit" OR process == "fskit_helper" OR process == "diskarbitrationd" OR (process == "kernel" AND (eventMessage CONTAINS[c] "lifs" OR eventMessage CONTAINS[c] "msdos" OR eventMessage CONTAINS[c] "exfat" OR eventMessage CONTAINS[c] "ntfs"))' 2>/dev/null > $W/log.txt
echo "   jurnal: $(wc -l < $W/log.txt) linii"
grep -i -E 'ntfs|exfat|msdos|lifs|mount|error|fail|timeout|kext|UserFS|probe' $W/log.txt | awk '!s[substr($0,25)]++' | tail -90 | cut -c1-230 | sed 's/^/   log: /'
echo "== 5 · kext-uri și montări"
t 30 kmutil showloaded --list-only 2>/dev/null | grep -i -E 'msdos|exfat|lifs' | sed 's/^/   kext: /'
mount | grep -v -E 'devfs|map auto|sbcmeapol' | sed 's/^/   mount: /'
echo "== 6 · decizie"
NT=0
grep -q -E 'disk0s3' <(for p in $FK $(pgrep -f 'com.apple.fskit\.'); do t 20 lsof -p $p 2>/dev/null; done) && NT=1
grep -q -i -E 'ntfs' $W/log.txt && NT=$((NT+1))
grep -q -i -E 'ntfs' $W/spin-*.txt 2>/dev/null && NT=$((NT+1))
echo "   indicii NTFS: $NT (lsof disk0s3 / jurnal ntfs / stivă ntfs)"
L='UUID=E5B6F154-825F-4B20-9B18-F131D68D5629 none auto ro,noauto 0 0'
if [ $NT -ge 1 ] && grep -q "^#GG-F-R1 $L\$" /private/etc/fstab; then
  cp -p /private/etc/fstab $W/fstab.inainte
  awk -v l="$L" '$0=="#GG-F-R1 " l {print l; next} {print}' /private/etc/fstab > /private/etc/fstab.gg-new && chown root:wheel /private/etc/fstab.gg-new && chmod 0644 /private/etc/fstab.gg-new && mv /private/etc/fstab.gg-new /private/etc/fstab
  grep -v '^#' /private/etc/fstab | sed 's/^/   fstab activ: /'; grep '^#GG-F-R1' /private/etc/fstab | sed 's/^/   fstab suspendat: /'
  echo "DECIZIE: NTFS e drumul blocat. Readusă DOAR protecția NTFS. FAT/exFAT prin kext rămân pentru calificare. REPORNEȘTE MacBook-ul, apoi --verifica."
else
  echo "DECIZIE: dovezile nu indică NTFS (indicii=$NT). Nu am schimbat nimic. Trimite raportul; rollback complet disponibil: --rollback."
fi
echo "   dovezi complete pe MacBook: $W"
echo GG_DIAG_END
exec >&- 2>&-; sleep 2
EOF
echo "GG-FSKIT-F-R1-Diag · $(date '+%F %T') · raport $OUT · cere parola de sudo pe MacBook"
TMPS="/tmp/gg-f-diag-$STAMP.sh"
printf '%s\n' "$BODY" | ssh -o ConnectTimeout=30 "$TARGET" "cat > $TMPS" || { echo "STOP: copiere eșuată"; exit 1; }
ssh -t -o ConnectTimeout=30 -o ServerAliveInterval=30 "$TARGET" "sudo /bin/bash $TMPS; rm -f $TMPS" 2>&1 | tee "$OUT"
grep -q GG_DIAG_END "$OUT" && echo "GATA. Raport: $OUT" || echo "ATENȚIE: nu a ajuns la final. Raport parțial: $OUT"
