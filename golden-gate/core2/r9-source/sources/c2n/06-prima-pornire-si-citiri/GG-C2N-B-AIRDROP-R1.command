#!/bin/bash
# GG-C2N-B-AIRDROP-R1 · CORE2 · rulat pe iMac, cu P5Q pornit în Golden C2N-B. DOAR CITIRE (decizia proprietar 13.12 17:57: întâi o citire AirDrop,
# apoi se decide garda AWDL GG-C2-PATCH-033). Răspunde la: AWDL e sus pe P5Q? placa Wi-Fi s-a reinițializat? iMac-ul vede serviciul
# AirDrop al P5Q pe AWDL? Bluetooth-ul P5Q e „not ready”? rapportd are ExecuteDistributedTargetError (lecția MBP91 ISS-068)?
#   1. pe iMac: deschide fereastra AirDrop în Finder (ca iMac-ul să caute) și ascultă 40 s serviciile AirDrop pe AWDL (dns-sd);
#   2. pe P5Q: citirea rulează DETAȘAT (nohup, ca SCAN-R2), doar comenzi de citire; un fișier temporar în /tmp, șters la final;
#   3. pe iMac: ce a văzut sharingd/rapportd al iMac-ului despre P5Q în ultimele 10 minute.
# Nu scrie nimic în sistemul P5Q sau al iMac-ului, nu schimbă setări. Raport: C2N/rapoarte/c2nb-airdrop-<ora>.txt. Ultima linie: GG_C2NB_AIRDROP=PASS.
set -u -o pipefail
T=${1:-gg@192.0.2.10}
N=/Users/gg/Desktop/Golden/GG-CORE2/C2N; RAP=$N/rapoarte; mkdir -p "$RAP"
st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/c2nb-airdrop-$st.txt
CP=/tmp/gg-c2nb-ad-ssh.$$
O=(-o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
trap 'ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"' EXIT
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo 'GG_C2NB_AIRDROP=FAIL'; exit 1; }
r(){ local i; for i in 1 2 3 4 5; do ssh "${O[@]}" "$T" "$@" && return 0; sleep 10; done; return 1; }
v=$(r 'sw_vers -buildVersion' 2>/dev/null | tail -1) || fail 'nu mă pot conecta la P5Q.'
[[ $v == 26B131 ]] || fail "P5Q rulează build $v, nu Golden 26B131."
echo "[$(date +%T)] P5Q: Golden $v"
{
echo "# GG-C2N-B-AIRDROP-R1 · $(date '+%Y-%m-%d %H:%M:%S') · doar citire"
echo; echo "################ 1 iMac: fereastra AirDrop deschisă, servicii AirDrop văzute pe AWDL în 40 s"
open /System/Library/CoreServices/Finder.app/Contents/Applications/AirDrop.app 2>/dev/null && echo 'fereastra AirDrop deschisă pe iMac' || echo 'fereastra AirDrop nu s-a putut deschide'
sleep 5
dns-sd -includeAWDL -B _airdrop._tcp local. > /tmp/gg-ad-imac.$$ 2>&1 & p=$!; sleep 40; kill $p 2>/dev/null; wait $p 2>/dev/null
cat /tmp/gg-ad-imac.$$; rm -f /tmp/gg-ad-imac.$$
echo '--- interfețele iMac-ului'; ifconfig awdl0 2>/dev/null | head -3
} > "$OUT" 2>&1
echo "[$(date +%T)] iMac: $(grep -c ' Add ' "$OUT") anunțuri AirDrop văzute (dintre care pe awdl0: $(grep ' Add ' "$OUT" | grep -c awdl0))"
read -r -d '' REM <<'EOR'
s(){ echo; echo "################ $*"; }
echo "pornit $(date '+%F %T') · uptime: $(uptime) · boot: $(sysctl -n kern.boottime)"
s "2 P5Q: Wi-Fi, AWDL, setarea AirDrop"
WD=$(networksetup -listallhardwareports 2>/dev/null | awk '/^Hardware Port: Wi-Fi/{getline; print $2; exit}')
echo "port Wi-Fi: ${WD:-NICIUNUL} · $(networksetup -getairportpower "$WD" 2>/dev/null)"
ifconfig "$WD" 2>/dev/null | grep -E 'flags|status|inet '
echo '--- awdl0'; ifconfig awdl0 2>/dev/null | grep -E 'flags|status|ether'
echo '--- llw0'; ifconfig llw0 2>/dev/null | grep -E 'flags|status'
echo "DiscoverableMode: $(defaults read com.apple.sharingd DiscoverableMode 2>&1)"
echo "procese: $(for p in sharingd rapportd wifip2pd bluetoothd mDNSResponder; do printf '%s=%s ' $p "$(pgrep -x $p | tr '\n' ',')"; done)"
ls /Library/LaunchDaemons | grep -i awdl || echo 'garda AWDL: neinstalată'
s "3 P5Q: de la pornire, numărători"
log show --last boot --style compact --predicate 'process == "kernel" AND (eventMessage CONTAINS "reinitializing" OR eventMessage CONTAINS "wlc_verify_d3_exit" OR eventMessage CONTAINS "awdl0")' 2>/dev/null > /tmp/gg-ad-k.txt
echo "nucleu: reinițializări Wi-Fi $(grep -c reinitializing /tmp/gg-ad-k.txt) · linii awdl0 $(grep -c awdl0 /tmp/gg-ad-k.txt)"; grep -E 'reinitializing|awdl0' /tmp/gg-ad-k.txt | tail -12 | cut -c1-240
log show --last boot --style compact --predicate 'process == "wifip2pd"' 2>/dev/null > /tmp/gg-ad-w.txt
echo "wifip2pd: linii $(wc -l < /tmp/gg-ad-w.txt) · 'not Enabled' $(grep -c 'virtual Interface is not Enabled' /tmp/gg-ad-w.txt) · 'Wi-Fi power to false' $(grep -c -i 'Wi-Fi power to false' /tmp/gg-ad-w.txt) · 'link up on awdl0' $(grep -c 'setting link up on awdl0' /tmp/gg-ad-w.txt) · 'link down on awdl0' $(grep -c 'setting link down on awdl0' /tmp/gg-ad-w.txt)"
grep -E 'Wi-Fi power|awdl0|not Enabled|AWDL (ON|OFF)' /tmp/gg-ad-w.txt | tail -15 | cut -c1-240
log show --last boot --style compact --predicate 'process == "bluetoothd"' 2>/dev/null > /tmp/gg-ad-b.txt
echo "bluetoothd: 'Stack is not ready' $(grep -c 'Stack is not ready' /tmp/gg-ad-b.txt) · THIRD_PARTY_DONGLE $(grep -c THIRD_PARTY_DONGLE /tmp/gg-ad-b.txt) · 'Invalid chipset' $(grep -c 'Invalid chipset' /tmp/gg-ad-b.txt) · LE_InitMultipleAdvertising $(grep -c LE_InitMultipleAdvertising /tmp/gg-ad-b.txt) · 'RPIdentity: fetch failed' $(grep -c 'RPIdentity: fetch failed' /tmp/gg-ad-b.txt)"
log show --last boot --style compact --predicate 'process == "rapportd"' 2>/dev/null > /tmp/gg-ad-r.txt
echo "rapportd: linii $(wc -l < /tmp/gg-ad-r.txt) · ExecuteDistributedTargetError $(grep -c ExecuteDistributedTargetError /tmp/gg-ad-r.txt) · PairVerify $(grep -c -i PairVerify /tmp/gg-ad-r.txt) · 'on-demand connection discovery timed out' $(grep -c 'discovery timed out' /tmp/gg-ad-r.txt)"
grep -E 'ExecuteDistributedTargetError|PairVerify|timed out' /tmp/gg-ad-r.txt | tail -8 | cut -c1-260
log show --last boot --style compact --predicate 'process == "sharingd" AND (eventMessage CONTAINS[c] "airdrop" OR messageType == error OR messageType == fault)' 2>/dev/null > /tmp/gg-ad-s.txt
echo "sharingd: linii AirDrop/erori $(wc -l < /tmp/gg-ad-s.txt) · 'not ready' $(grep -c -i 'not ready' /tmp/gg-ad-s.txt) · Discoverable $(grep -c -i discoverable /tmp/gg-ad-s.txt) · 'Auth tag verified against none' $(grep -c 'verified against none' /tmp/gg-ad-s.txt)"
log show --last boot --style compact --predicate 'process == "mDNSResponder" AND eventMessage CONTAINS "awdl"' 2>/dev/null > /tmp/gg-ad-m.txt
echo "mDNSResponder awdl: linii $(wc -l < /tmp/gg-ad-m.txt) · Refused $(grep -c Refused /tmp/gg-ad-m.txt)"
echo "căderi sharingd/rapportd azi: $(ls /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -c -E '^(sharingd|rapportd|wifip2pd|bluetoothd)')"
s "4 P5Q: ultimele 3 minute, cât a căutat iMac-ul"
log show --last 3m --style compact --predicate 'process == "sharingd" OR process == "rapportd" OR process == "wifip2pd" OR (process == "bluetoothd" AND eventMessage CONTAINS[c] "advert")' 2>/dev/null | grep -i -E 'airdrop|awdl|advert|discover|browse|pair|error|fail|not ready' | tail -60 | cut -c1-260
rm -f /tmp/gg-ad-k.txt /tmp/gg-ad-w.txt /tmp/gg-ad-b.txt /tmp/gg-ad-r.txt /tmp/gg-ad-s.txt /tmp/gg-ad-m.txt
echo; echo GG_C2NB_AIRDROP_REMOTE=GATA
EOR
printf '%s\n' "$REM" | r 'cat > /tmp/gg-c2nb-airdrop.sh' || fail 'nu pot trimite citirea pe P5Q.'
r 'rm -f /tmp/gg-c2nb-airdrop.txt; nohup /bin/bash /tmp/gg-c2nb-airdrop.sh > /tmp/gg-c2nb-airdrop.txt 2>&1 < /dev/null & echo pornit' >/dev/null 2>&1 || fail 'nu pot porni citirea pe P5Q.'
echo "[$(date +%T)] citirea rulează detașat pe P5Q (doar citire); verific la 20 s, până la 15 min..."
t0=$(date +%s)
while :; do
  sleep 20
  r 'grep -q GG_C2NB_AIRDROP_REMOTE=GATA /tmp/gg-c2nb-airdrop.txt' 2>/dev/null && break
  (( $(date +%s) - t0 < 900 )) || { r 'cat /tmp/gg-c2nb-airdrop.txt' >> "$OUT" 2>/dev/null; fail "citirea nu s-a terminat în 15 min. Raport parțial: $OUT"; }
  printf '\r[%s] încă rulează (%d s)   ' "$(date +%T)" $(( $(date +%s) - t0 ))
done
echo
r 'cat /tmp/gg-c2nb-airdrop.txt' 2>/dev/null | grep -v -E '^dyld\[[0-9]+\]: open\(\) failed due to 2' >> "$OUT" || fail 'nu pot aduce rezultatul.'
r 'rm -f /tmp/gg-c2nb-airdrop.sh /tmp/gg-c2nb-airdrop.txt' >/dev/null 2>&1
{ echo; echo "################ 5 iMac: ce a văzut iMac-ul despre P5Q în ultimele 10 minute"
  log show --last 10m --style compact --predicate 'process == "sharingd" OR process == "rapportd"' 2>/dev/null | grep -i -E 'P5Q|Core 2|MacPro7' | tail -40 | cut -c1-260; } >> "$OUT" 2>&1
echo "[$(date +%T)] raport: $OUT ($(wc -l < "$OUT") linii)"
grep -E '^(port Wi-Fi|nucleu|wifip2pd:|bluetoothd:|rapportd:|sharingd:|mDNSResponder|DiscoverableMode|garda AWDL)' "$OUT"
grep -A1 '^--- awdl0' "$OUT" | tail -1
echo 'GG_C2NB_AIRDROP=PASS'
