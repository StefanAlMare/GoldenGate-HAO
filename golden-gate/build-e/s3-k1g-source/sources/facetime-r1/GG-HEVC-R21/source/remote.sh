#!/bin/bash
# GG-HEVC-R21 remote (MacBook). DOAR CITIRE (lldb pe fișier, fără atașare la procese; fără sudo). Progres pe stderr; tar pe stdout; apoi șterge tot.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-HEVC-R21"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >&2; }
BIN=""; for b in /usr/libexec/avconferenced /System/Library/PrivateFrameworks/AVConference.framework/Versions/A/XPCServices/avconferenced.xpc/Contents/MacOS/avconferenced; do [ -x "$b" ] && { BIN="$b"; break; }; done
[ -n "$BIN" ] || BIN=$(find /usr/libexec /System/Library -maxdepth 6 -name avconferenced -type f 2>/dev/null | head -1)
echo "binar: $BIN" > rap/info.txt
LL(){ n="$1"; shift; l1 "$1" lldb --batch -o "target create --arch x86_64 $BIN" "${@:2}" > "rap/$n.txt" 2>&1; echo "COD_IESIRE $?" >> "rap/$n.txt"; }
say "A: modul AVConference în cache"
LL mod 60 -o 'image list AVConference'
say "B: dezasamblare VCMediaNegotiatorV2 negotiateStreamGroupConfig:remoteInviteBlob:"
LL dis1 150 -o 'image list AVConference' -o 'disassemble -n "-[VCMediaNegotiatorV2 negotiateStreamGroupConfig:remoteInviteBlob:]"'
say "C: simboluri HEVC / hardware în AVConference"
LL sym1 170 -o 'image lookup -r -s "(HEVC|hevc|H265)" AVConference'
LL sym2 170 -o 'image lookup -r -s "VCHardwareSettings" AVConference'
say "D: preferințe (domenii VideoConference / avconferenced)"
{ for d in com.apple.VideoConference com.apple.avconferenced com.apple.FaceTime /Library/Preferences/com.apple.VideoConference; do echo "-- $d"; l1 5 defaults read "$d" 2>&1 | head -20; done
  echo "-- sysctl hw.model / machdep"; sysctl -n hw.model; sysctl -n hw.optional.avx2_0 2>&1; } > rap/defaults.txt 2>&1
say "gata; trimit rapoartele"
tar czf - -C "$D" rap
cd "$HOME" && rm -rf "$D"
