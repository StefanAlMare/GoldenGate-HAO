#!/bin/bash
# GG-C2-47 · CORE2 · GG-C2-METAL-PRECOMPILE-R1 §4 (o singură captură discriminatorie) · rulat din TAHOE pe P5Q cu sudo.
# GG-C2-46 (jurnal): în fiecare proces WebKit.GPU primul pipeline se compilează în ~1,3 s, al doilea nu se termină niciodată (compilatorul e oprit
# la moartea procesului GPU); Safari însuși compilează 61 de pipeline-uri în <3,5 s. Captura spune CE e al doilea pipeline: descriptor, funcții,
# constante, dacă fragmentul e coborât Kepler, durata coborârii și a compilării. Comportament NESCHIMBAT (doar os_log, doar procese com.apple.WebKit.*).
# Schimbă System Golden usr/lib/hao/libGGKeplerFramebuffer.dylib 57b07924 → cd1de901 (cod de bază identic, ISA Penryn curat) + snapshot bless.
# Tranzacție (§9): preflight complet, rezervă verificată, scriere în fișier temporar + rename, citire înapoi, PASS doar cu bless rc=0.
# --revert pune 57b07924 din orice stare (și parțială).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-OWNER}; H=$(eval echo "~$U"); K=$H/GG-E0/c2-47; LOG=$H/GG-E0/c2-47-$(date +%Y%m%d-%H%M%S).txt
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }; die(){ log "OPRIT: $*"; log 'GG_C2_47=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }
OLD=57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18; NEW=cd1de90115abef77c7556cd310caff9683e67e69b30122d67f52f1a556fe3189
REV=0; [[ ${1:-} == --revert ]] && REV=1
# ---- preflight (nimic scris până aici)
for f in libGGKeplerFramebuffer-E0.dylib:$OLD libGGKeplerFramebuffer-cap1.dylib:$NEW; do [[ -f $K/${f%%:*} && $(sha "$K/${f%%:*}") == "${f#*:}" ]] || die "artefactul ${f%%:*} lipsește sau are alt SHA."; done
(( REV )) && { SRC=$K/libGGKeplerFramebuffer-E0.dylib; WANT=$OLD; } || { SRC=$K/libGGKeplerFramebuffer-cap1.dylib; WANT=$NEW; }
SYS=$(vol "GoldenGate-E-R6"); [[ -n $SYS ]] || die 'nu găsesc System Golden.'; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
log "Golden System=$SYS; snapshot pornire activ: $(diskutil apfs listSnapshots "$SYS" 2>/dev/null | awk -F': *' '/Name:/{n=$2} END{print n}')"
[[ -z $(mp_of "$SYS") ]] || diskutil unmount "$SYS" >/dev/null 2>&1
m=$(mktemp -d /private/var/tmp/gg-c2-47s.XXXXXX); mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
fin(){ umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null; }
t=$m/usr/lib/hao/libGGKeplerFramebuffer.dylib; [[ -f $t ]] || { fin; die 'lipsește biblioteca pe System.'; }
h=$(sha "$t"); st=$(stat -f '%u:%g %Lp' "$t"); log "instalat acum ${h:0:16} ($st)"
if (( ! REV )) && [[ $h != "$OLD" && $h != "$NEW" ]]; then fin; die 'starea instalată e necunoscută: nu scriu (folosește --revert).'; fi
# ---- commit
if [[ $h != "$WANT" ]]; then
  tmp=$m/usr/lib/hao/.gg-c2-47.tmp; cp "$SRC" "$tmp" && chown "${st% *}" "$tmp" && chmod "${st#* }" "$tmp" && [[ $(sha "$tmp") == "$WANT" ]] || { rm -f "$tmp"; fin; die 'pregătirea fișierului temporar.'; }
  mv -f "$tmp" "$t" || { rm -f "$tmp"; fin; die 'rename.'; }; sync
fi
[[ $(sha "$t") == "$WANT" ]] || { fin; die 'citirea înapoi diferă (rulează --revert).'; }; log "citit înapoi ${WANT:0:16} ✓"
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; brc=$?; log "bless rc=$brc"
fin; (( brc == 0 )) || die 'bless a eșuat: snapshotul nu e creat (rulează --revert).'
(( REV )) && log 'GG_C2_47=REVERT' || log 'GG_C2_47=PASS (repornește în Golden)'
