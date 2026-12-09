#!/bin/bash
# GG-C2-08-HAO-DIRS · CORE2 · rulat din Tahoe pe P5Q cu sudo
# Reparație GG-C2-ISS-034: în Golden, directoarele /usr/lib/hao{,/aot,/definitions,/if} au mod 700 (moștenit din R13),
# deci procesele care nu rulează ca root (WindowServer, hidd, iconservicesd…) nu pot încărca libhao (errno 13).
# Aliniez TOATE intrările HAO la atributele de referință R4 (755 dirs, ca pe MBP91), apoi refac snapshotul de pornire Golden.
# Scrie DOAR pe volumul System Golden (container pe disk0s6). Nu atinge Tahoe, EFI, Windows, Linux.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-REDACTED_USER}; H=$(eval echo "~$U"); LOG="$H/GG-E0/hao-dirs-$(date +%Y%m%d-%H%M%S).txt"
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2_08_HAO_DIRS=FAIL'; exit 1; }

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

m=$(mktemp -d /private/var/tmp/gg-c2-08.XXXXXX)
mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
mount | grep -F " on $m (" | grep -q read-only && die 'System Golden e montat doar-citire.'
h=$m/usr/lib/hao; [[ -f $h/libhao.dylib ]] || die 'nu găsesc usr/lib/hao/libhao.dylib.'

# referința R4 (GG-SNAPSHOT-R4/rapoarte/checkpoint/hao-sigs-ref.txt)
REF='usr/lib/hao 755
usr/lib/hao/aot 755
usr/lib/hao/definitions 755
usr/lib/hao/if 755
usr/lib/hao/install.json 644
usr/lib/hao/stub-identities 644
usr/lib/hao/trusted-cdhashes 644
usr/lib/hao/libhao.dylib 755
usr/lib/hao/libhao_identity.dylib 755
usr/lib/hao/libhao_swift_compat.dylib 755
usr/lib/hao/libGGKeplerFramebuffer.dylib 755
usr/lib/hao/libGGMetalABIIngress.dylib 755
usr/lib/hao/libmetal-framebuffer.dylib 755'
fix=0
while read -r p want; do
  f=$m/$p; [[ -e $f ]] || die "lipsește $p"
  have=$(stat -f '%Lp %u:%g' "$f")
  if [[ $have != "$want 0:0" ]]; then chown 0:0 "$f" && chmod "$want" "$f" || die "chmod $p"; log "  $p: $have -> $want 0:0"; fix=$((fix+1)); fi
done <<< "$REF"
for f in "$h"/if/*; do have=$(stat -f '%Lp %u:%g' "$f"); [[ $have == '644 0:0' ]] || { chown 0:0 "$f"; chmod 644 "$f"; log "  ${f#$m/}: $have -> 644 0:0"; fix=$((fix+1)); }; done
# orice alt director sub usr/lib/hao (sistemic)
while IFS= read -r d; do have=$(stat -f '%Lp' "$d"); [[ $have == 755 ]] || { chmod 755 "$d"; log "  ${d#$m/}: $have -> 755"; fix=$((fix+1)); }; done < <(find "$h" -type d)
log "corecturi: $fix"
log "verificare: $(find "$h" -type d ! -perm 755 | wc -l | tr -d ' ') directoare HAO fără 755 (trebuie 0)"
[[ $(find "$h" -type d ! -perm 755 | wc -l) -eq 0 ]] || die 'directoare încă greșite.'
sync

# snapshot nou de pornire (aceeași metodă ca la instalare)
[[ -z $(mp_of "$DATA") ]] && diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; rc=$?; log "bless rc=$rc"
umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1
NEW=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEW:-niciunul}"
[[ $rc == 0 && -n $NEW && $NEW != "$OLD" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-08s.XXXXXX)
mount_apfs -o rdonly,nobrowse -s "$NEW" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou.'
bad=$(find "$s/usr/lib/hao" -type d ! -perm 755 | wc -l | tr -d ' '); lm=$(stat -f '%Lp' "$s/usr/lib/hao/libhao.dylib")
umount "$s"; rmdir "$s"
log "în snapshotul nou: directoare HAO fără 755 = $bad, libhao.dylib = $lm"
[[ $bad == 0 && $lm == 755 ]] || die 'snapshotul nou nu are modurile corecte.'
chown "$U" "$LOG"
log 'GG_C2_08_HAO_DIRS=PASS'
