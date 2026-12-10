#!/bin/bash
# GG-C2-66 · CORE2 · ISS-039 · PATCH-028 · rulat din TAHOE pe P5Q cu sudo (prin GG-C2-66-JSCAVX-IMAC.sh). Reparația structurală a JIT-ului JSC:
# în Cryptex-ul R6E (a7708f62) JavaScriptCore (macOS + iOSSupport) presupune AVX pe Darwin; gg_jscavx pune ramura WebKit non-Darwin (AVX din
# CPUID.1:ECX[28]) în collectCPUFeatures, același număr de octeți, cu hash-ul paginii actualizat în semnătura subcache-ului.
# Instalează os.dmg R6F construit pe iMac de GG-CORE2/R6F/GG-C2-R6F-Construire.command (construcția HAO, decizia lui Alex „1”),
# adus în ~/GG-E0/c2-66/os-r6f.dmg; scrie perechea os.dmg + os.clone.dmg pe Preboot Golden (ca GG-C2-36). Nu atinge System Golden, Data, EFI, OCLP, PSP. --revert: pune înapoi R6E (doar dacă instalatul e R6E reparat de gg_jscavx).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-OWNER}; H=$(eval echo "~$U"); K=$H/GG-E0/c2-66; B=$H/GG-E0/c2-36/os-r6e.dmg; LOG=$H/GG-E0/c2-66-$(date +%Y%m%d-%H%M%S).txt
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }; die(){ log "OPRIT: $*"; log 'GG_C2_66=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
R6E=a7708f623227570d8aafabbb899f4b8500aa02faae1f0e46bc720a2919e28836; GJ=c2cc28f93572e2719d0ca47f08bb38f53924cec3b5a727bf050f404c281660fe
REV=0; [[ ${1:-} == --revert ]] && REV=1
G=$K/gg_jscavx; [[ -f $G && $(sha "$G") == "$GJ" ]] || die 'gg_jscavx lipsește sau are alt SHA.'; chmod 755 "$G"
# verificare conținut dmg (read-only): 0 original, 10 reparat
chk(){ local a rc; a=$(mktemp -d /private/var/tmp/gg-c2-66a.XXXXXX); hdiutil attach -readonly -nobrowse -noverify -mountpoint "$a" "$1" >/dev/null 2>&1 || { rmdir "$a"; echo 99; return; }
  "$G" check "$a/System/Library/dyld" >> "$LOG" 2>&1; rc=$?; hdiutil detach "$a" >/dev/null 2>&1 || hdiutil detach -force "$a" >/dev/null 2>&1; rmdir "$a" 2>/dev/null; echo $rc; }
SYS=$(vol "GoldenGate-E-R6"); [[ -n $SYS ]] || die 'nu găsesc System Golden.'; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
PB=$(diskutil apfs list "$C" | awk '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /\(Preboot\)/{print d; exit}')
GROUP=$(diskutil info "$SYS" | awk -F': *' '/APFS Volume Group/{print $2}'); [[ -n $PB && -n $GROUP ]] || die 'nu găsesc Preboot/grupul Golden.'
free=$(diskutil apfs list "$C" | awk '/Capacity Not Allocated/{if(match($0,/[0-9]+ B/)) print substr($0,RSTART,RLENGTH-2); exit}'); log "Golden Preboot=$PB grup=$GROUP; liber $((free/1000000000)) GB"
(( free > 17000000000 )) || die 'sub 17 GB liberi în containerul Golden.'
log "verific baza R6E din Tahoe (~1 min)"; [[ -f $B && $(sha "$B") == "$R6E" ]] || die "baza $B lipsește sau nu e R6E."
pm=$(mktemp -d /private/var/tmp/gg-c2-66p.XXXXXX); mount_apfs -o nobrowse "/dev/$PB" "$pm" || die 'nu pot monta Preboot Golden.'
fin(){ umount "$pm" 2>/dev/null; rmdir "$pm" 2>/dev/null; }; fail(){ fin; die "$*"; }
cx=$pm/$GROUP/cryptex1/current; [[ -f $cx/os.dmg && -f $cx/os.clone.dmg ]] || fail 'nu găsesc cryptex1/current/os.dmg.'
log "verific os.dmg instalat (~1 min)"; have=$(sha "$cx/os.dmg"); log "os.dmg acum ${have:0:16}"
if [[ $have == "$R6E" ]]; then ST=r6e; else c=$(chk "$cx/os.dmg"); log "conținut os.dmg instalat: rc=$c"; [[ $c == 10 ]] && ST=r6f || fail 'os.dmg instalat nu e nici R6E, nici R6E reparat de gg_jscavx: nu scriu.'; fi
log "stare: $ST"
if (( REV )); then [[ $ST == r6f ]] || { fin; log 'e deja R6E'; log 'GG_C2_66=REVERT'; exit 0; }; SRC=$B; WANT=$R6E
else
  [[ $ST == r6e ]] || { fin; log 'deja reparat'; log 'GG_C2_66=PASS (deja instalat)'; exit 0; }
  SRC=$K/os-r6f.dmg; WANT=$(cat "$K/os-r6f.dmg.sha256" 2>/dev/null); log "verific R6F adus (~1 min)"
  [[ -n $WANT && -f $SRC && $(sha "$SRC") == "$WANT" ]] || fail 'os-r6f.dmg lipsește sau are alt SHA decât construcția.'
  [[ $(chk "$SRC") == 10 ]] || fail 'os-r6f.dmg nu conține etapa JSC-AVX.'; log "R6F ${WANT:0:16} verificat (JSC macOS + iOSSupport, semnături OK)"
fi
st=$(stat -f '%u:%g %Lp' "$cx/os.dmg"); log "scriu os.dmg (în loc, ~3-6 min)"; cat "$SRC" > "$cx/os.dmg" || fail 'scrierea os.dmg (rulează --revert).'
rm -f "$cx/os.clone.dmg"; cp -c "$cx/os.dmg" "$cx/os.clone.dmg" || fail 'clona os.clone.dmg.'
chown "${st% *}" "$cx/os.dmg" "$cx/os.clone.dmg"; chmod "${st#* }" "$cx/os.dmg" "$cx/os.clone.dmg"; sync
[[ $(sha "$cx/os.dmg") == "$WANT" && $(sha "$cx/os.clone.dmg") == "$WANT" ]] || fail 'verificarea perechii (rulează --revert).'
log "Cryptex: os.dmg = os.clone.dmg = ${WANT:0:16} ✓"; fin
(( REV )) && log 'GG_C2_66=REVERT' || log 'GG_C2_66=PASS (repornește în Golden)'
