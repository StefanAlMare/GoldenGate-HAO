#!/bin/bash
# GG-S3-Inventar r1 — inventarul de după S3 pe MacBook (MacBookPro9,1, snapshot CC484768). DOAR CITIRE: nu instalează,
# nu cere sudo, nu scrie nimic pe MacBook în afară de ~/Developer/GG-S3-I (șters la sfârșit). Rulează pe iMac.
# Parola MacBook-ului: o singură dată, pentru SSH. Datele intră în rapoarte/S3-Inventar-<dată>/ și aleg reparațiile următoare:
#   pas 0  ce a pornit (snapshot, ora pornirii)
#   pas 1  rapoartele de crash de la pornire, pe proces; copiate pe iMac împreună cu cele din ultimele 48 h ale proceselor
#          urmărite (symptomsd, findmylocateagent, sharingd, Spotlight/mds, nsurlsessiond, SecurityAgent, MTLCompilerService)
#   pas 2  python3 din CLT: pornește? câte linii „hao: unresolved import dyld_stub_binder” (GG-ISS-029/030)
#   pas 3  jurnalul de la pornire: erorile de compilare Metal (SecurityAgent, GG-ISS-023/042), mesajele „hao:” pe proces,
#          garda compilatorului (CONTAINED)
#   pas 4  AirDrop (opțional, Alex): un fișier MacBook → iMac și iMac → MacBook; apoi căderile și jurnalul sharingd (GG-ISS-039)
#   pas 5  Spotlight și CoreWiFi: starea indexului, procesele, bibliotecile prezente (Build E a omis straturile de compatibilitate)
# Linia finală: GG_S3_INVENTAR=GATA dosar=…  (inventar, nu verdict).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/S3-Inventar-$S"; mkdir -p "$D/ips" || exit 1
OUT="$D/raport.txt"; CP="/tmp/gg-s3inv-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S3_INVENTAR start $(date '+%F %T') dosar: $D"
gg_mb_gaseste "$T" || { echo "GG_S3_INVENTAR_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
ask(){ local a; printf '\n>>> %s [d = da / n = nu / s = sar peste]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S3-I; mkdir -p ~/Developer/GG-S3-I' >/dev/null
DR='~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports'
URM='symptomsd|findmylocateagent|sharingd|corespotlight|mds|mdworker|Spotlight|nsurlsessiond|SecurityAgent|MTLCompilerService|wifi|WiFi|airportd'

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "  pornit: $(date -r "${BOOT:-0}" '+%F %T'); snapshot ${SNAP:-?}; macOS $(r 20 'sw_vers -buildVersion')"
case "$SNAP" in CC484768*) echo "  snapshotul S3 (CC484768)";; *) echo "  ATENȚIE: nu e snapshotul S3 CC484768";; esac

echo "=== pas 1: rapoarte de crash"
r 30 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) ~/Developer/GG-S3-I/tb" >/dev/null
L=$(r 60 "find $DR -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S3-I/tb 2>/dev/null")
echo "  de la pornire: $(printf '%s\n' "$L" | grep -c ips) rapoarte; pe proces:"
printf '%s\n' "$L" | grep ips | sed -E 's#.*/##; s/-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{6}.*//' | sort | uniq -c | sort -rn | sed 's/^/    /'
U=$(r 60 "find $DR -maxdepth 1 -type f -name '*.ips' -mtime -2 2>/dev/null" | grep -E "/($URM)[^/]*\.ips$")
echo "  procesele urmărite, ultimele 48 h:"
printf '%s\n' "$U" | grep ips | sed -E 's#.*/##; s/-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{6}.*//' | sort | uniq -c | sort -rn | sed 's/^/    /'
{ printf '%s\n' "$L"; printf '%s\n' "$U"; } | grep ips | sort -u | head -200 > "$D/lista-ips.txt"
N=$(wc -l < "$D/lista-ips.txt" | tr -d ' ')
if [ "$N" -gt 0 ]; then
  "${SCP[@]}" "$D/lista-ips.txt" "$T:Developer/GG-S3-I/lista.txt" \
    && r 120 'cd ~/Developer/GG-S3-I && tr "\n" "\0" < lista.txt | xargs -0 tar czf ips.tgz 2>tar.err; echo rc=$? necitite=$(grep -c . tar.err)' \
    && "${SCP[@]}" "$T:Developer/GG-S3-I/ips.tgz" "$D/ips.tgz" && tar xzf "$D/ips.tgz" -C "$D/ips" 2>/dev/null
  echo "  copiate pe iMac: $(find "$D/ips" -type f -name '*.ips' | wc -l | tr -d ' ') din $N (în $D/ips)"
fi

echo "=== pas 2: python3 din CLT sub HAO"
PYO=$(r 90 '/usr/bin/python3 -c "import _heapq, json, ssl, sqlite3, ctypes; print(\"PY-OK\")" 2>&1')
printf '%s\n' "$PYO" > "$D/python3.txt"
printf '%s\n' "$PYO" | grep -q PY-OK && echo "  python3 pornește: PY-OK" || echo "  python3 NU a terminat: $(printf '%s\n' "$PYO" | tail -2 | tr '\n' ' ' | cut -c1-200)"
echo "  linii „unresolved import dyld_stub_binder”: $(printf '%s\n' "$PYO" | grep -c 'unresolved import dyld_stub_binder')"
echo "  alte linii „hao:”: $(printf '%s\n' "$PYO" | grep 'hao:' | grep -v -c 'dyld_stub_binder')"

