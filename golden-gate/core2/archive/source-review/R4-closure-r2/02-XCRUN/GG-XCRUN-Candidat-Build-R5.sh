#!/bin/bash
# GG-XCRUN-CANDIDAT-BUILD-R5 — ruleaza pe iMac. Continua constructia din R3 PE MacBook (obiectele .o sunt deja compilate).
# R3 s-a oprit doar la `ar rcs` (/usr/bin/ar e un shim xcrun, pica pe E). R5 foloseste ar din CLT direct, prin PATH privat.
# R4 a cautat un fisier .sha256-nou care exista doar pe iMac; R5 verifica direct hash-ul sursei de pe MacBook.
# Scrie DOAR in ~/Developer/GoldenGate-XCRUN-R1 pe MacBook. Nu instaleaza nimic, nu atinge System/HAO instalat.
set -u
MB=OWNER@<IP-LAN>; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Candidat-Build-R5-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
CM="/tmp/ggxc-$$"; SSH="ssh -o ControlMaster=auto -o ControlPath=$CM -o ControlPersist=600 -o ConnectTimeout=10"
echo "-- parola MacBook (o data)"
$SSH -T $MB 'bash -s' <<'REMOTE'
set -u
D="$HOME/Developer/GoldenGate-XCRUN-R1"; cd "$D/source" || { echo "STOP: lipseste $D/source"; exit 1; }
CLT=/Library/Developer/CommandLineTools
[ -x "$D/toolchain/clang" ] || { echo "STOP: lipseste wrapper clang"; exit 1; }
SHA=d56d34285870608ccded419a9181a12f2e29b50dbef8c8a4bfd346cc27f9615b
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = "$SHA" ] || { echo "STOP: runtime.c nu e cel patch-uit (asteptat $SHA, gasit $(shasum -a 256 src/runtime.c | cut -c1-64))"; exit 1; }
grep -q GG-XCRUN-R1 src/runtime.c || { echo "STOP: patch absent"; exit 1; }
echo "runtime.c patch-uit verificat: $SHA"
mkdir -p "$D/bin"
for t in ar ranlib; do [ -x "$CLT/usr/bin/$t" ] && printf '#!/bin/sh\nexec %s/usr/bin/%s "$@"\n' "$CLT" "$t" > "$D/bin/$t" && chmod 755 "$D/bin/$t"; done
ls -l "$D/bin"
export PATH="$D/bin:$PATH"
echo "ar rezolvat la: $(command -v ar)"
$CLT/usr/bin/make -j2 CC="$D/toolchain/clang" B=build HAO_LIBDIR="$D/source/build" build/libhao.dylib build/hao build/hao-stub build/front/stub.o > "$D/make-r4.log" 2>&1; rc=$?
echo "make rc=$rc"; tail -6 "$D/make-r4.log" | cut -c1-220
[ $rc -eq 0 ] || { echo "STOP: vezi $D/make-r4.log pe MacBook"; grep -nE 'error|Error|not found' "$D/make-r4.log" | head -15 | cut -c1-300; exit 1; }
ls -la build/libhao.dylib build/hao build/hao-stub build/front/stub.o
shasum -a 256 build/libhao.dylib build/hao build/hao-stub | cut -c1-90
echo "HAO instalat: $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-64)  (candidat difera = asteptat)"
echo "siruri adaptor v^ci^^c^c in candidat: $(/usr/bin/grep -a -c 'v^ci^^c^c' build/libhao.dylib)  | in instalat: $(/usr/bin/grep -a -c 'v^ci^^c^c' /usr/lib/hao/libhao.dylib 2>/dev/null)"
echo "GG_XCRUN_CANDIDAT_BUILD_OK"
REMOTE
rc=$?
$SSH $MB 'tail -80 "$HOME/Developer/GoldenGate-XCRUN-R1/make-r4.log"' > "$R/make-r4-ultimele-80.log" 2>/dev/null
cp "$R/make-r4-ultimele-80.log" "$HOME/Desktop/Golden/" 2>/dev/null
$SSH -O exit $MB 2>/dev/null; echo "rc=$rc  jurnal: $LOG"
