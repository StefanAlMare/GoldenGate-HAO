#!/bin/bash
# GG-C2-06-E0-INSTALL R1 · CORE2 · Golden Gate E0 pe partiția Backup a P5Q
#
# Moduri (toate cu sudo):
#   --check                 DOAR CITIRE. Identifică dinamic partiția Backup (UUID de volum, nume, exFAT,
#                           mărime, internă, nu e containerul Tahoe), arată conținutul ei, amprentează
#                           celelalte partiții, containerul Tahoe și EFI, verifică imaginea (SHA-256),
#                           Darwin-ul Tahoe și kext-urile aux. Tipărește TOKEN-ul pentru instalare.
#   --install TOKEN         SCRIE doar pe partiția identificată: asr restore --erase al imaginii E0 în ea
#                           (container APFS nou, grupul System+Data, Preboot, Recovery), apoi verifică
#                           că restul discului, Tahoe și EFI sunt identice cu amprenta din --check.
#   --rehearsal DISK        doar pe iMac, pe un disc-imagine sintetic DISK (virtual): check + install + verificare.
#
# Ce NU face niciodată: nu atinge discul întreg, tabela de partiții în afara partiției țintă, containerul
# Tahoe, EFI, Windows, Windows Recovery, Linux; nu scrie NVRAM; nu restaurează imaginea peste disc.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
MODE=${1:-}; ARG=${2:-}; ERASE_OK=${3:-}
HERE=$(cd "$(dirname "$0")" && pwd)
DMG=$HERE/GG-E0-CORE2.dmg
DMG_SHA_EXP=$(awk '{print $1}' "$HERE/GG-E0-CORE2.dmg.sha256" 2>/dev/null)
SNAP=$(cat "$HERE/GG-E0-CORE2.snapshot" 2>/dev/null)
SRCVOL=GoldenGate-E-R6
SYSCHK=$HERE/GG-E0-CORE2.system-files.sha256
DARWIN=$(cat "$HERE/GG-E0-CORE2.darwin" 2>/dev/null)      # fișierele HAO de sistem așteptate în snapshotul de pornire
# identitatea Backup din inventarul P5Q R1 (C2-00): volum exFAT "Backup", 245.989.638.144 B
EXP_VOLUUID=REDACTED_UUID
EXP_NAME=Backup
EXP_SIZE=245989638144
CXSIZE=14772338688
ST=$HERE/stare; mkdir -p "$ST"

ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*"; }
die() { echo "[$(ts)] OPRIT: $*"; echo "GG_C2_E0_${MODE#--}=FAIL"; exit 1; }
[[ $EUID == 0 ]] || { echo 'Rulează cu sudo.'; exit 1; }
case $MODE in --check|--install|--rehearsal) ;; *) sed -n 2,16p "$0"; exit 1;; esac

pl() { /usr/bin/plutil -extract "$2" raw -o - "$1" 2>/dev/null; }   # FIȘIER CHEIE
dinfo() { /usr/sbin/diskutil info -plist "$1" > "$ST/di.plist" 2>/dev/null || return 1; }
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }

