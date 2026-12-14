#!/bin/bash
# GG-C2U-11-FAT-P5Q R1 · CORE2 · GG-C2-ISS-089 · rulat pe P5Q cu sudo (prin GG-C2U-11-FAT-IMAC.sh), din Golden sau din Tahoe.
# FAT/MS-DOS și exFAT pe Golden C2N-B prin driverele kernel (msdosfs.kext, exfat.kext), rețeta upstream HAO golden-gate-fat-kext-mount
# (lythka/hao patches/kernel, aceiași octeți ca F-R1 de pe primul Golden, ISS-038). DOAR volumul Data Golden, trei fișiere noi:
#   Library/Preferences/FeatureFlags/Domain/FSKit.plist                                   msdosUseFSKitModule.Enabled = false   b7dc0af3
#   Library/Preferences/FeatureFlags/Domain/DiskArbitration.plist                         FSKitModulesProbe.Enabled   = false   1f75b871
#   Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist DAMountMethod             = kext    10c4befe
# fstab rămâne neatins (NTFS-ul Windows rămâne noauto până la reparația NTFS). Efect la următoarea pornire în Golden.
# Pornit din Golden scrie pe Data viu; pornit din Tahoe montează privat Data Golden (grup 46A23D3D…) și scrie acolo.
# Un fișier care există deja cu alt conținut oprește totul înainte de scriere (se întreabă gg-user). Nu atinge System, Preboot, EFI, Tahoe.
# --revert: scoate cele trei fișiere (doar dacă au încă octeții rețetei) și dosarele create de kit, dacă au rămas goale.
set -u
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); MN=$(echo "${MODE#--}" | tr a-z A-Z); RUNID="$(date +%Y%m%d-%H%M%S)-$$"
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2U_11_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2U_11_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || { [[ -e $1 || -L $1 ]] && echo altceva || echo lipsa; }; }
vinfo(){ diskutil info "$1" 2>/dev/null | awk -F': *' -v k="$2" '$1 ~ ("^ *" k "$") {print $2; exit}'; }
GROUP=00000000-0000-4000-8000-000000000001; DATANAME="GoldenGate-E-R6 - Data"
# cheie|cale pe Data|candidat|fișier în kit
ITEMS="fskit|Library/Preferences/FeatureFlags/Domain/FSKit.plist|b7dc0af3576bef7d8e19f4bfd238b2e11fb2215d69686cebcc189b76f7d6fa1b|FSKit.plist
da|Library/Preferences/FeatureFlags/Domain/DiskArbitration.plist|1f75b871fe6e00ac32d1e269f7e831078dd7993c1e10cc6e9c1370cddca4b947|DiskArbitration.plist
mount|Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist|10c4befe17025b25770cf532d6f56bf0df921346d5e231afb2d4e62c8dfe5082|com.apple.DiskArbitration.diskarbitrationd.plist"
DIRS="Library/Preferences/FeatureFlags Library/Preferences/FeatureFlags/Domain Library/Preferences/SystemConfiguration"   # părinții întâi
DIRS_REV="Library/Preferences/SystemConfiguration Library/Preferences/FeatureFlags/Domain Library/Preferences/FeatureFlags"
NI=$(echo "$ITEMS" | grep -c .); ALLO=$(printf "%${NI}s" | tr ' ' o); ALLN=$(printf "%${NI}s" | tr ' ' n)
MP=""; MOUNTED=0
finish(){ local rc=$?; if [[ $MOUNTED == 1 ]]; then umount "$MP" 2>/dev/null; rmdir "$MP" 2>/dev/null; fi; exit $rc; }
trap finish EXIT

log "=== GG-C2U-11-FAT-P5Q R1 · $MODE · execuție $RUNID · kit $HERE"
log '=== 0. verificări (nicio scriere)'
[[ -f $HERE/KIT.sha256 ]] && ( cd "$HERE" && shasum -a 256 -c KIT.sha256 ) >/dev/null 2>&1 || die 'fișierele kitului nu corespund cu KIT.sha256.'
while IFS='|' read -r k p n f; do [[ $(sha "$HERE/$f") == "$n" ]] || die "kitul: $f nu e fișierul rețetei (${n:0:16})."; done <<< "$ITEMS"
B=$(sw_vers -buildVersion)
if [[ $B == 26B131 ]]; then
  ROOT=/System/Volumes/Data; [[ -n ${GG_SIM_DATA:-} ]] && ROOT=$GG_SIM_DATA
  WHERE="Golden pornit: Data viu"
  for x in msdos exfat; do plutil -p "${GG_SIM_SYS:-}/System/Library/Filesystems/$x.fs/Contents/Info.plist" 2>/dev/null | grep -A3 FSImplementation | grep -q '"kext"' \
    || die "$x.fs nu declară implementarea kext pe acest sistem."; done
