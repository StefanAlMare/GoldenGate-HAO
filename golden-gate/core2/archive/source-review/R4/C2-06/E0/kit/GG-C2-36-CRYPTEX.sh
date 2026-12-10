#!/bin/bash
# GG-C2-36 · CORE2 · rulat din TAHOE pe P5Q cu sudo. Safari/LoginItems (ISS-041/049): procesele native Apple nu încarcă nimic din HAO și ignoră
# DYLD_INSERT_LIBRARIES, deci garda de arhive Metal trebuie să fie în adaptorul libGGMetalABI din cache-ul dyld (Cryptex), ca pe MBP91 (R5B/R6C/R6E,
# ISS-024 acceptat de USER). E0 are Cryptex-ul R7 f6812d1a (adaptor BAC8CC00, fără gardă). Pun:
#   (1) System Golden usr/lib/hao/libhao_identity.dylib: E0 0c8c395f -> r5e 208e1ed1 (admite BAC8CC00 ȘI R6C 41549E3B), snapshot nou bless;
#   (2) Preboot Golden <grup>/cryptex1/current/os.dmg + os.clone.dmg: f6812d1a -> R6E a7708f62 (adaptor R6C 41549E3B), ca pe MBP (doar perechea;
#       root_hash/trustcache/app.dmg neatinse). Copia f6812d1a se păstrează întâi în ~/GG-E0/c2-36/os-E0.dmg (Tahoe) pentru --revert.
# Fișiere ISA-scanate pentru Penryn (C2-05 + 23:45): curate. Nu atinge Tahoe (în afara ~/GG-E0), EFI, Data Golden, OCLP, PSP.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); K=$H/GG-E0/c2-36; LOG=$H/GG-E0/c2-36-$(date +%Y%m%d-%H%M%S).txt
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }; die(){ log "OPRIT: $*"; log 'GG_C2_36=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }
OLD=f6812d1ad16a4a63049612b2c26477094423f49323caa391f1fbff427bb53e81; NEW=a7708f623227570d8aafabbb899f4b8500aa02faae1f0e46bc720a2919e28836
IOLD=0c8c395f7f5b69c27c98b67d60a9a81d9177ef90232ac7ac738a666b9e10ea85; INEW=208e1ed10266d05f
REV=0; [[ ${1:-} == --revert ]] && REV=1
SYS=$(vol "GoldenGate-E-R6"); [[ -n $SYS ]] || die 'nu găsesc System Golden.'; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
PB=$(diskutil apfs list "$C" | awk '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /\(Preboot\)/{print d; exit}')
GROUP=$(diskutil info "$SYS" | awk -F': *' '/APFS Volume Group/{print $2}'); log "Golden System=$SYS Preboot=$PB grup=$GROUP"
[[ -n $PB && -n $GROUP ]] || die 'nu găsesc Preboot/grupul Golden.'
free=$(diskutil apfs list "$C" | awk '/Capacity Not Allocated/{if(match($0,/[0-9]+ B/)) print substr($0,RSTART,RLENGTH-2); exit}'); log "liber în container: $((free/1000000000)) GB"
(( free > 17000000000 )) || die 'sub 17 GB liberi în containerul Golden.'
# ---- sursele
if (( REV )); then SRC=$K/os-E0.dmg; WANT=$OLD; ISRC=$K/libhao_identity-E0.dylib; IWANT=$IOLD
else SRC=$K/os-r6e.dmg; WANT=$NEW; ISRC=$K/libhao_identity-r5e.dylib; IWANT=$INEW; fi
log "verific sursa Cryptex (14,8 GB, ~1 min)"; [[ -f $SRC && $(sha "$SRC") == "$WANT" ]] || die "sursa $SRC lipsește sau are alt SHA."
[[ $(sha "$ISRC") == $IWANT* ]] || die "identitatea $ISRC are alt SHA."
# ---- (2) Preboot
pm=$(mktemp -d /private/var/tmp/gg-c2-36p.XXXXXX); mount_apfs -o nobrowse "/dev/$PB" "$pm" || die 'nu pot monta Preboot Golden.'
cx=$pm/$GROUP/cryptex1/current; [[ -f $cx/os.dmg && -f $cx/os.clone.dmg ]] || { umount "$pm"; die "nu găsesc $GROUP/cryptex1/current/os.dmg."; }
log "verific os.dmg instalat (~1 min)"; have=$(sha "$cx/os.dmg"); log "os.dmg acum ${have:0:16}"
if [[ $have == "$WANT" ]]; then log "os.dmg e deja ${WANT:0:16}"
else
  [[ $have == "$OLD" || $have == "$NEW" ]] || { umount "$pm"; die "os.dmg instalat nu e nici E0, nici R6E: nu scriu."; }
  if (( ! REV )) && [[ ! -f $K/os-E0.dmg ]]; then log "păstrez E0 în $K/os-E0.dmg (Tahoe, ~2-4 min)"; cp "$cx/os.dmg" "$K/os-E0.dmg.part" && mv "$K/os-E0.dmg.part" "$K/os-E0.dmg" || { umount "$pm"; die 'copia de rezervă.'; }
    [[ $(sha "$K/os-E0.dmg") == "$OLD" ]] || { umount "$pm"; die 'copia de rezervă are alt SHA.'; }; fi
  st=$(stat -f '%u:%g %Lp' "$cx/os.dmg"); log "atribute os.dmg: $st flags=$(stat -f %Sf "$cx/os.dmg")"
  log "scriu os.dmg (în loc, ~3-6 min)"; cat "$SRC" > "$cx/os.dmg" || { umount "$pm"; die 'scrierea os.dmg (rulează --revert).'; }
  rm -f "$cx/os.clone.dmg"; cp -c "$cx/os.dmg" "$cx/os.clone.dmg" || { umount "$pm"; die 'clona os.clone.dmg.'; }
  chown "${st% *}" "$cx/os.clone.dmg"; chmod "${st#* }" "$cx/os.clone.dmg"; sync
  [[ $(sha "$cx/os.dmg") == "$WANT" && $(sha "$cx/os.clone.dmg") == "$WANT" ]] || { umount "$pm"; die 'verificarea perechii (rulează --revert).'; }
  log "Cryptex: os.dmg = os.clone.dmg = ${WANT:0:16} ✓"
fi
umount "$pm"; rmdir "$pm"
# ---- (1) identitatea + snapshot
[[ -z $(mp_of "$SYS") ]] || diskutil unmount "$SYS" >/dev/null 2>&1
m=$(mktemp -d /private/var/tmp/gg-c2-36s.XXXXXX); mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
t=$m/usr/lib/hao/libhao_identity.dylib; ih=$(sha "$t"); log "identitate acum ${ih:0:16}"
[[ $ih == $IOLD || $ih == $INEW* ]] || { umount "$m"; die 'identitatea instalată nu e nici E0, nici r5e.'; }
if [[ $ih != $IWANT* ]]; then cat "$ISRC" > "$t" && chown 0:0 "$t" && chmod 755 "$t"; [[ $(sha "$t") == $IWANT* ]] || { umount "$m"; die 'scrierea identității.'; }; log "identitate scrisă ${IWANT:0:16} ✓"; fi
sync; bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; log "bless rc=$?"
umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
(( REV )) && log 'GG_C2_36=REVERT' || log 'GG_C2_36=PASS (repornește în Golden)'