# ---------------------------------------------------------------- identificarea țintei
find_target() {
  if [[ $MODE == --rehearsal ]]; then
    [[ $ARG =~ ^disk[0-9]+$ ]] || die 'disc sintetic invalid.'
    dinfo "$ARG" || die "nu găsesc $ARG."
    [[ $(pl "$ST/di.plist" VirtualOrPhysical) == Virtual ]] || die "$ARG nu este un disc-imagine (repetiția refuză discuri fizice)."
    T=$(/usr/sbin/diskutil list "$ARG" | awk '/ Backup /{print $NF}' | head -1)
    [[ -n $T ]] || die 'partiția Backup lipsește pe discul sintetic.'
    dinfo "$T" || die "nu citesc $T."
    EXP_VOLUUID=$(pl "$ST/di.plist" VolumeUUID); EXP_SIZE=$(pl "$ST/di.plist" Size)
  fi
  dinfo "$EXP_VOLUUID" || die "nu există niciun volum cu UUID $EXP_VOLUUID (Backup nu mai e cel inventariat). Nu continui."
  T=$(pl "$ST/di.plist" DeviceIdentifier); W=$(pl "$ST/di.plist" ParentWholeDisk)
  local name fs size content internal
  name=$(pl "$ST/di.plist" VolumeName); fs=$(pl "$ST/di.plist" FilesystemType); size=$(pl "$ST/di.plist" Size)
  content=$(pl "$ST/di.plist" Content); internal=$(pl "$ST/di.plist" Internal)
  log "țintă: /dev/$T pe /dev/$W · nume=$name · fs=$fs · mărime=$size · tip=$content · internă=$internal"
  [[ $T =~ ^disk[0-9]+s[0-9]+$ && $T == ${W}s* ]] || die "$T nu este o partiție a lui $W."
  [[ $name == "$EXP_NAME" ]] || die "numele volumului este '$name', nu '$EXP_NAME'."
  [[ $fs == exfat ]] || die "sistemul de fișiere este '$fs', nu exFAT."
  [[ $size == "$EXP_SIZE" ]] || die "mărimea $size diferă de $EXP_SIZE."
  [[ $content == 'Microsoft Basic Data' ]] || die "tipul partiției este '$content'."
  [[ $MODE == --rehearsal || $internal == true ]] || die 'partiția nu este pe discul intern.'
  # nu e magazinul fizic al containerului de pe care rulează sistemul
  /usr/sbin/diskutil info -plist / > "$ST/root.plist"
  BOOTSTORE=$(pl "$ST/root.plist" APFSPhysicalStores.0.APFSPhysicalStore); BOOTCONT=$(pl "$ST/root.plist" APFSContainerReference)
  [[ -n $BOOTSTORE && $T != "$BOOTSTORE" ]] || die "ținta $T este containerul sistemului pornit."
  log "sistemul pornit: container $BOOTCONT pe $BOOTSTORE (neatins)"
}

