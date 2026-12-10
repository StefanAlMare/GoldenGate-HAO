#!/bin/bash
# GG-HEVC-R19 remote (MacBook). DOAR CITIRE, fără sudo. Progres pe stderr; tar cu rapoarte pe stdout; apoi șterge tot.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-HEVC-R19"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >&2; }
say "A: VideoToolbox (H264/HEVC)"
l1 60 "$D/gg_vt_probe" > rap/vt.txt 2>&1; echo "COD_IESIRE $?" >> rap/vt.txt
say "B: procesor și chei AVConference"
{
echo "=== procesor"
sysctl -n machdep.cpu.brand_string
echo "features: $(sysctl -n machdep.cpu.features)"
echo "leaf7: $(sysctl -n machdep.cpu.leaf7_features 2>/dev/null)"
echo "=== defaults AVConference (chei)"
for d in com.apple.AVConference com.apple.avconferenced /Library/Preferences/com.apple.AVConference /Library/Preferences/com.apple.avconferenced; do echo "-- $d"; l1 5 defaults read "$d" 2>&1 | head -15; done
echo "=== AVConference pe disc?"
ls -la /System/Library/PrivateFrameworks/AVConference.framework/Versions/A/ 2>&1 | head -6
f=/System/Library/PrivateFrameworks/AVConference.framework/Versions/A/AVConference
[ -f "$f" ] && { echo "-- strings HEVC/hardware în AVConference"; l1 60 strings -a "$f" | grep -i -E 'hevc|h265' | sort -u | head -60; }
echo "=== cache partajat (dacă AVConference nu e pe disc)"
ls /System/Volumes/Preboot/*/cryptex1/current/OS/System/Library/dyld 2>/dev/null | head -3
} > rap/avc.txt 2>&1
say "C: jurnal HEVC (6 h)"
l1 150 /usr/bin/log show --last 6h --info --debug --style compact --predicate 'process IN {"avconferenced","callservicesd","FaceTime","mediaserverd","VTDecoderXPCService","VTEncoderXPCService"} AND eventMessage CONTAINS[c] "hevc"' 2>/dev/null | grep -v -E 'Media Blob|^Timestamp' | cut -c1-260 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/0x[0-9a-f]+/,"0x",k); gsub(/[0-9]+/,"N",k); if(!(k in s)){s[k]=1; print}}' | head -60 > rap/log-hevc.txt
say "D: pluginuri VideoToolbox pe disc"
{ ls /System/Library/Extensions 2>/dev/null | grep -i -E 'VA|video|AVD|HEVC' | head; find /System/Library/Extensions -maxdepth 4 -iname '*VADriver*' 2>/dev/null | head; find /System/Library/VideoDecoders /System/Library/VideoEncoders /Library/VideoDecoders -maxdepth 1 2>/dev/null | head -20; } > rap/vtfs.txt 2>&1
say "gata; trimit rapoartele"
tar czf - -C "$D" rap
cd "$HOME" && rm -rf "$D"
