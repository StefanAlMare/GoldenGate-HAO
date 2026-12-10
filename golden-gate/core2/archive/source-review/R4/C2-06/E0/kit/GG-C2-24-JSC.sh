#!/bin/bash
# GG-C2-24-JSC · CORE2 · în Golden cu sudo. ISS-039 (+ ISS-047 OCC, Safari): JavaScriptCore din Golden 27 emite cod JIT AVX fără să întrebe
# procesorul (OCC 21:56: SIGILL în cod JIT, vcvtsi2sd/vmulsd/vmovq VEX); Q9300 nu are AVX. Reparația SISTEMICĂ fără falsificare CPUID:
# JIT-ul JSC oprit pentru toate procesele (JSC_useJIT=false, JSC_useRegExpJIT=false; JS rulează în interpretorul LLInt, compilat dinainte).
# Pasul 1 = probă (jsc fără / cu opțiuni) și se aplică DOAR dacă opțiunile sunt citite și opresc căderea. Pasul 2 = două joburi launchd
# GoldenGate care pun variabilele în domeniul sistem și în domeniul fiecărui utilizator la pornire + acum. Nu atinge fișiere Apple. --revert le scoate.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; UID_=$(id -u "$U"); L=ro.goldengate.jsc-nojit
A=/Library/LaunchAgents/$L.plist; D=/Library/LaunchDaemons/$L.plist; S=/usr/local/libexec/gg-jsc-nojit.sh
die(){ echo "OPRIT: $*"; echo GG_C2_24_JSC=FAIL; exit 1; }
if [[ ${1:-} == --revert ]]; then
  launchctl bootout system "$D" 2>/dev/null; launchctl bootout "gui/$UID_" "$A" 2>/dev/null; rm -f "$A" "$D" "$S"
  for k in JSC_useJIT JSC_useRegExpJIT; do launchctl unsetenv $k; launchctl asuser "$UID_" launchctl unsetenv $k; done
  echo 'scos (aplicațiile pornite de acum folosesc din nou JIT)'; echo GG_C2_24_JSC=REVERT; exit 0; fi
# r2 (21:15): jsc din sistem e un stub HAO (rulează felia arm64 tradusă) ⇒ nu spune nimic despre JSC nativ x86_64. Proba folosește gg-jschost:
# un program x86_64 NATIV construit pe iMac (kit/jsc-host) care rulează JS prin JavaScriptCore.framework, exact ca WebView-ul din OCC.
J=$(dirname "$0")/gg-jschost; [[ -x $J ]] || die "lipsește $J"
r1=$(sudo -u "$U" "$J" 2>&1 | grep -v '^dyld' | tail -1); c1=$?; echo "JS cu JIT (ca acum): ${r1:0:120}"
r2=$(sudo -u "$U" env JSC_useJIT=false JSC_useRegExpJIT=false "$J" 2>&1 | grep -v '^dyld' | tail -1); echo "JS cu JIT oprit din mediu: ${r2:0:120}"
o=$(sudo -u "$U" env JSC_useJIT=false JSC_dumpOptions=1 "$J" 1 2>&1 | grep -i -m1 'useJIT='); echo "opțiunea citită de JSC: ${o:-NU}"
[[ $r2 == gg-js-ok* && -n $o ]] || die 'JSC nativ nu ia în seamă opțiunea sau tot cade cu JIT oprit: nu aplic.'
[[ $r1 == gg-js-ok* ]] && echo 'INFO: cu JIT n-a căzut în probă (drumul AVX nu s-a atins aici); aplic oricum, căderea OCC e dovedită.'
mkdir -p /usr/local/libexec; cat > "$S" <<'SH'
#!/bin/sh
launchctl setenv JSC_useJIT false; launchctl setenv JSC_useRegExpJIT false
SH
chmod 755 "$S"; chown 0:0 "$S"
for P in "$A" "$D"; do cat > "$P" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>Label</key><string>$L</string><key>ProgramArguments</key><array><string>$S</string></array><key>RunAtLoad</key><true/></dict></plist>
PL
chmod 644 "$P"; chown 0:0 "$P"; plutil -lint "$P" >/dev/null || die "plist $P"; done
launchctl bootstrap system "$D" 2>/dev/null; launchctl asuser "$UID_" launchctl bootstrap "gui/$UID_" "$A" 2>/dev/null
sh "$S"; launchctl asuser "$UID_" sh "$S"; sleep 1
echo "sistem: JSC_useJIT=$(launchctl getenv JSC_useJIT) · utilizator: JSC_useJIT=$(launchctl asuser "$UID_" launchctl getenv JSC_useJIT)"
[[ $(launchctl asuser "$UID_" launchctl getenv JSC_useJIT) == false ]] || die 'variabila nu e în domeniul utilizatorului.'
echo 'Aplicațiile pornite de acum (OCC, Safari, Setări) rulează JS fără JIT. Ce era deschis: închide și redeschide.'
echo GG_C2_24_JSC=PASS
