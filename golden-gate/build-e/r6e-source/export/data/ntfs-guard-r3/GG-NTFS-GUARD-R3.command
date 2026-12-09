#!/bin/bash
# GG-NTFS-GUARD-R3 · reparația sistemică GG-DATA-NTFS-DA-GUARD r1 (GG-ISS-037, canonic GG-ISSUE-34): garda Disk Arbitration
# pentru ORICE volum NTFS, inclusiv discurile conectate ulterior (USB, SATA, M.2, imagini disc), fără FSKit/lifs.
# Rulezi pe iMac. Doar Data pe MacBook; fără fișiere Apple, fără EFI, fără Cryptex, fără OCLP/PSP, fără /etc/fstab.
#
# Două straturi, independente unul de altul:
#  1. /Library/Filesystems/ggntfs.fs (NOU): pachet clasic de sistem de fișiere pe care diskarbitrationd îl citește singur
#     (DiskArbitration-535 DASupport.m: /Library/Filesystems, ordonat după FSProbeOrder). Utilitarul lui recunoaște NTFS
#     după sectorul de boot ÎNAINTEA modulului FSKit ntfs (DAProbe.c: FSKit se întreabă doar dacă niciun pachet clasic nu
#     recunoaște volumul), cu autodiskmount=false. Deci DA nu mai ajunge la FSKit/lifs pentru NTFS, de la prima sondare
#     după pornire, chiar dacă gg-ntfsd nu rulează încă. mount_ggntfs refuză imediat (DA nu așteaptă niciodată).
#  2. gg-ntfsd r3 (înlocuiește r2 7318a9a4…): același daemon (montează prin ntfs-3g, refuză montarea DA), plus:
#     tipul DA ggntfs/ntfs, citire aliniată la blocul discului (USB 4Kn), NTFS pe disc întreg, Windows Recovery refuzat.
#
# Moduri:  --test           compilează, selftest și sondare doar-citire pe MacBook; nu instalează nimic
#          --instaleaza     copie de rezervă + instalare (fără repornire; DA reîncarcă singur lista de pachete).
#                           Volumele NTFS montate (BOOTCAMP) se demontează curat și se remontează singure: închide fișierele de pe ele.
#          --verifica       stare + probă reală pe imagini disc temporare NTFS (GPT și disc întreg), apoi le scoate
#          --dezinstaleaza  scoate ggntfs.fs și readuce gg-ntfsd din copia de rezervă (rollback)
# Argument opțional 2: user@gazdă (implicit: MacBook-ul găsit prin GG-RETEA/gg-macbook.sh)
MOD="${1:---test}"
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC_FILES="gg-ntfsd.c ggntfs_core.h ggntfs_util.c"

