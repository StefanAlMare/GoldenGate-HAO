#!/bin/bash
# GG-ICON-PERSISTENCE-R1 — PROBA K1c PE MACBOOK (K1b instalat, C3DFCA4C). Rulează pe iMac și intră prin SSH.
# Întrebarea: desenează placa Intel HD 4000 corect cu K1c, în ambele ordini (Intel încărcat înainte sau după Kepler)?
#   g2 / K1b instalat (defectul: Intel 0/4) / K1c fără preîncărcare (dovada cauzei) / K1c / K1c cu Intel încărcat înainte / K1c oprit
# DOAR CITIRE pe MacBook: fără sudo; copiază sondele într-un director temporar privat din /private/tmp și îl șterge la final.
# Un proces per braț. Nu instalează nimic, nu atinge cache-urile.
# Parola: doar cea de SSH a MacBook-ului, tastată de tine (o singură dată).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
HOST=${GG_HOST:-gg-user@192.0.2.10}
GD="$HOME/Desktop/Golden"; C="$GD/GG-METAL-KEPLER-R1-Candidat"; S="$C/build/sonde"; G2="$C/build/base/libhao_identity.dylib"
G2_SHA=b406e298469acc0801dcf04799bd16331cdd2ae94c0f20467710a280f13eb1c6
OUT="$GD/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Proba-K1c-$stamp.txt"
K1D="$C/build/k1"
for f in "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$G2" "$K1D/libhao_identity.dylib" "$K1D/libGGKeplerFramebuffer.dylib" "$K1D/libmetal-framebuffer.dylib"; do [[ -f $f ]] || { echo "OPRIT: lipsește $f (rulează Construire)."; exit 3; }; done
[[ $(/usr/bin/shasum -a 256 "$G2" | /usr/bin/awk '{print $1}') == "$G2_SHA" ]] || { echo 'OPRIT: copia g2 are alt hash.'; exit 3; }
/usr/bin/strings -a "$K1D/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -q 'intel_preloaded=' || { echo 'OPRIT: build-ul nu e K1c (rulează întâi Construire).'; exit 3; }
L=$(/usr/bin/mktemp -d /private/tmp/gg-k1pl.XXXXXX); mkdir -p "$L/p/g2" "$L/p/k1c"
/bin/cp "$S/gg_k1_probe" "$S/libGGK1Catalog.dylib" "$S/Probe.metallib" "$L/p/"; /bin/cp "$G2" "$L/p/g2/libhao_identity.dylib"
/bin/cp "$K1D/libhao_identity.dylib" "$K1D/libGGKeplerFramebuffer.dylib" "$K1D/libmetal-framebuffer.dylib" "$L/p/k1c/"; /bin/chmod 755 "$L/p/k1c/"*.dylib
/bin/cat > "$L/p/run.sh" <<'REMOTE'
#!/bin/bash
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D=$1; cd "$D" || exit 3
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | /usr/bin/awk '{print substr($1,1,12)}'; }
echo "=== GG-ICON-PERSISTENCE-R1 PROBA K1c pe MacBook (doar citire, fără sudo) $(date '+%F %T %z') ==="
echo "model: $(sysctl -n hw.model); build: $(sw_vers -buildVersion); uptime: $(uptime | sed 's/^ *//')"
echo "snapshot pornit: $(diskutil info / 2>/dev/null | awk -F': *' '/APFS Snapshot UUID/{print $2; exit}') (așteptat C3DFCA4C-…)"
echo "K1c candidat: identitate=$(sha "$D/k1c/libhao_identity.dylib") kepler=$(sha "$D/k1c/libGGKeplerFramebuffer.dylib") lowerer=$(sha "$D/k1c/libmetal-framebuffer.dylib")"
echo "instalat: identitate=$(sha /usr/lib/hao/libhao_identity.dylib) (K1=2de9bb6b6c8c) kepler=$(sha /usr/lib/hao/libGGKeplerFramebuffer.dylib) (K1b=76a9341a459d) lowerer=$(sha /usr/lib/hao/libmetal-framebuffer.dylib) (50d01dadc4be)"
echo "GPU: $(pmset -g 2>/dev/null | awk '/gpuswitch/{print "gpuswitch=" $2}') $(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Chipset Model/{printf "%s; ", $2}')"

