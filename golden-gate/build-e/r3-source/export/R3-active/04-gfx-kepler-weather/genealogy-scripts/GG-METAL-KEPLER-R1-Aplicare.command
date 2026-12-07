#!/bin/bash
# GG-METAL-KEPLER-R1 — APLICARE TRANZACȚIONALĂ a candidatului K1 pe discul Golden atașat la iMac (procedura R3 corectată).
# Scrie DOAR pe volumul de sistem GoldenGate-E-R6, în /usr/lib/hao:
#   libhao_identity.dylib        g2 b406e298… -> K1 2de9bb6b… (aceeași înlocuire atomică do_swap ca în R3, atribute copiate)
#   libGGKeplerFramebuffer.dylib NOU (biblioteca HAO K1, construită de GG-METAL-KEPLER-R1-Construire.command)
#   libmetal-framebuffer.dylib   NOU (lowererul D 50d01dad…, aceiași octeți ca în A/B de pe E; NU în /usr/lib, NU în driver)
# apoi `diskutil apfs updatePreboot` + `bless --folder …/CoreServices --bootefi --create-snapshot` (exact ca R3, care a dat 8020E1F3 bootabil).
# NU atinge: OCLP, PSP, macOS original, EFI, Data, shared cache, Cryptex, KC. Nu șterge niciun snapshot. 8020E1F3 (g2) rămâne referința de rollback.
#   --preflight            citire   găsește volumul după 8020E1F3 (RootTo), verifică starea g2, salvează referințele, dă TOKEN.
#   --apply --approve T    scrie    tranzacție: fișiere -> updatePreboot -> bless; eșec ÎNAINTE de bless = compensare automată la g2.
#   --verify               citire   verifică discul după aplicare.
#   --rollback --approve R scrie    readuce g2 în volumul viu (identitate g2, cele 2 fișiere noi scoase) + updatePreboot + bless --create-snapshot.
# Rapoarte: ~/Desktop/Golden/GG-METAL-KEPLER-R1-Rapoarte/
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
umask 022
MODE=${1:-}; shift || true
APPROVE=""
while [[ $# -gt 0 ]]; do case "$1" in --approve) APPROVE=${2:-}; shift 2;; *) echo "argument necunoscut: $1"; exit 2;; esac; done
case "$MODE" in --preflight|--apply|--verify|--rollback) ;; *) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac

G2_SHA=b406e298469acc0801dcf04799bd16331cdd2ae94c0f20467710a280f13eb1c6     # identitatea g2 instalată (8020E1F3)
K1_SHA=2de9bb6b6c8c3126c1d18fae4a635d61973755416f70b1933165839ec2c83b5a     # identitatea K1 (Construire 01:39 și 01:40, reprodusă)
LOW_SHA=50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b    # lowererul D (A/B pe E 04.12)
BOOT_SNAP_UUID=8020E1F3-0000-0000-0000-000000000000                          # snapshotul g2 selectat (RootTo) = referința de rollback
BOOT_SNAP_NAME=com.apple.bless.47B5AA41-0000-0000-0000-000000000000
OLD_SNAP_UUID=B3A1398D-0000-0000-0000-000000000000                           # R7R7, păstrat
HIST_SNAP_UUID=FD8B7A66-0000-0000-0000-000000000000                          # istoric: niciodată referință
VOL_NAME=GoldenGate-E-R6
REL=usr/lib/hao/libhao_identity.dylib
REL_K=usr/lib/hao/libGGKeplerFramebuffer.dylib
REL_L=usr/lib/hao/libmetal-framebuffer.dylib
read -r -d '' PROTECTED <<'EOP'
4a05c081f726630693ba7da9615043d2bf8f9d7c59d0de6ab97292c07cd6d620  usr/lib/hao/libhao.dylib
85bc6972b95d08e7ec707ccb8a44fbde4080e3a4fe5622855c97a7e4856489ec  usr/lib/hao/libGGMetalABIIngress.dylib
0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4  usr/lib/hao/libhao_swift_compat.dylib
dc4cb84bb59f766d3d7d629b0a72cd9c9dc0617df46bb72a865bac476b57f454  usr/lib/hao/stub-identities
4bbc35776e3b5e389e014fd4d7d5ba3479b7544c508e4267e2e6d2e85289358b  usr/lib/hao/trusted-cdhashes
664c0093ce82e78978ccab75d9efb6e6936570b75be1865f8d87bf51d0f30306  usr/lib/hao/install.json
95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d  usr/lib/dss_shim.dylib
2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04  usr/lib/dyld
2914fa4b03a5d35bf2790a4f479cbe07f8eaf9786796ff5ea2026ed9d9e1b932  System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
7414df0982cc32d0dd8451524f0363a624f803ec71cfd884807f0409665c199a  System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib
da6b05f5ae9737524a5a91de90996b07cc6aad747489593fa17b04916c7ebda0  System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver
ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d  System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver
bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e  System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin
062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62  System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib
EOP

if [[ $EUID != 0 ]]; then
  echo 'Se cere o singură dată parola de administrator a iMac-ului.'
  args=("$MODE"); [[ -n $APPROVE ]] && args+=(--approve "$APPROVE")
  exec /usr/bin/sudo -p 'Parola de administrator (iMac): ' /usr/bin/env GG_HOME="$HOME" GG_USER="$(/usr/bin/id -un)" /bin/bash "$0" "${args[@]}"
