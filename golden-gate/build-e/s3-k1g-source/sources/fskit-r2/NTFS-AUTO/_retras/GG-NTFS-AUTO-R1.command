#!/bin/bash
# GG-NTFS-AUTO-R1 · montare automată, read-write, a volumelor NTFS pe R3 (macFUSE 5.5.0 + ntfs-3g MacPorts)
# Rulezi pe iMac. Moduri: --instaleaza | --verifica | --dezinstaleaza
# Instalează doar pe Data: /Library/LaunchDaemons/com.goldengate.ntfs-automount.plist
#                          /Library/Application Support/GoldenGate/ntfs-automount.sh
# Nu atinge EFI, fișiere Apple, ntfs.fs sau /etc/fstab (protecția noauto rămâne).
MB=<user>@<lan-ip>
MOD="${1:---verifica}"

if [ "$2" != "--local" ]; then
  scp -q "$0" "$MB:/tmp/gg-ntfs-auto.sh" || { echo "scp eșuat"; exit 1; }
  ssh -t "$MB" "sudo /bin/bash /tmp/gg-ntfs-auto.sh $MOD --local; rm -f /tmp/gg-ntfs-auto.sh"
  exit $?
fi

[ "$(id -u)" = 0 ] || { echo "trebuie root"; exit 1; }
DIR="/Library/Application Support/GoldenGate"
SH="$DIR/ntfs-automount.sh"
PL=/Library/LaunchDaemons/com.goldengate.ntfs-automount.plist
LBL=com.goldengate.ntfs-automount
LOG=/private/var/log/goldengate-ntfs-automount.log

write_agent() {
mkdir -p "$DIR"
cat > "$SH" <<'AGENT'
#!/bin/bash
# GoldenGate NTFS automount (GG-ISS-038). Montează read-write prin ntfs-3g orice partiție NTFS nemontată.
# Nu trece prin Disk Arbitration (evită lanțul FSKit/lifs). Siguranța hibernării Windows = ntfs-3g (trece singur pe read-only).
N3G=/opt/local/bin/ntfs-3g
KEXT=io.macfuse.filesystems.macfuse.25
log(){ echo "$(date '+%F %T') $*"; }
[ -x "$N3G" ] || { log "ntfs-3g lipsă"; exit 0; }
if ! /usr/bin/kmutil showloaded --list-only 2>/dev/null | grep -q "$KEXT"; then
  /usr/bin/kmutil load -b "$KEXT" >/dev/null 2>&1 && log "macFUSE pornit" || { log "macFUSE nu a pornit"; exit 0; }
fi
for t in $(seq 1 15); do ls /dev/disk*s* >/dev/null 2>&1 && break; sleep 2; done
for dev in /dev/disk[0-9]*s[0-9]*; do
  case "$dev" in *s*s*) continue;; esac
  rdev="/dev/r${dev#/dev/}"
  sig=$(/bin/dd if="$rdev" bs=512 count=1 2>/dev/null | /bin/dd bs=1 skip=3 count=4 2>/dev/null)
  [ "$sig" = "NTFS" ] || continue
  /sbin/mount | grep -q "^$dev on " && continue
  name=""
  for L in /opt/local/sbin/ntfslabel /opt/local/bin/ntfslabel; do [ -x "$L" ] && name=$("$L" "$dev" 2>/dev/null) && break; done
  name=$(printf '%s' "$name" | tr -d '/\r\n'); [ -n "$name" ] || name="NTFS-${dev#/dev/}"
  mp="/Volumes/$name"; [ -e "$mp" ] && ! /sbin/mount | grep -q " on $mp " && [ -n "$(ls -A "$mp" 2>/dev/null)" ] && mp="/Volumes/$name-${dev#/dev/}"
  mkdir -p "$mp"
  out=$("$N3G" "$dev" "$mp" -o local,allow_other,auto_xattr,volname="$name" 2>&1); rc=$?
  if /sbin/mount | grep -q "^$dev on "; then
    if echo "$out" | grep -qi "read-only"; then log "$dev → $mp MONTAT READ-ONLY (Windows hibernat/Fast Startup): $(echo $out | tr '\n' ' ')"
    else log "$dev → $mp montat read-write"; fi
  else
    rmdir "$mp" 2>/dev/null; log "$dev NU s-a montat (rc=$rc): $(echo $out | tr '\n' ' ')"
  fi
done
exit 0
AGENT
chmod 755 "$SH"; chown root:wheel "$SH"
cat > "$PL" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LBL</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$SH</string></array>
  <key>RunAtLoad</key><true/>
  <key>StartOnMount</key><true/>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
PLIST
chmod 644 "$PL"; chown root:wheel "$PL"
}

case "$MOD" in
  --instaleaza)
    write_agent
    plutil -lint "$PL" || exit 1
    launchctl bootout system/$LBL 2>/dev/null
    launchctl bootstrap system "$PL" && echo "INSTALAT: $PL"
    sleep 8; tail -5 "$LOG" 2>/dev/null; /sbin/mount | grep -i macfuse ;;
  --verifica)
    ls -l "$PL" "$SH" 2>&1; launchctl print system/$LBL 2>/dev/null | grep -E "state|last exit"
    kmutil showloaded --list-only 2>/dev/null | grep macfuse || echo "macFUSE neîncărcat"
    /sbin/mount | grep -i macfuse || echo "niciun volum NTFS montat"; tail -10 "$LOG" 2>/dev/null
    grep -n "noauto" /etc/fstab ;;
  --dezinstaleaza)
    launchctl bootout system/$LBL 2>/dev/null
    rm -f "$PL" "$SH"; rmdir "$DIR" 2>/dev/null; rm -f "$LOG"
    echo "DEZINSTALAT (volumele montate rămân până la demontare/repornire)" ;;
  *) echo "mod necunoscut: $MOD"; exit 1 ;;
esac
exec >&- 2>&-; sleep 1
