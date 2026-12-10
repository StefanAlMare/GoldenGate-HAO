#!/bin/bash
# GG-C2-25-ARHIVA · CORE2 · în Golden cu sudo. ISS-049 (Elemente de conectare) + ISS-041 (Safari): procesele x86_64 NATIVE cad în
# +[MTLLoader sliceIDForDevice:] (SIGABRT) când RenderBox/IconRendering deschid o arhivă Metal precompilată pe GeForce: Metal 27 cade la orice
# fișier de arhivă nevid pe dispozitivele legacy (MBP91 GG-METAL-ARCHIVE-R3: 84/84). Procesele HAO au garda g2 în libhao_identity; cele native
# nu o au (pe MBP91 o aveau prin cache-ul Cryptex G5, interzis aici). Reparația SISTEMICĂ: libggmtlarchive.dylib (kit/mtlarchive, sursa alături)
# face exact ce face Metal pentru un fișier gol: nil + NSError ⇒ apelantul compilează normal. Se încarcă în toate procesele utilizatorului prin
# DYLD_INSERT_LIBRARIES în domeniul launchd al utilizatorului (amfi=0x80 îl permite); în procesele HAO și fără Metal nu face nimic.
# Nu atinge fișiere Apple. Pasul 1 = probă pe GeForce (fără gardă: cade; cu gardă: nil+eroare); aplică doar dacă trece. --revert scoate tot.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; UID_=$(id -u "$U"); K=$(cd "$(dirname "$0")" && pwd); L=ro.goldengate.mtlarchive
LIB=/usr/local/lib/gg/libggmtlarchive.dylib; A=/Library/LaunchAgents/$L.plist; S=/usr/local/libexec/gg-mtlarchive-env.sh
die(){ echo "OPRIT: $*"; echo GG_C2_25_ARHIVA=FAIL; exit 1; }
if [[ ${1:-} == --revert ]]; then
  launchctl asuser "$UID_" launchctl unsetenv DYLD_INSERT_LIBRARIES; launchctl bootout "gui/$UID_" "$A" 2>/dev/null; rm -f "$A" "$S" "$LIB"
  echo 'scos; aplicațiile pornite de acum nu mai au garda (pentru siguranță: ieșire din sesiune și intrare)'; echo GG_C2_25_ARHIVA=REVERT; exit 0; fi
T=$K/gg-mtlarchive-test; G=$K/libggmtlarchive.dylib; [[ -x $T && -f $G ]] || die 'lipsesc fișierele probei.'
AR=/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib; [[ -s $AR ]] || die "lipsește arhiva de probă $AR."
r1=$(sudo -u "$U" "$T" 2>&1 | grep -v '^dyld' | tail -1); c1=$?; echo "fără gardă: ${r1:0:160}"
r2=$(sudo -u "$U" env DYLD_INSERT_LIBRARIES="$G" "$T" 2>&1 | grep -v '^dyld' | tail -1); echo "cu gardă:   ${r2:0:160}"
[[ $r2 == *archive=nil\ error=MTLBinaryArchiveDomain* ]] || die 'garda nu dă nil+eroare pe acest dispozitiv: nu aplic.'
for b in /usr/bin/true /bin/ls /usr/bin/defaults; do sudo -u "$U" env DYLD_INSERT_LIBRARIES="$G" "$b" >/dev/null 2>&1 </dev/null; c=$?; [[ $b == /usr/bin/defaults ]] && continue; [[ $c == 0 ]] || die "$b cade cu garda (rc=$c)."; done
echo 'probă de sănătate: true/ls rulează cu garda'
mkdir -p /usr/local/lib/gg /usr/local/libexec; cp "$G" "$LIB"; chown 0:0 "$LIB"; chmod 755 "$LIB"
printf '#!/bin/sh\nlaunchctl setenv DYLD_INSERT_LIBRARIES %s\n' "$LIB" > "$S"; chown 0:0 "$S"; chmod 755 "$S"
cat > "$A" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>Label</key><string>$L</string><key>ProgramArguments</key><array><string>$S</string></array><key>RunAtLoad</key><true/><key>LimitLoadToSessionType</key><string>Aqua</string></dict></plist>
PL
chown 0:0 "$A"; chmod 644 "$A"; plutil -lint "$A" >/dev/null || die 'plist'
launchctl asuser "$UID_" launchctl bootstrap "gui/$UID_" "$A" 2>/dev/null; launchctl asuser "$UID_" sh "$S"; sleep 1
v=$(launchctl asuser "$UID_" launchctl getenv DYLD_INSERT_LIBRARIES); echo "domeniul utilizatorului: DYLD_INSERT_LIBRARIES=$v"
[[ $v == "$LIB" ]] || die 'variabila nu e în domeniul utilizatorului.'
echo '### ultimele rapoarte Safari / LoginItems (vârful stivei)'
for f in $(ls -t "$(eval echo ~$U)"/Library/Logs/DiagnosticReports/{Safari,com.apple.WebKit,LoginItems}*.ips 2>/dev/null | head -3); do
  /opt/local/bin/python3.14 -I - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); j=json.loads(t.split('\n',1)[1]); th=[x for x in j['threads'] if x.get('triggered')][0]; im=j['usedImages']
print(sys.argv[1].rsplit('/',1)[1], j.get('exception',{}).get('type'), j.get('procPath','')[-60:])
for fr in th['frames'][:8]:
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('   ',i.get('name','?'),fr.get('symbol','?')[:90])
PY
done
echo 'Închide și redeschide Configurări și Safari (sau ieșire din sesiune și intrare, ca toate aplicațiile să primească garda).'
echo GG_C2_25_ARHIVA=PASS
