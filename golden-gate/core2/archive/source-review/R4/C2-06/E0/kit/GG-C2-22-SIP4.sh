#!/bin/bash
# GG-C2-22-SIP4 · CORE2 · rulat din TAHOE pe P5Q cu sudo (--revert pune originalele înapoi). Completare LS-SLICE --apply-root (20:31):
# 4 aplicații Apple doar-arm64 de pe Data Golden au flag-ul SIP „restricted” și nu se pot scrie din Golden pornit:
# XProtect.app, AppleMobileDeviceHelper.app, AppleMobileSync.app, MobileDeviceUpdater.app. Fișierele cu felia x86_64 HAO sunt deja pregătite
# de --apply-root în ~/Developer/GG-LSSLICE/root-stage (plan.tsv: țintă, fișier, sha vechi, sha nou). Din Tahoe, SIP-ul Golden nu se aplică:
# scriu în loc (același inode, flag-ul restricted păstrat), cu rezervă pe Data Golden. Nu atinge volumul System, EFI, Tahoe.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
die(){ echo "OPRIT: $*"; echo GG_C2_22_SIP4=FAIL; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
REV=0; [[ ${1:-} == --revert ]] && REV=1
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
DATA=$(vol "GoldenGate-E-R6 - Data"); [[ -n $DATA ]] || die 'nu găsesc Data Golden.'
C=${DATA%s*}; store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
[[ $(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}') != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
DM=$(diskutil info "$DATA" | awk -F': *' '/Mount Point/{print $2}')
[[ -z $DM ]] && { diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1; DM=$(diskutil info "$DATA" | awk -F': *' '/Mount Point/{print $2}'); }
[[ -d $DM/Users ]] || die 'Data Golden nu se montează (FileVault?).'
ST="$DM/Users/USER/Developer/GG-LSSLICE/root-stage"; BK="$DM/Users/USER/Developer/GG-LSSLICE/rezerva-c2-22"; [[ -s $ST/plan.tsv ]] || die 'lipsește root-stage/plan.tsv.'
mkdir -p "$BK"; n=0
while IFS=$'\t' read -r e f old new; do
  case $e in */XProtect.app/*|*/MobileDevice.framework/*) ;; *) continue;; esac
  t="$DM$e"; [[ -f $t ]] || die "lipsește $e"; have=$(sha "$t"); b="$BK/$(echo "$e" | shasum | cut -c1-12)"
  if (( REV )); then [[ -f $b ]] || continue; [[ $(sha "$b") == "$old" ]] || die "rezerva diferă: $e"; src=$b; want=$old
  else [[ $(sha "$ST/$f") == "$new" ]] || die "fișierul pregătit diferă: $e"; [[ $have == "$old" || $have == "$new" ]] || die "$e s-a schimbat de la pregătire (actualizare XProtect?): nu scriu."
    [[ -f $b ]] || cp -p "$t" "$b"; src=$ST/$f; want=$new; fi
  [[ $have == "$want" ]] && { echo "deja: $e"; n=$((n+1)); continue; }
  cat "$src" > "$t" || die "scrierea $e"; [[ $(sha "$t") == "$want" ]] || die "SHA după scriere: $e"
  echo "scris ($(lipo -archs "$t" 2>/dev/null)) flag=$(stat -f %Sf "$t"): $e"; n=$((n+1))
done < "$ST/plan.tsv"
[[ $n == 4 ]] || die "doar $n din 4 fișiere."
(( REV )) && echo GG_C2_22_SIP4=REVERT || echo GG_C2_22_SIP4=PASS
