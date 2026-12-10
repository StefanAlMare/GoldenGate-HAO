#!/bin/bash
# GG-K1g-Dupa r2 — după instalarea K1g: citește jurnalul MacBook-ului (doar citire, nimic scris pe MacBook) după ce Alex a deschis Vremea.
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul pornit în rețea și Vremea DESCHISĂ. Parola SSH a MacBook-ului se cere O DATĂ.
# r2 (10.12 17:20): ora pornirii era citită greșit (sed-ul lacom lua „usec” din kern.boottime ⇒ 1970) ⇒ jurnal gol și toate
#   rapoartele de crash vechi numărate. Acum: „{ sec = N,” ancorat + verificare de bun-simț; în plus, jurnalul procesului Vremea
#   (erori Metal/shader/VFX/RealityKit, refuzurile HAO și ale adaptorului) pentru fundalul dinamic (ISS-060).
#   1. biblioteca instalată: /usr/lib/hao/libGGKeplerFramebuffer.dylib trebuie să fie K1g 275d24e9
#   2. jurnalul K1g de la pornire (GG_WEATHER_*, GG_TEXVIEW, GG_E_*), pe procese
#   3. jurnalul Vremii: erori și defecte, mesaje Metal/shader/VFX, refuzuri; MTLCompilerService
#   4. rapoarte de crash DE LA PORNIRE în care apare Vremea sau biblioteca Kepler
# Raport: ~/Desktop/Golden/GG-VREME-R4/rapoarte/Dupa-K1g-<ora>.txt; jurnalele brute în rapoarte/jurnal/.
# Linia finală: GG_K1G_DUPA=PASS|ATENTIE|FAIL motiv.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-VREME-R4"; TS=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-K1g-$TS.txt"
KSHA=275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278
mkdir -p "$R/rapoarte/jurnal" || exit 1
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
read -r -d '' REMOTE <<'RMT'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
B=$(sysctl -n kern.boottime | sed -n -E 's/^\{ sec = ([0-9]+),.*/\1/p')
N=$(date +%s)
case "$B" in ''|*[!0-9]*) echo "@@EROARE kern.boottime necitibil"; echo "@@SFARSIT"; exit 0;; esac
if [ "$B" -lt 1700000000 ] || [ "$B" -gt "$N" ]; then echo "@@EROARE ora pornirii implauzibilă ($B)"; echo "@@SFARSIT"; exit 0; fi
S=$(date -r "$B" '+%Y-%m-%d %H:%M:%S')
echo "@@SISTEM $(sw_vers -productVersion) ($(sw_vers -buildVersion)); pornit: $S (de $(( (N-B)/60 )) min)"
echo "@@K $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib | cut -d' ' -f1)"
echo "@@SNAP $(diskutil info / 2>/dev/null | awk -F': *' '/Volume Name|Snapshot Name/{printf "%s ", $2}')"
W=$(pgrep -x Weather | head -1); echo "@@VREMEA ${W:-nepornita}$( [ -n "$W" ] && ps -o lstart= -p "$W" | sed 's/^/ pornită /')"
cl(){ sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//'; }
perl -e 'alarm 170; exec @ARGV' log show --start "$S" --style compact --predicate 'eventMessage CONTAINS "GG_WEATHER_" OR eventMessage CONTAINS "GG_TEXVIEW" OR eventMessage CONTAINS "GG_E_KEPLER" OR eventMessage CONTAINS "GG_E_R4_NATIVE"' 2>/dev/null \
  | grep -a 'GG_' | cl | sed 's/^/@@J /'
echo "@@JEND ${PIPESTATUS[0]}"
perl -e 'alarm 170; exec @ARGV' log show --start "$S" --style compact --predicate '(process == "Weather" OR process == "WeatherWidget" OR process == "MTLCompilerService") AND (messageType == error OR messageType == fault OR eventMessage CONTAINS[c] "metal" OR eventMessage CONTAINS[c] "shader" OR eventMessage CONTAINS[c] "pipeline" OR eventMessage CONTAINS[c] "vfx" OR eventMessage CONTAINS[c] "realitykit" OR eventMessage CONTAINS[c] "metallib" OR eventMessage CONTAINS[c] "refused" OR eventMessage CONTAINS "hao:" OR eventMessage CONTAINS "GG_")' 2>/dev/null \
  | grep -a -v '^Timestamp' | cl | cut -c1-400 | sed 's/^/@@V /'
echo "@@VEND ${PIPESTATUS[0]}"
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do
  find "$d" -maxdepth 1 -type f -newermt "$S" 2>/dev/null | while read -r f; do
    if grep -a -q -E 'libGGKeplerFramebuffer|Weather' "$f" 2>/dev/null; then echo "@@CRASH $(basename "$f") $(grep -a -o -E 'EXC_[A-Z_]+|SIGABRT|SIGSEGV|SIGBUS|failed assertion[^\"]{0,80}' "$f" | sort -u | head -3 | tr '\n' ' ')"; fi
  done
done
echo "@@SFARSIT"
RMT
{
echo "GG_K1G_DUPA r2 start $(date '+%F %T')"
gg_mb_gaseste "${1:-}" || { echo "GG_K1G_DUPA=FAIL MacBook negăsit"; exit 1; }
CP="/tmp/gg-k1gd-$$"
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=2m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
echo "conectare la $GG_MB_TINTA (parola SSH a MacBook-ului, o dată; citirea jurnalului durează până la ~6 min)"
"${SSH[@]}" 'bash -s' <<< "$REMOTE" > "/tmp/gg-k1gd-$$.txt" 2>&1
ssh -O exit -o ControlPath="$CP" "$GG_MB_TINTA" >/dev/null 2>&1
F="/tmp/gg-k1gd-$$.txt"; r=""; a=""
grep -q '^@@SFARSIT' "$F" || r="${r}citire_incompleta,"
grep '^@@EROARE' "$F" && r="${r}ora_pornirii,"
sed -n 's/^@@SISTEM /sistem: /p' "$F"
k=$(sed -n 's/^@@K //p' "$F"); echo "biblioteca Kepler instalată: ${k:0:12} $([[ $k == "$KSHA" ]] && echo '= K1g ✓' || echo '≠ K1g ✗')"; [[ $k == "$KSHA" ]] || r="${r}K_nu_e_K1g,"
sed -n 's/^@@SNAP /volum pornit: /p' "$F"
sed -n 's/^@@VREMEA /Vremea: /p' "$F"
grep -q '^@@VREMEA nepornita' "$F" && a="${a}vremea_inchisa,"
for x in JEND VEND; do v=$(sed -n "s/^@@$x //p" "$F"); [[ $v == 142 ]] && { echo "ATENȚIE: citirea jurnalului ($x) a atins limita de timp"; a="${a}jurnal_trunchiat,"; }; done
J=$(sed -n 's/^@@J //p' "$F"); V=$(sed -n 's/^@@V //p' "$F")
printf '%s\n' "$J" > "$R/rapoarte/jurnal/Jurnal-K1g-$TS.txt"; printf '%s\n' "$V" > "$R/rapoarte/jurnal/Vremea-$TS.txt"
echo "--- jurnal K1g de la pornire: $(printf '%s\n' "$J" | grep -c 'GG_') linii"
echo "procese armate (GG_WEATHER_RAMP armed): $(printf '%s\n' "$J" | grep 'GG_WEATHER_RAMP armed' | awk '{print $1}' | sort | uniq -c | sort -rn | head -12 | tr '\n' ';')"
echo "admitere Kepler (GG_E_KEPLER*), pe proces:"; printf '%s\n' "$J" | grep -o -E '^[^ ]* .*GG_E_KEPLER[A-Z_]* [A-Za-z_]+' | sed -E 's/^([^ ]*) .*(GG_E_KEPLER[A-Z_]* [A-Za-z_]+)/  \1 \2/' | sort | uniq -c | sort -rn | head -12
echo "rampa (GG_WEATHER_RAMP), pe tip:"; printf '%s\n' "$J" | grep 'GG_WEATHER_RAMP' | sed -E 's/^([^ ]*) .*GG_WEATHER_RAMP /  \1 /; s/(arg|addr|ptr)=[0-9a-fx]+/\1=N/g' | sort | uniq -c | sort -rn | head -14
echo "drumuri ASTC (path=), pe proces:"; printf '%s\n' "$J" | grep -o '^[^ ]* .*GG_WEATHER_ASTC path=[a-z_0-9]*' | sed -E 's/^([^ ]*) .*path=/  \1 /' | sort | uniq -c | sort -rn | head -20
echo "texturi ASTC create (texture fmt=…):"; printf '%s\n' "$J" | grep 'GG_WEATHER_ASTC texture' | sed -E 's/.*GG_WEATHER_ASTC //' | sort | uniq -c | sort -rn | head -8
echo "vederi K1g-a: $(printf '%s\n' "$J" | grep -c 'GG_TEXVIEW view') create, $(printf '%s\n' "$J" | grep -c 'GG_TEXVIEW refused') refuzate:"
printf '%s\n' "$J" | grep 'GG_TEXVIEW' | sed -E 's/^([^ ]*) .*GG_TEXVIEW /  \1 /; s/(arg|addr|ptr)=[0-9a-fx]+/\1=N/g' | sort | uniq -c | sort -rn | head -12
d=$(printf '%s\n' "$J" | grep -c -E 'GG_WEATHER_ASTC (decoder|.*fail)'); echo "decodare ASTC: $d linii de eroare"; [[ $d == 0 ]] || a="${a}decodare,"
printf '%s\n' "$J" | grep -q -E 'GG_WEATHER_RAMP (driver_missing|driver_uuid_differs)' && { echo "ATENȚIE: driver lipsă sau UUID diferit"; a="${a}driver,"; }
printf '%s\n' "$J" | grep -q 'GG_WEATHER_ASTC path=' || { echo "nicio linie path=: Vremea n-a încărcat nicio dală ASTC de la pornire"; a="${a}fara_ASTC,"; }
echo "--- jurnalul Vremii (Weather, WeatherWidget, MTLCompilerService): $(printf '%s\n' "$V" | grep -c .) linii; cele mai dese mesaje (normalizate):"
printf '%s\n' "$V" | sed -E 's/0x[0-9a-fA-F]+/0x…/g; s/[0-9]{3,}/N/g' | cut -c1-230 | sort | uniq -c | sort -rn | head -40 | sed 's/^/  /'
c=$(grep -c '^@@CRASH' "$F"); echo "rapoarte de crash de la pornire cu Vremea/Kepler: $c"; grep '^@@CRASH' "$F" | sed 's/^@@CRASH /  /'
[[ $c == 0 ]] || r="${r}crash,"
echo "jurnale complete: $R/rapoarte/jurnal/Jurnal-K1g-$TS.txt și Vremea-$TS.txt"
rm -f "$F"
if [[ -n $r ]]; then echo "GG_K1G_DUPA=FAIL ${r%,}"; elif [[ -n $a ]]; then echo "GG_K1G_DUPA=ATENTIE ${a%,}"; else echo "GG_K1G_DUPA=PASS"; fi
echo "Raport: $OUT"; echo "Spune-mi „Gata”."
} 2>&1 | tee "$OUT"
