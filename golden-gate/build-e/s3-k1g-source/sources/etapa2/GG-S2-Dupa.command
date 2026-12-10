#!/bin/bash
# GG-S2-Dupa — acceptanța etapei 2 (camera), după pornirea MacBook-ului din GG-S2-Instalare (identitatea r5f în snapshotul nou
# GG-SNAPSHOT-S2 + Cryptex S2 cu garda GG-LEGACY-GL-TSD-GUARD r4). Rulează pe iMac; MacBook-ul e găsit singur (GG-RETEA/gg-macbook.sh).
# Parola MacBook-ului se cere cel mult o dată pentru SSH. Fără sudo pe MacBook, nimic instalat, nimic șters. Doar ce s-a schimbat:
#   pas 0 (≤20 s)  ce a pornit: snapshotul nou S2, identitatea r5f a0a3a1af, libhao 17cf46cb, K1f a2a23150, ingress c79544cf,
#                  rootul libGGMetalABI ABSENT
#   pas 1 (≤20 s)  Cryptex: UUID-ul cache-ului montat = cel construit de GG-S2-Construire
#   pas 2 (Alex)   2 întrebări: camera (Photo Booth ~2 min + FaceTime, ⌘Q, pastila verde dispare — GG-ISS-028/043) și fundalul
#                  (regresia GG-ISS-051); apoi 3 minute de așteptare (căderea cmio venea la 1–3 min după oprirea camerei)
#   pas 3 (≤30 s)  rapoarte de crash în timpul probei și de la pornire (camera, WindowServer, fundal, Dock, Safari)
#   pas 4 (≤200 s) jurnal: GG_E_GLPIN (INSTALLED/GUARDED/NEUTRALIZED) pe proces, mai ales în registerassistantservice
# Linia finală: GG_S2_DUPA=PASS|FAIL (FAIL dacă orice pas are FAIL).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
OUT="$R/rapoarte/Dupa-S2-$(date +%Y%m%d-%H%M%S).txt"; PY=/opt/local/bin/python3.14
TXJ="$G/GG-SNAPSHOT-S2/GG-S2-tranzactie.json"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s2dupa-%C"
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S2_DUPA start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_S2_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S2-D; mkdir -p ~/Developer/GG-S2-D' >/dev/null

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $(date -r "${BOOT:-0}" '+%F %T'); snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S2 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S2 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
[ "$(h /usr/lib/hao/libhao_identity.dylib)" = a0a3a1af ] && ok "identitatea r5f a0a3a1af activă (admite adaptorul S2 17B4A9E9)" || ko "libhao_identity: $(h /usr/lib/hao/libhao_identity.dylib) (așteptat r5f a0a3a1af)"
[ "$(h /usr/lib/hao/libhao.dylib)" = 17cf46cb ] && ok "libhao 17cf46cb neschimbat (runtime-ul mandatului)" || ko "libhao.dylib: $(h /usr/lib/hao/libhao.dylib) (așteptat 17cf46cb)"
[ "$(h /usr/lib/hao/libGGKeplerFramebuffer.dylib)" = a2a23150 ] && ok "K1f-ds4 a2a23150 neschimbat" || ko "libGGKeplerFramebuffer: $(h /usr/lib/hao/libGGKeplerFramebuffer.dylib) (așteptat a2a23150)"
[ "$(h /usr/lib/hao/libGGMetalABIIngress.dylib)" = c79544cf ] && ok "ingress c79544cf neschimbat" || ko "libGGMetalABIIngress.dylib: $(h /usr/lib/hao/libGGMetalABIIngress.dylib) (așteptat c79544cf)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"

