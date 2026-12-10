#!/bin/bash
# GG-C2-55-PCQ-IMAC · CORE2 · ISS-054 · rulat pe iMac, P5Q în GOLDEN (fără repornire). Copiază agentul de precompilare în Golden,
# îl instalează cu sudo (GG-C2-55-PCQ.sh), apoi arată primul lui ciclu. Parola SSH o dată, parola sudo o dată. --revert îl scoate.
set -u; MODE=""; [[ ${1:-} == --revert ]] && MODE=--revert
T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion; rm -rf "$HOME/GG-E0/c2-55"; mkdir -p "$HOME/GG-E0/c2-55"') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: P5Q nu e în Golden ($v)"; exit 1; }
scp -q -r "${O[@]}" "$K/GG-C2-55-PCQ.sh" "$K/pcq" "$T:GG-E0/c2-55/" || { echo 'OPRIT: copierea'; exit 1; }
echo "== instalare (parola sudo)"; ssh "${O[@]}" -t $T "sudo /bin/bash ~/GG-E0/c2-55/GG-C2-55-PCQ.sh $MODE" 2>&1 | tr -d '\r'
if [[ -z $MODE ]]; then echo "== primul ciclu al agentului (90 s)"; sleep 90
ssh "${O[@]}" $T 'C=$(getconf DARWIN_USER_CACHE_DIR); echo "spații WebKit.GPU: $(cd "$C" && ls -d com.apple.WebKit.GPU+* 2>/dev/null | tr "\n" " ")"
  echo "agent: $(launchctl print gui/$(id -u)/ro.goldengate.pcq 2>/dev/null | grep -E "^\s+state" | head -1 | tr -s " ")"; tail -12 "$HOME/Library/Logs/GoldenGate/pcq.log" 2>/dev/null
  pgrep -fl "gg_pcq " | head -2'; fi
ssh "${O[@]}" $T 'rm -rf "$HOME/GG-E0/c2-55"'; echo "curățat ~/GG-E0/c2-55"
} 2>&1 | tee "$R/pcq55-$st.txt"
echo "raport: $R/pcq55-$st.txt"; echo GG_C2_55_IMAC=GATA
