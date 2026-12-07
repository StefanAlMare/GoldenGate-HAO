#!/bin/bash
# GG-SNAPSHOT-R1 — UN SINGUR CANDIDAT de snapshot pentru Golden Gate E (MacBook Pro 9,1), aplicat pe discul E atașat la iMac (MacBook oprit).
# Procedura RECON-R1 / XCRUN-R5 (aceleași mecanisme: referință = snapshotul de pornire, compensare automată înainte de bless,
# updatePreboot + bless --create-snapshot, rollback din snapshotul de referință). Referința de rollback: BE08ECE5 (RECON-R1).
#
# Conține (doar module dovedite privat):
#   A  reparația ld/libLTO (GG-MODA-R1.patch: DYLD_* purtate prin re-lansare)   usr/lib/hao/libhao.dylib          680bbd02 -> dc4bd934
#                                                                               usr/lib/hao/libhao_identity.dylib 5280938b -> 0c8c395f
#      (fișierele construite în GG-MODA-R1, citite la preflight de pe volumul Data al discului E: ~/Developer/GG-MODA-R1/priv)
#   B  Control Center: 7 unități + swift.thunks (R34–R37b: 37/37; C/ObjC/Swift neafectate)   usr/lib/hao/if/  8 fișiere
#   C  Vremea: unitatea WeatherKit D (2.800 B, c1d7ccf9; P2/P3)                               usr/lib/hao/if/e87ba82e…  1 fișier
# NU conține: thunks.thunks, optional-data-nil.thunks, contractul async, Wi-Fi, modulul D (Foundation/argv0, nedovedit), grafica Vremii.
# NU atinge: lansatorul /usr/libexec/hao, trusted-cdhashes, stub-identities, install.json, Kepler, OCLP, PSP, EFI, Cryptex, KC, AOT, Data
#   (Data se citește doar la preflight, doar-citire, apoi se demontează cât timp se scrie volumul de sistem). Nu șterge niciun snapshot.
#
# Moduri (toate pe iMac, discul E atașat):
#   --preflight [--module A,B,C]      citire   verifică tot, copiază fișierele A de pe Data, salvează referințele, dă TOKEN.
#   --apply --approve TOKEN           scrie    fișiere -> updatePreboot -> bless -> verificare minimă; eșec înainte de bless = compensare automată.
#   --verify                          citire   verifică snapshotul selectat față de tranzacția înregistrată.
#   --rollback --approve RTOKEN       scrie    readuce libhao + identitatea din BE08ECE5, scoate if/, updatePreboot + bless (snapshot nou = BE08ECE5 ca conținut).
# Progres live cu ora pe fiecare linie, test de viață în 30 s, puls la ~30 s fără linii noi (doar afișează), limite reale pe pași.
# Rapoarte: ~/Desktop/Golden/GG-SNAPSHOT-R1/rapoarte/
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
umask 022
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
ARGS=("$@")
MODE=${1:-}; shift || true
APPROVE=""; MODS="A,B,C"
while [[ $# -gt 0 ]]; do case "$1" in --approve) APPROVE=${2:-}; shift 2;; --module) MODS=${2:-}; shift 2;; *) echo "argument necunoscut: $1"; exit 2;; esac; done
case "$MODE" in --preflight|--apply|--verify|--rollback) ;; *) sed -n '2,24p' "$SELF" | sed 's/^# \{0,1\}//'; exit 2;; esac
case ",$MODS," in *,A,*|*,B,*|*,C,*) ;; *) echo "--module trebuie să conțină A, B și/sau C (ex. A,B,C)"; exit 2;; esac
echo "$MODS" | /usr/bin/grep -qE '^[ABC](,[ABC])*$' || { echo "--module: format A,B,C"; exit 2; }

# =====================================================================================================================
# PARTEA 1 — rulează în contul obișnuit: cere parola o dată, pornește lucrătorul ca root în fundal și afișează progresul.
# =====================================================================================================================
if [[ ${GG_WORKER:-} != 1 ]]; then
  [[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
  GD="$HOME/Desktop/Golden/GG-SNAPSHOT-R1"; RD="$GD/rapoarte"; mkdir -p "$RD"
  STAMP=$(date '+%Y%m%d-%H%M%S'); REPORT="$RD/Snap-R1${MODE}-$STAMP.txt"; : > "$REPORT"
  ts(){ date +%T; }
  echo "[$(ts)] GG-SNAPSHOT-R1 $MODE (module: $MODS)"
  echo "[$(ts)] raport: $REPORT"
  case "$MODE" in
    --preflight) echo "[$(ts)] etape: 0 fișiere candidat · A disc · B referința BE08ECE5 + volum viu + inventare · TOKEN (nimic scris pe disc)";;
    --apply)     echo "[$(ts)] etape: 0 fișiere · A disc · B referință · C scriere (libhao, identitate, if/) · D updatePreboot + bless · E verificare minimă";;
    --rollback)  echo "[$(ts)] etape: 0 · A disc · B referință · C restaurare din BE08ECE5 · D updatePreboot + bless · E verificare";;
    --verify)    echo "[$(ts)] etape: A disc · B referință · E verificare (doar citire)";;
  esac
  sudo -v -p 'Parola de administrator (iMac), o singură dată: ' || { echo "[$(ts)] STOP: parola nu a fost acceptată"; exit 1; }
  ERRF=$(mktemp /tmp/gg-snap-r1.XXXXXX)
  sudo -n /usr/bin/env GG_WORKER=1 GG_HOME="$HOME" GG_USER="$(id -un)" GG_REPORT="$REPORT" /bin/bash "$SELF" "${ARGS[@]}" >"$ERRF" 2>&1 &
  SP=$!
  echo "[$(ts)] pornit (pid $SP); aștept prima linie (maximum 30 s)"
  ok=0; for i in $(seq 1 30); do sleep 1; grep -q '^VIATA_SNAP_R1' "$REPORT" 2>/dev/null && { ok=1; break; }; ps -p $SP >/dev/null 2>&1 || break; done
  if [[ $ok == 0 ]]; then
    echo "[$(ts)] STOP: testul de viață a eșuat (fără prima linie în 30 s). Nimic nu a fost scris pe disc."
    head -c 1500 "$ERRF" | sed 's/^/    /'; sudo -n /bin/kill -KILL $SP 2>/dev/null; rm -f "$ERRF"; exit 1
  fi
  echo "[$(ts)] test de viață trecut"
  desc(){ ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r="$1" '{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && q!=1 && n<60){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}' \
          | awk '$5 !~ /(bash|sh|sleep|perl|ps|awk|sed|grep|tr|cut|wc|cat|tee|sudo|env|date|stat|xargs|sort|comm|diff)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'; }
  onint(){ echo; echo "[$(ts)] Ctrl-C: lucrătorul se oprește și compensează singur dacă scrierea a început; aștept finalul"; sudo -n /bin/kill -INT $SP 2>/dev/null; }
  trap onint INT
  n=0; t0=$(date +%s); last=$t0; lp=$t0; pas="(început)"
  while :; do
    c=$(wc -l < "$REPORT" | tr -d ' ')
    if [[ $c -gt $n ]]; then sed -n "$((n+1)),${c}p" "$REPORT"; pas=$(sed -n "${c}p" "$REPORT" | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); n=$c; last=$(date +%s); lp=$last; fi
    ps -p $SP >/dev/null 2>&1 || break
    now=$(date +%s)
    if (( now-last >= 30 && now-lp >= 30 )); then lp=$now
      echo "[$(ts)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: $(desc $SP | cut -c1-160) | load: $(sysctl -n vm.loadavg | tr -d '{}')"
    fi
    sleep 2
  done
  wait $SP 2>/dev/null; rc=$?
  c=$(wc -l < "$REPORT" | tr -d ' '); [[ $c -gt $n ]] && sed -n "$((n+1)),${c}p" "$REPORT"
  if ! grep -q '^\[[0-9:]*\] GG_SNAP_R1_SFARSIT' "$REPORT"; then
    echo "[$(ts)] STOP: procesul s-a oprit fără linia de final (rc=$rc). Ieșirea brută:"; tail -c 2000 "$ERRF" | sed 's/^/    /'
    echo "[$(ts)] NU porni MacBook-ul până nu trimiți raportul."
  fi
  rm -f "$ERRF"
  echo; echo "Raport: $REPORT"; echo "Spune-mi „Gata”."
  exit $rc
