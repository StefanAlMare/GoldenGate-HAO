#!/bin/bash
# GG-C2N-06-P5Q R3 · CORE2 · rulat din TAHOE pe P5Q cu sudo (prin GG-C2N-06-P5Q-IMAC.sh, lansat nohup, ca R297).
# Trecerea R2 pe C2N-B, aprobată de proprietar 13.12 06:26 (5 grupe), Safari separat (06:33), dublura AirDrop după cont (06:29).
# Aceeași tranzacție dovedită ca GG-C2-85 (R6H) și GG-C2-63 (compat), pe instalarea C2N-B (System GoldenGate-E-R6, grup 46A23D3D…, disk0s6):
#   1. System Golden (montat cu scriere, fișier temporar + rename, apoi bless --create-snapshot și verificare read-only în snapshotul nou):
#      usr/lib/hao/libGGMetalABIIngress.dylib  N cfb7284d -> N2 (BUFCOH + garda de afișaj; GG-C2-PATCH-043/044)
#      usr/lib/hao/libGGKeplerFramebuffer.dylib K1n 73547f15 -> K1nb (BUFCOH; GG-C2-PATCH-043)
#      usr/lib/hao/if/ gol -> cele 9 unități (GG-C2-PATCH-045)
#      CoreWiFi compat (GG-C2-PATCH-025) și CoreSpotlight compat (GG-C2-PATCH-026), ca GG-C2-63
#   2. Preboot <grup>/cryptex1/current/os.dmg + os.clone.dmg: be2d21b2 -> os.dmg nou (JIT fără AVX + cameră; GG-C2-PATCH-028/046), cu jurnal
#   3. Preboot: legătura dyld Rosetta (GG-C2-PATCH-013), ca GG-C2-17
#   4. Data Golden: observatorul de prim boot scos; modelmanagerd dezactivat (disabled.plist, ca launchctl disable);
#      garda AWDL (GG-C2-PATCH-033) doar dacă AWDL=1 în GG-C2N-06.conf
# Etapa 0 nu scrie nimic; orice stare necunoscută oprește înainte de scriere. Originalele mici se păstrează în ~/GG-C2N-06/orig.
# --revert: pune înapoi exact starea C2N-B (cere os-c2nb.dmg = be2d21b2 în kit; wrapperul îl aduce de pe iMac).
# Nu atinge Tahoe (în afara ~/GG-C2N-06), EFI, OCLP, PSP, Wi-Fi/SimpleBCM, celelalte partiții.
set -u
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); U=${SUDO_USER:-gg}; H=${GG_SIM_HOME:-$(eval echo "~$U")}
ST=$HERE/stare; ORIG=$H/GG-C2N-06/orig; J=$ST/tranzactie-cryptex.txt; MN=$(echo "${MODE#--}" | tr a-z A-Z)
mkdir -p "$ST" || exit 1
RUNID="$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2N_06_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2N_06_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || echo lipsa; }
vinfo(){ diskutil info "$1" | awk -F': *' -v k="$2" '$1~k{print $2; exit}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
LOCK=$ST/blocare; LOCKED=0
if ! mkdir "$LOCK" 2>/dev/null; then
  op=$(cut -d'|' -f1 "$LOCK/pid" 2>/dev/null)
  [[ -n $op ]] && kill -0 "$op" 2>/dev/null && die "altă execuție GG-C2N-06 rulează deja ($(cat "$LOCK/pid"))."
  log "blocare rămasă de la o execuție oprită ($(cat "$LOCK/pid" 2>/dev/null)); o preiau"; rm -rf "$LOCK"; mkdir "$LOCK" || die 'blocarea.'
fi
LOCKED=1; echo "$$|$RUNID|$MODE" > "$LOCK/pid"
MNT=()
finish(){ local rc=$?; for x in "${MNT[@]}"; do umount "$x" 2>/dev/null; rmdir "$x" 2>/dev/null; done
  echo "$RUNID|${MODE#--}|$rc|$(date +%s)" > "$ST/ultima-executie.txt"; [[ $LOCKED == 1 ]] && rm -rf "$LOCK"; exit $rc; }
trap finish EXIT
# Volumele Golden pe care Tahoe le montează singur (System, Data în /Volumes, cu proprietarii ignorați) se demontează întâi și se
# montează privat, cu proprietari; snapshoturile (-s) se montează oricum. La eșec, jurnalul arată eroarea mount_apfs și starea volumului.
mstate(){ diskutil info "$1" 2>/dev/null | awk -F': *' -v k="$2" '$1 ~ ("^ *" k "$") {print $2; exit}'; }
freevol(){ local v=$1 mp; [[ $(mstate "$v" Mounted) == Yes ]] || return 0; mp=$(mstate "$v" 'Mount Point')
  diskutil unmount "$v" >/dev/null 2>&1 || { log "$v (${mp:-?}) e ocupat: demontare forțată"; diskutil unmount force "$v" >/dev/null 2>&1; }
  [[ $(mstate "$v" Mounted) != Yes ]] || { log "$v rămâne montat în ${mp:-?}"; return 1; }
  log "$v era montat de Tahoe în ${mp:-?}: demontat; se montează privat"; }
mnt(){ local _mv=$1 _md _dev _e; shift; for _dev; do :; done
  [[ " $* " == *" -s "* ]] || freevol "${_dev#/dev/}" || return 1
  _md=$(mktemp -d "${GG_SIM_TMP:-/private/var/tmp}/gg-c2n06.XXXXXX")
  if ! _e=$(mount_apfs "$@" "$_md" 2>&1); then rmdir "$_md"
    log "mount_apfs $*: ${_e:-fără mesaj} · $(diskutil info "${_dev#/dev/}" 2>/dev/null | awk -F': *' '$1 ~ /^ *(Mounted|Mount Point|FileVault|Locked|Encrypted)$/ {sub(/^ */,"",$1); printf "%s=%s ", $1, $2}')"; return 1; fi
  MNT+=("$_md"); printf -v "$_mv" %s "$_md"; }
umnt(){ umount "$1" 2>/dev/null; rmdir "$1" 2>/dev/null; }
command -v caffeinate >/dev/null && caffeinate -ims -w $$ >/dev/null 2>&1 &

# ---------------------------------------------------------------- kitul și conf (declarativ, nu executat)
[[ -f $HERE/KIT.sha256 && -f $HERE/GG-C2N-06.conf ]] || die "kitul e incomplet lângă script ($HERE)."
while read -r _ kf; do [[ -f $HERE/$kf ]] || die "lipsește din kit: $kf"; done < "$HERE/KIT.sha256"
( cd "$HERE" && shasum -a 256 -c KIT.sha256 ) > /dev/null 2>&1 || die 'fișierele kitului nu corespund cu KIT.sha256.'
H64='^[0-9a-f]{64}$'; SEEN=" "
while IFS= read -r line || [[ -n $line ]]; do
  [[ -z $line || $line == \#* ]] && continue
  [[ $line =~ ^([A-Z0-9]+)=(.*)$ ]] || die "conf: linie nepermisă: ${line:0:60}"; k=${BASH_REMATCH[1]}; v=${BASH_REMATCH[2]}
  case $k in ING2|K1NB|CXN|CXB0) re=$H64;; CXS) re='^[1-9][0-9]{0,14}$';; AWDL) re='^[01]$';; *) die "conf: cheie nepermisă $k";; esac
  [[ $SEEN == *" $k "* ]] && die "conf: cheie repetată $k"; [[ $v =~ $re ]] || die "conf: valoare nepermisă pentru $k"
  printf -v "$k" '%s' "$v"; SEEN="$SEEN$k "