if [ "${2:-}" != "--local" ]; then
  . "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }
  gg_mb_gaseste "${2:-}" || exit 1
  SSH=(ssh -o ConnectTimeout=20 "${GG_MB_SSHID[@]}"); SCP=(scp -q "${GG_MB_SSHID[@]}")
  mkdir -p "$HERE/rapoarte"; OUT="$HERE/rapoarte/NTFS-GUARD-R3${MOD}-$(date +%Y%m%d-%H%M%S).txt"
  B=$(mktemp -d /tmp/gg-ntfs-guard.XXXX) || exit 1
  if [ "$MOD" = "--test" ] || [ "$MOD" = "--instaleaza" ]; then
    for f in $SRC_FILES; do [ -f "$HERE/$f" ] || { echo "STOP: lipsește $HERE/$f"; exit 1; }; cp "$HERE/$f" "$B/"; done
    CF=(-O2 -Wall -arch x86_64 -mmacosx-version-min=12.0)
    xcrun clang "${CF[@]}" -framework DiskArbitration -framework CoreFoundation -o "$B/gg-ntfsd" "$B/gg-ntfsd.c" \
      && xcrun clang "${CF[@]}" -o "$B/ggntfs.util" "$B/ggntfs_util.c" || { echo "COMPILARE EȘUATĂ"; exit 1; }
    codesign -s - -f "$B/gg-ntfsd" "$B/ggntfs.util" || exit 1
    ( cd "$HERE" && shasum -a 256 $SRC_FILES GG-NTFS-GUARD-R3.command ) | sed 's/^/sursă /'
    ( cd "$B" && shasum -a 256 gg-ntfsd ggntfs.util ) | sed 's/^/binar /'
  fi
  cp "$0" "$B/gg-ntfs-guard.sh"
  "${SSH[@]}" "$GG_MB_TINTA" 'rm -rf /tmp/gg-ntfs-guard && mkdir -p /tmp/gg-ntfs-guard' || { echo "SSH eșuat"; exit 1; }
  "${SCP[@]}" "$B"/gg-ntfs-guard.sh $( [ -f "$B/gg-ntfsd" ] && echo "$B/gg-ntfsd $B/ggntfs.util" ) "$GG_MB_TINTA:/tmp/gg-ntfs-guard/" || { echo "scp eșuat"; exit 1; }
  rm -rf "$B"
  "${SSH[@]}" -t "$GG_MB_TINTA" "sudo /bin/bash /tmp/gg-ntfs-guard/gg-ntfs-guard.sh $MOD --local; sudo rm -rf /tmp/gg-ntfs-guard" 2>&1 | tee "$OUT"
  echo "Raport: $OUT"
  exit 0
fi

# ───────────────────────── pe MacBook, ca root ─────────────────────────
[ "$(id -u)" = 0 ] || { echo "trebuie root"; exit 1; }
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -c1-16; }
PASS=0; FAIL=0; INFO=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }
inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }
IN=/tmp/gg-ntfs-guard
DIR="/Library/Application Support/GoldenGate"; BIN="$DIR/gg-ntfsd"
PL=/Library/LaunchDaemons/com.goldengate.ntfsd.plist; LBL=com.goldengate.ntfsd; LOG=/private/var/log/goldengate-ntfsd.log
FSB=/Library/Filesystems/ggntfs.fs; APPLE_NTFS=/System/Library/Filesystems/ntfs.fs/Contents/Info.plist
BK=/private/var/db/gg-ntfs-guard-r3
APPLE_NTFS_SHA=3abb8a56538c6058

