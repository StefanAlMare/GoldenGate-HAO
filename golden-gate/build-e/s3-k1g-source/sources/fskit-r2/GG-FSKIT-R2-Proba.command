#!/bin/bash
# GG-FSKIT-R2-Proba — GG-FSKIT-DA-RECONCILE-R2 / GG-ISSUE-34 (canonic) · FAT, exFAT, NTFS pe R3 (3E52E2F0, HAO e0422273)
# DOAR CITIRE pe MacBook: nu montează, nu demontează, nu scrie nimic în sistem, fără sudo. Raportul rămâne pe iMac.
# Întrebări:
#  Q1 Rețeta Lythka golden-gate-fat-kext-mount (hao-patcher eb2beab7 / beda9a71) există pe R3? (cele 3 fișiere Data, conținut)
#  Q2 Condițiile ei sunt îndeplinite pe MBP9,1? (flag-urile Apple FSKit/msdosUseFSKitModule + DiskArbitration/FSKitModulesProbe,
#     msdos.fs/exfat.fs cu FSImplementation [UserFS, kext], msdosfs.kext + exfat.kext x86_64 în colecția de boot, lifs donor)
#  Q3 Ce preferințe DiskArbitration/FeatureFlags există deja pe Data (pentru reconcilierea individuală, cheie cu cheie)?
#  Q4 Protecția NTFS/exFAT istorică (GG-E-DEFER-NTFS-EXFAT-R1, fstab ro,noauto pe UUID) e încă activă și acoperă TOATE volumele NTFS?
#  Q5 Fișierele Apple ntfs.fs/msdos.fs/exfat.fs sunt originale (ntfs Info.plist 26B131 = 3abb8a56…)?
#  Q6 Starea curentă: fskitd/diskarbitrationd, montări FAT/exFAT/NTFS, „Skipping” în jurnalul diskarbitrationd de la boot.
# Pași: 0 identitate (≤20 s) · 1 volume (≤60 s) · 2 Data (≤10 s) · 3 Apple (≤20 s) · 4 kext (≤90 s) · 5 stare+jurnal (≤3 min) · 6 verdict
set -u
export LC_ALL=C
caffeinate -dimsu -w $$ >/dev/null 2>&1 &
D="$HOME/Desktop/Golden/GG-FSKIT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/FSKIT-R2-$STAMP.txt"
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
echo "VIATA_FSKIT2 $(date '+%F %T') pid $$"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
pb(){ /usr/libexec/PlistBuddy -c "Print :$2" "$1" 2>/dev/null | tr -s ' \n' ' '; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }

echo "== PAS 0 · identitate"
inf "build $(sw_vers -buildVersion 2>/dev/null) · $(uname -m) · model $(sysctl -n hw.model)"
inf "boot: $(t 15 diskutil info / 2>/dev/null | grep -E 'Snapshot UUID|Snapshot Name' | tr -s ' ' | tr '\n' ';')"
[ -d /usr/lib/hao ] && inf "HAO: $(ls /usr/lib/hao 2>/dev/null | head -8 | tr '\n' ' ')"

echo "== PAS 1 · volume non-APFS (diskutil, cu limită de timp — dacă expiră, DiskArbitration e blocat)"
t 30 diskutil list >/tmp/gg-fskit2-list.txt 2>&1; rc=$?
[ $rc -eq 0 ] && ok "diskutil list răspunde (DiskArbitration nu e blocat acum)" || ko "diskutil list rc=$rc (124 = blocat)"
sed 's/^/      /' /tmp/gg-fskit2-list.txt
NTFS_UUIDS=""; FATX_UUIDS=""
for dev in $(grep -oE 'disk[0-9]+s[0-9]+$' /tmp/gg-fskit2-list.txt); do
  info=$(t 15 diskutil info "$dev" 2>/dev/null) || { inf "$dev diskutil info expirat/eroare"; continue; }
  fs=$(echo "$info" | awk -F: '/File System Personality/{gsub(/^ +/,"",$2);print $2}')
  ty=$(echo "$info" | awk -F: '/Type \(Bundle\)/{gsub(/^ +/,"",$2);print $2}')
  case "$ty$fs" in *apfs*|*APFS*|"") continue;; esac
  vu=$(echo "$info" | awk -F: '/Volume UUID/{gsub(/^ +/,"",$2);print $2}')
  pu=$(echo "$info" | awk -F: '/Disk \/ Partition UUID/{gsub(/^ +/,"",$2);print $2}')
  mt=$(echo "$info" | awk -F: '/Mounted:/{gsub(/^ +/,"",$2);print $2}')
  mp=$(echo "$info" | awk -F: '/Mount Point/{gsub(/^ +/,"",$2);print $2}')
  loc=$(echo "$info" | awk -F: '/Device Location/{gsub(/^ +/,"",$2);print $2}')
  nm=$(echo "$info" | awk -F: '/Volume Name/{gsub(/^ +/,"",$2);print $2}')
  inf "VOL $dev | bundle=$ty | fs=$fs | nume=$nm | $loc | montat=$mt $mp | VolUUID=$vu | PartUUID=$pu"
  case "$ty" in ntfs) NTFS_UUIDS="$NTFS_UUIDS $vu";; msdos|exfat) FATX_UUIDS="$FATX_UUIDS $ty:$dev:$vu";; esac
