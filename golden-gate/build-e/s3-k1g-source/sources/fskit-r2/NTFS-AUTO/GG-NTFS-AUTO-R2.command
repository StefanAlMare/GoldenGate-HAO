#!/bin/bash
# GG-NTFS-AUTO-R2 · montare automată generală NTFS pe R3 (orice interfață: USB stick/HDD, SATA, M.2/NVMe; boot + hot-plug; Eject normal)
# Rulezi pe iMac. Moduri: --test (compilează + selftest pe MacBook, nu instalează)
#                         --instaleaza | --verifica | --dezinstaleaza
# Pe MacBook (doar Data): /Library/Application Support/GoldenGate/gg-ntfsd
#                         /Library/LaunchDaemons/com.goldengate.ntfsd.plist
#                         jurnal /private/var/log/goldengate-ntfsd.log
# Nu atinge EFI, fișiere Apple, ntfs.fs sau /etc/fstab.
MB=<user>@<lan-ip>
MOD="${1:---verifica}"
HERE="$(cd "$(dirname "$0")" && pwd)"

if [ "$2" != "--local" ]; then
  if [ "$MOD" = "--test" ] || [ "$MOD" = "--instaleaza" ]; then
    xcrun clang -O2 -Wall -arch x86_64 -mmacosx-version-min=12.0 -framework DiskArbitration -framework CoreFoundation \
      -o /tmp/gg-ntfsd "$HERE/gg-ntfsd.c" || { echo "COMPILARE EȘUATĂ"; exit 1; }
    codesign -s - -f /tmp/gg-ntfsd || exit 1
    shasum -a 256 /tmp/gg-ntfsd
    scp -q /tmp/gg-ntfsd "$MB:/tmp/gg-ntfsd" || { echo "scp eșuat"; exit 1; }
  fi
  scp -q "$0" "$MB:/tmp/gg-ntfs-auto.sh" || { echo "scp eșuat"; exit 1; }
  ssh -t "$MB" "sudo /bin/bash /tmp/gg-ntfs-auto.sh $MOD --local; rm -f /tmp/gg-ntfs-auto.sh /tmp/gg-ntfsd"
  rm -f /tmp/gg-ntfsd
  exit 0
fi

[ "$(id -u)" = 0 ] || { echo "trebuie root"; exit 1; }
DIR="/Library/Application Support/GoldenGate"
BIN="$DIR/gg-ntfsd"
PL=/Library/LaunchDaemons/com.goldengate.ntfsd.plist
LBL=com.goldengate.ntfsd
LOG=/private/var/log/goldengate-ntfsd.log
unmount_ntfs() { # demontare curată a volumelor ntfs-3g înainte de oprirea serviciului
  mount | awk '/\(macfuse/ {print $1}' | while read -r d; do
    [[ "$d" == /dev/disk* ]] || continue; diskutil unmount "$d" </dev/null || umount "$d"; done
}

case "$MOD" in
  --test)
    chmod 755 /tmp/gg-ntfsd; /tmp/gg-ntfsd --selftest; echo "selftest rc=$?"
    kmutil showloaded --list-only 2>/dev/null | grep macfuse || echo "macFUSE neîncărcat (daemonul îl pornește)" ;;
  --instaleaza)
    /tmp/gg-ntfsd --selftest || { echo "SELFTEST EȘUAT — nu instalez"; exit 1; }
    mkdir -p "$DIR"; install -m 755 -o root -g wheel /tmp/gg-ntfsd "$BIN"
    cat > "$PL" <<PLIST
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
    chmod 644 "$PL"; chown root:wheel "$PL"; plutil -lint "$PL" || exit 1
    unmount_ntfs; launchctl bootout system/$LBL 2>/dev/null
    launchctl bootstrap system "$PL" && echo "INSTALAT"
    sleep 10; tail -8 "$LOG"; mount | grep -i macfuse ;;
  --verifica)
    ls -l "$PL" "$BIN" 2>&1; launchctl print system/$LBL 2>/dev/null | grep -E "^\s*(state|pid|last exit code)"
    kmutil showloaded --list-only 2>/dev/null | grep macfuse || echo "macFUSE neîncărcat"
    mount | grep -i macfuse || echo "niciun volum NTFS montat"; tail -12 "$LOG" 2>/dev/null
    grep -n "noauto" /etc/fstab ;;
  --dezinstaleaza)
    unmount_ntfs; launchctl bootout system/$LBL 2>/dev/null
    rm -f "$PL" "$BIN" "$LOG"; rmdir "$DIR" 2>/dev/null
    echo "DEZINSTALAT (volumele NTFS au fost demontate curat)" ;;
  *) echo "mod necunoscut: $MOD"; exit 1 ;;
esac
exec >&- 2>&-; sleep 1
