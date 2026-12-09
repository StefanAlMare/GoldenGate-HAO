#!/bin/bash
# GG-C2-06-E0-ASAMBLARE R1 · CORE2 · doar pe iMac · rulează: sudo bash <acest fișier>
#
# Construiește Golden Gate E0 CORE2 = Build E R13 (Golden 26B131 + donor Tahoe 25G342, constructorul R13R3)
#   + Cryptex-ul Build E f6812d1a (cache dyld x86_64 generic cu adaptorul libGGMetalABI), ca în R4
#   + stratul HAO R4 cu libhao Penryn 9518510 în locul celui Ivy (singura componentă dependentă de CPU)
#   + definițiile 26B131-4, fstab cu UUID-ul Windows al P5Q, fără cache-uri AOT.
# Pe o COPIE (clonă APFS) a imaginii R13; R13 rămâne neatinsă și este referința de revenire.
# Nu scrie pe niciun disc fizic, nu atinge EFI, OCLP, PSP sau componentele Apple (în afara Cryptex-ului
# Build E deja folosit pe MBP91 în R4). La final: imaginea comprimată + manifest + REPETIȚIA instalării
# pe un disc-imagine sintetic cu aranjamentul P5Q (EFI, Tahoe, Win, Backup exFAT, Linux), apoi șterge discul sintetic.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash '"$0"; exit 1; }
UN=alex
G=/Users/REDACTED/Desktop/Golden; E=$G/GG-CORE2/C2-06/E0; P=$E/payload; K=$E/kit
SRC_IMG=$G/GoldenGate-BuildE-R0/R13-Final-20261203-005802-58429/target-BuildE-R13.img; SRC_SIZE=51539607552
CX_SRC=$G/GG-E-R7R5R1-CRYPTEX-RESUME-20261203-205531-68907/cryptex-stage/os.dmg
CX_SHA=f6812d1ad16a4a63049612b2c26477094423f49323caa391f1fbff427bb53e81; CX_SIZE=14772338688
CX_LIST=$G/GG-SNAPSHOT-R4/rapoarte/checkpoint/cryptex-inainte.txt
BOOTKC_SHA=867dfa5e886570b70289801544e78e0fd2f0a94d57583acd86c337e1f3479e18
GROUP=REDACTED_UUID; SYSNAME=GoldenGate-E-R6
IMG=$E/GG-E0-CORE2.img; DMG=$K/GG-E0-CORE2.dmg
stamp=$(date +%Y%m%d-%H%M%S); R=$E/rapoarte/asamblare-$stamp; mkdir -p "$R"
exec > >(tee -a "$R/log.txt") 2>&1
TM=$(mktemp -d /private/var/tmp/gg-e0.XXXXXX)
ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
WHOLE=""; SD=""
cleanup() {
  for m in "$TM"/m-*; do [[ -d $m ]] && { umount "$m" >/dev/null 2>&1; rmdir "$m" 2>/dev/null; }; done
  [[ -n $WHOLE ]] && hdiutil detach "$WHOLE" -force >/dev/null 2>&1
  [[ -n $SD ]] && hdiutil detach "$SD" -force >/dev/null 2>&1
  chown -R "$UN" "$E" 2>/dev/null; rm -rf "${TM:?}"
}
trap cleanup EXIT
die() { log "OPRIT: $*"; log 'GG_C2_E0_ASAMBLARE=FAIL'; exit 1; }
mnt() {  # DEV NUME [opțiuni] -> calea (dacă DiskArbitration l-a montat deja, îl demontez întâi)
  local m="$TM/m-$2"; mkdir -p "$m"
  [[ -n $(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}') ]] && diskutil unmount "$1" >/dev/null 2>&1
  /sbin/mount_apfs -o "${3:-nobrowse}" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
mnt_snap() { local m="$TM/m-$3"; mkdir -p "$m"; /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
umnt() { umount "$1" >/dev/null 2>&1 || diskutil unmount force "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
attr_sig() { stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$1" | sed -E 's/compressed,?//; s/,$//'; }
copy_attrs() {  # SURSĂ DEST (ca în R4: proprietar, mod, xattr, flags la urmă)
  local s=$1 d=$2 n v f
  chown "$(stat -f '%u:%g' "$s")" "$d" && chmod "$(stat -f '%Lp' "$s")" "$d" || return 1
  xattr -c "$d" 2>/dev/null
  xattr "$s" 2>/dev/null | while read -r n; do v=$(xattr -px "$n" "$s" | tr -d ' \n'); xattr -wx "$n" "$v" "$d" || exit 1; done || return 1
  f=$(stat -f '%Sf' "$s"); [[ -z $f || $f == - ]] || chflags "$f" "$d"
}
rootto() {  # VOL -> UUID|nume|RootTo ; diskutil cere volumul montat: îl montez doar-citire, temporar
  local mp ours=0
  mp=$(/usr/sbin/diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then /usr/sbin/diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TM/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && /usr/sbin/diskutil unmount "$1" >/dev/null 2>&1
  /usr/bin/plutil -p "$TM/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}
meta_tree() { ( cd "$1" && find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | xargs -0 stat -f '%N|%HT|%z|%Mp%Lp|%u:%g|%Sf' 2>/dev/null | sed -E 's/compressed,?//; s/,$//' | sort ) > "$2"; }

log "=== GG-C2-06-E0-ASAMBLARE R1 · $(sw_vers -productVersion) $(sw_vers -buildVersion) · raport: $R ==="
# ---------------------------------------------------------------- 0 intrări
log '--- [0] intrări ---'
[[ -f $SRC_IMG && $(stat -f %z "$SRC_IMG") == "$SRC_SIZE" ]] || die 'imaginea R13 lipsește sau are altă mărime.'
hdiutil info | grep -q "$SRC_IMG" && die 'imaginea R13 este atașată; detașeaz-o întâi.'
(cd "$P" && shasum -a 256 -c ../payload.sha256 >/dev/null 2>&1) || die 'payload-ul diferă de payload.sha256.'
log "payload: $(grep -c . "$E/payload.sha256") fișiere verificate ✓"
[[ -f $CX_SRC && $(stat -f %z "$CX_SRC") == "$CX_SIZE" ]] || die 'Cryptex-ul Build E staged lipsește.'
log 'Cryptex Build E: SHA-256 (o singură dată, 14,8 GB)...'
[[ $(sha "$CX_SRC") == "$CX_SHA" ]] || die 'Cryptex-ul staged nu este f6812d1a.'
log 'Cryptex staged = f6812d1a ✓'
[[ -f $CX_LIST ]] || die 'lista Cryptex R4 lipsește.'
avail=$(df -k "$E" | awk 'NR==2{print $4}'); log "spațiu liber: $((avail/1048576)) GiB"; (( avail > 83886080 )) || die 'trebuie ≥ 80 GiB liberi pe iMac.'

# ---------------------------------------------------------------- 1 copia
log '--- [1] copia E0 (clonă APFS a R13) ---'
[[ -e $IMG ]] && { chflags nouchg "$IMG" 2>/dev/null; rm -f "$IMG"; log 'copia E0 dintr-o rulare anterioară: ștearsă (se reface din R13)'; }
cp -c "$SRC_IMG" "$IMG" || die 'clonarea a eșuat.'; chmod 600 "$IMG"
att=$(hdiutil attach -nomount -noverify -noautofsck "$IMG") || die 'nu pot atașa copia.'
WHOLE=$(echo "$att" | awk '$2=="GUID_partition_scheme"{sub("/dev/","",$1); print $1; exit}'); log "atașat: $WHOLE"
[[ -n $WHOLE && $(echo "$att" | awk -v W="/dev/${WHOLE}s2" '$1==W{print $2}') == Apple_APFS ]] || die 'nu identific discul imaginii (GPT + Apple_APFS).'
PS=${WHOLE}s2; C=$(diskutil info -plist "$PS" > "$TM/i.plist"; plutil -extract APFSContainerReference raw -o - "$TM/i.plist")
[[ -n $C ]] || die 'containerul APFS al copiei nu apare.'
role() { diskutil apfs list "$C" | awk -v R="($1)" '/Volume Disk \(Role\)/{ if ($NF==R) {print $(NF-1)} }' | head -1; }
SYS=$(role System); DATA=$(role Data); PB=$(role Preboot); REC=$(role Recovery)
log "container $C: System=$SYS Data=$DATA Preboot=$PB Recovery=$REC"
[[ -n $SYS && -n $DATA && -n $PB && -n $REC ]] || die 'rolurile volumelor nu sunt complete.'
diskutil info -plist "$SYS" > "$TM/s.plist"
[[ $(plutil -extract VolumeName raw -o - "$TM/s.plist") == "$SYSNAME" && $(plutil -extract APFSVolumeGroupID raw -o - "$TM/s.plist") == "$GROUP" ]] || die 'volumul System nu este cel din R13.'
OLD=$(rootto "$SYS" | awk -F'|' '$3=="true"'); OLDNAME=$(echo "$OLD" | cut -d'|' -f2); OLDUUID=$(echo "$OLD" | cut -d'|' -f1)
log "snapshotul de pornire R13: $OLDUUID ($OLDNAME)"; [[ -n $OLDNAME ]] || die 'R13 nu are snapshot RootTo.'

# ---------------------------------------------------------------- 2 Preboot: Cryptex Build E
log '--- [2] Preboot: Cryptex Build E (ca în R4) ---'
pb=$(mnt "$PB" pb) || die 'nu pot monta Preboot.'
cx=$pb/$GROUP/cryptex1/current; [[ -d $cx ]] || die 'Preboot nu are cryptex1/current.'
(cd "$pb/$GROUP" && for f in cryptex1/current/*; do b=${f##*/}; [[ $b == os.dmg || $b == os.clone.dmg ]] && continue; echo "$(sha "$f")  ./$f"; done | sort -k2) > "$R/cryptex-mici-R13.txt"
grep -v -E 'os(\.clone)?\.dmg$' "$CX_LIST" | grep -E '^[0-9a-f]{64}  ' | sort -k2 > "$TM/cx-r4.txt"
if cmp -s "$R/cryptex-mici-R13.txt" "$TM/cx-r4.txt"; then log "cele $(grep -c . "$TM/cx-r4.txt") fișiere mici din Cryptex = R4 ✓"
else diff "$TM/cx-r4.txt" "$R/cryptex-mici-R13.txt" | head; die 'fișierele mici din Cryptex diferă de R4 (nu combin os.dmg f6812d1a cu alte root_hash/trustcache).'; fi
old_os=$(sha "$cx/os.dmg" 2>/dev/null | cut -c1-16); log "os.dmg R13: ${old_os}… (rămâne în imaginea R13)"
for f in os.dmg os.clone.dmg; do [[ -f $cx/$f ]] && stat -f "$f mod=%Sp %u:%g flags=%Sf xattr=$(xattr "$cx/$f" | tr '\n' ',')" "$cx/$f" >> "$R/cryptex-atribute-R13.txt"; done
cat "$R/cryptex-atribute-R13.txt" | sed 's/^/    R13: /'
CXO=$(stat -f %u:%g "$cx/os.dmg"); CXM=$(stat -f %Lp "$cx/os.dmg"); CXF=$(stat -f %Sf "$cx/os.dmg")
rm -f "$cx/os.clone.dmg" "$cx/os.dmg" || die 'nu pot scoate os.dmg R13 din Preboot (copie).'
cp "$CX_SRC" "$cx/os.dmg" || die 'copierea Cryptex-ului a eșuat.'
cp -c "$cx/os.dmg" "$cx/os.clone.dmg" || die 'clona os.clone.dmg a eșuat.'
for f in os.dmg os.clone.dmg; do chown "$CXO" "$cx/$f"; chmod "$CXM" "$cx/$f"; xattr -c "$cx/$f"; [[ $CXF == - ]] || chflags "$CXF" "$cx/$f"; done
sync; s=$(sha "$cx/os.dmg"); [[ $s == "$CX_SHA" ]] || die "os.dmg scris = $s, nu f6812d1a."
log 'os.dmg = f6812d1a ✓ ; os.clone.dmg = clonă APFS a lui (aceleași blocuri)'
umnt "$pb"

# ---------------------------------------------------------------- 3 Data
log '--- [3] Data: definiții 26B131-4, fstab P5Q, fără AOT ---'
dm=$(mnt "$DATA" data) || die 'nu pot monta Data.'
dd="$dm/Library/Application Support/hao/definitions"
for d in "$dm/Library/Application Support/hao" "$dd"; do [[ -d $d ]] || { mkdir "$d" && chown 0:0 "$d" && chmod 755 "$d"; } || die "nu pot crea $d"; done
cp "$P/defs/26B131-4.haodefs" "$dd/" && chown 0:0 "$dd/26B131-4.haodefs" && chmod 644 "$dd/26B131-4.haodefs" || die 'definițiile.'
[[ $(sha "$dd/26B131-4.haodefs") == 577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36 ]] && log 'definiții 26B131-4 = 577094c7 ✓' || die 'definițiile scrise diferă.'
cp -p "$dm/private/etc/fstab" "$R/fstab-R13-MBP91.txt"
cat "$P/etc/fstab" > "$dm/private/etc/fstab"; chown 0:0 "$dm/private/etc/fstab"; chmod 644 "$dm/private/etc/fstab"
log "fstab: $(cat "$dm/private/etc/fstab")"
n=$(ls -A "$dm/private/var/db/hao" 2>/dev/null | wc -l | tr -d ' '); log "AOT /private/var/db/hao: $n intrări"; [[ $n == 0 ]] || die 'există cache-uri AOT în R13 (neașteptat) — nu le șterg automat.'
ls -la "$dm/Library/LaunchDaemons" | sed 's/^/    /'
log "conturi: $(ls "$dm/Users" | tr '\n' ' ') (fără utilizator: Setup Assistant la primul boot)"
umnt "$dm"

# ---------------------------------------------------------------- 4 System
log '--- [4] System: stratul HAO R4 cu libhao Penryn ---'
om=$(mnt_snap "$SYS" "$OLDNAME" old) || die 'nu pot monta snapshotul R13.'
sm=$(mnt "$SYS" sys) || die 'nu pot monta volumul System.'
mount | grep -F " on $sm (" | grep -q read-only && { mount -uw "$sm" || die 'nu pot remonta System cu scriere.'; }
H=$sm/usr/lib/hao
log 'usr/lib/hao în R13:'; ls -lO "$om/usr/lib/hao" | sed 's/^/    /'; ls -lO "$om/usr/lib/hao/if" 2>/dev/null | sed 's/^/    if: /'
kc=$sm/System/Library/KernelCollections/BootKernelExtensions.kc
DV=$(LC_ALL=C grep -a -o -m1 'Darwin Kernel Version [0-9.]*' "$kc" | head -1)  # fără unelte Xcode sub sudo; log "kernel din BootKC: $DV"
[[ -n $DV ]] || { DV='Darwin Kernel Version 27.2.0'; log "ATENȚIE: șirul de versiune nu a fost găsit în BootKC; folosesc 27.2.0 din manifestul kitului de legare (kernel 037e7b86)"; }
echo "$DV" > "$K/GG-E0-CORE2.darwin"
[[ $DV == 'Darwin Kernel Version 27.2.0' ]] || log "ATENȚIE: Darwin nu este 27.2.0 -> Min/MaxKernel din lista EFI trebuie aliniate la ${DV##* }"
KCSHA=$(sha "$kc"); [[ $KCSHA == "$BOOTKC_SHA" ]] && log 'BootKC = 867dfa5e (cel legat de kitul EFI R9R2) ✓' || log "ATENȚIE: BootKC ${KCSHA:0:8} ≠ 867dfa5e: patch-urile de kernel din kitul R9R2 devin NOT_VERIFIED"
# setul R4 exact din /usr/lib/hao; orice altceva iese (copiat în raport), ca în R4 (adaptorul vine doar din cache-ul Cryptex)
R4SET='^(libhao\.dylib|libhao_identity\.dylib|libhao_swift_compat\.dylib|libGGKeplerFramebuffer\.dylib|libGGMetalABIIngress\.dylib|libmetal-framebuffer\.dylib|install\.json|trusted-cdhashes|stub-identities|if|aot|definitions)$'
mkdir -p "$R/scos-din-R13-usr-lib-hao"
for e in $(ls -A "$H"); do
  [[ $e =~ $R4SET ]] && continue
  cp -Rp "$H/$e" "$R/scos-din-R13-usr-lib-hao/" || die "nu pot copia $e în raport"
  chflags -R nouchg,norestricted "$H/$e" 2>/dev/null; rm -rf "${H:?}/$e" || die "nu pot scoate $e"
  log "  scos (nu e în R4): usr/lib/hao/$e"
done
for d in aot definitions; do [[ -d $H/$d && -z $(ls -A "$H/$d") ]] || log "  ATENȚIE: usr/lib/hao/$d nu este gol/prezent"; done
log "  artefactele generate rămân cele ale R13 (corespund stub-urilor încorporate în R13): install.json $(sha "$H/install.json" | cut -c1-8), trusted-cdhashes $(sha "$H/trusted-cdhashes" | cut -c1-8), stub-identities $(sha "$H/stub-identities" | cut -c1-8)"
[[ -d $H/if ]] || { mkdir "$H/if" && copy_attrs "$H" "$H/if"; } || die 'nu pot crea if/.'
for f in $(cd "$P" && find usr -type f | sort); do
  tgt=$sm/$f; want=$(sha "$P/$f")
  # ISS-035: usr/lib/dss_shim.dylib = purtătorul WindowServer de pe MBP91 (R13 + exact un LC_LOAD_DYLIB spre ingress, 95be6e60)
  if [[ -e $tgt ]]; then ref=$tgt; elif [[ $f == usr/lib/hao/if/* ]]; then ref=$H/install.json; else ref=$H/libhao.dylib; fi
  t=$(mktemp "$(dirname "$tgt")/.gg-e0-XXXXXX") || die "temporar pentru $f"
  cat "$P/$f" > "$t" && copy_attrs "$ref" "$t" || die "atribute pentru $f"
  [[ $(sha "$t") == "$want" ]] || die "temporarul $f"
  [[ -e $tgt ]] && chflags norestricted,nouchg "$tgt" 2>/dev/null
  mv -f "$t" "$tgt" || die "mv $f"
  log "  $f = ${want:0:12} ($(attr_sig "$tgt"))"
done
# ISS-034: directoarele HAO ca în R4 (755 root:wheel); R13 le avea 700 => procesele non-root nu încărcau libhao
find "$H" -type d -exec chown 0:0 {} + -exec chmod 755 {} + || die 'modurile directoarelor HAO.'
[[ $(find "$H" -type d ! -perm 755 | wc -l) -eq 0 ]] && log "  directoare usr/lib/hao: 755 root:wheel (ca R4) ✓" || die 'directoare HAO fără 755.'
sync
(cd "$P" && find usr -type f | sort | while read -r f; do echo "$(sha "$P/$f")  ./$f"; done) > "$K/GG-E0-CORE2.system-files.sha256"
(cd "$sm" && shasum -a 256 -c "$K/GG-E0-CORE2.system-files.sha256" >/dev/null) && log "volumul viu: $(grep -c . "$K/GG-E0-CORE2.system-files.sha256") fișiere HAO = payload ✓" || die 'verificarea volumului viu.'
umnt "$sm"; umnt "$om"

# ---------------------------------------------------------------- 5 updatePreboot + bless
log '--- [5] updatePreboot + bless --create-snapshot (metoda R10/R4) ---'
diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); [[ -n $sm ]] || { diskutil mount -mountOptions nobrowse "$SYS" >/dev/null 2>&1; sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); }
[[ -n $sm && -d $sm ]] || die 'nu pot monta System pentru bless.'
mount | grep -F " on $sm (" | grep -q read-only && mount -uw "$sm" 2>/dev/null
log "System montat pentru bless: $sm ($(mount | grep -F " on $sm (" | sed 's/.*(//; s/)//'))"
diskutil apfs updatePreboot "$SYS" > "$R/updatePreboot.log" 2>&1 || { tail -5 "$R/updatePreboot.log"; die 'updatePreboot a eșuat.'; }
tail -2 "$R/updatePreboot.log" | sed 's/^/    /'
bless --folder "$sm/System/Library/CoreServices" --bootefi --create-snapshot > "$R/bless.log" 2>&1 || { cat "$R/bless.log"; die 'bless a eșuat.'; }
NEW=$(rootto "$SYS" | awk -F'|' '$3=="true"'); NEWNAME=$(echo "$NEW" | cut -d'|' -f2); NEWUUID=$(echo "$NEW" | cut -d'|' -f1)
[[ -n $NEWNAME && $NEWUUID != "$OLDUUID" ]] || die 'snapshotul nou nu e RootTo.'
log "snapshot de pornire E0: $NEWUUID ($NEWNAME) ✓"; echo "$NEWNAME" > "$K/GG-E0-CORE2.snapshot"
diskutil unmount "$SYS" >/dev/null 2>&1; diskutil unmount "$DATA" >/dev/null 2>&1

# ---------------------------------------------------------------- 6 verificarea imaginii
log '--- [6] verificare: snapshotul nou față de R13 ---'
ns=$(mnt_snap "$SYS" "$NEWNAME" new) || die 'nu pot monta snapshotul nou.'
om=$(mnt_snap "$SYS" "$OLDNAME" old) || die 'nu pot monta snapshotul R13.'
(cd "$ns" && shasum -a 256 -c "$K/GG-E0-CORE2.system-files.sha256" > "$R/snapshot-hao.txt" 2>&1) && log "snapshot: $(grep -c ': OK$' "$R/snapshot-hao.txt") fișiere HAO = payload ✓" || die 'snapshotul nou nu conține payload-ul.'
log 'inventar metadate (tot volumul System, ambele snapshoturi)...'
meta_tree "$om" "$TM/old.meta"; meta_tree "$ns" "$TM/new.meta"
diff "$TM/old.meta" "$TM/new.meta" | grep -E '^[<>]' | cut -c3- | cut -d'|' -f1 | sort -u > "$R/diferente-System-R13-E0.txt"
grep -v -E '^\./usr/lib/hao(/|$)|^\./usr/libexec/hao$|^\./usr/lib/dss_shim\.dylib$|^\./\.[^/]+(/|$)|^\./System/Library/CoreServices(/|$)' "$R/diferente-System-R13-E0.txt" > "$TM/other.txt"
grep -E '^\./System/Library/CoreServices/|^\./\.' "$R/diferente-System-R13-E0.txt" | sed 's/^/    bless\/fs (permis, ca în R4): /'
log "căi diferite față de R13: $(grep -c . "$R/diferente-System-R13-E0.txt") (toate în usr/lib/hao? altele: $(grep -c . "$TM/other.txt"))"
[[ ! -s $TM/other.txt ]] || { head -20 "$TM/other.txt" | sed 's/^/    ALTELE: /'; die 'modificări în afara usr/lib/hao (OCLP/PSP/Apple trebuie să fie neatinse).'; }
log 'OCLP, PSP și componentele Apple de pe System: neatinse (metadate identice cu R13) ✓'
umnt "$ns"; umnt "$om"
pb=$(mnt "$PB" pb rdonly,nobrowse) || die 'Preboot.'
s=$(stat -f %z "$pb/$GROUP/cryptex1/current/os.dmg"); [[ $s == "$CX_SIZE" ]] && log 'Preboot după updatePreboot: Cryptex os.dmg prezent (mărime f6812d1a) ✓' || die 'Cryptex lipsă după updatePreboot.'
ls "$pb/$GROUP/boot" > "$R/preboot-boot.txt" 2>&1; ls -la "$pb/$GROUP/System/Library/CoreServices" > "$R/preboot-coreservices.txt" 2>&1
log "Preboot/boot: $(tr '\n' ' ' < "$R/preboot-boot.txt")"
umnt "$pb"
diskutil apfs list "$C" > "$R/container-E0.txt"; diskutil apfs listSnapshots "$SYS" > "$R/snapshoturi-E0.txt"
hdiutil detach "$WHOLE" >/dev/null || die 'nu pot detașa copia.'; WHOLE=""
chmod 400 "$IMG"; log "imaginea E0: $IMG ($(stat -f %z "$IMG") B, doar citire)"

# ---------------------------------------------------------------- 7 imaginea de transfer
log '--- [7] imaginea comprimată pentru P5Q ---'
rm -f "$DMG"; hdiutil convert "$IMG" -format ULFO -o "$DMG" > "$R/convert.log" 2>&1 || { tail -3 "$R/convert.log"; die 'conversia a eșuat.'; }
asr imagescan --source "$DMG" > "$R/imagescan.log" 2>&1; log "asr imagescan rc=$? (informativ)"
asr info --source "$DMG" > "$R/asr-info.txt" 2>&1
DSHA=$(sha "$DMG"); echo "$DSHA  GG-E0-CORE2.dmg" > "$K/GG-E0-CORE2.dmg.sha256"
log "GG-E0-CORE2.dmg: $(stat -f %z "$DMG") B · SHA-256 $DSHA"

# ---------------------------------------------------------------- 8 repetiția instalării
log '--- [8] REPETIȚIA instalării pe un disc sintetic (aranjament P5Q) ---'
RS=$TM/sintetic; hdiutil create -size 80g -type SPARSE -layout NONE "$RS" >/dev/null || die 'discul sintetic.'
SD=$(hdiutil attach -nomount "$RS.sparseimage" | awk '{sub("/dev/","",$1); print $1; exit}'); log "disc sintetic: $SD (virtual)"
diskutil partitionDisk "$SD" GPT APFS RTAHOE 4g MS-DOS RWIN 1g ExFAT Backup 60g MS-DOS RLNX R > "$R/sintetic-partitionare.log" 2>&1 || die 'partiționarea sintetică.'
for v in RTAHOE RWIN RLNX; do mp=$(diskutil info "$v" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}'); [[ -n $mp ]] && echo "martor $v $stamp" > "$mp/gg-martor.txt"; done
diskutil list "$SD" | sed 's/^/    /'
bash "$K/GG-C2-06-E0-INSTALL.sh" --rehearsal "$SD" 2>&1 | sed 's/^/  [repetiție] /' | tee "$R/repetitie.txt"
RR=$(grep -o 'GG_C2_E0_rehearsal=[A-Z]*' "$R/repetitie.txt" | tail -1)
for v in RTAHOE RWIN RLNX; do mp=$(diskutil info "$v" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}'); [[ -n $mp && $(cat "$mp/gg-martor.txt" 2>/dev/null) == "martor $v $stamp" ]] && log "  martor $v intact ✓" || { log "  martor $v: ${mp:-nemontat} (verificarea pe partiții este cea din amprentă)"; }; done
diskutil list "$SD" | sed 's/^/    /' > "$R/sintetic-dupa.txt"; cat "$R/sintetic-dupa.txt"
hdiutil detach "$SD" -force >/dev/null 2>&1; SD=""; rm -f "$RS.sparseimage"
rm -rf "$K/stare"
log "repetiție: ${RR:-necunoscut}"

# ---------------------------------------------------------------- 9 manifest
cat > "$E/GG-E0-CORE2-MANIFEST.txt" <<EOF
# GG-E0-CORE2 manifest · $(date -u +%Y-%m-%dT%H:%M:%SZ) · iMac $(sw_vers -buildVersion)
baza: Build E R13 ($SRC_IMG, $SRC_SIZE B; constructor R13R3 e6d0e629; Golden 26B131 + donor 25G342; KDK 25G342)
kernel: $DV · BootKC $KCSHA (legat de kitul EFI R9R2: HaoExec 8c68a730, IntelCommpage r44 7e0dc7bc, 4 patch-uri 27.2.0)
cryptex: os.dmg + os.clone.dmg = $CX_SHA (Build E R7, cache dyld x86_64 generic cu libGGMetalABI BAC8CC00; ca în R4); 16 fișiere mici = R4
snapshot R13: $OLDUUID ($OLDNAME) · snapshot E0: $NEWUUID ($NEWNAME)
imagine: $IMG ($(stat -f %z "$IMG") B)
transfer: $DMG ($(stat -f %z "$DMG") B) sha256 $DSHA
repetiție instalare: ${RR:-necunoscut}
## System (usr/lib/hao, usr/libexec)
$(cat "$K/GG-E0-CORE2.system-files.sha256")
## Data
577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36  /Library/Application Support/hao/definitions/26B131-4.haodefs
$(sha "$P/etc/fstab")  /private/etc/fstab ($(cat "$P/etc/fstab"))
## scoase din usr/lib/hao (nu sunt în R4): $(ls "$R/scos-din-R13-usr-lib-hao" | tr '\n' ' ')
EOF
cp "$E/GG-E0-CORE2-MANIFEST.txt" "$R/"
[[ $RR == GG_C2_E0_rehearsal=PASS ]] && log 'GG_C2_E0_ASAMBLARE=PASS' || log 'GG_C2_E0_ASAMBLARE=PASS_IMAGINE · REPETIȚIA NU A TRECUT (vezi raportul)'
