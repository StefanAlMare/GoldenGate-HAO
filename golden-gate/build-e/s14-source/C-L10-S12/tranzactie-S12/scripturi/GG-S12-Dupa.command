#!/bin/bash
# GG-S12-Dupa r1 — acceptanța S12 (libhao L10 752866dd = L9 + GG-HAO-SWIFT-ACFUNCS r1 [ISS-068]; K1n, r5i neschimbate),
# după pornirea din snapshotul S12. Fără sudo, fără parolă: nu se instalează și nu se schimbă nimic.
# Rulează pe iMac; MacBook-ul e găsit singur.
#   pas 0  ce a pornit: snapshotul S12, libhao L10 (cu ACFUNCS și XPC-USERSESSION), K1n, r5i și celelalte componente neschimbate
#   pas 0b modelmanagerd rămâne dezactivat (din S10; doar citire)
#   pas 1  AOT: libhao nou, hao.aot --auto reface cache-urile pentru L10 după login (aștept marcajul); pas 1b log stream viu 12 s (GG-ISS-071)
#   pas 2  (proprietar) Găsire; pas 2a GG-ISS-068: AirDrop o singură dată (iMac, iPhone, fereastra redeschisă) și, în aceeași fereastră,
#          PairVerify pe iMac fără ExecuteDistributedTargetError + rapportd pe MacBook fără „threw error”; inventarul XPC-USERSESSION (28 r2);
#          AirDrop în ambele sensuri (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 2b GT 650M cu K1n-ul instalat: scriere/citire .i16 și MPS Bilinear/Lanczos trebuie PASS (regresie)
#   pas 3  opririle de memorie: modelmanagerd 0; findmylocateagent (informativ, GG-ISS-053)
#   pas 4  rapoarte de crash (și bluetoothd, rapportd, _xpc_api_misuse); pas 5 jurnalul și colectarea
# Revenire libhao: GG-S12-Instalare.command --revenire (discul la iMac). Linia finală: GG_S12_DUPA=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S12-$S.txt"; PY=/opt/local/bin/python3.14
TXJ="$G/GG-SNAPSHOT-S12/GG-S12-tranzactie.json"; I16SRC="$G/GG-S10/src/gg_kepler_i16k.m"; L10SHA8=752866dd; GEN="libhao 0b9606298be234608c1719e2dec3e8d9"; CU=72c64d87de8e31d1a1af5ac8a8a381b8
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s12dupa-%C"
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rs(){ local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; bash -s -- $*" 2>/dev/null; }   # scriptul vine pe stdin (heredoc)
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S12_DUPA r1 start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_S12_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S12-D; mkdir -p ~/Developer/GG-S12-D' >/dev/null

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"'); BS=$(date -r "${BOOT:-0}" '+%F %T')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $BS; snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S12 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S12 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
eq(){ local v; v=$(h "$1"); [ "$v" = "$2" ] && ok "$3 ($2)" || ko "$1: ${v:-lipsă} (așteptat $3 $2)"; }
eq /usr/lib/hao/libhao.dylib "$L10SHA8" "libhao L10 activ (L9 + SWIFT-ACFUNCS r1; cu 06 GENRES-BARE, MAINSTACK-KEEP, XPC-USERSESSION r2; fără PLANWORD-GUARD și LOWLIMIT)"
eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n neschimbat (K1m + AIR-I16)"
eq /usr/lib/hao/libhao_identity.dylib 68cacc08 "identitatea r5i activă (fără copia ARCHIVE)"
eq /usr/lib/hao/libGGMetalABIIngress.dylib c79544cf "ingress neschimbat"
eq /usr/lib/hao/libGGX86ObjCGap.dylib e047a436 "OBJC-GAP r1 neschimbat"
eq /usr/libexec/symptomsd 6acdb231 "symptomsd neschimbat"
eq /usr/libexec/hao d838eee0 "lansatorul neschimbat"
[ "$(r 20 'readlink /usr/lib/hao/libGGGap.dylib')" = libGGX86ObjCGap.dylib ] && ok "legătura libGGGap -> libGGX86ObjCGap.dylib" || ko "legătura libGGGap: $(r 20 'ls -l /usr/lib/hao/libGGGap.dylib 2>&1')"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
if [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex montat"; elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = 72C64D87 (S4, neatins)"; else ko "cache-ul Cryptex montat ${MU:0:8} ≠ 72C64D87"; fi
WFP=$(r 30 "ioreg -r -d 1 -n ARPT | grep -E '\"(vendor-id|device-id|subsystem-vendor-id|subsystem-id|revision-id)\"' | tr -s ' ' | tr '\n' ' '")
WFS=$(r 30 "ioreg -r -d 1 -c SimpleBCM | grep -E '\"(AdapterVersion|AirPortSHA256|CFBundleIdentifier)\"' | tr -s ' ' | tr '\n' ' '")
WFK=$(r 60 "kmutil showloaded --list-only --bundle-identifier cn.laobamac.SimpleBCM 2>/dev/null | tail -1 | tr -s ' '")
BTU=$(r 30 "ioreg -r -d 1 -n 'Bluetooth USB Host Controller' | grep -E '\"(idVendor|idProduct|bcdDevice|USB Vendor Name)\"' | sort -u | tr -s ' ' | tr '\n' ' '")
inf "placa Wi-Fi (doar citire, pentru profil): PCI ${WFP:-?}"
inf "driverul Wi-Fi încărcat: ${WFS:-?} | kmutil: ${WFK:-?}"
inf "Bluetooth USB: ${BTU:-?}"
for p in WindowServer loginwindow; do [ -n "$(r 20 "pgrep -x $p")" ] && ok "$p rulează" || ko "$p nu rulează"; done
for m in GG_HAO_PLANWORD GG_HAO_LOWLIMIT; do nl=$(r 30 "grep -a -c '$m' /usr/lib/hao/libhao.dylib"); [ "${nl:-x}" = 0 ] && ok "$m nu e în libhao-ul pornit" || ko "$m: ${nl:-?} potriviri în libhao-ul pornit (trebuia 0)"; done
nl=$(r 30 "grep -a -c '_hao_swift_genres_bare_demangled' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "06 GENRES-BARE e în libhao-ul pornit (necesar)" || ko "06 GENRES-BARE lipsește din libhao-ul pornit"
nl=$(r 30 "grep -a -c 'GG_E_R2_ARCHIVE' /usr/lib/hao/libhao_identity.dylib"); [ "${nl:-x}" = 0 ] && ok "copia gărzii ARCHIVE nu e în identitatea pornită" || ko "identitatea pornită conține încă GG_E_R2_ARCHIVE (${nl:-?})"
nl=$(r 30 "grep -a -c 'GG_KEPLER_AIR_I16' /usr/lib/hao/libGGKeplerFramebuffer.dylib"); [ "${nl:-0}" -ge 1 ] && ok "AIR-I16 e în K1-ul pornit" || ko "GG_KEPLER_AIR_I16 lipsește din K1-ul pornit"
nl=$(r 30 "grep -a -c 'GG_MENUGUARD' /usr/lib/hao/libGGKeplerFramebuffer.dylib"); [ "${nl:-0}" -ge 1 ] && ok "garda de meniuri e în K1-ul pornit" || ko "GG_MENUGUARD lipsește din K1-ul pornit"
nl=$(r 30 "grep -a -c 'GG_HAO_STACKWORDS r5' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "STACKWORDS r5 e în libhao-ul pornit (reparația GG-ISS-056 păstrată)" || ko "STACKWORDS r5 lipsește din libhao-ul pornit"
nl=$(r 30 "grep -a -c 'GG-HAO-XPC-USERSESSION' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "XPC-USERSESSION r2 e în libhao-ul pornit (păstrat: Găsire)" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește din libhao-ul pornit"
nl=$(r 30 "grep -a -c 'swift acfuncs: %s' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "SWIFT-ACFUNCS r1 e în libhao-ul pornit (GG-ISS-068)" || ko "marcajul SWIFT-ACFUNCS lipsește din libhao-ul pornit"


echo "=== pas 0b: modelmanagerd rămâne dezactivat (din S10; doar citire)"
DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\"com.apple.modelmanagerd\"' | tr -s ' \t' ' '")
case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
[ -z "$(r 20 'pgrep -x modelmanagerd')" ] && ok "modelmanagerd nu rulează" || ko "modelmanagerd rulează"
MMD="$BS"

echo "=== pas 1: cache-urile AOT pentru L10 (hao.aot --auto, după login)"
r 20 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s12-tb" >/dev/null
mk(){ r 20 'head -1 /private/var/db/hao/auto-aot.done 2>/dev/null'; }
na(){ r 40 "find /private/var/db/hao -maxdepth 1 -name '*.aot' -newer /tmp/gg-s12-tb 2>/dev/null | wc -l | tr -d ' '"; }
M=$(mk); i=0
[ "$M" = "$GEN" ] || echo "  hao.aot reface cache-urile pentru L10 (marcaj acum: ${M:-absent}); aștept, cel mult 60 min, cu o linie pe minut"
while [ "$M" != "$GEN" ] && [ $i -lt 60 ]; do sleep 60; i=$((i+1)); M=$(mk); echo "  [$(date +%H:%M)] cache-uri AOT noi de la pornire: $(na)"; done
if [ "$M" = "$GEN" ]; then AD=$(r 20 'stat -f %m /private/var/db/hao/auto-aot.done'); [ -n "$AD" ] || AD=$(date +%s)
  ok "AOT refăcut pentru L10: $(na) cache-uri noi, gata la $(date -r "$AD" +%T) (marcajul $GEN)"
else AD=$(date +%s); nv "AOT pentru L10 nu s-a terminat în 60 min (marcaj: ${M:-absent}; $(na) cache-uri noi); fereastra de măsură pornește de acum"; fi
W0S=$(date -r "$AD" '+%F %T'); echo "  fereastra de măsură GG-ISS-053 începe la $W0S (după AOT), cel puțin 10 min"

echo "=== pas 1b: GG-ISS-071 — log stream trebuie să rămână viu 12 s (pe L6 murea înainte de 8 s)"
LS=$(r 40 "t0=\$(date +%s); perl -e 'alarm 12; exec qw(/usr/bin/log stream --style compact)' > /tmp/gg-s12-ls.txt 2>&1; rc=\$?; t1=\$(date +%s); echo \"rc=\$rc dur=\$((t1-t0)) linii=\$(wc -l < /tmp/gg-s12-ls.txt | tr -d ' ')\"; rm -f /tmp/gg-s12-ls.txt")
LRC=$(printf '%s' "$LS" | sed -n 's/.*rc=\([0-9]*\).*/\1/p'); LDU=$(printf '%s' "$LS" | sed -n 's/.*dur=\([0-9]*\).*/\1/p'); LLN=$(printf '%s' "$LS" | sed -n 's/.*linii=\([0-9]*\).*/\1/p')
if [ "${LRC:-x}" = 142 ] && [ "${LDU:-0}" -ge 11 ] && [ "${LLN:-0}" -gt 0 ]; then ok "log stream viu 12 s ($LLN linii; oprit de ceas, nu de o eroare)"
else ko "log stream: ${LS:-fără răspuns} (așteptat rc=142 după 12 s, cu linii)"; fi
LSC=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name 'log-*.ips' -newer /tmp/gg-s12-tb 2>/dev/null | wc -l | tr -d ' '")
[ "${LSC:-x}" = 0 ] && ok "niciun raport de crash pentru log de la pornire" || ko "rapoarte de crash pentru log de la pornire: ${LSC:-?}"

echo "=== pas 2: verificările tale pe MacBook"
r 20 'touch ~/Developer/GG-S12-D/proba0' >/dev/null; P0=$(date '+%F %T')
a=$(ask "Pe MacBook deschide aplicația Găsire (Find My) și las-o deschisă un minut (pornește findmylocateagent). S-a deschis?")
case "$a" in d*) ok "Găsire s-a deschis (proprietar)";; n*) inf "Găsire nu s-a deschis (proprietar; informativ, măsura de la pasul 3 rămâne)";; *) nv "Găsire";; esac
FI="GG-AirDrop-iMac-$S.bin"
head -c 3145728 /dev/urandom > "$HOME/Desktop/$FI"; HI=$(shasum -a 256 "$HOME/Desktop/$FI" | cut -c1-64)
echo "  fișier de probă pe iMac: ~/Desktop/$FI (3 MB, SHA-256 ${HI:0:16}…)"
echo "=== pas 2a: GG-ISS-068 — AirDrop după pornire, înainte de orice transfer (MacBook pe „Toată lumea”)"
NBP=$(rs 120 "'$BS'" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'process == "sharingd" AND eventMessage CONTAINS "advertising request of type 16"' 2>/dev/null | grep -a -o 'bytes = 0x[0-9a-f]*' | sed 's/bytes = 0x\(....\).*/\1/' | sort | uniq -c | tr '\n' ' '
RS
)
inf "anunțul NearbyInfo al MacBook-ului de la pornire (primii 2 octeți, nr.): ${NBP:-niciunul}; dublura din 12.12 01:06 avea 4d1d/461d, fără dublură 461c/4a1c"
PA=$(date '+%F %T')
a=$(ask "Pe iMac deschide AirDrop (Finder → AirDrop): MacBook-ul apare O SINGURĂ dată (doar computerul, fără persoana „proprietar” în plus)?")
case "$a" in d*) ok "GG-ISS-068: MacBook-ul apare o singură dată pe iMac după pornire (proprietar)";; n*) ko "GG-ISS-068: dublura apare din nou pe iMac după pornire (proprietar)";; *) nv "GG-ISS-068: AirDrop pe iMac după pornire";; esac
a=$(ask "Pe iPhone: Partajează (de pe o poză) → AirDrop. MacBook-ul apare O SINGURĂ dată?")
case "$a" in d*) ok "GG-ISS-068: MacBook-ul apare o singură dată pe iPhone (proprietar)";; n*) ko "GG-ISS-068: dublura apare pe iPhone (proprietar)";; *) nv "GG-ISS-068: AirDrop pe iPhone";; esac
a=$(ask "Pe iMac închide fereastra AirDrop, așteaptă 30 de secunde și deschide-o din nou. MacBook-ul apare tot O SINGURĂ dată?")
case "$a" in d*) ok "GG-ISS-068: tot o singură dată după redeschiderea ferestrei AirDrop (proprietar)";; n*) ko "GG-ISS-068: dublura apare după redeschiderea ferestrei AirDrop (proprietar)";; *) nv "GG-ISS-068: AirDrop redeschis";; esac
PZ=$(date '+%F %T')
DG="$R/rapoarte/S12-diag-$S"; mkdir -p "$DG"; XU="$DG/xpc-usersession.txt"; PVI="$DG/imac-pairverify.txt"; PVM="$DG/mb-rapportd-distributed.txt"
sleep 5
/usr/bin/log show --start "$PA" --end "$(date '+%F %T')" --info --style compact --predicate 'process == "rapportd" AND eventMessage CONTAINS "PairVerify"' 2>/dev/null | grep -a -E '^[0-9]{4}-' > "$PVI"
NE=$(grep -a -c 'PairVerify error: Error Domain=Distributed.ExecuteDistributedTargetError' "$PVI"); NPE=$(grep -a -c 'PairVerify error' "$PVI"); NC=$(grep -a -c 'PairVerify completed successfully' "$PVI")
rs 300 "'$BS'" > "$PVM" <<'RS'
/usr/bin/log show --start "$1" --info --style compact --predicate 'process == "rapportd" AND (eventMessage CONTAINS "threw error" OR eventMessage CONTAINS "not codable" OR eventMessage CONTAINS "Returning singleton")' 2>/dev/null | grep -a -E '^[0-9]{4}-' | head -20000
RS
MT=$(grep -a -c 'threw error' "$PVM"); MN=$(grep -a -c 'not codable' "$PVM"); MS=$(grep -a -c 'Returning singleton' "$PVM")
MTW=$(awk -v a="$PA" -v z="$PZ" 'substr($0,1,19) >= a && substr($0,1,19) <= z' "$PVM" | grep -a -c 'threw error')
inf "iMac, fereastra AirDrop $PA – $PZ: PairVerify reușite $NC, erori $NPE (ExecuteDistributedTargetError $NE)"
grep -a -E 'PairVerify (error|completed)' "$PVI" | tail -4 | cut -c1-200 | sed 's/^/    /'
inf "MacBook, rapportd de la pornire ($BS): apeluri distribuite primite (Returning singleton) $MS, „threw error” $MT ($MTW în fereastra AirDrop), „not codable” $MN"
if [ "$NE" -gt 0 ]; then ko "GG-ISS-068: iMac-ul primește tot ExecuteDistributedTargetError la PairVerify ($NE în fereastra AirDrop)"
elif [ "$NC" -gt 0 ]; then ok "GG-ISS-068: PairVerify pe iMac fără ExecuteDistributedTargetError în fereastra AirDrop ($NC reușite, $NPE alte erori)"
else nv "GG-ISS-068: iMac-ul nu a făcut PairVerify în fereastra AirDrop (0 reușite, 0 ExecuteDistributedTargetError)"; fi
if [ "$MT" -gt 0 ] || [ "$MN" -gt 0 ]; then ko "GG-ISS-068: rapportd pe MacBook: $MT „threw error”, $MN „not codable” de la pornire (ținta distributed tot negăsită)"
elif [ "$MS" -gt 0 ]; then ok "GG-ISS-068: rapportd pe MacBook a executat $MS apeluri distribuite fără „threw error” de la pornire"
else nv "GG-ISS-068: rapportd pe MacBook nu a primit niciun apel distribuit de la pornire"; fi
rs 300 "'$BS'" > "$XU" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG-HAO-XPC-USERSESSION"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -v '^Timestamp' | head -50000
RS
NUS=$(grep -a -c 'GG-HAO-XPC-USERSESSION: ' "$XU"); NLA=$(grep -a -c 'GG-HAO-XPC-USERSESSION: .* left as is ' "$XU")
inf "XPC-USERSESSION în tot sistemul de la pornire: $NUS linii (primele 16 pe proces, apoi una la 1024), tabel plin: $NLA; pe proces → serviciu:"
grep -a 'GG-HAO-XPC-USERSESSION: ' "$XU" | sed -E 's/^[^ ]+ [^ ]+ +[^ ]+ +([^[]+)\[.*GG-HAO-XPC-USERSESSION: ([^ ]+) (->|left).*/\1 → \2 \3/; s/ ->$//; s/ left$/ (lăsat, tabel plin)/' | sort | uniq -c | sort -rn | head -40 | sed 's/^/    /'
[ "$NLA" = 0 ] && ok "XPC-USERSESSION: tabelul de conexiuni nu s-a umplut în niciun proces" || inf "XPC-USERSESSION: tabelul s-a umplut de $NLA ori (conexiunile în plus rămân neschimbate): $(grep -a 'left as is' "$XU" | sed -E 's/^[^ ]+ [^ ]+ +[^ ]+ +([^[]+)\[.*/\1/' | sort | uniq -c | tr -s ' ' | tr '\n' ',')"
a=$(ask "AirDrop iMac → MacBook: pe iMac, clic dreapta pe $FI de pe Desktop → Partajează → AirDrop → MacBook-ul; pe MacBook acceptă dacă întreabă. A ajuns pe MacBook?")
case "$a" in
  d*) GI=""; ACC=$(r 20 'ls ~/Downloads >/dev/null 2>&1 && echo da')
      if [ "$ACC" = da ]; then for i in 1 2 3 4 5 6 7 8 9 10; do GI=$(r 30 "shasum -a 256 ~/Downloads/$FI 2>/dev/null | cut -c1-64"); [ -n "$GI" ] && break; sleep 3; done
        if [ -z "$GI" ]; then ko "AirDrop iMac → MacBook: $FI nu e în Descărcări pe MacBook"
        elif [ "$GI" = "$HI" ]; then ok "AirDrop iMac → MacBook: fișierul a ajuns întreg (SHA-256 identic ${HI:0:16}; GG-ISS-056 rămâne reparat)"
        else ko "AirDrop iMac → MacBook: fișierul a ajuns diferit (${GI:0:16} ≠ ${HI:0:16})"; fi
      else ok "AirDrop iMac → MacBook: fișierul a ajuns (proprietar)"; nv "AirDrop iMac → MacBook: SHA-256 (SSH nu are acces la Descărcări pe MacBook)"; fi;;
  n*) ko "AirDrop iMac → MacBook: fișierul nu a ajuns (proprietar; regresie GG-ISS-056)";;
  *) nv "AirDrop iMac → MacBook";;
