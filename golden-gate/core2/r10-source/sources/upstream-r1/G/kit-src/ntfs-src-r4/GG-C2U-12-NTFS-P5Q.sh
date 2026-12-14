#!/bin/bash
# GG-C2U-12-NTFS-P5Q R4 · CORE2 · GG-C2-ISS-089 · rulat pe P5Q pornit în Golden, ca root, în fundal (prin GG-C2U-12-NTFS-IMAC.sh R4).
# NTFS read-write pe Golden C2N-B, doar pe volumul Data, cu ntfs-3g din MacPorts (cererea lui gg-user, 14.12 03:33):
#   0. cere macFUSE 5.5.0 instalat de gg-user din pachetul oficial și toolchain-ul nativ Penryn al firului MacPorts
#      (~/Developer/GG-C2-TC, pasul GG-C2X-02 toolchain), folosit doar prin căi explicite;
#   1. curăță resturile încercării R1 (03:22): construcția MacPorts eșuată a portului macfuse și chitanța goală;
#   2. port install ntfs-3g. Dependența fuse a portului (path:lib/pkgconfig/fuse.pc:macfuse) o acoperă macFUSE-ul lui gg-user,
#      prin legătura /opt/local/lib/pkgconfig/fuse.pc -> /usr/local/lib/pkgconfig/fuse.pc, deci portul macfuse nu se construiește.
#      Compilarea (ntfs-3g și dependențele care n-au arhivă) folosește clang, make, ar și ld din toolchain-ul nativ, prin opțiuni
#      MacPorts date doar acestei comenzi (PORTSRC temporar: binpath, macportsuser root, revupgrade_autorun no);
#      macports.conf rămâne neatins. ntfs-3g se leagă de /usr/local/lib/libfuse.2.dylib al macFUSE oficial;
#   3. garda NTFS: /Library/Filesystems/ggntfs.fs + gg-ntfsd r3 (LaunchDaemon com.goldengate.ntfsd), care montează read-write
#      orice NTFS prin /opt/local/bin/ntfs-3g (partiția Windows, USB, imagini). Aceleași fișiere ca R1 (sursele primului Golden);
#   4. scoate rândul vechi din fstab care ținea partiția Windows ro,noauto (fstab 9052a481, singurul rând; copia rămâne în chitanță).
# Nu atinge System, Preboot, EFI, Tahoe, macFUSE (e al lui gg-user), toolchain-ul sau porturile firului MacPorts.
# Un fișier țintă care există deja cu alt conținut oprește totul înainte de orice scriere (se întreabă gg-user).
# Moduri: --instalare · --verificare (doar citire) · --revert (fstab la loc, scoate garda, porturile instalate de kit și legătura fuse.pc).
set -u -o pipefail
R=${GG_SIM_ROOT:-}
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=${1:---instalare}; case $MODE in --verificare|--instalare|--revert) ;; *) echo "mod necunoscut: $MODE"; exit 2;; esac
[[ $EUID == 0 || -n ${GG_SIM:-} ]] || { echo 'rulează cu sudo'; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); MN=$(echo "${MODE#--}" | tr a-z A-Z); RUNID="$(date +%Y%m%d-%H%M%S)-$$"
DB=$R/private/var/db/gg-c2u12; LOCK=$DB/ruleaza; CH=$DB/chitanta
log(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ log "OPRIT: $*"; log "GG_C2U_12_$MN=FAIL · execuție $RUNID"; exit 1; }
pass(){ log "GG_C2U_12_$MN=PASS · execuție $RUNID"; exit 0; }
sha(){ [[ -f $1 && ! -L $1 ]] && shasum -a 256 "$1" | awk '{print $1}' || { [[ -e $1 || -L $1 ]] && echo altceva || echo lipsa; }; }
PORT=$R/opt/local/bin/port; N3G=$R/opt/local/bin/ntfs-3g; MLOGS=$R/opt/local/var/macports/logs
MFS=$R/Library/Filesystems/macfuse.fs; LIBFUSE=$R/usr/local/lib/libfuse.2.dylib; MFPC=/usr/local/lib/pkgconfig/fuse.pc
PCD=$R/opt/local/lib/pkgconfig; FPC=$PCD/fuse.pc
if [[ -n ${GG_SIM_TC:-} ]]; then TC=$GG_SIM_TC; else
  U=${SUDO_USER:-gg-user}; UH=$(dscl . -read "/Users/$U" NFSHomeDirectory 2>/dev/null | awk '{print $2}'); TC=${UH:-/Users/$U}/Developer/GG-C2-TC/CommandLineTools; fi
