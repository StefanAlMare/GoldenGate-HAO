#!/bin/bash
# GG-SPOTLIGHT-R1 — partea de pe MacBook. Doar citire: fără sudo, nu oprește și nu repornește nimic.
# Scrie doar în ~/Developer/GG-SPOTLIGHT-R1 (pachetul primit); totul se șterge la final de scriptul de pe iMac.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-SPOTLIGHT-R1"; O="$D/rap"; mkdir -p "$O"
al(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
{
echo "=== A. probă in-proces (CoreSpotlight / SpotlightDaemon / HybridSearchRuntime x86_64)"
al 60 "$D/gg_spot_probe" 2>&1; echo "  cod ieșire: $?"
echo "=== B. fișiere"
for f in /usr/libexec/hybridsearchd \
  /System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support/corespotlightd \
  /System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support/managedcorespotlightd; do
  echo "  $(shasum -a 256 "$f" 2>/dev/null | cut -c1-12) $(lipo -archs "$f" 2>/dev/null) $f"
  echo "    referă corespotlight_compat: $(grep -a -c corespotlight_compat "$f" 2>/dev/null)"
done
ls -l /usr/lib/corespotlight_compat.dylib 2>&1 | sed 's/^/  /'
echo "  /usr/lib/hao: $(ls /usr/lib/hao 2>/dev/null | tr '\n' ' ')"
echo "=== C. procese și ce biblioteci GG/HAO au mapate"
for p in corespotlightd managedcorespotlightd hybridsearchd mds mds_stores mdworker_shared Spotlight WindowServer Finder; do
  for i in $(pgrep -x "$p" | head -2); do
    echo "  $p pid $i de $(ps -o etime= -p "$i" | tr -d ' ') arh=$(ps -o arch= -p "$i" 2>/dev/null | tr -d ' ')"
    lsof -p "$i" 2>/dev/null | awk '{print $NF}' | grep -E '/usr/lib/hao/|GG|libhao|corespotlight_compat' | sort -u | sed 's/^/      /'
  done
done
echo "=== D. launchd"
launchctl list 2>/dev/null | grep -i -E 'spotlight|hybridsearch|metadata\.mds' | sed 's/^/  /'
for j in com.apple.corespotlightd com.apple.managedcorespotlightd com.apple.hybridsearchd; do
  launchctl print "gui/$(id -u)/$j" 2>/dev/null | grep -E '^\s*(state|runs|last exit code|pid|program|path) ' | sed "s/^/  $j /"
done
echo "=== E. indexul Spotlight (doar stare)"
al 20 mdutil -s / /System/Volumes/Data 2>&1 | sed 's/^/  /'
echo "=== F. căderi azi"
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -E "^(hybridsearchd|corespotlightd|managedcorespotlightd|mds|mds_stores|Spotlight)-$(date +%Y-%m-%d)" | sed -E 's/-[0-9]{4}-.*//' | sort | uniq -c | sed 's/^/  /'
echo "=== G. jurnal hybridsearchd (ultimele 45 min): erori/fault + ultimele mesaje înainte de cădere"
al 100 log show --last 45m --style compact --predicate 'process == "hybridsearchd"' 2>/dev/null > "$O/hs.log"
echo "  linii: $(grep -c . "$O/hs.log")"
grep -a -i -E 'fatal|assert|precondition|unexpectedly|error|fault|fail|model|asset|unavailable|not supported|ANE|neural' "$O/hs.log" | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//' | cut -c1-260 | sort | uniq -c | sort -rn | head -40 | sed 's/^/  /'
echo "  --- ultimele 25 de linii înainte de fiecare din ultimele 2 reporniri"
awk '/hybridsearchd\[/{split($0,a,"[");split(a[2],b,":");pid=b[1]; if(pid!=last && last!=""){print "  ### pid " last " -> " pid; for(i=n-25;i<n;i++) if(i>=0) print "    " buf[i%25]} last=pid} {buf[n%25]=substr($0,1,240); n++}' "$O/hs.log" | tail -60
echo "=== H. jurnal corespotlightd/managedcorespotlightd (ultimele 45 min)"
al 100 log show --last 45m --style compact --predicate '(process == "corespotlightd" OR process == "managedcorespotlightd") AND (messageType == error OR messageType == fault OR eventMessage CONTAINS[c] "selector" OR eventMessage CONTAINS[c] "exception")' 2>/dev/null > "$O/cs.log"
echo "  linii: $(grep -c . "$O/cs.log")"
grep -a -v '^Timestamp' "$O/cs.log" | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//' | cut -c1-260 | sort | uniq -c | sort -rn | head -25 | sed 's/^/  /'
echo "=== sfârșit"
} > "$O/raport.txt" 2>&1
tar czf - -C "$D" rap