echo "=== pas 1: Cryptex"
PC=$(ls -t "$R"/rapoarte/Construire-S2-*.txt 2>/dev/null | while read -r f; do grep -q '\] GG_S2_CONSTRUIRE=PASS' "$f" && { echo "$f"; break; }; done)
RUN=$(sed -n 's/.*GG_S2_CONSTRUIRE start .* dosar: //p' "$PC" 2>/dev/null | head -1)
CU=$(jv "$RUN/readback.json" cache_uuid.new | tr -d '-' | tr A-F a-f)
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
echo "  cache montat: ${MU:-?}; construit: ${CU:-?}"
if [ -z "$CU" ] || [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex (construit=${CU:-?}, montat=${MU:-?})"
elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = cel construit în ${RUN##*/} (adaptorul S2)"; else ko "cache-ul Cryptex montat nu e cel construit în ${RUN##*/}"; fi

echo "=== pas 2: verificările tale pe MacBook"
r 20 'touch ~/Developer/GG-S2-D/cam0' >/dev/null
a=$(ask "Camera: deschide Photo Booth, lasă-l cu imaginea camerei ~2 minute, închide-l cu ⌘Q; apoi deschide FaceTime și închide-l cu ⌘Q. Ai avut imagine, s-au închis normal și pastila verde a camerei a dispărut din bara de meniu?")
case "$a" in d*) ok "camera: Photo Booth + FaceTime, ⌘Q, pastila verde dispare (Alex; GG-ISS-043)";; n*) ko "camera: Alex raportează o problemă";; *) nv "camera (Photo Booth + FaceTime)";; esac
a=$(ask "Fundalul desktopului se vede normal (nu e gri)?")
case "$a" in d*) ok "fundal vizibil (Alex; fără regresia GG-ISS-051)";; n*) ko "fundal: Alex raportează ecran gri";; *) nv "fundalul";; esac
echo "  aștept 3 minute: căderea cmio (GG-ISS-028) venea la 1–3 min după oprirea camerei, la ieșirea unui fir libdispatch"
for i in 1 2 3; do sleep 60; echo "  … $i min"; done

echo "=== pas 3: rapoarte de crash"
CAM=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S2-D/cam0 2>/dev/null")
n=$(printf '%s\n' "$CAM" | grep -c ips); printf '%s\n' "$CAM" | grep ips | sed 's#.*/#    #'
c=$(printf '%s\n' "$CAM" | grep -c -i -E 'cmio|registerassistant')
[ "$c" = 0 ] && ok "com.apple.cmio.registerassistantservice: 0 căderi în probă și în cele 3 minute de după (GG-ISS-028)" || ko "cmio: $c căderi în probă (GG-ISS-028 nereparat)"
o=$(printf '%s\n' "$CAM" | grep -i -E 'FaceTime|Photo ?Booth|avconferenced|VDCAssistant|UVCAssistant|WindowServer|allpaper' | grep -c ips)
[ "$o" = 0 ] && ok "camera/WindowServer/fundal: 0 alte rapoarte în probă" || ko "camera/WindowServer/fundal: $o rapoarte în probă"
L=$(r 30 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s2-tb; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s2-tb 2>/dev/null; rm -f /tmp/gg-s2-tb")
echo "  rapoarte de la pornire: $(printf '%s\n' "$L" | grep -c ips)"; printf '%s\n' "$L" | grep ips | sed 's#.*/#    #' | head -20
for p in com.apple.cmio.registerassistantservice avconferenced WindowServer WallpaperAgent Dock Safari SecurityAgent; do
  k=$(printf '%s\n' "$L" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 crash-uri de la pornire" || ko "$p: $k crash-uri de la pornire"
done
TL=$(r 30 "grep -l '_tlv_bootstrap_error' $(printf '%s\n' "$L" | grep ips | tr '\n' ' ') /dev/null 2>/dev/null | wc -l | tr -d ' '")
[ "${TL:-x}" = 0 ] && ok "zero crash-uri _tlv_bootstrap_error (regresia R6C)" || ko "crash-uri _tlv_bootstrap_error: ${TL:-?}"

echo "=== pas 4: jurnalul gărzii (GG_E_GLPIN)"
J=$(r 200 "log show --start '$(date -r "${BOOT:-0}" '+%F %T')' --style compact --predicate 'eventMessage CONTAINS \"GG_E_GLPIN\"' 2>/dev/null | grep -a 'GG_E_GLPIN'")
echo "  pe tip:"; printf '%s\n' "$J" | grep -a -o 'GG_E_GLPIN [A-Z]*' | sort | uniq -c | sed 's/^/    /'
echo "  pe proces:"; printf '%s\n' "$J" | sed -E 's/.* ([A-Za-z0-9._ -]+)\[[0-9]+:.*GG_E_GLPIN ([A-Z]+).*/\1 \2/' | grep -v GG_E_ | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
printf '%s\n' "$J" | grep -a -E 'registerassistant' | grep -q 'GG_E_GLPIN GUARDED' && ok "registerassistantservice: garda TSD a preluat destructorul driverului GL (GUARDED)" \
  || nv "registerassistantservice: GUARDED nu apare în jurnal (garda poate să nu jurnalizeze în procesele fără cerere GL; criteriul rămâne pasul 3)"
printf '%s\n' "$J" | grep -q 'GG_E_GLPIN DISABLED' && echo "INFO  GLPIN dezactivat prin comutator într-un proces" || true
r 20 'rm -rf ~/Developer/GG-S2-D' >/dev/null
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S2: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S2_DUPA=$V  (Cryptex: ${RUN##*/}; snapshot ${SNAP:0:8})"
echo "GG_S2_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
