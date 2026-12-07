#!/bin/bash
# GG-ICON-PERSISTENCE-R1 — PROBA K1b PE MACBOOK (K1 instalat, 89B73D94). Rulează pe iMac și intră prin SSH.
# Reproduce ordinea de după repornire (driverul/clasa Intel deja încărcate la frontiera grafică) și compară:
#   g2 / K1 instalat (așteptat: refuz result=6, 0/0 = defectul de după restart) / K1b candidat (din build, într-un dosar temporar)
# DOAR CITIRE pe MacBook: fără sudo; copiază sondele într-un director temporar privat din /private/tmp și îl șterge la final.
# Un proces per braț. Nu instalează nimic, nu atinge cache-urile.
# Parola: doar cea de SSH a MacBook-ului, tastată de tine (o singură dată).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
HOST=${GG_HOST:-gg-user@192.0.2.10}
GD="$HOME/Desktop/Golden"; C="$GD/GG-METAL-KEPLER-R1-Candidat"; S="$C/build/sonde"; G2="$C/build/base/libhao_identity.dylib"
G2_SHA=b406e298469acc0801dcf04799bd16331cdd2ae94c0f20467710a280f13eb1c6
OUT="$GD/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Proba-K1b-$stamp.txt"
K1D="$C/build/k1"
for f in "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$G2" "$K1D/libhao_identity.dylib" "$K1D/libGGKeplerFramebuffer.dylib" "$K1D/libmetal-framebuffer.dylib"; do [[ -f $f ]] || { echo "OPRIT: lipsește $f (rulează Construire)."; exit 3; }; done
[[ $(/usr/bin/shasum -a 256 "$G2" | /usr/bin/awk '{print $1}') == "$G2_SHA" ]] || { echo 'OPRIT: copia g2 are alt hash.'; exit 3; }
/usr/bin/strings -a "$K1D/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -q 'intel_restored=' || { echo 'OPRIT: build-ul nu e K1b (rulează Construire actualizat).'; exit 3; }
L=$(/usr/bin/mktemp -d /private/tmp/gg-k1pl.XXXXXX); mkdir -p "$L/p/g2" "$L/p/k1b"
/bin/cp "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$L/p/"; /bin/cp "$G2" "$L/p/g2/libhao_identity.dylib"
/bin/cp "$K1D/libhao_identity.dylib" "$K1D/libGGKeplerFramebuffer.dylib" "$K1D/libmetal-framebuffer.dylib" "$L/p/k1b/"; /bin/chmod 755 "$L/p/k1b/"*.dylib
/bin/cat > "$L/p/run.sh" <<'REMOTE'
#!/bin/bash
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D=$1; cd "$D" || exit 3
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | /usr/bin/awk '{print substr($1,1,12)}'; }
echo "=== GG-ICON-PERSISTENCE-R1 PROBA K1b pe MacBook (doar citire, fără sudo) $(date '+%F %T %z') ==="
echo "model: $(sysctl -n hw.model); build: $(sw_vers -buildVersion); uptime: $(uptime | sed 's/^ *//')"
echo "snapshot pornit: $(diskutil info / 2>/dev/null | awk -F': *' '/APFS Snapshot UUID/{print $2; exit}') (așteptat 89B73D94-0000-0000-0000-000000000000)"
echo "K1b candidat: identitate=$(sha "$D/k1b/libhao_identity.dylib") kepler=$(sha "$D/k1b/libGGKeplerFramebuffer.dylib") lowerer=$(sha "$D/k1b/libmetal-framebuffer.dylib")"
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
arm g2_INTEL "$D/g2/libhao_identity.dylib" GG_K1_PRELOAD_INTEL=1
arm K1_INTEL /usr/lib/hao/libhao_identity.dylib GG_K1_PRELOAD_INTEL=1
arm K1B_INTEL "$D/k1b/libhao_identity.dylib" GG_K1_PRELOAD_INTEL=1
arm K1B "$D/k1b/libhao_identity.dylib"
arm K1B_INTEL_KILL "$D/k1b/libhao_identity.dylib" GG_K1_PRELOAD_INTEL=1 GG_KEPLER_DISABLE=1

echo; echo '--- [2] REZUMAT ---'
v() { grep -h "$2" "$D/$1.out" "$D/$1.err" 2>/dev/null | head -1; }
row() { local a=$1; printf '  %-16s %-28s %-34s %-24s %s\n' "$a" "$(v $a GG_K1_PRELOAD_INTEL | sed 's/GG_K1_PRELOAD_INTEL //')" "$(v $a 'GG_K1_SYMBOLS' | sed -E 's/GG_K1_SYMBOLS (bluetooth=[^ ]+ wifi=[^ ]+).*/\1/')" "$(v $a 'GG_K1_ORACLE gpu=nvidia' | sed 's/GG_K1_ORACLE //')" "$(v $a 'GG_KEPLER_ARM' | sed -E 's/.*(result=[0-9]+).*(intel_restored=[0-9]+ intel_added=[0-9]+ intel_forward=[0-9]+).*/\1 \2/; s/.*(result=[0-9]+).*/\1/')"; }
for a in g2_INTEL K1_INTEL K1B_INTEL K1B K1B_INTEL_KILL; do row $a; done
own() { grep -h '^GG_K1_OWNER class=MTLIGAccelDevice' "$D/$1.out"; }
echo "  Intel (proprietarii metodelor MTLIGAccelDevice): g2=[$(own g2_INTEL | cut -d' ' -f3-)] K1B=[$(own K1B_INTEL | cut -d' ' -f3-)]"
ok=1
grep -q 'bluetooth=341,341 wifi=417,417' "$D/K1B_INTEL.out" || ok=0
grep -q 'GG_K1_ORACLE gpu=nvidia correct_runs=4/4' "$D/K1B_INTEL.out" || ok=0
grep -q 'GG_KEPLER_ARM result=0' "$D/K1B_INTEL.err" || ok=0
[ "$(own g2_INTEL)" = "$(own K1B_INTEL)" ] && [ -n "$(own g2_INTEL)" ] || ok=0
grep -q 'bluetooth=341,341 wifi=417,417' "$D/K1B.out" || ok=0
grep -q 'bluetooth=0,0 wifi=0,0' "$D/K1B_INTEL_KILL.out" || ok=0
for a in g2_INTEL K1B_INTEL K1B K1B_INTEL_KILL; do grep -q "GG_K1_ARM end=$a catalog_rc=0" "$D/$a.out" || ok=0; [ "$(grep -c 'implemented in both' "$D/$a.err")" = 0 ] || ok=0; done
for g in nvidia intel; do [ "$(grep -h "GG_K1_ARCHIVE gpu=$g" "$D/g2_INTEL.out")" = "$(grep -h "GG_K1_ARCHIVE gpu=$g" "$D/K1B_INTEL.out")" ] || ok=0; done
echo "  reproducere defect restart (K1 + Intel încărcat): $(grep -q 'result=6' "$D/K1_INTEL.err" && grep -q 'bluetooth=0,0' "$D/K1_INTEL.out" && echo 'DA (result=6, 0/0)' || echo 'NU')"
[ $ok = 1 ] && echo 'GG_K1B_PROBE=PASS' || echo 'GG_K1B_PROBE=FAIL'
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
