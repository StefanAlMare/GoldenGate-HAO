#!/bin/bash
# GG-C2-10-WS-SCHEDULER · CORE2 · rulat din Tahoe pe P5Q cu sudo   (--revert = pune înapoi ingress-ul R4 c79544cf)
# GG-C2-ISS-036: WindowServer Golden e oprit de watchdog (40 s) cât așteaptă compilatorul NVIDIA. Firul principal stă la coadă,
# în planificatorul modern al compilatorului Metal (MTLCompilerScheduler), în spatele unei compilări GeForceAIRPlugin lungi.
# Pe MBP91, ingress-ul alege planificatorul clasic (Scheduler-HAO), dar doar pe ramura cu două GPU-uri (cache per GPU).
# P5Q are un singur GPU, deci planificatorul clasic nu se alegea. Candidatul CORE2 (2eb6fbb8) = R4 c79544cf cu o singură
# schimbare în cache_namespace.c: planificatorul clasic se alege pe orice configurație, cache-ul per GPU rămâne doar cu 2 GPU.
# Scrie DOAR /usr/lib/hao/libGGMetalABIIngress.dylib pe volumul System Golden (disk0s6) și refacere snapshot de pornire.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-REDACTED_USER}; H=$(eval echo "~$U"); LOG="$H/GG-E0/ws-scheduler-$(date +%Y%m%d-%H%M%S).txt"
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2_10_WS_SCHEDULER=FAIL'; exit 1; }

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

m=$(mktemp -d /private/var/tmp/gg-c2-10.XXXXXX)
mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
mount | grep -F " on $m (" | grep -q read-only && die 'System Golden e montat doar-citire.'
h=$m/usr/lib/hao; [[ -f $h/libhao.dylib ]] || die 'nu găsesc usr/lib/hao/libhao.dylib.'

K=$(cd "$(dirname "$0")" && pwd)
NEW_SHA=2eb6fbb87c1079005a9ed1ea65f1938431cac7311ac057efac5c4c8218072941
R4_SHA=c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701
if [[ ${1:-} == --revert ]]; then SRC=$K/libGGMetalABIIngress.r4.dylib; want=$R4_SHA; else SRC=$K/libGGMetalABIIngress.c2sched.dylib; want=$NEW_SHA; fi
[[ $(shasum -a 256 "$SRC" | awk '{print $1}') == "$want" ]] || die "fișierul din kit nu are SHA-ul așteptat ($SRC)."
t=$m/usr/lib/hao/libGGMetalABIIngress.dylib; [[ -f $t ]] || die 'lipsește /usr/lib/hao/libGGMetalABIIngress.dylib.'
[[ $(stat -f '%Lp' "$m/usr/lib/hao") == 755 ]] || die '/usr/lib/hao nu e 755 (rulează întâi GG-C2-08).'
have=$(shasum -a 256 "$t" | awk '{print $1}'); log "ingress acum: ${have:0:16} ($(stat -f '%Lp %u:%g' "$t")) · țintă: ${want:0:16}"
[[ $have == "$R4_SHA" || $have == "$NEW_SHA" ]] || die 'ingress-ul de pe disc nu e nici R4, nici candidatul: nu scriu.'
if [[ $have == "$want" ]]; then log 'ingress-ul e deja cel cerut; refac doar snapshotul.'
else
  tmp=$(mktemp "$m/usr/lib/hao/.gg-ing-XXXXXX") || die 'temporar.'
  cat "$SRC" > "$tmp" && chown 0:0 "$tmp" && chmod 755 "$tmp" || die 'copierea ingress-ului.'
  [[ $(shasum -a 256 "$tmp" | awk '{print $1}') == "$want" ]] || die 'temporarul nu are SHA-ul cerut.'
  chflags norestricted "$t" 2>/dev/null; mv -f "$tmp" "$t" || die 'mv.'
  log "ingress scris: $(shasum -a 256 "$t" | cut -c1-16) ($(stat -f '%Lp %u:%g' "$t"))"
fi
[[ -z $(find "$m/usr/lib/hao" -maxdepth 1 -name '.gg-ing-*') ]] || die 'a rămas un temporar în usr/lib/hao.'
sync

# snapshot nou de pornire (aceeași metodă ca la instalare)
[[ -z $(mp_of "$DATA") ]] && diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; rc=$?; log "bless rc=$rc"
umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1
NEW=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEW:-niciunul}"
[[ $rc == 0 && -n $NEW && $NEW != "$OLD" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-10s.XXXXXX)
mount_apfs -o rdonly,nobrowse -s "$NEW" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou.'
got=$(shasum -a 256 "$s/usr/lib/hao/libGGMetalABIIngress.dylib" | awk '{print $1}')
umount "$s"; rmdir "$s"
log "în snapshotul nou: ingress = ${got:0:16}"
[[ $got == "$want" ]] || die 'snapshotul nou nu are ingress-ul cerut.'
chown "$U" "$LOG"
log 'GG_C2_10_WS_SCHEDULER=PASS'
