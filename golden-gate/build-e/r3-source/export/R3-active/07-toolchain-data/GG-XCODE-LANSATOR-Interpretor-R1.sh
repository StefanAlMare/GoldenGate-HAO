#!/bin/bash
# GG-XCODE-LANSATOR-INTERPRETOR-R1 — ruleaza pe iMac; se executa pe MacBook (gg-user, fara sudo). Scrie DOAR /Applications/Xcode.app (lansatorul, proprietar gg-user, pe Data).
# Cauza: lansatorul executa /usr/local/lib/hao/python/bin/python3.12 (interpretorul HAO din C/D), care nu a ajuns pe E (/usr/local e gol).
# Corectie: in binarul GoldenGateStart se inlocuieste (pe loc, aceeasi lungime, completat cu NUL) calea cu /opt/local/bin/python3.14 (MacPorts, validat azi PASS),
#   apoi lansatorul se re-semneaza ad-hoc exact ca la R7 (--preserve-metadata=identifier,entitlements,flags,runtime). Info.plist, icoana, prepare.py si proiectia raman neschimbate.
# Backup complet al lansatorului inainte; la orice esec se restaureaza automat. NU atinge macOS, OCLP, PSP, EFI, /usr/local, Xcode-27.2.app.
set -u
MB=gg-user@192.0.2.10; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Xcode-Lansator-Interpretor-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -T $MB 'cat > /tmp/ggli.sh; bash /tmp/ggli.sh </dev/null; rm -f /tmp/ggli.sh' <<'REMOTE'
set -u
A=/Applications/Xcode.app; G="$A/Contents/MacOS/GoldenGateStart"; PY=/opt/local/bin/python3.14
OLD=/usr/local/lib/hao/python/bin/python3.12
echo "== Interpretor lansator Xcode $(date)  build=$(sw_vers -buildVersion)"
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(sysctl -n hw.model)" = MacBookPro9,1 ] && [ "$(id -u)" = 501 ] || { echo "STOP: alta masina/utilizator"; exit 1; }
[ -x "$PY" ] || { echo "STOP: lipseste $PY"; exit 1; }
[ ! -e "$OLD" ] || { echo "$OLD exista deja: nu modific nimic"; exit 0; }
codesign --verify --strict "$A" 2>/dev/null || { echo "STOP: lansatorul nu are semnatura valida"; exit 1; }
ps -axo pid,command | grep -E 'GoldenGateStart|Xcode-Locations/.*/MacOS/(Xcode|hao)|Xcode-27.2.app/Contents/MacOS/Xcode' | grep -v grep && { echo "STOP: Xcode/lansatorul ruleaza"; exit 1; }
# importurile din prepare.py trebuie sa mearga cu noul interpretor, cu aceleasi optiuni (-I -B -S)
IMP=$(grep -E '^(import|from) ' "$A/Contents/Resources/GoldenGate/prepare.py" | sort -u)
"$PY" -I -B -S -c "$IMP" 2>&1 && echo "importuri prepare.py cu $PY -I -B -S: OK ($(echo "$IMP" | wc -l | tr -d ' ') linii)" || { echo "STOP: prepare.py nu se importa cu $PY"; exit 1; }
B="$HOME/Developer/GoldenGateToolchain-Backups/Xcode-Lansator-Interpretor-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$B" && ditto "$A" "$B/Xcode.app" && codesign --verify --strict "$B/Xcode.app" || { echo "STOP: backup esuat"; exit 1; }
echo "backup: $B/Xcode.app"
H0=$(shasum -a 256 "$G" | cut -c1-16)
restore(){ echo "RESTAURARE din backup"; ditto "$B/Xcode.app" "$A" && codesign --verify --strict "$A" && [ "$(shasum -a 256 "$G" | cut -c1-16)" = "$H0" ] && echo "restaurat ✓" || echo "ATENTIE: restaurarea nu s-a verificat"; }
"$PY" -I -B - "$G" "$OLD" "$PY" <<'PYX' || { restore; echo "GG_XCODE_INTERPRETOR=FAIL (patch)"; exit 1; }
import sys
g, old, new = sys.argv[1], sys.argv[2].encode(), sys.argv[3].encode()
d = bytearray(open(g, "rb").read())
if d.count(old + b"\0") != 1 or len(new) >= len(old): sys.exit("sir negasit exact o data / lungime")
i = d.find(old + b"\0"); d[i:i + len(old) + 1] = new + b"\0" * (len(old) + 1 - len(new))
t = g + ".nou"; open(t, "wb").write(d)
import os; os.chmod(t, 0o755); os.replace(t, g)
print("patch aplicat la offset", i)
PYX
codesign --force --sign - --preserve-metadata=identifier,entitlements,flags,runtime "$A" 2>&1 | tail -2
if codesign --verify --strict "$A" && strings -a "$G" | grep -qxF "$PY" && ! strings -a "$G" | grep -qxF "$OLD"; then
  echo "semnatura valida; lansatorul numeste acum $PY ✓"
  echo "GG_XCODE_INTERPRETOR=PASS. Pe MacBook: Finder -> Applications -> Xcode. Rollback: ditto \"$B/Xcode.app\" /Applications/Xcode.app"
else restore; echo "GG_XCODE_INTERPRETOR=FAIL (semnatura/verificare)"; fi
REMOTE
echo "rc=$?  jurnal: $LOG"
