#!/bin/bash
# GG-C2-56 · CORE2 · ISS-054 · PATCH-024 · rulat din TAHOE pe P5Q cu sudo (prin GG-C2-56-R3-IMAC.sh). Biblioteca Kepler r3: orice cerere de
# pipeline care nu s-a terminat în 2 s intră în coada agentului ro.goldengate.pcq (PATCH-023); înlocuiește captura r2. Comportament Metal neschimbat.
# Schimbă System Golden usr/lib/hao/libGGKeplerFramebuffer.dylib 60dd2bdc (cap2) → f407c800 (r3). Tranzacția GG-C2-47 (§9) + verificarea
# snapshotului din GG-C2-20: rootto înainte/după, snapshotul nou montat read-only, hash-ul bibliotecii verificat în el.
# --revert: DOAR dacă instalat = r3, pune înapoi cap2 (starea identificată înaintea acestei tranzacții). Altă stare: nu scrie.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-OWNER}; H=$(eval echo "~$U"); K=$H/GG-E0/c2-56; LOG=$H/GG-E0/c2-56-$(date +%Y%m%d-%H%M%S).txt
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }; die(){ log "OPRIT: $*"; log 'GG_C2_56=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }
OLD=60dd2bdccf3ff4255c1df0820ba36fe92da36716be58d57dbcf4ba3eff008f68; NEW=f407c800c81a7081049e0de9133d93d0b01786a47400ef973716d4676436bf63
REV=0; [[ ${1:-} == --revert ]] && REV=1
# ---- preflight (nimic scris până aici)
for f in libGGKeplerFramebuffer-cap2.dylib:$OLD libGGKeplerFramebuffer-pcq3.dylib:$NEW; do [[ -f $K/${f%%:*} && $(sha "$K/${f%%:*}") == "${f#*:}" ]] || die "artefactul ${f%%:*} lipsește sau are alt SHA."; done
(( REV )) && { SRC=$K/libGGKeplerFramebuffer-cap2.dylib; WANT=$OLD; } || { SRC=$K/libGGKeplerFramebuffer-pcq3.dylib; WANT=$NEW; }
SYS=$(vol "GoldenGate-E-R6"); [[ -n $SYS ]] || die 'nu găsesc System Golden.'; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
OLDS=$(rootto "$SYS"); log "snapshot de pornire înainte: ${OLDS:-niciunul} (drum de întoarcere)"
log "Golden System=$SYS; snapshot pornire activ: $(diskutil apfs listSnapshots "$SYS" 2>/dev/null | awk -F': *' '/Name:/{n=$2} END{print n}')"
[[ -z $(mp_of "$SYS") ]] || diskutil unmount "$SYS" >/dev/null 2>&1
m=$(mktemp -d /private/var/tmp/gg-c2-56s.XXXXXX); mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
fin(){ umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null; }
t=$m/usr/lib/hao/libGGKeplerFramebuffer.dylib; [[ -f $t ]] || { fin; die 'lipsește biblioteca pe System.'; }
h=$(sha "$t"); st=$(stat -f '%u:%g %Lp' "$t"); log "instalat acum ${h:0:16} ($st)"
[[ $h == "$OLD" || $h == "$NEW" ]] || { fin; die "starea instalată ${h:0:16} nu e cap2 sau r3: nu scriu (revizie necunoscută)."; }
# ---- commit
if [[ $h != "$WANT" ]]; then
  tmp=$m/usr/lib/hao/.gg-c2-56.tmp; cp "$SRC" "$tmp" && chown "${st% *}" "$tmp" && chmod "${st#* }" "$tmp" && [[ $(sha "$tmp") == "$WANT" ]] || { rm -f "$tmp"; fin; die 'pregătirea fișierului temporar.'; }
  mv -f "$tmp" "$t" || { rm -f "$tmp"; fin; die 'rename.'; }; sync
fi
[[ $(sha "$t") == "$WANT" ]] || { fin; die 'citirea înapoi diferă (rulează --revert).'; }; log "citit înapoi ${WANT:0:16} ✓"
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; brc=$?; log "bless rc=$brc"
fin; (( brc == 0 )) || die 'bless a eșuat: snapshotul nu e creat (rulează --revert).'
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEWS:-niciunul}"; [[ -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-56r.XXXXXX); mount_apfs -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou read-only.'
hs=$(sha "$s/usr/lib/hao/libGGKeplerFramebuffer.dylib"); umount "$s"; rmdir "$s"
[[ $hs == "$WANT" ]] || die "în snapshotul nou biblioteca e ${hs:0:16}, nu ${WANT:0:16}."; log "în snapshotul nou $NEWS: ${hs:0:16} ✓"
(( REV )) && log 'GG_C2_56=REVERT' || log 'GG_C2_56=PASS (repornește în Golden)'