ntfs_vols(){ # toate volumele NTFS (partiții și discuri întregi), după semnătură, prin utilitarul nostru (doar citire)
  local u="$1"; for d in /dev/disk[0-9]*; do n=${d#/dev/}; [[ "$n" =~ ^disk[0-9]+(s[0-9]+)?$ ]] || continue
    lab=$("$u" -p "$n" removable readonly 2>/dev/null); [ $? = 255 ] && echo "$n|$lab|$("$u" -k "$n" 2>/dev/null)"; done; }
probe_order(){ plutil -p "$APPLE_NTFS" 2>/dev/null | awk '/"FSProbeOrder"/{gsub(/[^0-9]/,"",$3); if($3!="") print $3}' | sort -n | head -1; }
stare(){
  inf "build $(sw_vers -buildVersion); ntfs.fs Apple sha=$(sha $APPLE_NTFS) (așteptat $APPLE_NTFS_SHA…, nu se atinge)"
  inf "gg-ntfsd instalat: $(sha "$BIN") · plist $(sha $PL) · $(launchctl print system/$LBL 2>/dev/null | awk '/^\tstate|^\tpid/{printf "%s ",$0}')"
  [ -d $FSB ] && inf "ggntfs.fs PREZENT: Info.plist $(sha $FSB/Contents/Info.plist) util $(sha $FSB/Contents/Resources/ggntfs.util) FSProbeOrder=$(plutil -p $FSB/Contents/Info.plist | awk '/FSProbeOrder/{print $3; exit}')" || inf "ggntfs.fs absent"
  inf "FSProbeOrder minim în ntfs.fs Apple: $(probe_order)"
  inf "macFUSE: $(kmutil showloaded --list-only 2>/dev/null | grep -c macfuse) încărcat · ntfs-3g: $( [ -x /opt/local/bin/ntfs-3g ] && echo prezent || echo LIPSĂ)"
  mount | grep -i macfuse | sed 's/^/      montat: /'
  for d in /dev/disk[0-9]*s[0-9]*; do n=${d#/dev/}; b=$(diskutil info "$n" 2>/dev/null | awk -F': *' '/Type \(Bundle\)/{print $2}'); case "$b" in *ntfs*) echo "      $n Type (Bundle)=$b";; esac; done
  grep -v '^[[:space:]]*#' /etc/fstab 2>/dev/null | grep -i noauto | sed 's/^/      fstab (neatins): /'
  tail -5 "$LOG" 2>/dev/null | sed 's/^/      jurnal: /'
}
scrie_bundle(){ # $1 = FSProbeOrder
  local o=$1 T=$FSB.gg-new; rm -rf "$T"; mkdir -p "$T/Contents/Resources" || return 1
  install -m 755 -o root -g wheel $IN/ggntfs.util "$T/Contents/Resources/ggntfs.util" || return 1
  install -m 755 -o root -g wheel $IN/ggntfs.util "$T/Contents/Resources/mount_ggntfs" || return 1
  mt(){ cat <<MT
    <key>$1</key><dict>
      <key>FSMediaProperties</key><dict>$2<key>Leaf</key><true/></dict>
      <key>FSProbeArguments</key><string>-p</string>
      <key>FSProbeExecutable</key><string>ggntfs.util</string>
      <key>FSProbeOrder</key><integer>$o</integer>
      <key>autodiskmount</key><false/>
    </dict>
MT
  }
  { cat <<HEAD
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>ro.goldengate.filesystems.ggntfs</string>
  <key>CFBundleName</key><string>ggntfs</string>
  <key>CFBundlePackageType</key><string>fs  </string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>GGNota</key><string>GoldenGate GG-DATA-NTFS-DA-GUARD r1 (GG-ISS-037): revendică NTFS înaintea FSKit; montarea o face gg-ntfsd (ntfs-3g)</string>
  <key>FSPersonalities</key><dict><key>ggntfs</key><dict><key>FSName</key><string>ggntfs</string></dict></dict>
  <key>FSMediaTypes</key><dict>
HEAD
    mt EBD0A0A2-B9E5-4433-87C0-68B6B72699C7 '<key>Content Hint</key><string>EBD0A0A2-B9E5-4433-87C0-68B6B72699C7</string>'
    mt DE94BBA4-06D1-4D40-A16A-BFD50179D6AC '<key>Content Hint</key><string>DE94BBA4-06D1-4D40-A16A-BFD50179D6AC</string>'
    mt Windows_NTFS '<key>Content Hint</key><string>Windows_NTFS</string>'
    mt 0x27 '<key>Content Hint</key><string>0x27</string>'
    mt Whole '<key>Whole</key><true/>'
    echo '  </dict>'; echo '</dict></plist>'; } > "$T/Contents/Info.plist"
  chown -R root:wheel "$T"; chmod 644 "$T/Contents/Info.plist"; chmod 755 "$T" "$T/Contents" "$T/Contents/Resources"
  plutil -lint "$T/Contents/Info.plist" >/dev/null || return 1
  rm -rf "$FSB"; mv "$T" "$FSB" && touch /Library/Filesystems   # mtime nou ⇒ diskarbitrationd reface lista la următoarea sondare
}

echo "GG-NTFS-GUARD-R3 $MOD · $(date '+%F %T') · $(hostname -s)"
case "$MOD" in
--test)
  chmod 755 $IN/gg-ntfsd $IN/ggntfs.util
  $IN/gg-ntfsd --selftest && ok "gg-ntfsd r3 --selftest" || ko "gg-ntfsd r3 --selftest rc=$?"
  ORD=$(probe_order); [ -n "$ORD" ] && ok "FSProbeOrder minim citit din ntfs.fs Apple: $ORD → ggntfs.fs va folosi $((ORD>1?ORD-1:1))" || ko "nu pot citi FSProbeOrder din ntfs.fs (instalarea ar refuza)"
  V=$(ntfs_vols $IN/ggntfs.util); [ -n "$V" ] && echo "$V" | while IFS='|' read -r n l u; do echo "      NTFS $n eticheta=\"$l\" uuid=$u"; done && ok "sondare doar-citire: $(echo "$V" | wc -l | tr -d ' ') volum(e) NTFS recunoscute" || inf "niciun volum NTFS văzut"
  stare ;;
--instaleaza)
  chmod 755 $IN/gg-ntfsd $IN/ggntfs.util
  $IN/gg-ntfsd --selftest >/dev/null || { ko "selftest gg-ntfsd r3 eșuat — nu instalez nimic"; echo "REZULTAT PASS=$PASS FAIL=$FAIL"; exit 1; }
  [ "$(sha $APPLE_NTFS)" = "$APPLE_NTFS_SHA" ] || inf "ntfs.fs Apple are alt sha ($(sha $APPLE_NTFS)); nu îl atingem, continui"
  ORD=$(probe_order); [ -n "$ORD" ] || { ko "FSProbeOrder ntfs.fs necitibil — nu instalez nimic"; echo "REZULTAT PASS=$PASS FAIL=$FAIL"; exit 1; }
  ORD=$((ORD>1?ORD-1:1))
  S=$BK/$(date +%Y%m%d-%H%M%S); mkdir -p "$S" && chmod 700 $BK "$S"
  for f in "$BIN" "$PL"; do [ -f "$f" ] && cp -p "$f" "$S/$(basename "$f")" && echo "$(shasum -a 256 "$f" | cut -d' ' -f1) $f" >> "$S/manifest.txt"; done
  [ -d $FSB ] && { ditto $FSB "$S/ggntfs.fs" && echo "dir $FSB (exista)" >> "$S/manifest.txt"; } || echo "absent $FSB" >> "$S/manifest.txt"
  ok "copie de rezervă $S ($(wc -l < "$S/manifest.txt" | tr -d ' ') rânduri)"
  scrie_bundle $ORD && ok "ggntfs.fs instalat (FSProbeOrder $ORD; tipuri: GPT Basic Data, Windows Recovery, MBR NTFS, MBR 0x27, disc întreg; autodiskmount=false)" || { ko "ggntfs.fs nu s-a putut scrie"; rm -rf $FSB.gg-new; }
  mkdir -p "$DIR"; install -m 755 -o root -g wheel $IN/gg-ntfsd "$BIN.gg-new" && mv -f "$BIN.gg-new" "$BIN" && ok "gg-ntfsd r3 instalat $(sha "$BIN")" || ko "gg-ntfsd nescris"
  # plist-ul instalat (b7550e9b, 07.12 22:47) e dinaintea r2: fără AbandonProcessGroup, oprirea daemonului ar omorî ntfs-3g.
  # De aceea: demontare curată a volumelor ntfs-3g, apoi plist-ul r2 (AbandonProcessGroup) și repornirea serviciului.
  mount | awk '/\(macfuse/ {print $1}' | while read -r d; do [[ "$d" == /dev/disk* ]] || continue
    t 60 diskutil unmount "$d" </dev/null >/dev/null 2>&1 || t 30 umount "$d"; inf "demontat curat $d (se remontează singur)"; done
  cat > "$PL.gg-new" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LBL</string>
  <key>ProgramArguments</key><array><string>$BIN</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>10</integer>
  <key>AbandonProcessGroup</key><true/>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
