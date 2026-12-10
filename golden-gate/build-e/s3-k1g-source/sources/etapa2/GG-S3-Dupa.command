#!/bin/bash
# GG-S3-Dupa — acceptanța etapei S3, după pornirea MacBook-ului din GG-S3-Instalare (identitatea r5g + libhao L1 în snapshotul nou
# GG-SNAPSHOT-S3 + Cryptex S3: adaptorul F68F36C2 cu GLPIN r5, garda compilatorului r1c, GG-LIVE-LIBSYSTEM r2, DIAG-QUIET r1). Rulează pe iMac; MacBook-ul
# e găsit singur (GG-RETEA/gg-macbook.sh). Parola MacBook-ului: o dată pentru SSH, o dată pentru sudo (doar la pasul 1b, prin stdin).
#   pas 0 (≤20 s)  ce a pornit: snapshotul nou S3, identitatea r5g dccce48d, libhao L1 fbafeff5, K1f a2a23150, ingress c79544cf,
#                  rootul libGGMetalABI ABSENT
#   pas 1 (≤20 s)  Cryptex: UUID-ul cache-ului montat = cel construit de GG-S3-Construire
#   pas 1b (~1 min) fișierul de șiruri al jurnalului pentru cache-ul S3 (GG-ISS-057, sistemic pentru fiecare cache): verificat pe iMac
#                  față de familia S3, copiat, instalat în /private/var/db/uuidtext/dsc (root:wheel 0644) cu sudo -S
#                  (revenire: sudo rm /private/var/db/uuidtext/dsc/<UUID>)
#   pas 2 (Alex)   camera (Photo Booth ~2 min + FaceTime, ⌘Q, pastila verde — ISS-028/043), Vremea (~1 min, cu harta — ISS-052),
#                  fundalul; apoi 3 minute de așteptare (cmio cădea la 1–3 min după oprirea camerei)
#   pas 3 (≤30 s)  rapoarte de crash: cmio, MTLCompilerService (Vremea), camera/WindowServer/fundal, de la pornire
#   pas 4 (≤200 s) jurnal: GG_E_GLPIN pe proces; GG_E_COMPILER_GUARD (ARMED/CONTAINED = captura cererii care provoacă GPF-ul)
# Linia finală: GG_S3_DUPA=PASS|FAIL (FAIL dacă orice pas are FAIL).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S3-$S.txt"; PY=/opt/local/bin/python3.14
TXJ="$G/GG-SNAPSHOT-S3/GG-S3-tranzactie.json"; UT="$R/jurnal/gg_dsc_uuidtext.py"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s3dupa-%C"
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S3_DUPA start $(date '+%F %T')"
PC=$(ls -t "$R"/rapoarte/Construire-S3-*.txt 2>/dev/null | while read -r f; do grep -q '\] GG_S3_CONSTRUIRE=PASS' "$f" && { echo "$f"; break; }; done)
RUN=$(sed -n 's/.*GG_S3_CONSTRUIRE start .* dosar: //p' "$PC" 2>/dev/null | head -1)
CUU=$(jv "$RUN/readback.json" cache_uuid.new | tr -d '-' | tr a-f A-F); CU=$(echo "$CUU" | tr A-F a-f)
[ ${#CUU} = 32 ] || { echo "STOP: nu găsesc familia S3 construită (${RUN:-?})"; exit 1; }
gg_mb_gaseste "$T" || { echo "GG_S3_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S3-D; mkdir -p ~/Developer/GG-S3-D' >/dev/null

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $(date -r "${BOOT:-0}" '+%F %T'); snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S3 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S3 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
[ "$(h /usr/lib/hao/libhao_identity.dylib)" = dccce48d ] && ok "identitatea r5g dccce48d activă (admite adaptorul S3 F68F36C2)" || ko "libhao_identity: $(h /usr/lib/hao/libhao_identity.dylib) (așteptat r5g dccce48d)"
[ "$(h /usr/lib/hao/libhao.dylib)" = fbafeff5 ] && ok "libhao L1 fbafeff5 activ (06..21)" || ko "libhao.dylib: $(h /usr/lib/hao/libhao.dylib) (așteptat L1 fbafeff5)"
[ "$(h /usr/lib/hao/libGGKeplerFramebuffer.dylib)" = a2a23150 ] && ok "K1f-ds4 a2a23150 neschimbat" || ko "libGGKeplerFramebuffer: $(h /usr/lib/hao/libGGKeplerFramebuffer.dylib) (așteptat a2a23150)"
[ "$(h /usr/lib/hao/libGGMetalABIIngress.dylib)" = c79544cf ] && ok "ingress c79544cf neschimbat" || ko "libGGMetalABIIngress.dylib: $(h /usr/lib/hao/libGGMetalABIIngress.dylib) (așteptat c79544cf)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"

echo "=== pas 1: Cryptex"
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
echo "  cache montat: ${MU:-?}; construit: $CU"
if [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex montat"
elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = cel construit în ${RUN##*/} (adaptorul S3)"; else ko "cache-ul Cryptex montat nu e cel construit în ${RUN##*/}"; fi

echo "=== pas 1b: fișierul de șiruri al jurnalului pentru cache-ul S3 (GG-ISS-057)"
DSC="$RUN/dsc/$CUU"
if [ "$(shasum -a 256 "$UT" 2>/dev/null | cut -c1-8)" != f0ef7f7c ] || [ ! -f "$DSC" ]; then ko "unealta uuidtext (f0ef7f7c) sau fișierul $DSC lipsește"
else
  /usr/bin/python3 -I "$UT" verify "$RUN/family/dyld_shared_cache_x86_64" "$DSC" 2>&1 | tail -2 | sed 's/^/  /' > "/tmp/gg-s3d-v-$$.txt"; cat "/tmp/gg-s3d-v-$$.txt"
  if ! grep -q 'verify .*: PASS' "/tmp/gg-s3d-v-$$.txt"; then ko "fișierul de șiruri nu descrie familia S3; nu se instalează"
  elif [ "$MU" != "$CU" ]; then ko "cache-ul montat nu e S3; fișierul de șiruri nu se instalează"
  elif [ -n "$(r 20 "ls /private/var/db/uuidtext/dsc/$CUU 2>/dev/null")" ]; then ok "fișierul de șiruri S3 există deja pe MacBook ($(h /private/var/db/uuidtext/dsc/$CUU))"
  else
    "${SCP[@]}" "$DSC" "$T:Developer/GG-S3-D/" || ko "copierea fișierului de șiruri pe MacBook"
    LS=$(shasum -a 256 "$DSC" | cut -c1-8); RS=$(h "~/Developer/GG-S3-D/$CUU")
    if [ "$LS" != "$RS" ]; then ko "copia fișierului de șiruri diferă (iMac $LS, MacBook ${RS:-?})"
    else
      PW=""; sok=0
      for n in 1 2 3; do
        printf '%s' "  >>> Parola MacBook-ului pentru sudo (nu se afișează) + Enter: " > /dev/tty
        IFS= read -r -s PW < /dev/tty; echo > /dev/tty
        if printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > "/tmp/gg-s3d-s-$$.txt" 2>&1; then sok=1; echo "  sudo -S: parola acceptată"; break; fi
        echo "  sudo -S a refuzat (încercarea $n): $(tr -d '\r' < "/tmp/gg-s3d-s-$$.txt" | head -2 | tr '\n' ' ')"
      done
      if [ $sok = 1 ]; then
        printf '%s\n' "$PW" | perl -e 'alarm 120; exec @ARGV' "${SSH[@]}" "sudo -S -p '' /usr/bin/install -m 0644 -o root -g wheel \"\$HOME/Developer/GG-S3-D/$CUU\" /private/var/db/uuidtext/dsc/$CUU" > "/tmp/gg-s3d-s-$$.txt" 2>&1
        echo "  instalarea: rc=$? $(tr -d '\r' < "/tmp/gg-s3d-s-$$.txt" | head -2 | tr '\n' ' ')"
        IS=$(r 20 "ls -l /private/var/db/uuidtext/dsc/$CUU | awk '{print \$1, \$3\":\"\$4}'; shasum -a 256 /private/var/db/uuidtext/dsc/$CUU | cut -c1-8" | tr '\n' ' ')
        case "$IS" in "-rw-r--r-- root:wheel $LS"*) ok "fișierul de șiruri S3 instalat: /private/var/db/uuidtext/dsc/$CUU root:wheel 0644, sha $LS (revenire: sudo rm acel fișier)";;
          *) ko "fișierul de șiruri S3: instalarea nu se verifică ($IS)";; esac
      else ko "sudo nu a acceptat parola de 3 ori; fișierul de șiruri nu s-a instalat"; fi
      PW=""; unset PW
    fi
  fi
  rm -f "/tmp/gg-s3d-v-$$.txt" "/tmp/gg-s3d-s-$$.txt"
fi

echo "=== pas 2: verificările tale pe MacBook"
r 20 'touch ~/Developer/GG-S3-D/cam0' >/dev/null
a=$(ask "Camera: deschide Photo Booth, lasă-l cu imaginea camerei ~2 minute, închide-l cu ⌘Q; apoi deschide FaceTime și închide-l cu ⌘Q. Ai avut imagine, s-au închis normal și pastila verde a camerei a dispărut din bara de meniu?")
case "$a" in d*) ok "camera: Photo Booth + FaceTime, ⌘Q, pastila verde dispare (Alex; GG-ISS-043)";; n*) ko "camera: Alex raportează o problemă";; *) nv "camera (Photo Booth + FaceTime)";; esac
r 20 'touch ~/Developer/GG-S3-D/vreme0' >/dev/null
a=$(ask "Vremea: deschide aplicația Vremea, stai ~1 minut (derulează, deschide harta), apoi închide-o cu ⌘Q. S-a afișat și a mers normal?")
case "$a" in d*) ok "Vremea afișată și folosită normal (Alex; GG-ISS-052)";; n*) ko "Vremea: Alex raportează o problemă";; *) nv "Vremea";; esac
a=$(ask "Fundalul desktopului se vede normal (nu e gri)?")
case "$a" in d*) ok "fundal vizibil (Alex; fără regresia GG-ISS-051)";; n*) ko "fundal: Alex raportează ecran gri";; *) nv "fundalul";; esac
echo "  aștept 3 minute: căderea cmio (GG-ISS-028) venea la 1–3 min după oprirea camerei"
for i in 1 2 3; do sleep 60; echo "  … $i min"; done

