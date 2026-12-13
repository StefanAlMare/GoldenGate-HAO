#!/bin/bash
# GG-C2N-01-IMAGINE-KEPLER R4 · CORE2 · doar pe iMac · rulează: sudo bash <acest fișier>
#
# Construcția nouă Golden Core 2, etapa A: root patch-ul OCLP pentru NVIDIA Kepler (ca OCLP pe Core 2 + Kepler)
# în locul root patch-ului de MacBook Pro 9,1 moștenit din Build E (etapa R7R3, 27 de operații).
# Pe o COPIE (clonă APFS) a imaginii E0 CORE2; GG-E0-CORE2.img rămâne neatinsă și este referința de revenire.
#   1. scoate tot ce a adus harta MacBook și nu este în harta Kepler (fără resturi):
#        Intel Ivy Bridge: HD4000 GL/MTL/VA, AppleIntelFramebufferCapri, AppleIntelHD4000Graphics, AppleIntelIVBVA -> scoase;
#        AppleIntelGraphicsShared.bundle (suprascris de setul Ivy Bridge) -> originalul Apple din donorul Tahoe 25G342,
#          adică exact ce are Tahoe pe P5Q cu OCLP;
#        Big Sur GVA (AppleGVA, AppleGVACore) și Big Sur OpenCL -> originalele Golden 26B131;
#   2. aplică harta C2N/install-map-p5q-kepler.json (Metal 3802 Common + Monterey OpenCL + Nvidia Kepler) cu motorul
#      de instalare OCLP folosit de Build E (aceleași fișiere PSP 2.0.9, verificate SHA-256);
#   3. reface DOAR colecția System, fără AppleIntelHD4000Graphics și AppleIntelFramebufferCapri, cu kmutil-ul Tahoe ca
#      în Build E R8; colecția Boot 867dfa5e (de care e legat EFI) rămâne octet cu octet aceeași, deci EFI nu se schimbă;
#   4. updatePreboot + bless --create-snapshot, apoi verifică snapshotul nou față de E0: nicio altă cale schimbată.
# Nu scrie pe niciun disc fizic, nu atinge P5Q, EFI, OCLP-ul instalat pe Tahoe sau PSP. Ultima linie: GG_C2N_01=PASS.
# Originalele Apple (sistemul Golden 26B131, donorul Tahoe 25G342, kmutil 25G342) se citesc doar, din magazinul
# hao-patcher de pe iMac; nu se folosește niciun binar MacBook.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash '"$0"; exit 1; }
UN=gg
G=/Users/gg/Desktop/Golden; N=$G/GG-CORE2/C2N; T=$N/tools; PY=/opt/local/bin/python3
SRC_IMG=$G/GG-CORE2/C2-06/E0/GG-E0-CORE2.img; SRC_SIZE=51539607552
E0_SNAP=00000000-0000-4000-8000-000000000001
GROUP=00000000-0000-4000-8000-000000000002; SYSNAME=GoldenGate-E-R6
IMG=$N/GG-C2N-A.img
MAP=$N/install-map-p5q-kepler.json; MAP_SHA=90b5ba27c901462c4cc46f1e9692a7542e0a37be1f97633c82cfcbafa897f4f5
HO=$G/GoldenGate-BuildE-R0/hardware-original; HO_SHA=42980d0e344bb0567a14973a385e8e429ec9fe1ea7e01e37939b8aa7c8f830e5
ART=$N/artifact-p5q-kepler
C2N_PY_SHA=b63a6b33d5437e6e44df396415af25422578374bdbc4c87dc8f4a482a923df91
KMB=$T/kmutil_builder.py; KMB_SHA=c2822fe24ce2907d2c7511ed41acc5b27122faf1ecc92adf15b77fd54958ce8d
ST=$G/hao-patcher-mbp91/store
GOLDEN_FS=$ST/artifacts/golden-gate-userspace-26B131-20261111-233e85a09887/payload/filesystem.dmg
GOLDEN_FS_SIZE=14289993728; GOLDEN_FS_SHA=6a7a7d1e4ddf03760b976527e9ede8585dc4c1357ce5127e9079445d274efbc1
DONOR=$ST/artifacts/minimal-extensions-25G342-26B131-r15; DONOR_MAN_SHA=052099cb216bd262d5a63572e05d08aff281d4ae261ba86857624b7775d829a4
KMUTIL=$ST/inputs/25G342/donor-inputs/tree/usr/bin/kmutil; KMUTIL_SHA=8117f0996bd735792bac41c5a4233e41d12562a7e81170e5ef81e93a352179f9
KCB=$ST/artifacts/tahoe-kc-builder-25G342-93a3b5bc/libKernelCollectionBuilder.dylib; KCB_SHA=a8653d9b46c5fb90bca8625565558406549f3097d171c566ccb23ff0ba3c69ef
BOOTKC_SHA=867dfa5e886570b70289801544e78e0fd2f0a94d57583acd86c337e1f3479e18
R8_SYSKC_SHA=4e547ef89754e765b7a26be74d4eac70329a33b93d78bd2088a5dd8a661cd894
KCDIR=System/Library/KernelCollections; B=/.darwin27-kc-build
IVB='AppleIntelHD4000GraphicsGLDriver.bundle AppleIntelHD4000GraphicsMTLDriver.bundle AppleIntelHD4000GraphicsVADriver.bundle AppleIntelFramebufferCapri.kext AppleIntelHD4000Graphics.kext AppleIntelIVBVA.bundle'
SHARED=System/Library/Extensions/AppleIntelGraphicsShared.bundle
GOLDEN_RESTORE='System/Library/PrivateFrameworks/AppleGVA.framework System/Library/PrivateFrameworks/AppleGVACore.framework System/Library/Frameworks/OpenCL.framework'
OCL=System/Library/Frameworks/OpenCL.framework
stamp=$(date +%Y%m%d-%H%M%S); R=$N/rapoarte/imagine-$stamp; mkdir -p "$R"
exec > >(tee -a "$R/log.txt") 2>&1
TM=$(mktemp -d /private/var/tmp/gg-c2n.XXXXXX)
ts() { date '+%H:%M:%S'; }
log() { echo "[$(ts)] $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
c2n() { "$PY" -I -B "$T/c2n.py" "$@"; }
WHOLE=""; GFDEV=""
cleanup() {
  [[ -n ${SM:-} && -d $SM$B ]] && rm -rf "${SM:?}$B"
  for m in "$TM"/m-*; do [[ -d $m ]] && { umount "$m" >/dev/null 2>&1; rmdir "$m" 2>/dev/null; }; done
  [[ -n $GFDEV ]] && hdiutil detach "$GFDEV" -force >/dev/null 2>&1
  [[ -n $WHOLE ]] && hdiutil detach "$WHOLE" -force >/dev/null 2>&1
  chown -R "$UN" "$N" 2>/dev/null; rm -rf "${TM:?}"
}
trap cleanup EXIT
die() { log "OPRIT: $*"; log 'GG_C2N_01=FAIL'; exit 1; }
mnt() {  # DEV NUME [opțiuni] -> calea
  local m="$TM/m-$2"; mkdir -p "$m"
  [[ -n $(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}') ]] && diskutil unmount "$1" >/dev/null 2>&1
  /sbin/mount_apfs -o "${3:-nobrowse}" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
mnt_snap() { local m="$TM/m-$3"; mkdir -p "$m"; /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || return 1; echo "$m"; }
umnt() { umount "$1" >/dev/null 2>&1 || diskutil unmount force "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
rootto() {  # VOL -> UUID|nume|RootTo
  local mp ours=0
  mp=$(diskutil info "$1" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
  if [[ -z $mp ]]; then diskutil mount readOnly -mountOptions nobrowse "$1" >/dev/null 2>&1 && ours=1; fi
  diskutil apfs listSnapshots -plist "$1" > "$TM/ls.plist" 2>/dev/null
  [[ $ours == 1 ]] && diskutil unmount "$1" >/dev/null 2>&1
  plutil -p "$TM/ls.plist" 2>/dev/null | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n)} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" n "|" (r==""?"false":r); r=""}'
}
meta_tree() { ( cd "$1" && find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | xargs -0 stat -f '%N|%HT|%z|%Mp%Lp|%u:%g|%Sf' 2>/dev/null | sed -E 's/compressed,?//; s/,$//' | sort ) > "$2"; }
oclp_sets() {  # R2: citit cu plistlib (plutil -convert json refuză <date>/<data>); fișier absent = „absent”
  "$PY" -I -c 'import plistlib,sys
try: d=plistlib.load(open(sys.argv[1],"rb"))
except FileNotFoundError: print("absent"); sys.exit(0)
print(", ".join(k for k,v in d.items() if isinstance(v,dict) and any(o in v for o in ("Overwrite System Volume","Merge System Volume"))))' "$1/System/Library/CoreServices/OpenCore-Legacy-Patcher.plist"; }
kc_sys() {  # SYSROOT -> construiește $SYSROOT$B/SystemKernelExtensions.kc lângă colecția Boot existentă (neschimbată)
  local s=$1
  rm -rf "${s:?}$B"; mkdir "$s$B" || return 1
  cp "$s/$KCDIR/BootKernelExtensions.kc" "$s$B/BootKernelExtensions.kc" || return 1
  "$TM/kc/kmutil" create -n sys -a x86_64 --allow-missing-kdk -R "$s" -k "$s/System/Library/Kernels/kernel" -V release \
    -B "$B/BootKernelExtensions.kc" -S "$B/SystemKernelExtensions.kc" $(sed 's/^/--elide-identifier /' "$s/$KCDIR/BootKernelExtensions.kc.elides") || return 1
  [[ -f $s$B/SystemKernelExtensions.kc ]] || return 1
  [[ $(sha "$s$B/BootKernelExtensions.kc") == "$BOOTKC_SHA" ]] || { log 'kmutil a modificat colecția Boot (nu trebuia)'; return 1; }
}

log "=== GG-C2N-01-IMAGINE-KEPLER R4 · CORE2 · $(sw_vers -productVersion) $(sw_vers -buildVersion) · raport: $R ==="
log "SIP iMac: $(csrutil status 2>/dev/null | head -1)"
# ---------------------------------------------------------------- 0 intrări
log '--- [0] intrări (toate verificate prin SHA-256) ---'
[[ -x $PY ]] || die "lipsește $PY"
[[ $(sha "$T/c2n.py") == "$C2N_PY_SHA" ]] || die 'tools/c2n.py diferă de versiunea scriptului.'
[[ $(sha "$KMB") == "$KMB_SHA" ]] || die 'tools/kmutil_builder.py diferă.'
[[ $(sha "$MAP") == "$MAP_SHA" ]] || die 'harta install-map-p5q-kepler.json diferă de cea din registru (90b5ba27).'
[[ $(sha "$HO/build.json") == "$HO_SHA" ]] || die 'build.json din hardware-original diferă.'
[[ $(sha "$DONOR/manifest.json") == "$DONOR_MAN_SHA" ]] || die 'manifestul donorului Tahoe diferă.'
[[ $(sha "$KMUTIL") == "$KMUTIL_SHA" ]] || die 'kmutil Tahoe 25G342 diferă.'
[[ $(sha "$KCB") == "$KCB_SHA" ]] || die 'libKernelCollectionBuilder Tahoe 25G342 diferă.'
[[ -f $SRC_IMG && $(stat -f %z "$SRC_IMG") == "$SRC_SIZE" ]] || die 'imaginea E0 CORE2 lipsește sau are altă mărime.'
hdiutil info | grep -qF "$SRC_IMG" && die 'imaginea E0 este atașată; detașeaz-o întâi.'
hdiutil info | grep -qF "$GOLDEN_FS" && die 'filesystem.dmg Golden este atașat; detașează-l întâi.'
[[ -f $GOLDEN_FS && $(stat -f %z "$GOLDEN_FS") == "$GOLDEN_FS_SIZE" ]] || die 'sistemul Golden 26B131 (filesystem.dmg) lipsește.'
log 'sistemul Golden 26B131 original: SHA-256 (o singură dată, 14,3 GB)...'
GFS=$(sha "$GOLDEN_FS"); echo "$GFS  filesystem.dmg" > "$R/golden-filesystem.sha256"
[[ $GFS == "$GOLDEN_FS_SHA" ]] && log 'filesystem.dmg = 6a7a7d1e (cel înregistrat la extragerea din IPSW 26B131) ✓' || die "filesystem.dmg = ${GFS:0:16}, nu 6a7a7d1e."
avail=$(df -k "$N" | awk 'NR==2{print $4}'); log "spațiu liber: $((avail/1048576)) GiB"; (( avail > 31457280 )) || die 'trebuie ≥ 30 GiB liberi pe iMac.'
log "intrări ✓ (hartă 90b5ba27, c2n.py ${C2N_PY_SHA:0:8}, kmutil 8117f099, builder a8653d9b, donor 052099cb, hardware-original 42980d0e)"

# ---------------------------------------------------------------- 1 artefactul OCLP Core 2
log '--- [1] artefactul OCLP Core 2 (doar fișierele hărții Kepler, din PSP 2.0.9) ---'
c2n artifact --ho "$HO" --map "$MAP" --out "$ART" 2>&1 | tee "$R/artefact.txt"; [[ ${PIPESTATUS[0]} == 0 ]] || die 'artefactul nu se potrivește cu sursa.'

# ---------------------------------------------------------------- 2 copia
log '--- [2] copia (clonă APFS a E0 CORE2) ---'
[[ -e $IMG ]] && { chflags nouchg "$IMG" 2>/dev/null; chmod 600 "$IMG"; rm -f "$IMG"; log 'copia dintr-o rulare anterioară: ștearsă (se reface din E0)'; }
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
[[ $(plutil -extract VolumeName raw -o - "$TM/s.plist") == "$SYSNAME" && $(plutil -extract APFSVolumeGroupID raw -o - "$TM/s.plist") == "$GROUP" ]] || die 'volumul System nu este cel din E0.'
OLD=$(rootto "$SYS" | awk -F'|' '$3=="true"'); OLDNAME=$(echo "$OLD" | cut -d'|' -f2); OLDUUID=$(echo "$OLD" | cut -d'|' -f1)
[[ $OLDUUID == "$E0_SNAP" ]] || die "snapshotul de pornire este ${OLDUUID:-niciunul}, nu cel E0 ($E0_SNAP)."
log "snapshotul de pornire E0: $OLDUUID ($OLDNAME) ✓"

# ---------------------------------------------------------------- 3 montări
log '--- [3] montări: System (scriere), Data, sistemul Golden original (doar citire) ---'
SM=$(mnt "$SYS" sys) || die 'nu pot monta volumul System.'
mount | grep -F " on $SM (" | grep -q read-only && { mount -uw "$SM" || die 'nu pot remonta System cu scriere.'; }
DM=$(mnt "$DATA" data) || die 'nu pot monta Data.'
mkdir -p "$TM/gf"
# filesystem.dmg este un container APFS brut (NXSB la început, fără GPT): îl atașez ca imagine brută, doar citire
gfa=$(hdiutil attach -imagekey diskimage-class=CRawDiskImage -readonly -nobrowse -noverify -noautoopen -mountroot "$TM/gf" "$GOLDEN_FS") || die 'nu pot atașa filesystem.dmg.'
GFDEV=$(echo "$gfa" | awk 'NR==1{sub("/dev/","",$1); print $1}')
GF=$(echo "$gfa" | awk -F'\t' -v P="$TM/gf" '{m=$NF; sub(/[ \t]+$/,"",m); if (index(m,P)==1) print m}' | tail -1)
[[ -n $GF && -f $GF/System/Library/CoreServices/SystemVersion.plist ]] || die 'sistemul Golden original nu s-a montat.'
GB=$(plutil -extract ProductBuildVersion raw -o - "$GF/System/Library/CoreServices/SystemVersion.plist")
[[ $GB == 26B131 ]] && log "sistemul Golden original: $GB (doar citire) ✓" || die "sistemul original este $GB, nu 26B131."

# ---------------------------------------------------------------- 4 starea E0 (înainte)
log '--- [4] starea E0, înainte ---'
log "root patch E0: $(oclp_sets "$SM")"
[[ $(sha "$SM/$KCDIR/BootKernelExtensions.kc") == "$BOOTKC_SHA" ]] && log 'colecția Boot = 867dfa5e (legată de EFI) ✓' || die 'colecția Boot din E0 nu este 867dfa5e.'
c2n members "$SM/$KCDIR/BootKernelExtensions.kc" | grep -vx com.apple.kernel > "$TM/elides"
cmp -s "$TM/elides" <(sort "$SM/$KCDIR/BootKernelExtensions.kc.elides") && log "lista elides = membrii colecției Boot fără kernel ($(grep -c . "$TM/elides")) ✓" || die 'BootKernelExtensions.kc.elides nu corespunde colecției Boot.'
SYSKC_E0=$(sha "$SM/$KCDIR/SystemKernelExtensions.kc"); c2n members "$SM/$KCDIR/SystemKernelExtensions.kc" > "$R/syskc-membri-E0.txt"
log "colecția System E0: ${SYSKC_E0:0:16} ($(grep -c . "$R/syskc-membri-E0.txt") membri; R8: ${R8_SYSKC_SHA:0:8}; $([[ $SYSKC_E0 == "$R8_SYSKC_SHA" ]] && echo identică || echo diferită))"
grep -E 'HD4000|Capri|GeForce|NVDA' "$R/syskc-membri-E0.txt" | sed 's/^/    E0: /'
log 'verificare model (informativ): conținutul E0 = original Golden + seturile hărții MacBook, în ordinea R7R3'
c2n check --root "$SM" --rel $OCL --from "$GF" $OCL --merge "$HO/payload/12.5/$OCL" --merge "$HO/payload/11.6/$OCL" \
  --merge "$HO/payload/12.0 Beta 6/$OCL/Versions/A=$OCL/Versions/A" > "$R/model-opencl-E0.txt" 2>&1 && log '  OpenCL E0 = Golden + 12.5 + 11.6 (Big Sur) + Kepler ✓' || log "  OpenCL E0: model diferit (vezi model-opencl-E0.txt; verificarea finală rămâne strictă)"
for f in AppleGVA AppleGVACore; do
  c2n check --root "$SM" --rel System/Library/PrivateFrameworks/$f.framework --from "$GF" System/Library/PrivateFrameworks/$f.framework \
    --merge "$HO/payload/11.7.10/System/Library/PrivateFrameworks/$f.framework" > "$R/model-$f-E0.txt" 2>&1 && log "  $f E0 = Golden + Big Sur 11.7.10 ✓" || log "  $f E0: model diferit (vezi model-$f-E0.txt)"
done
log 'kmutil Tahoe 25G342 (ca în Build E R8: builderul Tahoe încărcat lângă kmutil)...'
mkdir -p "$TM/kc"; cp "$KMUTIL" "$TM/kc/kmutil"; chmod 755 "$TM/kc/kmutil"
install -m 644 "$KCB" "$TM/kc/kcbuilder.dylib" && codesign -s - -f "$TM/kc/kcbuilder.dylib" >/dev/null 2>&1 || die 'builderul KC.'
"$PY" -I -B "$KMB" "$TM/kc/kmutil" @executable_path/kcbuilder.dylib && codesign -s - -f "$TM/kc/kmutil" >/dev/null 2>&1 || die 'kmutil nu a putut fi pregătit.'
log 'proba de reproducere (informativ): colecția System refăcută din arborele E0 neschimbat...'
if kc_sys "$SM" > "$R/kmutil-reproducere.log" 2>&1; then
  REP=$(sha "$SM$B/SystemKernelExtensions.kc")
  [[ $REP == "$SYSKC_E0" ]] && log '  reprodusă octet cu octet = E0 ✓ (procedura e cea din Build E)' || log "  reprodusă ${REP:0:16} ≠ E0 ${SYSKC_E0:0:16} (aceiași membri: $(c2n members "$SM$B/SystemKernelExtensions.kc" | cmp -s - "$R/syskc-membri-E0.txt" && echo da || echo NU))"
else tail -5 "$R/kmutil-reproducere.log"; die 'kmutil nu reface colecția System din arborele E0.'; fi
rm -rf "${SM:?}$B"

# ---------------------------------------------------------------- 5 scoaterea setului MacBook
log '--- [5] scoaterea setului MacBook (fără resturi) ---'
for b in $IVB; do
  "$PY" -I -c 'import json,sys; m=json.load(open(sys.argv[1])); p="System/Library/Extensions/"+sys.argv[2]; sys.exit(any(e["path"]==p for e in m["entries"]))' "$DONOR/manifest.json" "$b" \
    || die "$b este în donorul Apple Tahoe (nu îl scot)."
  if [[ -e $SM/System/Library/Extensions/$b ]]; then
    chflags -R nouchg,noschg,norestricted "$SM/System/Library/Extensions/$b" 2>/dev/null; rm -rf "${SM:?}/System/Library/Extensions/$b" || die "nu pot scoate $b"
    log "  scos: System/Library/Extensions/$b (Intel Ivy Bridge, din harta MacBook)"
  else log "  ATENȚIE: $b nu era în E0"; fi
done
c2n absent --sys "$SM" AppleIntelHD4000 AppleIntelFramebufferCapri AppleIntelIVBVA || die 'au rămas componente Intel Ivy Bridge.'
TREE=$DONOR/payload/extensions; [[ -d $TREE/$SHARED ]] || die 'donorul Tahoe nu are AppleIntelGraphicsShared.bundle.'
c2n donor --manifest "$DONOR/manifest.json" --tree "$TREE" --sys "$SM" --prefix $SHARED 2>&1 | tee -a "$R/restaurari.txt"; [[ ${PIPESTATUS[0]} == 0 ]] || die 'AppleIntelGraphicsShared nu s-a restaurat exact.'
for p in $GOLDEN_RESTORE; do
  c2n restore --src "$GF" --rel "$p" --sys "$SM" 2>&1 | tee -a "$R/restaurari.txt"; [[ ${PIPESTATUS[0]} == 0 ]] || die "$p nu s-a restaurat exact."
done

# ---------------------------------------------------------------- 6 harta Kepler
log '--- [6] root patch-ul OCLP Kepler (Metal 3802 Common + Monterey OpenCL + Nvidia Kepler) ---'
"$PY" -I -B "$ART/install-tools/apply" apply --artifact "$ART" --system-root "$SM" --data-root "$DM" --report "$R/apply.json" > "$R/apply.log" 2>&1 \
  || { tail -15 "$R/apply.log"; die 'aplicarea hărții a eșuat.'; }
log "  aplicat: $("$PY" -I -c 'import json,sys; r=json.load(open(sys.argv[1])); print(len(r["installed"]), "intrări; curățare:", r["cleanup"])' "$R/apply.json")"
c2n entries --sys "$SM" --artifact "$ART" 2>&1 | tee "$R/verificare-harta.txt"; [[ ${PIPESTATUS[0]} == 0 ]] || die 'fișierele hărții nu sunt exact cele din PSP.'
c2n check --root "$SM" --rel $OCL --from "$GF" $OCL --merge "$ART/payload/12.5/$OCL" --merge "$ART/payload/12.0 Beta 6/$OCL/Versions/A=$OCL/Versions/A" 2>&1 | tee "$R/verificare-opencl.txt"
[[ ${PIPESTATUS[0]} == 0 ]] && log '  OpenCL = Golden + Monterey 12.5 + Kepler, fără Big Sur 11.6 ✓' || die 'OpenCL nu este Golden + 12.5 + Kepler.'
for f in AppleGVA AppleGVACore; do
  c2n check --root "$SM" --rel System/Library/PrivateFrameworks/$f.framework --from "$GF" System/Library/PrivateFrameworks/$f.framework > "$R/verificare-$f.txt" 2>&1 \
    && log "  $f = original Golden 26B131 ✓" || die "$f nu este originalul Golden."
done
SETS=$(oclp_sets "$SM"); log "root patch nou: $SETS"
[[ $SETS == 'Metal 3802 Common, Monterey OpenCL, Nvidia Kepler' ]] || die 'înregistrarea OCLP nu are exact cele 3 seturi Kepler.'
c2n absent --sys "$SM" AppleIntelHD4000 AppleIntelFramebufferCapri AppleIntelIVBVA >/dev/null || die 'componente Intel Ivy Bridge după aplicare.'

# ---------------------------------------------------------------- 7 colecția System
log '--- [7] colecția System, fără kexturile Intel Ivy Bridge (colecția Boot rămâne 867dfa5e) ---'
kc_sys "$SM" > "$R/kmutil-final.log" 2>&1 || { tail -8 "$R/kmutil-final.log"; die 'kmutil nu a construit colecția System.'; }
c2n members "$SM$B/SystemKernelExtensions.kc" > "$R/syskc-membri-C2N.txt"
grep -vx -e com.apple.driver.AppleIntelHD4000Graphics -e com.apple.driver.AppleIntelFramebufferCapri "$R/syskc-membri-E0.txt" > "$TM/membri-asteptati"
diff "$TM/membri-asteptati" "$R/syskc-membri-C2N.txt" > "$R/syskc-membri-diferente.txt" && log "  membri: E0 fără AppleIntelHD4000Graphics și AppleIntelFramebufferCapri ($(grep -c . "$R/syskc-membri-C2N.txt")) ✓" \
  || { sed 's/^/    /' "$R/syskc-membri-diferente.txt" | head; die 'membrii colecției System nu sunt cei așteptați.'; }
for k in com.apple.GeForce com.apple.nvidia.driver.NVDAGK100Hal com.apple.nvidia.driver.NVDAResman com.apple.nvidia.NVDAStartup; do grep -qx "$k" "$R/syskc-membri-C2N.txt" || die "$k lipsește din colecția System."; done
log '  GeForce, NVDAGK100Hal, NVDAResman, NVDAStartup în colecția System ✓'
install -o root -g wheel -m 644 "$SM$B/SystemKernelExtensions.kc" "$SM/$KCDIR/SystemKernelExtensions.kc" || die 'instalarea colecției System.'
SYSKC_NEW=$(sha "$SM/$KCDIR/SystemKernelExtensions.kc"); rm -rf "${SM:?}$B"
[[ $(sha "$SM/$KCDIR/BootKernelExtensions.kc") == "$BOOTKC_SHA" ]] || die 'colecția Boot s-a schimbat.'
log "  colecția System nouă: ${SYSKC_NEW:0:16} · colecția Boot neschimbată 867dfa5e ✓ (EFI rămâne valabil)"
sync; umnt "$DM"; umnt "$SM"; SM=""

# ---------------------------------------------------------------- 8 updatePreboot + bless
log '--- [8] updatePreboot + bless --create-snapshot (metoda E0) ---'
diskutil mount -mountOptions nobrowse "$DATA" >/dev/null 2>&1
sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); [[ -n $sm ]] || { diskutil mount -mountOptions nobrowse "$SYS" >/dev/null 2>&1; sm=$(diskutil info "$SYS" | awk -F': *' '/Mount Point/{print $2}'); }
[[ -n $sm && -d $sm ]] || die 'nu pot monta System pentru bless.'
mount | grep -F " on $sm (" | grep -q read-only && mount -uw "$sm" 2>/dev/null
diskutil apfs updatePreboot "$SYS" > "$R/updatePreboot.log" 2>&1 || { tail -5 "$R/updatePreboot.log"; die 'updatePreboot a eșuat.'; }
bless --folder "$sm/System/Library/CoreServices" --bootefi --create-snapshot > "$R/bless.log" 2>&1 || { cat "$R/bless.log"; die 'bless a eșuat.'; }
NEW=$(rootto "$SYS" | awk -F'|' '$3=="true"'); NEWNAME=$(echo "$NEW" | cut -d'|' -f2); NEWUUID=$(echo "$NEW" | cut -d'|' -f1)
[[ -n $NEWNAME && $NEWUUID != "$OLDUUID" ]] || die 'snapshotul nou nu e RootTo.'
log "snapshot de pornire C2N-A: $NEWUUID ($NEWNAME) ✓"
diskutil unmount "$SYS" >/dev/null 2>&1; diskutil unmount "$DATA" >/dev/null 2>&1

# ---------------------------------------------------------------- 9 verificarea snapshotului
log '--- [9] verificare: snapshotul nou față de E0 ---'
ns=$(mnt_snap "$SYS" "$NEWNAME" new) || die 'nu pot monta snapshotul nou.'
os=$(mnt_snap "$SYS" "$OLDNAME" old) || die 'nu pot monta snapshotul E0.'
c2n entries --sys "$ns" --artifact "$ART" > "$R/snapshot-harta.txt" 2>&1 && log '  snapshot: fișierele hărții Kepler = PSP ✓' || die 'snapshotul nou nu are harta exactă.'
c2n absent --sys "$ns" AppleIntelHD4000 AppleIntelFramebufferCapri AppleIntelIVBVA >/dev/null && log '  snapshot: zero componente Intel Ivy Bridge ✓' || die 'snapshotul are componente Intel Ivy Bridge.'
[[ $(sha "$ns/$KCDIR/SystemKernelExtensions.kc") == "$SYSKC_NEW" && $(sha "$ns/$KCDIR/BootKernelExtensions.kc") == "$BOOTKC_SHA" ]] && log '  snapshot: colecția System nouă, colecția Boot 867dfa5e ✓' || die 'colecțiile din snapshot nu sunt cele construite.'
[[ $(oclp_sets "$ns") == 'Metal 3802 Common, Monterey OpenCL, Nvidia Kepler' ]] || die 'înregistrarea OCLP din snapshot.'
log '  inventar metadate (tot volumul System, ambele snapshoturi)...'
meta_tree "$os" "$TM/old.meta"; meta_tree "$ns" "$TM/new.meta"
diff "$TM/old.meta" "$TM/new.meta" | grep -E '^[<>]' | cut -c3- | cut -d'|' -f1 | sort -u > "$R/diferente-System-E0-C2N.txt"
ALLOW=(--allow $KCDIR/SystemKernelExtensions.kc --allow System/Library/CoreServices --allow $SHARED --allow $OCL
       --allow System/Library/PrivateFrameworks/AppleGVA.framework --allow System/Library/PrivateFrameworks/AppleGVACore.framework)
for b in $IVB; do ALLOW+=(--allow "System/Library/Extensions/$b"); done
gzip -c "$TM/old.meta" > "$R/meta-E0.txt.gz"; gzip -c "$TM/new.meta" > "$R/meta-C2N.txt.gz"
c2n outside --map "$MAP" --list "$R/diferente-System-E0-C2N.txt" "${ALLOW[@]}" --old "$TM/old.meta" --new "$TM/new.meta" > "$TM/other.txt" 2> "$R/directoare-parinte.txt"
while IFS= read -r x; do log "  $x"; done < "$R/directoare-parinte.txt"
log "  căi diferite față de E0: $(grep -c . "$R/diferente-System-E0-C2N.txt") (în afara schimbărilor de root patch: $(grep -c . "$TM/other.txt"))"
grep -q . "$TM/other.txt" && { grep . "$TM/other.txt" | head -20 | sed 's/^/    ALTELE: /'; die 'modificări în afara root patch-ului.'; }
log '  restul sistemului (Apple, HAO, Cryptex, kernel) neschimbat față de E0 ✓'
umnt "$ns"; umnt "$os"
pb=$(mnt "$PB" pb rdonly,nobrowse) || die 'Preboot.'
[[ $(sha "$pb/$GROUP/boot/$KCDIR/BootKernelExtensions.kc" 2>/dev/null) == "$BOOTKC_SHA" ]] && log '  Preboot: colecția Boot 867dfa5e ✓' || log '  ATENȚIE: Preboot nu are colecția Boot 867dfa5e la calea așteptată (vezi preboot-boot.txt)'
ls -R "$pb/$GROUP/boot" > "$R/preboot-boot.txt" 2>&1
umnt "$pb"
diskutil apfs listSnapshots "$SYS" > "$R/snapshoturi-C2N.txt"
hdiutil detach "$GFDEV" >/dev/null 2>&1; GFDEV=""
hdiutil detach "$WHOLE" >/dev/null || die 'nu pot detașa copia.'; WHOLE=""
chmod 400 "$IMG"; log "imaginea C2N-A: $IMG ($(stat -f %z "$IMG") B, doar citire)"

# ---------------------------------------------------------------- 10 manifest
cat > "$N/GG-C2N-A-MANIFEST.txt" <<EOF
# GG-C2N-A manifest · CORE2 · $(date -u +%Y-%m-%dT%H:%M:%SZ) · iMac $(sw_vers -buildVersion)
baza: E0 CORE2 ($SRC_IMG; snapshot $E0_SNAP)
root patch: OCLP Kepler (Metal 3802 Common + Monterey OpenCL + Nvidia Kepler) din PSP 2.0.9 (daf61d26), hartă $MAP_SHA
artefact: $ART (build.json $(sha "$ART/build.json"))
scoase (harta MacBook): $IVB
restaurate: $SHARED (donor Tahoe 25G342), $GOLDEN_RESTORE (Golden 26B131, filesystem.dmg $GOLDEN_FS_SHA)
colecția Boot: $BOOTKC_SHA (neschimbată; EFI neschimbat)
colecția System: E0 $SYSKC_E0 -> C2N-A $SYSKC_NEW (fără AppleIntelHD4000Graphics, AppleIntelFramebufferCapri)
snapshot E0: $OLDUUID ($OLDNAME) · snapshot C2N-A: $NEWUUID ($NEWNAME)
imagine: $IMG ($(stat -f %z "$IMG") B)
straturile HAO: încă cele din E0 (etapa B le înlocuiește cu variantele doar NVIDIA)
EOF
cp "$N/GG-C2N-A-MANIFEST.txt" "$R/"
log 'GG_C2N_01=PASS'