fi

# =====================================================================================================================
# PARTEA 2 — lucrătorul (root). Scrie doar în raport; fiecare linie are ora în față.
# =====================================================================================================================
report=${GG_REPORT:?}
UH=${GG_HOME:-/var/root}; UN=${GG_USER:-root}
GD="$UH/Desktop/Golden/GG-SNAPSHOT-R1"; OUT="$GD/rapoarte"; PAY="$GD/payload"; mkdir -p "$OUT"
printf 'VIATA_SNAP_R1 %s pid %s\n' "$(/bin/date '+%F %T')" "$$" >> "$report"
log() { local l; while IFS= read -r l; do printf '[%s] %s\n' "$(/bin/date +%T)" "$l" >> "$report"; done <<< "$*"; }
logf() { local l; while IFS= read -r l; do printf '[%s] %s\n' "$(/bin/date +%T)" "$l" >> "$report"; done; }   # din pipe

VOL_NAME=GoldenGate-E-R6
REF_UUID=BE08ECE5-0000-0000-0000-000000000000     # snapshotul de pornire actual (RECON-R1) = referința de rollback; ancora pentru găsirea volumului
KEEP="71BD809E C3DFCA4C 89B73D94 8020E1F3 B3A1398D 7DAB76B9 5B8CB9B7 BE08ECE5"
OLD_LIBHAO=680bbd02185e9d1b0905caebd307140c574e8e0b8b37186c1f356dbd53443bd3
OLD_IDENT=5280938b3aedc8bc8de550d372ffe4f8469389e569113789fd97597c850cbbde
A_LIBHAO_PFX=dc4bd9346b939bfd                      # GG-MODA-R1: libhao 680bbd02 + patch (doar src/main.c)
A_IDENT_PFX=0c8c395f7f5b69c2                       # GG-MODA-R1: identitatea K1+upstream + patch (process_identity.c)
A_SRC_REL="Users/gg-user/Developer/GG-MODA-R1/priv"   # pe volumul Data al discului E
REL_IF=usr/lib/hao/if
IF_DIR_MODEL=usr/lib/hao/aot; IF_FILE_MODEL=usr/lib/hao/stub-identities
B_FILES="0ce597f8a4db3f90a7248147a168bd48 3825ddec72013b968fe9ab77c58742cf 49108603ba403392aba48e7815296603 54f671eeb22d3f02930c2cc027116e14 710e7a8a45ae3a1ead5fbaac223c3dee a56d71461c963bb99fe47fa8b6a66c69 e6ffda98360b399e801cfb42cba208d6 swift.thunks"
C_FILES="e87ba82e89d6375fa93b64bde904a68d"
IF_SHA_ALL='62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a  0ce597f8a4db3f90a7248147a168bd48
6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2  3825ddec72013b968fe9ab77c58742cf
5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875  49108603ba403392aba48e7815296603
c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81  54f671eeb22d3f02930c2cc027116e14
1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a  710e7a8a45ae3a1ead5fbaac223c3dee
50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d  a56d71461c963bb99fe47fa8b6a66c69
1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be  e6ffda98360b399e801cfb42cba208d6
de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76  swift.thunks
c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572  e87ba82e89d6375fa93b64bde904a68d'
has() { case ",$MODS," in *,$1,*) return 0;; esac; return 1; }
HAOF=""; has A && HAOF="usr/lib/hao/libhao.dylib usr/lib/hao/libhao_identity.dylib"
IFLIST=""; has B && IFLIST="$B_FILES"; has C && IFLIST="${IFLIST:+$IFLIST }$C_FILES"
NIF=$(printf '%s\n' $IFLIST | /usr/bin/grep -c .)

CK="$OUT/checkpoint"; mkdir -p "$CK"
TMPD=$(/usr/bin/mktemp -d /private/tmp/gg-snap.XXXXXX)
DETACH=(); LIVEDEV=""; RODEVS=()
TX=none; COMP_DONE=0; PB_BY_US=0; PBDEV=""; PBMP=""; PBG=""; PBGNAME=""; efisha=""; efi=""; DEV=""; mpt=""; vuuid=""; REF=""; STAGE=none; sm=""; REFSNAP=""; REFNAME=""; DDEV=""; DWAS=""; DOWN=0; DMP_BY_US=0; cont=""
A_NEWL=""; A_NEWI=""; A_L=""; A_I=""
fin_line() { log "GG_SNAP_R1_SFARSIT $1"; }
fin() { /usr/sbin/chown -R "$UN" "$OUT" 2>/dev/null; }
cleanup() {
  [[ -f $TMPD/mounts ]] && while read -r m; do [[ -n $m && -d $m ]] && /sbin/umount "$m" >/dev/null 2>&1; done < "$TMPD/mounts"
  [[ -n $LIVEDEV ]] && /usr/sbin/diskutil unmount "$LIVEDEV" >/dev/null 2>&1
  for d in "${RODEVS[@]:-}"; do [[ -n $d ]] && /usr/sbin/diskutil unmount "$d" >/dev/null 2>&1; done
  [[ ${PB_BY_US:-0} == 1 && -n ${PBDEV:-} ]] && /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1
  /bin/rm -rf "$TMPD"
}

# ---- pași cu limită reală (pulsul îl afișează partea 1; aici doar oprirea la depășire) ----
killtree() { local p=$1 kids k; kids=$(/bin/ps -axo pid=,ppid= | /usr/bin/awk -v r="$p" '$2==r{print $1}'); for k in $kids; do killtree "$k"; done; /bin/kill -TERM "$p" 2>/dev/null; }
step() {  # LIMITĂ_S DESCRIERE comandă... — rulează în fundal; peste limită oprește tot arborele și întoarce 124
  local lim=$1 d=$2 s k rc now; shift 2
  s=$(/bin/date +%s); log "  ▸ $d (limită $((lim/60)) min $((lim%60)) s)"
  "$@" & k=$!
  while /bin/kill -0 $k 2>/dev/null; do /bin/sleep 1; now=$(/bin/date +%s)
    if (( now-s >= lim )); then killtree $k; /bin/sleep 2; /bin/kill -KILL $k 2>/dev/null; wait $k 2>/dev/null; log "  ✗ $d: limita depășită ($lim s), oprit"; return 124; fi
  done
  wait $k; rc=$?
  log "  ◂ $d: $([[ $rc == 0 ]] && echo gata || echo "rc=$rc") în $(( $(/bin/date +%s)-s )) s"; return $rc
}

