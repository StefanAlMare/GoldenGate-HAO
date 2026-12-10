#!/bin/bash
# GG-CAMIND-R3 remote (MacBook). DOAR CITIRE: fără sudo, nu oprește și nu pornește nimic.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-CAMIND-R3"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >> "$D/rap/progres.txt"; }
say "A: ControlCenter + avconferenced, toate categoriile, 01:09–01:18"
l1 400 log show --start "2026-12-08 01:09:00" --end "2026-12-08 01:18:00" --style compact --predicate 'process == "ControlCenter" OR process == "avconferenced" OR process == "FaceTime" OR process == "Photo Booth"' > rap/a_log.txt 2>&1
echo "COD_IESIRE $?" >> rap/a_log.txt
awk '{print $4, $5}' rap/a_log.txt | sed 's/\[[0-9:a-f]*\]//' | sort | uniq -c | sort -rn | head -60 > rap/a_categorii.txt
egrep -i 'video|camera|effect|module|menu ?extra|status ?item|reaction|portrait|studio|presenter|gesture|AVControlCenter|cam:' rap/a_log.txt | egrep -v 'sensor-indicators' > rap/a_video.txt
say "B: ControlCenter + avconferenced, ultimele 10 min (starea actuală)"
l1 300 log show --last 10m --style compact --predicate 'process == "ControlCenter" OR process == "avconferenced"' > rap/b_log.txt 2>&1
egrep -i 'video|camera|effect|module|menu ?extra|status ?item|reaction|AVControlCenter' rap/b_log.txt > rap/b_video.txt
say "C: preferințe ControlCenter și avconferenced (doar citire)"
{ defaults read com.apple.controlcenter 2>&1; echo "=== byHost"; defaults -currentHost read com.apple.controlcenter 2>&1; echo "=== videoconference"; defaults read com.apple.videoconference.camera 2>&1 | head -60; } > rap/c_prefs.txt
wc -l rap/*.txt > rap/numar.txt
say "gata"; touch rap/GATA
