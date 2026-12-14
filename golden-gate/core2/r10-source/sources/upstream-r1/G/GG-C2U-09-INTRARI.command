#!/bin/bash
# GG-C2U-09-INTRARI R2 · CORE2 · etapa G · rulat pe iMac, cu P5Q pornit în Golden (dyld r2). DOAR CITIRE pe P5Q.
# Pe P5Q doar unelte de bază (shasum, ps, sample, find, stat, tar, sysctl, pgrep): fără otool/nm/codesign/xcrun.
# Aduce intrările pentru reparațiile etapei G:
#   1. Vremea (ISS-079/088): bibliotecile Metal Golden vii pe care le rescrie metal-libraries (lista upstream, 21 de fișiere)
#      plus inventarul tuturor .metallib din System (cale, mărime), fără să le copieze pe celelalte;
#   2. Terminal (ISS-085): eșantion de 5 s dacă Terminal rulează (deschide-l și treci cu mouse-ul peste el înainte);
#      MTLCompilerService cu cel mai mare CPU: eșantion de 3 s;
#   3. rapoartele .ips/.spin/.hang de la pornirea cu dyld r2 încoace.
# Pe P5Q nu scrie nimic în sistem (doar /tmp, șters). Raport: UPSTREAM-R1/G/rapoarte/u09-intrari-<ora>/.
# R2 (14.12 02:05): parola se cere o singură dată, pe o conexiune ssh obișnuită deschisă întâi (ca GG-C2U-06/08); în R1 promptul
#     venea în timp ce intrarea era scriptul trimis, iar parola rămânea vizibilă. Pașii lungi afișează progresul.
set -u -o pipefail
T=${1:-gg-user@192.0.2.10}
RAP=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1/G/rapoarte
st=$(date +%Y%m%d-%H%M%S); D=$RAP/u09-intrari-$st; mkdir -p "$D" || exit 1
CP=$(mktemp -u /tmp/gg-c2u09-ssh.XXXXXX)
O=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new -o ControlPath="$CP")
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
echo "[$(date +%T)] P5Q: conectare (parola contului gg-user de pe P5Q, o singură dată)"
ssh "${O[@]}" -o ControlMaster=yes -o ControlPersist=15m -fN "$T" || { echo 'GG_C2U_09_INTRARI=FAIL (conectarea ssh la P5Q)'; exit 1; }
echo "[$(date +%T)] P5Q: conectat; citesc (2-5 minute, ~200 MB de biblioteci Metal)..."
ssh "${O[@]}" "$T" 'bash -s' <<'EOR' | tar xf - -C "$D"
exec 3>&2 2>/dev/null
rm -rf /tmp/gg-c2u09.[0-9]*   # resturile rulărilor R1 întrerupte (doar fișierele noastre din /tmp)
W=/tmp/gg-c2u09.$$; trap '' PIPE; trap 'rm -rf "$W"' EXIT; mkdir -p "$W/r/metallib" || exit 1
B=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/')
LIST='System/Library/Frameworks/MetalPerformanceShaders.framework/Versions/A/Frameworks/MPSImage.framework/Versions/A/Resources/default.metallib
System/Library/Frameworks/MetalPerformanceShaders.framework/Versions/A/Frameworks/MPSNeuralNetwork.framework/Versions/A/Resources/default.metallib
System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/default.metallib
System/Library/Frameworks/MetalFX.framework/Versions/A/Resources/default.metallib
System/Library/PrivateFrameworks/CoreRE.framework/Versions/A/Resources/default.metallib
System/Library/PrivateFrameworks/Tungsten.framework/Versions/A/Resources/default.metallib
System/Library/PrivateFrameworks/VectorKit.framework/Versions/A/Resources/default.metallib
System/Library/PrivateFrameworks/VectorKit.framework/Versions/A/Resources/metal_libraries/AlloyCommonLibrary.metallib
System/Library/PrivateFrameworks/VFX.framework/Versions/A/Resources/default.metallib
System/Library/Frameworks/SceneKit.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/Frameworks/SceneKit.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/Frameworks/ARKit.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/AvatarKit.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/CinematicUtil.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/CookingKit.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/Portrait.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/TSReading.framework/Versions/A/Resources/KeynoteMetalLibrary.metallib
System/iOSSupport/System/Library/PrivateFrameworks/TSReading.framework/Versions/A/Resources/TSDDefaultMetalLibrary.metallib
System/iOSSupport/System/Library/PrivateFrameworks/Tungsten.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/VFX.framework/Versions/A/Resources/default.metallib
System/iOSSupport/System/Library/PrivateFrameworks/WeatherUI.framework/Versions/A/Resources/default.metallib'
{
echo "# GG-C2U-09-INTRARI R2 · $(date '+%F %T') · build $(sw_vers -buildVersion) · pornit $(date -r "$B" '+%F %T') · load $(sysctl -n vm.loadavg)"
echo "dyld: $(shasum -a 256 /usr/lib/dyld | cut -c1-16) (r2 = f95297148ea9de53)"
echo "[$(date +%T)] P5Q 1/3: copiez bibliotecile Metal" >&3
echo; echo "################ 1 bibliotecile Metal din lista metal-libraries (copiate)"
n=0; m=0
while IFS= read -r p; do
  if [ -f "/$p" ]; then mkdir -p "$W/r/metallib/$(dirname "$p")" && cp -p "/$p" "$W/r/metallib/$p" && n=$((n+1))
    echo "$(shasum -a 256 "/$p" | cut -d' ' -f1)  $(stat -f %z "/$p")  $p"
  else echo "LIPSĂ  $p"; m=$((m+1)); fi
done <<< "$LIST"
echo "copiate $n, lipsă $m"
echo "[$(date +%T)] P5Q 2/3: eșantioane Terminal și MTLCompilerService (~10 s)" >&3
echo; echo "################ 2 Terminal și MTLCompilerService"
ps -axo pid=,ppid=,stat=,etime=,pcpu=,rss=,comm= | grep -E 'Terminal|MTLCompilerService|Weather|Safari|WindowServer' | grep -v grep
TP=$(pgrep -x Terminal | head -1)
if [ -n "$TP" ]; then sample "$TP" 5 -file "$W/r/Terminal-sample.txt" >/dev/null 2>&1; echo "Terminal pid $TP: eșantion $(wc -l < "$W/r/Terminal-sample.txt" 2>/dev/null) linii"
else echo 'Terminal nu rulează acum'; fi
CP=$(ps -axo pid=,pcpu=,comm= | grep MTLCompilerService | grep -v grep | sort -k2 -rn | head -1)
if [ -n "$CP" ]; then set -- $CP; sample "$1" 3 -file "$W/r/MTLCompilerService-sample.txt" >/dev/null 2>&1; echo "MTLCompilerService pid $1 ($2% CPU): eșantion $(wc -l < "$W/r/MTLCompilerService-sample.txt" 2>/dev/null) linii"; fi
echo; echo "################ 3 rapoarte de la pornirea cu dyld r2"
} > "$W/r/intrari.txt"
echo "[$(date +%T)] P5Q 3/3: inventarul .metallib și rapoartele (1-3 minute)" >&3
find /System -xdev -name '*.metallib' -type f -print 2>/dev/null | while IFS= read -r f; do echo "$(stat -f %z "$f")  $f"; done | sort -k2 > "$W/r/inventar-metallib.txt"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -mtime -1 -print0 \
  | xargs -0 stat -f '%m %N' | awk -v b="$B" '$1 >= b {sub(/^[0-9]+ /,""); print}' > "$W/l.txt"