echo "=== pas 3: rapoarte de crash"
CAM=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S3-D/cam0 2>/dev/null")
printf '%s\n' "$CAM" | grep ips | sed 's#.*/#    #'
c=$(printf '%s\n' "$CAM" | grep -c -i -E 'cmio|registerassistant')
[ "$c" = 0 ] && ok "com.apple.cmio.registerassistantservice: 0 căderi în probă și în cele 3 minute de după (GG-ISS-028)" || ko "cmio: $c căderi în probă (GG-ISS-028 nereparat)"
VR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-S3-D/vreme0 2>/dev/null")
m=$(printf '%s\n' "$VR" | grep -c '/MTLCompilerService[-_.]')
[ "$m" = 0 ] && ok "MTLCompilerService: 0 căderi de la deschiderea Vremii (GG-ISS-052; pe S2: 11 în 18 s)" || ko "MTLCompilerService: $m căderi de la deschiderea Vremii"
w=$(printf '%s\n' "$VR" | grep -c -E '/Weather[-_.]')
[ "$w" = 0 ] && ok "Vremea: 0 căderi" || ko "Vremea: $w căderi"
o=$(printf '%s\n' "$CAM" | grep -i -E 'FaceTime|Photo ?Booth|avconferenced|VDCAssistant|UVCAssistant|WindowServer|allpaper' | grep -c ips)
[ "$o" = 0 ] && ok "camera/WindowServer/fundal: 0 alte rapoarte în probă" || ko "camera/WindowServer/fundal: $o rapoarte în probă"
L=$(r 30 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s3-tb; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s3-tb 2>/dev/null; rm -f /tmp/gg-s3-tb")
echo "  rapoarte de la pornire: $(printf '%s\n' "$L" | grep -c ips)"; printf '%s\n' "$L" | grep ips | sed 's#.*/#    #' | head -25
for p in com.apple.cmio.registerassistantservice MTLCompilerService avconferenced WindowServer WallpaperAgent Dock Safari SecurityAgent; do
  k=$(printf '%s\n' "$L" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 crash-uri de la pornire" || ko "$p: $k crash-uri de la pornire"
done
TL=$(r 30 "grep -l '_tlv_bootstrap_error' $(printf '%s\n' "$L" | grep ips | tr '\n' ' ') /dev/null 2>/dev/null | wc -l | tr -d ' '")
[ "${TL:-x}" = 0 ] && ok "zero crash-uri _tlv_bootstrap_error (regresia R6C)" || ko "crash-uri _tlv_bootstrap_error: ${TL:-?}"

echo "=== pas 4: jurnalul gărzilor (GG_E_GLPIN, GG_E_COMPILER_GUARD)"
J=$(r 200 "log show --start '$(date -r "${BOOT:-0}" '+%F %T')' --style compact --predicate 'eventMessage CONTAINS \"GG_E_GLPIN\" OR eventMessage CONTAINS \"GG_E_COMPILER_GUARD\"' 2>/dev/null | grep -a -E 'GG_E_(GLPIN|COMPILER_GUARD)'")
echo "  pe tip:"; printf '%s\n' "$J" | grep -a -o -E 'GG_E_(GLPIN|COMPILER_GUARD) [A-Z_]*' | sort | uniq -c | sed 's/^/    /'
echo "  GLPIN pe proces:"; printf '%s\n' "$J" | grep -a GG_E_GLPIN | sed -E 's/.* ([A-Za-z0-9._ -]+)\[[0-9]+:.*GG_E_GLPIN ([A-Z]+).*/\1 \2/' | grep -v GG_E_ | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
printf '%s\n' "$J" | grep -a -E 'registerassistant' | grep -q 'GG_E_GLPIN GUARDED' && ok "registerassistantservice: garda TSD a preluat destructorul driverului GL (GUARDED)" \
  || nv "registerassistantservice: GUARDED nu apare în jurnal (criteriul rămâne pasul 3)"
nc=$(printf '%s\n' "$J" | grep -a -c 'GG_E_COMPILER_GUARD CONTAINED')
printf '%s\n' "$J" | grep -a -q 'GG_E_COMPILER_GUARD ARMED' && inf "garda compilatorului armată în MTLCompilerService (linia ARMED în jurnal)" || inf "linia ARMED a gărzii compilatorului nu apare în jurnal de la pornire"
if [ "$nc" -gt 0 ]; then inf "garda compilatorului a conținut $nc cereri (CAPTURA cerută pentru ISS-052; serviciul a răspuns cu eroare și a ieșit curat):"
  printf '%s\n' "$J" | grep -a 'GG_E_COMPILER_GUARD CONTAINED' | head -6 | sed -E 's/.*(GG_E_COMPILER_GUARD CONTAINED .*)/    \1/' | cut -c1-300
else inf "garda compilatorului: nicio cerere conținută (nicio cădere a compilatorului în această sesiune)"; fi
inf "AOT: libhao L1 are LC_UUID nou; hao.aot reface cache-urile după primul login (prima pornire a aplicațiilor poate fi mai lentă)"
r 20 'rm -rf ~/Developer/GG-S3-D' >/dev/null
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S3: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S3_DUPA=$V  (Cryptex: ${RUN##*/}; snapshot ${SNAP:0:8})"
echo "GG_S3_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