else
  DATA=""; for v in $(diskutil apfs list | awk '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) print substr($0,RSTART,RLENGTH)}'); do
    [[ $(vinfo "$v" 'Volume Name') == "$DATANAME" && $(vinfo "$v" 'APFS Volume Group') == "$GROUP" ]] && { [[ -z $DATA ]] || die "mai multe volume Data Golden."; DATA=$v; }; done
  [[ -n $DATA ]] || die "nu găsesc Data Golden (nume „$DATANAME”, grup $GROUP)."
  store=$(diskutil apfs list "${DATA%s*}" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
  if [[ $(vinfo "$DATA" Mounted) == Yes ]]; then diskutil unmount "$DATA" >/dev/null 2>&1 || diskutil unmount force "$DATA" >/dev/null 2>&1
    [[ $(vinfo "$DATA" Mounted) != Yes ]] || die "Data Golden ($DATA) e montat și nu se poate demonta."; log "Data Golden era montat de Tahoe: demontat; se montează privat"; fi
  MP=$(mktemp -d "${GG_SIM_TMP:-/private/var/tmp}/gg-c2u11.XXXXXX"); e=$(mount_apfs -o nobrowse "/dev/$DATA" "$MP" 2>&1) || { rmdir "$MP"; die "mount_apfs Data Golden: ${e:-fără mesaj}"; }
  MOUNTED=1; ROOT=$MP; WHERE="Tahoe $B: Data Golden $DATA montat privat"
fi
[[ -d $ROOT/Library/Preferences && -d $ROOT/Users ]] || die "$ROOT nu arată ca volumul Data Golden."
state(){ local s="" k p n f x; while IFS='|' read -r k p n f; do x=$(sha "$ROOT/$p")
  if [[ $x == lipsa ]]; then s+=o; elif [[ $x == "$n" ]]; then s+=n; else s+='?'; fi; done <<< "$ITEMS"; echo "$s"; }
S=$(state); log "$WHERE · stare: $S   (FSKit DiskArbitration DAMountMethod; o=lipsă, n=fișierul rețetei)"
[[ $S =~ ^[on]+$ ]] || { while IFS='|' read -r k p n f; do x=$(sha "$ROOT/$p"); [[ $x == lipsa || $x == "$n" ]] || log "  există deja cu alt conținut: /$p ($x)"; done <<< "$ITEMS"
  die 'un fișier există deja cu alt conținut: nu scriu nimic (întreabă-l pe gg-user ce e în el).'; }
log 'etapa 0 PASS'
[[ $MODE == --verificare ]] && pass
REC=$ROOT/private/var/db/gg-c2u11   # chitanța stă pe Data Golden: revenirea o găsește oricare ar fi sistemul pornit
if [[ $MODE == --instalare ]]; then
  [[ $S == "$ALLN" ]] && { log 'Data Golden are deja cele trei fișiere ale rețetei'; pass; }
  mkdir -p "$REC" && chmod 700 "$REC" || die "nu pot crea chitanța $REC"
  for d in $DIRS; do [[ -d $ROOT/$d ]] && continue
    grep -qsx "$d" "$REC/dosare-create" || echo "$d" >> "$REC/dosare-create"   # notat înainte: o întrerupere nu lasă dosare nenotate
    mkdir "$ROOT/$d" && chown 0:0 "$ROOT/$d" && chmod 755 "$ROOT/$d" || die "nu pot crea /$d"; log "dosar nou /$d (root:wheel 755)"; done
  while IFS='|' read -r k p n f; do t=$ROOT/$p; [[ $(sha "$t") == "$n" ]] && continue
    cp "$HERE/$f" "$t.ggu11" && chown 0:0 "$t.ggu11" && chmod 644 "$t.ggu11" && [[ $(sha "$t.ggu11") == "$n" ]] && mv -f "$t.ggu11" "$t" \
      || { rm -f "$t.ggu11"; die "scrierea $k (reluare sigură)."; }
    log "$k ${n:0:16} ✓ ($(stat -f '%u:%g %Lp' "$t"))"; done <<< "$ITEMS"
  sync; S=$(state); [[ $S == "$ALLN" ]] || die "citirea înapoi: $S."
  log 'cele trei fișiere sunt pe Data Golden; efect la următoarea pornire în Golden'; pass
else
  while IFS='|' read -r k p n f; do t=$ROOT/$p; [[ -e $t ]] || continue; rm -f "$t" && [[ ! -e $t ]] || die "scoaterea $k."; log "$k scos ✓"; done <<< "$ITEMS"
  if [[ -f $REC/dosare-create ]]; then for d in $DIRS_REV; do
      grep -qx "$d" "$REC/dosare-create" && rmdir "$ROOT/$d" 2>/dev/null && log "dosarul /$d (creat de kit) scos"; done; fi
  [[ -e $REC ]] && rm -rf "$REC" && log "chitanța /private/var/db/gg-c2u11 scoasă"
  S=$(state); [[ $S == "$ALLO" ]] || die "citirea înapoi: $S."; log 'Data Golden e înapoi fără rețetă; efect la următoarea pornire în Golden'; pass
fi
