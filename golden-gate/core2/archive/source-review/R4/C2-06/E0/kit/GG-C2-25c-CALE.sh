#!/bin/bash
# GG-C2-25c · CORE2 · în Golden ca utilizator, ~40 s. După re-login DYLD_INSERT_LIBRARIES lipsea din domeniul utilizatorului și garda n-a intrat
# în Safari/Configurări/LoginItems. Aici: unde se pierde (agentul, launchd, dyld) — fiecare verigă separat. Nu instalează nimic; Safari se
# deschide o dată cu garda pe linia lui de pornire (open --env) și se închide.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; G=/usr/local/lib/gg/libggmtlarchive.dylib
echo "1 domeniu gui: JSC_useJIT=$(launchctl getenv JSC_useJIT) DYLD_INSERT_LIBRARIES=$(launchctl getenv DYLD_INSERT_LIBRARIES)"
echo "2 agenți: $(launchctl print gui/$(id -u) 2>/dev/null | grep -E 'ro.goldengate' | tr -s ' ' | tr '\n' ';')"
launchctl print gui/$(id -u)/ro.goldengate.mtlarchive 2>/dev/null | grep -E 'last exit|state|runs' | tr -s ' ' | tr '\n' ';'; echo
launchctl setenv GG_PROBA_X 1; launchctl setenv DYLD_INSERT_LIBRARIES "$G"
echo "3 setenv ca utilizator: GG_PROBA_X=$(launchctl getenv GG_PROBA_X) DYLD=$(launchctl getenv DYLD_INSERT_LIBRARIES)"
echo "4 dyld în binar Apple (/bin/ls): $(DYLD_INSERT_LIBRARIES=$G DYLD_PRINT_LIBRARIES=1 /bin/ls / 2>&1 >/dev/null | grep -c libggmtlarchive)"
pkill -x Safari; sleep 2; open --env DYLD_INSERT_LIBRARIES="$G" -a Safari; sleep 20
p=$(pgrep -x Safari | head -1); echo "5 Safari cu open --env: pid=${p:-mort} garda=$( [ -n "$p" ] && lsof -p $p 2>/dev/null | grep -c libggmtlarchive) $(log show --last 1m --style compact --predicate 'eventMessage CONTAINS "GG_C2_ARCHIVE"' 2>/dev/null | grep -c Safari) mesaje"
ls -t ~/Library/Logs/DiagnosticReports/Safari*.ips 2>/dev/null | head -1
launchctl unsetenv GG_PROBA_X
echo GG_C2_25c=GATA
