#!/bin/bash
# GG-S8-Dupa r3 — acceptanța S8 (libhao L6 1758a308: scoase garda PLANWORD r2 și LOWLIMIT-LAZY, păstrat STACKWORDS r5;
# GG-ISS-070 meniurile Finder, GG-ISS-067 alarmele PLANWORD), după pornirea MacBook-ului din snapshotul nou GG-SNAPSHOT-S8.
# Rulează pe iMac; MacBook-ul e găsit singur (GG-RETEA/gg-macbook.sh). Parola MacBook-ului: doar pentru SSH, dacă o cere; fără sudo.
#   pas 0  ce a pornit: snapshotul S8, libhao L6 1758a308 (fără marcajele PLANWORD și LOWLIMIT), celelalte componente neschimbate;
#          plus, doar citire, identitatea plăcii Wi-Fi/Bluetooth și a driverului SimpleBCM încărcat (pentru profilul MBP91; EFI nu se citește)
#   pas 1  AOT: hao.aot --auto reface cache-urile pentru L6 (marcajul auto-aot.done = generația L6); comanda așteaptă, cel mult 60 min
#   pas 2  (Alex) meniurile Finder; Găsire; AirDrop iMac → MacBook (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 3  GG-ISS-053 (informativ: reparația vine separat): opririle kernelului pe procese, de la pornire și după AOT
#   pas 4  rapoarte de crash de la pornire
#   pas 5  jurnalul: PLANWORD = 0 linii, „Failed to trigger menu action” = 0 de la pornire, STACKWORDS, K1h, CPUGUARD; colectarea
# Revenire: GG-S8-Instalare.command --revenire (discul la iMac). Linia finală: GG_S8_DUPA=PASS|FAIL (FAIL dacă orice pas are FAIL).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S8-$S.txt"; PY=/opt/local/bin/python3.14
TXJ="$G/GG-SNAPSHOT-S8/GG-S8-tranzactie.json"; L6SHA8=1758a308; GEN="libhao c8a4caeee893309185f8d02464790787"; CU=72c64d87de8e31d1a1af5ac8a8a381b8
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s8dupa-%C"
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rs(){ local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; bash -s -- $*" 2>/dev/null; }   # scriptul vine pe stdin (heredoc)
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S8_DUPA r3 start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_S8_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S8-D; mkdir -p ~/Developer/GG-S8-D' >/dev/null

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"'); BS=$(date -r "${BOOT:-0}" '+%F %T')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $BS; snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S8 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S8 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
eq(){ local v; v=$(h "$1"); [ "$v" = "$2" ] && ok "$3 ($2)" || ko "$1: ${v:-lipsă} (așteptat $3 $2)"; }
eq /usr/lib/hao/libhao.dylib "$L6SHA8" "libhao L6 activ (STACKWORDS r5, fără PLANWORD-GUARD și LOWLIMIT)"
eq /usr/lib/hao/libGGKeplerFramebuffer.dylib d879e3c6 "K1h neschimbat"
eq /usr/lib/hao/libhao_identity.dylib 3e5e48fd "identitatea r5h neschimbată"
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
for m in GG_HAO_PLANWORD GG_HAO_LOWLIMIT; do nl=$(r 30 "grep -a -c '$m' /usr/lib/hao/libhao.dylib"); [ "${nl:-x}" = 0 ] && ok "$m nu mai e în libhao-ul pornit (scos în L6)" || ko "$m: ${nl:-?} potriviri în libhao-ul pornit (trebuia scos)"; done
nl=$(r 30 "grep -a -c 'GG_HAO_STACKWORDS r5' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "STACKWORDS r5 e în libhao-ul pornit (reparația GG-ISS-056 păstrată)" || ko "STACKWORDS r5 lipsește din libhao-ul pornit"


echo "=== pas 1: cache-urile AOT pentru L6 (hao.aot --auto, după login)"
r 20 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s8-tb" >/dev/null
mk(){ r 20 'head -1 /private/var/db/hao/auto-aot.done 2>/dev/null'; }
na(){ r 40 "find /private/var/db/hao -maxdepth 1 -name '*.aot' -newer /tmp/gg-s8-tb 2>/dev/null | wc -l | tr -d ' '"; }
M=$(mk); i=0
[ "$M" = "$GEN" ] || echo "  hao.aot reface cache-urile pentru L6 (marcaj acum: ${M:-absent}); aștept, cel mult 60 min, cu o linie pe minut"
while [ "$M" != "$GEN" ] && [ $i -lt 60 ]; do sleep 60; i=$((i+1)); M=$(mk); echo "  [$(date +%H:%M)] cache-uri AOT noi de la pornire: $(na)"; done
if [ "$M" = "$GEN" ]; then AD=$(r 20 'stat -f %m /private/var/db/hao/auto-aot.done'); [ -n "$AD" ] || AD=$(date +%s)
  ok "AOT refăcut pentru L6: $(na) cache-uri noi, gata la $(date -r "$AD" +%T) (marcajul $GEN)"
else AD=$(date +%s); nv "AOT pentru L6 nu s-a terminat în 60 min (marcaj: ${M:-absent}; $(na) cache-uri noi); fereastra de măsură pornește de acum"; fi
W0S=$(date -r "$AD" '+%F %T'); echo "  fereastra de măsură GG-ISS-053 începe la $W0S (după AOT), cel puțin 10 min"

echo "=== pas 2: verificările tale pe MacBook"
r 20 'touch ~/Developer/GG-S8-D/proba0' >/dev/null; P0=$(date '+%F %T')
a=$(ask "Meniurile Finder: cu Finder în față, deschide de câteva ori meniurile Fișier, Editare, Vizualizare, Mergi și alege câte o comandă (ex. Fereastră nouă). Merg toate?")
case "$a" in d*) ok "meniurile Finder merg (Alex)";; n*) ko "meniurile Finder: blocate (Alex; GG-ISS-070)";; *) nv "meniurile Finder";; esac
a=$(ask "Pe MacBook deschide aplicația Găsire (Find My) și las-o deschisă un minut (pornește findmylocateagent). S-a deschis?")
case "$a" in d*) ok "Găsire s-a deschis (Alex)";; n*) inf "Găsire nu s-a deschis (Alex; informativ, măsura de la pasul 3 rămâne)";; *) nv "Găsire";; esac
FI="GG-AirDrop-iMac-$S.bin"
head -c 3145728 /dev/urandom > "$HOME/Desktop/$FI"; HI=$(shasum -a 256 "$HOME/Desktop/$FI" | cut -c1-64)
echo "  fișier de probă pe iMac: ~/Desktop/$FI (3 MB, SHA-256 ${HI:0:16}…)"
a=$(ask "AirDrop iMac → MacBook: pe iMac, clic dreapta pe $FI de pe Desktop → Partajează → AirDrop → MacBook-ul; pe MacBook acceptă dacă întreabă. A ajuns pe MacBook?")
case "$a" in
  d*) GI=""; ACC=$(r 20 'ls ~/Downloads >/dev/null 2>&1 && echo da')
      if [ "$ACC" = da ]; then for i in 1 2 3 4 5 6 7 8 9 10; do GI=$(r 30 "shasum -a 256 ~/Downloads/$FI 2>/dev/null | cut -c1-64"); [ -n "$GI" ] && break; sleep 3; done
        if [ -z "$GI" ]; then ko "AirDrop iMac → MacBook: $FI nu e în Descărcări pe MacBook"
        elif [ "$GI" = "$HI" ]; then ok "AirDrop iMac → MacBook: fișierul a ajuns întreg (SHA-256 identic ${HI:0:16}; GG-ISS-056 rămâne reparat)"
        else ko "AirDrop iMac → MacBook: fișierul a ajuns diferit (${GI:0:16} ≠ ${HI:0:16})"; fi
      else ok "AirDrop iMac → MacBook: fișierul a ajuns (Alex)"; nv "AirDrop iMac → MacBook: SHA-256 (SSH nu are acces la Descărcări pe MacBook)"; fi;;
  n*) ko "AirDrop iMac → MacBook: fișierul nu a ajuns (Alex; regresie GG-ISS-056)";;
  *) nv "AirDrop iMac → MacBook";;
