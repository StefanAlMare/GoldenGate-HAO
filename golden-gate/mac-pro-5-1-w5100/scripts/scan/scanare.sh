# Ruleaza PE Mac Pro, in Golden, prin ssh. Doar citire, fara sudo. Scoate un singur tar.gz; folderul temporar se sterge.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
main() {
W=$(mktemp -d /tmp/gg-scan.XXXXXX) || return 1
trap 'rm -rf "$W"' EXIT
# lim SECUNDE FISIER comanda...: o comanda care se blocheaza sau cade nu opreste scanarea.
lim() { s=$1; o=$2; shift 2; "$@" >"$W/$o" 2>&1 & p=$!; ( sleep "$s"; kill "$p" 2>/dev/null ) >/dev/null 2>&1 & k=$!; wait "$p" 2>/dev/null; r=$?; kill "$k" 2>/dev/null; echo "$o rc=$r" >>"$W/stare.txt"; }
U=$(id -u); mkdir "$W/ips" "$W/ips-vechi" "$W/sample"
B=$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\).*/\1/')
touch -t "$(date -r "$B" +%Y%m%d%H%M.%S)" "$W/pornire"
{ date; sw_vers; uname -a; uptime; sysctl kern.boottime kern.bootargs hw.model hw.memsize machdep.cpu.brand_string machdep.cpu.features vm.loadavg vm.swapusage; csrutil status; mount; df -h; vm_stat; } >"$W/sistem.txt" 2>&1
ps -axo pid,ppid,user,stat,etime,time,%cpu,%mem,command >"$W/ps.txt" 2>&1
launchctl list >"$W/launchd-gui.txt" 2>&1
launchctl print system >"$W/launchd-system.txt" 2>&1
launchctl print "gui/$U" >"$W/launchd-gui-print.txt" 2>&1
# rapoartele de cadere: cele de la pornirea aceasta, separat de cele mai vechi (dinaintea reparatiei)
D1=/Library/Logs/DiagnosticReports; D2="$HOME/Library/Logs/DiagnosticReports"
ls -laTR "$D1" "$D2" >"$W/caderi-lista.txt" 2>&1
find "$D1" "$D2" -maxdepth 1 -type f -newer "$W/pornire" -size -6000k 2>/dev/null | head -300 | while IFS= read -r f; do cp "$f" "$W/ips/" 2>/dev/null; done
find "$D1" "$D2" -maxdepth 1 -type f ! -newer "$W/pornire" -mtime -2 -size -6000k 2>/dev/null | head -60 | while IFS= read -r f; do cp "$f" "$W/ips-vechi/" 2>/dev/null; done
for a in Dock Finder ControlCenter MenuBarAgent SystemUIServer WindowManager NotificationCenter WallpaperAgent iconservicesagent; do
  p=$(pgrep -U "$U" -x "$a" | head -1)
  if [ -n "$p" ]; then lim 45 "sample/$a.out" sample "$p" 1 -file "$W/sample/$a.txt" & else echo "nu ruleaza: $a" >>"$W/stare.txt"; fi
done
wait
lim 40 kexturi.txt kmutil showloaded &
lim 40 usb.txt sh -c 'ioreg -p IOUSB -w0; for c in AppleUSBEHCIPCI AppleUSBUHCIPCI AppleUSBOHCIPCI AppleUSBXHCIPCI; do echo "-- $c"; ioreg -r -c $c -d1 -w0; done' &
lim 60 profil.txt system_profiler SPDisplaysDataType SPAudioDataType SPBluetoothDataType SPUSBDataType &
# OS_ACTIVITY_DT_MODE pune randurile hao_metal si pe ecran, deci se vad chiar daca "log show" cade
lim 40 metal.txt env OS_ACTIVITY_DT_MODE=YES osascript -l JavaScript -e 'ObjC.import("Metal"); var d=$.MTLCreateSystemDefaultDevice(); d.isNil()?"METAL=lipseste":"METAL="+ObjC.unwrap(d.name)' &
lim 40 unelte.txt sh -c 'for c in "osascript -e 1+1" "sqlite3 :memory: select(1);" "perl -e print(1)" "mdutil -s /" "mdfind -count kMDItemContentType==com.apple.application-bundle" "pluginkit -m" "diskutil list" "scutil --dns" "networksetup -listallhardwareports" "ifconfig -a" "stat -f %Sp_%N /private/var/tmp /Users/Shared /Library/Caches /Library/Fonts"; do echo "== $c"; $c 2>&1 | head -60; done' &
{ ls -laT /usr/lib/hao /private/var/log/hao; shasum -a 256 /usr/lib/hao/*.dylib; cat /usr/lib/hao/install.json; ls /private/var/db/hao | sed 's/.*\.//' | sort | uniq -c; for f in /private/var/log/hao/*; do echo "== $f"; tail -c 200000 "$f"; done; ls -la "/Library/Application Support/hao" /Library/LaunchDaemons /Library/LaunchAgents /Library/Extensions; plutil -p /System/Library/CoreServices/OpenCore-Legacy-Patcher.plist; for f in /System/Library/Extensions/AMDMTLBronzeDriver.bundle /System/Library/Extensions/AMD*Driver.bundle; do plutil -p "$f/Contents/Info.plist" | grep -E 'DTSDKName|DTPlatformVersion|CFBundleIdentifier'; done; } >"$W/hao.txt" 2>&1
wait
# jurnalul: intai o proba scurta, fiindca "log show" a cazut in Tahoe pe acest Mac
lim 30 jurnal-proba.txt log show --last 20s --style compact
if grep -q '^jurnal-proba.txt rc=0' "$W/stare.txt"; then
  M=$(( ($(date +%s) - B) / 60 + 1 )); [ $M -gt 40 ] && M=40
  lim 75 log-metal.txt log show --last ${M}m --style compact --predicate 'eventMessage CONTAINS "hao_metal" OR eventMessage CONTAINS "Compiler failed to build" OR eventMessage CONTAINS "invalid pixelFormat" OR eventMessage CONTAINS "GPU Hang"' &
  lim 75 log-lipsuri.txt log show --last ${M}m --style compact --predicate 'eventMessage CONTAINS "Symbol not found" OR eventMessage CONTAINS "Library not loaded" OR eventMessage CONTAINS "unrecognized selector" OR eventMessage CONTAINS "hao:" OR eventMessage CONTAINS "GG_HAO_PLANWORD" OR eventMessage CONTAINS "operation count mismatch" OR eventMessage CONTAINS "CI exception"' &
  lim 75 log-opriri.txt log show --last ${M}m --style compact --predicate 'process == "launchd" AND (eventMessage CONTAINS "exited due to" OR eventMessage CONTAINS "Could not spawn" OR eventMessage CONTAINS "assertion failed")' &
  lim 75 log-kernel.txt log show --last 15m --style compact --predicate 'process == "kernel" AND (messageType >= 16 OR eventMessage CONTAINS "deny" OR eventMessage CONTAINS "AMFI" OR eventMessage CONTAINS "AMD" OR eventMessage CONTAINS "USB")' &
  wait
  lim 45 log-erori.txt log show --last 2m --style compact --predicate 'messageType >= 16'
fi
for f in "$W"/log-*.txt; do [ -f "$f" ] && tail -c 12000000 "$f" >"$f.t" && mv "$f.t" "$f"; done
echo GG_SCANARE=GATA >>"$W/stare.txt"
tar -C "$W" -czf - .
}
main </dev/null