esac
FM="GG-AirDrop-MacBook-$S.bin"
r 30 "head -c 3145728 /dev/urandom > ~/Developer/GG-S12-D/$FM; shasum -a 256 ~/Developer/GG-S12-D/$FM | cut -c1-64" > /tmp/gg-s12-hm-$$.txt; HM=$(head -1 /tmp/gg-s12-hm-$$.txt); rm -f /tmp/gg-s12-hm-$$.txt
if [ -n "$HM" ]; then
  a=$(ask "AirDrop MacBook → iMac: pe MacBook, în Finder deschide folderul Developer/GG-S12-D din dosarul tău, clic dreapta pe $FM → Partajează → AirDrop → iMac-ul; pe iMac acceptă. A ajuns pe iMac?")
  case "$a" in
    d*) GM=""; for i in 1 2 3 4 5 6 7 8 9 10; do GM=$(shasum -a 256 "$HOME/Downloads/$FM" 2>/dev/null | cut -c1-64); [ -n "$GM" ] && break; sleep 3; done
        if [ -z "$GM" ]; then ko "AirDrop MacBook → iMac: $FM nu e în Descărcări pe iMac"
        elif [ "$GM" = "$HM" ]; then ok "AirDrop MacBook → iMac: fișierul a ajuns întreg (SHA-256 identic ${HM:0:16})"
        else ko "AirDrop MacBook → iMac: fișierul a ajuns diferit (${GM:0:16} ≠ ${HM:0:16})"; fi;;
    n*) ko "AirDrop MacBook → iMac: fișierul nu a ajuns (proprietar)";;
    *) nv "AirDrop MacBook → iMac";;
  esac
