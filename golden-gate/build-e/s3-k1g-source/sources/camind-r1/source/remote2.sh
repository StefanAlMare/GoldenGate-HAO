#!/bin/bash
# GG-CAMIND-R2 remote (MacBook). DOAR CITIRE: fără sudo, fără atașare la procese, nu oprește și nu pornește nimic.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-CAMIND-R2"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >> "$D/rap/progres.txt"; }
BOOT=$(sysctl -n kern.boottime | sed 's/.*sec = \([0-9]*\),.*/\1/'); START=$(date -r "$BOOT" '+%Y-%m-%d %H:%M:%S')
say "A: stare acum (procese camera, pornire $START)"
{ echo "acum: $(date '+%F %T')  pornire: $START"
  ps axww -o pid,user,lstart,etime,command | egrep -i 'FaceTime|Photo Booth|avconferenced|VDCAssistant|UVCAssistant|registerassistant|ContinuityCapture|ControlCenter|systemstatusd' | grep -v egrep
} > rap/a_stare.txt 2>&1
say "B: camera în uz? (AVCaptureDevice încărcat explicit în JXA)"
cat > b.js <<'JS'
ObjC.import('Foundation');
$.NSBundle.bundleWithPath('/System/Library/Frameworks/AVFoundation.framework').load;
var C=$.NSClassFromString('AVCaptureDevice'); var out=[];
var arr=C.devicesWithMediaType('vide');
for (var i=0;i<arr.count;i++){ var d=arr.objectAtIndex(i);
  out.push(ObjC.unwrap(d.localizedName)+' | model='+ObjC.unwrap(d.modelID)+' | connected='+d.connected+' | suspended='+d.suspended+' | inUseByAnotherApplication='+d.inUseByAnotherApplication); }
out.push('dispozitive video: '+arr.count); out.join('\n');
JS
{ for k in 1 2; do echo "--- citirea $k ($(date +%T))"; l1 40 osascript -l JavaScript b.js; echo "rc=$?"; sleep 3; done; } > rap/b_inuse.txt 2>&1
rm -f b.js
say "C: jurnal de la pornire, doar indicator + cameră (poate dura până la 8 min)"
l1 480 log show --start "$START" --style compact --predicate '(subsystem == "com.apple.controlcenter" AND category == "sensor-indicators") OR subsystem BEGINSWITH "com.apple.systemstatus" OR process == "systemstatusd" OR process == "VDCAssistant" OR process == "UVCAssistant" OR process == "com.apple.cmio.registerassistantservice" OR (process == "avconferenced" AND (subsystem == "com.apple.cmio" OR subsystem == "com.apple.cameracapture")) OR process == "Photo Booth" OR (process == "FaceTime" AND subsystem == "com.apple.cameracapture")' > rap/c_log.txt 2>&1
echo "COD_IESIRE $?" >> rap/c_log.txt
grep -E 'sensor-indicators|systemstatus' rap/c_log.txt | grep -v -E 'loc:|\[loc\]' > rap/c_indicator.txt
egrep -i 'Client Connect|Client Disconnect|start|stop|stream|invalidat|died|crash|exit|terminat' rap/c_log.txt | egrep -v 'loc:' > rap/c_camera.txt
wc -l rap/c_*.txt > rap/c_numar.txt
say "gata"; touch rap/GATA
