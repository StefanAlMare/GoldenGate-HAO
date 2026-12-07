#!/bin/bash
# GG-METAL-KEPLER-R1 — PROBA PE MACBOOK după pornirea din snapshotul K1 (89B73D94). Rulează pe iMac și intră prin SSH.
# DOAR CITIRE pe MacBook: fără sudo; copiază sondele într-un director temporar privat din /private/tmp și îl șterge la final.
# [1] brațe izolate, câte un proces per braț: g2 (copie b406e298…) / K1 (instalat) / K1 + GG_KEPLER_DISABLE / K1 repetat
# [2] sistemul real de la pornire: markerii Kepler pe procese, erorile Metal/RenderBox, crash-uri, stabilitate
# Parola: doar cea de SSH a MacBook-ului, tastată de tine (o singură dată).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
HOST=${GG_HOST:-gg-user@192.0.2.10}
GD="$HOME/Desktop/Golden"; C="$GD/GG-METAL-KEPLER-R1-Candidat"; S="$C/build/sonde"; G2="$C/build/base/libhao_identity.dylib"
G2_SHA=b406e298469acc0801dcf04799bd16331cdd2ae94c0f20467710a280f13eb1c6
OUT="$GD/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Proba-K1-$stamp.txt"
for f in "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$G2"; do [[ -f $f ]] || { echo "OPRIT: lipsește $f (rulează Construire)."; exit 3; }; done
[[ $(/usr/bin/shasum -a 256 "$G2" | /usr/bin/awk '{print $1}') == "$G2_SHA" ]] || { echo 'OPRIT: copia g2 are alt hash.'; exit 3; }
L=$(/usr/bin/mktemp -d /private/tmp/gg-k1pl.XXXXXX); mkdir -p "$L/p/g2"
/bin/cp "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$L/p/"; /bin/cp "$G2" "$L/p/g2/libhao_identity.dylib"
/bin/cat > "$L/p/run.sh" <<'REMOTE'
#!/bin/bash
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D=$1; cd "$D" || exit 3
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | /usr/bin/awk '{print substr($1,1,12)}'; }
echo "=== GG-METAL-KEPLER-R1 PROBA K1 pe MacBook (doar citire, fără sudo) $(date '+%F %T %z') ==="
echo "model: $(sysctl -n hw.model); build: $(sw_vers -buildVersion); uptime: $(uptime | sed 's/^ *//')"
echo "snapshot pornit: $(diskutil info / 2>/dev/null | awk -F': *' '/APFS Snapshot UUID/{print $2; exit}') (așteptat 89B73D94-0000-0000-0000-000000000000)"
echo "instalat: identitate=$(sha /usr/lib/hao/libhao_identity.dylib) (K1=2de9bb6b6c8c) kepler=$(sha /usr/lib/hao/libGGKeplerFramebuffer.dylib) (263f4af842fd) lowerer=$(sha /usr/lib/hao/libmetal-framebuffer.dylib) (50d01dadc4be); /usr/lib/libmetal-framebuffer.dylib: $([ -e /usr/lib/libmetal-framebuffer.dylib ] && echo PREZENT || echo absent)"
echo "GPU: $(pmset -g 2>/dev/null | awk '/gpuswitch/{print "gpuswitch=" $2}') $(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Chipset Model/{printf "%s; ", $2}')"

echo; echo '--- [1] BRAȚE IZOLATE (un proces per braț; aceeași sondă, același catalog, același oracol) ---'
arm() {  # NUME IDENTITATE [VAR=VAL]
  local n=$1 id=$2; shift 2
  echo; echo ">>> braț $n: identitate $id ($(sha "$id")) $*"
  /usr/bin/env "$@" /usr/bin/perl -e 'alarm 150; exec @ARGV' "$D/gg_k1_probe" "$n" "$id" "$D/libGGK1Catalog.dylib" "$D/Probe.metallib" > "$D/$n.out" 2> "$D/$n.err"
  local rc=$?
  grep -E '^GG_' "$D/$n.out" | grep -v '^GG_K1_PIXEL' | cut -c1-240
  echo "  GG_K1_PIXEL (rezumat): $(grep '^GG_K1_PIXEL' "$D/$n.out" | sed -E 's/^GG_K1_PIXEL device=(.*) attachment=.* correct=([0-9]+\/256).*/\1 \2/' | sort | uniq -c | tr '\n' ';' | sed 's/  */ /g')"
  echo "  cod ieșire=$rc (0 = catalog complet; 142 = limită de timp; >128 = semnal/crash)"
  echo "  stderr: implemented-in-both=$(grep -c 'implemented in both' "$D/$n.err") linii Kepler/HAO:"
  grep -E 'GG_|implemented in both|Compiler failed|precondition' "$D/$n.err" | sed -E 's/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -14 | cut -c1-240
}
arm g2 "$D/g2/libhao_identity.dylib"
arm K1 /usr/lib/hao/libhao_identity.dylib
arm K1_KILL /usr/lib/hao/libhao_identity.dylib GG_KEPLER_DISABLE=1
arm K1_REPETAT /usr/lib/hao/libhao_identity.dylib

