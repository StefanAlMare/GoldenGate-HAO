#!/bin/bash
# GG-C2N-04-KIT R4 (corecțiile GG-C2N-R290, R292 și R293: fără eject) · CORE2 · pe iMac (sudo bash): kitul de instalare C2N-B pentru P5Q + calificarea pe un disc virtual
#   0. preflight: intrări fixate (SHA), nicio imagine atașată, spațiu fizic și buget de vârf (~80 GB, rezervă 15 GB)
#   1. verificarea imaginii GG-C2N-B.img (doar citire): snapshot 790E855F, straturile HAO, dyld, WindowServer,
#      colecția Boot 867dfa5e, Cryptex be2d21b2; manifestul instalat (SHA + proprietari, permisiuni, flaguri)
#   2. GG-C2N-B.dmg (ULFO, asr imagescan, SHA-256)
#   3. kitul: GG-C2N-05-P5Q.sh, GG-C2N-05-P5Q-IMAC.sh, GG-C2N-05-CONTRACT.md, conf, manifeste, KIT.sha256
#   4. controale negative (toate trebuie să se oprească ÎNAINTE de orice scriere): destinație greșită, kit alterat,
#      dependență lipsă, spațiu insuficient
#   5. repetiția pe un disc virtual de 64 GB (aranjament P5Q): verificare -> copie -> copie independentă ->
#      instalare (asr) -> revenire -> reatașare: containerul vechi și martorul înapoi, SHA egal
#   6. bonul kitului; discul virtual și copiile temporare se șterg (doar ale acestui script)
# R290: coduri de ieșire verificate la fiecare comandă și pipeline (pipefail; markerul PASS nu ajunge singur);
#   operațiile distructive doar pe discul virtual creat aici, volumele găsite doar pe acel disc (verificat);
#   verificarea integrală a imaginii; exemplarul virtual 2 al repetiției ≠ backup-ul fizic independent R271.
# Nu atinge P5Q, E0, C2N-A sau GG-C2N-B.img (doar citită).
set -u -o pipefail
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
G=/Users/gg/Desktop/Golden; N=$G/GG-CORE2/C2N; K=$N/kit; S=$N/kit-src
IMG=$N/GG-C2N-B.img; IMG_SIZE=51539607552
SNAP_UUID=00000000-0000-4000-8000-000000000004; SNAP_NAME=com.apple.bless.00000000-0000-4000-8000-000000000005
GROUP=00000000-0000-4000-8000-000000000002; SYSNAME=GoldenGate-E-R6
CX_SHA=be2d21b2c12f1e9d98e454a8855ea46013a00e3481cfdd49846a31517e2d513e; CX_SIZE=14772338688
BOOTKC_SHA=867dfa5e886570b70289801544e78e0fd2f0a94d57583acd86c337e1f3479e18; DARWIN='Darwin Kernel Version 27.2.0'
R271_GROUP=00000000-0000-4000-8000-000000000006; R271_SNAP=com.apple.bless.00000000-0000-4000-8000-000000000007; R271_PSIZE=245989638144
# R292: imaginea de transfer făcută și verificată la rularea kit-20261213-001840 se refolosește doar dacă SHA-urile coincid
IMG_PIN=81693276b46ced807f28b777bf76fcde6ae27fab85daef0e56fbe0609679c1aa
DMG_PIN=ad90f2de21d0f188d123238bc50680609703d001139eace6e4876d8321b0b015; DMG_PIN_SIZE=22515529682
P5Q_SHA=c8f28c47d3aab6602a0b8ff954150efc754331093b5c9fd44caab3afe801d6da; IMAC_SHA=4b2780ac6c091a22f5bd4834cad15aef36804dcdd2dddfa0c8dbc7dcbd398de0; CONTRACT_SHA=8c041e46d3fd2e082f0b212bb0c025178ed9f9db8227089cfbde19ede1dae953
PINS='73547f150aef8ac6a55bf9c4dc62317344889373e8b9f469c3f7589f64ee4460 usr/lib/hao/libGGKeplerFramebuffer.dylib
0528f93b3ad5b713917fc6ae31c59d6e6aba54a1bf05d32c500040f93dfe4a49 usr/lib/hao/libmetal-framebuffer.dylib
cfb7284d2501bfd4e50bb809a0f2a489c9480ec633b2e4918784b74c59cae16c usr/lib/hao/libGGMetalABIIngress.dylib
29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6 usr/lib/hao/libhao_identity.dylib
feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2 usr/lib/hao/libhao.dylib
0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4 usr/lib/hao/libhao_swift_compat.dylib
95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d usr/lib/dss_shim.dylib
d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb usr/libexec/hao
867dfa5e886570b70289801544e78e0fd2f0a94d57583acd86c337e1f3479e18 System/Library/KernelCollections/BootKernelExtensions.kc'
ASM=$N/rapoarte/asamblare-20261212-210751   # recepția GG-C2N-03 (referința completă a snapshotului)
META_REF=$ASM/meta-C2N-B.txt.gz; META_REF_SHA=82494c34192713c11526e60b2d97f1a68cafae92072f9e3c671435deccc9aa32
CXO_REF=$ASM/cryptex1-alte-dupa.txt; CXO_REF_SHA=b66cecc7daebb4758ff0c7e8b495b8f3d321e5b02972ddd6c66eaac5ac0f1483
DATA_PINS='577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36 Library/Application Support/hao/definitions/26B131-4.haodefs
9052a4818db58c50b4a8cfde9baa1975bc732836a3c1ad3c88d4d22ebd3107fb private/etc/fstab'
KCDIR=System/Library/KernelCollections
WSREL=System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
stamp=$(date +%Y%m%d-%H%M%S); R=$N/rapoarte/kit-$stamp
TM=$(mktemp -d /private/var/tmp/gg-c2n04.XXXXXX)
WHOLE=""; SD=""; SD2=""; NEGD=""; RS=$TM/sintetic
ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*" | tee -a "$R/log.txt"; }
die() { log "OPRIT: $*"; cleanup; echo 'GG_C2N_04=FAIL' | tee -a "$R/log.txt"; exit 1; }
cleanup() {
  for d in $SD $SD2 $NEGD; do [[ -n $d ]] && hdiutil detach "$d" -force >/dev/null 2>&1; done
  [[ -n $WHOLE ]] && hdiutil detach "$WHOLE" -force >/dev/null 2>&1
  rm -rf "${TM:?}"
}
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash GG-C2N-04-KIT.command'; exit 1; }
mkdir -p "$R" || exit 1
trap 'die "întrerupt"' INT TERM
sha() { shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
pl() { plutil -extract "$2" raw -o - "$1" 2>/dev/null; }
role() { diskutil apfs list "$C" | awk -v R="($1)" '/Volume Disk \(Role\)/{ if ($NF==R) {print $(NF-1)} }' | head -1; }
meta_tree() { ( cd "$1" && find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | xargs -0 stat -f '%N|%HT|%z|%Mp%Lp|%u:%g|%Sf' 2>/dev/null | sed -E 's/compressed,?//; s/,$//' | sort ) > "$2"; }
vol_on() {  # DISC NUME -> volumul NUME care stă fizic pe DISC (exact unul), altfel nimic
  local d n=0 res="" ps pw
  for d in $(diskutil list | awk -v N="$2" '{for(i=1;i<=NF;i++) if($i==N){print $NF; break}}'); do
    [[ $d =~ ^disk[0-9]+s[0-9]+$ ]] || continue
    diskutil info -plist "$d" > "$TM/vo.plist" 2>/dev/null || continue
    [[ $(pl "$TM/vo.plist" VolumeName) == "$2" ]] || continue
    ps=$(pl "$TM/vo.plist" APFSPhysicalStores.0.APFSPhysicalStore)
    if [[ -n $ps ]]; then diskutil info -plist "$ps" > "$TM/vo2.plist" 2>/dev/null || continue; pw=$(pl "$TM/vo2.plist" ParentWholeDisk)
    else pw=$(pl "$TM/vo.plist" ParentWholeDisk); fi
    [[ $pw == "$1" ]] && { res=$d; n=$((n+1)); }
  done
  [[ $n == 1 ]] && echo "$res"
}
attach_own() {  # IMAGINE [opțiuni] -> discul întreg, doar dacă e virtual
  local img=$1 d; shift
  local out; out=$(hdiutil attach "$@" "$img") || return 1
  d=$(printf '%s\n' "$out" | awk 'NR==1{sub("/dev/","",$1); print $1}')
  [[ $d =~ ^disk[0-9]+$ ]] || return 1
  diskutil info -plist "$d" > "$TM/ao.plist" 2>/dev/null && [[ $(pl "$TM/ao.plist" VirtualOrPhysical) == Virtual ]] || { hdiutil detach "$d" -force >/dev/null 2>&1; return 1; }
  echo "$d"
}
freeb() { echo $(( $(df -k "$1" | awk 'NR==2{print $4}') * 1024 )); }
gib() { echo $(( $1 / 1073741824 )); }

log "=== GG-C2N-04-KIT · iMac $(sw_vers -productVersion) $(sw_vers -buildVersion) · raport $R ==="
rootto() {  # VOL -> UUID|nume|RootTo ; diskutil cere volumul montat: îl montez doar-citire, temporar (ca în C2N-01/03 și P5Q)
  local mp ours=0
  mp=$(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  diskutil apfs listSnapshots -plist "$1" > "$TM/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && diskutil unmount "$1" >/dev/null 2>&1
  plutil -p "$TM/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}

# ---------------------------------------------------------------- 0 preflight
log '--- [0] preflight ---'
[[ -f $IMG && $(stat -f %z "$IMG") == "$IMG_SIZE" ]] || die 'GG-C2N-B.img lipsește sau are altă mărime.'
hdiutil info > "$TM/hi.txt" || die 'hdiutil info a eșuat.'
grep -qF "$IMG" "$TM/hi.txt" && die 'GG-C2N-B.img este atașată; detașeaz-o întâi.'
for f in GG-C2N-05-P5Q.sh:$P5Q_SHA GG-C2N-05-P5Q-IMAC.sh:$IMAC_SHA GG-C2N-05-CONTRACT.md:$CONTRACT_SHA; do
  [[ $(sha "$S/${f%%:*}") == "${f#*:}" ]] || die "$S/${f%%:*} lipsește sau diferă de versiunea simulată."
done
log 'scripturile kitului = versiunile simulate ✓'
# R292: accesul brut la discuri (repetiția îl folosește pe discul virtual) se verifică înainte de orice lucru lung
IW=$(diskutil info -plist / > "$TM/r.plist"; d=$(pl "$TM/r.plist" APFSPhysicalStores.0.APFSPhysicalStore); diskutil info -plist "$d" > "$TM/r2.plist"; pl "$TM/r2.plist" ParentWholeDisk)
[[ $IW =~ ^disk[0-9]+$ ]] || die 'nu pot identifica discul iMac-ului.'
dd if="/dev/r$IW" of=/dev/null bs=4096 count=1 2> "$TM/raw.err" || { cat "$TM/raw.err"
  grep -q 'Operation not permitted' "$TM/raw.err" && die 'macOS refuză accesul brut la discuri pentru Terminal. Configurări sistem > Confidențialitate și securitate > Acces complet la disc: activează Terminal, închide Terminal complet (Cmd+Q), redeschide-l și rulează din nou. Nimic atins.'
  die 'citirea brută de test a eșuat. Nimic atins.'; }
log "acces brut la discuri (citire de test, 4 KiB din /dev/r$IW): permis ✓"
REUSE=0
if [[ -e $K ]]; then
  [[ -f $K/GG-C2N-B.dmg && $(stat -f %z "$K/GG-C2N-B.dmg") == "$DMG_PIN_SIZE" ]] || die "$K există, dar fără imaginea de transfer cunoscută. Nu îl suprascriu; spune-i lui Claude."
  REUSE=1; mkdir -p "$R/kit-anterior" && for f in "$K"/*; do [[ $f == */GG-C2N-B.dmg ]] || cp -p "$f" "$R/kit-anterior/" || die 'păstrarea kitului anterior.'; done
  log "kitul anterior există: fișierele mici păstrate în $R/kit-anterior; imaginea de transfer se refolosește după verificarea SHA-256"
fi
FREE=$(freeb "$N"); PEAK=$(( (1 - REUSE) * 23000000000 + 69000000000 + 2000000000 )); NEED=$(( PEAK + 16106127360 ))
log "spațiu: $(gib "$FREE") GiB liberi · vârf estimat $(gib "$PEAK") GiB (dmg ~21 GB + disc virtual ≤64 GB + ~5 GB copii/clone) + rezervă 15 GiB"
(( FREE >= NEED )) || die "spațiu insuficient: trebuie $(gib "$NEED") GiB. Nu am șters nimic."

# ---------------------------------------------------------------- 1 verificarea imaginii
log '--- [1] GG-C2N-B.img, doar citire ---'
for f in "$META_REF:$META_REF_SHA" "$CXO_REF:$CXO_REF_SHA"; do [[ $(sha "${f%%:*}") == "${f#*:}" ]] || die "referința GG-C2N-03 ${f%%:*} lipsește sau diferă."; done
log 'SHA-256 brut al întregii imagini (51,5 GB, ~5 min)...'
IMG_SHA=$(shasum -a 256 "$IMG" | awk '{print $1}') && [[ ${#IMG_SHA} == 64 ]] || die 'nu pot citi integral imaginea.'
log "GG-C2N-B.img SHA-256 $IMG_SHA"
[[ $IMG_SHA == "$IMG_PIN" ]] && log 'imaginea C2N-B = cea din rularea 001840 (nemodificată, doar citire) ✓' || { (( REUSE )) && die 'imaginea C2N-B diferă de rularea anterioară: nu refolosesc imaginea de transfer.'; }
att=$(hdiutil attach -readonly -nomount -noverify -noautofsck "$IMG") || die 'nu pot atașa imaginea.'
WHOLE=$(echo "$att" | awk '$2=="GUID_partition_scheme"{sub("/dev/","",$1); print $1; exit}')
C=$(diskutil info -plist "${WHOLE}s2" > "$TM/i.plist"; pl "$TM/i.plist" APFSContainerReference)
[[ -n $C ]] || die 'containerul imaginii lipsește.'
SYS=$(role System); PB=$(role Preboot); DATA=$(role Data); REC=$(role Recovery)
[[ -n $SYS && -n $PB && -n $DATA && -n $REC ]] || die "rolurile containerului incomplete (System=$SYS Preboot=$PB Data=$DATA Recovery=$REC)."
diskutil info -plist "$DATA" > "$TM/d.plist" || die 'nu citesc volumul Data.'
[[ $(pl "$TM/d.plist" APFSVolumeGroupID) == "$GROUP" ]] || die 'volumul Data nu este din grupul C2N-B.'
diskutil info -plist "$SYS" > "$TM/s.plist"
[[ $(pl "$TM/s.plist" VolumeName) == "$SYSNAME" && $(pl "$TM/s.plist" APFSVolumeGroupID) == "$GROUP" ]] || die 'volumul System nu este cel C2N-B.'
rootto "$SYS" > "$TM/snaps.txt"
grep -q "^$SNAP_UUID|$SNAP_NAME|true$" "$TM/snaps.txt" || die "snapshotul de pornire $SNAP_UUID ($SNAP_NAME, RootTo) lipsește; găsite: $(tr '\n' ' ' < "$TM/snaps.txt")"
log "snapshotul de pornire $SNAP_UUID (RootTo) ✓"
m=$TM/snap; mkdir -p "$m"
mount_apfs -o rdonly,nobrowse -s "$SNAP_NAME" "/dev/$SYS" "$m" || die 'nu pot monta snapshotul C2N-B.'
while read -r want p; do [[ $(sha "$m/$p") == "$want" ]] || { umount "$m"; die "$p nu este cel din C2N-B."; }; done <<< "$PINS"
dy=$(sha "$m/usr/lib/dyld"); ws=$(sha "$m/$WSREL")
[[ ${dy:0:8} == 2fc4e0d5 && ${ws:0:8} == 2914fa4b ]] || { umount "$m"; die "dyld ${dy:0:8} / WindowServer ${ws:0:8} nu sunt cele Build E."; }
dv=$(LC_ALL=C grep -a -o -m1 'Darwin Kernel Version [0-9.]*' "$m/System/Library/KernelCollections/BootKernelExtensions.kc" | head -1)
[[ $dv == "$DARWIN" ]] || { umount "$m"; die "kernel $dv, nu $DARWIN."; }
SKC=$(sha "$m/$KCDIR/SystemKernelExtensions.kc"); [[ ${#SKC} == 64 ]] || { umount "$m"; die 'colecția System lipsește.'; }
log "straturile HAO, dss_shim, libexec/hao, dyld 2fc4e0d5, WindowServer 2914fa4b, colecția Boot 867dfa5e, Darwin 27.2.0 ✓ · colecția System ${SKC:0:16}…"
log 'inventarul complet al volumului System (tip, mărime, mod, proprietar, flaguri) față de recepția GG-C2N-03...'
meta_tree "$m" "$TM/meta.now"; [[ -s $TM/meta.now ]] || { umount "$m"; die 'inventarul System a eșuat.'; }   # dovada = comparația completă de mai jos
gunzip -c "$META_REF" | sort > "$TM/meta.ref" || { umount "$m"; die 'nu pot citi referința.'; }
cmp -s "$TM/meta.ref" "$TM/meta.now" || { diff "$TM/meta.ref" "$TM/meta.now" | head -8 | tee -a "$R/log.txt"; umount "$m"; die 'snapshotul diferă de recepția GG-C2N-03.'; }
log "System: $(grep -c . "$TM/meta.now") intrări identice cu recepția GG-C2N-03 ✓"
mkdir -p "$TM/kit"
LIST="usr/lib/dss_shim.dylib usr/libexec/hao usr/lib/dyld $WSREL $KCDIR/BootKernelExtensions.kc $KCDIR/SystemKernelExtensions.kc"
( cd "$m" && { find usr/lib/hao -type f; printf '%s\n' $LIST; } | sort | while read -r f; do shasum -a 256 "./$f" || exit 1; done ) > "$TM/kit/GG-C2N-B.system-files.sha256" || { umount "$m"; die 'manifestul SHA-256 a eșuat.'; }
( cd "$m" && { find usr/lib/hao; printf '%s\n' $LIST $KCDIR; } | sort | while read -r f; do x=$(stat -f '%Lp|%u:%g|%Sf' "$f") || exit 1; echo "$f|$x"; done ) > "$TM/kit/GG-C2N-B.installed-meta.txt" || { umount "$m"; die 'manifestul metadatelor a eșuat.'; }
umount "$m" || die 'nu pot demonta snapshotul.'
log "manifestul instalat: $(grep -c . "$TM/kit/GG-C2N-B.system-files.sha256") fișiere cu SHA-256, $(grep -c . "$TM/kit/GG-C2N-B.installed-meta.txt") intrări cu proprietar/permisiuni/flaguri"
grep -Ev '\|(755|644)\|0:0\|' "$TM/kit/GG-C2N-B.installed-meta.txt" | sed 's/^/    metadate neobișnuite (informativ): /' | tee -a "$R/log.txt"
dm=$TM/data; mkdir -p "$dm"; mount_apfs -o rdonly,nobrowse "/dev/$DATA" "$dm" || die 'nu pot monta Data.'
while read -r want p; do [[ $(sha "$dm/$p") == "$want" ]] || { umount "$dm"; die "Data: $p diferă de C2N-B."; }; done <<< "$DATA_PINS"
umount "$dm" || die 'nu pot demonta Data.'; log 'Data: grup 6EE3990C, definițiile HAO și fstab = C2N-B ✓'
pm=$TM/pb; mkdir -p "$pm"; mount_apfs -o rdonly,nobrowse "/dev/$PB" "$pm" || die 'nu pot monta Preboot.'
cx=$pm/$GROUP/cryptex1/current
for f in os.dmg os.clone.dmg; do
  [[ $(stat -f %z "$cx/$f") == "$CX_SIZE" && $(sha "$cx/$f") == "$CX_SHA" ]] || { umount "$pm"; die "Cryptex $f nu este be2d21b2."; }
done
( cd "$cx" && for f in $(ls -A | grep -v -x -e os.dmg -e os.clone.dmg); do [[ -f $f ]] && echo "$(sha "$f")  $f" || echo "dir  $f"; done ) > "$TM/cxo.txt" || { umount "$pm"; die 'inventarul cryptex1.'; }
cmp -s "$CXO_REF" "$TM/cxo.txt" || { umount "$pm"; die 'celelalte fișiere din cryptex1/current diferă de recepția GG-C2N-03.'; }
ls "$pm/$GROUP/System/Library/CoreServices/boot.efi" >/dev/null 2>&1 || { umount "$pm"; die 'boot.efi lipsă în Preboot.'; }
umount "$pm" || die 'nu pot demonta Preboot.'; log 'Preboot: perechea Cryptex os.dmg = os.clone.dmg = be2d21b2, restul cryptex1 = recepția, boot.efi ✓ · Recovery prezent ✓'
hdiutil detach "$WHOLE" >/dev/null || die 'nu pot detașa imaginea.'; WHOLE=""

# ---------------------------------------------------------------- 2 imaginea de transfer
if (( REUSE )); then
  log '--- [2] GG-C2N-B.dmg: refolosită (verific SHA-256 integral) ---'
  DMG=$K/GG-C2N-B.dmg; DSHA=$(sha "$DMG")
  [[ $DSHA == "$DMG_PIN" ]] || die "imaginea de transfer din kit are SHA-256 ${DSHA:-necitit}, nu $DMG_PIN. Nu o folosesc."
  asr info --source "$DMG" > "$R/asr-info.txt" 2>&1 || die 'asr info a eșuat.'
else
  log '--- [2] GG-C2N-B.dmg (ULFO, ~10 min) ---'
  DMG=$TM/kit/GG-C2N-B.dmg
  hdiutil convert "$IMG" -format ULFO -o "$DMG" > "$R/convert.log" 2>&1 || { tail -3 "$R/convert.log"; die 'conversia a eșuat.'; }
  asr imagescan --source "$DMG" > "$R/imagescan.log" 2>&1 || { tail -3 "$R/imagescan.log"; die 'asr imagescan a eșuat.'; }
  asr info --source "$DMG" > "$R/asr-info.txt" 2>&1 || die 'asr info a eșuat.'
  DSHA=$(sha "$DMG"); [[ ${#DSHA} == 64 ]] || die 'SHA-256 GG-C2N-B.dmg.'
fi
echo "$DSHA  GG-C2N-B.dmg" > "$TM/kit/GG-C2N-B.dmg.sha256" || die 'GG-C2N-B.dmg.sha256.'
log "GG-C2N-B.dmg: $(stat -f %z "$DMG") B · SHA-256 $DSHA"

# ---------------------------------------------------------------- 3 kitul
log '--- [3] kitul ---'
cp "$S/GG-C2N-05-P5Q.sh" "$S/GG-C2N-05-P5Q-IMAC.sh" "$S/GG-C2N-05-CONTRACT.md" "$TM/kit/" || die 'copierea scripturilor.'
cat > "$TM/kit/GG-C2N-B.conf" <<EOF
DMG_NAME=GG-C2N-B.dmg
DMG_SHA=$DSHA
SRCVOL=$SYSNAME
SRCSNAP=$SNAP_NAME
CX_SIZE=$CX_SIZE
CX_SHA=$CX_SHA
BOOTKC_SHA=$BOOTKC_SHA
DARWIN='$DARWIN'
IMG_SHA=$IMG_SHA
SYSKC_SHA=$SKC
R271_GROUP=$R271_GROUP
R271_SNAP=$R271_SNAP
R271_PSIZE=$R271_PSIZE
EOF
( cd "$TM/kit" && shasum -a 256 GG-C2N-05-P5Q.sh GG-C2N-05-P5Q-IMAC.sh GG-C2N-05-CONTRACT.md GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256 > KIT.sha256 ) || die 'KIT.sha256.'
mkdir -p "$K" && mv "$TM/kit/"* "$K/" || die "nu pot crea $K."
log "kit: $K ($(ls "$K" | wc -l | tr -d ' ') fișiere)"
P5Q="bash $K/GG-C2N-05-P5Q.sh"

# ---------------------------------------------------------------- disc virtual
mkdisk() {  # NUME MĂRIME -> SD ; aranjament P5Q: EFI, Tahoe-sim, Win-sim, GGOLD-R271 (APFS), Linux-sim
  hdiutil create -size "$2" -type SPARSE -layout NONE "$TM/$1" >/dev/null || die "discul virtual $1."
  SD=$(attach_own "$TM/$1.sparseimage" -nomount) || die "discul virtual $1 nu s-a atașat ca disc virtual."
  diskutil partitionDisk "$SD" GPT APFS RTAHOE 3g MS-DOS RWIN 1g APFS GGOLD-R271 53g MS-DOS RLNX R > "$R/sintetic-$1.log" 2>&1 || die "partiționarea $1."
}
vmp() { diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}'; }
neg() {  # NUME AȘTEPTAT(regex în ieșire) -- comanda...
  local name=$1 want=$2; shift 2
  "$@" > "$R/neg-$name.txt" 2>&1; local rc=$?
  if [[ $rc != 0 ]] && grep -Eq "$want" "$R/neg-$name.txt" && ! grep -Eq '=== (SCRIERE|CITIRE)' "$R/neg-$name.txt"; then
    log "  negativ $name: oprit înainte de scriere ✓ ($(grep -m1 'OPRIT' "$R/neg-$name.txt" | sed 's/.*OPRIT: //' | cut -c1-110))"
  else log "  negativ $name: NU s-a oprit cum trebuia (rc=$rc) ✗"; NEGFAIL=1; fi
}

# ---------------------------------------------------------------- 4 controale negative
log '--- [4] controale negative ---'
NEGFAIL=0
mkdisk sintetic 64g
# EFI-ul discului virtual primește un fișier martor, ca verificarea EFI să fie efectivă (montare doar-citire + SHA-256)
ev=$(vol_on "$SD" EFI); [[ -n $ev ]] || die "partiția EFI a discului virtual $SD lipsește."
diskutil mount -mountOptions nobrowse "$ev" >/dev/null 2>&1 || die 'nu pot monta EFI-ul discului virtual.'
em=$(vmp "$ev"); [[ -n $em ]] && mkdir -p "$em/EFI/OC" && echo "martor EFI-sim $stamp" > "$em/EFI/OC/gg-martor.txt" || die 'martorul EFI-sim.'
diskutil unmount "$ev" >/dev/null 2>&1 || die 'nu pot demonta EFI-ul discului virtual.'
mp=$(vmp "$(vol_on "$SD" GGOLD-R271)"); [[ -n $mp ]] || die "GGOLD-R271 nu e montat pe discul virtual $SD."
echo "martor R271-sim $stamp" > "$mp/gg-martor.txt" || die 'martorul R271-sim.'
for v in RTAHOE RWIN RLNX; do mp=$(vmp "$(vol_on "$SD" "$v")"); [[ -n $mp ]] || die "$v nu e pe $SD."; echo "martor $v $stamp" > "$mp/gg-martor.txt" || die "martorul $v."; done
CPV=$TM/copie; mkdir -p "$CPV"
# destinație greșită: un disc fizic (discul iMac-ului) în loc de discul virtual; scriptul îl refuză la prima verificare,
# înainte de orice citire sau operație pe disc (control doar-citire)
neg destinatie-fizica 'nu este un disc-imagine' env GG_SIM_DISK="$IW" GG_SIM_COPIE="$TM/negc1" $P5Q --verificare
# destinație greșită: disc virtual fără R271
hdiutil create -size 2g -type SPARSE -layout GPTSPUD -fs APFS -volname ALTCEVA "$TM/neg" >/dev/null || die 'discul negativ.'
NEGD=$(attach_own "$TM/neg.sparseimage" -nomount) || die 'discul negativ nu s-a atașat ca disc virtual.'
neg destinatie-fara-r271 'găsesc 0 containere' env GG_SIM_DISK="$NEGD" GG_SIM_COPIE="$TM/negc2" $P5Q --verificare
hdiutil detach "$NEGD" -force >/dev/null 2>&1; NEGD=""
# kit alterat: copie a kitului (clonă APFS) cu un octet schimbat în imagine, apoi în conf
KA=$TM/kit-alterat; mkdir -p "$KA" && cp -c "$K"/* "$KA/" || die 'copia kitului pentru negative.'
printf 'X' | dd of="$KA/GG-C2N-B.dmg" bs=1 seek=$(( $(stat -f %z "$KA/GG-C2N-B.dmg") - 4096 )) conv=notrunc 2>/dev/null || die 'alterarea de test.'
neg kit-imagine-alterata 'transfer corupt' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc3" bash "$KA/GG-C2N-05-P5Q.sh" --verificare
cp -c "$K/GG-C2N-B.dmg" "$KA/GG-C2N-B.dmg" && echo 'R271_PSIZE=1' >> "$KA/GG-C2N-B.conf" || die 'pregătirea negativului conf.'
neg kit-conf-alterat 'nu corespund cu KIT.sha256' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc4" bash "$KA/GG-C2N-05-P5Q.sh" --verificare
# R292: conf cu o cheie străină și KIT.sha256 refăcut: cititorul declarativ refuză (conf nu se execută)
cp "$K/GG-C2N-B.conf" "$KA/" && echo 'PATH=/tmp/gg-x' >> "$KA/GG-C2N-B.conf" && ( cd "$KA" && shasum -a 256 GG-C2N-05-P5Q.sh GG-C2N-05-P5Q-IMAC.sh GG-C2N-05-CONTRACT.md GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256 > KIT.sha256 ) || die 'pregătirea negativului conf declarativ.'
neg conf-cheie-nepermisa 'cheie nepermisă: PATH' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc8" bash "$KA/GG-C2N-05-P5Q.sh" --verificare
cp "$K/KIT.sha256" "$KA/" || die 'refacerea kitului alterat.'
# R292: o a doua execuție cât timp prima ține blocarea
env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc9" $P5Q --verificare > "$R/neg-pregatire9.txt" 2>&1 || die 'pregătirea negativului de concurență.'
T9=$(grep -o 'TOKEN=[0-9a-f]*' "$R/neg-pregatire9.txt" | cut -d= -f2)
sleep 600 & SP=$!; mkdir "$TM/negc9/stare/blocare" && echo "$SP|alta|--copie" > "$TM/negc9/stare/blocare/pid" || die 'blocarea de test.'
neg executie-concurenta 'altă execuție GG-C2N-05 rulează deja' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc9" $P5Q --copie "$T9"
kill "$SP" 2>/dev/null; wait "$SP" 2>/dev/null
# dependență lipsă: manifestul instalat lipsă; apoi instalare fără copie
cp "$K/GG-C2N-B.conf" "$KA/" && rm -f "$KA/GG-C2N-B.installed-meta.txt" || die 'pregătirea negativului manifest.'
neg dependenta-manifest 'kitul e incomplet' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc5" bash "$KA/GG-C2N-05-P5Q.sh" --verificare
env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc6" $P5Q --verificare > "$R/neg-pregatire6.txt" 2>&1
T6=$(grep -o 'TOKEN=[0-9a-f]*' "$R/neg-pregatire6.txt" | cut -d= -f2)
neg dependenta-fara-copie 'nu există o copie R271 verificată' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc6" $P5Q --instalare "$T6"
neg token-gresit 'TOKEN lipsă sau diferit' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/negc6" $P5Q --copie 000000000000
# spațiu insuficient: copia pe un volum de 1 GB
hdiutil create -size 1g -type SPARSE -layout GPTSPUD -fs APFS -volname MIC "$TM/mic" >/dev/null || die 'volumul mic.'
NEGD=$(attach_own "$TM/mic.sparseimage" -nobrowse -mountpoint "$TM/micv") || die 'volumul mic nu s-a atașat ca disc virtual.'
mkdir -p "$TM/micv/c" || die 'volumul mic.'
env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/micv/c/copie" $P5Q --verificare > "$R/neg-pregatire7.txt" 2>&1
T7=$(grep -o 'TOKEN=[0-9a-f]*' "$R/neg-pregatire7.txt" | cut -d= -f2)
grep -q 'locul pentru copie NU ajunge' "$R/neg-pregatire7.txt" || { log '  negativ spatiu: verificarea nu a semnalat lipsa locului ✗'; NEGFAIL=1; }
neg spatiu-insuficient 'locul pentru copie nu ajungea' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$TM/micv/c/copie" $P5Q --copie "$T7"
hdiutil detach "$NEGD" -force >/dev/null 2>&1; NEGD=""; rm -rf "$KA"
[[ $(cat "$(vmp "$(vol_on "$SD" GGOLD-R271)")/gg-martor.txt" 2>/dev/null) == "martor R271-sim $stamp" ]] && log '  după negative: containerul R271-sim neatins, martor prezent ✓' || { log '  după negative: martorul R271-sim lipsește ✗'; NEGFAIL=1; }
[[ $NEGFAIL == 0 ]] || die 'un control negativ nu s-a comportat corect (vezi neg-*.txt).'

# ---------------------------------------------------------------- 5 repetiția
log '--- [5] repetiția: verificare -> copie -> copie independentă -> instalare -> revenire ---'
run() {  # MOD [TOKEN] ; cod de ieșire al scriptului (pipefail) ȘI markerul PASS al acestei etape
  local m=${1#--} M rc; M=$(echo "$m" | tr a-z A-Z)
  env GG_SIM_DISK="$SD" GG_SIM_COPIE="$CPV" $P5Q "$@" 2>&1 | sed 's/^/  [repetiție] /' | tee "$R/rep-$m.txt" | tee -a "$R/repetitie.txt"
  rc=$?; [[ $rc == 0 ]] && grep -q "GG_C2N_05_$M=PASS" "$R/rep-$m.txt" || die "repetiție: $m (rc=$rc)."
}
run --verificare; TOK=$(grep -o 'TOKEN=[0-9a-f]*' "$R/rep-verificare.txt" | tail -1 | cut -d= -f2); [[ ${#TOK} == 12 ]] || die 'repetiție: TOKEN.'
run --copie "$TOK"
IFS='|' read -r PS RAW GZS GZB _ < "$CPV/stare/copie.ok"
IND=$TM/exemplar-virtual-2; mkdir -p "$IND" && cp "$CPV/R271-partitie.raw.gz" "$IND/" || die 'repetiție: exemplarul virtual 2.'
x=$(gunzip -c "$IND/R271-partitie.raw.gz" | shasum -a 256 | awk '{print $1}') || die 'repetiție: decomprimarea exemplarului 2.'
[[ $(sha "$IND/R271-partitie.raw.gz") == "$GZS" && $x == "$RAW" ]] || die 'repetiție: exemplarul virtual 2 nu corespunde.'
printf '%s|%s|%s\n' "$GZS" "$RAW" "repetiție:$IND" > "$CPV/independenta.ok" || die 'repetiție: atestarea.'
log '  al doilea exemplar VIRTUAL (doar repetiție, verificat gz + brut) ✓; NU ține loc de backup-ul fizic independent R271'
run --instalare "$TOK"
# R292: recuperarea din exemplarul independent: exemplarul local corupt, apoi lipsă -> revenirea refuză înainte de scriere;
# exemplarul independent restituit și verificat -> revenirea reușește
LG=$CPV/R271-partitie.raw.gz
printf 'Z' | dd of="$LG" bs=1 seek=$(( $(stat -f %z "$LG") / 2 )) conv=notrunc 2>/dev/null || die 'coruperea de test.'
neg revenire-local-corupt 'copia nu mai corespunde' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$CPV" $P5Q --revenire "$TOK"
mv "$LG" "$TM/local-corupt.gz" || die 'punerea deoparte a exemplarului corupt.'
neg revenire-local-lipsa 'copia locală .* lipsește' env GG_SIM_DISK="$SD" GG_SIM_COPIE="$CPV" $P5Q --revenire "$TOK"
[[ $NEGFAIL == 0 ]] || die 'revenirea nu s-a oprit cum trebuia la exemplarul local corupt sau lipsă.'
cp "$IND/R271-partitie.raw.gz" "$LG" && chmod 444 "$LG" || die 'restituirea din exemplarul independent.'
[[ $(sha "$LG") == "$GZS" ]] || die 'exemplarul restituit nu are SHA-ul copiei.'
log '  exemplarul local restituit din exemplarul independent (SHA gz verificat) ✓'
run --revenire "$TOK"
log '  revenirea din exemplarul independent restituit: PASS ✓'
IFS='|' read -r _ RT _ RPS _ CUUID _ < "$CPV/stare/tinta.txt"
# R293: după revenire, containerul vechi rămăsese doar demontat. Detașarea lui (ca oprirea la repornire) nu trebuie să scrie
# nimic: reatașez fără montare și compar SHA-ul brut al partiției cu copia, înainte de orice montare.
hdiutil detach "$SD" -force >/dev/null 2>&1 || die 'nu pot detașa discul virtual.'; SD=""; sleep 2
SD2=$(attach_own "$TM/sintetic.sparseimage" -nomount) || die 'reatașarea discului virtual.'; sleep 3
P2=${SD2}s${RT##*s}; diskutil info -plist "$P2" > "$TM/p2.plist" 2>/dev/null && [[ $(pl "$TM/p2.plist" Size) == "$RPS" ]] || die "după reatașare partiția $P2 nu are $RPS B."
log "  SHA-256 brut al partiției $P2 după detașare și reatașare, fără montare..."
x=$(dd if="/dev/r$P2" bs=4m 2>/dev/null | shasum -a 256 | awk '{print $1}') || die 'citirea brută după reatașare a eșuat.'
[[ $x == "$RAW" ]] && log "  partiția = R271-sim octet cu octet și după detașarea containerului vechi (${RAW:0:16}…) ✓" || die "după reatașare partiția are SHA $x, nu $RAW: ceva a scris la detașare."
diskutil mountDisk "$SD2" >/dev/null 2>&1; sleep 3
gp=$(vol_on "$SD2" GGOLD-R271); [[ -n $gp ]] || die "după reatașare nu găsesc volumul GGOLD-R271 pe $SD2."
diskutil mount "$gp" >/dev/null 2>&1; mpo=$(vmp "$gp")
c2=$(diskutil info -plist "$gp" > "$TM/g.plist" 2>/dev/null; pl "$TM/g.plist" APFSContainerReference)
cu=$(diskutil apfs list "$c2" 2>/dev/null | awk '/^\+-- Container /{print $4; exit}')
[[ $cu == "$CUUID" ]] && log "  după reatașare: containerul R271-sim $cu revenit ✓" || die "după reatașare: container ${cu:-lipsă}, nu $CUUID."
[[ $(cat "$mpo/gg-martor.txt" 2>/dev/null) == "martor R271-sim $stamp" ]] && log '  martorul din R271-sim, identic ✓' || die 'martorul R271-sim lipsește după revenire.'
ev=$(vol_on "$SD2" EFI); diskutil mount readOnly -mountOptions nobrowse "$ev" >/dev/null 2>&1; em=$(vmp "$ev")
[[ -n $em && $(cat "$em/EFI/OC/gg-martor.txt" 2>/dev/null) == "martor EFI-sim $stamp" ]] && log '  martor EFI-sim intact ✓' || die 'martorul EFI-sim lipsește.'
diskutil unmount "$ev" >/dev/null 2>&1
for v in RTAHOE RWIN RLNX; do mp=$(vmp "$(vol_on "$SD2" "$v")"); [[ $(cat "$mp/gg-martor.txt" 2>/dev/null) == "martor $v $stamp" ]] && log "  martor $v intact ✓" || die "martorul $v lipsește."; done

# ---------------------------------------------------------------- 6 bonul
hdiutil detach "$SD2" -force >/dev/null 2>&1; SD2=""
cat > "$K/GG-C2N-B-KIT-BON.txt" <<EOF
# GG-C2N-04 bonul kitului · CORE2 · $(date -u +%Y-%m-%dT%H:%M:%SZ) · iMac $(sw_vers -buildVersion)
imagine: $IMG ($IMG_SIZE B, SHA-256 brut $IMG_SHA) · System = recepția GG-C2N-03 ($(grep -c . "$TM/meta.now") intrări) · colecția System $SKC · snapshot $SNAP_UUID ($SNAP_NAME) · Cryptex $CX_SHA
transfer: $K/GG-C2N-B.dmg $(stat -f %z "$K/GG-C2N-B.dmg") B sha256 $DSHA
kit: $(tr '\n' ';' < "$K/KIT.sha256")
manifest instalat: $(grep -c . "$K/GG-C2N-B.system-files.sha256") fișiere SHA-256 + $(grep -c . "$K/GG-C2N-B.installed-meta.txt") intrări metadate
negative: destinație fizică, destinație fără R271, imagine alterată, conf alterat, manifest lipsă, instalare fără copie, TOKEN greșit, spațiu insuficient, conf cu cheie nepermisă, execuție concurentă, revenire cu exemplar local corupt, revenire cu exemplar local lipsă: toate oprite înainte de scriere
recuperare: exemplarul local restituit din exemplarul independent (virtual), revenire PASS
repetiție (fără eject: volumele doar demontate; SHA brut al partiției verificat și după detașare): verificare, copie brută + al doilea exemplar VIRTUAL (nu e backup-ul fizic R271), instalare asr + verificare, revenire octet cu octet, reatașare: container $CUUID și martor înapoi: PASS
backup fizic independent R271 (pe P5Q și pe iMac, fără presupunere de compresie): $R271_PSIZE B + 0,1% + 10 GiB rezervă pe fiecare disc = $(( (R271_PSIZE + R271_PSIZE / 1000 + 10737418240) / 1073741824 )) GiB
raport: $R
EOF
cp "$K/GG-C2N-B-KIT-BON.txt" "$R/"
cleanup; trap - INT TERM
log "spațiu după: $(gib "$(freeb "$N")") GiB liberi (discul virtual și copiile temporare șterse)"
log 'GG_C2N_04=PASS'
