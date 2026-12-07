#!/bin/bash
# GG-ICON-PERSISTENCE-R1 — APLICARE TRANZACȚIONALĂ K1c pe discul Golden atașat la iMac (procedura R3 corectată, ca la K1 și K1b).
# Scrie DOAR un fișier pe volumul de sistem GoldenGate-E-R6:
#   /usr/lib/hao/libGGKeplerFramebuffer.dylib   K1b 76a9341a… -> K1c (încarcă întâi driverul Intel și păstrează cârligele Intel ale lowererului)
# Identitatea K1 (2de9bb6b…) și lowererul (50d01dad…) rămân neschimbate. Apoi updatePreboot + bless --create-snapshot.
# NU atinge: OCLP, PSP, macOS original, EFI, Data, cache-uri, shared cache, Cryptex, KC. Nu șterge niciun snapshot.
# Referințe păstrate: C3DFCA4C (K1b, rollback imediat), 89B73D94 (K1), 8020E1F3 (g2), B3A1398D (R7R7).
#   --preflight            citire   găsește volumul după C3DFCA4C (RootTo), verifică starea K1b, salvează referințele, dă TOKEN.
#   --apply --approve T    scrie    tranzacție: fișier -> updatePreboot -> bless; eșec ÎNAINTE de bless = compensare automată la K1b.
#   --verify               citire   verifică discul după aplicare.
#   --rollback --approve R scrie    readuce Kepler K1b (din C3DFCA4C) + updatePreboot + bless --create-snapshot.
# Rapoarte: ~/Desktop/Golden/GG-METAL-KEPLER-R1-Rapoarte/
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
umask 022
MODE=${1:-}; shift || true
APPROVE=""
while [[ $# -gt 0 ]]; do case "$1" in --approve) APPROVE=${2:-}; shift 2;; *) echo "argument necunoscut: $1"; exit 2;; esac; done
case "$MODE" in --preflight|--apply|--verify|--rollback) ;; *) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac

