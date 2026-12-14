#!/bin/bash
# GG-C2U-08-P5Q R1 · CORE2 · UPSTREAM-R1 etapa F · rulat din TAHOE pe P5Q cu sudo (prin GG-C2U-08-P5Q-IMAC.sh, lansat nohup, ca GG-C2U-08).
# GG-C2-ISS-086, a doua reparație: un singur fișier pe volumul System Golden (GoldenGate-E-R6, grup 46A23D3D…, disk0s6):
#   usr/lib/dyld   r1 c895e23c -> r2 f9529714   GG-C2-PATCH-047 r2
# r2 e refăcut din dyld-ul Apple 2fc4e0d5 (nu peste r1) cu două editări: dyldNeverUnloads() = true (ca r1) și rămânerea pe dyld-ul
# de pe disc (fără repornirea în copia dyld din cache-ul partajat, care făcea ca r1 să nu ruleze). r1 dispare întreg (fără resturi).
# Fișier temporar + rename, apoi bless --create-snapshot și verificare read-only în snapshotul nou (tranzacția GG-C2U-08, dovedită 14.12).
# Etapa 0 nu scrie nimic; orice stare necunoscută oprește înainte de scriere. dyld r1 se păstrează în ~/GG-C2U-08/orig.
# --revert: pune înapoi dyld r1 (c895e23c, starea care a pornit pe 14.12) din ~/GG-C2U-08/orig.
# Nu atinge Preboot / Cryptex, Data, EFI, colecțiile de kexturi, celelalte fișiere HAO/PSP, Tahoe (în afara ~/GG-C2U-08), celelalte partiții.
set -u
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); U=${SUDO_USER:-gg-user}; H=${GG_SIM_HOME:-$(eval echo "~$U")}
ST=$HERE/stare; ORIG=$H/GG-C2U-08/orig; MN=$(echo "${MODE#--}" | tr a-z A-Z)
mkdir -p "$ST" || exit 1
RUNID="$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2U_08_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2U_08_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || echo lipsa; }
vinfo(){ diskutil info "$1" | awk -F': *' -v k="$2" '$1~k{print $2; exit}'; }
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
LOCK=$ST/blocare; LOCKED=0
if ! mkdir "$LOCK" 2>/dev/null; then
  op=$(cut -d'|' -f1 "$LOCK/pid" 2>/dev/null)
  [[ -n $op ]] && kill -0 "$op" 2>/dev/null && die "altă execuție GG-C2U-08 rulează deja ($(cat "$LOCK/pid"))."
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
  _md=$(mktemp -d "${GG_SIM_TMP:-/private/var/tmp}/gg-c2u08.XXXXXX")
  if ! _e=$(mount_apfs "$@" "$_md" 2>&1); then rmdir "$_md"
    log "mount_apfs $*: ${_e:-fără mesaj} · $(diskutil info "${_dev#/dev/}" 2>/dev/null | awk -F': *' '$1 ~ /^ *(Mounted|Mount Point|FileVault|Locked|Encrypted)$/ {sub(/^ */,"",$1); printf "%s=%s ", $1, $2}')"; return 1; fi
  MNT+=("$_md"); printf -v "$_mv" %s "$_md"; }
umnt(){ umount "$1" 2>/dev/null; rmdir "$1" 2>/dev/null; }
command -v caffeinate >/dev/null && caffeinate -ims -w $$ >/dev/null 2>&1 &

# ---------------------------------------------------------------- stările cunoscute
GROUP=00000000-0000-4000-8000-000000000001; SYSNAME=GoldenGate-E-R6
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
# cheie|cale în System|r1 (o)|r2 (n)|fișier în kit și în orig
ITEMS="dyld|usr/lib/dyld|c895e23c44478279c5e425412ebfd082c62ce62a6c5bbcebf96f018d9df10226|f95297148ea9de53da5ebd2dd84ebc581c4621dc0a932d760dd7040730fa37f9|dyld"
# contextul instalat de GG-C2U-06 care rămâne neschimbat (citit, niciodată scris): dacă diferă, nu se scrie nimic
CTX="usr/lib/hao/libGGKeplerFramebuffer.dylib|a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f
usr/lib/hao/libhao.dylib|09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222
$AIRB/GeForceAIRPlugin|6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008
usr/lib/hao/libGGMetalABIIngress.dylib|0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82
usr/lib/hao/libhao_identity.dylib|29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6
usr/libexec/hao|d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb
usr/lib/hao/libhao_swift_compat.dylib|0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4
$AIRB/GeForceAIRPlugin_real.dylib|062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62"
NI=$(echo "$ITEMS" | grep -c .); ALLO=$(printf "%${NI}s" | tr ' ' o); ALLN=$(printf "%${NI}s" | tr ' ' n)
REV=0; [[ $MODE == --revert ]] && REV=1

log "=== GG-C2U-08-P5Q R1 · $MODE · execuție $RUNID · kit $HERE"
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
sstate(){ # RĂDĂCINĂ -> o literă pe componentă (o=r1, n=r2, ?=necunoscut), plus ! dacă contextul diferă
  local r=$1 s="" x k p o n f c w
  while IFS='|' read -r k p o n f; do x=$(sha "$r/$p"); if [[ $x == "$o" ]]; then s+=o; elif [[ $x == "$n" ]]; then s+=n; else s+='?'; fi; done <<< "$ITEMS"
  while IFS='|' read -r c w; do [[ $(sha "$r/$c") == "$w" ]] || { s+='!'; break; }; done <<< "$CTX"
  echo "$s"; }
