#!/bin/bash
# GG-C2-09-WS-CARRIER · CORE2 · rulat din Tahoe pe P5Q cu sudo   (--revert = pune înapoi fișierul R13)
# GG-C2-ISS-035: WindowServer Golden cade în GeForceMTLDriver (-[_MTLFunctionInternal layouts]) pentru că adaptorul Metal
# nu e pregătit în WindowServer. Pe MBP91 îl pregătește ingress-ul, încărcat de purtătorul /usr/lib/dss_shim.dylib
# (R13 + exact un LC_LOAD_DYLIB spre /usr/lib/hao/libGGMetalABIIngress.dylib, 95be6e60). E0 avea dss_shim din R13 (13894225).
# Pun purtătorul MBP91, apoi refac snapshotul de pornire Golden. Scrie DOAR pe volumul System Golden (disk0s6).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-REDACTED_USER}; H=$(eval echo "~$U"); LOG="$H/GG-E0/ws-carrier-$(date +%Y%m%d-%H%M%S).txt"
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2_09_WS_CARRIER=FAIL'; exit 1; }

vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }

SYS=$(vol "GoldenGate-E-R6"); DATA=$(vol "GoldenGate-E-R6 - Data")
[[ -n $SYS && -n $DATA ]] || die 'nu găsesc volumele Golden.'
C=${SYS%s*}; store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}')
log "Golden: System=$SYS Data=$DATA container=$C pe $store"
[[ $store == disk0s6 ]] || die "containerul Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e sistemul pornit.'

# pentru diskutil listSnapshots volumul trebuie montat
[[ -z $(mp_of "$SYS") ]] && diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1
OLD=$(rootto "$SYS"); log "snapshot de pornire acum: ${OLD:-niciunul}"
diskutil unmount "$SYS" >/dev/null 2>&1

m=$(mktemp -d /private/var/tmp/gg-c2-09.XXXXXX)
mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
mount | grep -F " on $m (" | grep -q read-only && die 'System Golden e montat doar-citire.'
h=$m/usr/lib/hao; [[ -f $h/libhao.dylib ]] || die 'nu găsesc usr/lib/hao/libhao.dylib.'

K=$(cd "$(dirname "$0")" && pwd)
NEW_SHA=95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d
if [[ ${1:-} == --revert ]]; then SRC=$K/dss_shim.r13.dylib; else SRC=$K/dss_shim.carrier.dylib; fi
want=$(shasum -a 256 "$SRC" | awk '{print $1}')
[[ ${1:-} == --revert || $want == "$NEW_SHA" ]] || die "purtătorul din kit nu are SHA-ul așteptat ($want)."
t=$m/usr/lib/dss_shim.dylib; [[ -f $t ]] || die 'lipsește usr/lib/dss_shim.dylib.'
have=$(shasum -a 256 "$t" | awk '{print $1}'); log "dss_shim acum: ${have:0:16} ($(stat -f '%Lp %u:%g' "$t")) · țintă: ${want:0:16}"
[[ -f $m/usr/lib/hao/libGGMetalABIIngress.dylib ]] || die 'lipsește ingress-ul /usr/lib/hao/libGGMetalABIIngress.dylib.'
[[ $(stat -f '%Lp' "$m/usr/lib/hao") == 755 ]] || die '/usr/lib/hao nu e 755 (rulează întâi GG-C2-08).'
if [[ $have == "$want" ]]; then log 'dss_shim e deja cel cerut; refac doar snapshotul.'
else
  tmp=$(mktemp "$m/usr/lib/.gg-dss-XXXXXX") || die 'temporar.'
  cat "$SRC" > "$tmp" && chown 0:0 "$tmp" && chmod 755 "$tmp" || die 'copierea purtătorului.'
  [[ $(shasum -a 256 "$tmp" | awk '{print $1}') == "$want" ]] || die 'temporarul nu are SHA-ul cerut.'
  chflags norestricted "$t" 2>/dev/null; mv -f "$tmp" "$t" || die 'mv.'
  log "dss_shim scris: $(shasum -a 256 "$t" | cut -c1-16) ($(stat -f '%Lp %u:%g' "$t"))"
fi
sync

# snapshot nou de pornire (aceeași metodă ca la instalare)
[[ -z $(mp_of "$DATA") ]] && diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; rc=$?; log "bless rc=$rc"
umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1
NEW=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEW:-niciunul}"
[[ $rc == 0 && -n $NEW && $NEW != "$OLD" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-09s.XXXXXX)
mount_apfs -o rdonly,nobrowse -s "$NEW" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou.'
got=$(shasum -a 256 "$s/usr/lib/dss_shim.dylib" | awk '{print $1}')
umount "$s"; rmdir "$s"
log "în snapshotul nou: dss_shim = ${got:0:16}"
[[ $got == "$want" ]] || die 'snapshotul nou nu are dss_shim cerut.'
chown "$U" "$LOG"
log 'GG_C2_09_WS_CARRIER=PASS'
