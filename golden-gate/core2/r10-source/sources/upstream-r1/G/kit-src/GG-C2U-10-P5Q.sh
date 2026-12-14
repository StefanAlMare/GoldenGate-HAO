#!/bin/bash
# GG-C2U-10-P5Q R1 · CORE2 · UPSTREAM-R1 etapa G · rulat din TAHOE pe P5Q cu sudo (prin GG-C2U-10-P5Q-IMAC.sh, lansat nohup, ca GG-C2U-08).
# Safari (GG-C2-ISS-080) și Terminal / încărcarea (GG-C2-ISS-050, ISS-085): șase fișiere pe volumul System Golden (GoldenGate-E-R6, grup 46A23D3D…, disk0s6):
#   usr/lib/hao/libggc2-mtld.dylib                               nou               -> a593283e  GG-C2-PATCH-049 garda arhivei Metal Kepler
#   usr/lib/hao/libggc2-mtlc.dylib                               nou               -> b5f2462b  GG-C2-PATCH-050 garda compilatorului Kepler
#   GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver      ef7b365b/8b7875b5 -> 0a8ecdaf  PATCH-049: încarcă slab libggc2-mtld
#   MTLCompilerService.xpc/Contents/MacOS/libMTLRestore.dylib    b83b0bef/ef7d2113 -> 1d1c484a  PATCH-050: încarcă slab libggc2-mtlc
#   MTLCompilerService.xpc/Contents/_CodeSignature/CodeResources 44c929b3          -> 3b742049  PATCH-050: sigiliul cu noul cdhash
#   MTLCompilerService.xpc/Contents/MacOS/MTLCompilerService     36d23920/99d004a8 -> ac15308f  PATCH-050: cod neschimbat, semnătura legată de sigiliul nou
# Originalele OCLP acceptate: PSP 2.0.9 (instalate) sau 2.0.10 (diferă doar prin semnătura CMS); candidatul e același din ambele.
# Fișiere temporare + rename, apoi bless --create-snapshot și verificare read-only în snapshotul nou (tranzacția GG-C2U-08, dovedită 14.12).
# Etapa 0 nu scrie nimic; orice stare necunoscută oprește înainte de scriere. Originalele OCLP se păstrează în ~/GG-C2U-10/orig.
# --revert: pune înapoi originalele OCLP din ~/GG-C2U-10/orig și scoate cele două biblioteci noi (fără resturi).
# Nu atinge Preboot / Cryptex, Data, EFI, colecțiile de kexturi, celelalte fișiere HAO/PSP, Tahoe (în afara ~/GG-C2U-10), celelalte partiții.
set -u
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); U=${SUDO_USER:-gg-user}; H=${GG_SIM_HOME:-$(eval echo "~$U")}
ST=$HERE/stare; ORIG=$H/GG-C2U-10/orig; MN=$(echo "${MODE#--}" | tr a-z A-Z)
mkdir -p "$ST" || exit 1
RUNID="$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2U_10_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2U_10_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || echo lipsa; }
vinfo(){ diskutil info "$1" | awk -F': *' -v k="$2" '$1~k{print $2; exit}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
LOCK=$ST/blocare; LOCKED=0
if ! mkdir "$LOCK" 2>/dev/null; then
  op=$(cut -d'|' -f1 "$LOCK/pid" 2>/dev/null)
  [[ -n $op ]] && kill -0 "$op" 2>/dev/null && die "altă execuție GG-C2U-10 rulează deja ($(cat "$LOCK/pid"))."
  log "blocare rămasă de la o execuție oprită ($(cat "$LOCK/pid" 2>/dev/null)); o preiau"; rm -rf "$LOCK"; mkdir "$LOCK" || die 'blocarea.'
fi
LOCKED=1; echo "$$|$RUNID|$MODE" > "$LOCK/pid"
MNT=()
finish(){ local rc=$?; for x in ${MNT[@]+"${MNT[@]}"}; do   # bash 3.2 + set -u: tabloul gol nu e „unbound”
   umount "$x" 2>/dev/null; rmdir "$x" 2>/dev/null; done
  echo "$RUNID|${MODE#--}|$rc|$(date +%s)" > "$ST/ultima-executie.txt"; [[ $LOCKED == 1 ]] && rm -rf "$LOCK"; exit $rc; }
trap finish EXIT
# Volumele Golden pe care Tahoe le montează singur se demontează întâi și se montează privat, cu proprietari (ca GG-C2N-06 R3).
mstate(){ diskutil info "$1" 2>/dev/null | awk -F': *' -v k="$2" '$1 ~ ("^ *" k "$") {print $2; exit}'; }
freevol(){ local v=$1 mp; [[ $(mstate "$v" Mounted) == Yes ]] || return 0; mp=$(mstate "$v" 'Mount Point')
  diskutil unmount "$v" >/dev/null 2>&1 || { log "$v (${mp:-?}) e ocupat: demontare forțată"; diskutil unmount force "$v" >/dev/null 2>&1; }
  [[ $(mstate "$v" Mounted) != Yes ]] || { log "$v rămâne montat în ${mp:-?}"; return 1; }
  log "$v era montat de Tahoe în ${mp:-?}: demontat; se montează privat"; }
mnt(){ local _mv=$1 _md _dev _e; shift; for _dev; do :; done
  [[ " $* " == *" -s "* ]] || freevol "${_dev#/dev/}" || return 1
  _md=$(mktemp -d "${GG_SIM_TMP:-/private/var/tmp}/gg-c2u10.XXXXXX")
  if ! _e=$(mount_apfs "$@" "$_md" 2>&1); then rmdir "$_md"
    log "mount_apfs $*: ${_e:-fără mesaj} · $(diskutil info "${_dev#/dev/}" 2>/dev/null | awk -F': *' '$1 ~ /^ *(Mounted|Mount Point|FileVault|Locked|Encrypted)$/ {sub(/^ */,"",$1); printf "%s=%s ", $1, $2}')"; return 1; fi
  MNT+=("$_md"); printf -v "$_mv" %s "$_md"; }
umnt(){ umount "$1" 2>/dev/null; rmdir "$1" 2>/dev/null; }
command -v caffeinate >/dev/null && caffeinate -ims -w $$ >/dev/null 2>&1 &

# ---------------------------------------------------------------- stările cunoscute
GROUP=00000000-0000-4000-8000-000000000001; SYSNAME=GoldenGate-E-R6
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
DRVB=System/Library/Extensions/GeForceMTLDriver.bundle/Contents
XPC=System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents
NEIGH=usr/lib/hao/libhao.dylib   # vecinul de la care un fișier nou ia proprietarul, modul și flagurile
# cheie|cale în System|originale acceptate (o; „lipsa” = fișier nou)|candidat (n)|fișier în kit și în orig
ITEMS="mtld|usr/lib/hao/libggc2-mtld.dylib|lipsa|a593283e0810882be086a5911730a59fe9b8298dcfb4391a86c49b1b32a851b8|libggc2-mtld.dylib
mtlc|usr/lib/hao/libggc2-mtlc.dylib|lipsa|b5f2462b26afe2f1a608284997fed88bc15d14646a27f6f7a15b495408784b29|libggc2-mtlc.dylib
restore|$XPC/MacOS/libMTLRestore.dylib|b83b0bef4cdf36829aef44335de977975e4e95e36705473f0080dd4c8d92fa31,ef7d211362925529ac4ee683ce55eac5186b9cb16cf299536487c465e18c5fd0|1d1c484a7c1f463d9334275ef972ee70f529113a4605a44421391047fa9787c1|libMTLRestore.dylib
seal|$XPC/_CodeSignature/CodeResources|44c929b34dc74e6132362840d58f1819e9d46e863126f71cc7fe4788e6e3be15|3b742049b00b921e25cd4f395f82bc8da6c00ac42bf2e3b8a9a06883cfdc6c28|CodeResources
service|$XPC/MacOS/MTLCompilerService|36d23920d5d70b2c10644eb985655d86539f3fb3571568bb5421da17b128ab70,99d004a87a759525334472383920eeb630edc7689a87431b9c29a318ee9be829|ac15308f155bb7cd02c02c09bef73ffc2eee3504f61ef1be4e954488870d2f04|MTLCompilerService
driver|$DRVB/MacOS/GeForceMTLDriver|ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d,8b7875b51ce4a334ee2fee0ead8b90403ac680d00cafe53ddc30ad9e4a258611|0a8ecdaf846f5e40b53b1691215b08b6f831a7367126b4438b7b1c31bcab7166|GeForceMTLDriver"
# contextul instalat de GG-C2U-06/08 care rămâne neschimbat (citit, niciodată scris): dacă diferă, nu se scrie nimic.
# Info.plist-urile și sigiliul driverului sunt legate în semnăturile noi (sloturile 1 și 3): trebuie să fie exact acestea.
CTX="usr/lib/dyld|f95297148ea9de53da5ebd2dd84ebc581c4621dc0a932d760dd7040730fa37f9
usr/lib/hao/libGGKeplerFramebuffer.dylib|a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f
usr/lib/hao/libhao.dylib|09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222
$AIRB/GeForceAIRPlugin|6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008
usr/lib/hao/libGGMetalABIIngress.dylib|0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82
usr/lib/hao/libhao_identity.dylib|29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6
usr/libexec/hao|d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb
usr/lib/hao/libhao_swift_compat.dylib|0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4
$AIRB/GeForceAIRPlugin_real.dylib|062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62
$XPC/Info.plist|9a66607830d52173e3df7ae659bd0b9224c171e0552206c1e41c7f53a81fb304
$DRVB/Info.plist|48ab200ce0aa40bba5737e145c2da6baccc65bcc57ebd74ffbd18f017a661822
$DRVB/_CodeSignature/CodeResources|e4977d22991bc34e677d53a5f5a52889e0b797c6a66f4aec0d5d4c86c7baa290"
NI=$(echo "$ITEMS" | grep -c .); ALLO=$(printf "%${NI}s" | tr ' ' o); ALLN=$(printf "%${NI}s" | tr ' ' n)
inlist(){ [[ ,$2, == *,$1,* ]]; }   # SHA LISTĂ-CU-VIRGULE
REV=0; [[ $MODE == --revert ]] && REV=1

log "=== GG-C2U-10-P5Q R1 · $MODE · execuție $RUNID · kit $HERE"
log "=== 0. verificări (nicio scriere)"
[[ -f $HERE/KIT.sha256 ]] || die "kitul e incomplet lângă script ($HERE)."
while read -r _ kf; do [[ -f $HERE/$kf ]] || die "lipsește din kit: $kf"; done < "$HERE/KIT.sha256"
( cd "$HERE" && shasum -a 256 -c KIT.sha256 ) > /dev/null 2>&1 || die 'fișierele kitului nu corespund cu KIT.sha256.'
while IFS='|' read -r k p o n f; do [[ $(sha "$HERE/$f") == "$n" ]] || die "kitul: $f nu e candidatul ${n:0:16} ($k)."; done <<< "$ITEMS"
log "kit: $NI fișiere candidat verificate"
boot=$(vinfo / 'APFS Physical Store'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
SYS=""; for v in $(diskutil apfs list | awk '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) print substr($0,RSTART,RLENGTH)}'); do
  [[ $(vinfo "$v" 'Volume Name') == "$SYSNAME" && $(vinfo "$v" 'APFS Volume Group') == "$GROUP" ]] && { [[ -z $SYS ]] || die "mai multe volume System $SYSNAME."; SYS=$v; }; done
[[ -n $SYS ]] || die "nu găsesc System Golden (nume $SYSNAME, grup $GROUP)."; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
log "container $C pe $store; grup $GROUP: System=$SYS"
free=$(diskutil apfs list "$C" | awk '/Capacity Not Allocated/{if(match($0,/[0-9]+ B/)) print substr($0,RSTART,RLENGTH-2); exit}')
(( ${free:-0} > 2000000000 )) || die "sub 2 GB liberi în containerul Golden (${free:-?} B)."
[[ -z $(vinfo "$SYS" 'Mount Point') ]] || diskutil unmount "$SYS" >/dev/null 2>&1
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; OLDS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
[[ -n $OLDS ]] || die 'nu găsesc snapshotul de pornire al System Golden.'
sstate(){ # RĂDĂCINĂ -> o literă pe componentă (o=original OCLP sau lipsă, n=candidat, ?=necunoscut), plus ! dacă contextul diferă
  local r=$1 s="" x k p o n f c w
  while IFS='|' read -r k p o n f; do x=$(sha "$r/$p"); if inlist "$x" "$o"; then s+=o; elif [[ $x == "$n" ]]; then s+=n; else s+='?'; fi; done <<< "$ITEMS"
  while IFS='|' read -r c w; do [[ $(sha "$r/$c") == "$w" ]] || { s+='!'; break; }; done <<< "$CTX"
  echo "$s"; }
mnt sm -o rdonly,nobrowse "/dev/$SYS" || die 'nu pot monta System Golden read-only.'; LS=$(sstate "$sm"); umnt "$sm"
mnt ss -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die "nu pot monta snapshotul de pornire $OLDS."; SS=$(sstate "$ss"); umnt "$ss"
log "System viu: $LS · snapshot de pornire $OLDS: $SS   (mtld mtlc restore seal service driver; o=original OCLP / lipsă, n=candidat)"
[[ $LS =~ ^[on]+$ && $SS =~ ^[on]+$ && ${#LS} == "$NI" && ${#SS} == "$NI" ]] || die 'System are o stare necunoscută (?) sau contextul GG-C2U-06/08 (dyld r2, K1v, libhao, GeForceAIRPlugin 2.0.10, ingress N2, identitate, lansator hao, swift_compat, GeForceAIRPlugin_real, Info.plist-urile și sigiliul driverului) nu e cel așteptat (!): nu scriu.'
if (( REV )); then
  [[ -f $ORIG/gata ]] && ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || { [[ $LS == "$ALLO" && $SS == "$ALLO" ]] || die "originalul din $ORIG lipsește sau e alterat."; }
  [[ ! -f $ORIG/gata ]] || while IFS='|' read -r k p o n f; do [[ $o == lipsa ]] || inlist "$(sha "$ORIG/$f")" "$o" || die "originalul $f din $ORIG nu e cel OCLP."; done <<< "$ITEMS"
fi
log 'etapa 0 PASS: toate sursele și stările sunt cunoscute'
[[ $MODE == --verificare ]] && pass

# ---------------------------------------------------------------- originalele OCLP (o singură dată, din snapshotul de pornire original)
save_orig(){ local s k p o n f
  if [[ -f $ORIG/gata ]]; then ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || die "originalul din $ORIG e alterat: nu scriu."
    while IFS='|' read -r k p o n f; do [[ $o == lipsa ]] || inlist "$(sha "$ORIG/$f")" "$o" || die "originalul $f din $ORIG nu e cel OCLP: nu scriu."; done <<< "$ITEMS"
    log "originalele OCLP sunt deja în $ORIG (verificate)"; return; fi
  [[ $SS == "$ALLO" ]] || die "snapshotul de pornire nu e cel original și $ORIG/gata lipsește: nu pot salva originalele."
  mkdir -p "$ORIG" || die "nu pot crea $ORIG"; : > "$ORIG/atribute.txt"
  mnt s -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die 'snapshotul de pornire pentru originale.'
  while IFS='|' read -r k p o n f; do
    if [[ $o == lipsa ]]; then echo "$p|lipsa" >> "$ORIG/atribute.txt"; continue; fi
    cp -p "$s/$p" "$ORIG/$f" && inlist "$(sha "$ORIG/$f")" "$o" || die "copierea originalului $f."
    stat -f "$p|%Lp|%u:%g|%Sf" "$s/$p" >> "$ORIG/atribute.txt"; done <<< "$ITEMS"
  umnt "$s"
  ( cd "$ORIG" && shasum -a 256 $(ls | grep -v -e '^gata$' -e '^SHA256$') > SHA256 ) && date > "$ORIG/gata" || die 'suma originalelor.'
  chown -R "$U" "$ORIG" 2>/dev/null; log "originalele OCLP salvate în $ORIG ($(grep -vc '|lipsa$' "$ORIG/atribute.txt") fișiere, snapshot $OLDS)"; }

# ---------------------------------------------------------------- System
put(){ # SURSĂ ȚINTĂ SHA RĂDĂCINĂ -> fișier temporar + rename, cu proprietarul, modul și flagul restricted ale fișierului înlocuit
  # (un fișier nou le ia de la vecinul $NEIGH); SHA „lipsa” scoate fișierul (revenirea unui fișier nou)
  local src=$1 t=$2 want=$3 root=$4 ref st fl
  [[ $(sha "$t") == "$want" ]] && return 0
  if [[ $want == lipsa ]]; then chflags norestricted,nouchg "$t" 2>/dev/null; rm -f "$t"; [[ ! -e $t ]]; return; fi
  if [[ -f $t && ! -L $t ]]; then ref=$t; elif [[ ! -e $t && ! -L $t ]]; then ref=$root/$NEIGH; else return 1; fi
  st=$(stat -f '%u:%g %Lp' "$ref") && fl=$(stat -f '%Sf' "$ref") || return 1
  [[ -f $t ]] && chflags norestricted,nouchg "$t" 2>/dev/null
  cp "$src" "$t.ggu10" && chown "${st% *}" "$t.ggu10" && chmod "${st#* }" "$t.ggu10" && [[ $(sha "$t.ggu10") == "$want" ]] && mv -f "$t.ggu10" "$t" \
    || { rm -f "$t.ggu10"; return 1; }
  [[ ,$fl, == *,restricted,* ]] && chflags restricted "$t" 2>/dev/null
  [[ $(sha "$t") == "$want" ]]; }
newsnap(){ # VERIFICARE-AȘTEPTATĂ ETICHETĂ: snapshotul de pornire nou, montat read-only
  local want=$1 what=$2 NEWS s t
  diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
  log "snapshot de pornire nou: ${NEWS:-niciunul}"; [[ -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
  mnt s -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" || die 'nu pot monta snapshotul nou read-only.'; t=$(sstate "$s"); umnt "$s"
  [[ $t == "$want" ]] || die "în snapshotul nou starea e $t, nu $what."; log "în snapshotul nou $NEWS: $what ✓"; OLDS=$NEWS; }
system_write(){ # DIRECȚIA (n|o) SURSA-DIR ETICHETĂ
  local dir=$1 srcd=$2 what=$3 m k p o n f want brc
  [[ -z $(vinfo "$SYS" 'Mount Point') ]] || diskutil unmount "$SYS" >/dev/null 2>&1
  mnt m -o nobrowse "/dev/$SYS" || die 'nu pot monta System Golden cu scriere.'
  [[ -d $m/usr/lib/hao && -f $m/$NEIGH ]] || die "pe System lipsește usr/lib/hao sau $NEIGH."
  find "$m/usr/lib/hao" "$m/$XPC/MacOS" "$m/$XPC/_CodeSignature" "$m/$DRVB/MacOS" -maxdepth 1 -name '*.ggu10' -delete 2>/dev/null
  while IFS='|' read -r k p o n f; do
    if [[ $dir == n ]]; then want=$n; elif [[ $o == lipsa ]]; then want=lipsa
    else want=$(sha "$srcd/$f"); inlist "$want" "$o" || die "originalul $f nu e cel OCLP."; fi
    put "$srcd/$f" "$m/$p" "$want" "$m" || die "scrierea $k (snapshotul de pornire e neschimbat; reluare sigură)."; log "$k ${want:0:16} ✓"; done <<< "$ITEMS"
  sync; [[ $dir == n ]] && want=$ALLN || want=$ALLO
  [[ $(sstate "$m") == "$want" ]] || die "citirea înapoi pe System viu: $(sstate "$m")."
  bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$ST/bless.log" 2>&1; brc=$?; log "bless rc=$brc"; umnt "$m"
  (( brc == 0 )) || die 'bless a eșuat: snapshotul de pornire e cel vechi (reluare sigură).'
  newsnap "$want" "$what"; }

if (( REV )); then
  log '=== revenire la originalele OCLP, fără cele două biblioteci noi'
  if [[ $LS == "$ALLO" && $SS == "$ALLO" ]]; then log 'System (viu și snapshot de pornire) are deja originalele OCLP'; else system_write o "$ORIG" 'originalele OCLP, fără libggc2'; fi
  pass
else
  log '=== instalarea gărzilor Kepler: originale, System, snapshot'
  save_orig
  if [[ $LS == "$ALLN" && $SS == "$ALLN" ]]; then log 'System (viu și snapshot de pornire) are deja gărzile Kepler'; else system_write n "$HERE" 'gărzile Kepler (6 fișiere candidat)'; fi
  pass
fi