esac
a=$(ask "Vremea pe MacBook: harta mică și harta mare cu precipitații și fundalul animat arată ca înainte?")
case "$a" in d*) ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S7 (Alex)";; n*) ko "Vremea: regresie (Alex)";; *) nv "Vremea";; esac
a=$(ask "Regresii scurte: Control Center se deschide normal, Preview deschide un PDF sau o imagine și Finder → Rețea arată iMac-ul?")
case "$a" in d*) ok "Control Center, Preview și Finder Rețea normale (Alex)";; n*) ko "Control Center, Preview sau Finder Rețea: problemă (Alex)";; *) nv "Control Center / Preview / Finder Rețea";; esac

echo "=== pas 3: GG-ISS-053 — opririle kernelului la limita de memorie (informativ în S8)"
el=$(( $(date +%s) - AD )); if [ $el -lt 600 ]; then echo "  aștept încă $(( (600-el+59)/60 )) min, ca fereastra de după AOT să aibă 10 min"; sleep $((600-el)); fi
DG="$R/rapoarte/S8-diag-$S"; mkdir -p "$DG"; KM="$DG/kernel-mem.txt"
rs 300 "'$BS'" > "$KM" <<'RS'
log show --start "$1" --style compact --predicate 'process == "kernel" AND (eventMessage CONTAINS "killing_specific_process" OR eventMessage CONTAINS "exceeded mem limit" OR eventMessage CONTAINS "high watermark")' 2>/dev/null | grep -a -v '^Timestamp'
RS
kl(){ grep -a 'killing_specific_process' "$KM" | { [ "${1:-}" = w ] && awk -v w="$W0S" 'substr($0,1,19) >= w' || cat; }; }
nk(){ kl "${2:-}" | grep -a -c "\[$1\]"; }
echo "  durata: de la pornire $(( ($(date +%s)-BOOT)/60 )) min; fereastra după AOT $(( ($(date +%s)-AD)/60 )) min"
echo "  opriri de la pornire, pe procese (S6: findmylocateagent 33 în 56 min, modelmanagerd 1):"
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
echo "=== pas 4: rapoarte de crash"
VR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S8-D/proba0 2>/dev/null")
printf '%s\n' "$VR" | grep ips | sed 's#.*/#    #'
for p in sharingd AirDropUIAgent Weather ControlCenter MTLCompilerService Preview Finder FindMy; do k=$(printf '%s\n' "$VR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi în probă" || ko "$p: $k căderi în probă"; done
LR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s8-tb 2>/dev/null")
echo "  rapoarte de la pornire: $(printf '%s\n' "$LR" | grep -c ips)"; printf '%s\n' "$LR" | grep ips | sed 's#.*/#    #' | head -25
for p in sharingd AirDropUIAgent ControlCenter MTLCompilerService symptomsd WindowServer loginwindow WallpaperAgent Dock Weather; do
  k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi de la pornire" || ko "$p: $k căderi de la pornire"
done
for p in findmylocateagent searchpartyuseragent modelmanagerd logd_reporter; do k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); inf "$p: $k căderi de la pornire (informativ: GG-ISS-053 / GG-ISS-063)"; done
for f in $(printf '%s\n' "$LR" | grep -E '/(sharingd|AirDropUIAgent|Weather|ControlCenter|MTLCompilerService|findmylocateagent|searchpartyuseragent|modelmanagerd|logd_reporter)[-_.][^/]*\.ips$' | head -12); do "${SCP[@]}" "$T:$f" "$DG/" 2>/dev/null; done
for f in "$DG"/findmylocateagent*.ips; do [ -f "$f" ] || continue
  rip=$(tr -d ' \n' < "$f" | grep -a -o '"rip":{"value":[0-9]*' | head -1 | grep -o '[0-9]*$'); rax=$(tr -d ' \n' < "$f" | grep -a -o '"rax":{"value":[0-9]*' | head -1 | grep -o '[0-9]*$')
  [ -n "$rip" ] && inf "$(basename "$f"): rip 0x$(printf '%x' "$rip") ($([ $((rip % 4096)) = 0 ] && echo 'început de pagină' || echo "+0x$(printf '%x' $((rip % 4096))) în pagină")), rax ${rax:+0x$(printf '%x' "$rax")}"
