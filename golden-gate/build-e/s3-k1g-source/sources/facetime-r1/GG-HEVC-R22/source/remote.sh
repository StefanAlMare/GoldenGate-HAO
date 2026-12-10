#!/bin/bash
# GG-HEVC-R22 remote (MacBook). DOAR CITIRE (lldb pe fișier, fără atașare la procese; fără sudo). Rulează DETAȘAT (nohup): scrie rap/ și rap/GATA; șterge comanda de pe iMac, după ce a adus rapoartele.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-HEVC-R22"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >> "$D/rap/progres.txt"; }
BIN=""; for b in /usr/libexec/avconferenced /System/Library/PrivateFrameworks/AVConference.framework/Versions/A/XPCServices/avconferenced.xpc/Contents/MacOS/avconferenced; do [ -x "$b" ] && { BIN="$b"; break; }; done
[ -n "$BIN" ] || BIN=$(find /usr/libexec /System/Library -maxdepth 6 -name avconferenced -type f 2>/dev/null | head -1)
echo "binar: $BIN" > rap/info.txt
LL(){ n="$1"; shift; l1 "$1" lldb --batch -o "target create --arch x86_64 $BIN" "${@:2}" > "rap/$n.txt" 2>&1; echo "COD_IESIRE $?" >> "rap/$n.txt"; }
say "A: simboluri VCDefaults (toate cheile de configurare)"
LL sym3 170 -o 'image lookup -r -s "VCDefaults" AVConference'
say "B: dezasamblare canDoHEVC / supportsHEVCDecoding / supportHEVC / isHEVCDecodeSupportedForHardwareSettingsMode"
LL dis2 170 -o 'disassemble -n "-[VCHardwareSettingsMac canDoHEVC]"' -o 'disassemble -n "+[VCHardwareSettings supportsHEVCDecoding]"' -o 'disassemble -n "-[VCHardwareSettings supportHEVC]"' -o 'disassemble -n "+[VCHardwareSettings isHEVCDecodeSupportedForHardwareSettingsMode:]"' -o 'disassemble -n "-[VCModeSpecificHardwareSettings vcpSupportsHEVCDecoder]"'
say "C: dezasamblare -[VCHardwareSettingsMac init] (de unde vine tuplul {…MacBookPro9,1…})"
LL dis3 170 -o 'disassemble -n "-[VCHardwareSettingsMac init]"'
say "gata"
touch "$D/rap/GATA"