FSB=$R/Library/Filesystems/ggntfs.fs; GDIR="$R/Library/Application Support/GoldenGate"; BIN="$GDIR/gg-ntfsd"
PL=$R/Library/LaunchDaemons/com.goldengate.ntfsd.plist; LBL=com.goldengate.ntfsd; GBK=$R/private/var/db/gg-ntfs-guard-r3
FSTAB=$R/private/etc/fstab; H_FSTAB=9052a4818db58c50b4a8cfde9baa1975bc732836a3c1ad3c88d4d22ebd3107fb
GUARD=${GG_SIM_GUARD:-/tmp/gg-ntfs-guard/gg-ntfs-guard.sh}; IN=$(dirname "$GUARD")
H_NTFSD=a0d55f49f18ac6ce65273b98d9ef65f48bd7c6d1b2a2c9c199eacb5b90acaaf0
H_UTIL=f685b3945e88b5769a8f93127d6cde5f96d02a1f809b57e7bc0fedea783e4361
H_GUARD=8a96b0be4015a2d6d4be814cd604c6172893aaf709afbe161877b62a03a608c4
cleanup(){ local rc=$?; [[ ${OWNLOCK:-0} == 1 ]] && rmdir "$LOCK" 2>/dev/null; [[ -n ${W:-} ]] && rm -rf "$W"
  [[ -z ${GG_SIM_GUARD:-} && ${MKIN:-0} == 1 ]] && rm -rf "$IN"; exit $rc; }
trap cleanup EXIT
installed(){ "$PORT" -q installed "$1" 2>/dev/null | grep -q '(active)'; }
anyver(){ "$PORT" -q installed "$1" 2>/dev/null | grep -q '@'; }
names(){ "$PORT" -q installed 2>/dev/null | awk '{print $1}' | sort -u; }
running(){ launchctl print system/$LBL 2>/dev/null | grep -q 'state = running'; }
to(){ perl -e '$t=shift; $p=fork; if(!$p){setpgrp(0,0); exec @ARGV} $SIG{ALRM}=sub{kill -9,$p; exit 124}; alarm $t; waitpid $p,0; exit($?>>8)' "$@"; }
fpc_ours(){ [[ -L $FPC && $(readlink "$FPC") == "$MFPC" ]]; }
stare(){
  log "  macFUSE: $(plutil -extract CFBundleShortVersionString raw "$MFS/Contents/Info.plist" 2>/dev/null || echo LIPSĂ) · libfuse.2: $([[ -f $LIBFUSE ]] && echo prezent || echo LIPSĂ) · macfuse.kext încărcat: $(kmutil showloaded --list-only 2>/dev/null | grep -c macfuse)"
  if [[ -x $PORT ]]; then for p in ntfs-3g macfuse; do log "  port $p: $("$PORT" -q installed "$p" 2>/dev/null | awk '/active/{print $2; exit}' | grep . || echo neinstalat)"; done; fi
  log "  ntfs-3g: $([[ -x $N3G ]] && echo prezent || echo LIPSĂ) · fuse.pc: $(fpc_ours && echo "legătură spre $MFPC" || { [[ -e $FPC || -L $FPC ]] && echo altceva || echo lipsă; })"
  log "  ggntfs.fs util: $(sha "$FSB/Contents/Resources/ggntfs.util" | cut -c1-16) · gg-ntfsd: $(sha "$BIN" | cut -c1-16) · daemon: $(running && echo rulează || echo oprit)"
  log "  fstab: $(sha "$FSTAB" | cut -c1-16)$([[ -f $CH.fstab ]] && echo ' (rândul vechi Windows ro,noauto scos de kit)')"
  mount | grep -i macfuse | sed 's/^/[montat] /'
}

