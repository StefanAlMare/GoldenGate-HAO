#!/bin/bash
# GG-C2-R6F-Construire · CORE2 · ISS-039 · PATCH-028 (decizia lui Alex 10.12 12:51: „1” = reparația JIT ca pas în construcția HAO a cache-ului).
# Cryptex R6F = familia x86_64 R6E (GG-R6C/run-r6e-20261209-003007, verificată PASS, folosită doar ca intrare, clonă APFS) + etapa JSC-AVX
# + împachetarea HAO standard (GG-R5B gg_r5b_pack.py: os.dmg nou din baza Apple, sigilat, citire înapoi). Etapa JSC-AVX (kit/jscavx/gg_jscavx):
# în JavaScriptCore (macOS + iOSSupport) collectCPUFeatures ia AVX din CPUID.1:ECX[28] (ramura WebKit non-Darwin) în loc de „Set” fix pe Darwin;
# același număr de octeți, hash-ul paginii 4 KiB din semnătura subcache-ului refăcut. Pe procesoare cu AVX rezultatul e identic cu R6E.
# La o reconstrucție a cache-ului etapa se rulează din nou după construire (unealta refuză un JavaScriptCore necunoscut).
# Rulează pe iMac din contul obișnuit; parola o dată (împachetarea e root). Scrie doar în GG-CORE2/R6F. Nu instalează (aceea e GG-C2-66).
set -u
G="$HOME/Desktop/Golden"; C="$G/GG-CORE2/R6F"; TS=$(date +%Y%m%d-%H%M%S); RUN="$C/run-r6f-$TS"; mkdir -p "$RUN" "$C/rapoarte"; OUT="$C/rapoarte/Construire-R6F-$TS.txt"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
SRC="$G/GG-R6C/run-r6e-20261209-003007"; PRODUCER="$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/producer"
BASE_DMG="$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg"; BASE_BYTES=14295236608
PACK="$G/GG-R5B/tools/gg_r5b_pack.py"; PACKSHA=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93; GJ="$G/GG-CORE2/C2-06/E0/kit/jscavx/gg_jscavx"; GJSHA=c2cc28f93572e2719d0ca47f08bb38f53924cec3b5a727bf050f404c281660fe; PY=/opt/local/bin/python3.14
KA=""; T0=$(date +%s); trap '[[ -n $KA ]] && kill $KA 2>/dev/null' EXIT
fin(){ echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_C2_R6F_CONSTRUIRE=$1"; echo "Raport: $OUT"; [[ $1 == PASS* ]] && exit 0; exit 1; }
stop(){ echo "STOP: $*"; fin "FAIL"; }
sha(){ /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
[[ $EUID == 0 ]] && { echo 'Pornește din contul obișnuit (fără sudo).'; exit 2; }
echo "=== 1. intrări"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $PACK && $(sha "$PACK") == "$PACKSHA" ]] || stop 'unealta de împachetare GG-R5B lipsește sau diferă'
[[ -f $GJ && $(sha "$GJ") == "$GJSHA" ]] || stop 'gg_jscavx lipsește sau diferă'
[[ -f $BASE_DMG && $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop 'os.dmg-ul Apple de bază lipsește sau are altă mărime'
/usr/bin/grep -q '"verdict": "PASS"' "$SRC/readback.json" || stop 'familia R6E nu e verificată PASS'
NF=$(/usr/bin/find "$SRC/family" -maxdepth 1 -type f -newer "$SRC/readback.json" | /usr/bin/wc -l | /usr/bin/tr -d ' '); [[ $NF == 0 ]] || stop "familia R6E s-a schimbat după verificare ($NF fișiere)"
LIBER=$(/bin/df -g "$G" | /usr/bin/awk 'NR==2{print $4}'); [[ ${LIBER:-0} -ge 40 ]] || stop "spațiu liber $LIBER GB < 40 GB"
echo "  familie R6E verificată PASS, neschimbată; unelte OK; liber $LIBER GB"
echo "  parola de administrator (o singură dată, pentru împachetare):"; sudo -v -p '  Parola (iMac): ' || stop 'parola nu a fost acceptată'
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
echo "=== 2. familia R6F = clonă R6E + etapa JSC-AVX"
mkdir -p "$RUN/family"; for f in "$SRC"/family/*; do /bin/cp -c "$f" "$RUN/family/" || stop "clona $(basename "$f")"; done
( cd "$SRC/family" && /usr/bin/shasum -a 256 dyld_shared_cache_x86_64* ) > "$RUN/r6e.sha"
"$GJ" apply "$RUN/family" | /usr/bin/sed 's/^/  /'; [[ ${PIPESTATUS[0]} == 0 ]] || stop 'etapa JSC-AVX a eșuat'
"$GJ" check "$RUN/family" > /dev/null; [[ $? == 10 ]] || stop 'verificarea etapei JSC-AVX'
( cd "$RUN/family" && /usr/bin/shasum -a 256 dyld_shared_cache_x86_64* ) > "$RUN/r6f.sha"
CH=$(/usr/bin/diff "$RUN/r6e.sha" "$RUN/r6f.sha" | /usr/bin/awk '/^>/{print $3}' | /usr/bin/tr '\n' ' '); echo "  fișiere schimbate față de R6E: $CH"
[[ $CH == 'dyld_shared_cache_x86_64.01 dyld_shared_cache_x86_64.03 ' ]] || stop 's-au schimbat alte fișiere decât .01 și .03'
for f in 01 03; do n=$(/usr/bin/cmp -l "$SRC/family/dyld_shared_cache_x86_64.$f" "$RUN/family/dyld_shared_cache_x86_64.$f" | /usr/bin/wc -l | /usr/bin/tr -d ' '); echo "  .$f: $n octeți diferiți (cod ≤95 + hash-ul paginii ≤32)"; (( n > 0 && n <= 127 )) || stop "prea mulți octeți diferiți în .$f"; done
echo "=== 3. os.dmg nou, sigilat (împachetarea HAO GG-R5B; root; ~12 min)"
STAGE="/private/var/tmp/gg-c2-r6f-pack-$TS"
sudo -n "$PY" -I -B -u "$PACK" "$PRODUCER" "$BASE_DMG" "$RUN/family" "$STAGE" "$RUN/pack.json" 2>&1 | /usr/bin/sed -u 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || stop 'împachetarea a eșuat (vezi pack.json)'
sudo -n /bin/mv "$STAGE/os.dmg" "$RUN/os.dmg" && sudo -n /usr/sbin/chown "$(id -u):$(id -g)" "$RUN/os.dmg" "$RUN/pack.json" && sudo -n /bin/rm -rf "${STAGE:?}" || stop 'mutarea os.dmg'
OSHA=$(sha "$RUN/os.dmg"); echo "  os.dmg R6F: $RUN/os.dmg  $(/usr/bin/stat -f %z "$RUN/os.dmg") B  sha256 $OSHA"
a=$(/usr/bin/mktemp -d /private/tmp/gg-c2-r6f-v.XXXXXX); /usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$a" "$RUN/os.dmg" >/dev/null || stop 'nu pot monta os.dmg R6F'
"$GJ" check "$a/System/Library/dyld" | /usr/bin/sed 's/^/  /'; rc=${PIPESTATUS[0]}; /usr/bin/hdiutil detach "$a" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$a" >/dev/null; rmdir "$a"
[[ $rc == 10 ]] || stop 'os.dmg R6F nu conține etapa JSC-AVX'
echo "$OSHA" > "$RUN/os.dmg.sha256"; ln -sfn "$RUN" "$C/ultima"
fin "PASS os.dmg=$OSHA"