done < "$HERE/GG-C2N-06.conf"
for k in ING2 K1NB CXN CXS CXB0 AWDL; do [[ $SEEN == *" $k "* ]] || die "conf: lipsește $k"; done

# ---------------------------------------------------------------- stările cunoscute
GROUP=00000000-0000-4000-8000-00000000000D; SYSNAME=GoldenGate-E-R6
ING=cfb7284d2501bfd4e50bb809a0f2a489c9480ec633b2e4918784b74c59cae16c; K1N=73547f150aef8ac6a55bf9c4dc62317344889373e8b9f469c3f7589f64ee4460
LIBHAO=feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2; IDN=29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6
IFSET='0ce597f8a4db3f90a7248147a168bd48 62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a
3825ddec72013b968fe9ab77c58742cf 6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2
49108603ba403392aba48e7815296603 5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875
54f671eeb22d3f02930c2cc027116e14 c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81
710e7a8a45ae3a1ead5fbaac223c3dee 1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a
a56d71461c963bb99fe47fa8b6a66c69 50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d
e6ffda98360b399e801cfb42cba208d6 1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be
e87ba82e89d6375fa93b64bde904a68d c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572
swift.thunks de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76'
# compat (GG-C2-63-COMPAT.sh, portat 1:1): căi, artefacte, UUID-ul CoreWiFi Tahoe; rezultatele dovedite pe primul Core 2 (10.12 12:21) se compară informativ
CWP=System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A; CW=$CWP/CoreWiFi; CWT=$CWP/CoreWiFiTahoe.dylib; TNAME=/$CWT
SUP=System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support; CSD=$SUP/corespotlightd; MCSD=$SUP/managedcorespotlightd
LIB=/usr/lib/corespotlight_compat.dylib; CSC=${LIB#/}; TUUID=dad48f731529e94c11291f3f7053e229
CW_N=9ba1cc660485d9470f41a61fb613564e5f4b005e815c819018c492501e1270bb; CSC_N=d95d380dcbcfc9c8c4ef5676433a216fbaf99ac71d3c4d6875b68e4ddff20bfa
V1_CWT=5362a2cea551b866; V1_CSD=a59b046bea27d383; V1_MCSD=0c72509a9cea0289; V1_CWO=7d8694dd20f714e2
MACHO=$HERE/gg_macho; PROBE=$ST/probe-macho
# PATCH-013 (GG-C2-17): în Preboot
ROS=Cryptexes/Rosetta/System/Library/dyld; ROS_T=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld   # din Golden: /System/Volumes/Preboot/Cryptexes/…
# Data
OBS=Library/LaunchDaemons/org.goldengate.builde.firstboot-observer.plist
DIS=private/var/db/com.apple.xpc.launchd/disabled.plist; PLB=${GG_PLB:-/usr/libexec/PlistBuddy}
AWS="Library/Application Support/GoldenGate/gg-awdl-guard.sh"; AWP=Library/LaunchDaemons/com.goldengate.awdlguard.plist
AWS_SHA=ba51fb722a4a7d40f5e5df1c2710d7b5546bdb27cab161a75127f508291d89dd; AWP_SHA=64a6359759485a52f3b8e2d5527593191a9bab6b0ed95dbe9476a65c36d37ada
REV=0; [[ $MODE == --revert ]] && REV=1

log "=== GG-C2N-06-P5Q R3 · $MODE · execuție $RUNID · kit $HERE"
log "=== 0. verificări (nicio scriere)"
[[ $(sha "$HERE/libGGMetalABIIngress.dylib") == "$ING2" && $(sha "$HERE/libGGKeplerFramebuffer.dylib") == "$K1NB" ]] || die 'straturile din kit nu sunt cele din conf.'
if (( REV )); then CSRC=$HERE/os-c2nb.dmg; CW_=$CXB0; else CSRC=$HERE/os.dmg; CW_=$CXN; fi
[[ -f $CSRC ]] || die "lipsește $(basename "$CSRC") în kit$( (( REV )) && echo ' (wrapperul îl aduce de pe iMac: revenire)')."
log "verific $(basename "$CSRC") (~1 min)"; [[ $(sha "$CSRC") == "$CW_" ]] || die "$(basename "$CSRC") are alt SHA decât ${CW_:0:16}."
boot=$(vinfo / 'APFS Physical Store'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
SYS=""; for v in $(diskutil apfs list | awk '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) print substr($0,RSTART,RLENGTH)}'); do
  [[ $(vinfo "$v" 'Volume Name') == "$SYSNAME" && $(vinfo "$v" 'APFS Volume Group') == "$GROUP" ]] && { [[ -z $SYS ]] || die "mai multe volume System $SYSNAME."; SYS=$v; }; done
[[ -n $SYS ]] || die "nu găsesc System Golden C2N-B (nume $SYSNAME, grup $GROUP)."; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
role(){ diskutil apfs list "$C" | awk -v r="($1)" '/APFS Volume Disk \(Role\)/ && index($0,r){if(match($0,/disk[0-9]+s[0-9]+/)) print substr($0,RSTART,RLENGTH)}'; }
PB=$(role Preboot | head -1); DT=""; for v in $(role Data); do [[ $(vinfo "$v" 'APFS Volume Group') == "$GROUP" ]] && DT=$v; done
[[ -n $PB && -n $DT ]] || die 'nu găsesc Preboot sau Data în containerul Golden.'
log "container $C pe $store; grup $GROUP: System=$SYS Data=$DT Preboot=$PB"
free=$(diskutil apfs list "$C" | awk '/Capacity Not Allocated/{if(match($0,/[0-9]+ B/)) print substr($0,RSTART,RLENGTH-2); exit}')
(( ${free:-0} > 20000000000 )) || die "sub 20 GB liberi în containerul Golden (${free:-?} B)."
# Preboot: perechea Cryptex și legătura Rosetta
mnt pm -o rdonly,nobrowse "/dev/$PB" || die 'nu pot monta Preboot Golden read-only.'; cx=$pm/$GROUP/cryptex1/current
[[ -d $cx ]] || die "Preboot nu are $GROUP/cryptex1/current."
log "verific perechea instalată (~2 min)"; HO=$(sha "$cx/os.dmg"); HC=$(sha "$cx/os.clone.dmg")
RL=$(readlink "$pm/$ROS" 2>/dev/null); [[ -e $pm/$ROS || -L $pm/$ROS ]] && RE=1 || RE=0; umnt "$pm"
log "os.dmg ${HO:0:16}  os.clone.dmg ${HC:0:16} · Rosetta dyld: $( ((RE)) && echo "${RL:-NU e legătură}" || echo lipsă)"
known(){ [[ $1 == "$CXB0" || $1 == "$CXN" ]]; }
if ! known "$HO" || { ! known "$HC" && [[ $HC != lipsa ]]; }; then
  [[ -f $J ]] && grep -q '^cryptex-start' "$J" && log "pereche parțială după o întrerupere ($(head -1 "$J")): se rescrie din sursa verificată" || die 'perechea Cryptex instalată e necunoscută și nu există jurnal: nu scriu.'; fi
(( RE == 0 )) || [[ $RL == "$ROS_T" ]] || die "Preboot/$ROS există și nu e legătura PATCH-013: nu scriu."
# System: viu și snapshotul de pornire
[[ -z $(vinfo "$SYS" 'Mount Point') ]] || diskutil unmount "$SYS" >/dev/null 2>&1
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; OLDS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
[[ -n $OLDS ]] || die 'nu găsesc snapshotul de pornire al System Golden.'
ref(){ rm -f "$PROBE"; "$MACHO" addload "$1" "$PROBE" "$LIB" >/dev/null 2>&1 && echo 0 || { "$MACHO" addload "$1" "$PROBE" /gg/nu/exista >/dev/null 2>&1 && echo 1 || echo x; }; rm -f "$PROBE"; }  # ca GG-C2-63
chmod 755 "$MACHO" 2>/dev/null
sstate(){ # RĂDĂCINĂ -> o linie de stare: ing k1 if cw cwt csc csd mcsd   (fiecare: o|n|?)
  local r=$1 s="" x n e w miss=0 ok=0
  x=$(sha "$r/usr/lib/hao/libGGMetalABIIngress.dylib"); [[ $x == "$ING" ]] && s+="o" || { [[ $x == "$ING2" ]] && s+="n" || s+="?"; }
  x=$(sha "$r/usr/lib/hao/libGGKeplerFramebuffer.dylib"); [[ $x == "$K1N" ]] && s+="o" || { [[ $x == "$K1NB" ]] && s+="n" || s+="?"; }
  n=$(ls -A "$r/usr/lib/hao/if" 2>/dev/null | wc -l | tr -d ' ')
  if [[ $n == 0 ]]; then s+="o"; else while read -r e w; do [[ $(sha "$r/usr/lib/hao/if/$e") == "$w" ]] && ok=$((ok+1)); done <<< "$IFSET"; [[ $n == 9 && $ok == 9 ]] && s+="n" || s+="?"; fi
  x=$(sha "$r/$CW"); if [[ $x == "$CW_N" ]]; then s+="n"; elif [[ $("$MACHO" uuid "$r/$CW" 2>/dev/null) == "$TUUID" ]]; then s+="o"; else s+="?"; fi
  if [[ ! -e $r/$CWT ]]; then s+="o"; elif [[ $("$MACHO" uuid "$r/$CWT" 2>/dev/null) == "$TUUID" ]]; then s+="n"; else s+="?"; fi
  x=$(sha "$r/$CSC"); [[ $x == lipsa ]] && s+="o" || { [[ $x == "$CSC_N" ]] && s+="n" || s+="?"; }
  for e in "$CSD:com.apple.corespotlightd" "$MCSD:com.apple.managedcorespotlightd"; do x=$(ref "$r/${e%%:*}")
    if [[ $x == 1 ]]; then s+="n"; elif [[ $x == 0 ]] && codesign -v "$r/${e%%:*}" 2>/dev/null && [[ $(codesign -dv "$r/${e%%:*}" 2>&1 | sed -n 's/^Identifier=//p') == "${e#*:}" ]]; then s+="o"; else s+="?"; fi; done
  [[ $(sha "$r/usr/lib/hao/libhao.dylib") == "$LIBHAO" && $(sha "$r/usr/lib/hao/libhao_identity.dylib") == "$IDN" ]] || s+="!"
  echo "$s"; }
mnt sm -o rdonly,nobrowse "/dev/$SYS" || die 'nu pot monta System Golden read-only.'; LS=$(sstate "$sm"); umnt "$sm"
mnt ss -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die "nu pot monta snapshotul de pornire $OLDS."; SS=$(sstate "$ss"); umnt "$ss"
log "System viu: $LS · snapshot de pornire $OLDS: $SS   (ingress K1 if/ CoreWiFi CoreWiFiTahoe compat corespotlightd managed; o=C2N-B, n=R2)"
[[ $LS =~ ^[on]{8}$ && $SS =~ ^[on]{8}$ ]] || die 'System are o stare necunoscută (?) sau libhao/identitatea nu sunt cele C2N-B (!): nu scriu.'
# Data
mnt dm -o rdonly,nobrowse "/dev/$DT" || die 'nu pot monta Data Golden read-only.'
[[ -d $dm/private/var/db && -d $dm/Library/LaunchDaemons ]] || die 'Data Golden nu are structura așteptată.'
OB=0; [[ -f $dm/$OBS ]] && OB=1; OBP=""
if (( OB )); then OBP=$("$PLB" -c 'Print :ProgramArguments:0' "$dm/$OBS" 2>/dev/null); [[ $OBP == /bin/bash || $OBP == /bin/sh ]] && OBP=$("$PLB" -c 'Print :ProgramArguments:1' "$dm/$OBS" 2>/dev/null); fi
MM=$("$PLB" -c 'Print :com.apple.modelmanagerd' "$dm/$DIS" 2>/dev/null || echo absent)
AW=0; [[ $(sha "$dm/$AWS") == "$AWS_SHA" && $(sha "$dm/$AWP") == "$AWP_SHA" ]] && AW=1
{ [[ -e $dm/$AWS || -e $dm/$AWP ]] && (( AW == 0 )); } && die 'Data are fișiere ale gărzii AWDL cu alt conținut: nu scriu.'
umnt "$dm"
log "Data: observator $( ((OB)) && echo "prezent (program ${OBP:-necitit})" || echo absent) · modelmanagerd dezactivat: $MM · garda AWDL: $( ((AW)) && echo instalată || echo absentă) (conf AWDL=$AWDL)"
log 'etapa 0 PASS: toate sursele și stările sunt cunoscute'
[[ $MODE == --verificare ]] && pass

# ---------------------------------------------------------------- originalele (o singură dată, înainte de prima scriere)
save_orig(){ [[ -f $ORIG/gata ]] && { log "originalele C2N-B sunt deja în $ORIG"; return; }
  [[ $LS == oooooooo && $SS == oooooooo ]] || die "System nu e C2N-B neatins și $ORIG/gata lipsește: nu pot salva originalele."
  local s; mkdir -p "$ORIG" || die "nu pot crea $ORIG"
  mnt s -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die 'snapshotul de pornire pentru originale.'
  cp -p "$s/usr/lib/hao/libGGMetalABIIngress.dylib" "$s/usr/lib/hao/libGGKeplerFramebuffer.dylib" "$ORIG/" \
   && cp -p "$s/$CW" "$ORIG/CoreWiFi" && cp -p "$s/$CSD" "$ORIG/corespotlightd" && cp -p "$s/$MCSD" "$ORIG/managedcorespotlightd" || die 'copierea originalelor System.'
  stat -f '%N|%Lp|%u:%g|%Sf' "$s/usr/lib/hao/libGGMetalABIIngress.dylib" "$s/usr/lib/hao/libGGKeplerFramebuffer.dylib" "$s/usr/lib/hao/if" "$s/$CW" "$s/$CSD" "$s/$MCSD" | sed "s#$s/##" > "$ORIG/atribute.txt"
  umnt "$s"
  local d; mnt d -o rdonly,nobrowse "/dev/$DT" || die 'Data pentru originale.'
  if (( OB )); then cp -p "$d/$OBS" "$ORIG/observator.plist" || die 'copia observatorului'; echo "$OBP" > "$ORIG/observator-program.txt"
    [[ -n $OBP && -f $d${OBP} ]] && { cp -p "$d${OBP}" "$ORIG/observator-program" || die 'copia programului observatorului'; }; fi
  [[ -f $d/$DIS ]] && cp -p "$d/$DIS" "$ORIG/disabled.plist" || echo absent > "$ORIG/disabled.absent"
  umnt "$d"
  ( cd "$ORIG" && shasum -a 256 $(ls | grep -v -e '^gata$' -e '^SHA256$') > SHA256 ) && date > "$ORIG/gata" || die 'sumele originalelor.'
  chown -R "$U" "$ORIG" 2>/dev/null; log "originalele C2N-B salvate în $ORIG ($(grep -c . "$ORIG/SHA256") fișiere)"; }

# ---------------------------------------------------------------- 1 System
put(){ # SURSĂ ȚINTĂ SHA MOD [ID-CODESIGN] -> fișier temporar + rename; atributele fișierului înlocuit, altfel root:wheel MOD
  local src=$1 t=$2 want=$3 md=$4 st
  [[ $(sha "$t") == "$want" ]] && return 0
  if [[ -e $t ]]; then st=$(stat -f '%u:%g %Lp' "$t"); chflags norestricted,nouchg "$t" 2>/dev/null; else st="0:0 $md"; fi
  mkdir -p "${t%/*}" && cp "$src" "$t.gg06" && chown "${st% *}" "$t.gg06" && chmod "${st#* }" "$t.gg06" && [[ $(sha "$t.gg06") == "$want" ]] && mv -f "$t.gg06" "$t" \
    || { rm -f "$t.gg06"; return 1; }
  [[ $(sha "$t") == "$want" ]]; }
system_apply(){ local m t e w NEWS s
  if [[ $LS == nnnnnnnn && $SS == nnnnnnnn ]]; then log 'System (viu și snapshot de pornire) e deja R2'; return; fi
  [[ -z $(vinfo "$SYS" 'Mount Point') ]] || diskutil unmount "$SYS" >/dev/null 2>&1
  mnt m -o nobrowse "/dev/$SYS" || die 'nu pot monta System Golden cu scriere.'; find "$m/usr/lib/hao" "$m/${CW%/*}" "$m/usr/lib" -maxdepth 2 -name '*.gg06' -delete 2>/dev/null
  put "$HERE/libGGMetalABIIngress.dylib" "$m/usr/lib/hao/libGGMetalABIIngress.dylib" "$ING2" 755 || die 'scrierea ingress N2 (System neschimbat la pornire; reluare sigură).'; log "ingress N2 ${ING2:0:16} ✓"
  put "$HERE/libGGKeplerFramebuffer.dylib" "$m/usr/lib/hao/libGGKeplerFramebuffer.dylib" "$K1NB" 755 || die 'scrierea K1nb.'; log "Kepler K1nb ${K1NB:0:16} ✓"
  while read -r e w; do put "$HERE/if-$e" "$m/usr/lib/hao/if/$e" "$w" 644 || die "scrierea if/$e."; done <<< "$IFSET"; log 'if/: 9 unități (644 root:wheel, ca în E0) ✓'
  compat_apply "$m"
  sync; [[ $(sstate "$m") == nnnnnnnn ]] || die "citirea înapoi pe System viu: $(sstate "$m")."
  bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$ST/bless.log" 2>&1; local brc=$?; log "bless rc=$brc"; umnt "$m"
  (( brc == 0 )) || die 'bless a eșuat: snapshotul de pornire e cel vechi (reluare sigură).'
  diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
  log "snapshot de pornire nou: ${NEWS:-niciunul}"; [[ -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
  mnt s -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" || die 'nu pot monta snapshotul nou read-only.'; t=$(sstate "$s"); umnt "$s"
  [[ $t == nnnnnnnn ]] || die "în snapshotul nou starea e $t, nu R2."; log "în snapshotul nou $NEWS: toate cele 8 componente R2 ✓"; OLDS=$NEWS; }
system_revert(){ local m t NEWS s
  if [[ $LS == oooooooo && $SS == oooooooo ]]; then log 'System (viu și snapshot de pornire) e deja C2N-B'; return; fi
  [[ -f $ORIG/gata ]] && ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || die "originalele din $ORIG lipsesc sau sunt alterate."
  [[ -z $(vinfo "$SYS" 'Mount Point') ]] || diskutil unmount "$SYS" >/dev/null 2>&1
  mnt m -o nobrowse "/dev/$SYS" || die 'nu pot monta System Golden cu scriere.'
  put "$ORIG/libGGMetalABIIngress.dylib" "$m/usr/lib/hao/libGGMetalABIIngress.dylib" "$ING" 755 || die 'ingress N.'
  put "$ORIG/libGGKeplerFramebuffer.dylib" "$m/usr/lib/hao/libGGKeplerFramebuffer.dylib" "$K1N" 755 || die 'K1n.'
  while read -r e _; do rm -f "$m/usr/lib/hao/if/$e"; done <<< "$IFSET"
  compat_revert "$m"
  sync; [[ $(sstate "$m") == oooooooo ]] || die "citirea înapoi pe System viu: $(sstate "$m")."
  bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$ST/bless.log" 2>&1; local brc=$?; log "bless rc=$brc"; umnt "$m"
  (( brc == 0 )) || die 'bless a eșuat.'
  diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
  [[ -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
  mnt s -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" || die 'snapshotul nou.'; t=$(sstate "$s"); umnt "$s"
  [[ $t == oooooooo ]] || die "în snapshotul nou starea e $t, nu C2N-B."; log "snapshot nou $NEWS = C2N-B ✓"; OLDS=$NEWS; }

# compat (GG-C2-63, portat 1:1): pregătire în $W, fișiere temporare lângă țintă, rename; flagul restricted pus la loc pe cele 5 fișiere
stg(){ cp "$1" "$2" && chown 0:0 "$2" && chmod 755 "$2"; }   # 0:0 = root:wheel
compat_apply(){ local m=$1 W=$ST/w n b id t c ix
  rm -rf "$W"; mkdir -p "$W" || die 'directorul de lucru compat.'
  c=$(sstate "$m"); log "  compat înainte (CoreWiFi CoreWiFiTahoe compat corespotlightd managed): ${c:3:5}"
  if [[ ${c:3:2} == oo ]]; then
    log "  CoreWiFi original ${V1_CWO}…? $( [[ $(sha "$m/$CW" | cut -c1-16) == "$V1_CWO" ]] && echo 'da, același ca pe primul Core 2' || echo "nu ($(sha "$m/$CW" | cut -c1-16))"); flags $(stat -f %Sf "$m/$CW")"
    "$MACHO" setid "$m/$CW" "$W/CoreWiFiTahoe.dylib" "$TNAME" >> "$ST/compat.log" 2>&1 && codesign -f -s - "$W/CoreWiFiTahoe.dylib" >> "$ST/compat.log" 2>&1 || die 'CoreWiFiTahoe: install name / semnătură (System neschimbat la pornire; reluare sigură).'
    [[ $("$MACHO" uuid "$W/CoreWiFiTahoe.dylib") == "$TUUID" ]] || die 'CoreWiFiTahoe: UUID schimbat.'
    stg "$W/CoreWiFiTahoe.dylib" "$m/$CWT.gg06" && mv -f "$m/$CWT.gg06" "$m/$CWT" || die 'CoreWiFiTahoe: rename.'
    chflags noschg,nouchg,norestricted "$m/$CW" 2>/dev/null; stg "$HERE/corewifi_compat.dylib" "$m/$CW.gg06" && mv -f "$m/$CW.gg06" "$m/$CW" || die 'CoreWiFi compat: rename.'
  elif [[ ${c:3:2} != nn ]]; then die "CoreWiFi într-o stare intermediară (${c:3:2}): nu scriu."; fi
  [[ ${c:5:1} == n ]] || { stg "$HERE/corespotlight_compat.dylib" "$m/$CSC.gg06" && mv -f "$m/$CSC.gg06" "$m/$CSC" || die 'corespotlight_compat: rename.'; }
  for t in "$CSD:6" "$MCSD:7"; do b=$m/${t%:*}; n=$(basename "$b")
    ix=${t#*:}; [[ ${c:$ix:1} == n ]] && continue   # bash 3.2 (macOS): fără expansiuni imbricate în offset
    id=$(codesign -dv "$b" 2>&1 | sed -n 's/^Identifier=//p'); [[ -n $id ]] || die "identificatorul $n."
    "$MACHO" addload "$b" "$W/$n" "$LIB" >> "$ST/compat.log" 2>&1 || die "LC_LOAD_DYLIB $n."
    codesign -f -s - -i "$id" --preserve-metadata=entitlements,flags,runtime "$W/$n" >> "$ST/compat.log" 2>&1 && codesign -v "$W/$n" || die "semnătura $n."
    chflags noschg,nouchg,norestricted "$b" 2>/dev/null; stg "$W/$n" "$b.gg06" && mv -f "$b.gg06" "$b" || die "$n: rename."; log "  $n: LC_LOAD_DYLIB compat, re-semnat ($id)"; done
  for t in "$CWT" "$CW" "$CSC" "$CSD" "$MCSD"; do chflags restricted "$m/$t" 2>/dev/null; done; rm -rf "$W"
  log "CoreWiFi compat ${CW_N:0:16} + CoreWiFiTahoe $(sha "$m/$CWT" | cut -c1-16) (primul Core 2: $V1_CWT) · corespotlight_compat ${CSC_N:0:16} · corespotlightd $(sha "$m/$CSD" | cut -c1-16) ($V1_CSD) · managed $(sha "$m/$MCSD" | cut -c1-16) ($V1_MCSD) ✓"; }
compat_revert(){ local m=$1 t n
  for t in "$CW:CoreWiFi" "$CSD:corespotlightd" "$MCSD:managedcorespotlightd"; do n=${t#*:}
    chflags noschg,nouchg,norestricted "$m/${t%:*}" 2>/dev/null; stg "$ORIG/$n" "$m/${t%:*}.gg06" && mv -f "$m/${t%:*}.gg06" "$m/${t%:*}" || die "$n original."
    [[ $(sha "$m/${t%:*}") == $(awk -v n="$n" '$2==n{print $1}' "$ORIG/SHA256") ]] || die "$n: citirea înapoi."; chflags restricted "$m/${t%:*}" 2>/dev/null; done
  chflags norestricted "$m/$CWT" "$m/$CSC" 2>/dev/null; rm -f "$m/$CWT" "$m/$CSC"; log 'compat scos: CoreWiFi, corespotlightd, managedcorespotlightd originale ✓'; }

# ---------------------------------------------------------------- 2 Cryptex
cryptex(){ local pm cx st ho hc
  mnt pm -o nobrowse "/dev/$PB" || die 'nu pot monta Preboot Golden cu scriere.'; cx=$pm/$GROUP/cryptex1/current
  ho=$(sha "$cx/os.dmg"); hc=$(sha "$cx/os.clone.dmg")
  if [[ $ho == "$CW_" && $hc == "$CW_" ]]; then log "Cryptex e deja ${CW_:0:16}"; umnt "$pm"; rm -f "$J"; return; fi
  echo "cryptex-start $CW_ $(date +%FT%T)" > "$J"; sync
  st=$(stat -f '%u:%g %Lp' "$cx/os.dmg"); log "atribute os.dmg: $st flags=$(stat -f %Sf "$cx/os.dmg")"
  if [[ $ho != "$CW_" ]]; then log "scriu os.dmg (în loc, ~3-6 min)"; cat "$CSRC" > "$cx/os.dmg" || die 'scrierea os.dmg (reluarea o reface din jurnal).'; fi
  rm -f "$cx/os.clone.dmg"; cp -c "$cx/os.dmg" "$cx/os.clone.dmg" || die 'clona os.clone.dmg (reluarea o reface din jurnal).'
  chown "${st% *}" "$cx/os.dmg" "$cx/os.clone.dmg"; chmod "${st#* }" "$cx/os.dmg" "$cx/os.clone.dmg"; sync
  [[ $(sha "$cx/os.dmg") == "$CW_" && $(sha "$cx/os.clone.dmg") == "$CW_" ]] || die 'verificarea perechii (reluarea o reface din jurnal).'
  umnt "$pm"; rm -f "$J"; sync; log "Cryptex: os.dmg = os.clone.dmg = ${CW_:0:16} ✓"; }

# ---------------------------------------------------------------- 3 Rosetta dyld (PATCH-013)
rosetta(){ local pm want=$((1-REV))
  mnt pm -o nobrowse "/dev/$PB" || die 'nu pot monta Preboot Golden cu scriere.'
  if (( want )); then
    if [[ $(readlink "$pm/$ROS" 2>/dev/null) == "$ROS_T" ]]; then log 'PATCH-013: legătura dyld Rosetta e deja pusă'
    else mkdir -p "$pm/${ROS%/*}" && ln -s "$ROS_T" "$pm/$ROS" || die 'PATCH-013: legătura.'; [[ $(readlink "$pm/$ROS") == "$ROS_T" ]] || die 'PATCH-013: citirea înapoi.'; log "PATCH-013: $ROS -> $ROS_T ✓"; fi
  else
    if [[ -L $pm/$ROS ]]; then rm -f "$pm/$ROS" || die 'PATCH-013: scoaterea.'; local q=${ROS%/*}; while [[ $q == */* && $q != Cryptexes ]]; do rmdir "$pm/$q" 2>/dev/null || break; q=${q%/*}; done; log 'PATCH-013 scos ✓'; else log 'PATCH-013: nu e pus'; fi
  fi; umnt "$pm"; }

# ---------------------------------------------------------------- 4 Data
data_apply(){ local d
  mnt d -o nobrowse "/dev/$DT" || die 'nu pot monta Data Golden cu scriere.'
  if [[ -f $d/$OBS ]]; then rm -f "$d/$OBS" || die 'scoaterea observatorului.'
    [[ -n $OBP && -f $d${OBP} ]] && echo "$OBP" | grep -qi goldengate && rm -f "$d${OBP}"; log "observatorul de prim boot scos ✓ (copie în $ORIG)"; else log 'observatorul e deja scos'; fi
  if [[ $("$PLB" -c 'Print :com.apple.modelmanagerd' "$d/$DIS" 2>/dev/null) == true ]]; then log 'modelmanagerd e deja dezactivat'
  else mkdir -p "$d/${DIS%/*}"
    "$PLB" -c 'Set :com.apple.modelmanagerd true' "$d/$DIS" >/dev/null 2>&1 || "$PLB" -c 'Add :com.apple.modelmanagerd bool true' "$d/$DIS" >/dev/null || die 'disabled.plist.'
    chown 0:0 "$d/$DIS"; chmod 644 "$d/$DIS"
    [[ $("$PLB" -c 'Print :com.apple.modelmanagerd' "$d/$DIS") == true ]] || die 'disabled.plist: citirea înapoi.'; log 'modelmanagerd dezactivat (disabled.plist) ✓'; fi
  if [[ $AWDL == 1 ]]; then
    if (( AW )); then log 'garda AWDL e deja instalată'
    else mkdir -p "$d/${AWS%/*}" && install -o root -g wheel -m 755 "$HERE/gg-awdl-guard.sh" "$d/$AWS" && install -o root -g wheel -m 644 "$HERE/com.goldengate.awdlguard.plist" "$d/$AWP" || die 'garda AWDL.'
      [[ $(sha "$d/$AWS") == "$AWS_SHA" && $(sha "$d/$AWP") == "$AWP_SHA" ]] || die 'garda AWDL: citirea înapoi.'; log 'garda AWDL instalată (pornește la boot) ✓'; fi
  fi
  sync; umnt "$d"; }
data_revert(){ local d
  mnt d -o nobrowse "/dev/$DT" || die 'nu pot monta Data Golden cu scriere.'
  rm -f "$d/$AWP" "$d/$AWS" "$d/private/var/run/gg-awdl-guard.state"; rmdir "$d/${AWS%/*}" 2>/dev/null
  if [[ -f $ORIG/observator.plist && ! -f $d/$OBS ]]; then install -o root -g wheel -m 644 "$ORIG/observator.plist" "$d/$OBS" || die 'observatorul înapoi.'
    p=$(cat "$ORIG/observator-program.txt" 2>/dev/null); [[ -n $p && -f $ORIG/observator-program && ! -e $d$p ]] && { mkdir -p "$d${p%/*}"; cp -p "$ORIG/observator-program" "$d$p"; }; fi
  if [[ -f $ORIG/disabled.plist ]]; then cp -p "$ORIG/disabled.plist" "$d/$DIS" && chown 0:0 "$d/$DIS" || die 'disabled.plist înapoi.'
  elif [[ -f $ORIG/disabled.absent ]]; then rm -f "$d/$DIS"; fi
  sync; umnt "$d"; log 'Data = C2N-B (observator, disabled.plist, fără garda AWDL) ✓'; }

if (( REV )); then
  log '=== revenire la C2N-B: Data, Rosetta, Cryptex be2d21b2, System'
  data_revert; rosetta; cryptex; system_revert; pass
else
  log '=== instalare R2: originale, System, Cryptex, Rosetta, Data'
  save_orig; system_apply; cryptex; rosetta; data_apply; pass
fi