echo; echo '--- [1] BRAȚE IZOLATE (un proces per braț; aceeași sondă, același catalog, același oracol) ---'
arm() {  # NUME IDENTITATE [VAR=VAL]
  local n=$1 id=$2; shift 2
  echo; echo ">>> braț $n: identitate $id ($(sha "$id")) $*"
  /usr/bin/env "$@" /usr/bin/perl -e 'alarm 150; exec @ARGV' "$D/gg_k1_probe" "$n" "$id" "$D/libGGK1Catalog.dylib" "$D/Probe.metallib" > "$D/$n.out" 2> "$D/$n.err"
  local rc=$?
  grep -E '^GG_' "$D/$n.out" | grep -v -E '^GG_K1_PIXEL|^GG_IMAGE' | cut -c1-240
  echo "  GG_K1_PIXEL (rezumat): $(grep '^GG_K1_PIXEL' "$D/$n.out" | sed -E 's/^GG_K1_PIXEL device=(.*) attachment=.* correct=([0-9]+\/256).*/\1 \2/' | sort | uniq -c | tr '\n' ';' | sed 's/  */ /g')"
  echo "  cod ieșire=$rc (0 = catalog complet; 142 = limită de timp; >128 = semnal/crash)"
  echo "  stderr: implemented-in-both=$(grep -c 'implemented in both' "$D/$n.err") linii Kepler/HAO:"
  grep -E 'GG_|implemented in both|Compiler failed|precondition' "$D/$n.err" | sed -E 's/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -16 | cut -c1-240
}
arm g2_INTEL "$D/g2/libhao_identity.dylib" GG_K1_PRELOAD_INTEL=1
arm K1B_INSTALAT /usr/lib/hao/libhao_identity.dylib
arm K1C_FARA_PRE "$D/k1c/libhao_identity.dylib" GG_KEPLER_NO_INTEL_PRELOAD=1
arm K1C "$D/k1c/libhao_identity.dylib"
arm K1C_INTEL "$D/k1c/libhao_identity.dylib" GG_K1_PRELOAD_INTEL=1
arm K1C_KILL "$D/k1c/libhao_identity.dylib" GG_KEPLER_DISABLE=1

echo; echo '--- [2] REZUMAT ---'
v() { grep -h "$2" "$D/$1.out" "$D/$1.err" 2>/dev/null | head -1; }
row() { local a=$1; printf '  %-13s %-32s %-26s %-26s %s\n' "$a" "$(v $a 'GG_K1_SYMBOLS' | sed -E 's/GG_K1_SYMBOLS (bluetooth=[^ ]+ wifi=[^ ]+).*/\1/')" "$(v $a 'GG_K1_ORACLE gpu=intel' | sed 's/GG_K1_ORACLE //')" "$(v $a 'GG_K1_ORACLE gpu=nvidia' | sed 's/GG_K1_ORACLE //')" "$(v $a 'GG_KEPLER_ARM' | sed -E 's/.*(result=[0-9]+).*(intel_present=.*)/\1 \2/; s/.*(result=[0-9]+ lowerer=[0-9]+).*/\1/')"; }
for a in g2_INTEL K1B_INSTALAT K1C_FARA_PRE K1C K1C_INTEL K1C_KILL; do row $a; done
ok=1
for a in K1C K1C_INTEL; do
  grep -q 'bluetooth=341,341 wifi=417,417' "$D/$a.out" || ok=0
  grep -q 'GG_K1_ORACLE gpu=nvidia correct_runs=4/4' "$D/$a.out" || ok=0
  grep -q 'GG_K1_ORACLE gpu=intel correct_runs=4/4' "$D/$a.out" || ok=0
  grep -q 'GG_KEPLER_ARM result=0 .*intel_present=1' "$D/$a.err" || ok=0
  grep -Eq 'intel_hooked=0 intel_added=0' "$D/$a.err" && ok=0
  for g in nvidia intel; do [ "$(grep -h "GG_K1_ARCHIVE gpu=$g" "$D/g2_INTEL.out")" = "$(grep -h "GG_K1_ARCHIVE gpu=$g" "$D/$a.out")" ] || ok=0; done
done
grep -q 'GG_KEPLER_ARM result=0 .*intel_preloaded=1' "$D/K1C.err" || ok=0
grep -q 'bluetooth=0,0 wifi=0,0' "$D/K1C_KILL.out" || ok=0
for a in g2_INTEL K1C K1C_INTEL K1C_KILL; do grep -q "GG_K1_ARM end=$a catalog_rc=0" "$D/$a.out" || ok=0; [ "$(grep -c 'implemented in both' "$D/$a.err")" = 0 ] || ok=0; done
echo "  defectul de acum (K1b instalat, Intel desenează greșit): $(grep -q 'GG_K1_ORACLE gpu=intel correct_runs=0/4' "$D/K1B_INSTALAT.out" && echo 'REPRODUS (Intel 0/4)' || echo 'nereprodus')"
echo "  cauza (K1c fără preîncărcare = lowererul nu găsește Intel): $(grep -q 'GG_K1_ORACLE gpu=intel correct_runs=0/4' "$D/K1C_FARA_PRE.out" && echo 'CONFIRMATĂ (Intel 0/4)' || echo "neconfirmată ($(v K1C_FARA_PRE 'GG_K1_ORACLE gpu=intel'))")"
[ $ok = 1 ] && echo 'GG_K1C_PROBE=PASS' || echo 'GG_K1C_PROBE=FAIL'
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
