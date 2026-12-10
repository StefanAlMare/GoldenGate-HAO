#!/bin/bash
# GG-CAMIND-R1 remote (MacBook). DOAR CITIRE: fără sudo, fără atașare la procese, nu oprește și nu pornește nimic.
# Rulează DETAȘAT (nohup): scrie rap/ și rap/GATA.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-CAMIND-R1"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >> "$D/rap/progres.txt"; }
P='FaceTime|Photo Booth|avconferenced|VDCAssistant|AppleCameraAssistant|UVCAssistant|cmio|CMIO|ControlCenter|SystemUIServer|ContinuityCapture|videoeffect|VideoEffect|sensor|Sensor|systemstatus|replayd|callservicesd|camera|Camera|tccd'

say "A: procese relevante"
{ echo "acum: $(date '+%F %T')  boot: $(sysctl -n kern.boottime)"; uname -a; sw_vers
  echo "--- ps (filtrat)"; ps axww -o pid,ppid,user,lstart,etime,stat,command | egrep -i "$P" | grep -v egrep
} > rap/a_procese.txt 2>&1

say "B: camera în uz? (AVCaptureDevice prin JXA nativ, fără TCC, fără pornirea camerei)"
cat > b.js <<'JS'
ObjC.import('AVFoundation');
var out=[];
var arr=$.AVCaptureDevice.devicesWithMediaType($.AVMediaTypeVideo);
for (var i=0;i<arr.count;i++){ var d=arr.objectAtIndex(i);
  out.push(ObjC.unwrap(d.localizedName)+' | uid='+ObjC.unwrap(d.uniqueID)+' | model='+ObjC.unwrap(d.modelID)+' | connected='+d.connected+' | suspended='+d.suspended+' | inUseByAnotherApplication='+d.inUseByAnotherApplication); }
out.push('dispozitive video: '+arr.count);
out.join('\n');
JS
{ for k in 1 2 3; do echo "--- citirea $k ($(date +%T))"; l1 25 osascript -l JavaScript b.js; echo "rc=$?"; sleep 3; done; } > rap/b_inuse.txt 2>&1

say "C: ioreg camera USB + clienți IOKit deschiși (cine ține camera)"
{ l1 40 ioreg -l -w0 -r -c IOUSBHostDevice | perl -ne 'if(/\+-o (.*)</){$n=$1} print if $n=~/FaceTime|Camera|UVC/i' | head -400
  echo "--- IOUserClientCreator (toate, filtrate pe camera/USB video)"
  l1 40 ioreg -l -w0 | egrep -i 'IOUserClientCreator' | egrep -i "$P|VDC|UVC" | sort | uniq -c
} > rap/c_ioreg.txt 2>&1

say "D: rapoarte de cădere ultimele 12 h"
{ for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do echo "### $d"; find "$d" -maxdepth 2 -type f -mmin -720 2>/dev/null | egrep -i "$P|WindowServer|Weather|Safari" | while read -r f; do ls -l "$f"; done; done
  echo "--- primele linii din rapoartele camerei"
  find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 2 -type f -mmin -720 2>/dev/null | egrep -i 'cmio|VDC|avconf|FaceTime|Photo|ControlCenter|UVC|Camera' | while IFS= read -r f; do echo "=== $f"; head -c 2500 "$f"; echo; grep -m8 -E '"symbol"|_pthread_tsd_cleanup|"exception"' "$f"; done
} > rap/d_crash.txt 2>&1

say "E: jurnal 3 h — camera/CMIO/ControlCenter/indicator"
l1 150 log show --last 3h --style compact --predicate 'subsystem CONTAINS[c] "cmio" OR subsystem CONTAINS[c] "controlcenter" OR subsystem CONTAINS[c] "systemstatus" OR subsystem CONTAINS[c] "sensor" OR process == "avconferenced" OR process == "FaceTime" OR process == "Photo Booth" OR process == "ControlCenter" OR process CONTAINS[c] "Assistant" OR eventMessage CONTAINS[c] "camera" OR eventMessage CONTAINS[c] "RunningSomewhere"' > rap/e_log_brut.txt 2>&1
egrep -i 'camera|video|cmio|sensor|indicator|attribut|inuse|in use|running|startRunning|stopRunning|session|activity|recording|crash|terminat|exit|invalidat' rap/e_log_brut.txt | tail -1500 > rap/e_log_filtrat.txt
wc -l rap/e_log_brut.txt rap/e_log_filtrat.txt > rap/e_numar.txt

say "F: preferințe ControlCenter (doar citire) și lansări launchd ale serviciilor camerei"
{ defaults read com.apple.controlcenter 2>&1 | egrep -i 'video|camera|sensor|indicator|NSStatusItem' 
  echo "--- launchctl print (user/gui) pentru serviciile camerei"
  U=$(id -u); l1 20 launchctl print gui/$U 2>/dev/null | egrep -i 'cmio|VDC|avconf|camera|UVC|systemstatus|sensor' | head -80
  l1 20 launchctl print system 2>/dev/null | egrep -i 'cmio|VDC|camera|UVC|systemstatus|sensor' | head -80
  for s in com.apple.cmio.registerassistantservice com.apple.cmio.VDCAssistant com.apple.cmio.AppleCameraAssistant com.apple.cmio.UVCAssistant; do echo "=== $s"; l1 10 launchctl print system/$s 2>&1 | egrep -i 'state|pid|runs|last exit|spawn' | head -12; done
} > rap/f_cc.txt 2>&1

say "gata"
rm -f b.js
touch "$D/rap/GATA"
