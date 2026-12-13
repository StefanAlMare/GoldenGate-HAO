#!/bin/bash
# GG-C2N-05-P5Q R2 · CORE2 · instalarea Golden C2N-B pe P5Q, cu R271 păstrat (copie brută exactă înainte)
#   sau, R296, cu derogarea proprietarului: fără copie R271 (--instalare TOKEN DEROGARE-FARA-COPIE)
#
# Moduri (toate cu sudo, din Tahoe pe P5Q; comenzile vin una câte una, prin GG-C2N-05-P5Q-IMAC.sh):
#   --verificare        DOAR CITIRE. Găsește containerul Golden R271 (grupul 563CB3BC…, snapshotul de pornire
#                       com.apple.bless.8FBDDAE3…, partiția de 245.989.638.144 B de pe discul intern, nu sistemul pornit),
#                       amprentează celelalte partiții, Tahoe și EFI, estimează mărimea copiei, verifică locul liber
#                       și SHA-256 al kitului. Tipărește TOKEN-ul.
#   --copie TOKEN       Demontează volumele R271 (unmountDisk, fără eject și fără scriere), citește brut toată partiția și o scrie
#                       comprimată lângă kit (../copie-R271), cu SHA-256 al conținutului brut; apoi o recitește și verifică.
#                       Pe partiție nu scrie nimic.
#   --instalare TOKEN   Cere copia verificată, din aceeași pornire a lui Tahoe. asr restore --erase al C2N-B doar în
#                       partiția R271, apoi verifică: restul discului, Tahoe și EFI identice; containerul nou complet.
#   --instalare TOKEN DEROGARE-FARA-COPIE
#                       R296, derogarea lui proprietar (13.12.2026: calculator de probă): fără copie R271, deci fără revenire.
#                       Rămân toate celelalte verificări: TOKEN, identitatea discului și a partiției, containerul R271
#                       (grup, snapshot de pornire), amprenta celorlalte partiții, Tahoe și EFI (efectivă), SHA-ul
#                       integral al imaginii chiar înainte de asr, verificarea completă de după. Volumele R271 se
#                       demontează cu force (conținutul se șterge oricum). Derogarea se scrie în stare/derogare.txt.
#                       Dacă asr sau verificarea de după eșuează, aceeași comandă reia instalarea (marcaj
#                       stare/instalare-inceputa.txt, același TOKEN); după PASS, o nouă instalare peste C2N-B e refuzată.
#   --revenire TOKEN    Scrie copia brută înapoi în aceeași partiție (găsită după poziție și mărime): SHA-256 verificat
#                       înainte, la scriere și la recitire. R271 revine exact; containerul apare după repornire.
# Repetiția pe iMac (doar disc virtual): GG_SIM_DISK=diskN GG_SIM_COPIE=DIR (o folosește GG-C2N-04).
#
# Copia independentă: după --copie, „preia” de pe iMac aduce copia pe iMac (alt disc fizic) și o verifică acolo;
# --instalare refuză fără dovada ei, cu excepția derogării explicite DEROGARE-FARA-COPIE (R296).
# Ce NU face niciodată: nu scrie pe discul întreg sau în tabela de partiții, în containerul Tahoe, în EFI, Windows,
# Windows Recovery, Linux; nu scrie NVRAM; nu scrie în altă partiție decât cea identificată.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
MODE=${1:-}; ARG=${2:-}; DER=${3:-}; DEROG_WORD=DEROGARE-FARA-COPIE
HERE=$(cd "$(dirname "$0")" && pwd)
SIM=${GG_SIM_DISK:-}
MN=$(echo "${MODE#--}" | tr a-z A-Z)
ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*"; }
die() { echo "[$(ts)] OPRIT: $*"; echo "GG_C2N_05_${MN:-X}=FAIL"; exit 1; }
[[ $EUID == 0 ]] || { echo 'Rulează cu sudo.'; exit 1; }
case $MODE in --verificare|--copie|--instalare|--revenire) ;; *) sed -n 2,30p "$0"; exit 1;; esac
(( $# <= 3 )) || die 'prea multe argumente.'
# R296: derogarea se dă explicit, doar la --instalare, doar cu cuvântul exact
[[ -z $DER || ( $MODE == --instalare && $DER == "$DEROG_WORD" ) ]] || die "al treilea argument e permis doar ca: --instalare TOKEN $DEROG_WORD"

# R292: identificator unic de execuție; codul final real se scrie în stare/ultima-executie.txt
RUNID="$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"
CONF=$HERE/GG-C2N-B.conf
[[ -f $CONF && -f $HERE/KIT.sha256 ]] || die "kitul e incomplet lângă script ($HERE)."
# R292: integritatea întâi (KIT.sha256 acoperă conf, manifestele și scripturile), apoi conf citită declarativ, nu executată
while read -r _ kf; do [[ -f $HERE/$kf ]] || die "kitul e incomplet lângă script ($HERE): lipsește $kf."; done < "$HERE/KIT.sha256"
( cd "$HERE" && /usr/bin/shasum -a 256 -c KIT.sha256 ) > /dev/null 2>&1 || { ( cd "$HERE" && /usr/bin/shasum -a 256 -c KIT.sha256 2>&1 | grep -v ': OK$' | head -5 ); die 'fișierele mici ale kitului nu corespund cu KIT.sha256.'; }
H64='^[0-9a-f]{64}$'; UU='[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}'
conf_rule() {  # CHEIE -> regex permis ("" = cheie nepermisă)
  case $1 in
    DMG_NAME) echo '^GG-C2N-B\.dmg$';; DMG_SHA|CX_SHA|BOOTKC_SHA|IMG_SHA|SYSKC_SHA) echo "$H64";;
    SRCVOL) echo '^[A-Za-z0-9._-]{1,64}$';; SRCSNAP|R271_SNAP) echo "^com\\.apple\\.bless\\.$UU\$";;
    CX_SIZE|R271_PSIZE) echo '^[1-9][0-9]{0,14}$';; DARWIN) echo '^Darwin Kernel Version [0-9.]{1,12}$';;
    R271_GROUP) echo "^$UU\$";; *) echo '';;
  esac
}
SEEN=" "
while IFS= read -r line || [[ -n $line ]]; do
  [[ -z $line || $line == \#* ]] && continue
  [[ $line =~ ^([A-Z0-9_]+)=(.*)$ ]] || die "conf: linie nepermisă: ${line:0:60}"
  k=${BASH_REMATCH[1]}; v=${BASH_REMATCH[2]}
  [[ $v =~ ^\'(.*)\'$ ]] && v=${BASH_REMATCH[1]}
  re=$(conf_rule "$k"); [[ -n $re ]] || die "conf: cheie nepermisă: $k"
  [[ $SEEN == *" $k "* ]] && die "conf: cheie repetată: $k"
  [[ $v =~ $re ]] || die "conf: valoare nepermisă pentru $k"
  printf -v "$k" '%s' "$v"; SEEN="$SEEN$k "
done < "$CONF"
for k in DMG_NAME DMG_SHA SRCVOL SRCSNAP CX_SIZE CX_SHA BOOTKC_SHA DARWIN R271_GROUP R271_SNAP R271_PSIZE; do
  [[ $SEEN == *" $k "* ]] || die "conf: lipsește $k"
done
DMG=$HERE/$DMG_NAME; SYSCHK=$HERE/GG-C2N-B.system-files.sha256; SYSMETA=$HERE/GG-C2N-B.installed-meta.txt
if [[ -n $SIM ]]; then
  CP=${GG_SIM_COPIE:?GG_SIM_COPIE lipsă}; ST=$CP/stare; IND=$CP/independenta.ok
else
  CP=$(cd "$HERE/.." && pwd)/copie-R271; ST=$HERE/stare; IND=$HERE/jurnale/copie-independenta.ok
fi
GZ=$CP/R271-partitie.raw.gz
mkdir -p "$ST" || die "nu pot crea $ST."
# R292: blocare exclusivă (mkdir atomic); o blocare rămasă de la un proces mort se preia, cu jurnal
LOCK=$ST/blocare; LOCKED=0
if ! mkdir "$LOCK" 2>/dev/null; then
  op=$(cut -d'|' -f1 "$LOCK/pid" 2>/dev/null)
  if [[ -n $op ]] && kill -0 "$op" 2>/dev/null; then die "altă execuție GG-C2N-05 rulează deja ($(cat "$LOCK/pid")). Nu pornesc a doua."; fi
  echo "[$(ts)] blocare rămasă de la o execuție oprită ($(cat "$LOCK/pid" 2>/dev/null)); o preiau"
  rm -rf "$LOCK"; mkdir "$LOCK" || die 'nu pot lua blocarea.'
fi
LOCKED=1; echo "$$|$RUNID|$MODE" > "$LOCK/pid"
finish() { local rc=$?; echo "$RUNID|${MODE#--}|$rc|$(date +%s)" > "$ST/ultima-executie.txt"; [[ $LOCKED == 1 ]] && rm -rf "$LOCK"; exit $rc; }
trap finish EXIT

pl() { /usr/bin/plutil -extract "$2" raw -o - "$1" 2>/dev/null; }
dinfo() { /usr/sbin/diskutil info -plist "$1" > "$ST/di.plist" 2>/dev/null || return 1; }
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
gib() { echo $(( $1 / 1073741824 )); }
bootid() { /usr/sbin/sysctl -n kern.boottime | sed -n 's/^{ sec = \([0-9]*\),.*/\1/p'; }
pass() { log "GG_C2N_05_$MN=PASS · execuție $RUNID"; exit 0; }
diskid() {  # DISC -> identitatea persistentă a discului (limitată tranzacției)
  /usr/sbin/diskutil info -plist "$1" > "$ST/w.plist" 2>/dev/null || return 1
  local mn sz tp; mn=$(pl "$ST/w.plist" MediaName); sz=$(pl "$ST/w.plist" Size); tp=$(pl "$ST/w.plist" DeviceTreePath)
  [[ -n $sz ]] || return 1
  echo "${mn:-fără-nume}|$sz|${tp:-fără-cale}"
}
puuid_of() { parts "$W" | awk -F'|' -v P="$1" '$1==P{u=$5; gsub(/"/,"",u); print u}'; }
check_ident() {  # TARGET : discul și partiția sunt cele de la --verificare (identități persistente)
  local d u; d=$(diskid "$W") || die "nu pot citi identitatea discului $W."
  [[ $d == "$(cat "$ST/disc-id.txt")" ]] || die "discul $W nu mai este cel de la --verificare ($d)."
  u=$(puuid_of "$1"); [[ -n $u && $u == "$PUUID" ]] || die "partiția $1 are UUID ${u:-necitit}, nu $PUUID (cel de la --verificare)."
}
raw_read_test() {  # (ținta T) citirea brută trebuie să dea exact 1 MiB (altfel: acces brut refuzat)
  dd if="/dev/r$T" of="$ST/raw-test.bin" bs=1048576 count=1 2> "$ST/raw-test.err"
  local rc=$? n; n=$(stat -f %z "$ST/raw-test.bin" 2>/dev/null || echo 0); rm -f "$ST/raw-test.bin"
  if [[ $rc != 0 || $n != 1048576 ]]; then
    cat "$ST/raw-test.err"
    grep -q 'Operation not permitted' "$ST/raw-test.err" && die "macOS refuză accesul brut la /dev/r$T (Operation not permitted): aplicația din care rulezi (Terminal; prin ssh: Partajare > Login la distanță > „Acces complet la disc pentru utilizatorii la distanță”) are nevoie de Acces complet la disc. Nimic atins."
    die "citirea brută a /dev/r$T a eșuat (rc=$rc, $n B). Nimic atins."
  fi
}
keepawake() { /usr/bin/caffeinate -ims -w $$ >/dev/null 2>&1 & }

# ---------------------------------------------------------------- discul și sistemul pornit
boot_info() {
  /usr/sbin/diskutil info -plist / > "$ST/root.plist" 2>/dev/null
  BOOTSTORE=$(pl "$ST/root.plist" APFSPhysicalStores.0.APFSPhysicalStore); BOOTCONT=$(pl "$ST/root.plist" APFSContainerReference)
  [[ -n $BOOTSTORE && -n $BOOTCONT ]] || die 'nu pot citi containerul sistemului pornit.'
  dinfo "$BOOTSTORE" || die "nu citesc $BOOTSTORE."; BOOTW=$(pl "$ST/di.plist" ParentWholeDisk)
  if [[ -n $SIM ]]; then
    [[ $SIM =~ ^disk[0-9]+$ ]] || die 'disc virtual invalid.'
    dinfo "$SIM" || die "nu găsesc $SIM."
    [[ $(pl "$ST/di.plist" VirtualOrPhysical) == Virtual ]] || die "$SIM nu este un disc-imagine (repetiția refuză discurile fizice)."
    W=$SIM
  else
    W=$BOOTW
  fi
  [[ $W =~ ^disk[0-9]+$ ]] || die "discul întreg necunoscut ($W)."
}
parts() {  # DISC -> BSD|Base|Size|Content|UUID pentru fiecare partiție
  /usr/sbin/ioreg -r -c IOMedia -k Base -d 1 | awk -v W="$1" '
    /"Base" =/{b=$NF} /"Size" =/{s=$NF} /"Content" =/{c=$NF} /"UUID" =/{u=$NF}
    /"BSD Name" =/{n=$NF; gsub(/"/,"",n); if (n ~ "^" W "s[0-9]+$") print n "|" b "|" s "|" c "|" u; b=s=c=u=""}' | sort
}
cont_of() { /usr/sbin/diskutil info -plist "$1" > "$ST/t.plist" 2>/dev/null && pl "$ST/t.plist" APFSContainerReference; }
cont_uuid() { /usr/sbin/diskutil apfs list "$1" 2>/dev/null | awk '/^\+-- Container /{print $4; exit}'; }
vol_role() { /usr/sbin/diskutil apfs list "$1" | awk -v R="($2)" '/Volume Disk \(Role\)/{ if ($NF==R) {print $(NF-1)} }' | head -1; }
rootto() {  # VOL -> UUID|nume|RootTo ; diskutil cere volumul montat: îl montez doar-citire, temporar
  local mp ours=0
  mp=$(/usr/sbin/diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then /usr/sbin/diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$ST/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && /usr/sbin/diskutil unmount "$1" >/dev/null 2>&1
  /usr/bin/plutil -p "$ST/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}

# ---------------------------------------------------------------- ținta R271
find_r271() {  # containerul R271 atașat -> T C SYS GROUP SNAP BASE PSIZE PUUID CUUID
  local n=0 p b sz ct u c s g sn
  parts "$W" > "$ST/parts.txt"; : > "$ST/candidati.txt"
  while IFS='|' read -r p b sz ct u <&3; do
    [[ $p == "$BOOTSTORE" ]] && continue
    c=$(cont_of "$p"); [[ -n $c && $c != "$BOOTCONT" ]] || continue
    if [[ -n $SIM ]]; then
      /usr/sbin/diskutil apfs list "$c" | grep -Eq 'Name: +GGOLD-R271 \(' || continue
      s=-; g=repetitie; sn=repetitie
      echo "$p|$c|volum GGOLD-R271 (repetiție)" >> "$ST/candidati.txt"
    else
      s=$(vol_role "$c" System); [[ -n $s ]] || continue
      g=$(/usr/sbin/diskutil info -plist "$s" > "$ST/s.plist" 2>/dev/null; pl "$ST/s.plist" APFSVolumeGroupID)
      sn=$(rootto "$s" | awk -F'|' '$3=="true"{print $2}' | head -1)
      echo "$p|$c|System=$s|grup=$g|pornire=${sn:-niciunul}" >> "$ST/candidati.txt"
      [[ $g == "$R271_GROUP" && $sn == "$R271_SNAP" ]] || continue
    fi
    n=$((n+1)); T=$p; C=$c; SYS=$s; GROUP=$g; SNAP=$sn; BASE=$b; PSIZE=$sz; PUUID=${u//\"/}
  done 3< "$ST/parts.txt"
  log "containere APFS pe $W (în afara sistemului pornit):"; sed 's/^/    /' "$ST/candidati.txt"
  [[ $n == 1 ]] || die "găsesc $n containere R271 (grup $R271_GROUP, pornire $R271_SNAP); trebuie exact unul."
  CUUID=$(cont_uuid "$C")
  dinfo "$T" || die "nu citesc $T."
  [[ $(pl "$ST/di.plist" ParentWholeDisk) == "$W" && $T =~ ^${W}s[0-9]+$ ]] || die "$T nu este o partiție a lui $W."
  if [[ -z $SIM ]]; then
    [[ $PSIZE == "$R271_PSIZE" ]] || die "partiția R271 are $PSIZE B, nu $R271_PSIZE."
    [[ $(pl "$ST/di.plist" Internal) == true ]] || die 'partiția R271 nu este pe discul intern.'
  fi
  [[ $T != "$BOOTSTORE" && $C != "$BOOTCONT" ]] || die 'ținta este sistemul pornit.'
  [[ -n $CUUID && -n $BASE && -n $PSIZE ]] || die 'identitatea țintei e incompletă.'
  log "R271: /dev/$T pe /dev/$W · poziție $BASE · $PSIZE B · container $C ($CUUID) · grup $GROUP · pornire $SNAP"
  log "sistemul pornit: container $BOOTCONT pe $BOOTSTORE (neatins)"
}
read_tinta() {
  [[ -f $ST/tinta.txt && -f $ST/token.txt ]] || die 'rulează întâi --verificare.'
  IFS='|' read -r TW T BASE PSIZE PUUID CUUID GROUP SNAP < "$ST/tinta.txt"
  [[ -n $ARG && $ARG == "$(cat "$ST/token.txt")" ]] || die 'TOKEN lipsă sau diferit de cel din --verificare.'
}
locate() {  # după poziție și mărime, pe discul W -> LT
  LT=$(parts "$W" | awk -F'|' -v B="$BASE" -v S="$PSIZE" '$2==B && $3==S {print $1}')
  [[ -n $LT && $(echo "$LT" | wc -l | tr -d ' ') == 1 ]] || die "nu găsesc partiția R271 (poziție $BASE, $PSIZE B) pe $W."
  [[ $LT != "$BOOTSTORE" ]] || die 'poziția R271 este acum sistemul pornit.'
}

# ---------------------------------------------------------------- amprente (fără conținutul țintei)
fp_parts() { parts "$W" | grep -v "^$1|" > "$2"; }
fp_rest() {  # FIȘIER: containerul pornit + fișierele EFI
  {
    echo "## containerul sistemului pornit $BOOTCONT"
    /usr/sbin/diskutil apfs list "$BOOTCONT" 2>/dev/null | grep -E 'Container Reference|APFS Container Reference|Volume UUID|Volume Disk \(Role\)|Name:|Snapshot:|Physical Store' | sed 's/  */ /g'
    echo "## EFI"
    local e em efi_ours=0
    e=$(parts "$W" | awk -F'|' '$4 ~ /00000000-0000-4000-8000-000000000009/{print $1}' | head -1)
    if [[ -n $e ]]; then
      em=$(/usr/sbin/diskutil info "$e" | awk -F': *' '/Mount Point/{print $2}')
      if [[ -z $em ]]; then /usr/sbin/diskutil mount readOnly "$e" >/dev/null 2>&1 && efi_ours=1; em=$(/usr/sbin/diskutil info "$e" | awk -F': *' '/Mount Point/{print $2}'); fi
      if [[ -n $em && -d $em ]]; then
        echo "EFI $e: fișiere"
        (cd "$em" && find . -type f ! -path './.fseventsd/*' ! -path './.Spotlight-V100/*' ! -name '.DS_Store' ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2) > "$ST/efi-list.txt"
        local frc=$?; cat "$ST/efi-list.txt"
        [[ $frc == 0 && -s $ST/efi-list.txt ]] || echo "EFI_NEVERIFICAT: listarea a eșuat sau e goală"
      else echo "EFI_NEVERIFICAT: $e nu se poate monta"; fi
      [[ $efi_ours == 1 ]] && /usr/sbin/diskutil unmount "$e" >/dev/null 2>&1
    else echo "EFI_NEVERIFICAT: nu găsesc partiția EFI pe $W"; fi
  } > "$1"
  # R292: verificarea EFI trebuie să fie efectivă; două rezultate neverificate identice nu sunt PASS
  ! grep -q '^EFI_NEVERIFICAT' "$1"
}
same_fp() {  # TARGET -> compară cu amprenta de la --verificare
  fp_parts "$1" "$ST/amprenta-partitii-acum.txt"
  fp_rest "$ST/amprenta-rest-acum.txt" || { grep '^EFI_NEVERIFICAT' "$ST/amprenta-rest-acum.txt"; return 3; }
  cmp -s "$ST/amprenta-partitii.txt" "$ST/amprenta-partitii-acum.txt" || { diff "$ST/amprenta-partitii.txt" "$ST/amprenta-partitii-acum.txt" | head -10; return 1; }
  cmp -s "$ST/amprenta-rest.txt" "$ST/amprenta-rest-acum.txt" || { diff "$ST/amprenta-rest.txt" "$ST/amprenta-rest-acum.txt" | head -10; return 2; }
}
dmg_ident() { stat -f '%z|%m|%i' "$DMG"; }

# ---------------------------------------------------------------- fluxuri cu SHA-256 (fifo, fără >( ))
fifo() { rm -f "$1"; mkfifo "$1" || die "nu pot crea $1."; }
sha_bg() { /usr/bin/shasum -a 256 < "$1" | awk '{print $1}' > "$2" & }
dd_bytes() { awk '/bytes transferred/{b=$1} END{print b+0}' "$1"; }
# R293: fără `diskutil eject`. Sonda din 13.12 a arătat că eject pe containerul sintetizat detașează tot discul-imagine
# (nodul /dev/rdiskNsM dispare, dd ar crea un fișier în /dev, refuzat). Demontarea tuturor volumelor (unmountDisk) e
# suficientă: partiția se deschide pentru scriere, iar containerul fără volume montate nu mai scrie nimic.
vols_mounted() {  # CONTAINER -> volumele montate (gol = niciunul)
  local v mp
  for v in $(/usr/sbin/diskutil apfs list "$1" 2>/dev/null | awk '/Volume Disk \(Role\)/{for(i=1;i<=NF;i++) if($i ~ /^disk[0-9]+s[0-9]+$/) print $i}'); do
    /usr/sbin/diskutil info -plist "$v" > "$ST/vm.plist" 2>/dev/null || { echo "$v(necitit)"; continue; }
    mp=$(pl "$ST/vm.plist" MountPoint)
    [[ -n $mp ]] && echo "$v"
  done
}
quiesce_target() {  # TARGET [force] : demontează toate volumele containerului de pe partiție, fără scriere și fără eject
  local c f=""; c=$(cont_of "$1"); [[ ${2:-} == force ]] && f=force
  if [[ -n $c ]]; then
    log "demontez volumele containerului $c de pe $1 (unmountDisk${f:+ force}, fără eject, fără scriere)"
    /usr/sbin/diskutil unmountDisk $f "$c" > "$ST/unmount.log" 2>&1 || { cat "$ST/unmount.log"; die "nu pot demonta volumele din $c. Nimic scris."; }
    sleep 2
    [[ -z $(vols_mounted "$c") ]] || die "volume încă montate în $c: $(vols_mounted "$c" | tr '\n' ' '). Nimic scris."
  fi
  [[ -e "/dev/r$T" ]] || die "nodul /dev/r$T a dispărut după demontare. Nimic scris."
}
head_sha() {  # (ținta T) -> SHA-256 al primilor 16 MiB (superblocul containerului APFS se rescrie la orice scriere)
  dd if="/dev/r$T" of="$ST/head.bin" bs=1048576 count=16 2>/dev/null || return 1
  [[ $(stat -f %z "$ST/head.bin") == 16777216 ]] || return 1
  sha "$ST/head.bin"; rm -f "$ST/head.bin"
}
progress() {  # PID-FILE ERR-FILE OUT-FILE : jurnal la 2 minute; garda de spațiu
  local t0 now last=0 pid b free o
  t0=$(date +%s)
  while sleep 15; do
    [[ -s $1 ]] || continue
    pid=$(cat "$1"); kill -0 "$pid" 2>/dev/null || return 0
    if [[ -n $3 ]]; then
      free=$(df -k "$CP" | awk 'NR==2{print $4}')
      if (( free < 8388608 )); then echo "[$(ts)] GARDĂ: sub 8 GiB liberi lângă copie: opresc citirea (partiția nu a fost atinsă)"; touch "$ST/garda"; kill "$pid"; return 0; fi
    fi
    now=$(date +%s)
    if (( now - last >= 120 )); then
      kill -INFO "$pid" 2>/dev/null; sleep 1; b=$(dd_bytes "$2")
      o=""; [[ -n $3 ]] && o=", copie $(gib "$(stat -f %z "$3" 2>/dev/null || echo 0)") GiB, liber $(( free / 1048576 )) GiB"
      echo "[$(ts)]   ... $(( (now - t0) / 60 )) min: $(gib "$b") / $(gib "$PSIZE") GiB$o"; last=$now
    fi
  done
}
reread_gz() {  # verifică GZ (sau .part) -> SHA brut și mărime
  local f=$1 n
  fifo "$ST/f3"; sha_bg "$ST/f3" "$ST/sha-recitire.txt"; local s3=$!
  /usr/bin/gunzip -c "$f" | tee "$ST/f3" | wc -c | tr -d ' ' > "$ST/n-recitire.txt"; local p=("${PIPESTATUS[@]}")
  wait $s3; rm -f "$ST/f3"; n=$(cat "$ST/n-recitire.txt")
  [[ ${p[0]} == 0 && ${p[1]} == 0 ]] || { log "  decomprimarea a eșuat (${p[*]})"; return 1; }
  [[ $n == "$PSIZE" ]] || { log "  mărime decomprimată $n ≠ $PSIZE"; return 1; }
  [[ $(cat "$ST/sha-recitire.txt") == "$RAWSHA" ]] || { log "  SHA-256 recitit $(cat "$ST/sha-recitire.txt") ≠ $RAWSHA"; return 1; }
}

# ---------------------------------------------------------------- --verificare
do_verificare() {
  log "=== GG-C2N-05 · --verificare (doar citire) · $(sw_vers -productVersion) $(sw_vers -buildVersion) · Darwin $(uname -r)${SIM:+ · REPETIȚIE pe $SIM} ==="
  [[ -f $DMG && -f $SYSCHK && -f $SYSMETA ]] || die "kitul e incomplet lângă script ($HERE)."
  log "fișierele kitului: conform KIT.sha256 ✓ · conf citită declarativ ✓ · execuție $RUNID"
  if [[ -f $ST/copie.ok ]]; then
    die "există deja o copie R271 verificată ($GZ, TOKEN $(cat "$ST/token.txt" 2>/dev/null)). Nu refac verificarea peste ea: pentru instalare sau revenire folosește TOKEN-ul existent."
  fi
  [[ -f $ST/instalare-terminata.txt ]] && die "C2N-B este deja instalat aici (execuția $(cut -d'|' -f2 "$ST/instalare-terminata.txt")). Nu pregătesc o nouă instalare peste el."
  [[ -f $ST/instalare-inceputa.txt ]] && die "o instalare cu derogare a început (TOKEN $(cut -d'|' -f1 "$ST/instalare-inceputa.txt")) și nu s-a terminat: reia-o cu --instalare TOKEN $DEROG_WORD, nu cu --verificare."
  boot_info; find_r271
  rm -f "$ST/token.txt"
  [[ -n $PUUID ]] || die "partiția $T nu are UUID citibil."
  echo "$W|$T|$BASE|$PSIZE|$PUUID|$CUUID|$GROUP|$SNAP" > "$ST/tinta.txt"
  diskid "$W" > "$ST/disc-id.txt" || die "nu pot citi identitatea persistentă a discului $W."
  log "identitate: disc $(cat "$ST/disc-id.txt") · partiție $PUUID (valabile doar pentru această tranzacție)"
  raw_read_test; log "citirea brută a /dev/r$T: 1 MiB ✓"
  fp_parts "$T" "$ST/amprenta-partitii.txt"
  fp_rest "$ST/amprenta-rest.txt" || { grep '^EFI_NEVERIFICAT' "$ST/amprenta-rest.txt"; die 'EFI nu poate fi verificat efectiv (montare doar-citire și listare SHA-256); fără EFI verificat nu continui.'; }
  log "EFI: $(grep -c '^[0-9a-f]\{64\} ' "$ST/amprenta-rest.txt") fișiere cu SHA-256 (montat doar-citire) ✓"
  log "amprentă: $(grep -c . "$ST/amprenta-partitii.txt") partiții + $(grep -c . "$ST/amprenta-rest.txt") linii (Tahoe, EFI)"
  parts "$W" | sed 's/^/    /'
  /usr/sbin/diskutil apfs list "$C" | grep -E 'Capacity In Use|Capacity Not Allocated|Name:' | sed 's/^ */    /'
  if [[ -z $SIM ]]; then
    log "TRIM (informativ): $(system_profiler SPSerialATADataType 2>/dev/null | awk -F': *' '/TRIM Support/{print $2; exit}')"
  fi
  # estimarea copiei: 512 eșantioane de 1 MiB, citite brut; un eșantion nenul se socotește necomprimabil
  local nb stride i k c nz=0 N=512 est need free
  nb=$(( PSIZE / 1048576 )); (( nb < N )) && N=$nb
  (( N > 0 )) || die 'partiție prea mică.'; stride=$(( nb / N ))
  for (( i = 0; i < N; i++ )); do
    k=$(( i * stride + (RANDOM * 32768 + RANDOM) % stride ))
    dd if="/dev/r$T" of="$ST/smp.bin" bs=1048576 skip=$k count=1 2>/dev/null || die "citirea brută (eșantion $i) a eșuat."
    [[ $(stat -f %z "$ST/smp.bin") == 1048576 ]] || die "eșantionul $i are $(stat -f %z "$ST/smp.bin") B, nu 1 MiB: o citire goală nu e rezultat."
    c=$(tr -d '\000' < "$ST/smp.bin" | head -c 1 | wc -c | tr -d ' ')
    [[ $c != 0 ]] && nz=$((nz + 1))
  done
  # necesarul NU presupune compresie (R290): partiția întreagă + 0,1% (cazul cel mai rău gzip) + 10 GiB rezervă
  est=$(( PSIZE / N * nz )); need=$(( PSIZE + PSIZE / 1000 + 10737418240 ))
  free=$(( $(df -k "$(dirname "$CP")" | awk 'NR==2{print $4}') * 1024 ))
  FITS=1; (( free >= need )) || FITS=0
  log "copia R271: necesar fără nicio presupunere de compresie $(gib "$need") GiB (partiția $PSIZE B + 0,1% + 10 GiB); liber lângă kit $(gib "$free") GiB"
  log "  (informativ: $nz/$N eșantioane nenule; mărimea reală a copiei se știe doar după --copie)"
  [[ $FITS == 1 ]] && log 'locul pentru copie: ajunge ✓' || log "locul pentru copie NU ajunge; --copie refuză (contează doar pentru varianta cu copie; --instalare TOKEN $DEROG_WORD nu face copie). Nu am șters nimic."
  log 'verific imaginea C2N-B (SHA-256, o singură dată)...'
  local s; s=$(sha "$DMG"); [[ $s == "$DMG_SHA" ]] || die "SHA-256 imagine $s ≠ $DMG_SHA (transfer corupt)."
  log "imaginea: ${s:0:16}… ✓ · snapshotul sursă: $SRCSNAP"
  rm -f "$ST/smp.bin"
  echo "$W|$T|$BASE|$PSIZE|$PUUID|$CUUID|$(dmg_ident)|$s|$FITS|$est" > "$ST/check.txt"
  TOKEN=$(cat "$ST/check.txt" "$ST/disc-id.txt" "$ST/amprenta-partitii.txt" "$ST/amprenta-rest.txt" | shasum -a 256 | cut -c1-12)
  [[ ${#TOKEN} == 12 ]] || die 'TOKEN.'
  echo "$TOKEN" > "$ST/token.txt"
  log "TOKEN=$TOKEN"
  pass
}

# ---------------------------------------------------------------- --copie
do_copie() {
  read_tinta; keepawake
  log "=== GG-C2N-05 · --copie (partiția R271 doar citită)${SIM:+ · REPETIȚIE pe $SIM} ==="
  local FITS bid c ps
  FITS=$(cut -d'|' -f11 "$ST/check.txt")
  [[ $FITS == 1 ]] || die 'la --verificare locul pentru copie nu ajungea.'
  boot_info; [[ $W == "$TW" ]] || die "discul întreg este acum $W, nu $TW."
  locate; [[ $LT == "$T" ]] || die "partiția R271 este acum $LT, nu $T (rulează din nou --verificare)."
  check_ident "$T"
  bid=$(bootid); [[ -n $bid ]] || die 'nu pot citi momentul pornirii.'
  c=$(cont_of "$T")
  if [[ -n $c ]]; then
    [[ $(cont_uuid "$c") == "$CUUID" ]] || die 'containerul de pe partiție nu mai este cel de la --verificare.'
    if [[ -z $SIM ]]; then
      local s g sn; s=$(vol_role "$c" System); g=$(/usr/sbin/diskutil info -plist "$s" > "$ST/s.plist" 2>/dev/null; pl "$ST/s.plist" APFSVolumeGroupID)
      sn=$(rootto "$s" | awk -F'|' '$3=="true"{print $2}' | head -1)
      [[ $g == "$GROUP" && $sn == "$SNAP" ]] || die "containerul nu mai e R271 (grup $g, pornire $sn)."
    fi
  else
    die 'containerul R271 nu e atașat pe partiție: nu știu ce conține acum. Repornește în Tahoe și rulează din nou --verificare.'
  fi
  same_fp "$T" || die 'discul s-a schimbat de la --verificare (rulează din nou --verificare).'
  log 'celelalte partiții, Tahoe și EFI: identice cu --verificare ✓'
  mkdir -p "$CP" || die "nu pot crea $CP."
  [[ -e $GZ ]] && die "există deja $GZ. Nu suprascriu o copie R271."
  rm -f "$GZ.part" "$ST/garda" "$ST/copie.ok"
  quiesce_target "$T"
  dd if=/dev/null of="/dev/r$T" bs=4096 count=0 conv=notrunc 2> "$ST/test-scriere.txt" \
    || { cat "$ST/test-scriere.txt"; die "partiția nu se poate deschide pentru scriere, deci revenirea n-ar fi posibilă. Nu continui (nimic scris; volumele R271 se remontează la repornire)."; }
  log 'partiția se poate deschide pentru scriere (test fără niciun octet scris): revenirea e posibilă ✓'
  log "=== CITIRE brută /dev/r$T ($(gib "$PSIZE") GiB) -> $GZ (gzip -1) ==="
  fifo "$ST/f1"; fifo "$ST/f2"; rm -f "$ST/dd.pid" "$ST/dd.err"
  sha_bg "$ST/f1" "$ST/sha-brut.txt"; local s1=$!
  sha_bg "$ST/f2" "$ST/sha-gz.txt"; local s2=$!
  progress "$ST/dd.pid" "$ST/dd.err" "$GZ.part" & local pp=$!
  /bin/sh -c 'echo $$ > "$1"; exec dd if="$2" bs=4m 2> "$3"' _ "$ST/dd.pid" "/dev/r$T" "$ST/dd.err" \
    | tee "$ST/f1" | /usr/bin/gzip -1 | tee "$ST/f2" > "$GZ.part"
  ps=("${PIPESTATUS[@]}")
  wait $s1 $s2; kill $pp 2>/dev/null; wait $pp 2>/dev/null; rm -f "$ST/f1" "$ST/f2"
  local nb; nb=$(dd_bytes "$ST/dd.err")
  if [[ -f $ST/garda || ${ps[0]} != 0 || ${ps[1]} != 0 || ${ps[2]} != 0 || ${ps[3]} != 0 || $nb != "$PSIZE" ]]; then
    tail -3 "$ST/dd.err"; rm -f "$GZ.part"
    die "copia a eșuat (dd/tee/gzip/tee: ${ps[*]}, citiți $nb din $PSIZE B). Partiția nu a fost atinsă; volumele R271 se remontează la repornire."
  fi
  RAWSHA=$(cat "$ST/sha-brut.txt")
  log "citit: $nb B · SHA-256 brut $RAWSHA"
  log "copie: $(stat -f %z "$GZ.part") B · SHA-256 gz $(cat "$ST/sha-gz.txt")"
  log 'recitesc copia (decomprimare + același SHA-256)...'
  reread_gz "$GZ.part" || { rm -f "$GZ.part"; die 'copia recitită nu corespunde; am șters-o. Partiția nu a fost atinsă.'; }
  log "copia recitită: $PSIZE B, SHA-256 identic ✓"
  c=$(cont_of "$T"); [[ -z $c || -z $(vols_mounted "$c") ]] || { rm -f "$GZ.part"; die 'un volum R271 a fost montat în timpul copiei: copia nu e sigură; am șters-o.'; }
  local hd hc; hd=$(head_sha); hc=$(/usr/bin/gunzip -c "$GZ.part" 2>/dev/null | head -c 16777216 | /usr/bin/shasum -a 256 | awk '{print $1}')
  [[ ${#hd} == 64 && $hd == "$hc" ]] || { rm -f "$GZ.part"; die 'începutul partiției (superblocul APFS) diferă de copie: partiția s-a schimbat în timpul copiei; am șters copia.'; }
  log "superblocul R271 (primii 16 MiB) = copia, după citire ✓"
  mv "$GZ.part" "$GZ" && chmod 444 "$GZ" || die 'nu pot finaliza copia.'
  echo "$RAWSHA  R271-partitie.raw (decomprimat, $PSIZE B)" > "$CP/R271-partitie.raw.sha256"
  echo "$(cat "$ST/sha-gz.txt")  R271-partitie.raw.gz" > "$CP/R271-partitie.raw.gz.sha256"
  cat > "$CP/CITESTE-MA.txt" <<EOF
Copia exactă a partiției Golden R271 de pe P5Q (GG-C2N-05 --copie, $(date '+%Y-%m-%d %H:%M')).
Partiția: /dev/$T pe /dev/$W, poziție $BASE, $PSIZE B; container $CUUID; grup $GROUP; pornire $SNAP.
Conținut brut (după gunzip): $PSIZE B, SHA-256 $RAWSHA.
Revenire: sudo bash GG-C2N-05-P5Q.sh --revenire TOKEN (din kit), apoi repornire.
EOF
  echo "$PSIZE|$RAWSHA|$(cat "$ST/sha-gz.txt")|$(stat -f %z "$GZ")|$bid|$W|$T|$BASE|$CUUID|$(date +%s)|$hd" > "$ST/copie.ok"
  log "copia R271: $GZ ✓ (volumele R271 rămân demontate; o repornire le remontează neschimbate)"
  pass
}

# ---------------------------------------------------------------- --instalare
read_copie() {
  [[ -f $ST/copie.ok ]] || die 'nu există o copie R271 verificată (rulează --copie).'
  IFS='|' read -r CSIZE RAWSHA GZSHA GZSIZE CBID CW CT CBASE CCUUID CTIME CHEAD < "$ST/copie.ok"
  [[ ${#CHEAD} == 64 ]] || die 'copie.ok nu are amprenta superblocului (copie dintr-o versiune veche): rulează din nou --verificare și --copie.'
  [[ $CSIZE == "$PSIZE" && $CBASE == "$BASE" && $CCUUID == "$CUUID" ]] || die 'copia nu este a acestei ținte.'
  [[ -f $GZ && $(stat -f %z "$GZ") == "$GZSIZE" ]] || die "copia locală $GZ lipsește sau are altă mărime. Nimic scris. Restituie-o din copia independentă (de pe iMac: restituie), apoi reia."
}
rev_hint() {  # ce urmează după un eșec la instalare
  if [[ -n $DER ]]; then echo "Fără copie R271 (derogare): reia aceeași comandă, --instalare $ARG $DEROG_WORD. Tahoe și EFI nu au fost atinse."
  else echo "Pentru R271: --revenire $ARG"; fi
}
do_instalare() {
  read_tinta
  if [[ -n $DER ]]; then
    [[ -f $ST/copie.ok ]] && die "există o copie R271 verificată: instalează fără $DEROG_WORD (varianta cu copie)."
    [[ -f $ST/instalare-terminata.txt ]] && die "C2N-B este deja instalat aici (execuția $(cut -d'|' -f2 "$ST/instalare-terminata.txt")). Nu reinstalez peste el."
  else
    read_copie
  fi
  keepawake
  log "=== GG-C2N-05 · --instalare C2N-B${DER:+ · DEROGARE: FĂRĂ COPIE R271}${SIM:+ · REPETIȚIE pe $SIM} ==="
  [[ -n $DER ]] || [[ $(bootid) == "$CBID" ]] || die 'Tahoe a fost repornit după copie: R271 ar putea fi altul decât copia. Rulează din nou --verificare și --copie.'
  boot_info; [[ $W == "$TW" ]] || die "discul întreg este acum $W, nu $TW."
  locate; [[ $LT == "$T" ]] || die "partiția R271 este acum $LT, nu $T."
  check_ident "$T"
  log "discul $(cat "$ST/disc-id.txt") și partiția $T (UUID $PUUID, poziție $BASE, $PSIZE B) = cele de la --verificare ✓"
  local c0; c0=$(cont_of "$T")
  if [[ -z $DER ]]; then
    [[ -n $c0 && $(cont_uuid "$c0") == "$CUUID" ]] || die 'pe partiție nu mai e containerul R271 de la copie: nu scriu.'
    [[ -z $(vols_mounted "$c0") ]] || die "un volum R271 e montat ($(vols_mounted "$c0" | tr '\n' ' ')): se putea scrie după copie. Repornește, apoi --verificare și --copie."
    [[ $(head_sha) == "$CHEAD" ]] || die 'superblocul R271 diferă de cel de la copie: partiția s-a schimbat după copie. Nimic scris.'
    log 'R271 neschimbat de la copie (volume demontate, superblocul APFS = copia) ✓'
  elif [[ -f $ST/instalare-inceputa.txt ]]; then
    [[ $(cut -d'|' -f1 "$ST/instalare-inceputa.txt") == "$ARG" ]] || die 'marcajul de instalare începută are alt TOKEN: nu scriu.'
    log "reluare: instalarea cu derogare a început la execuția $(cut -d'|' -f2 "$ST/instalare-inceputa.txt"); pe partiție poate fi un container parțial, identitatea partiției e verificată mai sus ✓"
    quiesce_target "$T" force
  else
    [[ -n $c0 && $(cont_uuid "$c0") == "$CUUID" ]] || die 'pe partiție nu mai e containerul R271 de la --verificare: nu scriu.'
    if [[ -z $SIM ]]; then
      local s g sn; s=$(vol_role "$c0" System); g=$(/usr/sbin/diskutil info -plist "$s" > "$ST/s.plist" 2>/dev/null; pl "$ST/s.plist" APFSVolumeGroupID)
      sn=$(rootto "$s" | awk -F'|' '$3=="true"{print $2}' | head -1)
      [[ $g == "$GROUP" && $sn == "$SNAP" ]] || die "containerul nu mai e R271 (grup $g, pornire $sn): nu scriu."
    fi
    log "pe partiție este containerul R271 de la --verificare ($CUUID, grup $GROUP) ✓"
    quiesce_target "$T" force
    log 'volumele R271 demontate (fără eject); containerul rămâne atașat, fără volume montate ✓'
  fi
  same_fp "$T" || die 'discul s-a schimbat de la --verificare (sau EFI nu se poate verifica efectiv).'
  [[ "$(cut -d'|' -f7-9 "$ST/check.txt")" == "$(dmg_ident)" ]] || die 'imaginea C2N-B s-a schimbat de la --verificare.'
  log 'SHA-256 integral al imaginii C2N-B înainte de scriere...'
  local isha; isha=$(sha "$DMG"); [[ $isha == "$DMG_SHA" && $isha == "$(cut -d'|' -f10 "$ST/check.txt")" ]] || die "imaginea C2N-B are acum SHA-256 ${isha:-necitit}, nu $DMG_SHA. Nimic scris."
  log "imaginea C2N-B: ${isha:0:16}… = kitul ✓"
  if [[ -z $DER ]]; then
    log "copia R271 verificată: $GZ ($GZSIZE B, SHA-256 brut ${RAWSHA:0:16}…) ✓"
    [[ -f $IND ]] || die "lipsește dovada copiei independente (pe alt disc fizic): $IND. Rulează întâi „preia” de pe iMac."
    local igz iraw idest; IFS='|' read -r igz iraw idest < "$IND"
    [[ $igz == "$GZSHA" && $iraw == "$RAWSHA" ]] || die 'copia independentă nu corespunde copiei R271 (SHA diferit).'
    # R290: exemplarul virtual al repetiției nu ține loc de backup-ul fizic independent, și invers
    if [[ -n $SIM ]]; then [[ $idest == repetiție:* ]] || die 'în repetiție se acceptă doar exemplarul virtual al repetiției.'
    else [[ $idest == iMac:/* ]] || die "dovada nu vine de la „preia” pe iMac ($idest): backup-ul fizic independent lipsește."; fi
    log "copia independentă: $idest (gz ${igz:0:16}…, brut ${iraw:0:16}…, verificate acolo) ✓"
  else
    # R296: derogarea proprietarului, înregistrată înainte de scriere
    echo "$RUNID|$(date '+%Y-%m-%d %H:%M:%S %z')|TOKEN $ARG|disc $(tr "|" " " < "$ST/disc-id.txt")|partiția $T UUID $PUUID|container R271 $CUUID|derogarea lui proprietar din 13.12.2026: fără copie R271 (calculator de probă), deci fără revenire" >> "$ST/derogare.txt"
    log "DEROGARE PROPRIETAR (proprietar, 13.12.2026): fără copie R271; conținutul R271 se pierde, revenirea nu există. Înregistrată în stare/derogare.txt ✓"
    [[ -f $ST/instalare-inceputa.txt ]] || echo "$ARG|$RUNID|$(date +%s)" > "$ST/instalare-inceputa.txt"
  fi
  log 'celelalte partiții, Tahoe și EFI: identice cu --verificare ✓'
  log "=== SCRIERE: asr restore --erase doar în /dev/$T ==="
  /usr/sbin/asr restore --source "$DMG" --sourcevolumename "$SRCVOL" --toSnapshot "$SRCSNAP" --target "/dev/$T" --erase --noprompt 2>&1 \
    | tee "$ST/asr.log" | grep -v -E '^\s*$|\.\.\.\.' | tail -25
  local arc=${PIPESTATUS[0]}; log "asr rc=$arc"
  [[ $arc == 0 ]] || die "asr a eșuat (rc=$arc). $(rev_hint)"
  post_verify
}
post_verify() {
  local ok=1 C2 SYS2 DATA PB REC m s rt g bd dv bad kc
  sleep 3
  if same_fp "$T"; then log 'celelalte partiții, containerul Tahoe și EFI: identice ✓'; else log 'DIFERENȚE în afara țintei ✗'; ok=0; fi
  dinfo "$T"; log "ținta /dev/$T acum: tip=$(pl "$ST/di.plist" Content) mărime=$(pl "$ST/di.plist" Size)"
  [[ $(pl "$ST/di.plist" Content) == Apple_APFS ]] && log '  tip Apple_APFS ✓' || { log '  tipul nu e Apple_APFS ✗'; ok=0; }
  C2=$(cont_of "$T"); [[ -n $C2 ]] || { log '  containerul nou lipsește ✗'; ok=0; }
  if [[ -n $C2 ]]; then
    /usr/sbin/diskutil apfs list "$C2" | grep -E 'Container Reference|Size \(Capacity Ceiling\)|Volume Disk|Name:' | sed 's/^/    /'
    SYS2=$(vol_role "$C2" System); DATA=$(vol_role "$C2" Data); PB=$(vol_role "$C2" Preboot); REC=$(vol_role "$C2" Recovery)
    for v in SYS2 DATA PB REC; do [[ -n ${!v} ]] && log "  $v = ${!v} ✓" || { log "  lipsește volumul $v ✗"; ok=0; }; done
  fi
  if [[ -n ${SYS2:-} ]]; then
    rt=$(rootto "$SYS2" | awk -F'|' '$3=="true"{print $2}' | head -1)
    if [[ -z $rt ]]; then
      log '  niciun snapshot de pornire după asr: îl creez (bless --create-snapshot, doar pe volumul nou), ca la E0'
      m=$(mktemp -d /private/var/tmp/gg-c2n05s.XXXXXX)
      { /usr/sbin/diskutil unmount "$SYS2" >/dev/null 2>&1; /sbin/mount_apfs -o nobrowse "/dev/$SYS2" "$m"; } || { log '  nu pot monta System nou ✗'; ok=0; }

      # fără --setBoot și fără --mount: nu scrie NVRAM și nici ESP/EFI; doar snapshotul volumului nou
      if [[ -n ${DATA:-} ]]; then /usr/sbin/diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1 || { log '  nu pot monta Data nou ✗'; ok=0; }; fi
      /usr/sbin/bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot > "$ST/bless.log" 2>&1; local brc=$?
      log "  bless rc=$brc"; [[ $brc == 0 ]] || { cat "$ST/bless.log"; log '  bless a eșuat ✗'; ok=0; }
      /sbin/umount "$m" || log '  demontarea System nou a eșuat (informativ)'; rmdir "$m" 2>/dev/null
      rt=$(rootto "$SYS2" | awk -F'|' '$3=="true"{print $2}' | head -1)
    fi
    [[ -n $rt ]] && log "  snapshot de pornire: $rt ✓" || { log '  snapshot de pornire lipsă ✗'; ok=0; }
    if [[ -n $rt ]]; then
      m=$(mktemp -d /private/var/tmp/gg-c2n05r.XXXXXX)
      if /sbin/mount_apfs -o rdonly,nobrowse -s "$rt" "/dev/$SYS2" "$m"; then
        (cd "$m" && shasum -a 256 -c "$SYSCHK" 2>&1) > "$ST/sys-verif.txt"; local crc=$?; bad=$(grep -c -v ': OK$' "$ST/sys-verif.txt")
        [[ $(grep -c ': OK$' "$ST/sys-verif.txt") == "$(grep -c . "$SYSCHK")" ]] || bad=$((bad + 1))
        [[ $crc == 0 && $bad == 0 ]] && log "  stratul HAO, dss_shim, dyld, WindowServer, colecția Boot: $(grep -c ': OK$' "$ST/sys-verif.txt") fișiere identice cu C2N-B ✓" || { log "  $bad diferențe față de C2N-B ✗"; grep -v ': OK$' "$ST/sys-verif.txt" | head -5; ok=0; }
        (cd "$m" && while IFS='|' read -r f _; do echo "$f|$(stat -f '%Lp|%u:%g|%Sf' "$f" 2>/dev/null)"; done < "$SYSMETA") > "$ST/meta-instalat.txt"
        cmp -s "$SYSMETA" "$ST/meta-instalat.txt" && log "  proprietari, permisiuni și flaguri: $(grep -c . "$SYSMETA") intrări identice cu manifestul instalat ✓" \
          || { log '  metadate diferite de manifestul instalat ✗'; diff "$SYSMETA" "$ST/meta-instalat.txt" | head -6; ok=0; }
        bd=$(find "$m/usr/lib/hao" -type d ! -perm 755 | wc -l | tr -d ' ')
        [[ $bd == 0 ]] && log '  directoarele usr/lib/hao: 755 ✓' || { log "  directoare usr/lib/hao fără 755: $bd ✗"; ok=0; }
        kc=$m/System/Library/KernelCollections/BootKernelExtensions.kc
        [[ $(sha "$kc") == "$BOOTKC_SHA" ]] && log "  colecția Boot = ${BOOTKC_SHA:0:8} (EFI-ul actual rămâne valabil) ✓" || { log '  colecția Boot diferă ✗'; ok=0; }
        dv=$(LC_ALL=C grep -a -o -m1 'Darwin Kernel Version [0-9.]*' "$kc" 2>/dev/null | head -1)
        [[ -n $dv && $dv == "$DARWIN" ]] && log "  kernel: $dv ✓" || { log "  kernel: ${dv:-necitit}, nu $DARWIN ✗"; ok=0; }
        /sbin/umount "$m"
      else log '  nu pot monta snapshotul ✗'; ok=0; fi
      rmdir "$m" 2>/dev/null
    fi
    g=$(/usr/sbin/diskutil info -plist "$SYS2" > "$ST/s.plist" 2>/dev/null; pl "$ST/s.plist" APFSVolumeGroupID)
    m=$(mktemp -d /private/var/tmp/gg-c2n05p.XXXXXX)
    /usr/sbin/diskutil unmount "$PB" >/dev/null 2>&1
    if /sbin/mount_apfs -o rdonly,nobrowse "/dev/$PB" "$m"; then
      [[ -d $m/$g ]] && log "  Preboot/$g prezent ✓" || { log "  Preboot nu are grupul $g ✗"; ok=0; }
      s=$(stat -f %z "$m/$g/cryptex1/current/os.dmg" 2>/dev/null)
      if [[ $s == "$CX_SIZE" ]]; then
        for f in os.dmg os.clone.dmg; do
          log "  Cryptex $f: SHA-256 integral..."
          [[ $(stat -f %z "$m/$g/cryptex1/current/$f" 2>/dev/null) == "$CX_SIZE" && $(sha "$m/$g/cryptex1/current/$f") == "$CX_SHA" ]] \
            && log "  Cryptex $f = ${CX_SHA:0:8} ($CX_SIZE B) ✓" || { log "  Cryptex $f lipsă sau alt SHA-256 ✗"; ok=0; }
        done
      else log "  Cryptex os.dmg: ${s:-lipsă} ✗"; ok=0; fi
      ls "$m/$g/System/Library/CoreServices/boot.efi" >/dev/null 2>&1 && log '  boot.efi în Preboot ✓' || { log '  boot.efi lipsă în Preboot ✗'; ok=0; }
      /sbin/umount "$m"
    else log '  nu pot monta Preboot ✗'; ok=0; fi
    rmdir "$m" 2>/dev/null
  fi
  for v in ${SYS2:-} ${DATA:-} ${PB:-} ${REC:-}; do /usr/sbin/diskutil unmount "$v" >/dev/null 2>&1; done
  echo "C=${C2:-} SYS=${SYS2:-} DATA=${DATA:-} PB=${PB:-} REC=${REC:-}" > "$ST/rezultat-dispozitive.txt"
  [[ $ok == 1 ]] || die "verificarea de după instalare a găsit probleme (mai sus). $(rev_hint)"
  if [[ -n $DER ]]; then mv "$ST/instalare-inceputa.txt" "$ST/instalare-terminata.txt" || die 'nu pot marca instalarea terminată.'; fi
  log 'C2N-B instalat. Alege Golden din OpenCore; primul boot trece prin Setup Assistant.'
  pass
}

# ---------------------------------------------------------------- --revenire
do_revenire() {
  read_tinta
  [[ -f $ST/derogare.txt && ! -f $ST/copie.ok ]] && die 'C2N-B a fost instalat cu derogarea proprietarului, fără copie R271: nu există nimic de restaurat.'
  read_copie; keepawake
  log "=== GG-C2N-05 · --revenire la R271 (copia exactă)${SIM:+ · REPETIȚIE pe $SIM} ==="
  boot_info
  local ps nb rc
  locate; T=$LT
  dinfo "$T" || die "nu citesc $T."; [[ $(pl "$ST/di.plist" Size) == "$PSIZE" ]] || die "mărimea lui $T diferă de $PSIZE."
  check_ident "$T"
  fp_parts "$T" "$ST/amprenta-partitii-acum.txt"
  cmp -s "$ST/amprenta-partitii.txt" "$ST/amprenta-partitii-acum.txt" || { diff "$ST/amprenta-partitii.txt" "$ST/amprenta-partitii-acum.txt" | head; die 'tabela de partiții diferă de cea de la --verificare: nu scriu.'; }
  log "partiția R271: /dev/$T (poziție $BASE, $PSIZE B, UUID $PUUID, disc $(cat "$ST/disc-id.txt")); celelalte partiții identice cu --verificare ✓"
  fp_rest "$ST/amprenta-rest-acum.txt" || log 'EFI nu se poate verifica acum (informativ la revenire: nu îl ating, scriu doar în partiția R271 identificată)'
  cmp -s "$ST/amprenta-rest.txt" "$ST/amprenta-rest-acum.txt" && log 'Tahoe și EFI: identice cu --verificare ✓' || log 'Tahoe sau EFI s-au schimbat de la --verificare (informativ; nu le ating)'
  log 'verific copia înainte de scriere (decomprimare + SHA-256)...'
  reread_gz "$GZ" || die 'copia nu mai corespunde; nu scriu nimic.'
  log "copia: $PSIZE B, SHA-256 ${RAWSHA:0:16}… ✓"
  quiesce_target "$T"
  log "=== SCRIERE: copia R271 -> /dev/r$T ==="
  fifo "$ST/f4"; rm -f "$ST/dd.pid" "$ST/ddw.err"
  sha_bg "$ST/f4" "$ST/sha-scris.txt"; local s4=$!
  progress "$ST/dd.pid" "$ST/ddw.err" "" & local pp=$!
  /usr/bin/gunzip -c "$GZ" | tee "$ST/f4" | /bin/sh -c 'echo $$ > "$1"; exec dd of="$2" ibs=1m obs=4m 2> "$3"' _ "$ST/dd.pid" "/dev/r$T" "$ST/ddw.err"
  ps=("${PIPESTATUS[@]}")
  wait $s4; kill $pp 2>/dev/null; wait $pp 2>/dev/null; rm -f "$ST/f4"
  nb=$(dd_bytes "$ST/ddw.err")
  [[ ${ps[0]} == 0 && ${ps[1]} == 0 && ${ps[2]} == 0 && $nb == "$PSIZE" && $(cat "$ST/sha-scris.txt") == "$RAWSHA" ]] \
    || { tail -3 "$ST/ddw.err"; die "scrierea a eșuat (gunzip/tee/dd: ${ps[*]}, scriși $nb din $PSIZE B). Copia e intactă: rulează din nou --revenire."; }
  log "scris: $nb B, SHA-256 al fluxului = R271 ✓"
  log 'recitesc partiția...'
  fifo "$ST/f5"; sha_bg "$ST/f5" "$ST/sha-partitie.txt"; local s5=$!
  dd if="/dev/r$T" bs=4m 2>/dev/null | tee "$ST/f5" | wc -c | tr -d ' ' > "$ST/n-partitie.txt"; rc=${PIPESTATUS[0]}
  wait $s5; rm -f "$ST/f5"; nb=$(cat "$ST/n-partitie.txt")
  [[ $rc == 0 && $nb == "$PSIZE" && $(cat "$ST/sha-partitie.txt") == "$RAWSHA" ]] || die "partiția recitită nu corespunde ($nb B, $(cat "$ST/sha-partitie.txt")). Rulează din nou --revenire."
  log "partiția /dev/$T = R271, octet cu octet (SHA-256 ${RAWSHA:0:16}…) ✓"
  log 'Repornește acum (fără să montezi volume înainte): R271 apare la pornire. Containerul vechi din memorie e doar demontat și nu mai scrie.'
  pass
}

case $MODE in
  --verificare) do_verificare;;
  --copie) do_copie;;
  --instalare) do_instalare;;
  --revenire) do_revenire;;
esac