log "=== GG-C2U-12-NTFS-P5Q R4 · $MODE · execuție $RUNID · kit $HERE"
log '=== 0. verificări (nicio scriere)'
[[ -f $HERE/KIT.sha256 ]] && ( cd "$HERE" && shasum -a 256 -c KIT.sha256 ) >/dev/null 2>&1 || die 'fișierele kitului nu corespund cu KIT.sha256.'
[[ $(sha "$HERE/gg-ntfsd") == "$H_NTFSD" && $(sha "$HERE/ggntfs.util") == "$H_UTIL" && $(sha "$HERE/gg-ntfs-guard.sh") == "$H_GUARD" ]] || die 'kitul: gg-ntfsd, ggntfs.util sau gg-ntfs-guard.sh nu sunt fișierele gărzii pentru ntfs-3g din MacPorts.'
B=$(sw_vers -buildVersion); [[ $B == 26B131 ]] || die "P5Q rulează build $B; kitul rulează doar în Golden 26B131."
mkdir -p "$DB" && chmod 700 "$DB" || die "nu pot crea $DB."
mkdir "$LOCK" 2>/dev/null && OWNLOCK=1 || die "o altă execuție GG-C2U-12 rulează deja ($LOCK)."
ours_or_absent(){ local s; s=$(sha "$1"); [[ $s == lipsa || $s == "$2" ]]; }
if [[ $MODE != --verificare ]]; then
  ours_or_absent "$BIN" "$H_NTFSD" || die "$BIN există cu alt conținut: întreabă-l pe gg-user înainte."
  ours_or_absent "$FSB/Contents/Resources/ggntfs.util" "$H_UTIL" || die "$FSB există cu alt conținut: întreabă-l pe gg-user înainte."
  [[ -e $FSB && ! -f $FSB/Contents/Resources/ggntfs.util ]] && die "$FSB există, dar nu are ggntfs.util: întreabă-l pe gg-user înainte."
  if [[ -e $PL ]] && ! grep -q "<string>/Library/Application Support/GoldenGate/gg-ntfsd</string>" "$PL"; then die "$PL există și nu pornește gg-ntfsd: întreabă-l pe gg-user înainte."; fi
  fs=$(sha "$FSTAB"); [[ $fs == lipsa || $fs == "$H_FSTAB" ]] || die "fstab are alt conținut decât rândul vechi Windows (${fs:0:16}): întreabă-l pe gg-user înainte."
  [[ -e $FPC || -L $FPC ]] && ! fpc_ours && die "/opt/local/lib/pkgconfig/fuse.pc există și nu e legătura spre macFUSE-ul lui gg-user: întreabă-l pe gg-user înainte."
