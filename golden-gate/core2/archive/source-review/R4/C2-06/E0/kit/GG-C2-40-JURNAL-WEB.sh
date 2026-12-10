#!/bin/bash
# GG-C2-40 · CORE2 · în Golden cu sudo. (1) INSTALEAZĂ UN FIȘIER: șirurile jurnalului pentru cache-ul R6E 65AAF8BC (făcut pe iMac cu
# gg_dsc_uuidtext r1 din familia R6E, verify PASS 3946/3946 imagini), în /private/var/db/uuidtext/dsc (root:wheel 0644), ca macOS. Fără el
# mesajele cache-ului apar „<compose failure>”. Revenire: sudo rm /private/var/db/uuidtext/dsc/65AAF8BCC21A34738D00C7D140F89B39.
# (2) DOAR CITIRE: Safari pe Google 40 s, apoi jurnalul acum lizibil al proceselor WebKit (de ce repornește GPU).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); F=65AAF8BCC21A34738D00C7D140F89B39; O=$H/GG-E0/jurnal-web.txt
exec > >(tee "$O") 2>&1
[[ -f /private/var/db/uuidtext/dsc/$F ]] && echo "deja instalat" || { [[ $(shasum -a 256 "$H/GG-E0/$F" | cut -c1-16) == "$(cat "$H/GG-E0/$F.sha" | cut -c1-16)" ]] || { echo 'STOP: fișierul a ajuns alterat'; exit 1; }
mkdir -p /private/var/db/uuidtext/dsc && chown root:wheel /private/var/db/uuidtext/dsc && chmod 755 /private/var/db/uuidtext/dsc
install -o root -g wheel -m 0644 "$H/GG-E0/$F" "/private/var/db/uuidtext/dsc/$F" && rm -f "$H/GG-E0/$F" "$H/GG-E0/$F.sha" && echo "instalat: /private/var/db/uuidtext/dsc/$F ✓"; }
t0=$(date '+%Y-%m-%d %H:%M:%S')
sudo -u "$U" pkill -x Safari; sleep 2; sudo -u "$U" open -a Safari https://www.google.com; sleep 40
log show --start "$t0" --style compact --predicate 'process BEGINSWITH "com.apple.WebKit" OR (process == "Safari" AND subsystem == "com.apple.WebKit")' 2>/dev/null \
 | grep -v '^Timestamp' | grep -i -E 'crash|exit|terminat|invalid|fail|error|timeout|sandbox|deny|hao|sigill|abort' | awk '{$1="";$2="";print}' | sort | uniq -c | sort -rn | head -40 | cut -c1-260
echo "-- GPU erori/fault:"; log show --start "$t0" --style compact --predicate 'process == "com.apple.WebKit.GPU" AND (messageType == error OR messageType == fault)' 2>/dev/null | tail -30 | cut -c1-260
echo "-- kernel/launchd despre WebKit:"; log show --start "$t0" --style compact --predicate '(process == "kernel" OR process == "launchd" OR process == "runningboardd") AND eventMessage CONTAINS "WebKit"' 2>/dev/null | grep -i -E 'exit|kill|signal|crash|jetsam|terminat' | tail -15 | cut -c1-260
echo GG_C2_40=GATA