K1_SHA=2de9bb6b6c8c3126c1d18fae4a635d61973755416f70b1933165839ec2c83b5a     # identitatea K1 (neschimbată)
KK1_SHA=76a9341a459d1b93a256ab41000ca81b63b5372e047c49ec5bef4285c3d38f30    # libGGKeplerFramebuffer K1b (în C3DFCA4C, instalat acum)
KK1_ORIG_SHA=263f4af842fdd3477e6d0ce2f0d2363dcc60f410ce20f63b869994be29be2010  # Kepler K1 (în 89B73D94)
LOW_SHA=50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b    # lowererul D (neschimbat)
BOOT_SNAP_UUID=C3DFCA4C-0000-0000-0000-000000000000                          # snapshotul K1b selectat (RootTo) = rollback imediat
K1_SNAP_UUID=89B73D94-0000-0000-0000-000000000000                            # K1, păstrat
G2_SNAP_UUID=8020E1F3-0000-0000-0000-000000000000                            # g2, păstrat
OLD_SNAP_UUID=B3A1398D-0000-0000-0000-000000000000                           # R7R7, păstrat
VOL_NAME=GoldenGate-E-R6
REL=usr/lib/hao/libGGKeplerFramebuffer.dylib   # fișierul înlocuit (do_swap)
REL_I=usr/lib/hao/libhao_identity.dylib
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
KB="$B/libGGKeplerFramebuffer.dylib"
OUT="$GD/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Aplicare-K1c${MODE}-$stamp.txt"; : > "$report"
CK="$OUT/checkpoint-k1c"; mkdir -p "$CK"
TMPD=$(/usr/bin/mktemp -d /private/tmp/gg-k1cap.XXXXXX)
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
# ---- K1c ----
rootto() {  # DEV -> UUID|true/false pe linie
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TMPD/ls.plist" 2>&1
  /usr/bin/plutil -p "$TMPD/ls.plist" 2>/dev/null | /usr/bin/awk '/"RootTo"/{r=$3} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" r}'
}
compensate() {  # MOTIV — doar pentru eșec ÎNAINTE de bless: volumul viu revine la Kepler K1b; Preboot regenerat dacă updatePreboot a rulat
  [[ ${COMP_DONE:-0} == 1 ]] && return 0; COMP_DONE=1
  log ''; log "=== COMPENSARE (oprire înainte de crearea snapshotului): $1 ==="
  local ok=1
  umount_tmp
  /sbin/mount -uw "$mpt" >/dev/null 2>&1
  /bin/rm -f "$mpt"/usr/lib/hao/.gg-k1-* 2>/dev/null
  local cur; cur=$(sha "$mpt/$REL" 2>/dev/null)
  [[ $cur == "$KK1_SHA" ]] || do_swap "$mpt" "$CK/libGGKeplerFramebuffer-K1b.dylib" "$KK1_SHA" "$KBSHA" "$KK1_SHA" || ok=0
  [[ $(sha "$mpt/$REL") == "$KK1_SHA" ]] && log '  volum viu: Kepler K1b ✓' || { log '  volum viu: Kepler NU este K1 ✗'; ok=0; }
  if [[ $STAGE == preboot ]]; then
    pb_release; /usr/sbin/diskutil apfs updatePreboot "$DEV" >>"$report" 2>&1; log "  updatePreboot din nou, cu K1b în volumul viu: rc=$?"
  fi
  rootto "$DEV" > "$TMPD/rt.c"
  /usr/bin/cmp -s "$CK/rootto-inainte.txt" "$TMPD/rt.c" && log '  snapshoturi și RootTo: exact ca înainte (C3DFCA4C selectat) ✓' || { log '  snapshoturi/RootTo diferă ✗'; /usr/bin/diff "$CK/rootto-inainte.txt" "$TMPD/rt.c" | /usr/bin/tee -a "$report"; ok=0; }
  local e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
  [[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
  [[ $ok == 1 ]] && log 'GG_K1C_STARE_FINALA=K1B_RESTAURAT (volum viu = K1b, C3DFCA4C selectat, niciun snapshot nou). Discul pornește ca înainte.' || log 'GG_K1C_STARE_FINALA=INTERMEDIARA — NU porni MacBook-ul; trimite raportul.'
  TX=closed; jrn "COMPENSAT ok=$ok"; COMP_OK=$ok
}
on_exit() { if [[ ${TX:-none} == open && ${COMP_DONE:-0} == 0 ]]; then compensate 'ieșire neașteptată'; fin; fi; cleanup; }
trap on_exit EXIT
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
die() { log "OPRIT: $*"; if [[ ${TX:-none} == open ]]; then compensate "$*"; elif [[ ${TX:-none} == rollback ]]; then log 'Rollback întrerupt: snapshotul selectat rămâne cel de dinainte dacă bless nu a rulat. Trimite raportul.'; elif [[ ${TX:-none} == snapshot ]]; then log 'Snapshotul nou a fost deja creat: NU se șterge nimic automat (lecția R3, -69863). Trimite raportul; rollback-ul este pregătit.'; else log 'Nimic nu a fost scris pe disc.'; fi; fin; exit 3; }

log "=== GG-ICON-PERSISTENCE-R1 K1c $MODE $(/bin/date '+%F %T %z') ==="
log ''; log '--- [0] candidatul K1c construit (GG-METAL-KEPLER-R1-Construire.command) ---'
[[ -f $KB ]] || die 'libGGKeplerFramebuffer K1c lipsește din build. Rulează Construire.'
KBSHA=$(sha "$KB")
[[ $KBSHA != "$KK1_SHA" && $KBSHA != "$KK1_ORIG_SHA" ]] || die 'build-ul conține încă Kepler K1/K1b, nu K1c.'
/usr/bin/strings -a "$KB" | /usr/bin/grep -q 'intel_preloaded=' || die 'build-ul nu conține preîncărcarea Intel K1c.'
/usr/bin/strings -a "$KB" | /usr/bin/grep -q 'intel_restored=' && die 'build-ul conține încă restaurarea Intel K1b.'
nmx=$(/usr/bin/xcrun --find nm 2>/dev/null || echo /usr/bin/nm)
"$nmx" -U "$KB" 2>/dev/null | /usr/bin/grep -q '_OBJC_CLASS_\$_GGK1FBState$' || die 'K1c nu are clasa GGK1FBState.'
"$nmx" -U "$KB" 2>/dev/null | /usr/bin/grep -q '_OBJC_CLASS_\$_FBState$' && die 'K1c definește FBState (coliziune).'
/usr/bin/codesign --verify --strict "$KB" >/dev/null 2>&1 || die 'K1c nu trece codesign --verify --strict.'
[[ -f $B/libhao_identity.dylib && $(sha "$B/libhao_identity.dylib") == "$K1_SHA" ]] || die 'identitatea din build nu este K1 (2de9bb6b…).'
log "K1c ${KBSHA:0:12} (preîncărcare Intel, GGK1FBState, codesign) ✓; identitate K1 ${K1_SHA:0:12} și lowerer ${LOW_SHA:0:12} rămân neschimbate"
[[ -f $OUT/Proba-K1c-20261205-041640.txt ]] && /usr/bin/grep -q 'GG_K1C_PROBE=PASS' "$OUT/Proba-K1c-20261205-041640.txt" && /usr/bin/grep -q "kepler=${KBSHA:0:12}" "$OUT/Proba-K1c-20261205-041640.txt" && log 'proba K1c pe MacBook: PASS pentru exact acest fișier ✓' || die 'nu găsesc GG_K1C_PROBE=PASS pentru acest build K1c.'
mech_test || die 'autotestul mecanismelor a eșuat.'
log 'autotest mecanisme: ✓'

log ''; log '--- [A] discul: volumul care conține C3DFCA4C ---'
all_vols() { /usr/sbin/diskutil list 2>/dev/null | /usr/bin/awk '{print $NF}' | /usr/bin/grep -E '^disk[0-9]+s[0-9]+$' | /usr/bin/sort -u; }
found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$BOOT_SNAP_UUID" && found+=("$d"); done
if [[ ${#found[@]} == 0 ]]; then
  for d in $(all_vols); do vn=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Volume Name/{print $2; exit}'); [[ $vn == "$VOL_NAME" ]] || continue
    mp0=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); [[ -z $mp0 ]] && /usr/sbin/diskutil mount readOnly "$d" >/dev/null 2>&1 && RODEVS+=("$d"); done
  found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$BOOT_SNAP_UUID" && found+=("$d"); done
fi
[[ ${#found[@]} == 1 ]] || die "găsit ${#found[@]} volume cu C3DFCA4C (așteptat 1). Discul Golden e atașat la iMac?"
DEV=${found[0]}; info=$(/usr/sbin/diskutil info "$DEV" 2>&1)
vname=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume Name/{print $2}'); vuuid=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume UUID/{print $2; exit}')
cont=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/APFS Container:/{print $2; exit}')
log "țintă: /dev/$DEV '$vname' UUID=$vuuid container=$cont"
[[ $vname == "$VOL_NAME" ]] || die "numele volumului ('$vname') ≠ $VOL_NAME."
rootdev=$(/usr/sbin/diskutil info / 2>/dev/null | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
[[ -n $rootdev && $(bdisk "$rootdev") != "$(bdisk "$DEV")" ]] || die 'ținta este pe discul iMac-ului.'
TOKEN=$(printf '%s' "$K1_SHA:$KBSHA:$LOW_SHA:$BOOT_SNAP_UUID:$vuuid:k1c-aplicare" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
RTOKEN=$(printf '%s' "$KK1_SHA:$BOOT_SNAP_UUID:$vuuid:k1c-rollback" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
rootto "$DEV" > "$TMPD/rt.now"
BOOT_SNAP_NAME=$(snaps "$DEV" | /usr/bin/grep "^$BOOT_SNAP_UUID|" | /usr/bin/cut -d'|' -f2)
[[ -n $BOOT_SNAP_NAME ]] || die 'nu găsesc numele snapshotului C3DFCA4C.'
log "snapshot K1b: $BOOT_SNAP_UUID nume=$BOOT_SNAP_NAME"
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

log ''; log '--- [B] starea: C3DFCA4C și volumul viu ---'
sm=$(mnt_snap "$DEV" "$BOOT_SNAP_NAME") || die 'nu pot monta C3DFCA4C doar-citire.'
for r in "$REL_I:$K1_SHA" "$REL:$KK1_SHA" "$REL_L:$LOW_SHA"; do f=${r%%:*}; w=${r#*:}
  a=$(sha "$sm/$f"); b=$(sha "$mpt/$f"); log "  $f: C3DFCA4C=${a:0:12} viu=${b:0:12} (așteptat ${w:0:12})"
  [[ $a == "$w" ]] || die "C3DFCA4C: $f nu are hash-ul K1/K1b așteptat."
done
log 'componente protejate în C3DFCA4C:'; verify_protected "$sm" || die 'componentă protejată diferită în C3DFCA4C.'
log 'componente protejate în volumul viu:'; verify_protected "$mpt" || die 'componentă protejată diferită în volumul viu.'

if [[ $MODE == --preflight || $MODE == --apply ]]; then
  [[ $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1) == "$BOOT_SNAP_UUID" && $(/usr/bin/grep -c '|true$' "$TMPD/rt.now") == 1 ]] || die 'RootTo nu este exclusiv C3DFCA4C.'
  [[ $(sha "$mpt/$REL") == "$KK1_SHA" && $(sha "$mpt/$REL_I") == "$K1_SHA" && $(sha "$mpt/$REL_L") == "$LOW_SHA" ]] || die 'volumul viu nu este K1b.'
  [[ $MODE == --apply ]] && CK="$OUT/tranzactie-k1c-$stamp"; /bin/mkdir -p "$CK"; REF=$CK
  /bin/cp "$sm/$REL" "$CK/libGGKeplerFramebuffer-K1b.dylib" && [[ $(sha "$CK/libGGKeplerFramebuffer-K1b.dylib") == "$KK1_SHA" ]] || die 'nu pot salva Kepler K1b pentru compensare/rollback.'
  echo "$efisha" > "$CK/efi.sha256"; cp "$TMPD/rt.now" "$CK/rootto-inainte.txt"; snaps "$DEV" > "$CK/snapshots-inainte.txt"
  log 'inventar de metadate C3DFCA4C (1–3 min)...'; meta_tree "$sm" "$CK/meta-C3DFCA4C.txt"; log "  $(/usr/bin/wc -l < "$CK/meta-C3DFCA4C.txt" | /usr/bin/tr -d ' ') intrări"
  meta_tree "$mpt" "$TMPD/meta-viu.txt"; /usr/bin/diff "$CK/meta-C3DFCA4C.txt" "$TMPD/meta-viu.txt" | /usr/bin/grep '^[<>]' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store)' > "$TMPD/lv.txt"
  log "volum viu față de C3DFCA4C: $(/usr/bin/grep -c . "$TMPD/lv.txt") diferențe (așteptat 0)"; /usr/bin/head -6 "$TMPD/lv.txt" | /usr/bin/tee -a "$report"
  [[ $(/usr/bin/grep -c . "$TMPD/lv.txt") == 0 ]] || die 'volumul viu nu este identic cu C3DFCA4C.'
  hao_sigs "$sm" > "$CK/hao-sigs-C3DFCA4C.txt"; hao_sigs "$mpt" > "$CK/hao-sigs-viu.txt"
  /usr/bin/cmp -s "$CK/hao-sigs-C3DFCA4C.txt" "$CK/hao-sigs-viu.txt" && log 'atribute /usr/lib/hao: identice C3DFCA4C/viu ✓' || die 'atributele /usr/lib/hao diferă.'
  log "atributele fișierului Kepler (păstrate la înlocuire): $(attr_sig "$mpt/$REL" | /usr/bin/tr '\n' ';')"
  h=$(cdh "$KB"); log "  cdhash K1c: ${h:-nesemnat} ; K1b în C3DFCA4C: $(cdh "$sm/$REL") (K1/K1b nu figurau în trusted-cdhashes și se încarcă; la fel K1c)"
  log 'Preboot: inventar (fișierele <512 MB cu hash; imaginile Cryptex mari doar nume+mărime+mtime, FĂRĂ hash complet, la ordinul proprietarului) + copie...'
  tree_inv "$PBG" "$CK/preboot-inainte"; tree_backup "$PBG" "$CK/preboot-nemedia.tar" || die 'nu pot salva Preboot.'
  { /usr/bin/grep -i cryptex "$CK/preboot-inainte.sha"; /usr/bin/grep -i cryptex "$CK/preboot-inainte.big"; } > "$CK/cryptex-inainte.txt"
  log "  Preboot: $(/usr/bin/wc -l < "$CK/preboot-inainte.meta" | /usr/bin/tr -d ' ') intrări; Cryptex: $(/usr/bin/wc -l < "$CK/cryptex-inainte.txt" | /usr/bin/tr -d ' ') fișiere"
  oc_list "$CK/meta-C3DFCA4C.txt" > "$CK/oclp-lista.txt"; oc_hash "$sm" "$CK/oclp-lista.txt" > "$CK/oclp-sha-inainte.txt"
  log "OCLP/PSP/patcher (după nume): $(/usr/bin/wc -l < "$CK/oclp-lista.txt" | /usr/bin/tr -d ' ') fișiere cu hash salvat"
fi
if [[ $MODE == --preflight ]]; then
  log ''; log 'GG_K1C_PREFLIGHT=PASS (nimic scris; referințele salvate în '"$CK"')'
  log "TOKEN aplicare : $TOKEN   (doar cu autorizarea proprietarului)"
  log "TOKEN rollback : $RTOKEN"
  log "Aplicare : bash ~/Desktop/Golden/GG-ICON-PERSISTENCE-R1-Aplicare-K1c.command --apply --approve $TOKEN"
  fin; exit 0
fi
if [[ $MODE == --verify || $MODE == --rollback ]]; then
  [[ -f $OUT/ultima-tranzactie-k1c.txt ]] && REF=$(/bin/cat "$OUT/ultima-tranzactie-k1c.txt") || die 'nu există o tranzacție K1c înregistrată.'
  log "referința „înainte”: $REF"
fi

log ''
if [[ $MODE == --apply ]]; then
  [[ $APPROVE == "$TOKEN" ]] || die 'tokenul de aprobare lipsește sau nu corespunde (cel din --preflight).'
  echo "$CK" > "$OUT/ultima-tranzactie-k1c.txt"; TX=open; COMP_DONE=0; jrn INCEPUT
  log '--- [C] APLICARE K1c (eșec înainte de bless → compensare automată la K1b) ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  do_swap "$mpt" "$KB" "$KBSHA" "$KK1_SHA" || die 'înlocuirea libGGKeplerFramebuffer a eșuat.'
  jrn FISIER_OK
elif [[ $MODE == --rollback ]]; then
  [[ $APPROVE == "$RTOKEN" ]] || die 'tokenul de rollback lipsește sau nu corespunde.'
  log '--- [C] ROLLBACK la Kepler K1b ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  TX=rollback
  cur=$(sha "$mpt/$REL"); [[ $cur == "$KK1_SHA" ]] || do_swap "$mpt" "$REF/libGGKeplerFramebuffer-K1b.dylib" "$KK1_SHA" "$cur" || die 'readucerea Kepler K1b a eșuat.'
fi
if [[ $MODE == --apply || $MODE == --rollback ]]; then
  log '--- [D] updatePreboot + bless --create-snapshot (procedura R3/K1/K1b) ---'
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
[[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.after") == 1 && -n $rt && $rt != "$BOOT_SNAP_UUID" ]] && log '  RootTo = snapshot nou (nu C3DFCA4C) ✓' || { log '  RootTo nu indică exclusiv un snapshot nou ✗'; ok=0; }
for u in "$BOOT_SNAP_UUID" "$K1_SNAP_UUID" "$G2_SNAP_UUID" "$OLD_SNAP_UUID"; do /usr/bin/grep -q "^$u|" "$TMPD/rt.after" && log "  păstrat: $u ✓" || { log "  LIPSEȘTE $u ✗"; ok=0; }; done
/usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.after" | /usr/bin/sort) | /usr/bin/grep -q . && { log '  un snapshot de dinainte lipsește ✗'; ok=0; } || log '  niciun snapshot de dinainte șters ✓'
rname=$(snaps "$DEV" | /usr/bin/grep "^$rt|" | /usr/bin/cut -d'|' -f2)
ns=$(mnt_snap "$DEV" "$rname") || { log '  nu pot monta snapshotul RootTo ✗'; ok=0; }
if [[ -n ${ns:-} ]]; then
  if [[ $MODE == --rollback ]]; then wk=$KK1_SHA; else wk=$KBSHA; fi
  [[ $(sha "$ns/$REL") == "$wk" ]] && log "  libGGKeplerFramebuffer în $rt = ${wk:0:12} ✓" || { log "  libGGKeplerFramebuffer în $rt ≠ ${wk:0:12} ✗"; ok=0; }
  [[ $(sha "$ns/$REL_I") == "$K1_SHA" ]] && log "  identitate = K1 ${K1_SHA:0:12} ✓" || { log '  identitatea s-a schimbat ✗'; ok=0; }
  [[ $(sha "$ns/$REL_L") == "$LOW_SHA" ]] && log "  lowerer = ${LOW_SHA:0:12} ✓" || { log '  lowererul s-a schimbat ✗'; ok=0; }
  [[ $(attr_sig "$ns/$REL") == "$(attr_sig "$ns/$REL_I")" ]] && log '  atribute Kepler = ale identității ✓' || { log '  atribute Kepler diferite ✗'; ok=0; }
  log '  componente protejate:'; verify_protected "$ns" || ok=0
  meta_tree "$ns" "$TMPD/meta-nou.txt"
  /usr/bin/diff "$REF/meta-C3DFCA4C.txt" "$TMPD/meta-nou.txt" | /usr/bin/grep '^[<>]' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)' > "$TMPD/d.txt"
  /usr/bin/grep -v -- '\./usr/lib/hao/libGGKeplerFramebuffer.dylib|' "$TMPD/d.txt" > "$TMPD/out.txt"
  /usr/bin/grep -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$TMPD/out.txt" > "$TMPD/bless.txt"
  /usr/bin/grep -v -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$TMPD/out.txt" > "$TMPD/other.txt"
  log "  diferențe față de C3DFCA4C: libGGKeplerFramebuffer $(/usr/bin/grep -c -- 'libGGKeplerFramebuffer.dylib|' "$TMPD/d.txt"); artefacte bless (informativ) $(/usr/bin/grep -c . "$TMPD/bless.txt"); ALTELE $(/usr/bin/grep -c . "$TMPD/other.txt") (așteptat 0)"
  /usr/bin/grep -- 'libGGKeplerFramebuffer.dylib|' "$TMPD/d.txt" | /usr/bin/tee -a "$report"; /usr/bin/head -6 "$TMPD/bless.txt" | /usr/bin/tee -a "$report"; /usr/bin/head -10 "$TMPD/other.txt" | /usr/bin/tee -a "$report"
  [[ $(/usr/bin/grep -c . "$TMPD/other.txt") == 0 ]] || ok=0
  oc_hash "$ns" "$REF/oclp-lista.txt" > "$TMPD/oclp-dupa.txt"
  /usr/bin/cmp -s "$REF/oclp-sha-inainte.txt" "$TMPD/oclp-dupa.txt" && log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$TMPD/oclp-dupa.txt" | /usr/bin/tr -d ' ') fișiere identice ✓" || { log '  OCLP/PSP/patcher diferit ✗'; ok=0; }
fi
pb_mount && if [[ -d ${PBG:-} ]]; then
  tree_inv "$PBG" "$TMPD/pb-dupa"; { /usr/bin/grep -i cryptex "$TMPD/pb-dupa.sha"; /usr/bin/grep -i cryptex "$TMPD/pb-dupa.big"; } > "$TMPD/cx.txt"
  /usr/bin/cmp -s "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" && log '  Cryptex: identic (fără rehash complet) ✓' || { log '  Cryptex diferit ✗'; /usr/bin/diff "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" | /usr/bin/head -6 | /usr/bin/tee -a "$report"; ok=0; }
  tree_cmp "$REF/preboot-inainte" "$TMPD/pb-dupa" q && log '  restul Preboot: identic' || { log '  restul Preboot: regenerat de updatePreboot (informativ, ca la R3/K1):'; /usr/bin/diff "$REF/preboot-inainte.sha" "$TMPD/pb-dupa.sha" | /usr/bin/head -8 | /usr/bin/tee -a "$report"; }
fi
[[ $(sha "$sm/$REL") == "$KK1_SHA" ]] && log '  C3DFCA4C intact (K1b) = rollback imediat ✓' || { log '  C3DFCA4C s-a schimbat ✗'; ok=0; }
e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
[[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
if [[ $ok == 1 ]]; then
  case $MODE in
    --apply) TX=committed; jrn COMMIS; log "GG_K1C_APLICARE=PASS (K1c în snapshotul nou $rt, selectat pentru pornire; C3DFCA4C, 89B73D94, 8020E1F3, B3A1398D păstrate; OCLP/PSP/EFI/Cryptex neschimbate). Rollback: --rollback --approve $RTOKEN";;
    --rollback) log "GG_K1C_ROLLBACK=PASS (Kepler K1b în snapshotul nou $rt)";;
    --verify) log 'GG_K1C_VERIFY=PASS';;
  esac
else
  [[ $MODE == --apply ]] && { TX=snapshot; jrn ABATERI; log "GG_K1C_APLICARE=CU_ABATERI — snapshotul nou NU se șterge automat; NU porni MacBook-ul înainte de a trimite raportul. Rollback: --rollback --approve $RTOKEN"; }
  [[ $MODE != --apply ]] && log "GG_K1C_${MODE#--}=FAIL"
fi
fin; [[ $ok == 1 ]]; exit $?