mkdir -p "$W/r/rapoarte"; while IFS= read -r f; do cp -p "$f" "$W/r/rapoarte/"; done < "$W/l.txt"
sed -E 's#.*/##; s/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' "$W/l.txt" | sort | uniq -c | sort -rn >> "$W/r/intrari.txt"
echo "P5Q: $(find "$W/r/metallib" -type f | wc -l | tr -d ' ') biblioteci, $(grep -c . "$W/r/inventar-metallib.txt") .metallib în inventar, $(grep -c . "$W/l.txt") rapoarte · Terminal $( [ -n "$(pgrep -x Terminal)" ] && echo rulează || echo 'nu rulează')" >&3
tar cf - -C "$W" r
rm -rf "$W"
EOR
rc=${PIPESTATUS[0]}
[ -d "$D/r" ] && { mv "$D/r"/* "$D/" 2>/dev/null; rmdir "$D/r" 2>/dev/null; }
nb=$(find "$D/metallib" -type f -name '*.metallib' 2>/dev/null | wc -l | tr -d ' ')
[ -f "$D/intrari.txt" ] && grep -E '^copiate|^Terminal|^MTLCompilerService pid' "$D/intrari.txt"
echo "[$(date +%T)] biblioteci aduse: $nb · rapoarte: $(find "$D/rapoarte" -type f 2>/dev/null | wc -l | tr -d ' ')"
[ "$rc" -eq 0 ] && [ -f "$D/intrari.txt" ] && [ "$nb" -gt 0 ] || { echo 'GG_C2U_09_INTRARI=FAIL (legătura ssh sau nicio bibliotecă)'; exit 1; }
echo "[$(date +%T)] dosar: $D"
echo 'GG_C2U_09_INTRARI=PASS'
