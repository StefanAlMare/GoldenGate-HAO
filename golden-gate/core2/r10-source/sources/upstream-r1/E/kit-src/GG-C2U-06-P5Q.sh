#!/bin/bash
# GG-C2U-06-P5Q R1 · CORE2 · UPSTREAM-R1 etapa E · rulat din TAHOE pe P5Q cu sudo (prin GG-C2U-06-P5Q-IMAC.sh, lansat nohup, ca GG-C2N-06).
# Candidatul unic al actualizării OCLP / PSP / HAO peste C2N-B + R2 (System GoldenGate-E-R6, grup 46A23D3D…, disk0s6). Doar volumul System:
#   usr/lib/dyld                               2fc4e0d5 -> c895e23c   GG-C2-PATCH-047 (ISS-086: dyld păstrează mapate imaginile încărcate de pe disc)
#   usr/lib/hao/libGGKeplerFramebuffer.dylib   K1nb 6f73106e -> K1v a6e84d17   GG-C2-PATCH-048 (ISS-079: vederi swizzle + ASTC; BUFCOH păstrat)
#   usr/lib/hao/libhao.dylib                   feac00cb -> 09a74d68   runtime HAO upstream 63b057bd + profilul Penryn portat (aae5c19d)
#   System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin   PSP 2.0.9 bcb45dc4 -> PSP 2.0.10 6adb9b58
# Fișier temporar + rename, apoi bless --create-snapshot și verificare read-only în snapshotul nou (tranzacția dovedită GG-C2N-06).
# Etapa 0 nu scrie nimic; orice stare necunoscută oprește înainte de scriere. Originalele R2 (4 fișiere) se păstrează în ~/GG-C2U-06/orig.
# --revert: pune înapoi exact R2 din ~/GG-C2U-06/orig (nu cere nimic de pe iMac).
# Nu atinge Preboot / Cryptex, Data, EFI, colecțiile de kexturi, Tahoe (în afara ~/GG-C2U-06), celelalte partiții.
set -u
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); U=${SUDO_USER:-gg-user}; H=${GG_SIM_HOME:-$(eval echo "~$U")}
ST=$HERE/stare; ORIG=$H/GG-C2U-06/orig; MN=$(echo "${MODE#--}" | tr a-z A-Z)
mkdir -p "$ST" || exit 1
RUNID="$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2U_06_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2U_06_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || echo lipsa; }
vinfo(){ diskutil info "$1" | awk -F': *' -v k="$2" '$1~k{print $2; exit}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
LOCK=$ST/blocare; LOCKED=0
if ! mkdir "$LOCK" 2>/dev/null; then
  op=$(cut -d'|' -f1 "$LOCK/pid" 2>/dev/null)
  [[ -n $op ]] && kill -0 "$op" 2>/dev/null && die "altă execuție GG-C2U-06 rulează deja ($(cat "$LOCK/pid"))."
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
  _md=$(mktemp -d "${GG_SIM_TMP:-/private/var/tmp}/gg-c2u06.XXXXXX")
  if ! _e=$(mount_apfs "$@" "$_md" 2>&1); then rmdir "$_md"
    log "mount_apfs $*: ${_e:-fără mesaj} · $(diskutil info "${_dev#/dev/}" 2>/dev/null | awk -F': *' '$1 ~ /^ *(Mounted|Mount Point|FileVault|Locked|Encrypted)$/ {sub(/^ */,"",$1); printf "%s=%s ", $1, $2}')"; return 1; fi
  MNT+=("$_md"); printf -v "$_mv" %s "$_md"; }
umnt(){ umount "$1" 2>/dev/null; rmdir "$1" 2>/dev/null; }
command -v caffeinate >/dev/null && caffeinate -ims -w $$ >/dev/null 2>&1 &

# ---------------------------------------------------------------- stările cunoscute
GROUP=00000000-0000-4000-8000-000000000001; SYSNAME=GoldenGate-E-R6
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
# cheie|cale în System|R2 (o)|candidat (n)|fișier în kit și în orig
ITEMS="dyld|usr/lib/dyld|2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04|c895e23c44478279c5e425412ebfd082c62ce62a6c5bbcebf96f018d9df10226|dyld
K1|usr/lib/hao/libGGKeplerFramebuffer.dylib|6f73106e0be4ad2b0f2ce2935dcae57587122af6d373919b01577ad01b09c186|a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f|libGGKeplerFramebuffer.dylib
libhao|usr/lib/hao/libhao.dylib|feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2|09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222|libhao.dylib
AIRPlugin|$AIRB/GeForceAIRPlugin|bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e|6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008|GeForceAIRPlugin"
# contextul R2 care rămâne neschimbat (citit, niciodată scris): dacă diferă, nu se scrie nimic
CTX="usr/lib/hao/libGGMetalABIIngress.dylib|0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82
usr/lib/hao/libhao_identity.dylib|29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6
usr/libexec/hao|d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb
usr/lib/hao/libhao_swift_compat.dylib|0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4
$AIRB/GeForceAIRPlugin_real.dylib|062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62"
NI=$(echo "$ITEMS" | grep -c .); ALLO=$(printf "%${NI}s" | tr ' ' o); ALLN=$(printf "%${NI}s" | tr ' ' n)
REV=0; [[ $MODE == --revert ]] && REV=1

log "=== GG-C2U-06-P5Q R1 · $MODE · execuție $RUNID · kit $HERE"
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
sstate(){ # RĂDĂCINĂ -> o literă pe componentă (o=R2, n=candidat, ?=necunoscut), plus ! dacă contextul R2 diferă
  local r=$1 s="" x k p o n f c w
  while IFS='|' read -r k p o n f; do x=$(sha "$r/$p"); if [[ $x == "$o" ]]; then s+=o; elif [[ $x == "$n" ]]; then s+=n; else s+='?'; fi; done <<< "$ITEMS"
  while IFS='|' read -r c w; do [[ $(sha "$r/$c") == "$w" ]] || { s+='!'; break; }; done <<< "$CTX"
  echo "$s"; }
mnt sm -o rdonly,nobrowse "/dev/$SYS" || die 'nu pot monta System Golden read-only.'; LS=$(sstate "$sm"); umnt "$sm"
mnt ss -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die "nu pot monta snapshotul de pornire $OLDS."; SS=$(sstate "$ss"); umnt "$ss"
log "System viu: $LS · snapshot de pornire $OLDS: $SS   (dyld K1 libhao GeForceAIRPlugin; o=R2, n=candidat)"
[[ $LS =~ ^[on]+$ && $SS =~ ^[on]+$ && ${#LS} == "$NI" && ${#SS} == "$NI" ]] || die 'System are o stare necunoscută (?) sau contextul R2 (ingress N2, identitate, lansator hao, swift_compat, GeForceAIRPlugin_real) nu e cel așteptat (!): nu scriu.'
if (( REV )); then
  [[ -f $ORIG/gata ]] && ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || { [[ $LS == "$ALLO" && $SS == "$ALLO" ]] || die "originalele din $ORIG lipsesc sau sunt alterate."; }
  [[ ! -f $ORIG/gata ]] || while IFS='|' read -r k p o n f; do [[ $(sha "$ORIG/$f") == "$o" ]] || die "originalul $f din $ORIG nu e R2."; done <<< "$ITEMS"
fi
log 'etapa 0 PASS: toate sursele și stările sunt cunoscute'
[[ $MODE == --verificare ]] && pass

# ---------------------------------------------------------------- originalele R2 (o singură dată, din snapshotul de pornire R2)
save_orig(){ local s k p o n f
  if [[ -f $ORIG/gata ]]; then ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || die "originalele din $ORIG sunt alterate: nu scriu."
    while IFS='|' read -r k p o n f; do [[ $(sha "$ORIG/$f") == "$o" ]] || die "originalul $f din $ORIG nu e R2: nu scriu."; done <<< "$ITEMS"
    log "originalele R2 sunt deja în $ORIG (verificate)"; return; fi
  [[ $SS == "$ALLO" ]] || die "snapshotul de pornire nu e R2 neatins și $ORIG/gata lipsește: nu pot salva originalele."
  mkdir -p "$ORIG" || die "nu pot crea $ORIG"
  mnt s -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die 'snapshotul de pornire pentru originale.'
  while IFS='|' read -r k p o n f; do cp -p "$s/$p" "$ORIG/$f" && [[ $(sha "$ORIG/$f") == "$o" ]] || die "copierea originalului $f."
    stat -f "$p|%Lp|%u:%g|%Sf" "$s/$p" >> "$ORIG/atribute.txt"; done <<< "$ITEMS"
  umnt "$s"
  ( cd "$ORIG" && shasum -a 256 $(ls | grep -v -e '^gata$' -e '^SHA256$') > SHA256 ) && date > "$ORIG/gata" || die 'sumele originalelor.'
  chown -R "$U" "$ORIG" 2>/dev/null; log "originalele R2 salvate în $ORIG ($NI fișiere, snapshot $OLDS)"; }

# ---------------------------------------------------------------- System
put(){ # SURSĂ ȚINTĂ SHA -> fișier temporar + rename; proprietarul, modul și flagul restricted ale fișierului înlocuit
  local src=$1 t=$2 want=$3 st fl
  [[ $(sha "$t") == "$want" ]] && return 0
  [[ -f $t ]] || return 1
  st=$(stat -f '%u:%g %Lp' "$t"); fl=$(stat -f '%Sf' "$t"); chflags norestricted,nouchg "$t" 2>/dev/null
  cp "$src" "$t.ggu6" && chown "${st% *}" "$t.ggu6" && chmod "${st#* }" "$t.ggu6" && [[ $(sha "$t.ggu6") == "$want" ]] && mv -f "$t.ggu6" "$t" \
    || { rm -f "$t.ggu6"; return 1; }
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
  find "$m/usr/lib" "$m/usr/lib/hao" "$m/$AIRB" -maxdepth 1 -name '*.ggu6' -delete 2>/dev/null
  while IFS='|' read -r k p o n f; do [[ $dir == n ]] && want=$n || want=$o
    put "$srcd/$f" "$m/$p" "$want" || die "scrierea $k (snapshotul de pornire e neschimbat; reluare sigură)."; log "$k ${want:0:16} ✓"; done <<< "$ITEMS"
  sync; [[ $dir == n ]] && want=$ALLN || want=$ALLO
  [[ $(sstate "$m") == "$want" ]] || die "citirea înapoi pe System viu: $(sstate "$m")."
  bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$ST/bless.log" 2>&1; brc=$?; log "bless rc=$brc"; umnt "$m"
  (( brc == 0 )) || die 'bless a eșuat: snapshotul de pornire e cel vechi (reluare sigură).'
  newsnap "$want" "$what"; }

if (( REV )); then
  log '=== revenire la R2 din originale'
  if [[ $LS == "$ALLO" && $SS == "$ALLO" ]]; then log 'System (viu și snapshot de pornire) e deja R2'; else system_write o "$ORIG" 'R2 (toate cele 4 originale)'; fi
  pass
else
  log '=== instalarea candidatului: originale, System, snapshot'
  save_orig
  if [[ $LS == "$ALLN" && $SS == "$ALLN" ]]; then log 'System (viu și snapshot de pornire) e deja candidatul'; else system_write n "$HERE" 'candidatul (toate cele 4 componente)'; fi
  pass
fi