else nv "AirDrop MacBook → iMac: nu am putut crea fișierul de probă pe MacBook"; fi
a=$(ask "Vremea pe MacBook: harta mică și harta mare cu precipitații și fundalul animat arată ca înainte?")
case "$a" in d*) ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S11 (proprietar)";; n*) ko "Vremea: regresie (proprietar)";; *) nv "Vremea";; esac
a=$(ask "Regresii scurte: Control Center se deschide normal, Preview deschide un PDF sau o imagine și Finder → Rețea arată iMac-ul?")
case "$a" in d*) ok "Control Center, Preview și Finder Rețea normale (proprietar)";; n*) ko "Control Center, Preview sau Finder Rețea: problemă (proprietar)";; *) nv "Control Center / Preview / Finder Rețea";; esac

echo "=== pas 2b: GG-ISS-069 (regresie) — GT 650M cu K1n-ul instalat (proba încarcă /usr/lib/hao/libGGKeplerFramebuffer.dylib, ≤3 min)"
r 20 'mkdir -p ~/Developer/GG-S12-D/i16' >/dev/null
"${SSH[@]}" 'cat > ~/Developer/GG-S12-D/i16/t.m' < "$I16SRC"
b=$(r 240 'cd ~/Developer/GG-S12-D/i16 && xcrun clang -arch x86_64 -fobjc-arc -O1 t.m -framework Foundation -framework Metal -framework MetalPerformanceShaders -o t > b.log 2>&1 && codesign -f -s - t >/dev/null 2>&1 && echo ok || head -3 b.log')
if [ "$b" = ok ]; then
  lst=$(r 60 'cd ~/Developer/GG-S12-D/i16 && GG_KEPLER_DISABLE=1 ./t list'); printf '%s\n' "$lst" | sed 's/^/  /'
  for i in $(printf '%s\n' "$lst" | sed -n 's/^GPU \([0-9]*\) .*/\1/p'); do
    gn=$(printf '%s\n' "$lst" | sed -n "s/^GPU $i \(.*\) lowPower.*/\1/p")
    for t in w32 w16 r16 mpsb mpsl; do
      o=$(r 120 "cd ~/Developer/GG-S12-D/i16 && GG_KEPLER_DISABLE=1 GG_K1N=/usr/lib/hao/libGGKeplerFramebuffer.dylib perl -e 'alarm 90; exec @ARGV' ./t $t $i 2>/dev/null; echo rc=\$?")
      l=$(printf '%s\n' "$o" | grep -a '^REZULTAT' | head -1)
      case "$l" in "REZULTAT $t PASS"*) ok "$gn $t: ${l#REZULTAT }";; *) ko "$gn $t: ${l:-fără rezultat} $(printf '%s' "$o" | grep -a -E '^(K1N|rc=)' | tr '\n' ' ')";; esac
    done
  done