done
echo "== fstab (Data)"
if [ -f /etc/fstab ]; then
  inf "fstab sha=$(sha /etc/fstab) · $(stat -f '%Su:%Sg %Lp %Sm' /etc/fstab)"
  grep -v '^[[:space:]]*#' /etc/fstab | grep -v '^[[:space:]]*$' | sed 's/^/      fstab: /'
else inf "fără /etc/fstab"; fi
for u in $NTFS_UUIDS; do
  if grep -v '^#' /etc/fstab 2>/dev/null | grep -i "UUID=$u" | grep -q noauto; then ok "NTFS $u protejat (fstab noauto)"
  else ko "NTFS $u FĂRĂ fstab noauto — automontarea lui ar trece prin FSKit/lifs"; fi
done
[ -z "$NTFS_UUIDS" ] && inf "niciun volum NTFS văzut acum"
for e in $FATX_UUIDS; do u=${e##*:}
  if grep -v '^#' /etc/fstab 2>/dev/null | grep -i "UUID=$u" | grep -q noauto; then inf "FAT/exFAT $e are fstab noauto (protecție istorică)"
  else inf "FAT/exFAT $e fără regulă fstab"; fi
done

echo "== PAS 2 · Data: rețeta golden-gate-fat-kext-mount și preferințele existente"
FF=/Library/Preferences/FeatureFlags/Domain
DAP=/Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist
inf "conținut $FF: $(ls -la $FF 2>/dev/null | awk 'NR>1{print $1,$3,$NF}' | tr '\n' ';')"
R=0
for f in "$FF/FSKit.plist" "$FF/DiskArbitration.plist" "$DAP"; do
  if [ -f "$f" ]; then inf "EXISTĂ $f sha=$(sha "$f") $(stat -f '%Su:%Sg %Lp' "$f")"; plutil -p "$f" 2>&1 | sed 's/^/      /'
  else inf "LIPSEȘTE $f"; fi
done
v1=$(pb "$FF/FSKit.plist" msdosUseFSKitModule:Enabled); v2=$(pb "$FF/DiskArbitration.plist" FSKitModulesProbe:Enabled); v3=$(pb "$DAP" DAMountMethod)
[ "$v1" = "false " ] && R=$((R+1)); [ "$v2" = "false " ] && R=$((R+1)); [ "$v3" = "kext " ] && R=$((R+1))
inf "REȚETA_FAT: $R/3 chei prezente (msdosUseFSKitModule=${v1:-absent} FSKitModulesProbe=${v2:-absent} DAMountMethod=${v3:-absent})"
ls -la /Library/Preferences/SystemConfiguration/ 2>/dev/null | grep -i -E 'diskarb|autodisk' | sed 's/^/      /'
[ -f /Library/Preferences/SystemConfiguration/autodiskmount.plist ] && plutil -p /Library/Preferences/SystemConfiguration/autodiskmount.plist | sed 's/^/      autodiskmount: /'

echo "== PAS 3 · Apple (doar citire): flag-uri și pachete de sistem de fișiere"
for d in FSKit DiskArbitration; do f=/System/Library/FeatureFlags/Domain/$d.plist
  [ -f $f ] && inf "$f sha=$(sha $f)" && plutil -p $f 2>/dev/null | grep -A3 -E 'msdosUseFSKitModule|FSKitModulesProbe|exfat|ntfs|UserFS|LiveFS' | sed 's/^/      /' || inf "lipsește $f"
done
for b in msdos exfat ntfs; do f=/System/Library/Filesystems/$b.fs/Contents/Info.plist
  if [ -f $f ]; then
    inf "$b.fs Info.plist sha=$(sha $f) · FSImplementation: $(plutil -p $f 2>/dev/null | grep -A4 FSImplementation | tr -s ' \n' ' ')"
    inf "$b.fs autodiskmount: $(plutil -p $f 2>/dev/null | grep -i autodiskmount | tr -s ' ' | tr '\n' ';')"
    ls /System/Library/Filesystems/$b.fs/Contents/Resources 2>/dev/null | tr '\n' ' ' | sed 's/^/      res: /'; echo
  else inf "lipsește $b.fs"; fi
done
echo "   Toate pachetele cu UserFS (DAMountMethod=kext e global: le afectează doar pe cele cu UserFS ȘI kext):"
for f in /System/Library/Filesystems/*.fs/Contents/Info.plist; do
  im=$(plutil -p "$f" 2>/dev/null | grep -A4 FSImplementation | grep -oE '"(UserFS|kext|FSKit)"' | sort -u | tr -d '"' | tr '\n' ',')
  [ -n "$im" ] && echo "      $(basename $(dirname $(dirname "$f"))): $im"
done
s=$(sha /System/Library/Filesystems/ntfs.fs/Contents/Info.plist)
[ "$s" = 3abb8a56538c605893b59c4efaa3431f83259535d09f00c8fae0038c690c6ed6 ] && ok "ntfs.fs Info.plist original 26B131 (3abb8a56…), nemodificat" || inf "ntfs.fs Info.plist sha=$s (referința publică 26B131: 3abb8a56…)"
ls -d /System/Library/ExtensionKit/Extensions/com.apple.fskit.* 2>/dev/null | sed 's/^/      fskit-ext: /'
for x in /System/Library/ExtensionKit/Extensions/com.apple.fskit.*/Contents/MacOS/*; do [ -f "$x" ] && echo "      archs $(basename "$x"): $(lipo -archs "$x" 2>/dev/null)"; done
for x in /System/Library/Frameworks/FSKit.framework/Versions/A/Support/fskitd /usr/libexec/fskitd /usr/libexec/diskarbitrationd /System/Library/Filesystems/msdos.fs/Contents/Resources/msdos.util /System/Library/Filesystems/exfat.fs/Contents/Resources/exfat.util /sbin/mount_msdos /sbin/mount_exfat /sbin/mount_ntfs; do
  [ -e "$x" ] && echo "      archs $x: $(lipo -archs "$x" 2>/dev/null)"; done

echo "== PAS 4 · kext-uri: încărcate și în colecțiile de boot"
t 30 kmutil showloaded --list-only 2>/dev/null | grep -i -E 'msdos|exfat|lifs|ntfs|fskit|apfs$' | sed 's/^/      loaded: /'
t 60 kmutil inspect 2>/dev/null | grep -i -E 'msdos|exfat|lifs|ntfs|fskit' | sed 's/^/      bootKC: /'
for k in msdosfs exfat lifs ntfs; do kx=/System/Library/Extensions/$k.kext
  [ -d $kx ] && inf "$kx v$(pb $kx/Contents/Info.plist CFBundleVersion) archs=$(lipo -archs $kx/Contents/MacOS/* 2>/dev/null)" || inf "$kx absent în /S/L/E"
done
ls /Library/Extensions 2>/dev/null | grep -i -E 'msdos|exfat|lifs|ntfs|fuse|paragon|tuxera' | sed 's|^|      L/E: |'

echo "== PAS 5 · stare curentă și jurnal de la boot"
ps -axo pid,stat,etime,command | grep -E 'fskitd|diskarbitrationd|fskit_helper|com\.apple\.fskit|lifs' | grep -v grep | sed 's/^/      ps: /'
mount | grep -v -E ' apfs |devfs|map auto' | sed 's/^/      mount: /'
mount | grep -q -E '\((msdos|exfat|ntfs|lifs)' && inf "există montări FAT/exFAT/NTFS active (vezi mount)" || inf "nicio montare FAT/exFAT/NTFS activă"
t 150 log show --last boot --style compact --predicate 'process == "diskarbitrationd" AND (eventMessage CONTAINS[c] "skipping" OR eventMessage CONTAINS[c] "fskit" OR eventMessage CONTAINS[c] "probed" OR eventMessage CONTAINS[c] "mount" OR eventMessage CONTAINS[c] "msdos" OR eventMessage CONTAINS[c] "exfat" OR eventMessage CONTAINS[c] "ntfs")' 2>/dev/null > /tmp/gg-fskit2-log.txt; rc=$?
inf "jurnal diskarbitrationd: rc=$rc, $(wc -l </tmp/gg-fskit2-log.txt) linii; Skipping=$(grep -c -i 'skipping' /tmp/gg-fskit2-log.txt)"
grep -i -E 'skipping|msdos|exfat|ntfs|fskit' /tmp/gg-fskit2-log.txt | awk '!s[substr($0,25)]++' | head -60 | sed 's/^/      log: /'
t 90 log show --last boot --style compact --predicate 'process == "fskitd" AND (eventMessage CONTAINS[c] "mount" OR eventMessage CONTAINS[c] "error" OR eventMessage CONTAINS[c] "timeout")' 2>/dev/null | tail -30 | sed 's/^/      fskitd: /'
rm -f /tmp/gg-fskit2-list.txt /tmp/gg-fskit2-log.txt

echo "== PAS 6 · verdict"
echo "VERDICT REȚETA_FAT=$R/3 · NTFS_VĂZUTE=$(echo $NTFS_UUIDS | wc -w) · PASS $PASS · FAIL $FAIL · INFO $INFO"
echo GG_FSKIT2_REMOTE_END
EOF
echo "GG-FSKIT-R2-Proba · $(date '+%F %T') · țintă $TARGET · raport $OUT"
echo "Doar citire. Poate cere parola contului gg de pe MacBook (SSH)."
ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=20 "$TARGET" /bin/bash -s <<<"$REMOTE" 2>&1 | tee "$OUT"
grep -q GG_FSKIT2_REMOTE_END "$OUT" && echo "GATA. Raport: $OUT" || echo "ATENȚIE: proba nu a ajuns la final. Raport parțial: $OUT"