echo "=== pas 3: jurnalul de la pornire (poate dura ~3 minute)"
ST=$(date -r "${BOOT:-0}" '+%F %T')
r 240 "log show --start '$ST' --style compact --predicate 'eventMessage CONTAINS \"Compiler failed\" OR eventMessage CONTAINS \"_MTLFunctionInternal layouts\" OR eventMessage BEGINSWITH \"hao:\" OR eventMessage CONTAINS \"GG_E_COMPILER_GUARD\" OR eventMessage CONTAINS \"precondition failure\"' 2>/dev/null | grep -a -v '^Timestamp' | head -20000" > "$D/jurnal-pornire.txt"
J="$D/jurnal-pornire.txt"
echo "  linii: $(wc -l < "$J" | tr -d ' ')"
echo "  „Compiler failed” pe proces:"; grep -a 'Compiler failed' "$J" | sed -E 's/^[^ ]+ [^ ]+ +[A-Za-z]+ +([^[]+)\[.*/\1/' | sort | uniq -c | sort -rn | head -8 | sed 's/^/    /'
echo "  „_MTLFunctionInternal layouts” (GG-ISS-042): $(grep -a -c '_MTLFunctionInternal layouts' "$J")"
echo "  „precondition failure” pe proces:"; grep -a 'precondition failure' "$J" | sed -E 's/^[^ ]+ [^ ]+ +[A-Za-z]+ +([^[]+)\[.*/\1/' | sort | uniq -c | sort -rn | head -8 | sed 's/^/    /'
echo "  mesaje „hao:” pe proces:"; grep -a 'hao:' "$J" | sed -E 's/^[^ ]+ [^ ]+ +[A-Za-z]+ +([^[]+)\[.*/\1/' | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
echo "  garda compilatorului CONTAINED: $(grep -a -c 'GG_E_COMPILER_GUARD CONTAINED' "$J")"

echo "=== pas 4: AirDrop (GG-ISS-039)"
r 20 'touch ~/Developer/GG-S3-I/ad0' >/dev/null; AD0=$(date '+%F %T')
a=$(ask "AirDrop: de pe MacBook trimite un fișier mic către iMac, apoi de pe iMac un fișier către MacBook (Partajează → AirDrop). Au ajuns amândouă și dialogul s-a închis normal? (s = nu fac acum)")
case "$a" in
  d*) echo "  Alex: AirDrop în ambele sensuri MERGE";;
  n*) d2=$(ask "Care sens a eșuat? Scrie: m = MacBook → iMac, i = iMac → MacBook, a = amândouă"); echo "  Alex: AirDrop EȘUEAZĂ (sens: ${d2:-?})";;
  *) echo "  AirDrop: sărit";;
esac
case "$a" in d*|n*)
  A=$(r 60 "find $DR -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S3-I/ad0 2>/dev/null")
  echo "  rapoarte de crash în timpul probei: $(printf '%s\n' "$A" | grep -c ips)"; printf '%s\n' "$A" | grep ips | sed 's#.*/#    #'
  r 120 "log show --start '$AD0' --style compact --predicate 'process == \"sharingd\" AND (messageType == error OR messageType == fault OR eventMessage CONTAINS[c] \"airdrop\")' 2>/dev/null | tail -400" > "$D/jurnal-airdrop.txt"
  echo "  jurnal sharingd: $(wc -l < "$D/jurnal-airdrop.txt" | tr -d ' ') linii (în jurnal-airdrop.txt)"
  if printf '%s\n' "$A" | grep -q ips; then printf '%s\n' "$A" | grep ips > "$D/lista-airdrop.txt"
    "${SCP[@]}" "$D/lista-airdrop.txt" "$T:Developer/GG-S3-I/la.txt" && r 60 'cd ~/Developer/GG-S3-I && tr "\n" "\0" < la.txt | xargs -0 tar czf ad.tgz 2>/dev/null' \
      && "${SCP[@]}" "$T:Developer/GG-S3-I/ad.tgz" "$D/ad.tgz" && mkdir -p "$D/ips-airdrop" && tar xzf "$D/ad.tgz" -C "$D/ips-airdrop" 2>/dev/null; fi;;
esac

echo "=== pas 5: Spotlight și CoreWiFi"
echo "  mdutil /: $(r 30 'mdutil -s / 2>&1 | tail -1')"
echo "  mdfind (aplicații în /Applications): $(r 60 "mdfind -count -onlyin /Applications 'kMDItemContentType == \"com.apple.application-bundle\"' 2>&1 | tail -1")"
echo "  procese Spotlight/CoreWiFi active:"; r 20 "ps -axo pid=,etime=,comm= | grep -E '(corespotlightd|mds|mds_stores|mdworker_shared|Spotlight|symptomsd|airportd|wifip2pd|wifianalyticsd|WiFiAgent|findmylocateagent|sharingd)\$' | sort -k3 | uniq -f2 -c | head -20" | sed 's/^/    /'
for f in /System/Library/PrivateFrameworks/CoreWiFi.framework /System/Library/PrivateFrameworks/WiFiPolicy.framework /System/Library/PrivateFrameworks/CoreSpotlight.framework /System/Library/Frameworks/CoreSpotlight.framework /usr/lib/hao; do
  echo "  $f: $(r 20 "[ -e $f ] && echo prezent || echo absent")"
done
echo "  /usr/lib/hao: $(r 20 'ls /usr/lib/hao | tr "\n" " "')"

r 20 'rm -rf ~/Developer/GG-S3-I' >/dev/null
"${SSH[@]}" -O exit >/dev/null 2>&1
echo "GG_S3_INVENTAR=GATA dosar=$D"
echo "GG_S3_INVENTAR_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1