else nv "GG-ISS-069: proba nu se construiește pe MacBook: $b"; fi

echo "=== pas 3: GG-ISS-053/071 — opririle kernelului la limita de memorie (findmylocateagent informativ; modelmanagerd trebuie 0 după dezactivare)"
el=$(( $(date +%s) - AD )); if [ $el -lt 600 ]; then echo "  aștept încă $(( (600-el+59)/60 )) min, ca fereastra de după AOT să aibă 10 min"; sleep $((600-el)); fi
DG="$R/rapoarte/S12-diag-$S"; mkdir -p "$DG"; KM="$DG/kernel-mem.txt"
rs 300 "'$BS'" > "$KM" <<'RS'
log show --start "$1" --style compact --predicate 'process == "kernel" AND (eventMessage CONTAINS "killing_specific_process" OR eventMessage CONTAINS "exceeded mem limit" OR eventMessage CONTAINS "high watermark")' 2>/dev/null | grep -a -v '^Timestamp'
RS
kl(){ grep -a 'killing_specific_process' "$KM" | { [ "${1:-}" = w ] && awk -v w="$W0S" 'substr($0,1,19) >= w' || cat; }; }
nk(){ kl "${2:-}" | grep -a -c "\[$1\]"; }
echo "  durata: de la pornire $(( ($(date +%s)-BOOT)/60 )) min; fereastra după AOT $(( ($(date +%s)-AD)/60 )) min"
echo "  opriri de la pornire, pe procese (S8: findmylocateagent 37, modelmanagerd 380 din care 377 după AOT):"
kl | sed -E 's/.*pid [0-9]+ \[([^]]+)\].* ([0-9]+)KB.*/\1/' | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
[ -n "$(kl)" ] || echo "    niciuna"
echo "  opriri în fereastra de după AOT:"; kl w | sed -E 's/.*pid [0-9]+ \[([^]]+)\].* ([0-9]+)KB.*/\1 \2 KB/' | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'; [ -n "$(kl w)" ] || echo "    niciuna"
KF=$(nk findmylocateagent); KFW=$(nk findmylocateagent w); KMM=$(nk modelmanagerd); KMW=$(nk modelmanagerd w)
FL=$(rs 120 "'$W0S'" <<'RS'
log show --start "$1" --style compact --predicate 'process == "findmylocateagent"' 2>/dev/null | grep -a -o 'findmylocateagent\[[0-9]*' | sort | uniq -c | awk '{n+=$1; p++} END{print n+0, p+0}'
RS
)
FLN=${FL%% *}; FLP=${FL##* }; FLN=${FLN:-0}; FLP=${FLP:-0}
echo "  findmylocateagent în fereastră: $FLN linii de jurnal, $FLP procese; acum: $(r 20 'p=$(pgrep -x findmylocateagent | head -1); [ -n "$p" ] && echo "pid $p, rss $(ps -o rss= -p $p | tr -d " ") KB" || echo "nu rulează"')"
if [ "$KFW" -gt 0 ]; then inf "GG-ISS-053: kernelul a oprit findmylocateagent de $KFW ori în fereastra de după AOT ($(kl w | grep -a "\[findmylocateagent\]" | grep -a -o '[0-9]*KB' | tr '\n' ' '))"
elif [ "$FLN" -gt 0 ]; then inf "GG-ISS-053: findmylocateagent a rulat în fereastra de după AOT ($FLP procese) și kernelul nu l-a oprit"
else inf "GG-ISS-053: findmylocateagent nu a rulat în fereastra de după AOT (0 opriri, dar fără dovadă că a pornit)"; fi
inf "findmylocateagent: $KF opriri de la pornire ($((KF-KFW)) înainte de sfârșitul AOT, când rula fără cache); modelmanagerd: $KMM de la pornire, $KMW în fereastră"
if [ -n "$MMD" ]; then KMD=$(grep -a 'killing_specific_process' "$KM" | awk -v w="$MMD" 'substr($0,1,19) >= w' | grep -a -c '\[modelmanagerd\]')
  [ "$KMD" = 0 ] && ok "modelmanagerd: 0 opriri de memorie după dezactivare ($MMD)" || ko "modelmanagerd: $KMD opriri după dezactivare"; fi
echo "=== pas 4: rapoarte de crash"
VR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S12-D/proba0 2>/dev/null")
printf '%s\n' "$VR" | grep ips | sed 's#.*/#    #'
for p in sharingd AirDropUIAgent Weather ControlCenter MTLCompilerService Preview Finder FindMy; do k=$(printf '%s\n' "$VR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi în probă" || ko "$p: $k căderi în probă"; done
LR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s12-tb 2>/dev/null")
echo "  rapoarte de la pornire: $(printf '%s\n' "$LR" | grep -c ips)"; printf '%s\n' "$LR" | grep ips | sed 's#.*/#    #' | head -25
for p in sharingd AirDropUIAgent ControlCenter MTLCompilerService symptomsd WindowServer loginwindow WallpaperAgent Dock Weather bluetoothd rapportd; do
  k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi de la pornire" || ko "$p: $k căderi de la pornire"
done
XM=$(rs 120 <<'RS'
n=0; m=0; u=0
for f in $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s12-tb 2>/dev/null); do
  n=$((n+1)); if [ -r "$f" ]; then grep -a -q -E '_xpc_api_misuse|XPC API Misuse' "$f" && { m=$((m+1)); echo "F ${f##*/}"; }; else u=$((u+1)); fi
done
echo "N $n $m $u"
RS
)
read -r _ XN XMM XMU <<< "$(printf '%s\n' "$XM" | grep '^N ' | tail -1)"
printf '%s\n' "$XM" | grep '^F ' | sed 's/^F /    _xpc_api_misuse: /'
if [ -z "${XN:-}" ]; then nv "_xpc_api_misuse: căutarea în rapoartele de crash nu a răspuns"
elif [ "$XMM" = 0 ]; then ok "0 rapoarte _xpc_api_misuse de la pornire (libxpc n-a oprit niciun proces; $XN rapoarte, $XMU necitibile fără sudo)"
else ko "$XMM rapoarte _xpc_api_misuse de la pornire (libxpc a oprit procese)"; fi
for p in findmylocateagent searchpartyuseragent modelmanagerd logd_reporter; do k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); inf "$p: $k căderi de la pornire (informativ: GG-ISS-053 / GG-ISS-063)"; done
for f in $(printf '%s\n' "$LR" | grep -E '/(sharingd|AirDropUIAgent|Weather|ControlCenter|MTLCompilerService|findmylocateagent|searchpartyuseragent|modelmanagerd|logd_reporter)[-_.][^/]*\.ips$' | head -12); do "${SCP[@]}" "$T:$f" "$DG/" 2>/dev/null; done
for f in "$DG"/findmylocateagent*.ips; do [ -f "$f" ] || continue
  rip=$(tr -d ' \n' < "$f" | grep -a -o '"rip":{"value":[0-9]*' | head -1 | grep -o '[0-9]*$'); rax=$(tr -d ' \n' < "$f" | grep -a -o '"rax":{"value":[0-9]*' | head -1 | grep -o '[0-9]*$')
  [ -n "$rip" ] && inf "$(basename "$f"): rip 0x$(printf '%x' "$rip") ($([ $((rip % 4096)) = 0 ] && echo 'început de pagină' || echo "+0x$(printf '%x' $((rip % 4096))) în pagină")), rax ${rax:+0x$(printf '%x' "$rax")}"