fi
UH=${GG_HOME:-$HOME}; UN=${GG_USER:-$(/usr/bin/id -un)}
GD="$UH/Desktop/Golden"; C="$GD/GG-METAL-KEPLER-R1-Candidat"; B="$C/build/k1"
K1="$B/libhao_identity.dylib"; KL="$B/libGGKeplerFramebuffer.dylib"; LW="$B/libmetal-framebuffer.dylib"
G2SRC="$GD/GG-METAL-ARCHIVE-R3-Candidat/build/libhao_identity-g2.dylib"; [[ -f $G2SRC ]] || G2SRC="$C/build/base/libhao_identity.dylib"
OUT="$GD/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Aplicare${MODE}-$stamp.txt"; : > "$report"
CK="$OUT/checkpoint"; mkdir -p "$CK"
TMPD=$(/usr/bin/mktemp -d /private/tmp/gg-k1ap.XXXXXX)
DETACH=(); LIVEDEV=""; RODEVS=()
TX=none; COMP_DONE=0; COMP_OK=0; PB_BY_US=0; PBDEV=""; PBMP=""; PBG=""; PBGNAME=""; efisha=""; efi=""; DEV=""; mpt=""; vuuid=""; REF=""; STAGE=none
log() { printf '%s\n' "$*" | /usr/bin/tee -a "$report"; }
fin() { /usr/sbin/chown -R "$UN" "$OUT" 2>/dev/null; echo "Raport: $report"; }
cleanup() {
  [[ -f $TMPD/mounts ]] && while read -r m; do [[ -n $m && -d $m ]] && /sbin/umount "$m" >/dev/null 2>&1; done < "$TMPD/mounts"
  [[ -n $LIVEDEV ]] && /usr/sbin/diskutil unmount "$LIVEDEV" >/dev/null 2>&1
  for d in "${RODEVS[@]:-}"; do [[ -n $d ]] && /usr/sbin/diskutil unmount "$d" >/dev/null 2>&1; done
  [[ ${PB_BY_US:-0} == 1 && -n ${PBDEV:-} ]] && /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1
  for d in "${DETACH[@]:-}"; do [[ -n $d ]] && /usr/bin/hdiutil detach "$d" -force >/dev/null 2>&1; done
  /bin/rm -rf "$TMPD"
}
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
bdisk() { printf '%s' "$1" | /usr/bin/sed -E 's/^(disk[0-9]+).*/\1/'; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/awk '{print $1}'; }
snaps() { /usr/sbin/diskutil apfs listSnapshots "$1" 2>/dev/null | /usr/bin/awk '/^\+-- /{u=$2} /Name:/{n=$NF} /XID:/{x=$0; sub(/.*XID: */,"",x); sub(/[^0-9].*/,"",x); print u "|" n "|" x}'; }
mnt_snap() {  # DEV NUME -> mountpoint (doar citire)
  local m; m=$(/usr/bin/mktemp -d /private/tmp/gg-k1snap.XXXXXX) || return 1
  /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || { /bin/rmdir "$m"; return 1; }
  echo "$m" >> "$TMPD/mounts"; echo "$m"
}
meta_tree() {  # MOUNT FIȘIER_IEȘIRE: cale, tip, mărime, mtime, mod, uid:gid (fără conținut)
  ( cd "$1" && /usr/bin/find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g' 2>/dev/null | /usr/bin/sort ) > "$2"
}
verify_protected() {  # MOUNT -> 0 dacă toate hash-urile protejate coincid
  local bad=0 want f got
  while read -r want f; do [[ -n $want ]] || continue
    if [[ ! -f $1/$f ]]; then log "  LIPSĂ $f"; bad=1; continue; fi
    got=$(sha "$1/$f"); [[ $got == "$want" ]] && log "  OK ${got:0:12} $f" || { log "  DIFERIT $f (are ${got:0:12}, așteptat ${want:0:12})"; bad=1; }
  done <<< "$PROTECTED"
  return $bad
}
# ---- operația unică de scriere: înlocuire atomică a identității (aceeași pentru apply, rollback și repetiție) ----
do_swap() {  # MOUNT SRC SHA_SRC SHA_VECHI_ACCEPTAT_1 [SHA_VECHI_ACCEPTAT_2]
  local m=$1 src=$2 want=$3 t; local target="$m/$REL"
  [[ -f $src && $(sha "$src") == "$want" ]] || { log "  sursa $src nu are hash-ul așteptat"; return 1; }
  [[ -f $target ]] || { log "  lipsește $target"; return 1; }
  local cur; cur=$(sha "$target")
  [[ $cur == "$4" || ( -n ${5:-} && $cur == "$5" ) ]] || { log "  starea curentă ${cur:0:12} nu este una acceptată"; return 1; }
  local flags sig0; flags=$(/bin/ls -lOd "$target" | /usr/bin/awk '{print $1, $3, $4, $5}'); log "  atribute fișier înainte: $flags"
  sig0=$(attr_sig "$target")
  t=$(/usr/bin/mktemp "$m/usr/lib/hao/.gg-k1-XXXXXX") || { log "  nu pot crea fișierul temporar"; return 1; }
  /bin/cat "$src" > "$t" && copy_attrs "$target" "$t" || { log "  nu pot copia atributele (proprietar/mod/xattr/flags) pe temporar"; /bin/rm -f "$t"; return 1; }
  [[ $(sha "$t") == "$want" ]] || { log "  copia temporară are alt hash"; /bin/rm -f "$t"; return 1; }
  [[ $(attr_sig "$t") == "$sig0" ]] || { log "  atributele temporarului diferă de ale fișierului existent (ex. ACL) — nu înlocuiesc"; /bin/rm -f "$t"; return 1; }
  /usr/bin/codesign --verify --strict "$t" >/dev/null 2>&1 || { log "  codesign --strict a eșuat pe temporar"; /bin/rm -f "$t"; return 1; }
  /bin/mv -f "$t" "$target" || { /bin/rm -f "$t"; return 1; }
  /bin/sync
  [[ $(sha "$target") == "$want" ]] || { log "  după mv hash-ul nu coincide"; return 1; }
  [[ $(attr_sig "$target") == "$sig0" ]] || { log "  după mv atributele diferă de cele de dinainte"; return 1; }
  /usr/bin/codesign --verify --strict "$target" >/dev/null 2>&1 || { log "  codesign --strict a eșuat după mv"; return 1; }
  log "  înlocuit atomic: $REL = ${want:0:12} (înainte ${cur:0:12}); atribute după: $(/bin/ls -lOd "$target" | /usr/bin/awk '{print $1, $3, $4, $5}') (semnătura mod/proprietar/grup/flags/ACL/xattr identică cu cea de dinainte)"
  return 0
}

# ---- atribute, inventare, restaurare (aceleași funcții pentru discul real și pentru autotestul mecanic) ----
attr_sig() {  # CALE -> semnătură deterministă: mod, proprietar:grup, flags, ACL, xattr (fără mărime/mtime)
  local p=$1 n
  /usr/bin/stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$p" 2>/dev/null
  /bin/ls -ldeO "$p" 2>/dev/null | /usr/bin/grep -E '^ [0-9]+: ' | /usr/bin/sed 's/^/acl /'
  /usr/bin/xattr "$p" 2>/dev/null | /usr/bin/sort | while read -r n; do
    printf 'xattr %s %s\n' "$n" "$(/usr/bin/xattr -px "$n" "$p" 2>/dev/null | /usr/bin/tr -d ' \n' | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-16)"
  done
}
copy_attrs() {  # SURSĂ DESTINAȚIE: proprietar, mod, xattr, flags (în această ordine; flags la urmă)
  local s=$1 d=$2 n v f
  /usr/sbin/chown "$(/usr/bin/stat -f '%u:%g' "$s")" "$d" || return 1
  /bin/chmod "$(/usr/bin/stat -f '%Lp' "$s")" "$d" || return 1
  /usr/bin/xattr -c "$d" 2>/dev/null
  /usr/bin/xattr "$s" 2>/dev/null | while read -r n; do
    v=$(/usr/bin/xattr -px "$n" "$s" | /usr/bin/tr -d ' \n'); /usr/bin/xattr -wx "$n" "$v" "$d" || exit 1
  done || return 1
  f=$(/usr/bin/stat -f '%Sf' "$s"); [[ -z $f || $f == - ]] || /usr/bin/chflags "$f" "$d" || return 1
  return 0
}
hao_sigs() {  # MONTARE -> semnăturile de atribute ale directorului /usr/lib/hao și ale fiecărei intrări
  local m=$1 p
  echo '[usr/lib/hao]'; attr_sig "$m/usr/lib/hao"
  /usr/bin/find "$m/usr/lib/hao" -mindepth 1 2>/dev/null | /usr/bin/sort | while IFS= read -r p; do echo "[${p#"$m"/}]"; attr_sig "$p"; done
}
tree_inv() {  # DIR PREFIX -> .meta (tip, mărime, mod, proprietar, flags), .sha (sha256 pentru fișierele <512 MB), .big (mărime|mtime|cale pentru fișierele ≥512 MB: FĂRĂ hash complet, la ordinul proprietarului)
  ( cd "$1" && /usr/bin/find . \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%Sp|%u:%g|%Sf' 2>/dev/null | /usr/bin/sort ) > "$2.meta"
  ( cd "$1" && /usr/bin/find . -type f -size -512M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 ) > "$2.sha"
  ( cd "$1" && /usr/bin/find . -type f -size +511M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%z|%m|%N' 2>/dev/null | /usr/bin/sort ) > "$2.big"
}
tree_backup() {  # DIR TAR -> arhivă cu fișierele și legăturile < 512 MB (imaginile Cryptex mari doar se hash-uiesc)
  ( cd "$1" && /usr/bin/find . \( -type l -o \( -type f -size -512M \) \) -print0 | /usr/bin/tar -c -p -n -f "$2" --null -T - 2>/dev/null )
}
tree_restore() {  # DIR TAR PREFIX_ÎNAINTE -> rescrie fișierele din arhivă, apoi șterge fișierele apărute după backup
  ( cd "$1" && /usr/bin/tar -x -p -f "$2" ) || return 1
  ( cd "$1" && /usr/bin/find . -type f 2>/dev/null | /usr/bin/sort ) > "$TMPD/rs.now"
  { /usr/bin/sed -E 's/^[0-9a-f]{64}  //' "$3.sha"; /usr/bin/sed -E 's/^[0-9]+\|[0-9]+\|//' "$3.big"; } | /usr/bin/sort > "$TMPD/rs.before"
  /usr/bin/comm -13 "$TMPD/rs.before" "$TMPD/rs.now" | while IFS= read -r f; do [[ -n $f ]] && /bin/rm -f "$1/$f"; done
  return 0
}
tree_cmp() {  # PREFIX_A PREFIX_B -> 0 dacă identice (meta și sha); altfel afișează primele diferențe
  local r=0
  /usr/bin/diff "$1.meta" "$2.meta" > "$TMPD/tc.meta" || r=1
  /usr/bin/diff "$1.sha" "$2.sha" > "$TMPD/tc.sha" || r=1
  /usr/bin/diff "$1.big" "$2.big" >> "$TMPD/tc.sha" || r=1
  [[ $r == 0 || ${3:-} == q ]] || { log '    diferențe (meta):'; /usr/bin/head -8 "$TMPD/tc.meta" | /usr/bin/sed 's/^/      /' | /usr/bin/tee -a "$report"; log '    diferențe (sha):'; /usr/bin/head -8 "$TMPD/tc.sha" | /usr/bin/sed 's/^/      /' | /usr/bin/tee -a "$report"; }
  return $r
}
mech_tree() {  # autotest: inventar + backup + stricare + restaurare pe un director sintetic
  local w g rc=0; w=$(/usr/bin/mktemp -d /private/tmp/gg-k1mech.XXXXXX) || return 1; g="$w/g"
  /bin/mkdir -p "$g/a b/c" "$g/d"
  printf 'uno\n' > "$g/f1"; printf 'doi\n' > "$g/a b/f2"; printf 'trei\n' > "$g/a b/c/f3"; /bin/ln -s f1 "$g/lnk"
  tree_inv "$g" "$w/b"; tree_backup "$g" "$w/b.tar" || rc=1
  printf 'MODIF\n' > "$g/f1"; /bin/rm -f "$g/a b/f2"; printf 'nou\n' > "$g/d/extra"; /bin/chmod 600 "$g/a b/c/f3"; printf 'x\n' > "$g/a b/nou2"
  tree_inv "$g" "$w/m"; tree_cmp "$w/b" "$w/m" q && { log '    autotest: stricarea NU a fost detectată ✗'; rc=1; }
  tree_restore "$g" "$w/b.tar" "$w/b" || rc=1
  tree_inv "$g" "$w/a"; tree_cmp "$w/b" "$w/a" || rc=1
  /bin/rm -rf "$w"; return $rc
}
mech_attr() {  # autotest: copy_attrs + attr_sig (mod, xattr, flags) pe fișiere sintetice
  local w s d rc=0; w=$(/usr/bin/mktemp -d /private/tmp/gg-k1mech.XXXXXX) || return 1; s="$w/s"; d="$w/t"
  printf 'x' > "$s"; /bin/chmod 755 "$s"; /usr/bin/xattr -w com.gg.test uno "$s"; /usr/bin/chflags hidden "$s"; printf 'y' > "$d"
  copy_attrs "$s" "$d" || rc=1
  [[ "$(attr_sig "$s")" == "$(attr_sig "$d")" ]] || { log '    semnături de atribute diferite după copy_attrs ✗'; rc=1; }
  /usr/bin/chflags nohidden "$s" "$d" 2>/dev/null; /bin/rm -rf "$w"; return $rc
}
mech_test() { mech_tree && mech_attr; }
pb_mp() { PBMP=$(/usr/sbin/diskutil info "$PBDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); }
pb_mount() {  # montează Preboot doar-citire dacă nu e montat; setează PBMP
  pb_mp; if [[ -z $PBMP || ! -d $PBMP ]]; then /usr/sbin/diskutil mount readOnly "$PBDEV" >/dev/null 2>&1 && PB_BY_US=1; pb_mp; fi
  [[ -n $PBMP && -d $PBMP ]] && { [[ -z $PBGNAME ]] || PBG="$PBMP/$PBGNAME"; }
}
pb_release() { if [[ $PB_BY_US == 1 ]]; then /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1; PB_BY_US=0; PBMP=""; fi; return 0; }
pb_rw() {  # Preboot montat citire-scriere (doar pentru restaurare în compensare)
  pb_release; pb_mp
  if [[ -z $PBMP || ! -d $PBMP ]]; then /usr/sbin/diskutil mount "$PBDEV" >/dev/null 2>&1 && PB_BY_US=1; pb_mp; fi
  /sbin/mount -uw "$PBMP" >/dev/null 2>&1; [[ -n $PBMP && -d $PBMP ]] && { [[ -z $PBGNAME ]] || PBG="$PBMP/$PBGNAME"; }
}
pb_group() {  # setează PBG = directorul grupului de volume din Preboot (exact unul, altfel eșec cu listă)
  local d b cands=() near
  for d in "$PBMP"/*/; do b=$(/usr/bin/basename "$d"); [[ $b =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$ ]] && cands+=("$b"); done
  log "  directoare UUID în Preboot: ${cands[*]:-niciunul}"
  near=$(/usr/sbin/diskutil apfs listVolumeGroups 2>/dev/null | /usr/bin/grep -i -B12 -A12 "$vuuid")
  local pick=() c
  for c in "${cands[@]:-}"; do [[ -n $c ]] || continue
    if [[ $(printf "%s" "$c" | /usr/bin/tr a-f A-F) == "$(printf "%s" "$vuuid" | /usr/bin/tr a-f A-F)" ]] || printf '%s\n' "$near" | /usr/bin/grep -qi "$c"; then pick+=("$c"); fi
  done
  if [[ ${#pick[@]} == 0 && ${#cands[@]} == 1 ]]; then pick=("${cands[0]}"); log '  (un singur director UUID în Preboot: folosit ca grup)'; fi
  [[ ${#pick[@]} == 1 ]] || { log "  grupul nu e determinabil (potriviri: ${pick[*]:-0}). listVolumeGroups:"; /usr/sbin/diskutil apfs listVolumeGroups 2>&1 | /usr/bin/head -30 | /usr/bin/tee -a "$report"; return 1; }
  PBGNAME=${pick[0]}; PBG="$PBMP/$PBGNAME"; [[ -d $PBG ]]
}
oc_list() {  # INVENTAR_META -> căile (relative) ale fișierelor legate de OCLP/PSP/OpenCore/Dortania/patcher (în afara /usr/lib/hao)
  /usr/bin/grep -iE '(oclp|opencore|dortania|patcher|(^|[/_. -])psp([/_. -]|$))' "$1" | /usr/bin/grep -F '|Regular File|' | /usr/bin/awk -F'|' '$3+0<209715200{print $1}' | /usr/bin/grep -v '^\./usr/lib/hao' | /usr/bin/sort | /usr/bin/head -20000
}
oc_hash() {  # MONTARE LISTA -> sha256 pentru fiecare cale din listă
  ( cd "$1" && /usr/bin/tr '\n' '\0' < "$2" | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 )
}
cdh() { /usr/bin/codesign -dvvv "$1" 2>&1 | /usr/bin/awk -F= '/^CDHash=/{print $2; exit}'; }
jrn() { printf '%s %s\n' "$(/bin/date '+%T')" "$*" >> "$CK/journal.txt"; printf '%s\n' "$1" > "$CK/stare.txt"; }
umount_tmp() { [[ -f $TMPD/mounts ]] && while read -r m; do [[ -n $m && -d $m ]] && { /sbin/umount "$m" >/dev/null 2>&1; /bin/rmdir "$m" 2>/dev/null; }; done < "$TMPD/mounts"; : > "$TMPD/mounts"; return 0; }

# ---- K1: adăugare atomică a unui fișier NOU în /usr/lib/hao, cu atributele identității (proprietar, mod, xattr, flags) ----
add_new() {  # MOUNT SRC SHA REL_ȚINTĂ
  local m=$1 src=$2 want=$3 rel=$4 t; local target="$m/$rel" ref="$m/$REL"
  [[ -f $src && $(sha "$src") == "$want" ]] || { log "  sursa $src nu are hash-ul așteptat"; return 1; }
  [[ ! -e $target ]] || { [[ $(sha "$target") == "$want" ]] && { log "  $rel există deja cu hash-ul corect"; return 0; }; log "  $rel există deja cu alt conținut — nu suprascriu"; return 1; }
  t=$(/usr/bin/mktemp "$m/usr/lib/hao/.gg-k1-XXXXXX") || { log '  nu pot crea fișierul temporar'; return 1; }
  /bin/cat "$src" > "$t" && copy_attrs "$ref" "$t" || { log '  nu pot copia atributele identității pe temporar'; /bin/rm -f "$t"; return 1; }
  [[ $(sha "$t") == "$want" ]] || { log '  copia temporară are alt hash'; /bin/rm -f "$t"; return 1; }
  [[ $(attr_sig "$t") == "$(attr_sig "$ref")" ]] || { log '  atributele temporarului diferă de ale identității'; /bin/rm -f "$t"; return 1; }
  /bin/mv -n "$t" "$target" || { /bin/rm -f "$t"; return 1; }
  [[ -e $t ]] && { /bin/rm -f "$t"; log "  $rel a apărut între timp — nu suprascriu"; return 1; }
  /bin/sync
  [[ $(sha "$target") == "$want" ]] || { log '  după mv hash-ul nu coincide'; return 1; }
  log "  adăugat: $rel = ${want:0:12} ; atribute: $(/bin/ls -lOd "$target" | /usr/bin/awk '{print $1, $3, $4, $5}') ; codesign: $(/usr/bin/codesign --verify --strict "$target" >/dev/null 2>&1 && echo ok || echo 'nesemnat/nestrict (x86_64, ca în A/B)')"
  return 0
}
remove_new() {  # MOUNT REL SHA: scoate doar fișierul pe care l-am adăugat (hash verificat)
  local f="$1/$2"; [[ -e $f ]] || return 0
  [[ $(sha "$f") == "$3" ]] || { log "  $2 are alt conținut decât cel adăugat — nu îl șterg"; return 1; }
  /bin/rm -f "$f" && log "  scos: $2" ; [[ ! -e $f ]]
}
rootto() {  # DEV -> UUID|true/false pe linie
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TMPD/ls.plist" 2>&1
  /usr/bin/plutil -p "$TMPD/ls.plist" 2>/dev/null | /usr/bin/awk '/"RootTo"/{r=$3} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" r}'
}
compensate() {  # MOTIV — doar pentru eșec ÎNAINTE de bless (niciun snapshot nou): volumul viu revine la g2; Preboot regenerat din g2 dacă updatePreboot a rulat
  [[ ${COMP_DONE:-0} == 1 ]] && return 0; COMP_DONE=1
  log ''; log "=== COMPENSARE (oprire înainte de crearea snapshotului): $1 ==="
  local ok=1
  umount_tmp
  /sbin/mount -uw "$mpt" >/dev/null 2>&1
  remove_new "$mpt" "$REL_K" "$KSHA" || ok=0
  remove_new "$mpt" "$REL_L" "$LOW_SHA" || ok=0
  /bin/rm -f "$mpt"/usr/lib/hao/.gg-k1-* 2>/dev/null
  local cur; cur=$(sha "$mpt/$REL" 2>/dev/null)
  [[ $cur == "$G2_SHA" ]] || do_swap "$mpt" "$G2SRC" "$G2_SHA" "$K1_SHA" "$G2_SHA" || ok=0
  [[ $(sha "$mpt/$REL") == "$G2_SHA" ]] && log '  volum viu: identitate g2 ✓' || { log '  volum viu: identitatea NU este g2 ✗'; ok=0; }
  if [[ $STAGE == preboot ]]; then
    pb_release; /usr/sbin/diskutil apfs updatePreboot "$DEV" >>"$report" 2>&1; log "  updatePreboot din nou, cu g2 în volumul viu (ca la Finalizarea R3): rc=$?"
  fi
  rootto "$DEV" > "$TMPD/rt.c"
  /usr/bin/cmp -s "$CK/rootto-inainte.txt" "$TMPD/rt.c" && log '  snapshoturi și RootTo: exact ca înainte (8020E1F3 selectat) ✓' || { log '  snapshoturi/RootTo diferă de cele de dinainte ✗'; /usr/bin/diff "$CK/rootto-inainte.txt" "$TMPD/rt.c" | /usr/bin/tee -a "$report"; ok=0; }
  local e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
  [[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
  [[ $ok == 1 ]] && log 'GG_K1_STARE_FINALA=G2_RESTAURAT (volum viu = g2, 8020E1F3 selectat, niciun snapshot nou). Discul pornește ca înainte.' || log 'GG_K1_STARE_FINALA=INTERMEDIARA — NU porni MacBook-ul; trimite raportul.'
  TX=closed; jrn "COMPENSAT ok=$ok"; COMP_OK=$ok
}
on_exit() { if [[ ${TX:-none} == open && ${COMP_DONE:-0} == 0 ]]; then compensate 'ieșire neașteptată'; fin; fi; cleanup; }
trap on_exit EXIT
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
die() { log "OPRIT: $*"; if [[ ${TX:-none} == open ]]; then compensate "$*"; elif [[ ${TX:-none} == rollback ]]; then log 'Rollback întrerupt: volumul viu poate fi parțial; snapshotul 8020E1F3 (g2) rămâne selectat dacă bless nu a rulat. Trimite raportul.'; elif [[ ${TX:-none} == snapshot ]]; then log 'Snapshotul nou a fost deja creat: NU se șterge nimic automat (lecția R3, -69863). Trimite raportul; rollback-ul este pregătit.'; else log 'Nimic nu a fost scris pe disc.'; fi; fin; exit 3; }

log "=== GG-METAL-KEPLER-R1 $MODE $(/bin/date '+%F %T %z') ==="
log ''; log '--- [0] candidatul construit (GG-METAL-KEPLER-R1-Construire.command) ---'
[[ -f $K1 && $(sha "$K1") == "$K1_SHA" ]] || die "identitatea K1 lipsește sau are alt hash ($K1). Rulează întâi Construire."
[[ -f $LW && $(sha "$LW") == "$LOW_SHA" ]] || die 'lowererul din build lipsește sau are alt hash.'
[[ -f $KL ]] || die 'libGGKeplerFramebuffer.dylib lipsește din build.'
[[ -f $G2SRC && $(sha "$G2SRC") == "$G2_SHA" ]] || die "copia g2 pentru compensare/rollback lipsește sau are alt hash ($G2SRC)."
KSHA=$(sha "$KL")
nmx=$(/usr/bin/xcrun --find nm 2>/dev/null || echo /usr/bin/nm)
"$nmx" -U "$KL" 2>/dev/null | /usr/bin/grep -q '_OBJC_CLASS_\$_GGK1FBState$' || die 'biblioteca Kepler nu are clasa redenumită GGK1FBState (rulează Construire actualizat).'
"$nmx" -U "$KL" 2>/dev/null | /usr/bin/grep -q '_OBJC_CLASS_\$_FBState$' && die 'biblioteca Kepler definește încă FBState (coliziune cu lowererul).'
/usr/bin/strings -a "$KL" | /usr/bin/grep -qx 'MTLIGAccelDevice' || die 'biblioteca Kepler nu conține refuzul pentru clasa Intel.'
log "K1 identitate ${K1_SHA:0:12} ✓; Kepler ${KSHA:0:12} (GGK1FBState, refuz Intel) ✓; lowerer ${LOW_SHA:0:12} ✓; g2 pentru revenire ${G2_SHA:0:12} ✓"
mech_test || die 'autotestul mecanismelor a eșuat.'
log 'autotest mecanisme (inventar, restaurare, atribute): ✓'

log ''; log '--- [A] discul: volumul care conține 8020E1F3 ---'
all_vols() { /usr/sbin/diskutil list 2>/dev/null | /usr/bin/awk '{print $NF}' | /usr/bin/grep -E '^disk[0-9]+s[0-9]+$' | /usr/bin/sort -u; }
found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$BOOT_SNAP_UUID" && found+=("$d"); done
if [[ ${#found[@]} == 0 ]]; then
  for d in $(all_vols); do vn=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Volume Name/{print $2; exit}'); [[ $vn == "$VOL_NAME" ]] || continue
    mp0=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); [[ -z $mp0 ]] && /usr/sbin/diskutil mount readOnly "$d" >/dev/null 2>&1 && RODEVS+=("$d"); done
  found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$BOOT_SNAP_UUID" && found+=("$d"); done
fi
[[ ${#found[@]} == 1 ]] || die "găsit ${#found[@]} volume cu 8020E1F3 (așteptat 1). Discul Golden e atașat la iMac?"
DEV=${found[0]}; info=$(/usr/sbin/diskutil info "$DEV" 2>&1)
vname=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume Name/{print $2}'); vuuid=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume UUID/{print $2; exit}')
cont=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/APFS Container:/{print $2; exit}')
log "țintă: /dev/$DEV '$vname' UUID=$vuuid container=$cont"
[[ $vname == "$VOL_NAME" ]] || die "numele volumului ('$vname') ≠ $VOL_NAME."
rootdev=$(/usr/sbin/diskutil info / 2>/dev/null | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
[[ -n $rootdev && $(bdisk "$rootdev") != "$(bdisk "$DEV")" ]] || die 'ținta este pe discul iMac-ului.'
TOKEN=$(printf '%s' "$K1_SHA:$KSHA:$LOW_SHA:$BOOT_SNAP_UUID:$vuuid:k1-aplicare" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
RTOKEN=$(printf '%s' "$G2_SHA:$BOOT_SNAP_UUID:$vuuid:k1-rollback" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
rootto "$DEV" > "$TMPD/rt.now"
log "snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.now" | /usr/bin/tr -d ' '); RootTo=true: $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1 | /usr/bin/tr '\n' ' ')"
log "bless --info: $(/usr/sbin/bless --info --mount "/Volumes/$VOL_NAME" 2>&1 | /usr/bin/grep -i snapshot | /usr/bin/head -1)"
mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
if [[ -z $mpt || ! -d $mpt ]]; then /usr/sbin/diskutil mount "$DEV" >/dev/null 2>&1; mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); fi
[[ -n $mpt && -d $mpt ]] || die "nu pot monta /dev/$DEV."; LIVEDEV=$DEV
log "volum viu: $mpt ($(/sbin/mount | /usr/bin/grep "^/dev/$DEV " | /usr/bin/sed 's/.*(//; s/)$//'))"
ps=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -i 'Physical Store' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
whole=$(bdisk "$ps"); efi="${whole}s1"
[[ -n $whole ]] && /usr/sbin/diskutil info "$efi" 2>/dev/null | /usr/bin/grep -qi 'EFI' && efisha=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
log "EFI /dev/$efi sha256 = ${efisha:-necitibil}"
PBDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Preboot\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
[[ -n $PBDEV ]] || die 'nu găsesc Preboot.'; pb_mount || die 'nu pot monta Preboot doar-citire.'; pb_group || die 'grupul Preboot nedeterminat.'
log "Preboot: /dev/$PBDEV grup $PBG"

log ''; log '--- [B] starea: 8020E1F3 și volumul viu ---'
sm=$(mnt_snap "$DEV" "$BOOT_SNAP_NAME") || die 'nu pot monta 8020E1F3 doar-citire.'
bs=$(sha "$sm/$REL"); ls_=$(sha "$mpt/$REL")
log "identitate: 8020E1F3=${bs:0:12} viu=${ls_:0:12} (g2=${G2_SHA:0:12}, K1=${K1_SHA:0:12})"
[[ $bs == "$G2_SHA" ]] || die '8020E1F3 nu conține g2.'
for r in "$REL_K" "$REL_L"; do [[ -e $sm/$r ]] && die "8020E1F3 conține deja $r."; done
log 'componente protejate în 8020E1F3:'; verify_protected "$sm" || die 'componentă protejată diferită în 8020E1F3.'
log 'componente protejate în volumul viu:'; verify_protected "$mpt" || die 'componentă protejată diferită în volumul viu.'

if [[ $MODE == --preflight || $MODE == --apply ]]; then
  [[ $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1) == "$BOOT_SNAP_UUID" && $(/usr/bin/grep -c '|true$' "$TMPD/rt.now") == 1 ]] || die 'RootTo nu este exclusiv 8020E1F3.'
  [[ $ls_ == "$G2_SHA" ]] || die 'volumul viu nu conține g2.'
  for r in "$REL_K" "$REL_L"; do [[ -e $mpt/$r ]] && die "volumul viu conține deja $r."; done
  [[ $MODE == --apply ]] && CK="$OUT/tranzactie-$stamp"; /bin/mkdir -p "$CK"; REF=$CK
  echo "$efisha" > "$CK/efi.sha256"; cp "$TMPD/rt.now" "$CK/rootto-inainte.txt"; snaps "$DEV" > "$CK/snapshots-inainte.txt"
  log 'inventar de metadate 8020E1F3 (1–3 min)...'; meta_tree "$sm" "$CK/meta-8020E1F3.txt"; log "  $(/usr/bin/wc -l < "$CK/meta-8020E1F3.txt" | /usr/bin/tr -d ' ') intrări"
  meta_tree "$mpt" "$TMPD/meta-viu.txt"; /usr/bin/diff "$CK/meta-8020E1F3.txt" "$TMPD/meta-viu.txt" | /usr/bin/grep '^[<>]' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store)' > "$TMPD/lv.txt"
  log "volum viu față de 8020E1F3: $(/usr/bin/grep -c . "$TMPD/lv.txt") diferențe (așteptat 0, ca după Finalizarea R3)"; /usr/bin/head -6 "$TMPD/lv.txt" | /usr/bin/tee -a "$report"
  [[ $(/usr/bin/grep -c . "$TMPD/lv.txt") == 0 ]] || die 'volumul viu nu este identic cu 8020E1F3.'
  hao_sigs "$sm" > "$CK/hao-sigs-8020E1F3.txt"; hao_sigs "$mpt" > "$CK/hao-sigs-viu.txt"
  /usr/bin/cmp -s "$CK/hao-sigs-8020E1F3.txt" "$CK/hao-sigs-viu.txt" && log 'atribute /usr/lib/hao: identice 8020E1F3/viu ✓' || die 'atributele /usr/lib/hao diferă.'
  log "atributele identității (copiate pe fișierele noi): $(attr_sig "$mpt/$REL" | /usr/bin/tr '\n' ';')"
  tc="$sm/usr/lib/hao/trusted-cdhashes"
  for f in "$G2SRC" "$K1" "$KL" "$LW"; do h=$(cdh "$f"); log "  cdhash $(/usr/bin/basename "$f"): ${h:-nesemnat} (în trusted-cdhashes: $([[ -n $h ]] && /usr/bin/grep -aqi "${h:0:40}" "$tc" && echo 1 || echo 0))"; done
  log '  (g2 nu figurează în listă și pornește/încarcă; aceeași situație pentru fișierele K1)'
  log 'Preboot: inventar (fișierele <512 MB cu hash; imaginile Cryptex mari doar nume+mărime+mtime, FĂRĂ hash complet, la ordinul proprietarului) + copie...'
  tree_inv "$PBG" "$CK/preboot-inainte"; tree_backup "$PBG" "$CK/preboot-nemedia.tar" || die 'nu pot salva Preboot.'
  { /usr/bin/grep -i cryptex "$CK/preboot-inainte.sha"; /usr/bin/grep -i cryptex "$CK/preboot-inainte.big"; } > "$CK/cryptex-inainte.txt"
  log "  Preboot: $(/usr/bin/wc -l < "$CK/preboot-inainte.meta" | /usr/bin/tr -d ' ') intrări; Cryptex: $(/usr/bin/wc -l < "$CK/cryptex-inainte.txt" | /usr/bin/tr -d ' ') fișiere"
  oc_list "$CK/meta-8020E1F3.txt" > "$CK/oclp-lista.txt"; oc_hash "$sm" "$CK/oclp-lista.txt" > "$CK/oclp-sha-inainte.txt"
  log "OCLP/PSP/patcher (după nume): $(/usr/bin/wc -l < "$CK/oclp-lista.txt" | /usr/bin/tr -d ' ') fișiere cu hash salvat"
fi
if [[ $MODE == --preflight ]]; then
  log ''; log 'GG_K1_PREFLIGHT=PASS (nimic scris; referințele salvate în '"$CK"')'
  log "TOKEN aplicare : $TOKEN   (doar cu autorizarea proprietarului)"
  log "TOKEN rollback : $RTOKEN"
  log "Aplicare : bash ~/Desktop/Golden/GG-METAL-KEPLER-R1-Aplicare.command --apply --approve $TOKEN"
  log "Rollback : bash ~/Desktop/Golden/GG-METAL-KEPLER-R1-Aplicare.command --rollback --approve $RTOKEN"
  fin; exit 0
fi
if [[ $MODE == --verify || $MODE == --rollback ]]; then
  [[ -f $OUT/ultima-tranzactie.txt ]] && REF=$(/bin/cat "$OUT/ultima-tranzactie.txt") || die 'nu există o tranzacție K1 înregistrată.'
  log "referința „înainte”: $REF"
fi

log ''
if [[ $MODE == --apply ]]; then
  [[ $APPROVE == "$TOKEN" ]] || die 'tokenul de aprobare lipsește sau nu corespunde (cel din --preflight).'
  echo "$CK" > "$OUT/ultima-tranzactie.txt"; TX=open; COMP_DONE=0; jrn INCEPUT
  log '--- [C] APLICARE (eșec înainte de bless → compensare automată la g2) ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  do_swap "$mpt" "$K1" "$K1_SHA" "$G2_SHA" || die 'înlocuirea identității a eșuat.'
  add_new "$mpt" "$KL" "$KSHA" "$REL_K" || die 'adăugarea libGGKeplerFramebuffer a eșuat.'
  add_new "$mpt" "$LW" "$LOW_SHA" "$REL_L" || die 'adăugarea lowererului a eșuat.'
  jrn FISIERE_OK
elif [[ $MODE == --rollback ]]; then
  [[ $APPROVE == "$RTOKEN" ]] || die 'tokenul de rollback lipsește sau nu corespunde.'
  log '--- [C] ROLLBACK la g2 ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  TX=rollback
  KSHA_LIVE=$(sha "$mpt/$REL_K" 2>/dev/null); remove_new "$mpt" "$REL_K" "${KSHA_LIVE:-x}" || die 'nu pot scoate libGGKeplerFramebuffer.'
  remove_new "$mpt" "$REL_L" "$LOW_SHA" || die 'nu pot scoate lowererul.'
  [[ $(sha "$mpt/$REL") == "$G2_SHA" ]] || do_swap "$mpt" "$G2SRC" "$G2_SHA" "$K1_SHA" || die 'readucerea g2 a eșuat.'
fi
if [[ $MODE == --apply || $MODE == --rollback ]]; then
  log '--- [D] updatePreboot + bless --create-snapshot (procedura R3: a dat 8020E1F3 bootabil) ---'
  snaps "$DEV" > "$TMPD/snaps-pre-D.txt"
  STAGE=preboot; [[ $MODE == --apply ]] && jrn PREBOOT_IN_LUCRU
  pb_release; /usr/sbin/diskutil apfs updatePreboot "$DEV" >>"$report" 2>&1; uprc=$?; log "  updatePreboot rc=$uprc"
  [[ $uprc == 0 ]] || die "updatePreboot a eșuat (rc=$uprc)."
  /usr/sbin/bless --folder "$mpt/System/Library/CoreServices" --bootefi --create-snapshot >>"$report" 2>&1; brc=$?; log "  bless rc=$brc"
  newsnap=$(/usr/bin/comm -13 <(/usr/bin/cut -d'|' -f1 "$TMPD/snaps-pre-D.txt" | /usr/bin/sort) <(snaps "$DEV" | /usr/bin/cut -d'|' -f1 | /usr/bin/sort))
  if [[ -n $newsnap ]]; then TX=snapshot; jrn "SNAPSHOT $newsnap"; fi
  [[ $brc == 0 ]] || die "bless a eșuat (rc=$brc)."
  log "  snapshot nou: $newsnap"
fi

log ''; log '--- [E] VERIFICARE ---'
ok=1
rootto "$DEV" > "$TMPD/rt.after"
rt=$(/usr/bin/grep '|true$' "$TMPD/rt.after" | /usr/bin/cut -d'|' -f1)
log "RootTo=true: ${rt:-niciunul}; snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.after" | /usr/bin/tr -d ' ')"
[[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.after") == 1 && -n $rt && $rt != "$BOOT_SNAP_UUID" ]] && log '  RootTo = snapshot nou (nu 8020E1F3) ✓' || { log '  RootTo nu indică exclusiv un snapshot nou ✗'; ok=0; }
for u in "$BOOT_SNAP_UUID" "$OLD_SNAP_UUID"; do /usr/bin/grep -q "^$u|" "$TMPD/rt.after" && log "  păstrat: $u ✓" || { log "  LIPSEȘTE $u ✗"; ok=0; }; done
/usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.after" | /usr/bin/sort) | /usr/bin/grep -q . && { log '  un snapshot de dinainte lipsește ✗'; ok=0; } || log '  niciun snapshot de dinainte șters ✓'
rname=$(snaps "$DEV" | /usr/bin/grep "^$rt|" | /usr/bin/cut -d'|' -f2)
ns=$(mnt_snap "$DEV" "$rname") || { log '  nu pot monta snapshotul RootTo ✗'; ok=0; }
if [[ -n ${ns:-} ]]; then
  if [[ $MODE == --rollback ]]; then wid=$G2_SHA; else wid=$K1_SHA; fi
  [[ $(sha "$ns/$REL") == "$wid" ]] && log "  identitatea în $rt = ${wid:0:12} ✓" || { log "  identitatea în $rt ≠ ${wid:0:12} ✗"; ok=0; }
  if [[ $MODE == --rollback ]]; then
    for r in "$REL_K" "$REL_L"; do [[ -e $ns/$r ]] && { log "  $r încă prezent ✗"; ok=0; } || log "  $r absent ✓"; done
  else
    [[ $(sha "$ns/$REL_K" 2>/dev/null) == "$(sha "$KL")" ]] && log "  libGGKeplerFramebuffer = ${KSHA:0:12} ✓" || { log '  libGGKeplerFramebuffer lipsă/diferit ✗'; ok=0; }
    [[ $(sha "$ns/$REL_L" 2>/dev/null) == "$LOW_SHA" ]] && log "  libmetal-framebuffer = ${LOW_SHA:0:12} ✓" || { log '  lowerer lipsă/diferit ✗'; ok=0; }
    for r in "$REL_K" "$REL_L"; do [[ $(attr_sig "$ns/$r") == "$(attr_sig "$ns/$REL")" ]] && log "  atribute $r = ale identității ✓" || { log "  atribute $r diferite ✗"; ok=0; }; done
  fi
  log '  componente protejate:'; verify_protected "$ns" || ok=0
  meta_tree "$ns" "$TMPD/meta-nou.txt"
  /usr/bin/diff "$REF/meta-8020E1F3.txt" "$TMPD/meta-nou.txt" | /usr/bin/grep '^[<>]' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)' > "$TMPD/d.txt"
  /usr/bin/grep -v -- '\./usr/lib/hao/' "$TMPD/d.txt" > "$TMPD/out.txt"
  /usr/bin/grep -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$TMPD/out.txt" > "$TMPD/bless.txt"
  /usr/bin/grep -v -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$TMPD/out.txt" > "$TMPD/other.txt"
  log "  diferențe față de 8020E1F3: în /usr/lib/hao $(/usr/bin/grep -c -- '\./usr/lib/hao/' "$TMPD/d.txt"); artefacte bless în CoreServices (informativ, ca la 8020E1F3) $(/usr/bin/grep -c . "$TMPD/bless.txt"); ALTELE $(/usr/bin/grep -c . "$TMPD/other.txt") (așteptat 0)"
  /usr/bin/grep -- '\./usr/lib/hao/' "$TMPD/d.txt" | /usr/bin/head -8 | /usr/bin/tee -a "$report"; /usr/bin/head -6 "$TMPD/bless.txt" | /usr/bin/tee -a "$report"; /usr/bin/head -10 "$TMPD/other.txt" | /usr/bin/tee -a "$report"
  [[ $(/usr/bin/grep -c . "$TMPD/other.txt") == 0 ]] || ok=0
  oc_hash "$ns" "$REF/oclp-lista.txt" > "$TMPD/oclp-dupa.txt"
  /usr/bin/cmp -s "$REF/oclp-sha-inainte.txt" "$TMPD/oclp-dupa.txt" && log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$TMPD/oclp-dupa.txt" | /usr/bin/tr -d ' ') fișiere identice ✓" || { log '  OCLP/PSP/patcher diferit ✗'; ok=0; }
fi
pb_mount && if [[ -d ${PBG:-} ]]; then
  tree_inv "$PBG" "$TMPD/pb-dupa"; { /usr/bin/grep -i cryptex "$TMPD/pb-dupa.sha"; /usr/bin/grep -i cryptex "$TMPD/pb-dupa.big"; } > "$TMPD/cx.txt"
  /usr/bin/cmp -s "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" && log '  Cryptex: identic (nume+mărime+mtime la imaginile mari, hash la rest; FĂRĂ rehash complet) ✓' || { log '  Cryptex diferit ✗'; /usr/bin/diff "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" | /usr/bin/head -6 | /usr/bin/tee -a "$report"; ok=0; }
  tree_cmp "$REF/preboot-inainte" "$TMPD/pb-dupa" q && log '  restul Preboot: identic' || { log '  restul Preboot: regenerat de updatePreboot (informativ, ca la R3):'; /usr/bin/diff "$REF/preboot-inainte.sha" "$TMPD/pb-dupa.sha" | /usr/bin/head -8 | /usr/bin/tee -a "$report"; }
fi
[[ $(sha "$sm/$REL") == "$G2_SHA" && ! -e $sm/$REL_K ]] && log '  8020E1F3 intact (g2, fără fișiere K1) = referința de rollback ✓' || { log '  8020E1F3 s-a schimbat ✗'; ok=0; }
e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
[[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
if [[ $ok == 1 ]]; then
  case $MODE in
    --apply) TX=committed; jrn COMMIS; log "GG_K1_APLICARE=PASS (K1 în snapshotul nou $rt, selectat pentru pornire; 8020E1F3 g2 și B3A1398D păstrate; OCLP/PSP/EFI/Cryptex neschimbate). Pasul următor: ejectează discul, pune-l în MacBook, pornește, apoi proba izolată și verificarea vizuală. Rollback: --rollback --approve $RTOKEN";;
    --rollback) log "GG_K1_ROLLBACK=PASS (g2 în snapshotul nou $rt)";;
    --verify) log 'GG_K1_VERIFY=PASS';;
  esac
else
  [[ $MODE == --apply ]] && { TX=snapshot; jrn ABATERI; log "GG_K1_APLICARE=CU_ABATERI — snapshotul nou NU se șterge automat; NU porni MacBook-ul înainte de a trimite raportul. Rollback: --rollback --approve $RTOKEN"; }
  [[ $MODE != --apply ]] && log "GG_K1_${MODE#--}=FAIL"
fi
fin; [[ $ok == 1 ]]; exit $?