fi
if [[ $MODE == --instalare ]]; then
  [[ -x $PORT ]] || die 'MacPorts lipsește (/opt/local/bin/port): întâi GG-C2X-01 de la firul MacPorts.'
  [[ -d $MFS && ! -L $MFS && -f $LIBFUSE && -x $MFS/Contents/Resources/mount_macfuse && -f $R$MFPC && -f $R/usr/local/include/fuse/fuse.h ]] \
    || die 'macFUSE lipsește sau e incomplet (macfuse.fs, libfuse.2.dylib, fuse.pc, include/fuse): instalează macFUSE 5.5.0 din pachetul oficial, apoi rulezi din nou comanda.'
  v=$(plutil -extract CFBundleShortVersionString raw "$MFS/Contents/Info.plist" 2>/dev/null)
  [[ $v == 5.5.0 ]] || die "macFUSE instalat are versiunea ${v:-necunoscută}; kextul din EFI e 5.5.0: întreabă-l pe gg-user înainte."
  if ! { [[ -x $N3G ]] && installed ntfs-3g; }; then
    for t in clang clang++ make ar ranlib ld; do [[ -x $TC/usr/bin/$t ]] || die "toolchain-ul nativ lipsește ($TC/usr/bin/$t): întâi pasul toolchain de la firul MacPorts (GG-C2X-02 toolchain), apoi rulezi din nou comanda."; done
    [[ -d $TC/SDKs/MacOSX.sdk ]] || die "toolchain-ul nativ nu are SDK ($TC/SDKs/MacOSX.sdk): întâi pasul toolchain de la firul MacPorts."
    cv=$(to 60 "$TC/usr/bin/clang" --version 2>&1 | grep -v '^dyld' | head -1); [[ $cv == *clang* ]] || die "clang-ul nativ nu pornește pe Q9300 (${cv:-fără ieșire})."
    log "toolchain nativ: $cv ($TC)"
  fi
fi
log "verificări PASS (build $B, kit verificat)"

case $MODE in
--verificare) stare; pass;;