mnt sm -o rdonly,nobrowse "/dev/$SYS" || die 'nu pot monta System Golden read-only.'; LS=$(sstate "$sm"); umnt "$sm"
mnt ss -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die "nu pot monta snapshotul de pornire $OLDS."; SS=$(sstate "$ss"); umnt "$ss"
log "System viu: $LS · snapshot de pornire $OLDS: $SS   (dyld; o=r1 c895e23c, n=r2 f9529714)"
[[ $LS =~ ^[on]+$ && $SS =~ ^[on]+$ && ${#LS} == "$NI" && ${#SS} == "$NI" ]] || die 'System are o stare necunoscută (?) sau contextul GG-C2U-06 (K1v, libhao, GeForceAIRPlugin 2.0.10, ingress N2, identitate, lansator hao, swift_compat, GeForceAIRPlugin_real) nu e cel așteptat (!): nu scriu.'
if (( REV )); then
  [[ -f $ORIG/gata ]] && ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || { [[ $LS == "$ALLO" && $SS == "$ALLO" ]] || die "originalul din $ORIG lipsește sau e alterat."; }
  [[ ! -f $ORIG/gata ]] || while IFS='|' read -r k p o n f; do [[ $(sha "$ORIG/$f") == "$o" ]] || die "originalul $f din $ORIG nu e dyld r1."; done <<< "$ITEMS"
fi
log 'etapa 0 PASS: toate sursele și stările sunt cunoscute'
[[ $MODE == --verificare ]] && pass

# ---------------------------------------------------------------- originalul r1 (o singură dată, din snapshotul de pornire r1)
save_orig(){ local s k p o n f
  if [[ -f $ORIG/gata ]]; then ( cd "$ORIG" && shasum -a 256 -c SHA256 >/dev/null 2>&1 ) || die "originalul din $ORIG e alterat: nu scriu."
    while IFS='|' read -r k p o n f; do [[ $(sha "$ORIG/$f") == "$o" ]] || die "originalul $f din $ORIG nu e dyld r1: nu scriu."; done <<< "$ITEMS"
    log "originalul r1 e deja în $ORIG (verificat)"; return; fi
  [[ $SS == "$ALLO" ]] || die "snapshotul de pornire nu e r1 și $ORIG/gata lipsește: nu pot salva originalul."
  mkdir -p "$ORIG" || die "nu pot crea $ORIG"
  mnt s -o rdonly,nobrowse -s "$OLDS" "/dev/$SYS" || die 'snapshotul de pornire pentru original.'
  while IFS='|' read -r k p o n f; do cp -p "$s/$p" "$ORIG/$f" && [[ $(sha "$ORIG/$f") == "$o" ]] || die "copierea originalului $f."
    stat -f "$p|%Lp|%u:%g|%Sf" "$s/$p" >> "$ORIG/atribute.txt"; done <<< "$ITEMS"
  umnt "$s"
  ( cd "$ORIG" && shasum -a 256 $(ls | grep -v -e '^gata$' -e '^SHA256$') > SHA256 ) && date > "$ORIG/gata" || die 'suma originalului.'
  chown -R "$U" "$ORIG" 2>/dev/null; log "originalul r1 salvat în $ORIG ($NI fișier, snapshot $OLDS)"; }

# ---------------------------------------------------------------- System
put(){ # SURSĂ ȚINTĂ SHA -> fișier temporar + rename; proprietarul, modul și flagul restricted ale fișierului înlocuit
  local src=$1 t=$2 want=$3 st fl
  [[ $(sha "$t") == "$want" ]] && return 0
  [[ -f $t ]] || return 1
  st=$(stat -f '%u:%g %Lp' "$t"); fl=$(stat -f '%Sf' "$t"); chflags norestricted,nouchg "$t" 2>/dev/null
  cp "$src" "$t.ggu8" && chown "${st% *}" "$t.ggu8" && chmod "${st#* }" "$t.ggu8" && [[ $(sha "$t.ggu8") == "$want" ]] && mv -f "$t.ggu8" "$t" \
    || { rm -f "$t.ggu8"; return 1; }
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
  find "$m/usr/lib" "$m/usr/lib/hao" "$m/$AIRB" -maxdepth 1 -name '*.ggu8' -delete 2>/dev/null
  while IFS='|' read -r k p o n f; do [[ $dir == n ]] && want=$n || want=$o
    put "$srcd/$f" "$m/$p" "$want" || die "scrierea $k (snapshotul de pornire e neschimbat; reluare sigură)."; log "$k ${want:0:16} ✓"; done <<< "$ITEMS"
  sync; [[ $dir == n ]] && want=$ALLN || want=$ALLO
  [[ $(sstate "$m") == "$want" ]] || die "citirea înapoi pe System viu: $(sstate "$m")."
  bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$ST/bless.log" 2>&1; brc=$?; log "bless rc=$brc"; umnt "$m"
  (( brc == 0 )) || die 'bless a eșuat: snapshotul de pornire e cel vechi (reluare sigură).'
  newsnap "$want" "$what"; }

if (( REV )); then
  log '=== revenire la dyld r1 din original'
  if [[ $LS == "$ALLO" && $SS == "$ALLO" ]]; then log 'System (viu și snapshot de pornire) are deja dyld r1'; else system_write o "$ORIG" 'dyld r1 (c895e23c)'; fi
  pass
else
  log '=== instalarea dyld r2: original, System, snapshot'
  save_orig
  if [[ $LS == "$ALLN" && $SS == "$ALLN" ]]; then log 'System (viu și snapshot de pornire) are deja dyld r2'; else system_write n "$HERE" 'dyld r2 (f9529714)'; fi
  pass
fi
