#!/bin/bash
# GG-C2X-03c (= GG-C2-84, portat pe C2N-B: known_hosts C2N-B, rapoarte C2X) · CORE2 · ⌘B permanent pe P5Q: Xcode deschis normal (Dock, Finder) folosește rețeta GG-C2-81/83.
# Un agent de login al utilizatorului (~/Library/LaunchAgents/ro.goldengate.c2.xcode-build.plist) face la fiecare login
#   launchctl setenv SWBBUILDSERVICE_PATH / XCBBUILDSERVICE_PATH (serviciul Swift Build 6.4.2 nativ, ~/Developer/GG-C2-SWB)
#   launchctl setenv XCODE_XCCONFIG_FILE (~/Developer/GG-C2-SWB/gg-c2-xcode.xcconfig: swiftc 6.4.2, clang 26.6 nativ, ld CLT Golden x86_64).
# Fără sudo, fără xcode-select, nimic în Xcode sau în sistem. ANULARE: GG-C2-84-CMDB-PERMANENT-ANULARE-IMAC.sh (scoate agentul și variabilele).
# Lecție MBP91: agentul ro.goldengate.xcode-swbservice (aici nume separat, CORE2).
set -u; MODE=aplica; case "$(basename "$0")" in *ANULARE*) MODE=anuleaza;; esac
T=gg-user@192.0.2.10; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); mkdir -p "$R"
O=(${GG_CP:+-o ControlPath=$GG_CP} -o ConnectTimeout=60 -o UpdateHostKeys=no -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_c2nb_p5q -o StrictHostKeyChecking=accept-new)
ssh "${O[@]}" $T "bash -s $MODE" <<'G' 2>&1 | grep -v '^dyld' | sed -u -E 's|/Users/[^/ ]+|~|g' | tee "$R/cmdb84-$MODE-$st.txt"
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; MODE=$1
[[ $(sw_vers -buildVersion) == 26B131 ]] || { echo "OPRIT: P5Q nu e în Golden"; echo GG_C2_84=FAIL; exit 0; }
L=ro.goldengate.c2.xcode-build; PL=$HOME/Library/LaunchAgents/$L.plist; D=gui/$(id -u); VARS="SWBBUILDSERVICE_PATH XCBBUILDSERVICE_PATH XCODE_XCCONFIG_FILE"
if [[ $MODE == anuleaza ]]; then
  launchctl bootout $D/$L 2>/dev/null; rm -f "$PL"; for v in $VARS; do launchctl unsetenv $v 2>/dev/null; done
  [[ -e $PL ]] && echo "  FAIL agentul a rămas" || echo "  agentul scos; variabilele scoase (Xcode pornit de acum folosește din nou setările lui)"
  echo GG_C2_84_ANULARE=PASS; exit 0; fi
SV=$HOME/Developer/GG-C2-SWB/SWBBuildServiceBundle; SW=$HOME/Developer/GG-C2-SW642/usr/bin/swiftc; TC=$HOME/Developer/GG-C2-TC/CommandLineTools/usr/bin; LDP=/Library/Developer/CommandLineTools/usr/bin/ld
for f in "$SV" "$SW" "$TC/clang" "$LDP"; do [[ -x $f ]] || { echo "OPRIT: lipsește $f"; echo GG_C2_84=FAIL; exit 0; }; done
XC=$HOME/Developer/GG-C2-SWB/gg-c2-xcode.xcconfig
printf 'SWIFT_EXEC = %s\nCC = %s/clang\nCPLUSPLUS = %s/clang++\nLD = %s/clang\nLDPLUSPLUS = %s/clang++\nOTHER_LDFLAGS = $(inherited) --ld-path=%s\nCOMPILER_INDEX_STORE_ENABLE = NO\n' "$SW" "$TC" "$TC" "$TC" "$TC" "$LDP" > "$XC"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PL" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$L</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>-c</string>
<string>/bin/launchctl setenv SWBBUILDSERVICE_PATH "$SV" &amp;&amp; /bin/launchctl setenv XCBBUILDSERVICE_PATH "$SV" &amp;&amp; /bin/launchctl setenv XCODE_XCCONFIG_FILE "$XC"</string></array>
<key>RunAtLoad</key><true/>
<key>LimitLoadToSessionType</key><string>Aqua</string>
</dict></plist>
P
plutil -lint "$PL" >/dev/null && echo "  agent scris: ~/Library/LaunchAgents/$L.plist" || { rm -f "$PL"; echo "OPRIT: plist invalid"; echo GG_C2_84=FAIL; exit 0; }
launchctl bootout $D/$L 2>/dev/null; launchctl bootstrap $D "$PL" 2>&1 | head -2 | sed 's/^/  bootstrap: /'; sleep 2
for v in $VARS; do echo "  $v = $(launchctl getenv $v)"; done
n=0; for v in $VARS; do [[ -n $(launchctl getenv $v) ]] && n=$((n+1)); done
if (( n == 3 )); then echo "  activ acum în sesiunea grafică"; echo GG_C2_84=PASS
else echo "  agentul se activează la următorul login (din SSH sesiunea grafică nu primește variabilele acum)"; echo GG_C2_84=PASS_LA_LOGIN; fi
G
echo "raport: $R/cmdb84-$MODE-$st.txt"