done

echo "=== pas 5: jurnalul (PLANWORD, meniuri, STACKWORDS, K1h, CPUGUARD) și colectarea"
rs 300 "'$BS'" > "$DG/gg-linii.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD" OR eventMessage CONTAINS "GG_HAO_STACKWORDS" OR eventMessage CONTAINS "GG_E_KEPLER"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -E 'GG_HAO_PLANWORD|GG_HAO_STACKWORDS|GG_E_KEPLER' | head -3000
RS
J="$DG/gg-linii.txt"
echo "  linii GG: $(grep -a -c . "$J")"; grep -a -o -E 'GG_HAO_PLANWORD( r2)?|GG_HAO_STACKWORDS r5|GG_WEATHER_ASTC [a-z_]+|GG_CPUGUARD [a-z_]+( r2)?' "$J" | sort | uniq -c | sed 's/^/    /'
n1=$(grep -a 'GG_HAO_PLANWORD site=' "$J" | grep -a -c .); n2=$(grep -a -c 'GG_HAO_PLANWORD r2 ' "$J")
if [ "$n1$n2" = 00 ]; then ok "PLANWORD: 0 linii de la pornire (garda scoasă, GG-ISS-067 fără alarme)"
else ko "PLANWORD: r1 $n1, r2 $n2 linii de la pornire (în L6 trebuia 0)"; fi
rs 300 "'$BS'" > "$DG/meniuri.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "Failed to trigger menu action" OR eventMessage CONTAINS "canBecomeKeyWindow" OR eventMessage CONTAINS "when notifying of layout updates"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -v '^Timestamp' | head -2000
RS
nm=$(grep -a -c 'Failed to trigger menu action' "$DG/meniuri.txt"); ng=$(grep -a -c 'canBecomeKeyWindow' "$DG/meniuri.txt")
[ "$nm" = 0 ] && ok "GG-ISS-070: 0 „Failed to trigger menu action” de la pornire" || ko "GG-ISS-070: $nm „Failed to trigger menu action” de la pornire (primul: $(grep -a -m1 'Failed to trigger menu action' "$DG/meniuri.txt" | cut -c1-23))"
inf "GG-ISS-070: $ng linii canBecomeKeyWindow, $(grep -a -c 'when notifying of layout updates' "$DG/meniuri.txt") „No connection … layout updates” de la pornire"
if grep -a 'Weather' "$J" | grep -a -q 'GG_WEATHER_ASTC logical_format=212'; then ok "K1h: Vremea primește pixelFormat 212 pentru dalele hărții"
else inf "K1h: nicio linie logical_format=212 din Vremea în jurnal"; fi
grep -a -q 'GG_CPUGUARD armed r2' "$J" && ok "CPUGUARD r2 armat" || inf "CPUGUARD: linia „armed r2” nu apare în jurnal"
nf=$(grep -a -c -E 'GG_CPUGUARD ms_(library|object|pipeline)_failed' "$J"); [ "$nf" = 0 ] && ok "CPUGUARD: 0 eșecuri ale căii multisample pe GPU" || ko "CPUGUARD: $nf eșecuri ale căii multisample pe GPU"
rs 300 "'$BS'" > "$DG/texview.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_TEXVIEW"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a 'GG_TEXVIEW' | head -3000
RS
ntv=$(grep -a -c 'GG_TEXVIEW view' "$DG/texview.txt"); ntr=$(grep -a -c 'GG_TEXVIEW refused' "$DG/texview.txt")
inf "TEXVIEW (pentru S9, doar citire): $ntv vederi generice făcute, $ntr refuzate de la pornire; pe procese: $(grep -a -o -E '[A-Za-z0-9_.]+\[[0-9]+:' "$DG/texview.txt" | sed 's/\[.*//' | sort | uniq -c | sort -rn | head -8 | tr -s ' ' | tr '\n' ',')"
rs 300 "'$BS'" > "$DG/arhiva-garda.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_E_R2_ARCHIVE"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a 'GG_E_R2_ARCHIVE' | head -3000
RS
nai=$(grep -a -c '(libhao_identity.dylib)' "$DG/arhiva-garda.txt"); naa=$(grep -a -c . "$DG/arhiva-garda.txt")
inf "garda arhivei (pentru S9, doar citire): $naa linii GG_E_R2_ARCHIVE de la pornire, din care $nai din copia din identitate (libhao_identity); procese cu copia identității: $(grep -a '(libhao_identity.dylib)' "$DG/arhiva-garda.txt" | grep -a -o -E '[A-Za-z0-9_.]+\[[0-9]+:' | sed 's/\[.*//' | sort | uniq -c | sort -rn | head -6 | tr -s ' ' | tr '\n' ',')"
rs 120 "'$W0S'" > "$DG/findmy-fereastra.txt" <<'RS'
log show --start "$1" --style compact --predicate 'process == "findmylocateagent"' 2>/dev/null | tail -3000
RS
r 30 "ls -lt ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | head -40" > "$DG/ips-lista.txt"
for f in "$DG"/*; do echo "  $(basename "$f"): $(wc -l < "$f" | tr -d ' ') linii"; done
inf "colectarea: $DG"
r 20 "mkdir -p ~/Developer/GG-S8-D; mv ~/Downloads/$FI ~/Developer/GG-S8-D/ 2>/dev/null; rm -rf ~/Developer/GG-S8-D; rm -f /tmp/gg-s8-tb" >/dev/null
mv "$HOME/Desktop/$FI" "$DG/" 2>/dev/null; inf "fișierul de probă AirDrop de pe iMac mutat în $DG; copia de pe MacBook ștearsă"
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S8: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S8_ISS070: menu action eșuate $nm; PLANWORD $((n1+n2)); GG_S8_ISS053: findmylocateagent opriri $KFW după AOT, $KF de la pornire"
echo "GG_S8_DUPA=$V  (snapshot ${SNAP:0:8}; L6 $L6SHA8)"
echo "GG_S8_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