# ---------------------------------------------------------------- amprente (fără conținutul țintei)
parts() {  # DISC -> BSD|Base|Size|Content|UUID pentru fiecare partiție, ținta exclusă
  /usr/sbin/ioreg -r -c IOMedia -k Base -d 1 | awk -v W="$1" '
    /"Base" =/{b=$NF} /"Size" =/{s=$NF} /"Content" =/{c=$NF} /"UUID" =/{u=$NF}
    /"BSD Name" =/{n=$NF; gsub(/"/,"",n); if (n ~ "^" W "s[0-9]+$") print n "|" b "|" s "|" c "|" u; b=s=c=u=""}' | sort
}
fingerprint() {  # FIȘIER
  {
    echo "## partiții $W (în afara țintei $T)"; parts "$W" | grep -v "^$T|"
    echo "## containerul sistemului pornit $BOOTCONT"
    /usr/sbin/diskutil apfs list "$BOOTCONT" 2>/dev/null | grep -E 'Container Reference|APFS Container Reference|Volume UUID|Volume Disk \(Role\)|Name:|Snapshot:|Physical Store' | sed 's/  */ /g'
    echo "## EFI"
    local e em
    e=$(parts "$W" | awk -F'|' '$4 ~ /C12A7328-F81F-11D2-BA4B-00A0C93EC93B/{print $1}' | head -1)
    if [[ -n $e ]]; then
      # aceeași metodă de fiecare dată: fișierele EFI; dacă nu e montat, îl montez doar-citire și îl demontez după
      local efi_ours=0
      em=$(/usr/sbin/diskutil info "$e" | awk -F': *' '/Mount Point/{print $2}')
      if [[ -z $em ]]; then /usr/sbin/diskutil mount readOnly "$e" >/dev/null 2>&1 && efi_ours=1; em=$(/usr/sbin/diskutil info "$e" | awk -F': *' '/Mount Point/{print $2}'); fi
      if [[ -n $em && -d $em ]]; then echo "EFI $e: fișiere"; (cd "$em" && find . -type f ! -path './.fseventsd/*' ! -path './.Spotlight-V100/*' ! -name '.DS_Store' ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2)
      else echo "EFI $e: nu pot monta (NOT_VERIFIED)"; fi
      [[ $efi_ours == 1 ]] && /usr/sbin/diskutil unmount "$e" >/dev/null 2>&1
    fi
  } > "$1"
}
backup_contents() {
  local m; m=$(/usr/sbin/diskutil info "$T" | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $m || ! -d $m ]]; then log "Backup nemontat: conținut NOT_VERIFIED (montează-l ca să fie verificat)."; USERFILES=unknown; return; fi
  ( cd "$m" && find . -mindepth 1 \( -path './.fseventsd' -o -path './.Spotlight-V100' -o -path './.Trashes' -o -path './.TemporaryItems' -o -path './System Volume Information' -o -name '.DS_Store' -o -name '._*' \) -prune -o -print ) > "$ST/backup-continut.txt"
  USERFILES=$(grep -c . "$ST/backup-continut.txt")
  log "conținutul Backup ($m): $USERFILES intrări ale utilizatorului; ocupat $(df -k "$m" | awk 'NR==2{print $3}') KiB"
  head -20 "$ST/backup-continut.txt" | sed 's/^/    /'
}
dmg_ident() { stat -f '%z|%m|%i' "$DMG"; }

# ---------------------------------------------------------------- check
do_check() {
  log "=== GG-C2-06-E0 · $MODE · $(sw_vers -productVersion) $(sw_vers -buildVersion) · Darwin $(uname -r) ==="
  [[ -f $DMG && -n $DMG_SHA_EXP && -n $SNAP && -f $SYSCHK && -n $DARWIN ]] || die "kitul e incomplet lângă script ($HERE)."
  find_target
  backup_contents
  fingerprint "$ST/amprenta-inainte.txt"
  log "amprentă: $(grep -c . "$ST/amprenta-inainte.txt") linii (partiții, Tahoe, EFI) -> $ST/amprenta-inainte.txt"
  parts "$W" | sed 's/^/    /'
  if [[ $MODE == --check ]]; then
    log 'kext-uri aux pe Tahoe (Darwin '"$(uname -r)"'):'
    kmutil showloaded --collection aux 2>&1 | sed 's/^/    /' | head -20
    ls -la /Library/KernelCollections 2>&1 | sed 's/^/    /'
    log 'kext-uri non-Apple încărcate (injectate de OpenCore sau aux):'
    kmutil showloaded 2>/dev/null | awk 'NR>1 && $0 !~ /com\.apple\./' | sed 's/^/    /' | head -40
  fi
  log 'verific imaginea (SHA-256, o singură dată)...'
  local s; s=$(sha "$DMG"); [[ $s == "$DMG_SHA_EXP" ]] || die "SHA-256 imagine $s ≠ $DMG_SHA_EXP (transfer corupt)."
  log "imaginea: ${s:0:16}… ✓ · snapshot de pornire: $SNAP"
  local free; free=$(df -k "$HERE" | awk 'NR==2{print $4}'); log "spațiu liber lângă kit: $((free/1048576)) GiB"
  echo "$T|$W|$EXP_VOLUUID|$EXP_SIZE|$(dmg_ident)|$s" > "$ST/check.txt"
  TOKEN=$( (cat "$ST/check.txt" "$ST/amprenta-inainte.txt") | shasum -a 256 | cut -c1-12)
  echo "$TOKEN" > "$ST/token.txt"
  [[ $USERFILES == 0 ]] || log "ATENȚIE: Backup conține $USERFILES intrări (sau nu e montat): --install refuză până e gol și montat."
  log "GG_C2_E0_CHECK=PASS · TOKEN=$TOKEN"
}

# ---------------------------------------------------------------- install
cont_of() { /usr/sbin/diskutil info -plist "$1" > "$ST/t.plist" 2>/dev/null && pl "$ST/t.plist" APFSContainerReference; }
vol_role() {  # CONTAINER ROL -> device
  /usr/sbin/diskutil apfs list "$1" | awk -v R="($2)" '/Volume Disk \(Role\)/{ if ($NF==R) {print $(NF-1)} }' | head -1
}
rootto() {  # VOL -> UUID|nume|RootTo ; diskutil cere volumul montat: îl montez doar-citire, temporar
  local mp ours=0
  mp=$(/usr/sbin/diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then /usr/sbin/diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$ST/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && /usr/sbin/diskutil unmount "$1" >/dev/null 2>&1
  /usr/bin/plutil -p "$ST/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}
do_install() {
  [[ $MODE == --rehearsal ]] || [[ -n $ARG && $ARG == "$(cat "$ST/token.txt" 2>/dev/null)" ]] || die 'TOKEN lipsă sau diferit de cel din --check.'
  find_target
  backup_contents
  if [[ $USERFILES != 0 ]]; then
    [[ $USERFILES != unknown && ${ERASE_OK:-} == --sterge-continutul-backup ]] || die 'Backup nu e gol (sau nu e montat): nu scriu. Dacă intrările de mai sus se pot șterge, adaugă --sterge-continutul-backup.'
    log "Alex a confirmat ștergerea celor $USERFILES intrări de pe Backup (lista de mai sus, salvată în $ST/backup-continut.txt)"
  fi
  fingerprint "$ST/amprenta-acum.txt"
  if [[ $MODE != --rehearsal ]]; then
    cmp -s "$ST/amprenta-inainte.txt" "$ST/amprenta-acum.txt" || die 'discul s-a schimbat de la --check (rulează din nou --check).'
    [[ "$(cut -d'|' -f1-7 "$ST/check.txt")" == "$T|$W|$EXP_VOLUUID|$EXP_SIZE|$(dmg_ident)" ]] || die 'ținta sau imaginea s-au schimbat de la --check.'
  else cp "$ST/amprenta-acum.txt" "$ST/amprenta-inainte.txt"; fi
  log "=== SCRIERE: asr restore --erase doar în /dev/$T ==="
  /usr/sbin/diskutil unmount "$T" >/dev/null 2>&1
  /usr/sbin/asr restore --source "$DMG" --sourcevolumename "$SRCVOL" --toSnapshot "$SNAP" --target "/dev/$T" --erase --noprompt 2>&1 | tee "$ST/asr.log" | grep -v -E '^\s*$|\.\.\.\.' | tail -25
  local arc=${PIPESTATUS[0]}; log "asr rc=$arc"
  [[ $arc == 0 ]] || die "asr a eșuat (rc=$arc). Restul discului: vezi verificarea de mai jos; ținta poate fi incompletă."
  post_verify
}
post_verify() {
  local ok=1 C SYS DATA PB REC m s rt
  sleep 3
  fingerprint "$ST/amprenta-dupa.txt"
  if cmp -s "$ST/amprenta-inainte.txt" "$ST/amprenta-dupa.txt"; then log 'celelalte partiții, containerul Tahoe și EFI: identice ✓'
  else log 'DIFERENȚE în afara țintei ✗'; diff "$ST/amprenta-inainte.txt" "$ST/amprenta-dupa.txt" | head -20; ok=0; fi
  dinfo "$T"; log "ținta /dev/$T acum: tip=$(pl "$ST/di.plist" Content) mărime=$(pl "$ST/di.plist" Size)"
  [[ $(pl "$ST/di.plist" Content) == Apple_APFS ]] && log '  tip Apple_APFS ✓' || { log '  tipul nu e Apple_APFS ✗'; ok=0; }
  C=$(cont_of "$T"); [[ -n $C ]] || { log 'containerul nou lipsește ✗'; ok=0; }
  if [[ -n $C ]]; then
    /usr/sbin/diskutil apfs list "$C" | grep -E 'Container Reference|Size \(Capacity Ceiling\)|Volume Disk|Name:|Volume UUID' | sed 's/^/    /'
    SYS=$(vol_role "$C" System); DATA=$(vol_role "$C" Data); PB=$(vol_role "$C" Preboot); REC=$(vol_role "$C" Recovery)
    for v in SYS DATA PB REC; do [[ -n ${!v} ]] && log "  $v = ${!v} ✓" || { log "  lipsește volumul $v ✗"; ok=0; }; done
  fi
  if [[ -n ${SYS:-} ]]; then
    rt=$(rootto "$SYS" | awk -F'|' '$3=="true"{print $2}')
    if [[ -z $rt ]]; then
      log '  niciun snapshot RootTo după asr: creez snapshotul de pornire (bless --create-snapshot, doar pe volumul nou)'
      m=$(mktemp -d /private/var/tmp/gg-e0s.XXXXXX); { /usr/sbin/diskutil unmount "$SYS" >/dev/null 2>&1; /sbin/mount_apfs -o nobrowse "/dev/$SYS" "$m"; } || { log '  nu pot monta System nou ✗'; ok=0; }
      [[ -n ${DATA:-} ]] && /usr/sbin/diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
      /usr/sbin/bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot > "$ST/bless.log" 2>&1; log "  bless rc=$?"
      /sbin/umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null
      rt=$(rootto "$SYS" | awk -F'|' '$3=="true"{print $2}'); BLESSED=1
    fi
    [[ -n $rt ]] && log "  snapshot de pornire (RootTo): $rt ✓" || { log '  RootTo lipsă ✗'; ok=0; }
    if [[ -n $rt ]]; then
      m=$(mktemp -d /private/var/tmp/gg-e0r.XXXXXX)
      if /sbin/mount_apfs -o rdonly,nobrowse -s "$rt" "/dev/$SYS" "$m"; then
        (cd "$m" && shasum -a 256 -c "$SYSCHK" 2>&1) > "$ST/sys-verif.txt"; local bad; bad=$(grep -c -v ': OK$' "$ST/sys-verif.txt")
        [[ $bad == 0 ]] && log "  stratul HAO CORE2 în snapshot: $(grep -c ': OK$' "$ST/sys-verif.txt") fișiere identice ✓" || { log "  stratul HAO: $bad diferențe ✗"; head -5 "$ST/sys-verif.txt"; ok=0; }
        local bd; bd=$(find "$m/usr/lib/hao" -type d ! -perm 755 | wc -l | tr -d ' ')
        [[ $bd == 0 ]] && log "  directoare usr/lib/hao: 755 ✓" || { log "  directoare usr/lib/hao fără 755: $bd ✗ (ISS-034)"; ok=0; }
        local dv; dv=$(LC_ALL=C grep -a -o -m1 'Darwin Kernel Version [0-9.]*' "$m/System/Library/KernelCollections/BootKernelExtensions.kc" 2>/dev/null | head -1)
        log "  kernel: ${dv:-necitit}"; [[ -n $dv && $dv == "$DARWIN" ]] || { log "  versiunea Darwin nu e cea din asamblare ($DARWIN) ✗"; ok=0; }
        /sbin/umount "$m"
      else log '  nu pot monta snapshotul ✗'; ok=0; fi
      rmdir "$m" 2>/dev/null
    fi
    local g; g=$(/usr/sbin/diskutil info -plist "$SYS" > "$ST/s.plist"; pl "$ST/s.plist" APFSVolumeGroupID)
    m=$(mktemp -d /private/var/tmp/gg-e0p.XXXXXX)
    /usr/sbin/diskutil unmount "$PB" >/dev/null 2>&1
    if /sbin/mount_apfs -o rdonly,nobrowse "/dev/$PB" "$m"; then
      s=$(stat -f %z "$m/$g/cryptex1/current/os.dmg" 2>/dev/null)
      [[ -d $m/$g ]] && log "  Preboot/$g prezent ✓" || { log "  Preboot nu are grupul $g ✗"; ls "$m" | sed 's/^/    /'; ok=0; }
      [[ $s == "$CXSIZE" ]] && log '  Cryptex os.dmg (14.772.338.688 B) prezent ✓' || { log "  Cryptex os.dmg: ${s:-lipsă} ✗"; ok=0; }
      ls "$m/$g/System/Library/CoreServices/boot.efi" >/dev/null 2>&1 && log '  boot.efi în Preboot ✓' || { log '  boot.efi lipsă în Preboot ✗'; ok=0; }
      /sbin/umount "$m"
    else log '  nu pot monta Preboot ✗'; ok=0; fi
    rmdir "$m" 2>/dev/null
  fi
  for v in ${SYS:-} ${DATA:-} ${PB:-} ${REC:-}; do /usr/sbin/diskutil unmount "$v" >/dev/null 2>&1; done
  echo "C=${C:-} SYS=${SYS:-} DATA=${DATA:-} PB=${PB:-} REC=${REC:-} BLESSED=${BLESSED:-0}" > "$ST/rezultat-dispozitive.txt"
  [[ $ok == 1 ]] && log "GG_C2_E0_${MODE#--}=PASS" || { log "GG_C2_E0_${MODE#--}=FAIL"; exit 1; }
}

case $MODE in
  --check) do_check;;
  --install) do_install;;
  --rehearsal) do_check; do_install;;
esac
