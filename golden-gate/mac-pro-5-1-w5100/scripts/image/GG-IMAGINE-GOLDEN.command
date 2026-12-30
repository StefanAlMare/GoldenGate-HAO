#!/bin/bash
# Golden Gate, MBP91 INSTALLER: pornire de siguranta HAO pentru serviciul Apple care aprinde monitorul (displaypolicyd).
#   bash GG-IMAGINE-GOLDEN.command IP utilizator             pune
#   bash GG-IMAGINE-GOLDEN.command IP utilizator --inapoi    scoate
# Se ruleaza cu Golden pornit. Scrie un singur fisier, in /Library/LaunchDaemons, pe volumul de date; macOS ramane neatins.
# Parola se scrie de doua ori: pentru legatura si pentru sudo. Scriptul nu o citeste si nu o pastreaza.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; MOD="${3:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$MOD" in ''|--inapoi) ;; *) echo "OPRIT: optiune necunoscuta $MOD"; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; R="$P/imagine-golden-$(date +%Y%m%d-%H%M%S).txt"
IFS= read -r -d '' MOTOR <<'MOTOR_END'
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
MOD="${1:-}"; N=local.hao.display-policy; F=/Library/LaunchDaemons/$N.plist; J=/var/log/$N.log
stop() { echo "OPRIT: $*"; echo "GG_IMAGINE=FAIL"; exit 1; }
[ "$(id -u)" = 0 ] || stop "trebuie root"
[ -d /usr/lib/hao ] || stop "macOS-ul pornit nu are HAO; porneste in Golden"
scoate() { launchctl bootout system/$N 2>/dev/null; rm -f "$F"; [ ! -e "$F" ]; }
if [ "$MOD" = --inapoi ]; then scoate || stop "nu pot scoate $F"; rm -f "$J"; echo "   scos: $F"; echo "GG_IMAGINE=PASS"; exit 0; fi
T=$(mktemp /private/tmp/gg-imagine.XXXXXX) || stop "nu pot face fisierul temporar"
cat > "$T" <<'PLIST_END'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>local.hao.display-policy</string>
	<key>ProgramArguments</key>
	<array>
		<string>/bin/sh</string>
		<string>-c</string>
		<string>
# HAO: the display policy service can leave early in the boot, before the graphics card is ready, and nothing starts it again.
# Bound by role: the service label and the class of the kernel policy node. Starts Apple's own service, changes nothing.
S=com.apple.displaypolicyd; C=AppleGraphicsDevicePolicy
say() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*"; }
runs() { launchctl print system/$S 2&gt;/dev/null | grep -q '^[[:space:]]*pid = '; }
node() { ioreg -r -d 1 -c $C 2&gt;/dev/null | grep -q "$C"; }
board() { ioreg -r -d 1 -c IOPlatformExpertDevice 2&gt;/dev/null | grep -c '"board-id"'; }
if runs; then r=running; else r=stopped; fi
say "boot check: service $r, board-id entries $(board)"
launchctl print system/$S &gt;/dev/null 2&gt;&amp;1 || { say "REPORT: service $S does not exist in this macOS"; exit 0; }
i=0
until node; do
  i=$((i+1)); [ $i -le 90 ] || { say "no $C node: nothing to do"; exit 0; }
  sleep 2
done
n=0
while :; do
  if runs; then sleep 3; if runs; then say "OK: service running, started here $n times"; exit 0; fi; fi
  [ $n -lt 5 ] || { say "REPORT: service does not stay running"; exit 0; }
  n=$((n+1)); say "service stopped, board-id entries $(board): start $n"
  launchctl kickstart system/$S; sleep 2
done
		</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>StandardOutPath</key>
	<string>/var/log/local.hao.display-policy.log</string>
	<key>StandardErrorPath</key>
	<string>/var/log/local.hao.display-policy.log</string>
</dict>
</plist>
PLIST_END
plutil -lint "$T" >/dev/null || { rm -f "$T"; stop "fisierul serviciului nu este bun"; }
scoate || { rm -f "$T"; stop "nu pot inlocui $F"; }
rm -f "$J"
install -o root -g wheel -m 644 "$T" "$F" && cmp -s "$T" "$F" || { rm -f "$T" "$F"; stop "nu pot scrie $F"; }
rm -f "$T"; sync
launchctl enable system/$N; launchctl bootstrap system "$F" || { scoate; stop "serviciul nu se incarca; l-am scos"; }
i=0; while [ $i -lt 20 ]; do i=$((i+1)); sleep 1; ! grep -qE 'OK:|REPORT:|nothing' "$J" 2>/dev/null || break; done
sed 's/^/   /' "$J"; grep -q 'OK:' "$J" || { scoate; stop "proba nu a reusit; l-am scos"; }
echo "   pus: $F"; echo "GG_IMAGINE=PASS"
MOTOR_END
B=$(printf '%s' "$MOTOR" | base64 | tr -d '\n')
echo "Parola pentru $WHO@$IP, apoi aceeasi parola pentru sudo:"
ssh -t -o ConnectTimeout=20 "$WHO@$IP" "M=\$(mktemp /private/tmp/gg-imagine-m.XXXXXX) && echo $B | base64 -D > \"\$M\" && sudo /bin/bash \"\$M\" $MOD; rm -f \"\$M\"" 2>&1 | tee "$R"
tr -d '\r' < "$R" | grep -qx 'GG_IMAGINE=PASS' || { echo "OPRIT: vezi motivul de mai sus. Raport: $R"; exit 1; }
echo "GATA. Raport: $R"