echo; echo '--- [2] SISTEMUL REAL de la pornire ---'
bt=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); echo "pornit la: $(date -r "$bt" '+%F %T')"
touch -t "$(date -r "$bt" '+%Y%m%d%H%M.%S')" "$D/bootref"
echo 'procese (pid, timp de rulare): '; ps -axo pid=,etime=,comm= | grep -E '/(WindowServer|Dock|Finder|ControlCenter|SystemUIServer|iconservicesagent|loginwindow|NotificationCenter)$' | sed -E 's#/.*/##' | sed 's/^/  /'
echo 'biblioteci Kepler mapate în procesele utilizatorului (lsof):'
for p in Dock Finder ControlCenter SystemUIServer iconservicesagent NotificationCenter; do pid=$(pgrep -x "$p" | head -1); [ -n "$pid" ] || { echo "  $p: nu rulează"; continue; }
  m=$(lsof -p "$pid" -Fn 2>/dev/null | grep -E 'libGGKeplerFramebuffer|libmetal-framebuffer|libhao_identity' | sed 's#^n.*/##' | sort -u | tr '\n' ' '); echo "  $p ($pid): ${m:-niciuna}"; done
LG="$D/log.txt"
/usr/bin/perl -e 'alarm 170; exec @ARGV' /usr/bin/log show --last boot --info --style compact --predicate 'eventMessage CONTAINS "GG_E_KEPLER" OR eventMessage CONTAINS "GG_KEPLER" OR eventMessage CONTAINS "GG_E_R2_ARCHIVE" OR eventMessage CONTAINS "Compiler failed to build request" OR eventMessage CONTAINS "precondition failure" OR eventMessage CONTAINS "fully transparent image" OR eventMessage CONTAINS "implemented in both"' > "$LG" 2>/dev/null
echo "(log show de la pornire: cod $?; 142 = limită; linii $(wc -l < "$LG"))"
for sig in 'GG_E_KEPLER ADMISSION' 'GG_E_KEPLER REFUSED' 'GG_E_KEPLER DISABLED' 'GG_KEPLER_ARM' 'GG_KEPLER_LIFECYCLE' 'GG_KEPLER_LOWERED' 'GG_KEPLER_BIND' 'GG_E_R2_ARCHIVE ADMISSION' 'Compiler failed to build request' 'precondition failure' 'fully transparent image' 'implemented in both'; do
  echo "* $sig: total $(grep -cF "$sig" "$LG")"; grep -F "$sig" "$LG" | awk '{print $4}' | sed -E 's/\[.*//' | sort | uniq -c | sort -rn | head -8 | sed 's/^/     /'
done
echo 'mesaje Kepler distincte (normalizate):'
grep -E 'GG_E_KEPLER|GG_KEPLER' "$LG" | sed -E 's/^[0-9-]+ [0-9:.]+ [A-Za-z]+ +[^ ]+ +//; s/0x[0-9a-f]+/0x…/g; s/pid=[0-9]+/pid=…/g' | cut -c1-200 | sort | uniq -c | sort -rn | head -25
echo 'crash-uri de la pornire (.ips):'
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 2 -name '*.ips' -newer "$D/bootref" 2>/dev/null | sed 's#.*/##' | sort | head -30 | sed 's/^/  /'
echo; echo '=== SFÂRȘIT ==='
REMOTE
SOCK=/private/tmp/ggk1-ssh-$$
SSHO=(-o ControlMaster=auto -o "ControlPath=$SOCK" -o ControlPersist=300 -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10)
echo "Conectare la $HOST (parola MacBook-ului o tastezi tu)..."
RD=$(/usr/bin/ssh "${SSHO[@]}" "$HOST" '/usr/bin/mktemp -d /private/tmp/gg-k1pr.XXXXXX') || { echo 'OPRIT: nu mă pot conecta la MacBook. Pornit, logat, în aceeași rețea? (alt IP: GG_HOST=gg-user@IP bash ...)'; /bin/rm -rf "$L"; exit 3; }
/usr/bin/scp -q -r "${SSHO[@]}" "$L/p/." "$HOST:$RD/" || { echo 'OPRIT: scp a eșuat.'; /usr/bin/ssh "${SSHO[@]}" "$HOST" "/bin/rm -rf '$RD'"; /bin/rm -rf "$L"; exit 3; }
/usr/bin/ssh "${SSHO[@]}" "$HOST" "/bin/bash '$RD/run.sh' '$RD'; rc=\$?; /bin/rm -rf '$RD'; exit \$rc" 2>&1 | /usr/bin/tee "$report"
/usr/bin/ssh -O exit "${SSHO[@]}" "$HOST" >/dev/null 2>&1; /bin/rm -rf "$L"
echo; echo "Raport: $report"