--instalare)
  log '=== 1. resturile încercării R1 (MacPorts, 03:22)'
  if [[ -s $CH.porturi ]]; then
    for p in ntfs-3g macfuse ossp-uuid pkgconfig; do grep -qx "$p" "$CH.porturi" || continue
      "$PORT" -N uninstall "$p" 2>&1 | sed 's/^/[port] /'; log "port $p (instalat de R1) dezinstalat"; done
  fi
  rm -f "$CH.porturi" "$DB/porturi-inainte"
  if ls -d "$R"/opt/local/var/macports/build/*macfuse* >/dev/null 2>&1 || ls -d "$R"/opt/local/var/macports/distfiles/macfuse >/dev/null 2>&1; then
    "$PORT" -N clean --all macfuse 2>&1 | sed 's/^/[port] /'
    ls -d "$R"/opt/local/var/macports/build/*macfuse* >/dev/null 2>&1 && die 'construcția macfuse rămasă de la R1 nu s-a putut curăța (port clean).'
    log 'construcția eșuată macfuse de la R1 curățată (port clean --all macfuse: build, distfile, jurnal)'
  else log 'nicio construcție MacPorts rămasă de la R1'; fi

  log '=== 2. ntfs-3g din MacPorts (macFUSE-ul lui gg-user, toolchain nativ)'
  if [[ -x $N3G ]] && installed ntfs-3g; then log "ntfs-3g e deja instalat ($("$PORT" -q installed ntfs-3g | awk '/active/{print $2; exit}')); nu reinstalez"
  else
    if ! fpc_ours; then
      if [[ ! -d $PCD ]]; then echo opt/local/lib/pkgconfig >> "$CH.dosare"; chmod 600 "$CH.dosare"; mkdir -p "$PCD" && chmod 755 "$PCD" || die 'nu pot crea /opt/local/lib/pkgconfig.'; fi
      echo "$MFPC" > "$CH.fusepc"; chmod 600 "$CH.fusepc"
      ln -s "$MFPC" "$FPC" && fpc_ours || die 'legătura /opt/local/lib/pkgconfig/fuse.pc.'
    fi
    log "dependența fuse a portului = macFUSE-ul lui gg-user: /opt/local/lib/pkgconfig/fuse.pc -> $MFPC (portul macfuse nu se construiește)"
    names > "$DB/porturi-r4-inainte"
    W=$DB/mp-$RUNID; mkdir -p "$W" && chmod 700 "$W" || die "nu pot crea $W."
    printf 'binpath %s\nmacportsuser root\nrevupgrade_autorun no\n' "/opt/local/bin:/opt/local/sbin:$TC/usr/bin:/bin:/sbin:/usr/bin:/usr/sbin" > "$W/macports.conf"
    OVR=("configure.cc=$TC/usr/bin/clang" "configure.cxx=$TC/usr/bin/clang++" "configure.objc=$TC/usr/bin/clang" "configure.objcxx=$TC/usr/bin/clang++"
         "configure.cpp=$TC/usr/bin/clang -E" "configure.sdkroot=$TC/SDKs/MacOSX.sdk" "build.cmd=$TC/usr/bin/make")
    log 'port -N install ntfs-3g cu toolchain-ul nativ (descarcă și compilează; pe Q9300 durează 10–30 de minute)'
    PORTSRC=$W/macports.conf "$PORT" -N install ntfs-3g "${OVR[@]}" 2>&1 | grep --line-buffered -v '^dyld\[' | sed 's/^/[port] /'; prc=${PIPESTATUS[0]}
    names | comm -13 "$DB/porturi-r4-inainte" - | while read -r p; do grep -qx "$p" "$CH.porturi-r4" 2>/dev/null || echo "$p" >> "$CH.porturi-r4"; done
    [[ -f $CH.porturi-r4 ]] && chmod 600 "$CH.porturi-r4"
    if [[ $prc != 0 || ! -x $N3G ]] || ! installed ntfs-3g; then
      find "$MLOGS" -name main.log -newer "$W/macports.conf" 2>/dev/null | head -2 | while read -r f; do log "jurnal MacPorts $f (ultimele 40 de rânduri):"; tail -40 "$f" | sed 's/^/[main.log] /'; done
      die "port install ntfs-3g a eșuat (rc=$prc); porturile instalate până acum sunt în $CH.porturi-r4 (revenire: subcomanda revenire)."
    fi
    rm -rf "$W"; W=""; rm -f "$DB/porturi-r4-inainte"
    while read -r p; do "$PORT" -N -q clean --dist "$p" >/dev/null 2>&1; done < "$CH.porturi-r4"
    log "ntfs-3g instalat din MacPorts; porturi noi: $(tr '\n' ' ' < "$CH.porturi-r4") (distfiles curățate)"
  fi
  nv=$(to 30 "$N3G" --version 2>&1 | grep -v '^dyld' | head -1)
  [[ $nv == *ntfs-3g* ]] || die "ntfs-3g din MacPorts nu pornește (${nv:-fără ieșire})."
  grep -q /usr/local/lib/libfuse.2.dylib "$N3G" || die 'ntfs-3g nu e legat de libfuse-ul macFUSE (/usr/local/lib/libfuse.2.dylib).'
  log "ntfs-3g pornește: $nv · legat de /usr/local/lib/libfuse.2.dylib (macFUSE-ul lui gg-user)"

  log '=== 3. garda NTFS (ggntfs.fs) și gg-ntfsd r3'
  if [[ -z ${GG_SIM_GUARD:-} ]]; then MKIN=1; rm -rf "$IN" && mkdir -p "$IN" && cp "$HERE/gg-ntfsd" "$HERE/ggntfs.util" "$HERE/gg-ntfs-guard.sh" "$IN/" || die "pregătirea $IN."; fi
  echo "garda $(date '+%F %T')" >> "$CH.garda"
  /bin/bash "$GUARD" --instaleaza --local 2>&1 | tee "$DB/garda-$RUNID.txt" | sed 's/^/[gardă] /'
  grep -q 'REZULTAT PASS=[0-9]* FAIL=0' "$DB/garda-$RUNID.txt" || die "garda NTFS nu a trecut (raport $DB/garda-$RUNID.txt; revenire: subcomanda revenire)."
  [[ $(sha "$BIN") == "$H_NTFSD" && $(sha "$FSB/Contents/Resources/ggntfs.util") == "$H_UTIL" ]] || die 'după instalare gg-ntfsd sau ggntfs.fs nu au octeții kitului.'
  running || die 'com.goldengate.ntfsd nu rulează după instalare.'

  log '=== 4. rândul vechi din fstab (Windows ro,noauto)'
  if [[ $(sha "$FSTAB") == "$H_FSTAB" ]]; then
    cp -p "$FSTAB" "$CH.fstab" && chmod 600 "$CH.fstab" && [[ $(sha "$CH.fstab") == "$H_FSTAB" ]] || die 'copia fstab în chitanță.'
    rm -f "$FSTAB" || die 'scoaterea fstab.'
    log 'fstab scos (era doar rândul Windows ro,noauto); copia e în chitanță'
  else log 'fstab nu există (deja scos); nimic de făcut'; fi
  log '=== 5. stare'
  sleep "${GG_SIM_SLEEP:-20}"; stare
  pass;;

--revert)
  log '=== 1. rândul fstab (întâi, ca partiția Windows să rămână protejată cât lipsește garda)'
  if [[ -f $CH.fstab ]]; then
    [[ $(sha "$CH.fstab") == "$H_FSTAB" ]] || die 'copia fstab din chitanță nu are octeții așteptați.'
    if [[ $(sha "$FSTAB") == lipsa ]]; then
      cp "$CH.fstab" "$FSTAB.ggu12" && chown 0:0 "$FSTAB.ggu12" && chmod 644 "$FSTAB.ggu12" && mv "$FSTAB.ggu12" "$FSTAB" || die 'readucerea fstab.'
    fi
    log 'fstab readus (rândul Windows ro,noauto)'
  fi
  log '=== 2. garda NTFS și gg-ntfsd'
  mount | awk '/\(macfuse/ {print $1}' | while read -r d; do [[ $d == /dev/disk* ]] || continue; diskutil unmount "$d" >/dev/null 2>&1 || umount "$d"; log "demontat $d"; done
  launchctl bootout system/$LBL 2>/dev/null; sleep "${GG_SIM_SLEEP0:-1}"
  rm -f "$PL" "$BIN" && rm -rf "$FSB" && touch "$R/Library/Filesystems" || die 'scoaterea fișierelor gărzii.'
  rmdir "$GDIR" 2>/dev/null
  rm -rf "$GBK"; rm -f "$CH.garda" "$DB"/garda-*.txt "$CH.fstab"
  log 'garda NTFS, gg-ntfsd și LaunchDaemon-ul scoase'
  log '=== 3. porturile instalate de kit și legătura fuse.pc'
  if [[ -s $CH.porturi-r4 && -x $PORT ]]; then
    L=$( { grep -x ntfs-3g "$CH.porturi-r4"; grep -vx ntfs-3g "$CH.porturi-r4"; } | tr '\n' ' ')
    for i in 1 2 3 4 5; do rest=""
      for p in $L; do anyver "$p" || continue
        "$PORT" -N uninstall "$p" 2>&1 | sed 's/^/[port] /'; anyver "$p" && rest+="$p " || log "port $p dezinstalat"; done
      [[ -z $rest ]] && break; L=$rest; done
    [[ -z $rest ]] || die "porturi instalate de kit care nu s-au putut dezinstala: $rest"
  else log 'kitul nu a instalat porturi; nu dezinstalez nimic'; fi
  rm -f "$CH.porturi-r4" "$DB/porturi-r4-inainte"
  if [[ -f $CH.fusepc ]]; then fpc_ours && rm -f "$FPC" && log 'legătura /opt/local/lib/pkgconfig/fuse.pc scoasă'; rm -f "$CH.fusepc"; fi
  if [[ -f $CH.dosare ]]; then grep -qx opt/local/lib/pkgconfig "$CH.dosare" && rmdir "$PCD" 2>/dev/null && log 'dosarul /opt/local/lib/pkgconfig (creat de kit) scos'; rm -f "$CH.dosare"; fi
  rm -f "$CH.porturi" "$DB/porturi-inainte"; rm -rf "$DB"/mp-*
  stare
  OWNLOCK=0; rmdir "$LOCK"; rmdir "$DB" 2>/dev/null
  pass;;
esac
