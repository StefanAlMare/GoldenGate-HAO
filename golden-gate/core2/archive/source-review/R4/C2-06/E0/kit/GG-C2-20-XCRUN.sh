#!/bin/bash
# GG-C2-20-XCRUN · CORE2 · rulat din TAHOE pe P5Q cu sudo  (--revert = pune înapoi originalele Apple și scoate cele 6 rânduri)
# GG-C2-ISS-045: în Golden /usr/bin/xcrun (și ar, actool: 78 și 16 nume legate) are felia x86_64 Apple, care nu poate încărca libxcrun (doar arm64).
# Reparația MBP91 XCRUN-HAO R5, aceeași octet cu octet: felia x86_64 → stub HAO (rulează felia arm64e Apple prin HAO; libhao Penryn 9518510 are
# intrarea xcrun_main), plus 3 rânduri în usr/lib/hao/stub-identities și 3 în usr/lib/hao/trusted-cdhashes. Fișierele sunt construite pe iMac
# din sursele E0 (sha = sursele MBP91) cu payload-ul R5 și dau exact rezultatele R5 (xcrun 3e14620e, ar 36862751, actool fdb808e7).
# AUTORIZARE: modifică trei executabile Apple de pe volumul System Golden (aceeași excepție ca pe MBP91, cerută distinct lui USER).
# Scrie în loc (același inode, deci toate cele 78/16 nume), apoi snapshot nou de pornire. Snapshotul vechi rămâne. Nu atinge Tahoe, EFI, Data, Cryptex.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); mkdir -p "$H/GG-E0"; LOG="$H/GG-E0/xcrun-$(date +%Y%m%d-%H%M%S).txt"
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2_20_XCRUN=FAIL'; exit 1; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
K=$(cd "$(dirname "$0")" && pwd)/xcrun-r1
newsha(){ case $1 in xcrun) echo 3e14620e519c7beba84d5949ace64baec6c94f0a25d4d1040b8cc09fcab3518e;; ar) echo 36862751294b47068172bbabdb311771908c227783eb148faf8463b4cdddfc9a;; actool) echo fdb808e7a841050a16e6cee9853128b8e6b70cf472cff12fa51017c6587d4113;; esac; }
oldsha(){ case $1 in xcrun) echo 687fe96553cdb08386f4ab9771066d71807d53a4460dc87749a590d69253161e;; ar) echo ed6f5284033aa2aae6a58427c25ba3ab119947b40365627b24e5d51a4b70a1cd;; actool) echo 14a439082e4d43c44d0b9708eee1a2310cdf062e5b5754620eaaa3c61779c2e1;; esac; }
REV=0; [[ ${1:-} == --revert ]] && REV=1
for p in xcrun ar actool; do [[ $(sha "$K/$p") == "$(newsha $p)" && $(sha "$K/orig/$p") == "$(oldsha $p)" ]] || die "kitul xcrun-r1 nu are SHA-urile așteptate ($p)."; done
[[ -f $K/linii.txt ]] || die 'lipsește xcrun-r1/linii.txt.'

SYS=$(vol "GoldenGate-E-R6"); DATA=$(vol "GoldenGate-E-R6 - Data"); [[ -n $SYS && -n $DATA ]] || die 'nu găsesc volumele Golden.'
C=${SYS%s*}; store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}')
log "Golden: System=$SYS Data=$DATA container=$C pe $store"; [[ $store == disk0s6 ]] || die "containerul Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e sistemul pornit: rulează din Tahoe.'
[[ -z $(mp_of "$SYS") ]] && diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1
OLDS=$(rootto "$SYS"); log "snapshot de pornire acum: ${OLDS:-niciunul} (rămâne ca drum de întoarcere)"; diskutil unmount "$SYS" >/dev/null 2>&1
m=$(mktemp -d /private/var/tmp/gg-c2-20.XXXXXX)
mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
mount | grep -F " on $m (" | grep -q read-only && die 'System Golden e montat doar-citire.'
[[ -f $m/usr/lib/hao/libhao.dylib && -f $m/usr/lib/hao/stub-identities && -f $m/usr/lib/hao/trusted-cdhashes ]] || die 'lipsesc fișiere HAO.'
[[ $(grep -c xcrun_main "$m/usr/lib/hao/libhao.dylib") -ge 1 ]] || die 'libhao instalat nu are intrarea xcrun_main.'
# programele: scriere în loc (același inode)
for p in xcrun ar actool; do
  t=$m/usr/bin/$p; have=$(sha "$t"); if (( REV )); then want=$(oldsha $p); src=$K/orig/$p; else want=$(newsha $p); src=$K/$p; fi
  log "$p: acum ${have:0:16} legături $(stat -f %l "$t") · țintă ${want:0:16}"
  [[ $have == "$(oldsha $p)" || $have == "$(newsha $p)" ]] || die "$p de pe disc nu e nici originalul, nici rezultatul R5: nu scriu."
  [[ $have == "$want" ]] && continue
  fl=$(stat -f %Sf "$t"); chflags norestricted "$t" 2>/dev/null
  cat "$src" > "$t" || die "scrierea $p."
  chown 0:0 "$t"; chmod 755 "$t"; [[ $fl == *restricted* ]] && chflags restricted "$t" 2>/dev/null
  [[ $(sha "$t") == "$want" ]] || die "$p scris dar SHA diferit."
done
# listele HAO
for L in stub-identities trusted-cdhashes; do f=$m/usr/lib/hao/$L; md=$(stat -f %Lp "$f")
  grep "^$L	" "$K/linii.txt" | cut -f2- > "$m/.gg-l"; tmp=$(mktemp "$m/usr/lib/hao/.gg-$L-XXXXXX")
  if (( REV )); then grep -v -x -F -f "$m/.gg-l" "$f" > "$tmp"
  else cp "$f" "$tmp"; while IFS= read -r l; do grep -q -x -F "$l" "$tmp" || printf '%s\n' "$l" >> "$tmp"; done < "$m/.gg-l"; fi
  chown 0:0 "$tmp"; chmod "$md" "$tmp"; mv -f "$tmp" "$f"; rm -f "$m/.gg-l"
  log "$L: $(grep -c -E 'usr/bin/(xcrun|ar|actool)$' "$f") rânduri xcrun/ar/actool, $(wc -l < "$f") rânduri în total"
done
sync
[[ -z $(mp_of "$DATA") ]] && diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; rc=$?; log "bless rc=$rc"
umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEWS:-niciunul}"
[[ $rc == 0 && -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-20s.XXXXXX); mount_apfs -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou.'
bad=0; for p in xcrun ar actool; do w=$(newsha $p); (( REV )) && w=$(oldsha $p); [[ $(sha "$s/usr/bin/$p") == "$w" ]] || bad=1; done
umount "$s"; rmdir "$s"; [[ $bad == 0 ]] || die 'snapshotul nou nu are programele cerute.'
chown "$U" "$LOG"; log "în snapshotul nou: xcrun/ar/actool corecte · jurnal $LOG"
(( REV )) && log 'GG_C2_20_XCRUN=REVERT' || log 'GG_C2_20_XCRUN=PASS'
