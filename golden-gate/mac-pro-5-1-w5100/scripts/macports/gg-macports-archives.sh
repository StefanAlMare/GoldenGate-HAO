#!/bin/bash
# Golden Gate: ready-made MacPorts packages on Intel. Writes on the Data volume only.
#   gg-macports-archives.sh install [TARGET_ROOT]   copy the files; on the running system also start. No internet needed.
#   gg-macports-archives.sh sync                    run by launchd: follow the presence of MacPorts, then exit
#   gg-macports-archives.sh status | remove
# install always ends with code 0 and prints GG_MACPORTS_ARCHIVES=INSTALLED or =FAILED, so it cannot stop an installer.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
N=ro.goldengate.macports-archives; S=$N.service
D="/Library/Application Support/GoldenGate/macports-archives"; L=/Library/LaunchDaemons/$N.plist
G=/Library/Logs/GoldenGate; J=$G/macports-archives.log; JS=$G/macports-archives-service.log
P=/opt/local; TC=$P/libexec/macports/bin/tclsh8.6; C=$P/etc/macports/archive_sites.conf
A1='# >>> Golden Gate: ready-made packages on Intel'; A2='# <<< Golden Gate'
O1='# >>> Golden Gate: pachete gata facute pe Intel'; ON=ro.goldengate.macports-arhive   # first version of this fix
say() { mkdir -p "$G"; echo "$*"; [ "$(tail -n 1 "$J" 2>/dev/null | cut -c21-)" = "$*" ] || echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$J"; }   # a repeated message is written once
loaded() { launchctl print "system/$1" >/dev/null 2>&1; }
unload() { loaded "$1" || return 0; launchctl bootout "system/$1" 2>/dev/null; local i=0
  while loaded "$1" && [ $i -lt 20 ]; do i=$((i+1)); sleep 0.5; done; }
unblock() { # take our block out of archive_sites.conf; the rest stays as it is
  [ -f "$C" ] || return 0; grep -qxF -e "$A1" -e "$O1" "$C" || return 0
  local t; t=$(awk -v a="$A1" -v o="$O1" -v b="$A2" '$0==a||$0==o{s=1} !s{print} s&&$0==b{s=0}' "$C"; echo x) && printf '%s' "${t%x}" > "$C"; }
alive() { [ -n "$1" ] && curl -s -m 20 --noproxy localhost,127.0.0.1 -D - -o /dev/null "http://localhost:$1/gg-macports-archives" 2>/dev/null | grep -qi '^X-Service: gg-macports-archives'; }
ours() { sed -n "/^$A1\$/,/^$A2\$/s|^urls http://localhost:\([0-9]*\)/ .*|\1|p" "$C" 2>/dev/null | head -1; }
busy() { netstat -anp tcp 2>/dev/null | grep LISTEN | grep -q "[.:]$1 "; }
old() { # leftovers of the first version
  unload "$ON"; rm -f "/Library/LaunchDaemons/${ON:?}.plist" "/Library/Application Support/GoldenGate/macports-arhive/gg-macports-arhive.tcl" "$P/var/log/gg-macports-arhive.log"
  rmdir "/Library/Application Support/GoldenGate/macports-arhive" 2>/dev/null; return 0; }
ready() { [ -x "$P/bin/port" ] && [ -x "$TC" ] && [ -d "$P/etc/macports" ] && id macports >/dev/null 2>&1; }
off() { unload "$S"; unblock; rm -f "${D:?}/$S.plist"; }
sync() {
  [ "$(uname -m)" = x86_64 ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" != 1 ] || { say "not an Intel Mac, nothing to do"; return 0; }
  # MacPorts is being installed right now: wait for it to be complete
  local i=0; while ! ready && { [ -d "$P/libexec/macports" ] || [ -d "$P/etc/macports" ]; } && [ -e "$P/bin/port" ] && [ $i -lt 150 ]; do i=$((i+1)); sleep 2; done
  if ! ready; then
    if loaded "$S" || [ -f "$D/$S.plist" ]; then off; say "MacPorts is gone: service stopped and removed"
    elif [ -e "$P/bin/port" ]; then say "PROBLEM: MacPorts is incomplete, service not started"; fi
    return 0; fi
  old
  if [ ! -f "$C" ]; then if [ -f "$C.default" ]; then cp "$C.default" "$C"; else : > "$C"; fi; chmod 644 "$C"; fi
  if awk -v a="$A1" -v o="$O1" -v b="$A2" '$0==a||$0==o{s=1} !s&&/^name[ \t]+macports_archives[ \t]*$/{f=1} s&&$0==b{s=0} END{exit !f}' "$C"; then
    if loaded "$S" || [ -n "$(ours)" ]; then off; fi
    say "PROBLEM: archive_sites.conf already has a macports_archives source set by someone else; left as it is, service not started"; return 0; fi
  local r; r=$(ours); if loaded "$S" && alive "$r"; then return 0; fi
  off; mkdir -p "$G"
  [ -f "$JS" ] && [ "$(wc -c < "$JS")" -gt 1000000 ] && : > "$JS"
  touch "$JS"; chown macports "$JS"; chmod 644 "$JS"
  for r in $(seq 27180 27199); do
    busy "$r" && continue
    cat > "$D/$S.plist" <<X
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$S</string>
<key>ProgramArguments</key><array><string>$TC</string><string>$D/gg-macports-archives.tcl</string><string>$r</string></array>
<key>UserName</key><string>macports</string>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
<key>ThrottleInterval</key><integer>30</integer>
<key>ProcessType</key><string>Background</string>
<key>StandardOutPath</key><string>$JS</string><key>StandardErrorPath</key><string>$JS</string>
</dict></plist>
X
    chown root:wheel "$D/$S.plist"; chmod 644 "$D/$S.plist"
    launchctl bootstrap system "$D/$S.plist" 2>/dev/null
    i=0; while [ $i -lt 20 ]; do alive "$r" && break; i=$((i+1)); sleep 0.5; done
    if [ $i -lt 20 ]; then
      [ -s "$C" ] && [ -n "$(tail -c 1 "$C")" ] && echo >> "$C"
      # MacPorts turns its usual source off by an entry without addresses; the official server stays as the second address
      printf '%s\nname macports_archives\nurls\nname goldengate\nurls http://localhost:%s/ https://packages.macports.org/\n%s\n' "$A1" "$r" "$A2" >> "$C"
      say "service started on 127.0.0.1:$r"; return 0; fi
    unload "$S"
  done
  off; say "PROBLEM: the service does not start; MacPorts builds from source as before"; }
install_() {
  local t="${1:-}" src; t="${t%/}"; src="$(cd "$(dirname "$0")" && pwd)"
  [ "$(id -u)" = 0 ] || { echo "needs root"; return 1; }
  [ -z "$t" ] || [ -d "$t/Library" ] || { echo "no Library folder in $t"; return 1; }
  [ -n "$t" ] || unload "$N"
  mkdir -p "$t$D" "$t/Library/LaunchDaemons" || return 1
  for f in gg-macports-archives.sh gg-macports-archives.tcl; do [ "$src/$f" -ef "$t$D/$f" ] || cp "$src/$f" "$t$D/$f" || return 1; done
  cp "$src/$N.plist" "$t$L" || return 1
  chown root:wheel "$t$D" "$t$D"/gg-macports-archives.* "$t$L" && chmod 755 "$t$D" "$t$D/gg-macports-archives.sh" && chmod 644 "$t$D/gg-macports-archives.tcl" "$t$L" || return 1
  [ -n "$t" ] || launchctl bootstrap system "$L" || return 1; }
case "${1:-}" in
install) if install_ "${2:-}"; then echo "GG_MACPORTS_ARCHIVES=INSTALLED"; else echo "GG_MACPORTS_ARCHIVES=FAILED"; fi; exit 0 ;;
sync) [ "$(id -u)" = 0 ] || { echo "needs root"; exit 1; }; sync; exit 0 ;;
status) loaded "$N" && echo "watcher: loaded" || echo "watcher: not loaded"; r=$(ours)
  if ready; then echo "MacPorts: installed"; else echo "MacPorts: not installed or incomplete"; fi
  if alive "$r"; then echo "service: answers on port $r"; else echo "service: does not run"; fi
  echo "ready-made: $(grep -c FOUND "$JS" 2>/dev/null || true), without package: $(grep -c MISSING "$JS" 2>/dev/null || true)"
  tail -5 "$J" 2>/dev/null; tail -20 "$JS" 2>/dev/null; exit 0 ;;
remove) [ "$(id -u)" = 0 ] || { echo "needs root"; exit 1; }
  unload "$N"; off; old; rm -f "${L:?}" "${J:?}" "${JS:?}" "${D:?}/gg-macports-archives.sh" "${D:?}/gg-macports-archives.tcl"
  rmdir "$D" "$(dirname "$D")" "$G" 2>/dev/null; echo "GG_MACPORTS_ARCHIVES=REMOVED"; exit 0 ;;
*) sed -n 2,7p "$0"; exit 2 ;;
esac
