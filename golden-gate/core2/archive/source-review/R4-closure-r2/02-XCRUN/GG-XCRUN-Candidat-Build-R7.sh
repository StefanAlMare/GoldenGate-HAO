#!/bin/bash
# GG-XCRUN-CANDIDAT-BUILD-R7 — ruleaza pe iMac. Aplica corectia v2 a trap-ului dyld_get_image_versions (raspunde ca libdispatch cand apelantul e nativ) pe sursa candidatului DE PE MacBook,
# reconstruieste (incremental) si apoi reia testul privat. Scrie DOAR in ~/Developer/GoldenGate-XCRUN-R1 pe MacBook. Nu instaleaza nimic.
set -u
MB=OWNER@<IP-LAN>; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; G="$HOME/Desktop/Golden"; mkdir -p "$R"
LOG="$R/Candidat-Build-R7-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
[ -f "$G/GG-XCRUN-apply-versions-patch-R2.py" ] || { echo "STOP: lipseste $G/GG-XCRUN-apply-versions-patch-R2.py"; exit 1; }
CM="/tmp/ggxc6-$$"; SSH="ssh -o ControlMaster=auto -o ControlPath=$CM -o ControlPersist=600 -o ConnectTimeout=10"
echo "-- parola MacBook (o data)"
$SSH $MB 'mkdir -p "$HOME/Developer/GoldenGate-XCRUN-R1/patch"' || { echo "STOP: ssh"; exit 1; }
$SSH $MB 'cat > "$HOME/Developer/GoldenGate-XCRUN-R1/patch/apply_versions_patch2.py"' < "$G/GG-XCRUN-apply-versions-patch-R2.py" || { echo "STOP: transfer"; exit 1; }
$SSH -T $MB 'bash -s' <<'REMOTE'
set -u
D="$HOME/Developer/GoldenGate-XCRUN-R1"; cd "$D/source" || { echo "STOP: lipseste $D/source"; exit 1; }
CLT=/Library/Developer/CommandLineTools; PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/opt/local/bin/python3
[ -x "$PY" ] || { echo "STOP: nu gasesc python MacPorts"; exit 1; }
[ -x "$D/toolchain/clang" ] && [ -x "$D/bin/ar" ] || { echo "STOP: lipsesc toolchain/clang sau bin/ar (ruleaza R5)"; exit 1; }
[ -f src/interpose.c.orig-R5 ] || cp -p src/interpose.c src/interpose.c.orig-R5
$PY "$D/patch/apply_versions_patch2.py" src/interpose.c || { echo "STOP: patch neaplicat"; exit 1; }
grep -c 'GG-XCRUN-R1-versions-v2' src/interpose.c
echo "interpose.c sha256: $(shasum -a 256 src/interpose.c | cut -c1-64)"
export PATH="$D/bin:$PATH"
echo "-- reconstruiesc (incremental: interpose.o + relink libhao)"
$CLT/usr/bin/make -j2 CC="$D/toolchain/clang" B=build HAO_LIBDIR="$D/source/build" build/libhao.dylib build/hao build/hao-stub build/front/stub.o > "$D/make-r7.log" 2>&1; rc=$?
echo "make rc=$rc"; /usr/bin/grep -nE 'warning:.*interpose|error' "$D/make-r7.log" | head -10 | cut -c1-300
[ $rc -eq 0 ] || { echo "STOP: vezi $D/make-r7.log"; tail -15 "$D/make-r7.log" | cut -c1-300; exit 1; }
shasum -a 256 build/libhao.dylib build/hao-stub | cut -c1-90
echo "trap _dyld_get_image_versions in candidat: $(/usr/bin/grep -a -c '_dyld_get_image_versions' build/libhao.dylib)  | in instalat: $(/usr/bin/grep -a -c '_dyld_get_image_versions' /usr/lib/hao/libhao.dylib)"
echo "GG_XCRUN_CANDIDAT_BUILD_R7_OK"
REMOTE
rc=$?
$SSH $MB 'tail -60 "$HOME/Developer/GoldenGate-XCRUN-R1/make-r7.log"' > "$R/make-r7-ultimele-60.log" 2>/dev/null
$SSH -O exit $MB 2>/dev/null; echo "rc=$rc  jurnal: $LOG"
[ $rc -eq 0 ] || exit $rc
echo; echo "== reiau testul privat"
bash "$G/GG-XCRUN-Candidat-Test-R1.sh"
