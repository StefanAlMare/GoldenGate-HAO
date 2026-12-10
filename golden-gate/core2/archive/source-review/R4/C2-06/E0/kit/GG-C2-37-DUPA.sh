#!/bin/bash
# GG-C2-37 · CORE2 · în Golden ca USER, DOAR CITIRE (~90 s), după GG-C2-36 și repornire. Deschide Safari 40 s, apoi verifică:
# garda din cache (marcaj GG_E_R2_ARCHIVE), căderi Safari/LoginItems/photolibraryd/MTLCompilerService de la pornire, NTFS după port upgrade, MacPorts.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
B=$(sysctl -n kern.boottime | sed 's/.*sec = \([0-9]*\).*/\1/'); echo "pornit: $(date -r $B '+%H:%M')  build $(sw_vers -buildVersion)"
open -a Safari; sleep 40; echo "Safari după 40 s: $(pgrep -x Safari >/dev/null && echo rulează || echo OPRIT)"
log show --last boot --style compact --predicate 'eventMessage CONTAINS "GG_E_R2_ARCHIVE" OR eventMessage CONTAINS "GG_E_R4_ABI"' 2>/dev/null | grep -v '^Timestamp' | awk '{print $4}' | sort | uniq -c | sort -rn | head -12
echo "-- căderi de la pornire:"; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name '*.ips' -newermt "@$B" 2>/dev/null | sed 's|.*/||; s/-20[0-9-]*\.ips//' | sort | uniq -c | sort -rn | head -15
echo "-- NTFS:"; mount | grep -i -E 'ntfs|fuse' ; /opt/local/bin/ntfs-3g --version 2>&1 | head -1; tail -3 /private/var/log/goldengate-ntfsd.log 2>/dev/null
echo "-- MacPorts:"; /opt/local/bin/port version 2>&1; /opt/local/bin/port outdated 2>&1 | head -12; id macports 2>&1
echo GG_C2_37=GATA
