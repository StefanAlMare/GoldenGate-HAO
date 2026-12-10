#!/bin/bash
# GG-K1g-Dupa — după instalarea K1g: citește jurnalul MacBook-ului (doar citire, nimic scris pe MacBook) după ce Alex a deschis Vremea.
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul pornit în rețea. Parola SSH a MacBook-ului se cere O DATĂ.
#   1. biblioteca instalată: /usr/lib/hao/libGGKeplerFramebuffer.dylib trebuie să fie K1g 275d24e9 (snapshotul nou e cel pornit)
#   2. jurnalul de la pornire: liniile K1g (GG_WEATHER_ASTC path=… = drumurile pe care vin dalele ASTC, real_class, blit_hooks,
#      GG_TEXVIEW view/refused = vederile cu 5 argumente, GG_WEATHER_RAMP), pe procese; eșecuri de decodare
#   3. rapoarte de crash de la pornire în care apare Vremea sau biblioteca Kepler
# Raport: ~/Desktop/Golden/GG-VREME-R4/rapoarte/Dupa-K1g-<ora>.txt. Linia finală: GG_K1G_DUPA=PASS|ATENTIE|FAIL motiv.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-VREME-R4"; TS=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-K1g-$TS.txt"
KSHA=275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278
mkdir -p "$R/rapoarte" || exit 1
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
read -r -d '' REMOTE <<'RMT'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
echo "@@SISTEM $(sw_vers -productVersion) ($(sw_vers -buildVersion)); pornit: $(date -r "$(sysctl -n kern.boottime | sed 's/.*sec = \([0-9]*\).*/\1/')" '+%F %T')"
echo "@@K $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib | cut -d' ' -f1)"
echo "@@SNAP $(diskutil info / 2>/dev/null | awk -F': *' '/Volume Name|Snapshot Name/{printf "%s ", $2}')"
B=$(sysctl -n kern.boottime | sed 's/.*sec = \([0-9]*\).*/\1/'); S=$(date -r "$B" '+%Y-%m-%d %H:%M:%S')
perl -e 'alarm 150; exec @ARGV' log show --start "$S" --style compact --predicate 'eventMessage CONTAINS "GG_WEATHER_" OR eventMessage CONTAINS "GG_TEXVIEW"' 2>/dev/null \
  | grep -a 'GG_' | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//' | sed 's/^/@@J /'
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do
  find "$d" -maxdepth 1 -type f -newermt "$S" 2>/dev/null | while read -r f; do
    if grep -a -q -E 'libGGKeplerFramebuffer|Weather' "$f" 2>/dev/null; then echo "@@CRASH $(basename "$f") $(grep -a -o -E 'EXC_[A-Z_]+|SIGABRT|SIGSEGV|SIGBUS|failed assertion[^\"]{0,80}' "$f" | sort -u | head -3 | tr '\n' ' ')"; fi
  done
done
echo "@@SFARSIT"
RMT
{
echo "GG_K1G_DUPA start $(date '+%F %T')"
gg_mb_gaseste "${1:-}" || { echo "GG_K1G_DUPA=FAIL MacBook negăsit"; exit 1; }
CP="/tmp/gg-k1gd-$$"
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=2m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
echo "conectare la $GG_MB_TINTA (parola SSH a MacBook-ului, o dată)"
"${SSH[@]}" 'bash -s' <<< "$REMOTE" > "/tmp/gg-k1gd-$$.txt" 2>&1
ssh -O exit -o ControlPath="$CP" "$GG_MB_TINTA" >/dev/null 2>&1
F="/tmp/gg-k1gd-$$.txt"; r=""; a=""
grep -q '^@@SFARSIT' "$F" || r="${r}citire_incompleta,"
sed -n 's/^@@SISTEM /sistem: /p' "$F"
k=$(sed -n 's/^@@K //p' "$F"); echo "biblioteca Kepler instalată: ${k:0:12} $([[ $k == "$KSHA" ]] && echo '= K1g ✓' || echo '≠ K1g ✗')"; [[ $k == "$KSHA" ]] || r="${r}K_nu_e_K1g,"
sed -n 's/^@@SNAP /volum pornit: /p' "$F"
J=$(sed -n 's/^@@J //p' "$F")
echo "--- jurnal K1g de la pornire: $(printf '%s\n' "$J" | grep -c 'GG_') linii"
echo "procese armate (GG_WEATHER_RAMP armed): $(printf '%s\n' "$J" | grep 'GG_WEATHER_RAMP armed' | awk '{print $1}' | sort | uniq -c | sort -rn | head -12 | tr '\n' ';')"
echo "drumuri ASTC (path=), pe proces:"; printf '%s\n' "$J" | grep -o '^[^ ]* .*GG_WEATHER_ASTC path=[a-z_0-9]*' | sed -E 's/^([^ ]*) .*path=/  \1 /' | sort | uniq -c | sort -rn | head -20
echo "texturi ASTC create (texture fmt=…):"; printf '%s\n' "$J" | grep 'GG_WEATHER_ASTC texture' | sed -E 's/.*GG_WEATHER_ASTC //' | sort | uniq -c | sort -rn | head -8
echo "clase reale / encodere: $(printf '%s\n' "$J" | grep -o -E 'GG_WEATHER_ASTC (real_class|blit_hooks|buffer_hooks|heap_hooks) [^ ]*( [^ ]*)?' | sort -u | tr '\n' ';' | cut -c1-400)"
echo "vederi K1g-a: $(printf '%s\n' "$J" | grep -c 'GG_TEXVIEW view') create, $(printf '%s\n' "$J" | grep -c 'GG_TEXVIEW refused') refuzate (swizzle neidentitate):"
printf '%s\n' "$J" | grep 'GG_TEXVIEW refused' | sed -E 's/^([^ ]*) .*GG_TEXVIEW /  \1 /' | sort | uniq -c | sort -rn | head -8
d=$(printf '%s\n' "$J" | grep -c -E 'GG_WEATHER_ASTC (decoder|.*fail)'); echo "decodare ASTC: $d linii de eroare"; [[ $d == 0 ]] || a="${a}decodare,"
printf '%s\n' "$J" | grep -q -E 'GG_WEATHER_RAMP (driver_missing|driver_uuid_differs)' && { echo "ATENȚIE: driver lipsă sau UUID diferit"; a="${a}driver,"; }
printf '%s\n' "$J" | grep -q 'GG_WEATHER_ASTC path=' || { echo "nicio linie path=: Vremea n-a încărcat nicio dală ASTC de la pornire (deschisă? hartă/precipitații afișate?)"; a="${a}fara_ASTC,"; }
c=$(grep -c '^@@CRASH' "$F"); echo "rapoarte de crash de la pornire cu Vremea/Kepler: $c"; grep '^@@CRASH' "$F" | sed 's/^@@CRASH /  /'
[[ $c == 0 ]] || r="${r}crash,"
mkdir -p "$R/rapoarte/jurnal"; printf '%s\n' "$J" > "$R/rapoarte/jurnal/Jurnal-K1g-$TS.txt"; echo "jurnalul complet: $R/rapoarte/jurnal/Jurnal-K1g-$TS.txt"
rm -f "$F"
if [[ -n $r ]]; then echo "GG_K1G_DUPA=FAIL ${r%,}"; elif [[ -n $a ]]; then echo "GG_K1G_DUPA=ATENTIE ${a%,}"; else echo "GG_K1G_DUPA=PASS"; fi
echo "Raport: $OUT"; echo "Spune-mi „Gata”."
} 2>&1 | tee "$OUT"
