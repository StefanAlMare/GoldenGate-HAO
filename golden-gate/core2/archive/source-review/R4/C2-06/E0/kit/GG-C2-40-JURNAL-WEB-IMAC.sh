#!/bin/bash
# GG-C2-40-IMAC · trimite în Golden fișierul de șiruri R6E (187 MB) și scriptul, rulează cu sudo, aduce raportul.
set -u; T=USER@192.0.2.242; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; F=65AAF8BCC21A34738D00C7D140F89B39
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ConnectTimeout=90 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0') || { echo 'OPRIT: conectare'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: nu e Golden ($v)"; exit 1; }
shasum -a 256 "$K/jurnal-r6e/$F" | cut -d' ' -f1 > "$K/jurnal-r6e/$F.sha"
echo "[$(date +%T)] trimit fișierul de șiruri (187 MB)"; scp -q "${O[@]}" "$K/GG-C2-40-JURNAL-WEB.sh" "$K/jurnal-r6e/$F" "$K/jurnal-r6e/$F.sha" "$T:GG-E0/" || { echo 'OPRIT: copiere'; exit 1; }
echo "[$(date +%T)] rulează (parola sudo; ~1 min; Safari se deschide singur)"; ssh "${O[@]}" -t "$T" 'sudo bash ~/GG-E0/GG-C2-40-JURNAL-WEB.sh'
scp -q "${O[@]}" "$T:GG-E0/jurnal-web.txt" "$R/jurnal-web-$(date +%H%M%S).txt"; echo 'GG_C2_40_IMAC=GATA'
