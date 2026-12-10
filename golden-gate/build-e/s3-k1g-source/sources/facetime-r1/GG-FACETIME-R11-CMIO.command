#!/bin/bash
# GG-FACETIME-R11-CMIO v2 — DOAR CITIRE (fără sudo, nimic modificat). GG-ISS-028: com.apple.cmio.registerassistantservice cade în
# _pthread_tsd_cleanup: un destructor TSD aflat într-o imagine deja descărcată (adresa se termină mereu în ...72d).
# v1 a expirat: otool -tv pe binare mari + rezultate ținute de head până la final. v2: fără dezasamblare, limită de timp
# pe fiecare comandă, fiecare rezultat afișat imediat. O singură conexiune SSH (o parolă).
#   pas 1 jurnalul serviciului din ultimele 3 h (încărcări / descărcări de plugin-uri, camera)
#   pas 2 plugin-urile CMIO/DAL, UVC și pluginul Metal AIR de pe disc
#   pas 3 în fiecare candidat x86_64: importă pthread_key_create? are început de funcție la offset ...72d în pagină?
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/CMIO-R11-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R11 v2 start $(date '+%F %T') țintă $TARGET"
lim 290 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
echo "=== pas 1: jurnalul serviciului (ultimele 3 h)"
l1 60 /usr/bin/log show --last 3h --info --style compact --predicate 'process CONTAINS "registerassistant"' 2>/dev/null \
  | grep -i -E 'plugin|bundle|load|unload|dlopen|dlclose|assistant|DAL|extension|camera|error|fail' | grep -v '^Timestamp' | tail -40 | cut -c1-230
echo "=== pas 2: candidați pe disc"
C=$(mktemp -t gg-r11); trap 'rm -f "$C"' EXIT
for d in /Library/CoreMediaIO/Plug-Ins /System/Library/Frameworks/CoreMediaIO.framework/Versions/A/Resources \
         /Library/Video /System/Library/Video; do
  [ -d "$d" ] && find "$d" -maxdepth 6 -type f -perm -u+x 2>/dev/null
done > "$C"
find /System/Library/Extensions/GeForceAIRPlugin.bundle /System/Library/Extensions/UVCService.kext -type f -perm -u+x 2>/dev/null >> "$C"
sort -u "$C" -o "$C"; echo "  $(wc -l < "$C" | tr -d ' ') fișiere executabile candidate"
echo "=== pas 3: pthread_key_create + funcție la ...72d (afișez pe măsură ce verific)"
n=0
while IFS= read -r f; do
  l1 5 lipo -archs "$f" 2>/dev/null | grep -q x86_64 || continue
  n=$((n+1)); sz=$(stat -f %z "$f")
  k=$(l1 10 nm -u -arch x86_64 "$f" 2>/dev/null | grep -c -E '_pthread_key_create|__tlv_bootstrap')
  m=$(l1 15 dyld_info -arch x86_64 -function_starts "$f" 2>/dev/null | grep -o -i -E '0x[0-9a-f]*72d' | head -4 | tr '\n' ' ')
  [ -n "$m" ] || m=$(l1 10 nm -n -arch x86_64 "$f" 2>/dev/null | awk 'tolower($1) ~ /72d$/ {print $1"("$3")"}' | head -3 | tr '\n' ' ')
  echo "  $(basename "$f") | tsd=$k | funcție@..72d: ${m:-—} | $sz B | $f"
done < "$C"
echo "  verificate $n fișiere Mach-O x86_64"
echo "=== serviciul acum"
pgrep -lf registerassistantservice | head -3
REMOTE
echo "GG_FACETIME_R11 v2 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"
