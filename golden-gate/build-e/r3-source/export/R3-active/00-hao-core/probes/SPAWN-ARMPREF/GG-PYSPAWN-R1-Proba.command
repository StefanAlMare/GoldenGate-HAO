#!/bin/bash
# GG-PYSPAWN-R1 — DOAR CITIRE. GG-ISS-029: python3 din CLT nu pornește pe MacBook sub HAO.
# Ipoteză (din sursa HAO BuildE-R0, runtime.c trap_guest_spawn + spawn_pref.c): lansatorul python3 (pythonw.c) cheamă
# posix_spawn cu POSIX_SPAWN_SETEXEC + binpref = CPU_TYPE_ARM64 (arhitectura în care rulează el, sub HAO). Pe Intel nucleul
# refuză felia arm64 și întoarce codul de eroare ca valoare (EBADARCH/EBADEXEC), fără errno => „Undefined error: 0”.
# HAO traduce binpref ARM64 -> X86_64 DOAR pentru ținte din /private/var/db/hao-spawn-generations/ (cu chitanță).
# Nimic nu se scrie, compilează sau instalează pe MacBook. Toate comenzile sunt cu nice și limită de timp (nu încurcă compilarea).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-PYSPAWN-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-gg-user@192.0.2.10}"; OUT="$D/PYSPAWN-R1-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_PYSPAWN_R1 start $(date '+%F %T') țintă $TARGET"
lim 400 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
CLT=/Library/Developer/CommandLineTools
PYF=$CLT/Library/Frameworks/Python3.framework/Versions/3.9
APP=$PYF/Resources/Python.app/Contents/MacOS/Python
echo "=== pas 1: sistem și HAO"
sw_vers | tr '\n' ' '; echo; uname -m; sysctl -n machdep.cpu.brand_string
echo "libhao: $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-16)  identitate: $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib 2>/dev/null | cut -c1-16)"
for s in hao-spawn-generations haospwn1 _hao_spawn_host_attr _hao_spawn_attr_abi; do
  printf '  libhao conține %-24s %s\n' "$s" "$(LC_ALL=C grep -c -a -- "$s" /usr/lib/hao/libhao.dylib 2>/dev/null)"; done
echo "  /private/var/db/hao-spawn-generations: $(ls -la /private/var/db/hao-spawn-generations 2>&1 | head -5 | tr '\n' '|')"
echo "  libsystem_kernel UUID (HAO așteaptă 7C05B244-CDE5-3C39-83AB-59559F7940AE): $(lim 20 dyld_info -uuid /usr/lib/system/libsystem_kernel.dylib 2>&1 | grep -i -o '[0-9A-F]\{8\}-[0-9A-F-]\{27\}' | tr '\n' ' ')"
echo "=== pas 2: arhitecturile executabilelor implicate"
for f in /usr/bin/python3 $CLT/usr/bin/python3 $PYF/bin/python3.9 "$APP" /usr/bin/arch /usr/bin/true /usr/bin/make /usr/bin/perl $CLT/usr/bin/clang /usr/libexec/hao; do
  [ -e "$f" ] || { echo "  $f: LIPSĂ"; continue; }
  r=$(readlink "$f"); printf '  %-110s archs=[%s] %s B%s\n' "$f" "$(lipo -archs "$f" 2>&1 | tr '\n' ' ')" "$(stat -f %z "$f" 2>/dev/null)" "${r:+ -> $r}"
done
echo "=== pas 3: reproducere (fiecare cu limită 20 s)"
t(){ local lab="$1"; shift; local o; o=$(lim 20 nice -n 15 "$@" 2>&1); local rc=$?; printf '  %-46s rc=%-3s %s\n' "$lab" "$rc" "$(printf '%s' "$o" | head -3 | tr '\n' '|' | cut -c1-300)"; }
t "a) /usr/bin/python3 -c print"                /usr/bin/python3 -c 'print("PY-OK")'
t "b) CLT usr/bin/python3"                      $CLT/usr/bin/python3 -c 'print("PY-OK")'
t "c) bin/python3.9 (lansatorul pythonw)"        $PYF/bin/python3.9 -c 'print("PY-OK")'
t "d) Python.app direct (fără binpref)"          env PYTHONHOME=$PYF "$APP" -c 'import platform,sys;print("PY-OK",platform.machine(),sys.version.split()[0])'
t "e) arch -arm64 /usr/bin/true"                arch -arm64 /usr/bin/true
t "f) arch -arm64e /usr/bin/true"               arch -arm64e /usr/bin/true
t "g) arch -x86_64 /usr/bin/true"               arch -x86_64 /usr/bin/true
t "h) arch -arm64 Python.app -c print"          env PYTHONHOME=$PYF arch -arm64 "$APP" -c 'print("PY-OK")'
t "i) arch -x86_64 Python.app -c print"         env PYTHONHOME=$PYF arch -x86_64 "$APP" -c 'print("PY-OK")'
t "j) /usr/bin/true simplu (martor)"            /usr/bin/true
echo "=== pas 4: recensământ — cine mai cere binpref/archpref (aceeași familie), max 150 s"
for d in /usr/bin /usr/sbin /usr/libexec /bin /sbin $CLT/usr/bin $CLT/usr/libexec $PYF/bin; do
  [ -d "$d" ] && find "$d" -maxdepth 2 -type f -perm -111 -size -60000k 2>/dev/null
done | lim 150 nice -n 19 xargs -n 50 env LC_ALL=C grep -l -a -E 'posix_spawnattr_set(binpref|archpref)_np' 2>/dev/null | sort -u > /tmp/gg_pyspawn_bp.$$
echo "  executabile care importă setbinpref/setarchpref: $(wc -l < /tmp/gg_pyspawn_bp.$$)"
sed 's/^/    /' /tmp/gg_pyspawn_bp.$$ | head -60; rm -f /tmp/gg_pyspawn_bp.$$
echo "=== pas 5: rapoarte .ips/.crash ale python în 7 zile"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -mtime -7 -iname '*ython*' 2>/dev/null | head -10
REMOTE
echo "GG_PYSPAWN_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"
