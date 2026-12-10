#!/bin/bash
# GG-HEVC-R20 remote (MacBook). Fără sudo; nu scrie în sistem. Progres pe stderr; tar cu rapoarte pe stdout; apoi șterge tot.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-HEVC-R20"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >&2; }
say "A: codare + decodare HEVC/H264 prin VideoToolbox"
l1 90 "$D/gg_vt_roundtrip" > rap/rt.txt 2>&1; echo "COD_IESIRE $?" >> rap/rt.txt
say "B: decodoare video pe disc (VideoToolbox/Cryptex)"
{ find /System/Library/VideoDecoders /System/Library/VideoEncoders /Library/VideoDecoders /Library/VideoEncoders /System/Library/PrivateFrameworks/VideoToolbox.framework /System/Library/Frameworks/VideoToolbox.framework -maxdepth 3 2>/dev/null | head -40
  find /System/Library/Extensions -maxdepth 1 -iname '*HEVC*' -o -maxdepth 1 -iname 'AppleAVD*' -o -maxdepth 1 -iname '*VideoDecoder*' 2>/dev/null | head; } > rap/disc.txt 2>&1
say "C: jurnal decodor (6 h): mesaje VideoToolbox/avconferenced despre decodor"
l1 150 /usr/bin/log show --last 6h --info --debug --style compact --predicate 'process IN {"avconferenced","VTDecoderXPCService","mediaserverd","FaceTime"} AND (eventMessage CONTAINS[c] "VCHardwareSettings" OR eventMessage CONTAINS[c] "decoder" OR eventMessage CONTAINS[c] "VideoToolbox")' 2>/dev/null | cut -c1-260 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/0x[0-9a-f]+/,"0x",k); gsub(/[0-9]+/,"N",k); if(!(k in s)){s[k]=1; print}}' | head -50 > rap/log-dec.txt
say "gata; trimit rapoartele"
tar czf - -C "$D" rap
cd "$HOME" && rm -rf "$D"
