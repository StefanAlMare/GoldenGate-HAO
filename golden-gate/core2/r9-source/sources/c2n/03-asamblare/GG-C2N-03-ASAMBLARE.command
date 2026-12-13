#!/bin/bash
# GG-C2N-03-ASAMBLARE R1 · CORE2 · doar pe iMac · rulează: sudo bash <acest fișier>
#
# Construcția nouă Golden Core 2, etapa B partea 2 + asamblarea imaginii finale C2N-B (decizia proprietar 12.12 18:24: doar ce trebuie
# pentru imagine la login; mandatul GG-C2N-R3: fără cod Intel grafic în straturile HAO). Pe o COPIE (clonă APFS) a imaginii C2N-A;
# C2N-A și E0 rămân neatinse (referințe de revenire).
#   1. identitatea HAO fără Intel: unealta GG-C2N-FARA-INTEL pe identitatea E0 0c8c395f (fără calea HD4000, fără UUID-ul Intel,
#      fără căutarea clasei MTLIGAccelDevice, fără ramurile Intel; ramurile NVIDIA și Metal neschimbate) -> 29ca19d6;
#   2. familia Cryptex = clonă a familiei R7R4R1 (din care e Cryptex-ul E0 f6812d1a) + adaptorul fără Intel (doar subcache-ul .07,
#      aceleași ștergeri) -> împachetarea HAO standard GG-R5B (root, ~12 min) -> os.dmg nou;
#   3. System: straturile HAO doar NVIDIA din GG-C2N-02 (K1n 73547f15, lowerer 0528f93b, ingress cfb7284d) + identitatea nouă;
#      PATCH-007 (dss_shim 95be6e60, încarcă ingress-ul în WindowServer); PATCH-008 (directoare 755, fișiere 755/644, root:wheel);
#      if/ golit (unitățile MBP91 Control Center/Widget/WeatherKit nu țin de login; directorul rămâne, gol, ca aot/ și definitions/);
#      rămân neschimbate: libhao feac00cb, libhao_swift_compat 0d40a6c4, usr/libexec/hao d838eee0, install.json, stub-identities,
#      trusted-cdhashes;
#   4. updatePreboot + bless --create-snapshot; verificare: față de C2N-A s-au schimbat doar usr/lib/hao și usr/lib/dss_shim.dylib;
#   5. Cryptex-ul nou în Preboot (perechea os.dmg + os.clone.dmg, ca GG-C2-66), după verificarea că diferă de f6812d1a doar prin .07;
#   6. zero urme Intel grafic în codul HAO (System, snapshot) și în adaptorul din Cryptex; manifestul GG-C2N-B.
# Nu scrie pe niciun disc fizic, nu atinge P5Q, EFI, OCLP-ul instalat, PSP sau originalele Apple. Ultima linie: GG_C2N_03=PASS.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash '"$0"; exit 1; }
UN=gg
G=/Users/gg/Desktop/Golden; N=$G/GG-CORE2/C2N; T=$N/tools; PY=/opt/local/bin/python3.14
SRC_IMG=$N/GG-C2N-A.img; SRC_SIZE=51539607552
A_SNAP=00000000-0000-4000-8000-000000000003
GROUP=00000000-0000-4000-8000-000000000002; SYSNAME=GoldenGate-E-R6
IMG=$N/GG-C2N-B.img
FI=$T/gg_c2n_fara_intel.py; FI_SHA=2622e798365b6abe90a5cd6e9b6575c8ff55c2953576a6737562d33fb38f9ef9
OUT1=$N/B/out/20261212-202256
E0P=$G/GG-CORE2/C2-06/E0/payload
FAMSRC=$G/GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868
PRODUCER=$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/producer
BASE_DMG=$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg; BASE_BYTES=14295236608
PACK=$G/GG-R5B/tools/gg_r5b_pack.py; PACK_SHA=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93
CX_E0=f6812d1ad16a4a63049612b2c26477094423f49323caa391f1fbff427bb53e81
# straturile HAO: E0 (în C2N-A) -> C2N-B
K1N=73547f150aef8ac6a55bf9c4dc62317344889373e8b9f469c3f7589f64ee4460; K1_E0=57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18
LOW=0528f93b3ad5b713917fc6ae31c59d6e6aba54a1bf05d32c500040f93dfe4a49; LOW_E0=50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b
ING=cfb7284d2501bfd4e50bb809a0f2a489c9480ec633b2e4918784b74c59cae16c; ING_E0=c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701
IDN=29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6; ID_E0=0c8c395f7f5b69c27c98b67d60a9a81d9177ef90232ac7ac738a666b9e10ea85
DSS=95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d; DSS_R13=13894225cce47b695e13018d674c8be48aaf8936bb859e3d66e6d8b449bd007a
LIBHAO=feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2; SWC=0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4
LEXEC=d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb
AD07=e970efef136223f58e6d0c4b6f7bf85ff7dc76962c94ae1e683aedabe073d6d2; AD07N=e13b7557ea41238aea2d75f5ec0a0f021b6d47baa697fd21a8d8a5216820ad4e
# unitățile if/ din E0 (MBP91), scoase
IFSET='0ce597f8a4db3f90a7248147a168bd48 62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a
3825ddec72013b968fe9ab77c58742cf 6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2
49108603ba403392aba48e7815296603 5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875
54f671eeb22d3f02930c2cc027116e14 c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81
710e7a8a45ae3a1ead5fbaac223c3dee 1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a
a56d71461c963bb99fe47fa8b6a66c69 50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d
e6ffda98360b399e801cfb42cba208d6 1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be
e87ba82e89d6375fa93b64bde904a68d c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572
swift.thunks de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76'
# conținutul final exact al usr/lib/hao (PATCH-008: mod, root:wheel)
HAOSET='aot 755
definitions 755
if 755
install.json 644
stub-identities 644
trusted-cdhashes 644
libhao.dylib 755
libhao_identity.dylib 755
libhao_swift_compat.dylib 755
libGGKeplerFramebuffer.dylib 755
libGGMetalABIIngress.dylib 755
libmetal-framebuffer.dylib 755'
KCDIR=System/Library/KernelCollections
stamp=$(date +%Y%m%d-%H%M%S); R=$N/rapoarte/asamblare-$stamp; W=$N/B/p2-$stamp; mkdir -p "$R" "$W"
exec > >(tee -a "$R/log.txt") 2>&1
TM=$(mktemp -d /private/var/tmp/gg-c2n03.XXXXXX)
STAGE=/private/var/tmp/gg-c2n03-pack-$stamp
ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
fi_() { "$PY" -I -B "$FI" "$@"; }
WHOLE=""; SM=""
cleanup() {
  for m in "$TM"/m-* "$TM"/cx-*; do [[ -d $m ]] && { hdiutil detach "$m" -force >/dev/null 2>&1 || umount "$m" >/dev/null 2>&1; rmdir "$m" 2>/dev/null; }; done
  [[ -n $WHOLE ]] && hdiutil detach "$WHOLE" -force >/dev/null 2>&1
  [[ -d $STAGE ]] && { for m in "$STAGE"/*-os "$STAGE"/rb-*; do [[ -d $m ]] && hdiutil detach "$m" -force >/dev/null 2>&1; done; rm -rf "${STAGE:?}"; }
  chown -R "$UN" "$R" "$W" 2>/dev/null; rm -rf "${TM:?}"
}
trap cleanup EXIT
die() { log "OPRIT: $*"; log 'GG_C2N_03=FAIL'; exit 1; }
mnt() {  # DEV NUME [opțiuni] -> calea
  local m="$TM/m-$2"; mkdir -p "$m"
  [[ -n $(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}') ]] && diskutil unmount "$1" >/dev/null 2>&1
  /sbin/mount_apfs -o "${3:-nobrowse}" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
mnt_snap() { local m="$TM/m-$3"; mkdir -p "$m"; /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
umnt() { umount "$1" >/dev/null 2>&1 || diskutil unmount force "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
att_dmg() { local m="$TM/cx-$2"; mkdir -p "$m"; hdiutil attach -readonly -nobrowse -noverify -mountpoint "$m" "$1" >/dev/null 2>&1 || return 1; echo "$m"; }
det_dmg() { hdiutil detach "$1" >/dev/null 2>&1 || hdiutil detach -force "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
rootto() {  # VOL -> UUID|nume|RootTo
  local mp ours=0
  mp=$(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  diskutil apfs listSnapshots -plist "$1" > "$TM/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && diskutil unmount "$1" >/dev/null 2>&1
  plutil -p "$TM/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}
meta_tree() { ( cd "$1" && find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | xargs -0 stat -f '%N|%HT|%z|%Mp%Lp|%u:%g|%Sf' 2>/dev/null | sed -E 's/compressed,?//; s/,$//' | sort ) > "$2"; }
attr_sig() { stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$1" | sed -E 's/compressed,?//; s/,$//'; }
copy_attrs() {  # SURSĂ DEST (ca în E0: proprietar, mod, xattr, flags la urmă)
  local s=$1 d=$2 n v f
  chown "$(stat -f '%u:%g' "$s")" "$d" && chmod "$(stat -f '%Lp' "$s")" "$d" || return 1
  xattr -c "$d" 2>/dev/null
  xattr "$s" 2>/dev/null | while read -r n; do v=$(xattr -px "$n" "$s" | tr -d ' \n'); xattr -wx "$n" "$v" "$d" || exit 1; done || return 1
  f=$(stat -f '%Sf' "$s"); [[ -z $f || $f == - ]] || chflags "$f" "$d"
}
put() {  # SURSĂ ȚINTĂ SHA: scriere atomică, cu atributele fișierului pe care îl înlocuiește
  local src=$1 tgt=$2 want=$3 t
  [[ -e $tgt ]] || return 1
  t=$(mktemp "$(dirname "$tgt")/.gg-c2n03-XXXXXX") || return 1
  cat "$src" > "$t" && copy_attrs "$tgt" "$t" || { rm -f "$t"; return 1; }
  [[ $(sha "$t") == "$want" ]] || { rm -f "$t"; return 1; }
  chflags norestricted,nouchg "$tgt" 2>/dev/null
  mv -f "$t" "$tgt" || return 1
}
hao_final() {  # RĂDĂCINĂ -> 0 dacă usr/lib/hao, dss_shim, libexec/hao sunt exact starea C2N-B
  local s=$1 h=$1/usr/lib/hao e=0 p want have
  [[ $(ls -A "$h" | sort | tr '\n' ' ') == "$(echo "$HAOSET" | awk '{print $1}' | sort | tr '\n' ' ')" ]] || { log "  usr/lib/hao: $(ls -A "$h" | tr '\n' ' ')"; e=1; }
  while read -r p want; do
    have=$(stat -f '%Lp %u:%g' "$h/$p" 2>/dev/null); [[ $have == "$want 0:0" ]] || { log "  usr/lib/hao/$p: $have (trebuie $want 0:0)"; e=1; }
  done <<< "$HAOSET"
  for d in aot definitions if; do [[ -z $(ls -A "$h/$d" 2>/dev/null) ]] || { log "  usr/lib/hao/$d nu e gol"; e=1; }; done
  [[ $(find "$h" -type d ! -perm 755 | wc -l | tr -d ' ') == 0 ]] || { log '  directoare HAO fără 755'; e=1; }
  while read -r want p; do [[ $(sha "$s/$p") == "$want" ]] || { log "  $p: $(sha "$s/$p" | cut -c1-16) (trebuie ${want:0:16})"; e=1; }; done <<EOF
$K1N usr/lib/hao/libGGKeplerFramebuffer.dylib
$LOW usr/lib/hao/libmetal-framebuffer.dylib
$ING usr/lib/hao/libGGMetalABIIngress.dylib
$IDN usr/lib/hao/libhao_identity.dylib
$LIBHAO usr/lib/hao/libhao.dylib
$SWC usr/lib/hao/libhao_swift_compat.dylib
$LEXEC usr/libexec/hao
$DSS usr/lib/dss_shim.dylib
EOF
  return $e
}

log "=== GG-C2N-03-ASAMBLARE R1 · CORE2 · $(sw_vers -productVersion) $(sw_vers -buildVersion) · raport: $R ==="
# ---------------------------------------------------------------- 0 intrări
log '--- [0] intrări (toate verificate prin SHA-256) ---'
[[ -x $PY ]] || die "lipsește $PY"
[[ $(sha "$FI") == "$FI_SHA" ]] || die 'tools/gg_c2n_fara_intel.py diferă de versiunea scriptului.'
[[ $(sha "$PACK") == "$PACK_SHA" ]] || die 'unealta de împachetare GG-R5B lipsește sau diferă.'
[[ -d $PRODUCER/patches/golden-gate-shared-cache/src ]] || die 'producătorul R7R4 lipsește.'
[[ -f $BASE_DMG && $(stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || die 'os.dmg-ul Apple de bază lipsește sau are altă mărime.'
while read -r want f; do [[ -f $f && $(sha "$f") == "$want" ]] || die "diferă sau lipsește: $f"; done <<EOF
$K1N $OUT1/libGGKeplerFramebuffer.dylib
$LOW $OUT1/libmetal-framebuffer.dylib
$ING $OUT1/libGGMetalABIIngress.dylib
$ID_E0 $E0P/usr/lib/hao/libhao_identity.dylib
$DSS $E0P/usr/lib/dss_shim.dylib
EOF
log '  straturile GG-C2N-02 (K1n 73547f15, lowerer 0528f93b, ingress cfb7284d), identitatea E0 0c8c395f, dss_shim 95be6e60 ✓'
log '  familia R7R4R1: SHA-256 pentru toate fișierele, față de Result.json (~7 GB)...'
"$PY" -I -c 'import hashlib,json,os,sys
r=json.load(open(os.path.join(sys.argv[1],"Result.json")))["family_files"]; fam=os.path.join(sys.argv[1],"family"); bad=[]
names=sorted(os.listdir(fam))
if names!=sorted(r): print("  fișiere diferite de Result.json:",sorted(set(names)^set(r))); sys.exit(1)
for n,e in sorted(r.items()):
    h=hashlib.sha256(); f=open(os.path.join(fam,n),"rb")
    while True:
        b=f.read(16<<20)
        if not b: break
        h.update(b)
    if h.hexdigest()!=e["sha256"] or os.path.getsize(os.path.join(fam,n))!=e["bytes"]: bad.append(n)
print("  familia R7R4R1: %d fișiere, %s"%(len(r),"toate = Result.json ✓" if not bad else "DIFERITE: "+" ".join(bad))); sys.exit(1 if bad else 0)' "$FAMSRC" || die 'familia R7R4R1 nu e cea din Result.json.'
[[ $(sha "$FAMSRC/family/dyld_shared_cache_x86_64.07") == "$AD07" ]] || die 'subcache-ul .07 al familiei nu e e970efef.'
[[ -f $SRC_IMG && $(stat -f %z "$SRC_IMG") == "$SRC_SIZE" ]] || die 'imaginea C2N-A lipsește sau are altă mărime.'
hdiutil info | grep -qF "$SRC_IMG" && die 'imaginea C2N-A este atașată; detașeaz-o întâi.'
hdiutil info | grep -qF "$IMG" && die 'imaginea C2N-B este atașată; detașeaz-o întâi.'
avail=$(df -k "$N" | awk 'NR==2{print $4}'); log "spațiu liber: $((avail/1048576)) GiB"; (( avail > 47185920 )) || die 'trebuie ≥ 45 GiB liberi pe iMac (Cryptex-ul nou de 2 ori + copia imaginii).'
log "intrări ✓ (unealta fără Intel ${FI_SHA:0:8}, împachetare a44a9219, bază 2f4acd99 $BASE_BYTES B)"

# ---------------------------------------------------------------- 1 identitatea fără Intel
log '--- [1] identitatea HAO fără Intel (din 0c8c395f, aceiași octeți, hash-urile paginilor refăcute) ---'
fi_ identitate apply "$E0P/usr/lib/hao/libhao_identity.dylib" "$W/libhao_identity.dylib" | sed 's/^/  /'; [[ ${PIPESTATUS[0]} == 0 ]] || die 'identitatea nu a putut fi curățată.'
[[ $(sha "$W/libhao_identity.dylib") == "$IDN" ]] || die 'identitatea nouă nu e 29ca19d6.'
log "  identitatea C2N-B: $IDN (diferențe față de E0: $(cmp -l "$E0P/usr/lib/hao/libhao_identity.dylib" "$W/libhao_identity.dylib" | wc -l | tr -d ' ') octeți: cod Intel, date Intel, nume de simbol, 4 hash-uri de pagină)"
log '  codul HAO care intră în imagine, fără urme Intel grafic:'
fi_ scan "$W/libhao_identity.dylib" "$OUT1/libGGKeplerFramebuffer.dylib" "$OUT1/libmetal-framebuffer.dylib" "$OUT1/libGGMetalABIIngress.dylib" \
  "$E0P/usr/lib/dss_shim.dylib" "$E0P/usr/lib/hao/libhao.dylib" "$E0P/usr/lib/hao/libhao_swift_compat.dylib" "$E0P/usr/libexec/hao" | sed 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || die 'cod HAO cu urme Intel.'

# ---------------------------------------------------------------- 2 familia Cryptex
log '--- [2] familia Cryptex = clonă R7R4R1 + adaptorul fără Intel (doar .07) ---'
mkdir -p "$W/family"; for f in "$FAMSRC"/family/*; do cp -c "$f" "$W/family/" || die "clona $(basename "$f")"; done
chmod u+w "$W/family/dyld_shared_cache_x86_64.07"
fi_ adaptor apply "$W/family" | sed 's/^/  /'; [[ ${PIPESTATUS[0]} == 0 ]] || die 'adaptorul nu a putut fi curățat.'
fi_ adaptor check "$W/family" > /dev/null; [[ $? == 10 ]] || die 'verificarea adaptorului.'
( cd "$FAMSRC/family" && shasum -a 256 * ) > "$W/r7r4r1.sha"; ( cd "$W/family" && shasum -a 256 * ) > "$W/c2nb.sha"
CH=$(diff "$W/r7r4r1.sha" "$W/c2nb.sha" | awk '/^>/{print $3}' | tr '\n' ' '); log "  fișiere schimbate față de R7R4R1: $CH"
[[ $CH == 'dyld_shared_cache_x86_64.07 ' ]] || die 's-au schimbat alte fișiere decât .07.'
n=$(cmp -l "$FAMSRC/family/dyld_shared_cache_x86_64.07" "$W/family/dyld_shared_cache_x86_64.07" | wc -l | tr -d ' ')
log "  .07: $n octeți diferiți (2×26 cod + 16 UUID + 116 cale + 8 nume de simbol + 3 hash-uri de pagină)"; [[ $n == 279 ]] || die 'numărul de octeți diferiți nu e 279.'

# ---------------------------------------------------------------- 3 os.dmg nou
log '--- [3] os.dmg nou, sigilat (împachetarea HAO GG-R5B; root; ~12 min) ---'
[[ -e $STAGE ]] && die "există deja $STAGE"
"$PY" -I -B -u "$PACK" "$PRODUCER" "$BASE_DMG" "$W/family" "$STAGE" "$W/pack.json" 2>&1 | sed -u 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || die 'împachetarea a eșuat (vezi pack.json).'
mv "$STAGE/os.dmg" "$W/os.dmg" && rm -rf "${STAGE:?}" || die 'mutarea os.dmg.'
CXN=$(sha "$W/os.dmg"); CXB=$(stat -f %z "$W/os.dmg"); echo "$CXN" > "$W/os.dmg.sha256"
log "  os.dmg C2N-B: $W/os.dmg  $CXB B  sha256 $CXN"
a=$(att_dmg "$W/os.dmg" chk) || die 'nu pot monta os.dmg nou.'
fi_ adaptor check "$a/System/Library/dyld" | sed 's/^/  /'; rc=${PIPESTATUS[0]}; det_dmg "$a"
[[ $rc == 10 ]] || die 'os.dmg nou nu conține adaptorul fără Intel.'

# ---------------------------------------------------------------- 4 copia
log '--- [4] copia (clonă APFS a C2N-A) ---'
[[ -e $IMG ]] && { chflags nouchg "$IMG" 2>/dev/null; chmod 600 "$IMG"; rm -f "$IMG"; log 'copia dintr-o rulare anterioară: ștearsă (se reface din C2N-A)'; }
cp -c "$SRC_IMG" "$IMG" || die 'clonarea a eșuat.'; chmod 600 "$IMG"
att=$(hdiutil attach -nomount -noverify -noautofsck "$IMG") || die 'nu pot atașa copia.'
WHOLE=$(echo "$att" | awk '$2=="GUID_partition_scheme"{sub("/dev/","",$1); print $1; exit}'); log "atașat: $WHOLE"
[[ -n $WHOLE && $(echo "$att" | awk -v W="/dev/${WHOLE}s2" '$1==W{print $2}') == Apple_APFS ]] || die 'nu identific discul imaginii (GPT + Apple_APFS).'
C=$(diskutil info -plist "${WHOLE}s2" > "$TM/i.plist"; plutil -extract APFSContainerReference raw -o - "$TM/i.plist")
[[ -n $C ]] || die 'containerul APFS al copiei nu apare.'
role() { diskutil apfs list "$C" | awk -v R="($1)" '/Volume Disk \(Role\)/{ if ($NF==R) {print $(NF-1)} }' | head -1; }
SYS=$(role System); DATA=$(role Data); PB=$(role Preboot)
log "container $C: System=$SYS Data=$DATA Preboot=$PB"
[[ -n $SYS && -n $DATA && -n $PB ]] || die 'rolurile volumelor nu sunt complete.'
diskutil info -plist "$SYS" > "$TM/s.plist"
[[ $(plutil -extract VolumeName raw -o - "$TM/s.plist") == "$SYSNAME" && $(plutil -extract APFSVolumeGroupID raw -o - "$TM/s.plist") == "$GROUP" ]] || die 'volumul System nu este cel din C2N-A.'
OLD=$(rootto "$SYS" | awk -F'|' '$3=="true"'); OLDNAME=$(echo "$OLD" | cut -d'|' -f2); OLDUUID=$(echo "$OLD" | cut -d'|' -f1)
[[ $OLDUUID == "$A_SNAP" ]] || die "snapshotul de pornire este ${OLDUUID:-niciunul}, nu cel C2N-A ($A_SNAP)."
log "snapshotul de pornire C2N-A: $OLDUUID ($OLDNAME) ✓"

# ---------------------------------------------------------------- 5 System
log '--- [5] System: straturile HAO doar NVIDIA, PATCH-007, PATCH-008, if/ golit ---'
SM=$(mnt "$SYS" sys) || die 'nu pot monta volumul System.'
mount | grep -F " on $SM (" | grep -q read-only && { mount -uw "$SM" || die 'nu pot remonta System cu scriere.'; }
H=$SM/usr/lib/hao; [[ -f $H/libhao.dylib ]] || die 'nu găsesc usr/lib/hao/libhao.dylib.'
log 'usr/lib/hao în C2N-A:'; ls -lO "$H" 2>&1 | sed 's/^/    /'; ls -lO "$H/if" 2>&1 | sed 's/^/    if: /'
while read -r want p; do [[ $(sha "$SM/$p") == "$want" ]] || die "$p nu e cel din E0 ($(sha "$SM/$p" | cut -c1-16))"; done <<EOF
$K1_E0 usr/lib/hao/libGGKeplerFramebuffer.dylib
$LOW_E0 usr/lib/hao/libmetal-framebuffer.dylib
$ING_E0 usr/lib/hao/libGGMetalABIIngress.dylib
$ID_E0 usr/lib/hao/libhao_identity.dylib
$LIBHAO usr/lib/hao/libhao.dylib
$SWC usr/lib/hao/libhao_swift_compat.dylib
$LEXEC usr/libexec/hao
EOF
d0=$(sha "$SM/usr/lib/dss_shim.dylib"); [[ $d0 == "$DSS_R13" || $d0 == "$DSS" ]] || die "usr/lib/dss_shim.dylib necunoscut (${d0:0:16})."
log "  stare C2N-A = E0: K1 57b07924, lowerer 50d01dad, ingress c79544cf, identitate 0c8c395f, libhao feac00cb, swift_compat 0d40a6c4, libexec/hao d838eee0, dss_shim ${d0:0:8} ✓"
# if/: unitățile MBP91 ies (copiate în raport); directorul rămâne gol
mkdir -p "$R/scos-din-if"
for e in $(ls -A "$H/if"); do
  want=$(echo "$IFSET" | awk -v n="$e" '$1==n{print $2}')
  [[ -n $want && $(sha "$H/if/$e") == "$want" ]] || die "usr/lib/hao/if/$e nu e o unitate E0 cunoscută (nu o scot automat)."
  cp -p "$H/if/$e" "$R/scos-din-if/" || die "nu pot copia if/$e în raport"
  chflags nouchg,norestricted "$H/if/$e" 2>/dev/null; rm -f "$H/if/$e" || die "nu pot scoate if/$e"
  log "  scos: usr/lib/hao/if/$e (${want:0:12})"
done
[[ -z $(ls -A "$H/if") ]] || die 'if/ nu e gol.'
# straturile noi (atributele fișierului înlocuit)
while read -r src p want; do
  put "$src" "$SM/$p" "$want" || die "nu pot instala $p"
  log "  $p = ${want:0:12} ($(attr_sig "$SM/$p"))"
done <<EOF
$OUT1/libGGKeplerFramebuffer.dylib usr/lib/hao/libGGKeplerFramebuffer.dylib $K1N
$OUT1/libmetal-framebuffer.dylib usr/lib/hao/libmetal-framebuffer.dylib $LOW
$OUT1/libGGMetalABIIngress.dylib usr/lib/hao/libGGMetalABIIngress.dylib $ING
$W/libhao_identity.dylib usr/lib/hao/libhao_identity.dylib $IDN
$E0P/usr/lib/dss_shim.dylib usr/lib/dss_shim.dylib $DSS
EOF
# PATCH-008: modurile R4 (755 directoare și dylib-uri, 644 date, root:wheel), pentru tot usr/lib/hao
while read -r p want; do
  f=$H/$p; [[ -e $f ]] || die "lipsește usr/lib/hao/$p"
  have=$(stat -f '%Lp %u:%g' "$f")
  [[ $have == "$want 0:0" ]] || { chown 0:0 "$f" && chmod "$want" "$f" || die "chmod $p"; log "  PATCH-008 usr/lib/hao/$p: $have -> $want 0:0"; }
done <<< "$HAOSET"
have=$(stat -f '%Lp %u:%g' "$H"); [[ $have == '755 0:0' ]] || { chown 0:0 "$H" && chmod 755 "$H" || die 'chmod usr/lib/hao'; log "  PATCH-008 usr/lib/hao: $have -> 755 0:0"; }
sync
hao_final "$SM" || die 'usr/lib/hao nu este exact starea C2N-B.'
log "  usr/lib/hao = 12 intrări exacte (aot/, definitions/, if/ goale; 755/644 root:wheel); dss_shim 95be6e60; libexec/hao d838eee0 ✓"
fi_ scan "$H" "$SM/usr/lib/dss_shim.dylib" "$SM/usr/libexec/hao" | sed 's/^/  /'; [[ ${PIPESTATUS[0]} == 0 ]] || die 'urme Intel în codul HAO din System.'
umnt "$SM"; SM=""

# ---------------------------------------------------------------- 6 updatePreboot + bless
log '--- [6] updatePreboot + bless --create-snapshot (metoda E0/C2N-A) ---'
diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); [[ -n $sm ]] || { diskutil mount -mountOptions nobrowse "$SYS" >/dev/null 2>&1; sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); }
[[ -n $sm && -d $sm ]] || die 'nu pot monta System pentru bless.'
mount | grep -F " on $sm (" | grep -q read-only && mount -uw "$sm" 2>/dev/null
diskutil apfs updatePreboot "$SYS" > "$R/updatePreboot.log" 2>&1 || { tail -5 "$R/updatePreboot.log"; die 'updatePreboot a eșuat.'; }
bless --folder "$sm/System/Library/CoreServices" --bootefi --create-snapshot > "$R/bless.log" 2>&1 || { cat "$R/bless.log"; die 'bless a eșuat.'; }
NEW=$(rootto "$SYS" | awk -F'|' '$3=="true"'); NEWNAME=$(echo "$NEW" | cut -d'|' -f2); NEWUUID=$(echo "$NEW" | cut -d'|' -f1)
[[ -n $NEWNAME && $NEWUUID != "$OLDUUID" ]] || die 'snapshotul nou nu e RootTo.'
log "snapshot de pornire C2N-B: $NEWUUID ($NEWNAME) ✓"
diskutil unmount "$SYS" >/dev/null 2>&1; diskutil unmount "$DATA" >/dev/null 2>&1

# ---------------------------------------------------------------- 7 verificarea snapshotului
log '--- [7] verificare: snapshotul nou față de C2N-A ---'
ns=$(mnt_snap "$SYS" "$NEWNAME" new) || die 'nu pot monta snapshotul nou.'
os=$(mnt_snap "$SYS" "$OLDNAME" old) || die 'nu pot monta snapshotul C2N-A.'
hao_final "$ns" && log '  snapshot: usr/lib/hao, dss_shim, libexec/hao = starea C2N-B ✓' || die 'snapshotul nou nu are starea HAO C2N-B.'
fi_ scan "$ns/usr/lib/hao" "$ns/usr/lib/dss_shim.dylib" "$ns/usr/libexec/hao" > "$R/scan-snapshot.txt" 2>&1 && log "  snapshot: $(tail -1 "$R/scan-snapshot.txt") ✓" || { cat "$R/scan-snapshot.txt"; die 'urme Intel în snapshot.'; }
[[ $(sha "$ns/$KCDIR/BootKernelExtensions.kc") == "$(sha "$os/$KCDIR/BootKernelExtensions.kc")" && $(sha "$ns/$KCDIR/SystemKernelExtensions.kc") == "$(sha "$os/$KCDIR/SystemKernelExtensions.kc")" ]] \
  && log '  colecțiile Boot și System = C2N-A (root patch-ul Kepler neschimbat) ✓' || die 'colecțiile de kexturi s-au schimbat.'
log '  inventar metadate (tot volumul System, ambele snapshoturi)...'
meta_tree "$os" "$TM/old.meta"; meta_tree "$ns" "$TM/new.meta"
diff "$TM/old.meta" "$TM/new.meta" | grep -E '^[<>]' | cut -c3- | cut -d'|' -f1 | sort -u > "$R/diferente-System-C2NA-C2NB.txt"
gzip -c "$TM/new.meta" > "$R/meta-C2N-B.txt.gz"
grep -v -E '^\./usr/lib/hao(/|$)|^\./usr/lib/dss_shim\.dylib$|^\./\.[^/]+(/|$)|^\./System/Library/CoreServices(/|$)' "$R/diferente-System-C2NA-C2NB.txt" > "$TM/other.txt"
log "  căi diferite față de C2N-A: $(grep -c . "$R/diferente-System-C2NA-C2NB.txt") (în afara usr/lib/hao și dss_shim: $(grep -c . "$TM/other.txt"))"
grep -E '^\./System/Library/CoreServices/|^\./\.' "$R/diferente-System-C2NA-C2NB.txt" | sed 's/^/    bless\/fs (permis, ca la C2N-A): /'
[[ ! -s $TM/other.txt ]] || { head -20 "$TM/other.txt" | sed 's/^/    ALTELE: /'; die 'modificări în afara usr/lib/hao și usr/lib/dss_shim.dylib.'; }
log '  restul sistemului (Apple, root patch Kepler, kernel) neschimbat față de C2N-A ✓'
umnt "$ns"; umnt "$os"

# ---------------------------------------------------------------- 8 Cryptex în Preboot
log '--- [8] Cryptex-ul C2N-B în Preboot (perechea os.dmg + os.clone.dmg, ca GG-C2-66) ---'
pb=$(mnt "$PB" pb) || die 'nu pot monta Preboot.'
mount | grep -F " on $pb (" | grep -q read-only && { mount -uw "$pb" || die 'nu pot remonta Preboot cu scriere.'; }
cx=$pb/$GROUP/cryptex1/current; [[ -f $cx/os.dmg && -f $cx/os.clone.dmg ]] || die 'nu găsesc cryptex1/current/os.dmg și os.clone.dmg.'
( cd "$cx" && for f in $(ls -A | grep -v -x -e os.dmg -e os.clone.dmg); do [[ -f $f ]] && echo "$(sha "$f")  $f" || echo "dir  $f"; done ) > "$R/cryptex1-alte-inainte.txt"
log "  cryptex1/current: os.dmg, os.clone.dmg + $(grep -c . "$R/cryptex1-alte-inainte.txt") alte intrări (rămân neschimbate)"
log '  verific perechea instalată (~2 min)...'
[[ $(sha "$cx/os.dmg") == "$CX_E0" ]] || die 'os.dmg din C2N-A nu e f6812d1a.'
cmp -s "$cx/os.dmg" "$cx/os.clone.dmg" || die 'os.clone.dmg din C2N-A diferă de os.dmg.'
log '  perechea din C2N-A = f6812d1a ✓; compar conținutul cu os.dmg nou (~3 min)...'
co=$(att_dmg "$cx/os.dmg" old) || die 'nu pot monta f6812d1a.'
cn=$(att_dmg "$W/os.dmg" new) || die 'nu pot monta os.dmg nou.'
fi_ cryptex compara "$co" "$cn" "$W/family" 2>&1 | sed 's/^/  /'; rc=${PIPESTATUS[0]}
det_dmg "$cn"; det_dmg "$co"
[[ $rc == 0 ]] || die 'Cryptex-ul nou diferă de f6812d1a și în alt loc decât adaptorul.'
st=$(stat -f '%u:%g %Lp' "$cx/os.dmg"); OLDB=$(stat -f %z "$cx/os.dmg")
cfree() { diskutil apfs list "$C" | awk '/Capacity Not Allocated/{if(match($0,/[0-9]+ B/)) print substr($0,RSTART,RLENGTH-2); exit}'; }
free=$(cfree); log "  loc liber în containerul imaginii: $((free/1000000000)) GB + $((OLDB/1000000000)) GB ai perechii vechi (trebuie $((CXB/1000000000 + 1)) GB)"
(( free + OLDB > CXB + 1000000000 )) || die 'nu e loc în containerul imaginii pentru Cryptex-ul nou (nimic scris în Preboot).'
rm -f "$cx/os.clone.dmg" && : > "$cx/os.dmg" && sync || die 'pregătirea locului pentru os.dmg.'
for i in $(seq 1 30); do free=$(cfree); (( free > CXB + 1000000000 )) && break; sleep 2; done
log "  după eliberarea perechii vechi: $((free/1000000000)) GB liberi"
(( free > CXB + 1000000000 )) || die 'nu e loc în containerul imaginii pentru Cryptex (C2N-B e o copie: C2N-A rămâne neatinsă).'
log '  scriu os.dmg (~3-6 min)...'
cat "$W/os.dmg" > "$cx/os.dmg" || die 'scrierea os.dmg.'
cp -c "$cx/os.dmg" "$cx/os.clone.dmg" || die 'clona os.clone.dmg.'
chown "${st% *}" "$cx/os.dmg" "$cx/os.clone.dmg"; chmod "${st#* }" "$cx/os.dmg" "$cx/os.clone.dmg"; sync
[[ $(sha "$cx/os.dmg") == "$CXN" && $(sha "$cx/os.clone.dmg") == "$CXN" ]] || die 'verificarea perechii scrise.'
( cd "$cx" && for f in $(ls -A | grep -v -x -e os.dmg -e os.clone.dmg); do [[ -f $f ]] && echo "$(sha "$f")  $f" || echo "dir  $f"; done ) > "$R/cryptex1-alte-dupa.txt"
cmp -s "$R/cryptex1-alte-inainte.txt" "$R/cryptex1-alte-dupa.txt" || die 'alte fișiere din cryptex1/current s-au schimbat.'
log "  Cryptex C2N-B: os.dmg = os.clone.dmg = ${CXN:0:16} ($CXB B) ✓; celelalte intrări din cryptex1/current neschimbate ✓"
umnt "$pb"
diskutil apfs listSnapshots "$SYS" > "$R/snapshoturi-C2N-B.txt" 2>&1
hdiutil detach "$WHOLE" >/dev/null || die 'nu pot detașa copia.'; WHOLE=""
chmod 400 "$IMG"; log "imaginea C2N-B: $IMG ($(stat -f %z "$IMG") B, doar citire)"

# ---------------------------------------------------------------- 9 manifest
cat > "$N/GG-C2N-B-MANIFEST.txt" <<EOF
# GG-C2N-B manifest · CORE2 · $(date -u +%Y-%m-%dT%H:%M:%SZ) · iMac $(sw_vers -buildVersion)
baza: C2N-A ($SRC_IMG; snapshot $A_SNAP = E0 + root patch-ul OCLP Kepler)
snapshot C2N-B: $NEWUUID ($NEWNAME)
imagine: $IMG ($(stat -f %z "$IMG") B)
## usr/lib/hao (PATCH-008: directoare 755, dylib 755, date 644, root:wheel)
$K1N  libGGKeplerFramebuffer.dylib (K1n, GG-C2N-02, doar NVIDIA)
$LOW  libmetal-framebuffer.dylib (lowerer N, GG-C2N-02, fără encoder.m/MTLIGAccelDevice)
$ING  libGGMetalABIIngress.dylib (ingress N, GG-C2N-02: planificatorul clasic PATCH-006, fără gărzi per GPU)
$IDN  libhao_identity.dylib (din E0 0c8c395f, GG-C2N-FARA-INTEL: fără calea HD4000, UUID Intel, MTLIGAccelDevice, ramurile Intel)
$LIBHAO  libhao.dylib (E0, libhao Penryn)
$SWC  libhao_swift_compat.dylib (E0)
install.json, stub-identities, trusted-cdhashes: neschimbate din E0 (liste generate din programele Apple)
aot/, definitions/, if/: goale (if/: cele 9 unități MBP91 scoase, copiate în $R/scos-din-if)
## în afara usr/lib/hao
$DSS  usr/lib/dss_shim.dylib (PATCH-007: R13 13894225 + încărcarea ingress-ului în WindowServer)
$LEXEC  usr/libexec/hao (E0)
## Cryptex (Preboot $GROUP/cryptex1/current)
$CXN  os.dmg = os.clone.dmg ($CXB B): familia R7R4R1 cu adaptorul libGGMetalABI BAC8CC00 fără Intel (.07 $AD07N); restul identic cu f6812d1a
## Data (neschimbat din E0)
577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36  /Library/Application Support/hao/definitions/26B131-4.haodefs
9052a4818db58c50b4a8cfde9baa1975bc732836a3c1ad3c88d4d22ebd3107fb  /private/etc/fstab
## după primul login: doar ce lipsește, câte o reparație pe rând (decizia proprietar 18:24); USB 1.1 după imagine + login (18:43)
EOF
cp "$N/GG-C2N-B-MANIFEST.txt" "$R/"
log 'GG_C2N_03=PASS'
