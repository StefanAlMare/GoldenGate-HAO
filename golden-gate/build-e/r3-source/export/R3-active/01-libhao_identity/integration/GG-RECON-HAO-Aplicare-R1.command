#!/bin/bash
# GG-RECON-HAO-APLICARE-R1 — APLICARE TRANZACȚIONALĂ a runtime-ului HAO reconciliat (upstream lythka f3abab48 + reparațiile Golden Gate) pe discul Golden atașat la iMac
# (procedura K1/XCRUN-R5, aceleași mecanisme de referință, compensare, bless și verificare).
# Scrie DOAR pe volumul de sistem GoldenGate-E-R6 (volumul viu), apoi updatePreboot + bless --create-snapshot:
#   usr/lib/hao/libhao.dylib           b480a208… (XCRUN) -> 680bbd02… (upstream f3abab48 + GG-XCRUN-R1 xcrun_main + dyld_get_image_versions v2; GG-RECON-R29)
#   usr/lib/hao/libhao_identity.dylib  2de9bb6b… (K1)    -> identitatea upstream f3abab48 + K1 (Kepler/arhivă), compilată și testată privat în GG-RECON-R30
# Restul runtime-ului upstream e identic cu cel instalat (hao byte cu byte; swift_compat/stub/codeid: sursă neschimbată; kext neschimbat).
# NU atinge: nicio altă fișă din usr/lib/hao (nici trusted-cdhashes, stub-identities, install.json, lansator), OCLP, PSP, macOS original, EFI, Data, shared cache,
# Cryptex, KC, cache-urile AOT. Nu șterge niciun snapshot (E239E159 și 53423D24 au fost șterse deja în XCRUN-R5). Snapshotul de pornire de acum e referința de rollback.
#   --preflight            citire   găsește volumul, snapshotul de pornire (RootTo), verifică starea, salvează referințele, dă TOKEN.
#   --apply --approve T    scrie    libhao + identitate -> updatePreboot -> bless -> verificare; eșec ÎNAINTE de bless = compensare automată din referință.
#   --verify               citire   verifică discul după aplicare.
#   --rollback --approve R scrie    readuce libhao și identitatea din snapshotul de dinainte + updatePreboot + bless --create-snapshot.
# Rapoarte: ~/Desktop/Golden/GG-RECON-HAO-Rapoarte/
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
umask 022
MODE=${1:-}; shift || true
APPROVE=""
while [[ $# -gt 0 ]]; do case "$1" in --approve) APPROVE=${2:-}; shift 2;; *) echo "argument necunoscut: $1"; exit 2;; esac; done
case "$MODE" in --preflight|--apply|--verify|--rollback|--delete) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac

BOOT_SNAP_UUID=8020E1F3-0000-0000-0000-000000000000     # ANCAREA: doar pentru a găsi volumul Golden (nu e referința de rollback; aceea e snapshotul RootTo curent)
VOL_NAME=GoldenGate-E-R6
KEEP="71BD809E C3DFCA4C 89B73D94 8020E1F3 B3A1398D 7DAB76B9 5B8CB9B7"   # rămân (prefixe de UUID)
DELP=""                                       # SE ȘTERG, după verificare (doar acestea două)
OLD_LIBHAO=b480a2081e35f3f3e1d25d9a2f54d2ac888c11d13bdb0f8cc757370a9d79bf3b   # libhao instalat acum (pe care s-a construit payload-ul)
NEW_PREFIX=680bbd02185e                                                       # începutul hash-ului libhao candidat testat
PROGS=""
OLD_IDENT=2de9bb6b6c8c3126c1d18fae4a635d61973755416f70b1933165839ec2c83b5a    # identitatea K1 instalată acum
HAOF="usr/lib/hao/libhao.dylib usr/lib/hao/libhao_identity.dylib"


if [[ $EUID != 0 ]]; then
  echo 'Se cere o singură dată parola de administrator a iMac-ului.'
  args=("$MODE"); [[ -n $APPROVE ]] && args+=(--approve "$APPROVE")
  exec /usr/bin/sudo -p 'Parola de administrator (iMac): ' /usr/bin/env GG_HOME="$HOME" GG_USER="$(/usr/bin/id -un)" /bin/bash "$0" "${args[@]}"
fi
UH=${GG_HOME:-$HOME}; UN=${GG_USER:-$(/usr/bin/id -un)}
GD="$UH/Desktop/Golden"; NEWF="$GD/GG-SWIFT-CC-R5/GG-RECON-R1/build-out/libhao.dylib"; NEWI="$GD/GG-SWIFT-CC-R5/GG-RECON-R1/build-out/libhao_identity-k1u.dylib"
OUT="$GD/GG-RECON-HAO-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/ReconR1${MODE}-$stamp.txt"; : > "$report"
CK="$OUT/checkpoint"; mkdir -p "$CK"
TMPD=$(/usr/bin/mktemp -d /private/tmp/gg-mbap.XXXXXX)
DETACH=(); LIVEDEV=""; RODEVS=()
TX=none; COMP_DONE=0; COMP_OK=0; PB_BY_US=0; PBDEV=""; PBMP=""; PBG=""; PBGNAME=""; efisha=""; efi=""; DEV=""; mpt=""; vuuid=""; REF=""; STAGE=none; sm=""; REFSNAP=""; REFNAME=""; DELFAIL=""; PYI=""; DDEV=""; DWAS=""; DOWN=0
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
# ---- atribute, inventare, restaurare (aceleași funcții pentru discul real și pentru autotestul mecanic) ----
attr_sig() {  # CALE -> semnătură deterministă: mod, proprietar:grup, flags, ACL, xattr (fără mărime/mtime)
  local p=$1 n
  /usr/bin/stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$p" 2>/dev/null | /usr/bin/sed -E 's/compressed,?//; s/,$//; s/flags=$/flags=-/'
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

data_down() {  # demontează volumul Data al containerului (dacă e montat) și verifică faptul că nicio cale firmlink nu mai duce în alt volum
  DDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Data\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
  [[ -n $DDEV ]] || { log '  volumul Data nu e găsit în container (nimic de demontat)'; return 0; }
  DWAS=$(/usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
  if [[ -n $DWAS ]]; then /usr/sbin/diskutil unmount "$DDEV" >>"$report" 2>&1 || { log "  nu pot demonta Data /dev/$DDEV (folosit?)"; return 1; }; DOWN=1; fi
  log "  Data /dev/$DDEV: ${DWAS:+era montat la $DWAS, }demontat acum ✓"
  local d0 f p; d0=$(/usr/bin/stat -f %d "$mpt")
  for f in $( { /usr/bin/awk -F'\t' '{print $1}' "$mpt/usr/share/firmlinks" 2>/dev/null; echo /private/var; echo /private/var/db; } | /usr/bin/sort -u); do
    p="$mpt$f"; [[ -e $p ]] || continue
    [[ $(/usr/bin/stat -f %d "$p") == "$d0" ]] || { log "  $f duce încă în alt volum ✗"; return 1; }
  done
  log '  firmlink-uri: toate rămân în volumul de sistem ✓'
}
data_up() {  # remontează Data cum era (doar dacă noi l-am demontat)
  [[ $DOWN == 1 && -n $DDEV ]] || return 0
  /usr/sbin/diskutil mount "$DDEV" >>"$report" 2>&1 && { DOWN=0; log "  Data /dev/$DDEV remontat ✓"; return 0; }
  log "  nu pot remonta Data /dev/$DDEV ✗"; return 1
}
equiv_ref() {  # MOUNT REFMOUNT PREFIX -> 0 dacă volumul e echivalent cu referința: în afara setului tranzacției metadate identice;
               # în set: același sha, mod, proprietar și flags (mtime/compresia pot diferi). Scrie PREFIX.mt (doar mtime) și PREFIX.bad.
  diff_vs_ref "$1" "$3"; : > "$3.mt"; : > "$3.bad"
  /usr/bin/cat "$3.other" >> "$3.bad"
  /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/' "$3.hao" | /usr/bin/sort -u > "$3.paths"
  /usr/bin/awk -F'|' 'NR==FNR{w[$0]=1; next} ($1 in w){print $1 "\t" $2"|"$3"|"$5"|"$6}' "$3.paths" "$CK/meta-ref.txt" > "$3.refmeta"
  while IFS= read -r q; do
    r=${q#./}
    a=$(/usr/bin/awk -F'\t' -v q="$q" '$1==q{print $2; exit}' "$3.refmeta")
    b=$( (cd "$1" && /usr/bin/stat -f '%HT|%z|%Mp%Lp|%u:%g' "$q") 2>/dev/null)
    if [[ -n $a && $a == "$b" && $(sha "$1/$r") == "$(sha "$2/$r")" && "$(attr_sig "$1/$r")" == "$(attr_sig "$2/$r")" ]]; then echo "$q" >> "$3.mt"; else echo "$q (ref=$a acum=$b)" >> "$3.bad"; fi
  done < "$3.paths"
  [[ ! -s $3.bad ]]
}
in_list() { local x; for x in $2; do [[ $x == "$1" ]] && return 0; done; return 1; }
up() { printf '%s' "$1" | /usr/bin/tr a-f A-F; }

# ---- restaurare din snapshotul de referință (singura sursă de adevăr), cu atribute din referință ----
swap_from_ref() {  # MOUNT REL REFMOUNT : înlocuire atomică (fișier temporar + mv), conținut și atribute din referință
  local m=$1 rel=$2 ref=$3/$2 t; local target="$m/$rel"
  [[ -f $ref ]] || { log "  lipsește referința $rel"; return 1; }
  [[ -f $target ]] || { log "  lipsește $target"; return 1; }
  t=$(/usr/bin/mktemp "$(/usr/bin/dirname "$target")/.gg-xc-XXXXXX") || { log "  nu pot crea temporar pentru $rel"; return 1; }
  /bin/cat "$ref" > "$t" && copy_attrs "$ref" "$t" || { log "  nu pot copia atributele pentru $rel"; /bin/rm -f "$t"; return 1; }
  [[ $(sha "$t") == "$(sha "$ref")" ]] || { log "  copia temporară $rel are alt hash"; /bin/rm -f "$t"; return 1; }
  [[ $(attr_sig "$t") == "$(attr_sig "$ref")" ]] || { log "  atributele temporarului $rel diferă de referință"; /bin/rm -f "$t"; return 1; }
  /bin/mv -f "$t" "$target" || { /bin/rm -f "$t"; return 1; }
  /bin/sync
  [[ $(sha "$target") == "$(sha "$ref")" ]] || { log "  după mv $rel nu coincide"; return 1; }
  [[ $(attr_sig "$target") == "$(attr_sig "$ref")" ]] || { log "  după mv atributele $rel diferă"; return 1; }
  log "  restaurat: $rel"; return 0
}
inplace_from_ref() {  # MOUNT REL REFMOUNT : scriere PE LOC (același inode: hard-link-urile rămân un singur fișier)
  local target=$1/$2 ref=$3/$2
  [[ -f $ref && -f $target ]] || { log "  lipsește $2"; return 1; }
  [[ $(sha "$target") == "$(sha "$ref")" ]] && { log "  deja ca în referință: $2"; return 0; }
  local ino0; ino0=$(/usr/bin/stat -f %i "$target")
  /bin/cat "$ref" > "$target" || { log "  nu pot scrie pe loc $2"; return 1; }
  /bin/sync
  [[ $(/usr/bin/stat -f %i "$target") == "$ino0" ]] || { log "  inode schimbat la $2 ✗"; return 1; }
  [[ $(sha "$target") == "$(sha "$ref")" ]] || { log "  după scriere $2 nu coincide"; return 1; }
  [[ $(attr_sig "$target") == "$(attr_sig "$ref")" ]] || { log "  atributele $2 diferă de referință"; return 1; }
  log "  restaurat pe loc: $2 (inode $ino0)"; return 0
}
restore_all() {  # MOUNT REFMOUNT
  local r ok=1
  for r in $HAOF; do swap_from_ref "$1" "$r" "$2" || ok=0; done
  for r in $PROGS; do inplace_from_ref "$1" "$r" "$2" || ok=0; done
  [[ $ok == 1 ]]
}
rootto() {  # DEV -> UUID|true/false pe linie
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TMPD/ls.plist" 2>&1
  /usr/bin/plutil -p "$TMPD/ls.plist" 2>/dev/null | /usr/bin/awk '/"RootTo"/{r=$3} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" (r==""?"false":r); r=""}'
}
diff_vs_ref() {  # MOUNT PREFIX -> PREFIX.hao (diferențe în setul așteptat), PREFIX.other (altele), PREFIX.bless (artefacte bless, informativ)
  meta_tree "$1" "$TMPD/meta-x.txt"
  /usr/bin/comm -3 "$CK/meta-ref.txt" "$TMPD/meta-x.txt" | /usr/bin/sed -E $'s/^\t/> /; t\ns/^/< /' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)' > "$2.all"
  { /usr/bin/sed 's|^|.|' "$CK/expected-paths.txt"; for r in $HAOF; do echo "./$r"; done; } | /usr/bin/sort -u > "$TMPD/allow.txt"
  /usr/bin/grep -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.bless"
  /usr/bin/grep -v -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.rest"
  : > "$2.hao"; : > "$2.other"
  while IFS= read -r line; do
    p=$(printf '%s' "$line" | /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/')
    if /usr/bin/grep -qxF -- "$p" "$TMPD/allow.txt"; then printf '%s\n' "$line" >> "$2.hao"; else printf '%s\n' "$line" >> "$2.other"; fi
  done < "$2.rest"
}
compensate() {  # MOTIV — doar pentru eșec ÎNAINTE de bless (niciun snapshot nou): volumul viu revine la snapshotul de referință
  [[ ${COMP_DONE:-0} == 1 ]] && return 0; COMP_DONE=1
  log ''; log "=== COMPENSARE (oprire înainte de crearea snapshotului): $1 ==="
  local ok=1
  /sbin/mount -uw "$mpt" >/dev/null 2>&1
  /bin/rm -f "$mpt"/usr/lib/hao/.gg-xc-* "$mpt"/usr/lib/hao/.gg-xc* 2>/dev/null
  [[ -n $sm && -d $sm ]] || sm=$(mnt_snap "$DEV" "$REFNAME") || { log '  nu pot monta snapshotul de referință ✗'; ok=0; }
  [[ -n $sm ]] && { restore_all "$mpt" "$sm" || ok=0; }
  data_up || ok=0
  if [[ $STAGE == preboot ]]; then
    pb_release; /usr/sbin/diskutil apfs updatePreboot "$DEV" >>"$report" 2>&1; log "  updatePreboot din nou, cu starea de referință în volumul viu: rc=$?"
  fi
  if [[ -n $sm ]]; then
    if equiv_ref "$mpt" "$sm" "$TMPD/comp"; then log "  volum viu: echivalent cu snapshotul de referință ✓ (conținut identic; doar mtime diferit la $(/usr/bin/grep -c . "$TMPD/comp.mt") nume din setul tranzacției)"
    else log '  volum viu: DIFERĂ de referință ✗'; /usr/bin/head -12 "$TMPD/comp.bad" | /usr/bin/tee -a "$report"; ok=0; fi
  fi
  rootto "$DEV" > "$TMPD/rt.c"
  /usr/bin/cmp -s "$CK/rootto-inainte.txt" "$TMPD/rt.c" && log "  snapshoturi și RootTo: exact ca înainte ($REFSNAP selectat) ✓" || { log '  snapshoturi/RootTo diferă de cele de dinainte ✗'; /usr/bin/diff "$CK/rootto-inainte.txt" "$TMPD/rt.c" | /usr/bin/tee -a "$report"; ok=0; }
  local e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
  [[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
  [[ $ok == 1 ]] && log "GG_MB_STARE_FINALA=REFERINTA_RESTAURATA (volum viu = $REFSNAP, niciun snapshot nou). Discul pornește ca înainte." || log 'GG_MB_STARE_FINALA=INTERMEDIARA — NU porni MacBook-ul; trimite raportul.'
  TX=closed; jrn "COMPENSAT ok=$ok"; COMP_OK=$ok
}
on_exit() { if [[ ${TX:-none} == open && ${COMP_DONE:-0} == 0 ]]; then compensate 'ieșire neașteptată'; fin; fi; data_up >/dev/null 2>&1; cleanup; }
trap on_exit EXIT
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
die() { log "OPRIT: $*"; if [[ ${TX:-none} == open ]]; then compensate "$*"; elif [[ ${TX:-none} == rollback ]]; then log 'Rollback întrerupt: volumul viu poate fi parțial; snapshotul de referință rămâne selectat dacă bless nu a rulat. Trimite raportul.'; elif [[ ${TX:-none} == snapshot ]]; then log 'Snapshotul nou a fost deja creat: NU se șterge nimic automat. Trimite raportul; rollback-ul este pregătit.'; else log 'Nimic nu a fost scris pe disc.'; fi; fin; exit 3; }


log "=== GG-RECON-HAO-APLICARE-R1 $MODE $(/bin/date '+%F %T %z') ==="
log ''; log '--- [0] fișierele noi (libhao din GG-RECON-R29, identitatea din GG-RECON-R30) ---'
[[ -f $NEWF ]] || die "lipsește $NEWF (rulează GG-RECON-R29)."
NEW_LIBHAO=$(sha "$NEWF"); [[ $NEW_LIBHAO == $NEW_PREFIX* ]] || die "libhao din $NEWF (${NEW_LIBHAO:0:12}) nu e cel compilat în GG-RECON-R29 ($NEW_PREFIX…)."
log "libhao nou ${NEW_LIBHAO:0:12} ✓ ($(/usr/bin/stat -f %z "$NEWF") B; runtime reconciliat upstream f3abab48 + reparațiile GG-XCRUN-R1; testat R29: verdicte identice, exporturi 826→844, 0 dispărute)"
[[ -f $NEWI ]] || die "lipsește $NEWI (rulează GG-RECON-R30)."
NEW_IDENT=$(sha "$NEWI")
R30=$(/bin/ls -t "$GD"/GG-SWIFT-CC-R5/Raport-R30-*.txt 2>/dev/null | /usr/bin/head -1)
[[ -n $R30 ]] || die 'lipsește raportul GG-RECON-R30.'
/usr/bin/grep -q "^identitate nouă: $NEW_IDENT " "$R30" || die "identitatea din $NEWI (${NEW_IDENT:0:12}) nu e cea compilată în R30 ($R30)."
/usr/bin/grep -qE '^REZULTAT R30: PASS=[0-9]+ FAIL=0 ' "$R30" || die "R30 nu are FAIL=0 ($R30)."
[[ $NEW_IDENT != "$OLD_IDENT" ]] || die 'identitatea nouă este identică cu cea instalată.'
log "identitate nouă ${NEW_IDENT:0:12} ✓ ($(/usr/bin/stat -f %z "$NEWI") B; K1 + upstream; R30: $(/usr/bin/grep -m1 '^REZULTAT R30' "$R30"))"
mech_test || die 'autotestul mecanismelor a eșuat.'
log 'autotest mecanisme (inventar, restaurare, atribute): ✓'
log "iMac SIP: $(/usr/bin/csrutil status 2>&1 | /usr/bin/head -1)"

log ''; log '--- [A] discul: volumul care conține ancora de snapshot ---'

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
if [[ $MODE == --preflight || $MODE == --apply ]]; then data_down || die 'nu pot izola volumul de sistem de Data (vezi mai sus).'; fi

log ''; log '--- [B] snapshotul de pornire curent și volumul viu ---'
if [[ $MODE == --verify || $MODE == --rollback || $MODE == --delete ]]; then
  [[ -f $OUT/ultima-tranzactie.txt ]] && REF=$(/bin/cat "$OUT/ultima-tranzactie.txt") || die 'nu există o tranzacție înregistrată.'
  [[ -f $REF/ref.env ]] || die "lipsește $REF/ref.env"
  REFSNAP=$(/usr/bin/awk -F= '$1=="REFSNAP"{print $2}' "$REF/ref.env"); REFNAME=$(/usr/bin/awk -F= '$1=="REFNAME"{print $2}' "$REF/ref.env")
  CK=$REF; log "referința „înainte”: $REF (snapshot $REFSNAP)"
else
  [[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.now") == 1 ]] || die 'RootTo nu este exclusiv un snapshot.'
  REFSNAP=$(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1)
  REFNAME=$(snaps "$DEV" | /usr/bin/grep "^$REFSNAP|" | /usr/bin/cut -d'|' -f2)
fi
refp=$(up "${REFSNAP:0:8}")
log "snapshot de pornire (referința de rollback): $REFSNAP ($REFNAME)"
in_list "$refp" "$DELP" && die "snapshotul de pornire ($refp) este unul din cele de șters."
in_list "$refp" "$KEEP" && log "  $refp este în lista celor păstrate ✓" || log "  atenție: $refp nu e în lista celor păstrate (rămâne neatins oricum)"
sm=$(mnt_snap "$DEV" "$REFNAME") || die 'nu pot monta snapshotul de referință doar-citire.'
RH=$(sha "$sm/usr/lib/hao/libhao.dylib"); LH=$(sha "$mpt/usr/lib/hao/libhao.dylib")
log "libhao: referință=${RH:0:12} viu=${LH:0:12} (vechi așteptat ${OLD_LIBHAO:0:12}, nou ${NEW_LIBHAO:0:12})"
[[ $RH == "$OLD_LIBHAO" ]] || die 'snapshotul de referință nu conține libhao-ul pe care s-a construit payload-ul (altă stare decât cea pregătită).'
RI=$(sha "$sm/usr/lib/hao/libhao_identity.dylib"); LI=$(sha "$mpt/usr/lib/hao/libhao_identity.dylib")
log "identitate: referință=${RI:0:12} viu=${LI:0:12} (K1 așteptat ${OLD_IDENT:0:12}, nou ${NEW_IDENT:0:12})"
[[ $RI == "$OLD_IDENT" ]] || die 'snapshotul de referință nu conține identitatea K1 așteptată.'
if [[ $MODE == --preflight || $MODE == --apply ]]; then
  [[ $LH == "$OLD_LIBHAO" ]] || die 'volumul viu nu conține libhao-ul vechi (o aplicare e deja făcută sau volumul diferă).'
  [[ $LI == "$OLD_IDENT" ]] || die 'volumul viu nu conține identitatea K1 (o aplicare e deja făcută sau volumul diferă).'
  [[ $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1) == "$REFSNAP" ]] || die 'RootTo nu e snapshotul de referință.'
  [[ $MODE == --apply ]] && CK="$OUT/tranzactie-$stamp"; /bin/mkdir -p "$CK"; REF=$CK
  printf 'REFSNAP=%s\nREFNAME=%s\nDEV=%s\nVUUID=%s\n' "$REFSNAP" "$REFNAME" "$DEV" "$vuuid" > "$CK/ref.env"
  echo "$efisha" > "$CK/efi.sha256"; cp "$TMPD/rt.now" "$CK/rootto-inainte.txt"; snaps "$DEV" > "$CK/snapshots-inainte.txt"
  # --- lansatorul HAO: rămâne neatins (doar informativ)
  log "  lansator usr/libexec/hao (neatins): sha=$(sha "$sm/usr/libexec/hao" | /usr/bin/cut -c1-12) $(/bin/ls -lOd "$sm/usr/libexec/hao" | /usr/bin/awk '{print $1,$3,$4,$5}')"
  PMSHA="$NEW_LIBHAO:$NEW_IDENT"
  : > "$CK/expected-paths.txt"; : > "$CK/prog-sha.txt"
  log '  atribute fișiere de schimbat:'; for r in $HAOF; do log "    $r: $(attr_sig "$mpt/$r" | /usr/bin/tr '\n' ';')"; done
  log 'inventar de metadate snapshot de referință (1–3 min)...'; meta_tree "$sm" "$CK/meta-ref.txt"; log "  $(/usr/bin/wc -l < "$CK/meta-ref.txt" | /usr/bin/tr -d ' ') intrări"
  if [[ $MODE == --apply ]]; then log 'volum viu: nu se mai compară înainte (compensarea R3 l-a găsit echivalent); diferența completă se face după instalare, înainte de bless'
  elif equiv_ref "$mpt" "$sm" "$TMPD/lv"; then log "volum viu față de snapshotul de referință: echivalent ✓ (în afara setului: 0 diferențe; în set: conținut/mod/proprietar/flags identice, mtime diferit la $(/usr/bin/grep -c . "$TMPD/lv.mt") nume — urma compensării R1)"
  else log 'volum viu față de snapshotul de referință: DIFERENȚE ✗'; /usr/bin/head -12 "$TMPD/lv.bad" | /usr/bin/tee -a "$report"; die 'volumul viu nu este echivalent cu snapshotul de referință.'; fi
  hao_sigs "$sm" > "$CK/hao-sigs-ref.txt"; hao_sigs "$mpt" > "$CK/hao-sigs-viu.txt"
  /usr/bin/cmp -s "$CK/hao-sigs-ref.txt" "$CK/hao-sigs-viu.txt" && log 'atribute /usr/lib/hao: identice referință/viu ✓' || die 'atributele /usr/lib/hao diferă.'
  # --- snapshoturile de șters/păstrat
  : > "$CK/delete-uuids.txt"; log 'snapshoturi (plan):'
  snaps "$DEV" > "$TMPD/sn.txt"
  while IFS='|' read -r u n x; do
    [[ -n $u ]] || continue; pp=$(up "${u:0:8}"); rt=$(/usr/bin/grep "^$u|" "$TMPD/rt.now" | /usr/bin/cut -d'|' -f2)
    if in_list "$pp" "$DELP"; then plan=ȘTERGE; [[ $rt == true ]] && die "snapshotul de șters $pp e selectat pentru pornire."; [[ $u == "$REFSNAP" ]] && die "snapshotul de șters $pp e referința."; echo "$u" >> "$CK/delete-uuids.txt"
    elif in_list "$pp" "$KEEP"; then plan=PĂSTREAZĂ; else plan='neatins (nu e în nicio listă)'; fi
    [[ $u == "$REFSNAP" ]] && plan="$plan [REFERINȚĂ ROLLBACK, RootTo]"
    log "  $pp  XID=$x  RootTo=${rt:-?}  $n  → $plan"
  done < "$TMPD/sn.txt"
  : > "$CK/delete-uuids.txt"
  for k in $KEEP; do /usr/bin/grep -qi "^$k" "$TMPD/sn.txt" || log "  atenție: $k (din lista de păstrate) nu există pe disc"; done
  log 'Preboot: inventar + copie...'
  tree_inv "$PBG" "$CK/preboot-inainte"; [[ $MODE == --apply ]] || tree_backup "$PBG" "$CK/preboot-nemedia.tar" || die 'nu pot salva Preboot.'
  { /usr/bin/grep -i cryptex "$CK/preboot-inainte.sha"; /usr/bin/grep -i cryptex "$CK/preboot-inainte.big"; } > "$CK/cryptex-inainte.txt"
  log "  Preboot: $(/usr/bin/wc -l < "$CK/preboot-inainte.meta" | /usr/bin/tr -d ' ') intrări; Cryptex: $(/usr/bin/wc -l < "$CK/cryptex-inainte.txt" | /usr/bin/tr -d ' ') fișiere"
  oc_list "$CK/meta-ref.txt" > "$CK/oclp-lista.txt"; oc_hash "$sm" "$CK/oclp-lista.txt" > "$CK/oclp-sha-inainte.txt"
  log "OCLP/PSP/patcher (după nume): $(/usr/bin/wc -l < "$CK/oclp-lista.txt" | /usr/bin/tr -d ' ') fișiere cu hash salvat"
  TOKEN=$(printf '%s' "$PMSHA:$REFSNAP:$vuuid:recon-f3abab48-r1" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  RTOKEN=$(printf '%s' "$PMSHA:$REFSNAP:$vuuid:recon-rollback-r1" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  echo "TOKEN=$TOKEN" >> "$CK/ref.env"; echo "RTOKEN=$RTOKEN" >> "$CK/ref.env"
else
  TOKEN=$(/usr/bin/awk -F= '$1=="TOKEN"{print $2}' "$REF/ref.env"); RTOKEN=$(/usr/bin/awk -F= '$1=="RTOKEN"{print $2}' "$REF/ref.env")
fi
if [[ $MODE == --preflight ]]; then
  log ''; log 'GG_MB_PREFLIGHT=PASS (nimic scris pe discul Golden; referințele salvate în '"$CK"')'
  log "TOKEN aplicare : $TOKEN   (doar cu autorizarea proprietarului)"
  log "TOKEN rollback : $RTOKEN"
  log "Aplicare : bash ~/Desktop/Golden/GG-SWIFT-CC-R5/GG-RECON-HAO-Aplicare-R1.command --apply --approve $TOKEN"
  log "Rollback : bash ~/Desktop/Golden/GG-SWIFT-CC-R5/GG-RECON-HAO-Aplicare-R1.command --rollback --approve $RTOKEN"
  fin; exit 0
fi


log ''
if [[ $MODE == --apply ]]; then
  [[ $APPROVE == "$TOKEN" ]] || die 'tokenul de aprobare lipsește sau nu corespunde (cel din --preflight).'
  echo "$CK" > "$OUT/ultima-tranzactie.txt"; TX=open; COMP_DONE=0; jrn INCEPUT
  log '--- [C] APLICARE: libhao.dylib și libhao_identity.dylib (eșec înainte de bless → compensare automată din referință) ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  put_new() {  # REL FIȘIER_NOU SHA_NOU
    local rel=$1 src=$2 want=$3 tgt="$mpt/$1" t
    t=$(/usr/bin/mktemp "$mpt/usr/lib/hao/.gg-xc-XXXXXX") || die 'nu pot crea fișierul temporar.'
    /bin/cat "$src" > "$t" && copy_attrs "$sm/$rel" "$t" || { /bin/rm -f "$t"; die "nu pot scrie/atribui temporarul pentru $rel."; }
    [[ $(sha "$t") == "$want" ]] || { /bin/rm -f "$t"; die "copia temporară pentru $rel are alt hash."; }
    [[ "$(attr_sig "$t")" == "$(attr_sig "$sm/$rel")" ]] || { /bin/rm -f "$t"; die "atributele temporarului pentru $rel diferă de referință."; }
    /bin/mv -f "$t" "$tgt" || { /bin/rm -f "$t"; die "mv a eșuat pentru $rel."; }
    /bin/sync
  }
  put_new usr/lib/hao/libhao.dylib "$NEWF" "$NEW_LIBHAO"
  put_new usr/lib/hao/libhao_identity.dylib "$NEWI" "$NEW_IDENT"
  jrn FISIERE_OK
  log '  verificări înainte de bless:'
  tgt="$mpt/usr/lib/hao/libhao.dylib"; tgi="$mpt/usr/lib/hao/libhao_identity.dylib"
  [[ $(sha "$tgt") == "$NEW_LIBHAO" ]] && log "    libhao = ${NEW_LIBHAO:0:12} ✓" || die 'libhao din volum nu e cel nou.'
  [[ "$(attr_sig "$tgt")" == "$(attr_sig "$sm/usr/lib/hao/libhao.dylib")" ]] && log '    atribute libhao = referință ✓' || die 'atributele libhao diferă de referință.'
  [[ $(sha "$tgi") == "$NEW_IDENT" ]] && log "    identitate = ${NEW_IDENT:0:12} ✓" || die 'identitatea din volum nu e cea nouă.'
  [[ "$(attr_sig "$tgi")" == "$(attr_sig "$sm/usr/lib/hao/libhao_identity.dylib")" ]] && log '    atribute identitate = referință ✓' || die 'atributele identității diferă de referință.'
  [[ $(sha "$mpt/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log '    usr/libexec/hao neatins ✓' || die 'usr/libexec/hao diferă de referință.'
  for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$mpt/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] && log "    $L neatins ✓" || die "$L diferă de referință."; done
  diff_vs_ref "$mpt" "$TMPD/pre"
  log "    diferențe față de referință: în setul așteptat $(/usr/bin/grep -c . "$TMPD/pre.hao"); ALTELE $(/usr/bin/grep -c . "$TMPD/pre.other") (așteptat 0)"
  [[ ! -s $TMPD/pre.other ]] || { /usr/bin/head -10 "$TMPD/pre.other" | /usr/bin/tee -a "$report"; die 'au apărut modificări în afara setului așteptat.'; }
elif [[ $MODE == --rollback ]]; then
  [[ $APPROVE == "$RTOKEN" ]] || die 'tokenul de rollback lipsește sau nu corespunde.'
  log '--- [C] ROLLBACK din snapshotul de referință ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  TX=rollback
  restore_all "$mpt" "$sm" || die 'restaurarea din snapshotul de referință a eșuat.'
fi

if [[ $MODE == --apply || $MODE == --rollback ]]; then
  log '--- [D] updatePreboot + bless --create-snapshot (procedura R3: a dat 8020E1F3 bootabil) ---'
  snaps "$DEV" > "$TMPD/snaps-pre-D.txt"
  data_up || die 'nu pot remonta volumul Data înainte de updatePreboot.'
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
[[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.after") == 1 && -n $rt && $rt != "$REFSNAP" ]] && log '  RootTo = snapshot nou (nu cel de referință) ✓' || { log '  RootTo nu indică exclusiv un snapshot nou ✗'; ok=0; }
/usr/bin/grep -q "^$REFSNAP|" "$TMPD/rt.after" && log "  păstrat: $REFSNAP (referința) ✓" || { log "  LIPSEȘTE referința $REFSNAP ✗"; ok=0; }
for k in $KEEP; do /usr/bin/grep -qi "^$k" "$TMPD/rt.after" || log "  (nu există pe disc: $k)"; done
/usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.after" | /usr/bin/sort) > "$TMPD/lipsa.txt"
if [[ $MODE == --apply && $TX != closed && -s $TMPD/lipsa.txt ]]; then log '  un snapshot de dinainte lipsește ✗'; ok=0; elif [[ -s $TMPD/lipsa.txt ]]; then
  while read -r u; do pp=$(up "${u:0:8}"); in_list "$pp" "$DELP" && log "  (șters deja, așteptat: $pp)" || { log "  LIPSEȘTE $pp (nu e în lista de șters) ✗"; ok=0; }; done < "$TMPD/lipsa.txt"
else log '  niciun snapshot de dinainte șters (încă) ✓'; fi
rname=$(snaps "$DEV" | /usr/bin/grep "^$rt|" | /usr/bin/cut -d'|' -f2)
ns=$(mnt_snap "$DEV" "$rname") || { log '  nu pot monta snapshotul RootTo ✗'; ok=0; }
if [[ -n ${ns:-} ]]; then
  if [[ $MODE == --rollback ]]; then
    for r in $HAOF; do [[ $(sha "$ns/$r") == "$(sha "$sm/$r")" ]] && log "  $r = referință ✓" || { log "  $r ≠ referință ✗"; ok=0; }; done
    for p in $PROGS; do [[ $(sha "$ns/$p") == "$(sha "$sm/$p")" ]] && log "  $p = referință ✓" || { log "  $p ≠ referință ✗"; ok=0; }; done
  else
    [[ $(sha "$ns/usr/lib/hao/libhao.dylib") == "$NEW_LIBHAO" ]] && log "  libhao în $rt = ${NEW_LIBHAO:0:12} ✓" || { log "  libhao în $rt ≠ nou ✗"; ok=0; }
    [[ $(sha "$ns/usr/lib/hao/libhao_identity.dylib") == "$NEW_IDENT" ]] && log "  identitate în $rt = ${NEW_IDENT:0:12} ✓" || { log "  identitate în $rt ≠ nouă ✗"; ok=0; }
    for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$ns/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] && log "  $L = referință ✓" || { log "  $L ≠ referință ✗"; ok=0; }; done
    [[ $(sha "$ns/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log "  usr/libexec/hao = referință ✓" || { log "  usr/libexec/hao ≠ referință ✗"; ok=0; }
    for p in $PROGS; do [[ $(/usr/bin/grep -a -c haoslice "$ns/$p") -ge 1 ]] && log "  $p: stub HAO ✓ ($(/usr/bin/lipo -archs "$ns/$p" 2>&1))" || { log "  $p fără stub ✗"; ok=0; }; done
  fi
  diff_vs_ref "$ns" "$TMPD/post"
  log "  diferențe față de referință: în setul așteptat $(/usr/bin/grep -c . "$TMPD/post.hao"); artefacte bless (informativ) $(/usr/bin/grep -c . "$TMPD/post.bless"); ALTELE $(/usr/bin/grep -c . "$TMPD/post.other") (așteptat 0)"
  /usr/bin/head -6 "$TMPD/post.bless" "$TMPD/post.other" | /usr/bin/tee -a "$report"
  [[ ! -s $TMPD/post.other ]] || log "  (informativ) $(/usr/bin/grep -c . "$TMPD/post.other") linii în afara setului după bless/updatePreboot — volumul viu a fost verificat înainte de bless: 0"
  if [[ $MODE == --rollback ]]; then equiv_ref "$ns" "$sm" "$TMPD/rb" && log '  rollback: echivalent cu referința (conținut identic) ✓' || { log '  rollback: au rămas diferențe față de referință ✗'; /usr/bin/head -8 "$TMPD/rb.bad" | /usr/bin/tee -a "$report"; ok=0; }; fi
  oc_hash "$ns" "$REF/oclp-lista.txt" > "$TMPD/oclp-dupa.txt"
  /usr/bin/cmp -s "$REF/oclp-sha-inainte.txt" "$TMPD/oclp-dupa.txt" && log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$TMPD/oclp-dupa.txt" | /usr/bin/tr -d ' ') fișiere identice ✓" || { log '  OCLP/PSP/patcher diferit ✗'; ok=0; }
fi
pb_mount && if [[ -d ${PBG:-} ]]; then
  tree_inv "$PBG" "$TMPD/pb-dupa"; { /usr/bin/grep -i cryptex "$TMPD/pb-dupa.sha"; /usr/bin/grep -i cryptex "$TMPD/pb-dupa.big"; } > "$TMPD/cx.txt"
  /usr/bin/cmp -s "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" && log '  Cryptex: identic ✓' || { log '  Cryptex diferit ✗'; /usr/bin/diff "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" | /usr/bin/head -6 | /usr/bin/tee -a "$report"; ok=0; }
  tree_cmp "$REF/preboot-inainte" "$TMPD/pb-dupa" q && log '  restul Preboot: identic' || { log '  restul Preboot: regenerat de updatePreboot (informativ):'; /usr/bin/diff "$REF/preboot-inainte.sha" "$TMPD/pb-dupa.sha" | /usr/bin/head -8 | /usr/bin/tee -a "$report"; }
fi
[[ $(sha "$sm/usr/lib/hao/libhao.dylib") == "$OLD_LIBHAO" && $(sha "$sm/usr/lib/hao/libhao_identity.dylib") == "$OLD_IDENT" ]] && log "  snapshotul de referință $REFSNAP intact (libhao + identitate K1 vechi) = referința de rollback ✓" || { log "  snapshotul de referință s-a schimbat ✗"; ok=0; }
e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
[[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }

if [[ $ok == 1 && $MODE == --delete ]]; then
  [[ $MODE == --delete && $APPROVE != "$TOKEN" ]] && die 'tokenul de aprobare lipsește sau nu corespunde.'
  log ''; log '--- [F] ȘTERGEREA snapshoturilor defecte (după verificare reușită; doar E239E159 și 53423D24) ---'
  umount_tmp; sm=""
  rootto "$DEV" > "$TMPD/rt.f"
  while read -r u; do
    [[ -n $u ]] || continue; pp=$(up "${u:0:8}")
    in_list "$pp" "$DELP" || { log "  REFUZ: $pp nu e în lista de șters"; ok=0; continue; }
    [[ $u == "$REFSNAP" || $(/usr/bin/grep "^$u|" "$TMPD/rt.f" | /usr/bin/cut -d'|' -f2) == true ]] && { log "  REFUZ: $pp este referința sau RootTo"; ok=0; continue; }
    /usr/bin/grep -q "^$u|" "$TMPD/rt.f" || { log "  $pp nu mai există (deja șters)"; continue; }
    /usr/sbin/diskutil apfs deleteSnapshot "$DEV" -uuid "$u" >>"$report" 2>&1; drc=$?; log "  deleteSnapshot $pp rc=$drc"
  done < "$REF/delete-uuids.txt"
  rootto "$DEV" > "$TMPD/rt.g"
  for u in $(/usr/bin/cat "$REF/delete-uuids.txt"); do /usr/bin/grep -q "^$u|" "$TMPD/rt.g" && { log "  $(up "${u:0:8}") încă există ✗ (ștergerea a eșuat; instalarea rămâne validă)"; DELFAIL=1; } || log "  $(up "${u:0:8}") șters ✓"; done
  /usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.g" | /usr/bin/sort) > "$TMPD/lipsa2.txt"
  while read -r u; do pp=$(up "${u:0:8}"); in_list "$pp" "$DELP" || { log "  ALT snapshot dispărut: $pp ✗"; ok=0; }; done < "$TMPD/lipsa2.txt"
  log "  snapshoturi rămase: $(/usr/bin/cut -d'|' -f1 "$TMPD/rt.g" | /usr/bin/cut -c1-8 | /usr/bin/tr '\n' ' ')"
fi
if [[ $ok == 1 ]]; then
  case $MODE in
    --apply) TX=committed; jrn COMMIS; log "GG_RECON_APLICARE=PASS (runtime reconciliat upstream f3abab48: libhao 680bbd02 + identitate K1+upstream ${NEW_IDENT:0:8}, în snapshotul nou $rt, selectat pentru pornire; referința $REFSNAP păstrată; OCLP/PSP/EFI/Cryptex neschimbate${DELFAIL:+; ATENȚIE: ștergerea snapshoturilor a eșuat — rulează --delete}). Pasul următor: ejectează discul, pune-l în MacBook, pornește, apoi validarea din PATH. Rollback: --rollback --approve $RTOKEN";;
    --delete) log 'GG_MB_DELETE=PASS';;
    --rollback) log "GG_MB_ROLLBACK=PASS (starea de referință în snapshotul nou $rt)";;
    --verify) log 'GG_MB_VERIFY=PASS';;
  esac
else
  [[ $MODE == --apply ]] && { TX=snapshot; jrn ABATERI; log "GG_MB_APLICARE=CU_ABATERI — snapshotul nou NU se șterge automat; snapshoturile de șters NU au fost șterse; NU porni MacBook-ul înainte de a trimite raportul. Rollback: --rollback --approve $RTOKEN"; }
  [[ $MODE != --apply ]] && log "GG_MB_${MODE#--}=FAIL"
fi
fin; [[ $ok == 1 ]]; exit $?