PLIST
  chmod 644 "$PL.gg-new"; chown root:wheel "$PL.gg-new"
  plutil -lint "$PL.gg-new" >/dev/null && mv -f "$PL.gg-new" "$PL" && ok "plist com.goldengate.ntfsd (AbandonProcessGroup) $(sha $PL)" || { ko "plist invalid"; rm -f "$PL.gg-new"; }
  launchctl bootout system/$LBL 2>/dev/null; sleep 1; launchctl bootstrap system "$PL"
  sleep 15; launchctl print system/$LBL 2>/dev/null | grep -q "state = running" && ok "com.goldengate.ntfsd rulează" || ko "com.goldengate.ntfsd nu rulează"
  stare ;;
--verifica)
  stare
  [ -d $FSB ] && ok "ggntfs.fs prezent" || ko "ggntfs.fs absent"
  launchctl print system/$LBL 2>/dev/null | grep -q "state = running" && ok "gg-ntfsd rulează" || ko "gg-ntfsd nu rulează"
  MK=$(ls /opt/local/sbin/mkntfs /opt/local/bin/mkntfs 2>/dev/null | head -1)
  if [ -z "$MK" ]; then nv "mkntfs (MacPorts ntfs-3g) lipsă: proba pe imagini disc nu se poate face"
  else
    T=$(mktemp -d /private/tmp/ggntfs-v.XXXX)
    trap 'for x in $(cat "$T/devs" 2>/dev/null); do hdiutil detach -force /dev/$x >/dev/null 2>&1; done; rm -rf "$T"' EXIT
    proba(){ # $1 = eticheta, $2 = layout (GPTSPUD | NONE)
      local L=$1 lay=$2 D P b
      t 60 hdiutil create -quiet -size 64m -layout $lay -fs MS-DOS -volname X -o "$T/$L.dmg" || { ko "$L: hdiutil create"; return; }
      D=$(t 60 hdiutil attach -nomount "$T/$L.dmg" | awk 'NR==1{print $1}'); D=${D#/dev/}; echo $D >> "$T/devs"
      [ "$lay" = NONE ] && P=$D || P=${D}s1
      t 60 "$MK" -Q -F -q -s 512 -p 0 -H 255 -S 63 -L "$L" /dev/$P >/dev/null 2>&1 || { ko "$L: mkntfs pe /dev/$P"; t 60 hdiutil detach -force /dev/$D >/dev/null; return; }
      t 60 hdiutil detach /dev/$D >/dev/null
      # r2 a probei (08.12 21:30): atașare FĂRĂ montare cerută de hdiutil. Cu autodiskmount=false, „hdiutil attach” cu montare
      # iese cu „no mountable file systems” și detașează singur imaginea înainte ca gg-ntfsd s-o monteze (FAIL-urile din 21:16).
      # Așa se comportă și un stick USB: DA sondează, nu montează, iar gg-ntfsd montează din callback-ul „disk appeared”.
      t 90 hdiutil attach -nomount -noautoopen "$T/$L.dmg" > "$T/att.txt" 2>&1; rc=$?
      D=$(awk '/^\/dev\/disk/{print $1; exit}' "$T/att.txt"); D=${D#/dev/}; echo $D >> "$T/devs"
      [ $rc != 124 ] && [ -n "$D" ] && ok "$L: atașare revenită în timp (fără blocaj DA), /dev/$D" || { ko "$L: hdiutil attach rc=$rc: $(tr '\n' ' ' < "$T/att.txt" | cut -c1-200)"; return; }
      [ "$lay" = NONE ] && P=$D || P=${D}s1
      for i in $(seq 1 40); do b=$(diskutil info $P 2>/dev/null | awk -F': *' '/Type \(Bundle\)/{print $2}'); [ -n "$b" ] && break; sleep 0.5; done
      [ "$b" = ggntfs ] && ok "$L: DA a sondat /dev/$P cu ggntfs (FSKit neatins)" || ko "$L: Type (Bundle)=$b, așteptat ggntfs"
      for i in $(seq 1 40); do mount | grep -q "^/dev/$P on .*macfuse" && break; sleep 0.5; done
      MP=$(mount | awk -v d="/dev/$P" '$1==d && /macfuse/{sub(/^[^ ]+ on /,""); sub(/ \(.*/,""); print}')
      [ -n "$MP" ] && ok "$L: montat de gg-ntfsd prin ntfs-3g la $MP" || ko "$L: nu s-a montat în 20 s"
      [ -n "$MP" ] && { echo gg > "$MP/gg-test.txt" && [ "$(cat "$MP/gg-test.txt")" = gg ] && ok "$L: scriere/citire" || ko "$L: scriere/citire"; }
      t 30 diskutil unmount /dev/$P >/dev/null; rc=$?; [ $rc != 124 ] && ok "$L: demontare rc=$rc" || ko "$L: demontarea a expirat"
      t 30 diskutil mount /dev/$P >/dev/null 2>&1; rc=$?   # drumul DA manual (Disk Utility / aplicații): trebuie să revină, nu să aștepte
      [ $rc != 124 ] && ok "$L: diskutil mount (drumul DA manual) a revenit, rc=$rc" || ko "$L: diskutil mount a expirat (DA ținut)"
      for i in $(seq 1 40); do mount | grep -q "^/dev/$P on .*macfuse" && break; sleep 0.5; done
      mount | grep -q "^/dev/$P on .*macfuse" && ok "$L: remontat prin gg-ntfsd după cererea DA" || ko "$L: nu s-a remontat după cererea DA"
      t 60 hdiutil detach /dev/$D >/dev/null; rc=$?; [ $rc = 0 ] && ok "$L: Eject (detach) rc=0" || ko "$L: Eject rc=$rc"
    }
    proba GGT3GPT GPTSPUD
    proba GGT3INTREG NONE
    nv "disc USB 4Kn real: de confirmat la primul disc de acest fel (citirea aliniată e testată pe imagini mkntfs -s 4096)"
  fi
  ps -axo stat=,comm= | awk '$2 ~ /fskitd$/ && $1 ~ /^U/' | grep -q . && ko "fskitd în așteptare necontrolată (U)" || ok "fskitd fără stare U"
  log show --info --last 5m --predicate 'process == "diskarbitrationd"' 2>/dev/null | grep -E "ggntfs|ntfs" | tail -8 | sed 's/^/      DA: /'
  echo "REZULTAT PASS=$PASS FAIL=$FAIL INFO=$INFO NOT_VERIFIED=$NV" ;;
--dezinstaleaza)
  S=$(ls -d $BK/2* 2>/dev/null | tail -1)
  rm -rf $FSB && touch /Library/Filesystems && ok "ggntfs.fs scos"
  if [ -n "$S" ] && [ -f "$S/gg-ntfsd" ]; then install -m 755 -o root -g wheel "$S/gg-ntfsd" "$BIN" && ok "gg-ntfsd readus din $S ($(sha "$BIN"))"
    launchctl kickstart -k system/$LBL 2>/dev/null; else inf "fără copie gg-ntfsd anterioară: r3 rămâne (compatibil cu r2)"; fi
  [ -n "$S" ] && [ -d "$S/ggntfs.fs" ] && ditto "$S/ggntfs.fs" $FSB && inf "ggntfs.fs anterior readus"
  stare ;;
*) echo "mod necunoscut: $MOD"; exit 1 ;;
esac
[ "$MOD" != --verifica ] && echo "REZULTAT PASS=$PASS FAIL=$FAIL INFO=$INFO NOT_VERIFIED=$NV"
echo GG_NTFS_GUARD_END
exec >&- 2>&-; sleep 1