done

echo "=== pas 5: jurnalul (garda de meniuri, meniuri, ARCHIVE, PLANWORD, STACKWORDS, K1, CPUGUARD) și colectarea"
rs 300 "'$BS'" > "$DG/gg-linii.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD" OR eventMessage CONTAINS "GG_HAO_STACKWORDS" OR eventMessage CONTAINS "GG_E_KEPLER"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -E 'GG_HAO_PLANWORD|GG_HAO_STACKWORDS|GG_E_KEPLER' | head -3000
RS
J="$DG/gg-linii.txt"
echo "  linii GG: $(grep -a -c . "$J")"; grep -a -o -E 'GG_HAO_PLANWORD( r2)?|GG_HAO_STACKWORDS r5|GG_WEATHER_ASTC [a-z_]+|GG_CPUGUARD [a-z_]+( r2)?' "$J" | sort | uniq -c | sed 's/^/    /'
n1=$(grep -a 'GG_HAO_PLANWORD site=' "$J" | grep -a -c .); n2=$(grep -a -c 'GG_HAO_PLANWORD r2 ' "$J")
if [ "$n1$n2" = 00 ]; then ok "PLANWORD: 0 linii de la pornire (garda scoasă, GG-ISS-067 fără alarme)"
else ko "PLANWORD: r1 $n1, r2 $n2 linii de la pornire (trebuia 0)"; fi
rs 300 "'$BS'" > "$DG/meniuri.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "Failed to trigger menu action" OR eventMessage CONTAINS "canBecomeKeyWindow" OR eventMessage CONTAINS "when notifying of layout updates"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -v '^Timestamp' | head -2000
RS
nm=$(grep -a -c 'Failed to trigger menu action' "$DG/meniuri.txt"); ng=$(grep -a -c 'canBecomeKeyWindow' "$DG/meniuri.txt")
rs 300 "'$BS'" > "$DG/garda-meniuri.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_MENUGUARD"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a 'GG_MENUGUARD' | head -5000
RS
GMF="$DG/garda-meniuri.txt"; FP=$(r 20 'pgrep -x Finder | head -1')
nga=$(grep -a -c 'GG_MENUGUARD armed r1' "$GMF"); ngc=$(grep -a -c 'GG_MENUGUARD cancel step=1' "$GMF"); ng2=$(grep -a -c 'GG_MENUGUARD cancel step=2' "$GMF"); ngg=$(grep -a -c 'GG_MENUGUARD give_up' "$GMF")
inf "garda de meniuri: armată în $nga procese; procese: $(grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -o -E '[A-Za-z0-9_. -]+\[[0-9]+:' | sed 's/\[.*//' | sort -u | head -20 | tr '\n' ',')"
grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -q -E "pid=$FP( |$)|Finder\[" && ok "garda de meniuri armată în Finder (pid ${FP:-?}, bucla de meniu agățată: $(grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -E "pid=$FP( |$)|Finder\[" | grep -a -o 'loop=[01]' | head -1))" || ko "garda de meniuri nu apare armată în Finder (pid ${FP:-?})"
grep -a -q 'GG_MENUGUARD first_visible' "$GMF" && inf "garda vede meniurile reale: $(grep -a 'GG_MENUGUARD first_visible' "$GMF" | head -1 | grep -a -o -E '[A-Za-z0-9_. -]+\[[0-9]+:|after_ms=[0-9]+|L101' | tr '\n' ' ')"
if [ "$nm" = 0 ] && [ "$ngc" = 0 ]; then ok "GG-ISS-070: 0 „Failed to trigger menu action” și 0 intervenții ale gărzii de la pornire"
elif [ "$ngc" -gt 0 ] && [ "$ngg" = 0 ]; then inf "GG-ISS-070: defectul a apărut și garda l-a închis de $ngc ori (pas 2: $ng2); „Failed to trigger”: $nm; dovezile (ferestre WindowServer + AppKit) în $GMF"
  ok "GG-ISS-070: nicio sesiune de meniu rămasă agățată (renunțări 0)"
else ko "GG-ISS-070: $nm „Failed to trigger menu action”, intervenții $ngc, renunțări $ngg (primul eșec: $(grep -a -m1 'Failed to trigger menu action' "$DG/meniuri.txt" | cut -c1-23))"; fi
inf "GG-ISS-070: $ng linii canBecomeKeyWindow, $(grep -a -c 'when notifying of layout updates' "$DG/meniuri.txt") „No connection … layout updates” de la pornire"
if grep -a 'Weather' "$J" | grep -a -q 'GG_WEATHER_ASTC logical_format=212'; then ok "K1h: Vremea primește pixelFormat 212 pentru dalele hărții"
else inf "K1h: nicio linie logical_format=212 din Vremea în jurnal"; fi
grep -a -q 'GG_CPUGUARD armed r2' "$J" && ok "CPUGUARD r2 armat" || inf "CPUGUARD: linia „armed r2” nu apare în jurnal"
nf=$(grep -a -c -E 'GG_CPUGUARD ms_(library|object|pipeline)_failed' "$J"); [ "$nf" = 0 ] && ok "CPUGUARD: 0 eșecuri ale căii multisample pe GPU" || ko "CPUGUARD: $nf eșecuri ale căii multisample pe GPU"
rs 300 "'$BS'" > "$DG/air-i16.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_KEPLER_AIR_I16"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a 'GG_KEPLER_AIR_I16' | head -5000
RS
nia=$(grep -a -c 'GG_KEPLER_AIR_I16 armed r1' "$DG/air-i16.txt"); nil=$(grep -a -c 'GG_KEPLER_AIR_I16 r1 legalized' "$DG/air-i16.txt"); nir=$(grep -a -c 'GG_KEPLER_AIR_I16 r1 refused' "$DG/air-i16.txt")
[ "$nia" -gt 0 ] && ok "AIR-I16 armat în $nia procese de la pornire" || ko "AIR-I16: nicio linie „armed r1” în jurnal (K1n nu s-a armat în procesele GUI)"
[ "$nir" = 0 ] && ok "AIR-I16: 0 funcții refuzate de la pornire ($nil legalizate)" || ko "AIR-I16: $nir funcții refuzate ($nil legalizate): $(grep -a -m3 'GG_KEPLER_AIR_I16 r1 refused' "$DG/air-i16.txt" | cut -c1-200 | tr '\n' ' ')"
rs 300 "'$BS'" > "$DG/texview.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_TEXVIEW"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a 'GG_TEXVIEW' | head -3000
RS
ntv=$(grep -a -c 'GG_TEXVIEW view' "$DG/texview.txt"); ntr=$(grep -a -c 'GG_TEXVIEW refused' "$DG/texview.txt")
inf "TEXVIEW (doar citire): $ntv vederi generice făcute, $ntr refuzate de la pornire; pe procese: $(grep -a -o -E '[A-Za-z0-9_.]+\[[0-9]+:' "$DG/texview.txt" | sed 's/\[.*//' | sort | uniq -c | sort -rn | head -8 | tr -s ' ' | tr '\n' ',')"
rs 300 "'$BS'" > "$DG/arhiva-garda.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_E_R2_ARCHIVE" OR eventMessage CONTAINS "GG_E_R5I_ARCHIVE"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -E 'GG_E_R2_ARCHIVE|GG_E_R5I_ARCHIVE' | head -3000
RS
naa=$(grep -a -c 'GG_E_R2_ARCHIVE' "$DG/arhiva-garda.txt"); nai=$(grep -a -c '(libhao_identity.dylib).*GG_E_R2_ARCHIVE' "$DG/arhiva-garda.txt"); nr5=$(grep -a -c 'GG_E_R5I_ARCHIVE' "$DG/arhiva-garda.txt")
[ "$nr5" = 0 ] && ok "ARCHIVE (acceptanța diferențială r5i): 0 linii GG_E_R5I_ARCHIVE — garda adaptorului confirmată peste tot, niciun provider neadmis" \
  || ko "ARCHIVE: $nr5 linii GG_E_R5I_ARCHIVE (garda adaptorului neconfirmată sau provider neadmis): $(grep -a 'GG_E_R5I_ARCHIVE' "$DG/arhiva-garda.txt" | grep -a -o -E '[A-Za-z0-9_. -]+\[[0-9]+:|unconfirmed variant=[0-9]+|provider_not_admitted' | sort | uniq -c | head -6 | tr -s ' ' | tr '\n' ',')"
[ "$nai" = 0 ] && ok "ARCHIVE: 0 linii din copia identității (scoasă)" || ko "ARCHIVE: $nai linii din copia identității (trebuia 0)"
[ "$naa" -gt 0 ] && ok "ARCHIVE: garda adaptorului activă ($naa linii GG_E_R2_ARCHIVE de la pornire)" || inf "ARCHIVE: nicio linie GG_E_R2_ARCHIVE de la pornire (nicio aplicație n-a folosit încă arhive Metal)"
rs 120 "'$W0S'" > "$DG/findmy-fereastra.txt" <<'RS'
log show --start "$1" --style compact --predicate 'process == "findmylocateagent"' 2>/dev/null | tail -3000
RS
r 30 "ls -lt ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | head -40" > "$DG/ips-lista.txt"
for f in "$DG"/*; do echo "  $(basename "$f"): $(wc -l < "$f" | tr -d ' ') linii"; done
inf "colectarea: $DG"
r 20 "mkdir -p ~/Developer/GG-S12-D; mv ~/Downloads/$FI ~/Developer/GG-S12-D/ 2>/dev/null; rm -rf ~/Developer/GG-S12-D; rm -f /tmp/gg-s12-tb" >/dev/null
mv "$HOME/Downloads/${FM:-niciunul}" "$DG/" 2>/dev/null
mv "$HOME/Desktop/$FI" "$DG/" 2>/dev/null; inf "fișierul de probă AirDrop de pe iMac mutat în $DG; copia de pe MacBook ștearsă"
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S12: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S12_ISS068: iMac PairVerify reușite $NC, ExecuteDistributedTargetError $NE, alte erori $((NPE-NE)); MacBook rapportd apeluri $MS, threw $MT (fereastra $MTW), not codable $MN; XPC-USERSESSION $NUS linii, tabel plin $NLA; _xpc_api_misuse ${XMM:-?}"
echo "GG_S12_ISS071: log stream ${LS:-?}"
echo "GG_S12_ISS069: AIR-I16 armat $nia, legalizate $nil, refuzate $nir; GG_S12_ISS070: menu action eșuate $nm, intervenții $ngc; GG_S12_ISS053: findmylocateagent $KFW după AOT; modelmanagerd după dezactivare ${KMD:-?}"
echo "GG_S12_DUPA=$V  (snapshot ${SNAP:0:8}; libhao L10 $L10SHA8; K1n a9e66d03; r5i 68cacc08)"
echo "GG_S12_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