bdisk() { printf '%s' "$1" | /usr/bin/sed -E 's/^(disk[0-9]+).*/\1/'; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/awk '{print $1}'; }
snaps() { /usr/sbin/diskutil apfs listSnapshots "$1" 2>/dev/null | /usr/bin/awk '/^\+-- /{u=$2} /Name:/{n=$NF} /XID:/{x=$0; sub(/.*XID: */,"",x); sub(/[^0-9].*/,"",x); print u "|" n "|" x}'; }
mnt_snap() {  # DEV NUME -> mountpoint (doar citire)
  local m; m=$(/usr/bin/mktemp -d /private/tmp/gg-snapm.XXXXXX) || return 1
  /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || { /bin/rmdir "$m"; return 1; }
  echo "$m" >> "$TMPD/mounts"; echo "$m"
}
meta_tree() {  # MOUNT FIȘIER_IEȘIRE: cale, tip, mărime, mtime, mod, uid:gid (fără conținut)
  ( cd "$1" && /usr/bin/find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g' 2>/dev/null | /usr/bin/sort ) > "$2"
  [[ -s $2 ]]
}
attr_sig() {  # CALE -> mod, proprietar:grup, flags, ACL, xattr (fără mărime/mtime)
  local p=$1 n
  /usr/bin/stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$p" 2>/dev/null | /usr/bin/sed -E 's/compressed,?//; s/,$//; s/flags=$/flags=-/'
  /bin/ls -ldeO "$p" 2>/dev/null | /usr/bin/grep -E '^ [0-9]+: ' | /usr/bin/sed 's/^/acl /'
  /usr/bin/xattr "$p" 2>/dev/null | /usr/bin/sort | while read -r n; do
    printf 'xattr %s %s\n' "$n" "$(/usr/bin/xattr -px "$n" "$p" 2>/dev/null | /usr/bin/tr -d ' \n' | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-16)"
  done
}
copy_attrs() {  # SURSĂ DESTINAȚIE: proprietar, mod, xattr, flags (flags la urmă)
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
hao_sigs() {  # MONTARE -> semnăturile de atribute ale /usr/lib/hao și ale fiecărei intrări
  local m=$1 p
  echo '[usr/lib/hao]'; attr_sig "$m/usr/lib/hao"
  /usr/bin/find "$m/usr/lib/hao" -mindepth 1 2>/dev/null | /usr/bin/sort | while IFS= read -r p; do echo "[${p#"$m"/}]"; attr_sig "$p"; done
}
tree_inv() {  # DIR PREFIX -> .meta, .sha (<512 MB), .big (≥512 MB: mărime|mtime|cale)
  ( cd "$1" && /usr/bin/find . \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%Sp|%u:%g|%Sf' 2>/dev/null | /usr/bin/sort ) > "$2.meta"
  ( cd "$1" && /usr/bin/find . -type f -size -512M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 ) > "$2.sha"
  ( cd "$1" && /usr/bin/find . -type f -size +511M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%z|%m|%N' 2>/dev/null | /usr/bin/sort ) > "$2.big"
}
tree_cmp() {
  local r=0
  /usr/bin/diff "$1.meta" "$2.meta" > "$TMPD/tc.meta" || r=1
  /usr/bin/diff "$1.sha" "$2.sha" > "$TMPD/tc.sha" || r=1
  /usr/bin/diff "$1.big" "$2.big" >> "$TMPD/tc.sha" || r=1
  return $r
}
mech_attr() {  # autotest: copy_attrs + attr_sig (mod, xattr, flags) pe fișiere sintetice
  local w s d rc=0; w=$(/usr/bin/mktemp -d /private/tmp/gg-snapmech.XXXXXX) || return 1; s="$w/s"; d="$w/t"
  printf 'x' > "$s"; /bin/chmod 755 "$s"; /usr/bin/xattr -w com.gg.test uno "$s"; /usr/bin/chflags hidden "$s"; printf 'y' > "$d"
  copy_attrs "$s" "$d" || rc=1
  [[ "$(attr_sig "$s")" == "$(attr_sig "$d")" ]] || rc=1
  /usr/bin/chflags nohidden "$s" "$d" 2>/dev/null; /bin/rm -rf "$w"; return $rc
}
mech_if() {  # autotest: instalare atomică if/ + verificare + scoatere, pe un volum sintetic din /private/tmp
  local w rc=0; w=$(/usr/bin/mktemp -d /private/tmp/gg-snapmech.XXXXXX) || return 1
  /bin/mkdir -p "$w/usr/lib/hao/aot"; printf 'm' > "$w/usr/lib/hao/stub-identities"; /usr/sbin/chown 0:0 "$w/usr/lib/hao/aot" "$w/usr/lib/hao/stub-identities"; /bin/chmod 755 "$w/usr/lib/hao/aot"; /bin/chmod 644 "$w/usr/lib/hao/stub-identities"
  if_install "$w" >/dev/null 2>&1 || rc=1
  [[ $rc == 0 ]] && { ( cd "$w/$REL_IF" && /usr/bin/shasum -a 256 -c "$TMPD/if.sha256" >/dev/null 2>&1 ) || rc=1; }
  [[ $rc == 0 && $(/bin/ls "$w/$REL_IF" | /usr/bin/wc -l | /usr/bin/tr -d ' ') == "$NIF" ]] || rc=1
  if_remove "$w" || rc=1
  /bin/rm -rf "$w"; return $rc
}
pb_mp() { PBMP=$(/usr/sbin/diskutil info "$PBDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); }
pb_mount() {
  pb_mp; if [[ -z $PBMP || ! -d $PBMP ]]; then /usr/sbin/diskutil mount readOnly "$PBDEV" >/dev/null 2>&1 && PB_BY_US=1; pb_mp; fi
  [[ -n $PBMP && -d $PBMP ]] && { [[ -z $PBGNAME ]] || PBG="$PBMP/$PBGNAME"; }
}
pb_release() { if [[ $PB_BY_US == 1 ]]; then /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1; PB_BY_US=0; PBMP=""; fi; return 0; }
pb_group() {
  local d b cands=() near pick=() c
  for d in "$PBMP"/*/; do b=$(/usr/bin/basename "$d"); [[ $b =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$ ]] && cands+=("$b"); done
  near=$(/usr/sbin/diskutil apfs listVolumeGroups 2>/dev/null | /usr/bin/grep -i -B12 -A12 "$vuuid")
  for c in "${cands[@]:-}"; do [[ -n $c ]] || continue
    if [[ $(printf "%s" "$c" | /usr/bin/tr a-f A-F) == "$(printf "%s" "$vuuid" | /usr/bin/tr a-f A-F)" ]] || printf '%s\n' "$near" | /usr/bin/grep -qi "$c"; then pick+=("$c"); fi
  done
  if [[ ${#pick[@]} == 0 && ${#cands[@]} == 1 ]]; then pick=("${cands[0]}"); fi
  [[ ${#pick[@]} == 1 ]] || { log "  grupul Preboot nu e determinabil (potriviri: ${pick[*]:-0})"; return 1; }
  PBGNAME=${pick[0]}; PBG="$PBMP/$PBGNAME"; [[ -d $PBG ]]
}
oc_list() {
  /usr/bin/grep -iE '(oclp|opencore|dortania|patcher|(^|[/_. -])psp([/_. -]|$))' "$1" | /usr/bin/grep -F '|Regular File|' | /usr/bin/awk -F'|' '$3+0<209715200{print $1}' | /usr/bin/grep -v '^\./usr/lib/hao' | /usr/bin/sort | /usr/bin/head -20000
}
oc_hash() {  # MONTARE LISTA IEȘIRE
  ( cd "$1" && /usr/bin/tr '\n' '\0' < "$2" | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 ) > "$3"
}
jrn() { printf '%s %s\n' "$(/bin/date '+%T')" "$*" >> "$CK/journal.txt"; printf '%s\n' "$1" > "$CK/stare.txt"; }
rootto() {
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TMPD/ls.plist" 2>&1
  /usr/bin/plutil -p "$TMPD/ls.plist" 2>/dev/null | /usr/bin/awk '/"RootTo"/{r=$3} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" (r==""?"false":r); r=""}'
}
in_list() { local x; for x in $2; do [[ $x == "$1" ]] && return 0; done; return 1; }
up() { printf '%s' "$1" | /usr/bin/tr a-f A-F; }

data_dev() { DDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Data\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1); }
data_down() {  # demontează Data și verifică faptul că nicio cale firmlink nu mai duce în alt volum
  data_dev; [[ -n $DDEV ]] || { log '  volumul Data nu e găsit în container (nimic de demontat)'; return 0; }
  DWAS=$(/usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
  if [[ -n $DWAS ]]; then /usr/sbin/diskutil unmount "$DDEV" >/dev/null 2>&1 || { log "  nu pot demonta Data /dev/$DDEV (folosit? închide Finder/Terminal din el)"; return 1; }; [[ $DMP_BY_US == 1 ]] || DOWN=1; DMP_BY_US=0; fi
  log "  Data /dev/$DDEV demontat cât timp se lucrează pe volumul de sistem ✓"
  local d0 f p; d0=$(/usr/bin/stat -f %d "$mpt")
  for f in $( { /usr/bin/awk -F'\t' '{print $1}' "$mpt/usr/share/firmlinks" 2>/dev/null; echo /private/var; echo /private/var/db; } | /usr/bin/sort -u); do
    p="$mpt$f"; [[ -e $p ]] || continue
    [[ $(/usr/bin/stat -f %d "$p") == "$d0" ]] || { log "  $f duce încă în alt volum ✗"; return 1; }
  done
  log '  firmlink-uri: toate rămân în volumul de sistem ✓'
}
data_up() {
  [[ $DOWN == 1 && -n $DDEV ]] || return 0
  /usr/sbin/diskutil mount "$DDEV" >/dev/null 2>&1 && { DOWN=0; log "  Data /dev/$DDEV remontat (cum era) ✓"; return 0; }
  log "  nu pot remonta Data /dev/$DDEV ✗"; return 1
}

# ---- modulul A: fișierele GG-MODA-R1 de pe Data (doar citire) ----
fetch_A() {  # copiază libhao + identitatea A în $1 și verifică prefixele
  local dst=$1 dmp src
  data_dev; [[ -n $DDEV ]] || { log '  volumul Data al discului E nu e găsit'; return 1; }
  dmp=$(/usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $dmp || ! -d $dmp ]]; then
    /usr/sbin/diskutil mount readOnly "$DDEV" >/dev/null 2>&1 || { log "  nu pot monta Data /dev/$DDEV doar-citire (dacă e criptat: deblochează-l în Utilitar Disc, apoi reia preflight)"; return 1; }
    DMP_BY_US=1; dmp=$(/usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
  fi
  src="$dmp/$A_SRC_REL"; log "  sursa A: $src"
  [[ -f $src/libhao.dylib && -f $src/libhao_identity.dylib ]] || { log "  lipsesc libhao.dylib / libhao_identity.dylib în $src (GG-MODA-R1 șters?)"; [[ $DMP_BY_US == 1 ]] && /usr/sbin/diskutil unmount "$DDEV" >/dev/null 2>&1; return 1; }
  /bin/mkdir -p "$dst" && /bin/cp "$src/libhao.dylib" "$dst/libhao.dylib" && /bin/cp "$src/libhao_identity.dylib" "$dst/libhao_identity.dylib" || return 1
  [[ $DMP_BY_US == 1 ]] && { /usr/sbin/diskutil unmount "$DDEV" >/dev/null 2>&1; DMP_BY_US=0; }
  return 0
}
check_A() {  # DIR -> setează A_L, A_I (sha complet) dacă prefixele sunt cele din GG-MODA-R1
  A_L=$(sha "$1/libhao.dylib"); A_I=$(sha "$1/libhao_identity.dylib")
  [[ $A_L == $A_LIBHAO_PFX* ]] || { log "  libhao A are ${A_L:0:16}, așteptat $A_LIBHAO_PFX (GG-MODA-R1)"; return 1; }
  [[ $A_I == $A_IDENT_PFX* ]] || { log "  identitatea A are ${A_I:0:16}, așteptat $A_IDENT_PFX (GG-MODA-R1)"; return 1; }
  /usr/bin/lipo -archs "$1/libhao.dylib" 2>/dev/null | /usr/bin/grep -qw x86_64 || { log '  libhao A nu e x86_64'; return 1; }
  return 0
}

# ---- if/: instalare atomică / scoatere (mecanismul R14, cu lista modulelor B/C) ----
if_install() {  # MOUNT
  local m=$1 t tgt="$1/$REL_IF" f fsig dsig
  [[ ! -e $tgt ]] || { log "  $REL_IF există deja"; return 1; }
  [[ -d $m/$IF_DIR_MODEL && -f $m/$IF_FILE_MODEL ]] || { log "  modelele de atribute lipsesc"; return 1; }
  t=$(/usr/bin/mktemp -d "$m/usr/lib/hao/.gg-if-XXXXXX") || return 1
  for f in $IFLIST; do /bin/cat "$PAY/if/$f" > "$t/$f" || { /bin/rm -rf "$t"; return 1; }; done
  /usr/sbin/chown -R 0:0 "$t" && /usr/bin/find "$t" -type f -exec /bin/chmod 644 {} + && /bin/chmod 755 "$t" || { /bin/rm -rf "$t"; return 1; }
  /usr/bin/xattr -cr "$t" 2>/dev/null
  copy_attrs "$m/$IF_DIR_MODEL" "$t" || { /bin/rm -rf "$t"; return 1; }
  [[ $(/bin/ls "$t" | /usr/bin/wc -l | /usr/bin/tr -d ' ') == "$NIF" ]] || { log "  număr greșit de fișiere în if/"; /bin/rm -rf "$t"; return 1; }
  ( cd "$t" && /usr/bin/shasum -a 256 -c "$TMPD/if.sha256" >/dev/null 2>&1 ) || { log "  hash-urile if/ nu coincid"; /bin/rm -rf "$t"; return 1; }
  fsig=$(attr_sig "$m/$IF_FILE_MODEL"); dsig=$(attr_sig "$m/$IF_DIR_MODEL")
  [[ $(attr_sig "$t") == "$dsig" ]] || { log "  atributele dir if/ diferă de $IF_DIR_MODEL"; /bin/rm -rf "$t"; return 1; }
  for f in $IFLIST; do [[ $(attr_sig "$t/$f") == "$fsig" ]] || { log "  atributele $f diferă de $IF_FILE_MODEL"; /bin/rm -rf "$t"; return 1; }; done
  /bin/mv "$t" "$tgt" || { /bin/rm -rf "$t"; return 1; }
  /bin/sync
  ( cd "$tgt" && /usr/bin/shasum -a 256 -c "$TMPD/if.sha256" >/dev/null 2>&1 ) || { log "  după mv hash-urile if/ nu coincid"; return 1; }
  return 0
}
if_remove() { /bin/rm -rf "$1/$REL_IF" "$1"/usr/lib/hao/.gg-if-* 2>/dev/null; /bin/sync; [[ ! -e $1/$REL_IF ]]; }

# ---- comparații cu referința ----
diff_vs_ref() {  # MOUNT PREFIX -> PREFIX.hao (în setul așteptat), PREFIX.other, PREFIX.bless
  meta_tree "$1" "$2.meta" || return 1
  /usr/bin/comm -3 "$CK/meta-ref.txt" "$2.meta" | /usr/bin/sed -E $'s/^\t/> /; t\ns/^/< /' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)' > "$2.all"
  /usr/bin/sed 's|^|.|' "$CK/expected-paths.txt" | /usr/bin/sort -u > "$2.allow"
  /usr/bin/grep -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.bless"
  /usr/bin/grep -v -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.rest"
  : > "$2.hao"; : > "$2.other"
  while IFS= read -r line; do
    p=$(printf '%s' "$line" | /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/')
    if /usr/bin/grep -qxF -- "$p" "$2.allow"; then printf '%s\n' "$line" >> "$2.hao"; else printf '%s\n' "$line" >> "$2.other"; fi
  done < "$2.rest"
  return 0
}
equiv_ref() {  # MOUNT REFMOUNT PREFIX -> 0 dacă volumul are același conținut ca referința (în setul tranzacției poate diferi doar mtime)
  diff_vs_ref "$1" "$3" || return 1; : > "$3.mt"; : > "$3.bad"
  /usr/bin/cat "$3.other" >> "$3.bad"
  /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/' "$3.hao" | /usr/bin/sort -u > "$3.paths"
  /usr/bin/awk -F'|' 'NR==FNR{w[$0]=1; next} ($1 in w){print $1 "\t" $2"|"$3"|"$5"|"$6}' "$3.paths" "$CK/meta-ref.txt" > "$3.refmeta"
  while IFS= read -r q; do
    r=${q#./}
    a=$(/usr/bin/awk -F'\t' -v q="$q" '$1==q{print $2; exit}' "$3.refmeta")
    b=$( (cd "$1" && /usr/bin/stat -f '%HT|%z|%Mp%Lp|%u:%g' "$q") 2>/dev/null)
    if [[ -n $a && $a == "$b" && $(sha "$1/$r") == "$(sha "$2/$r")" && "$(attr_sig "$1/$r")" == "$(attr_sig "$2/$r")" ]]; then echo "$q" >> "$3.mt"; else echo "$q (ref=${a:-absent} acum=${b:-absent})" >> "$3.bad"; fi
  done < "$3.paths"
  [[ ! -s $3.bad ]]
}
swap_from_ref() {  # MOUNT REL REFMOUNT : înlocuire atomică din referință (conținut + atribute)
  local m=$1 rel=$2 ref=$3/$2 t target="$1/$2"
  [[ -f $ref && -f $target ]] || { log "  lipsește $rel"; return 1; }
  [[ $(sha "$target") == "$(sha "$ref")" && "$(attr_sig "$target")" == "$(attr_sig "$ref")" ]] && { log "  deja ca în referință: $rel"; return 0; }
  t=$(/usr/bin/mktemp "$(/usr/bin/dirname "$target")/.gg-xc-XXXXXX") || return 1
  /bin/cat "$ref" > "$t" && copy_attrs "$ref" "$t" || { /bin/rm -f "$t"; return 1; }
  [[ $(sha "$t") == "$(sha "$ref")" && "$(attr_sig "$t")" == "$(attr_sig "$ref")" ]] || { /bin/rm -f "$t"; return 1; }
  /bin/mv -f "$t" "$target" || { /bin/rm -f "$t"; return 1; }
  /bin/sync
  [[ $(sha "$target") == "$(sha "$ref")" ]] || return 1
  log "  restaurat din referință: $rel"; return 0
}
restore_all() {  # MOUNT REFMOUNT: libhao + identitate din referință, if/ scos
  local ok=1 r
  for r in usr/lib/hao/libhao.dylib usr/lib/hao/libhao_identity.dylib; do swap_from_ref "$1" "$r" "$2" || ok=0; done
  if [[ -e $1/$REL_IF || -n $(/bin/ls -d "$1"/usr/lib/hao/.gg-if-* 2>/dev/null) ]]; then
    [[ -e $2/$REL_IF ]] && { log "  referința are $REL_IF: nu îl scot"; ok=0; } || { if_remove "$1" && log "  $REL_IF scos ✓" || ok=0; }
  fi
  /bin/rm -f "$1"/usr/lib/hao/.gg-xc-* 2>/dev/null
  [[ $ok == 1 ]]
}
run_updatepreboot() { /usr/sbin/diskutil apfs updatePreboot "$DEV" > "$OUT/updatePreboot-$stamp.log" 2>&1; }
run_bless() { /usr/sbin/bless --folder "$mpt/System/Library/CoreServices" --bootefi --create-snapshot > "$OUT/bless-$stamp.log" 2>&1; }

compensate() {  # MOTIV — doar pentru eșec ÎNAINTE de bless: volumul viu revine la referință
  [[ ${COMP_DONE:-0} == 1 ]] && return 0; COMP_DONE=1
  log ''; log "=== COMPENSARE (oprire înainte de crearea snapshotului): $1 ==="
  local ok=1
  /sbin/mount -uw "$mpt" >/dev/null 2>&1
  [[ -n $sm && -d $sm ]] || sm=$(mnt_snap "$DEV" "$REFNAME") || { log '  nu pot monta snapshotul de referință ✗'; ok=0; }
  [[ -n $sm ]] && { restore_all "$mpt" "$sm" || ok=0; }
  data_up || ok=0
  if [[ $STAGE == preboot ]]; then pb_release; step 1200 'updatePreboot din nou (stare de referință)' run_updatepreboot || ok=0; fi
  if [[ -n $sm ]]; then
    if step 1200 'compar volumul viu cu referința' equiv_ref "$mpt" "$sm" "$TMPD/comp"; then log "  volum viu: echivalent cu $REFSNAP ✓"
    else log '  volum viu: DIFERĂ de referință ✗'; /usr/bin/head -12 "$TMPD/comp.bad" 2>/dev/null | logf; ok=0; fi
  fi
  rootto "$DEV" > "$TMPD/rt.c"
  /usr/bin/cmp -s "$CK/rootto-inainte.txt" "$TMPD/rt.c" && log "  snapshoturi și RootTo: exact ca înainte ($REFSNAP selectat) ✓" || { log '  snapshoturi/RootTo diferă ✗'; ok=0; }
  local e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
  [[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }
  [[ $ok == 1 ]] && log "GG_SNAP_R1_STARE_FINALA=REFERINTA_RESTAURATA (volum viu = $REFSNAP, niciun snapshot nou). MacBook-ul pornește ca înainte." || log 'GG_SNAP_R1_STARE_FINALA=INTERMEDIARA — NU porni MacBook-ul; trimite raportul.'
  TX=closed; jrn "COMPENSAT ok=$ok"
}
on_exit() {
  local rc=$?
  if [[ ${TX:-none} == open && ${COMP_DONE:-0} == 0 ]]; then compensate 'ieșire neașteptată'; fi
  data_up >/dev/null 2>&1; fin; fin_line "rc=$rc"; cleanup
}
trap on_exit EXIT
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
die() { log "OPRIT: $*"
  if [[ ${TX:-none} == open ]]; then compensate "$*"
  elif [[ ${TX:-none} == rollback ]]; then log 'Rollback întrerupt înainte de bless: BE08ECE5 rămâne selectat. Trimite raportul.'
  elif [[ ${TX:-none} == snapshot ]]; then log 'Snapshotul nou a fost deja creat: nu se șterge nimic automat. Trimite raportul; rollback-ul e pregătit.'
  else log 'Nimic nu a fost scris pe disc.'; fi
  exit 3; }

stamp=$(/bin/date '+%Y%m%d-%H%M%S')
log "=== GG-SNAPSHOT-R1 $MODE  module: $MODS  $(/bin/date '+%F %T %z') ==="

# ---------------------------------------------------------------- [0] candidatul
log ''; log '--- [0] fișierele candidatului ---'
printf '%s\n' "$IF_SHA_ALL" | /usr/bin/awk -v l=" $IFLIST " 'index(l, " " $2 " ")' > "$TMPD/if.sha256"
if [[ $MODE != --verify ]]; then
  for f in $IFLIST; do [[ -f $PAY/if/$f ]] || die "lipsește $PAY/if/$f"; done
  if [[ -n $IFLIST ]]; then ( cd "$PAY/if" && /usr/bin/shasum -a 256 -c "$TMPD/if.sha256" >/dev/null 2>&1 ) || die 'fișierele if/ din payload nu au hash-urile fixate în script.'; fi
  has B && log "B: 8 fișiere ✓ (7 unități R35 + swift.thunks de64ffaa; fără thunks.thunks/optional-data-nil)"
  has C && log "C: e87ba82e… = unitatea WeatherKit D ✓ (2.800 B, c1d7ccf9)"
  has A || log "A: nu e selectat (libhao și identitatea rămân 680bbd02 / 5280938b)"
  log 'autotest mecanisme (atribute, if/ atomic pe volum sintetic)...'
  mech_attr || die 'autotestul atributelor a eșuat.'
  if [[ -n $IFLIST ]]; then mech_if || die 'autotestul if/ (instalare/scoatere pe volum sintetic) a eșuat.'; fi
  log 'autotest: ✓'
fi
log "iMac SIP: $(/usr/bin/csrutil status 2>&1 | /usr/bin/head -1)"

# ---------------------------------------------------------------- [A] discul
log ''; log '--- [A] discul E: volumul cu snapshotul BE08ECE5 ---'
all_vols() { /usr/sbin/diskutil list 2>/dev/null | /usr/bin/awk '{print $NF}' | /usr/bin/grep -E '^disk[0-9]+s[0-9]+$' | /usr/bin/sort -u; }
findv() { found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$REF_UUID" && found+=("$d"); done; }
findv
if [[ ${#found[@]} == 0 ]]; then
  for d in $(all_vols); do vn=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Volume Name/{print $2; exit}'); [[ $vn == "$VOL_NAME" ]] || continue
    mp0=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); [[ -z $mp0 ]] && /usr/sbin/diskutil mount readOnly "$d" >/dev/null 2>&1 && RODEVS+=("$d"); done
  findv
fi
[[ ${#found[@]} == 1 ]] || die "găsit ${#found[@]} volume cu BE08ECE5 (așteptat 1). Discul E e atașat la iMac?"
DEV=${found[0]}; info=$(/usr/sbin/diskutil info "$DEV" 2>&1)
vname=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume Name/{print $2}'); vuuid=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume UUID/{print $2; exit}')
cont=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/APFS Container:/{print $2; exit}')
log "țintă: /dev/$DEV '$vname' UUID=$vuuid container=$cont"
[[ $vname == "$VOL_NAME" ]] || die "numele volumului ('$vname') ≠ $VOL_NAME."
rootdev=$(/usr/sbin/diskutil info / 2>/dev/null | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
[[ -n $rootdev && $(bdisk "$rootdev") != "$(bdisk "$DEV")" ]] || die 'ținta este pe discul iMac-ului.'
rootto "$DEV" > "$TMPD/rt.now"
log "snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.now" | /usr/bin/tr -d ' '); RootTo=true: $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1 | /usr/bin/tr '\n' ' ')"
mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
if [[ -z $mpt || ! -d $mpt ]]; then /usr/sbin/diskutil mount "$DEV" >/dev/null 2>&1; mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); fi
[[ -n $mpt && -d $mpt ]] || die "nu pot monta /dev/$DEV."; LIVEDEV=$DEV
log "volum viu: $mpt"
ps0=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -i 'Physical Store' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
whole=$(bdisk "$ps0"); efi="${whole}s1"
[[ -n $whole ]] && /usr/sbin/diskutil info "$efi" 2>/dev/null | /usr/bin/grep -qi 'EFI' && efisha=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
log "EFI /dev/$efi sha256 = ${efisha:-necitibil} (ultima cunoscută: 465d57f3…)"
PBDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Preboot\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
[[ -n $PBDEV ]] || die 'nu găsesc Preboot.'; pb_mount || die 'nu pot monta Preboot doar-citire.'; pb_group || die 'grupul Preboot nedeterminat.'
log "Preboot: /dev/$PBDEV grup $PBGNAME"

# ---------------------------------------------------------------- [B] referința și volumul viu
log ''; log '--- [B] referința (snapshotul de pornire) și volumul viu ---'
if [[ $MODE == --verify || $MODE == --rollback ]]; then
  [[ -f $OUT/ultima-tranzactie.txt ]] && REF=$(/bin/cat "$OUT/ultima-tranzactie.txt") || die 'nu există o tranzacție înregistrată.'
  [[ -f $REF/ref.env ]] || die "lipsește $REF/ref.env"
  REFSNAP=$(/usr/bin/awk -F= '$1=="REFSNAP"{print $2}' "$REF/ref.env"); REFNAME=$(/usr/bin/awk -F= '$1=="REFNAME"{print $2}' "$REF/ref.env")
  MODS=$(/usr/bin/awk -F= '$1=="MODS"{print $2}' "$REF/ref.env"); A_NEWL=$(/usr/bin/awk -F= '$1=="A_L"{print $2}' "$REF/ref.env"); A_NEWI=$(/usr/bin/awk -F= '$1=="A_I"{print $2}' "$REF/ref.env")
  HAOF=""; has A && HAOF="usr/lib/hao/libhao.dylib usr/lib/hao/libhao_identity.dylib"
  IFLIST=""; has B && IFLIST="$B_FILES"; has C && IFLIST="${IFLIST:+$IFLIST }$C_FILES"; NIF=$(printf '%s\n' $IFLIST | /usr/bin/grep -c .)
  printf '%s\n' "$IF_SHA_ALL" | /usr/bin/awk -v l=" $IFLIST " 'index(l, " " $2 " ")' > "$TMPD/if.sha256"
  CK=$REF; log "tranzacția înregistrată: $REF (referință $REFSNAP, module $MODS)"
else
  [[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.now") == 1 ]] || die 'RootTo nu este exclusiv un snapshot.'
  REFSNAP=$(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1)
  [[ $REFSNAP == "$REF_UUID" ]] || die "snapshotul selectat pentru pornire este $REFSNAP, nu BE08ECE5 (starea s-a schimbat; nu aplic)."
  REFNAME=$(snaps "$DEV" | /usr/bin/grep "^$REFSNAP|" | /usr/bin/cut -d'|' -f2)
fi
log "referința de rollback: $REFSNAP ($REFNAME)"
sm=$(mnt_snap "$DEV" "$REFNAME") || die 'nu pot monta snapshotul de referință doar-citire.'
RH=$(sha "$sm/usr/lib/hao/libhao.dylib"); RI=$(sha "$sm/usr/lib/hao/libhao_identity.dylib")
log "referință: libhao ${RH:0:12}, identitate ${RI:0:12}, if/ $([[ -e $sm/$REL_IF ]] && echo PREZENT || echo absent)"
[[ $RH == "$OLD_LIBHAO" && $RI == "$OLD_IDENT" ]] || die 'referința nu conține libhao 680bbd02 + identitatea 5280938b (altă stare decât cea pregătită).'
[[ -e $sm/$REL_IF ]] && die 'referința are deja usr/lib/hao/if (neașteptat).'

if [[ $MODE == --preflight || $MODE == --apply ]]; then
  LH=$(sha "$mpt/usr/lib/hao/libhao.dylib"); LI=$(sha "$mpt/usr/lib/hao/libhao_identity.dylib")
  log "volum viu: libhao ${LH:0:12}, identitate ${LI:0:12}, if/ $([[ -e $mpt/$REL_IF ]] && echo PREZENT || echo absent)"
  [[ $LH == "$OLD_LIBHAO" && $LI == "$OLD_IDENT" ]] || die 'volumul viu nu are libhao/identitatea referinței (o aplicare e deja făcută?).'
  [[ -e $mpt/$REL_IF ]] && die 'volumul viu are deja usr/lib/hao/if.'
  log "  lansator usr/libexec/hao (neatins): $(sha "$sm/usr/libexec/hao" | /usr/bin/cut -c1-12)"

  # --- modulul A
  if has A; then
    if [[ $MODE == --preflight ]]; then
      log 'modulul A: copiez fișierele GG-MODA-R1 de pe Data (doar citire)'
      /bin/rm -rf "$CK/payloadA"
      step 180 'citire A de pe Data' fetch_A "$CK/payloadA" || die 'nu pot citi fișierele modulului A de pe Data (vezi mai sus).'
    fi
    [[ -d $OUT/checkpoint/payloadA ]] || die 'lipsesc fișierele A din checkpoint (rulează --preflight).'
    check_A "$OUT/checkpoint/payloadA" || die 'fișierele modulului A nu sunt cele din GG-MODA-R1.'
    A_NEWL=$A_L; A_NEWI=$A_I
    log "A: libhao ${A_NEWL:0:16} ($(/usr/bin/stat -f %z "$OUT/checkpoint/payloadA/libhao.dylib") B), identitate ${A_NEWI:0:16} ✓"
  fi

  [[ $MODE == --apply ]] && CK="$OUT/tranzactie-$stamp"; /bin/mkdir -p "$CK"; REF=$CK
  log 'izolez volumul de sistem de Data...'
  data_down || die 'nu pot izola volumul de sistem de Data.'
  printf 'REFSNAP=%s\nREFNAME=%s\nDEV=%s\nVUUID=%s\nMODS=%s\nA_L=%s\nA_I=%s\n' "$REFSNAP" "$REFNAME" "$DEV" "$vuuid" "$MODS" "$A_NEWL" "$A_NEWI" > "$CK/ref.env"
  echo "$efisha" > "$CK/efi.sha256"; cp "$TMPD/rt.now" "$CK/rootto-inainte.txt"; snaps "$DEV" > "$CK/snapshots-inainte.txt"
  { for r in $HAOF; do echo "/$r"; done; for f in $IFLIST; do echo "/$REL_IF/$f"; done; } > "$CK/expected-paths.txt"
  step 1200 'inventar de metadate al referinței' meta_tree "$sm" "$CK/meta-ref.txt" || die 'inventarul referinței a eșuat sau a depășit limita.'
  log "  $(/usr/bin/wc -l < "$CK/meta-ref.txt" | /usr/bin/tr -d ' ') intrări"
  if [[ $MODE == --preflight ]]; then
    if step 1200 'volumul viu față de referință' equiv_ref "$mpt" "$sm" "$TMPD/lv"; then log "  volum viu = referință ✓ (mtime diferit la $(/usr/bin/grep -c . "$TMPD/lv.mt") nume)"
    else /usr/bin/head -12 "$TMPD/lv.bad" 2>/dev/null | logf; die 'volumul viu nu este echivalent cu referința.'; fi
    hao_sigs "$sm" > "$CK/hao-sigs-ref.txt"; hao_sigs "$mpt" > "$CK/hao-sigs-viu.txt"
    /usr/bin/cmp -s "$CK/hao-sigs-ref.txt" "$CK/hao-sigs-viu.txt" && log 'atribute /usr/lib/hao: identice referință/viu ✓' || die 'atributele /usr/lib/hao diferă.'
    log 'snapshoturi (toate rămân; nu se șterge nimic):'
    snaps "$DEV" | while IFS='|' read -r u n x; do [[ -n $u ]] || continue; pp=$(up "${u:0:8}"); rt=$(/usr/bin/grep "^$u|" "$TMPD/rt.now" | /usr/bin/cut -d'|' -f2)
      log "  $pp XID=$x RootTo=${rt:-?} $n$([[ $u == "$REFSNAP" ]] && echo '  [REFERINȚĂ ROLLBACK]')"; done
  fi
  step 600 'inventar Preboot' tree_inv "$PBG" "$CK/preboot-inainte" || die 'inventarul Preboot a eșuat.'
  { /usr/bin/grep -i cryptex "$CK/preboot-inainte.sha"; /usr/bin/grep -i cryptex "$CK/preboot-inainte.big"; } > "$CK/cryptex-inainte.txt"
  log "  Preboot: $(/usr/bin/wc -l < "$CK/preboot-inainte.meta" | /usr/bin/tr -d ' ') intrări; Cryptex: $(/usr/bin/wc -l < "$CK/cryptex-inainte.txt" | /usr/bin/tr -d ' ') fișiere"
  oc_list "$CK/meta-ref.txt" > "$CK/oclp-lista.txt"
  step 600 'hash OCLP/PSP/patcher' oc_hash "$sm" "$CK/oclp-lista.txt" "$CK/oclp-sha-inainte.txt" || die 'hash OCLP a eșuat.'
  log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$CK/oclp-lista.txt" | /usr/bin/tr -d ' ') fișiere cu hash salvat"
  IFH=$(/usr/bin/shasum -a 256 "$TMPD/if.sha256" | /usr/bin/cut -c1-16)
  TOKEN=$(printf '%s' "$MODS:$A_NEWL:$A_NEWI:$IFH:$REFSNAP:$vuuid:gg-snap-r1" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  RTOKEN=$(printf '%s' "$MODS:$A_NEWL:$A_NEWI:$IFH:$REFSNAP:$vuuid:gg-snap-r1-rollback" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  echo "TOKEN=$TOKEN" >> "$CK/ref.env"; echo "RTOKEN=$RTOKEN" >> "$CK/ref.env"
else
  TOKEN=$(/usr/bin/awk -F= '$1=="TOKEN"{print $2}' "$REF/ref.env"); RTOKEN=$(/usr/bin/awk -F= '$1=="RTOKEN"{print $2}' "$REF/ref.env")
fi

if [[ $MODE == --preflight ]]; then
  data_up >/dev/null 2>&1
  log ''; log "GG_SNAP_R1_PREFLIGHT=PASS (module $MODS; nimic scris pe discul E; referințe în $CK)"
  log "TOKEN aplicare : $TOKEN"
  log "TOKEN rollback : $RTOKEN"
  log "Aplicare : bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --apply --approve $TOKEN$([[ $MODS != A,B,C ]] && echo " --module $MODS")"
  log "Rollback : bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --rollback --approve $RTOKEN"
  exit 0
fi

# ---------------------------------------------------------------- [C] scrierea
log ''
if [[ $MODE == --apply ]]; then
  [[ $APPROVE == "$TOKEN" ]] || die 'tokenul lipsește sau nu corespunde celui din --preflight (sau ai schimbat --module).'
  echo "$CK" > "$OUT/ultima-tranzactie.txt"; TX=open; COMP_DONE=0; jrn INCEPUT
  log '--- [C] APLICARE (eșec înainte de bless → compensare automată din BE08ECE5) ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  put_new() {  # REL FIȘIER_NOU SHA_NOU
    local rel=$1 src=$2 want=$3 tgt="$mpt/$1" t
    t=$(/usr/bin/mktemp "$mpt/usr/lib/hao/.gg-xc-XXXXXX") || die 'nu pot crea fișierul temporar.'
    /bin/cat "$src" > "$t" && copy_attrs "$sm/$rel" "$t" || { /bin/rm -f "$t"; die "nu pot scrie temporarul pentru $rel."; }
    [[ $(sha "$t") == "$want" && "$(attr_sig "$t")" == "$(attr_sig "$sm/$rel")" ]] || { /bin/rm -f "$t"; die "temporarul pentru $rel nu e corect."; }
    /bin/mv -f "$t" "$tgt" || { /bin/rm -f "$t"; die "mv a eșuat pentru $rel."; }
    /bin/sync; log "  scris: $rel = ${want:0:12}"
  }
  if has A; then
    put_new usr/lib/hao/libhao.dylib "$OUT/checkpoint/payloadA/libhao.dylib" "$A_NEWL"
    put_new usr/lib/hao/libhao_identity.dylib "$OUT/checkpoint/payloadA/libhao_identity.dylib" "$A_NEWI"
  fi
  if [[ -n $IFLIST ]]; then if_install "$mpt" && log "  scris: $REL_IF ($NIF fișiere, atomic, hash-uri și atribute verificate)" || die 'instalarea if/ a eșuat.'; fi
  jrn FISIERE_OK
  log '  verificări înainte de bless:'
  [[ $(sha "$mpt/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log '    usr/libexec/hao neatins ✓' || die 'usr/libexec/hao diferă de referință.'
  for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$mpt/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] || die "$L diferă de referință."; done; log '    trusted-cdhashes, stub-identities, install.json neatinse ✓'
  step 1200 'diferența completă față de referință' diff_vs_ref "$mpt" "$TMPD/pre" || die 'diferența față de referință a eșuat sau a depășit limita.'
  log "    în setul așteptat: $(/usr/bin/grep -c . "$TMPD/pre.hao"); ALTELE: $(/usr/bin/grep -c . "$TMPD/pre.other") (așteptat 0)"
  [[ ! -s $TMPD/pre.other ]] || { /usr/bin/head -10 "$TMPD/pre.other" | logf; die 'modificări în afara setului așteptat.'; }
elif [[ $MODE == --rollback ]]; then
  [[ $APPROVE == "$RTOKEN" ]] || die 'tokenul de rollback lipsește sau nu corespunde.'
  log '--- [C] ROLLBACK din BE08ECE5 ---'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  log 'izolez volumul de sistem de Data...'
  data_down || die 'nu pot izola volumul de sistem de Data.'
  TX=rollback
  restore_all "$mpt" "$sm" || die 'restaurarea din referință a eșuat.'
fi

# ---------------------------------------------------------------- [D] updatePreboot + bless
if [[ $MODE == --apply || $MODE == --rollback ]]; then
  log '--- [D] updatePreboot + bless --create-snapshot ---'
  snaps "$DEV" > "$TMPD/snaps-pre-D.txt"
  data_up || die 'nu pot remonta Data înainte de updatePreboot.'
  STAGE=preboot; [[ $MODE == --apply ]] && jrn PREBOOT_IN_LUCRU
  pb_release
  step 1200 'updatePreboot' run_updatepreboot; uprc=$?
  /usr/bin/tail -2 "$OUT/updatePreboot-$stamp.log" 2>/dev/null | logf
  [[ $uprc == 0 ]] || die "updatePreboot a eșuat (rc=$uprc)."
  step 600 'bless --create-snapshot' run_bless; brc=$?
  /usr/bin/tail -2 "$OUT/bless-$stamp.log" 2>/dev/null | logf
  newsnap=$(/usr/bin/comm -13 <(/usr/bin/cut -d'|' -f1 "$TMPD/snaps-pre-D.txt" | /usr/bin/sort) <(snaps "$DEV" | /usr/bin/cut -d'|' -f1 | /usr/bin/sort))
  if [[ -n $newsnap ]]; then TX=snapshot; jrn "SNAPSHOT $newsnap"; fi
  [[ $brc == 0 ]] || die "bless a eșuat (rc=$brc)."
  log "  snapshot nou: $newsnap"
fi

# ---------------------------------------------------------------- [E] verificare (minimă)
log ''; log '--- [E] VERIFICARE ---'
ok=1
rootto "$DEV" > "$TMPD/rt.after"
rt=$(/usr/bin/grep '|true$' "$TMPD/rt.after" | /usr/bin/cut -d'|' -f1)
log "RootTo=true: ${rt:-niciunul}; snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.after" | /usr/bin/tr -d ' ')"
[[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.after") == 1 && -n $rt && $rt != "$REFSNAP" ]] && log '  RootTo = snapshot nou ✓' || { log '  RootTo nu indică exclusiv un snapshot nou ✗'; ok=0; }
/usr/bin/grep -q "^$REFSNAP|" "$TMPD/rt.after" && log "  referința $REFSNAP păstrată ✓" || { log "  LIPSEȘTE referința $REFSNAP ✗"; ok=0; }
/usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.after" | /usr/bin/sort) > "$TMPD/lipsa.txt"
[[ -s $TMPD/lipsa.txt ]] && { log '  un snapshot de dinainte lipsește ✗'; ok=0; } || log '  niciun snapshot de dinainte șters ✓'
rname=$(snaps "$DEV" | /usr/bin/grep "^$rt|" | /usr/bin/cut -d'|' -f2)
ns=$(mnt_snap "$DEV" "$rname") || { log '  nu pot monta snapshotul selectat ✗'; ok=0; ns=""; }
if [[ -n $ns ]]; then
  if [[ $MODE == --rollback ]]; then
    for r in usr/lib/hao/libhao.dylib usr/lib/hao/libhao_identity.dylib; do [[ $(sha "$ns/$r") == "$(sha "$sm/$r")" ]] && log "  $r = BE08ECE5 ✓" || { log "  $r ≠ BE08ECE5 ✗"; ok=0; }; done
    [[ -e $ns/$REL_IF ]] && { log "  $REL_IF încă prezent ✗"; ok=0; } || log "  $REL_IF absent ✓"
    step 1200 'snapshotul nou față de BE08ECE5' equiv_ref "$ns" "$sm" "$TMPD/rb" && log '  rollback: conținut identic cu BE08ECE5 ✓' || { log '  rollback: diferențe față de BE08ECE5 ✗'; /usr/bin/head -8 "$TMPD/rb.bad" 2>/dev/null | logf; ok=0; }
  else
    if has A; then
      [[ $(sha "$ns/usr/lib/hao/libhao.dylib") == "$A_NEWL" ]] && log "  libhao = ${A_NEWL:0:12} (A) ✓" || { log '  libhao ≠ A ✗'; ok=0; }
      [[ $(sha "$ns/usr/lib/hao/libhao_identity.dylib") == "$A_NEWI" ]] && log "  identitate = ${A_NEWI:0:12} (A) ✓" || { log '  identitate ≠ A ✗'; ok=0; }
    else
      [[ $(sha "$ns/usr/lib/hao/libhao.dylib") == "$OLD_LIBHAO" ]] && log '  libhao = 680bbd02 (neschimbat) ✓' || { log '  libhao schimbat ✗'; ok=0; }
    fi
    if [[ -n $IFLIST ]]; then
      n=$(/bin/ls "$ns/$REL_IF" 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ')
      ( cd "$ns/$REL_IF" 2>/dev/null && /usr/bin/shasum -a 256 -c "$TMPD/if.sha256" >/dev/null 2>&1 ) && [[ $n == "$NIF" ]] && log "  $REL_IF: $n fișiere, hash-uri ✓, atribute: $(attr_sig "$ns/$REL_IF" | /usr/bin/tr '\n' ' ')" || { log "  $REL_IF: $n fișiere sau hash-uri greșite ✗"; ok=0; }
    fi
    [[ $(sha "$ns/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log '  usr/libexec/hao = referință ✓' || { log '  usr/libexec/hao ≠ referință ✗'; ok=0; }
    for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$ns/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] || { log "  $L ≠ referință ✗"; ok=0; }; done
  fi
  step 600 'hash OCLP/PSP/patcher' oc_hash "$ns" "$REF/oclp-lista.txt" "$TMPD/oclp-dupa.txt"
  /usr/bin/cmp -s "$REF/oclp-sha-inainte.txt" "$TMPD/oclp-dupa.txt" && log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$TMPD/oclp-dupa.txt" | /usr/bin/tr -d ' ') fișiere identice ✓" || { log '  OCLP/PSP/patcher diferit ✗'; ok=0; }
fi
if pb_mount && [[ -d ${PBG:-} ]]; then
  step 600 'inventar Preboot după' tree_inv "$PBG" "$TMPD/pb-dupa"
  { /usr/bin/grep -i cryptex "$TMPD/pb-dupa.sha"; /usr/bin/grep -i cryptex "$TMPD/pb-dupa.big"; } > "$TMPD/cx.txt"
  /usr/bin/cmp -s "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" && log '  Cryptex: identic ✓' || { log '  Cryptex diferit ✗'; ok=0; }
  tree_cmp "$REF/preboot-inainte" "$TMPD/pb-dupa" && log '  restul Preboot: identic' || log '  restul Preboot: regenerat de updatePreboot (informativ, ca la RECON-R1)'
fi
[[ $(sha "$sm/usr/lib/hao/libhao.dylib") == "$OLD_LIBHAO" && ! -e $sm/$REL_IF ]] && log "  referința $REFSNAP intactă ✓" || { log '  referința s-a schimbat ✗'; ok=0; }
e2=""; [[ -n ${efisha:-} ]] && e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
[[ -z ${efisha:-} || $e2 == "$efisha" ]] && log '  EFI: identic ✓' || { log '  EFI: DIFERIT ✗'; ok=0; }

log ''
if [[ $ok == 1 ]]; then
  [[ $MODE == --apply ]] && { TX=committed; jrn COMMIS; }
  case $MODE in
    --apply)    log "GG_SNAP_R1_APLICARE=PASS (module $MODS în snapshotul nou $rt, selectat pentru pornire; BE08ECE5 păstrat; OCLP/PSP/EFI/Cryptex neschimbate)."
                log "Pasul următor: ejectează discul, pune-l în MacBook, pornește; apoi GG-SNAPSHOT-R1-Dupa.command."
                log "Rollback (disc la iMac): bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --rollback --approve $RTOKEN";;
    --rollback) log "GG_SNAP_R1_ROLLBACK=PASS (snapshot nou $rt = conținutul BE08ECE5, selectat pentru pornire)";;
    --verify)   log "GG_SNAP_R1_VERIFICARE=PASS ($rt)";;
  esac
  exit 0
else
  [[ $MODE == --apply ]] && { TX=snapshot; jrn 'VERIFICARE_ESUATA'; }
  log "GG_SNAP_R1_${MODE#--}=FAIL — NU porni MacBook-ul; trimite raportul (rollback: --rollback --approve $RTOKEN)."
  exit 4
fi
