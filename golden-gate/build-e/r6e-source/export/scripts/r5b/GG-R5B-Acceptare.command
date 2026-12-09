#!/bin/bash
# GG-R5B-Acceptare — după pornirea MacBook-ului din GG-R5B-Instalare (ruta B: G5 în cache-ul Cryptex + Vremea K1f-ds4),
# apoi componenta Xcode R6 pe Data (GG-ISS-049). Rulează pe iMac; MacBook-ul e găsit singur (GG-RETEA/gg-macbook.sh).
# Parola MacBook-ului se cere cel mult o dată pentru SSH (aceeași conexiune pentru toată comanda); sudo pe MacBook doar la pasul 8.
#   pas 0 (≤20 s)  ce a pornit: snapshotul nou R5F3r2, K1f-ds4 a2a23150, rootul libGGMetalABI ABSENT, restul HAO neschimbat
#   pas 1 (≤60 s)  Cryptex: UUID-ul cache-ului montat = cel construit; procesul nativ de test încarcă G5 D7513343 din cache
#   pas 2 (Alex)   3 întrebări: Safari → Configurări; iconițe + widgeturi; harta Vremii (K1f-ds4)
#   pas 3 (≤30 s)  nicio copie libGGMetalABI.dylib de pe disc mapată în procese (o singură instanță, cea din cache)
#   pas 4 (≤30 s)  crash-uri de la pornire (sliceIDForDevice + aplicațiile verificate)
#   pas 5 (≤170 s) jurnal: PREPARED și cel mult o gardă de arhivă pe proces
#   pas 5b (≤60 s) Spotlight (GG-ISS-046): biblioteca + comanda de încărcare în corespotlightd/managedcorespotlightd,
#                  jurnal GG_X86_OBJC_GAP ADDED, 0 crash-uri ale celor 2 daemonuri, PID-uri stabile, o căutare întoarce rezultate
#   pas 6 (Data)   hybridsearchd: launchctl disable + bootout gui/<uid>/com.apple.hybridsearchd (aprobat de Alex 18:14;
#                  limitare acceptată, nu patch). Revenire: launchctl enable gui/<uid>/com.apple.hybridsearchd
#   pas 7          Xcode R6 (GG-HAO-ARM64-LS-SLICE-R1, doar Data): --plan; NUMAI la PASS, --apply (care se verifică singur)
#                  Revenire Xcode: bash ~/Desktop/Golden/GG-XCODE-ICON-R1/GG-HAO-ARM64-LS-SLICE-R1.command --rollback
#   pas 8 (sudo)   ȘTERGE snapshotul 9C25E00B (faza 2, inutil; cerut de Alex 08.12; pe iMac macOS a refuzat: -69460,
#                  „volumul nu e cel pornit”). Doar dacă MacBook-ul a pornit din snapshotul nou R5F3r2; cere parola
#                  MacBook-ului o dată (sudo). Ireversibil; pornirea comenzii = aprobarea. Lanțul 224990E0 AC9DC9AB 0EAC206B
#                  3E52E2F0 90FEAB55 BE08ECE5 + snapshotul nou rămân și sunt verificate după ștergere.
# --xcode: doar pas 7 (Xcode R6). --rest: după o acceptare făcută, doar pas 8 (9C25E00B) și pas 7 (Xcode R6), în această ordine; linia finală GG_R5B_REST=...
# Linia finală: GG_R5B_ACCEPTARE=PASS|FAIL (FAIL dacă orice pas 0–5b are FAIL; hybridsearchd și Xcode R6 se raportează separat).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R5B"; mkdir -p "$R/rapoarte"; REST=0; XO=0; [ "${1:-}" = --rest ] && { REST=1; shift; }; [ "${1:-}" = --xcode ] && { REST=1; XO=1; shift; }; T="${1:-}"
OUT="$R/rapoarte/Acceptare-$(date +%Y%m%d-%H%M%S).txt"; PRB="$G/GG-G5-R1/build/gg_g5_probe"
XC="$G/GG-XCODE-ICON-R1/GG-HAO-ARM64-LS-SLICE-R1.command"; XCSHA=b35a78110be032fb56078a9d6a2732bcff7a2dc291f6b4a50c136c33029bb08b
TXJ="$G/GG-SNAPSHOT-R5F3r2/GG-R5F3r2-tranzactie.json"; PY=/opt/local/bin/python3.14
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-lsslice-%C"    # aceeași cale ca a componentei Xcode R6: o singură parolă pentru toată comanda
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_R5B_ACCEPTARE start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_R5B_ACCEPTARE_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"

if [ $REST = 1 ]; then
  SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"'); WANT=$(jv "$TXJ" snapshot_nou)
  echo "=== --rest: pornit din snapshotul ${SNAP:-?} (nou R5F3r2: ${WANT:-?}); pașii 0–6 făcuți la acceptare"
  V=PASS; HV="neschimbat"
else
echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $(date -r "$BOOT" '+%F %T'); snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou R5F3r2 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou R5F3r2 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
[ "$(h /usr/lib/hao/libGGKeplerFramebuffer.dylib)" = a2a23150 ] && ok "K1f-ds4 a2a23150 activ (Vremea)" || ko "libGGKeplerFramebuffer: $(h /usr/lib/hao/libGGKeplerFramebuffer.dylib) (așteptat a2a23150)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul /usr/lib/hao/libGGMetalABI.dylib absent (adaptorul vine doar din cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
for p in "libhao.dylib d8a7b8c5" "libhao_identity.dylib 37017ef0" "libGGMetalABIIngress.dylib c79544cf"; do f=${p% *}; w=${p#* }
  [ "$(h /usr/lib/hao/$f)" = "$w" ] && ok "$f $w neschimbat" || ko "$f: $(h /usr/lib/hao/$f) (așteptat $w)"; done

echo "=== pas 1: Cryptex"
PC=$(ls -t "$R"/rapoarte/Construire-*.txt 2>/dev/null | head -1); RUN=$(sed -n 's/.*GG_R5B_CONSTRUIRE start .* dosar: //p' "$PC" 2>/dev/null | head -1)
CU=$(jv "$RUN/readback.json" cache_uuid.new | tr -d '-' | tr A-F a-f)
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
echo "  cache montat: ${MU:-?}; construit: ${CU:-?}"
if [ -z "$CU" ] || [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex (construit=${CU:-?}, montat=${MU:-?})"
elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = cel construit de GG-R5B (G5 în locul BAC8CC00)"; else ko "cache-ul Cryptex montat nu e cel construit"; fi
if [ -x "$PRB" ] && tar -C "$(dirname "$PRB")" -cf - gg_g5_probe | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" 'mkdir -p ~/Developer/GG-G5-A && tar -C ~/Developer/GG-G5-A -xf -'; then
  A=/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib
  for g in 0 1; do
    o=$(r 40 "cd ~/Developer/GG-G5-A && GG_OPT=1 perl -e 'alarm 25; exec @ARGV' ./gg_g5_probe init $g $A 2>&1; echo RC=\$?")
    img=$(printf '%s\n' "$o" | grep '^IMAGE' | head -1); res=$(printf '%s\n' "$o" | grep '^RESULT' | head -1); rc=$(printf '%s\n' "$o" | grep '^RC=' | cut -d= -f2)
    echo "  gpu$g: ${img:-fără imagine GGMetalABI înregistrată} | ${res:-fără rezultat} | rc=$rc"
    case "$img" in *libGGMetalABI.dylib*D7513343*) ok "gpu$g: procesul nativ încarcă G5 D7513343 (din cache)";; *) ko "gpu$g: G5 D7513343 nu apare în procesul nativ";; esac
    [ "$rc" = 0 ] && echo "$res" | grep -q 'obj=nil err=MTLBinaryArchiveDomain/1' && ok "gpu$g: arhiva RenderBox → nil + domeniu 1, fără abort" || ko "gpu$g: arhiva RenderBox rc=$rc ${res:-}"
  done
  r 20 'rm -rf ~/Developer/GG-G5-A' >/dev/null
else nv "programul de test lipsește ($PRB) sau copierea a eșuat"; fi

echo "=== pas 2: verificările tale pe MacBook"
a=$(ask "Safari: apasă ⌘, (Configurări), treci prin 3–4 file, închide-le și deschide o pagină web. A mers fără să se închidă Safari?")
case "$a" in d*) ok "Safari → Configurări fără crash (Alex)";; n*) ko "Safari → Configurări: Alex raportează închidere";; *) nv "Safari → Configurări";; esac
a=$(ask "Iconițele din bara de meniu, Dock și desktop, plus widgeturile, se văd normal?")
case "$a" in d*) ok "iconițe și widgeturi normale (Alex)";; n*) ko "iconițe/widgeturi: Alex raportează probleme";; *) nv "iconițe și widgeturi";; esac
a=$(ask "Vremea: deschide harta mare și închide-o. A mers fără să se închidă aplicația?")
case "$a" in d*) ok "Vremea: harta mare deschisă și închisă (Alex)";; n*) ko "Vremea: Alex raportează închidere la hartă";; *) nv "Vremea: harta";; esac

echo "=== pas 3: o singură instanță a adaptorului"
for p in Safari com.apple.WebKit.WebContent Dock ControlCenter NotificationCenter Weather; do
  l=$(r 30 "for i in \$(pgrep -x $p); do lsof -p \$i 2>/dev/null | grep -c '/usr/lib/hao/libGGMetalABI.dylib'; done | sort -n | tail -1")
  if [ -z "$l" ]; then echo "INFO  $p: nu rulează acum"; elif [ "$l" = 0 ]; then ok "$p: nicio copie libGGMetalABI de pe disc mapată (doar cea din cache)"; else ko "$p: o copie libGGMetalABI de pe disc e mapată"; fi
done

echo "=== pas 4: crash-uri de la pornire"
L=$(r 30 "touch -t \$(date -r $BOOT +%Y%m%d%H%M.%S) /tmp/gg-r5b-tb; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-r5b-tb 2>/dev/null; rm -f /tmp/gg-r5b-tb")
echo "  rapoarte de la pornire: $(printf '%s\n' "$L" | grep -c ips)"; printf '%s\n' "$L" | sed 's#.*/#    #' | grep ips | grep -v gg_g5_probe
S=$(r 30 "grep -l 'sliceIDForDevice' $(printf '%s\n' "$L" | grep ips | grep -v gg_g5_probe | tr '\n' ' ') /dev/null 2>/dev/null | wc -l | tr -d ' '")
[ "${S:-x}" = 0 ] && ok "zero crash-uri sliceIDForDevice noi" || ko "crash-uri sliceIDForDevice: ${S:-?}"
for p in Safari Maps ControlCenter NotificationCenter WeatherMenu Weather WindowServer Dock com.apple.WebKit iconservicesagent chronod SystemUIServer; do
  n=$(printf '%s\n' "$L" | grep -c "/$p[-_.]"); [ "$n" = 0 ] && ok "$p: 0 crash-uri" || ko "$p: $n crash-uri"
done
n=$(printf '%s\n' "$L" | grep -c -i '/cmio\|/FaceTime\|/avconferenced'); echo "INFO  camera/FaceTime: $n rapoarte (GG-ISS-028 se repară în tranșa GLPIN, nu în aceasta)"

echo "=== pas 5: jurnal (PREPARED, gărzi de arhivă)"
J=$(r 170 "log show --start '$(date -r "$BOOT" '+%F %T')' --style compact --predicate 'eventMessage CONTAINS \"PREPARED\" OR eventMessage CONTAINS \"GG_E_R2_ARCHIVE ADMISSION\"' 2>/dev/null | grep -a -E 'PREPARED|ADMISSION'")
echo "  PREPARED pe proces:"; printf '%s\n' "$J" | grep PREPARED | sed -E 's/.* ([A-Za-z0-9._ -]+)\[[0-9]+:.*/\1/' | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
for p in Safari Dock WindowServer; do printf '%s\n' "$J" | grep PREPARED | grep -q " $p\[" && ok "PREPARED în $p" || nv "PREPARED în $p (nu apare în jurnal)"; done
M=$(printf '%s\n' "$J" | grep ADMISSION | sed -E 's/.* ([A-Za-z0-9._ -]+\[[0-9]+):.*/\1/' | sort | uniq -c | sort -rn | head -1)
echo "  gărzi de arhivă: maxim pe proces = ${M:-0}"
[ -z "$M" ] && nv "nicio admitere de gardă în jurnal" || { [ "$(echo $M | awk '{print $1}')" -le 1 ] && ok "cel mult o gardă de arhivă pe proces (o singură instanță)" || ko "gardă dublă: $M"; }
echo "=== pas 5b: Spotlight (GG-ISS-046)"
SUPP=/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support
[ -n "$(r 20 'ls /usr/lib/hao/libGGX86ObjCGap.dylib 2>/dev/null')" ] && ok "libGGX86ObjCGap.dylib prezent" || ko "libGGX86ObjCGap.dylib lipsește"
for n in corespotlightd managedcorespotlightd; do
  c=$(r 20 "otool -arch x86_64 -L $SUPP/$n 2>/dev/null | grep -c libGGX86ObjCGap"); [ "${c:-0}" -ge 1 ] && ok "$n încarcă libGGX86ObjCGap (felia x86_64)" || ko "$n fără comanda de încărcare"
  k=$(printf '%s\n' "$L" | grep -c "/$n[-_.]"); [ "$k" = 0 ] && ok "$n: 0 crash-uri de la pornire" || ko "$n: $k crash-uri de la pornire"
done
J2=$(r 60 "log show --start '$(date -r "$BOOT" '+%F %T')' --style compact --predicate 'eventMessage CONTAINS \"GG_X86_OBJC_GAP\"' 2>/dev/null | grep -a GG_X86_OBJC_GAP")
echo "  jurnal GG_X86_OBJC_GAP:"; printf '%s\n' "$J2" | sed -E 's/.*(GG_X86_OBJC_GAP [A-Z]+[^ ]* ?[^ ]*).*/\1/' | sort | uniq -c | head -6 | sed 's/^/    /'
printf '%s\n' "$J2" | grep -q 'GG_X86_OBJC_GAP ADDED' && ok "getterul compiledRankingFactsConfiguration adăugat (ADDED)" || nv "GG_X86_OBJC_GAP ADDED nu apare în jurnal (daemonul poate să nu fi pornit încă)"
r 30 'mdfind -count "kMDItemContentType == com.apple.application-bundle" >/dev/null 2>&1; mdfind "Safari" 2>/dev/null | head -1' >/dev/null
P1=$(r 20 'pgrep -x corespotlightd | head -1'); sleep 20; P2=$(r 20 'pgrep -x corespotlightd | head -1')
[ -n "$P1" ] && [ "$P1" = "$P2" ] && ok "corespotlightd stabil după o căutare (pid $P1 în 20 s)" || { [ -z "$P1$P2" ] && nv "corespotlightd nu rulează acum" || ko "corespotlightd repornit în 20 s ($P1 → $P2)"; }
NR=$(r 20 'mdfind -count "kMDItemContentType == com.apple.application-bundle" 2>/dev/null')
[ "${NR:-0}" -gt 0 ] && ok "căutarea Spotlight întoarce rezultate ($NR aplicații)" || ko "căutarea Spotlight nu întoarce rezultate"
echo "=== rezumat ruta B + K1f-ds4 + Spotlight: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)

echo "=== pas 6: hybridsearchd (doar Data; aprobat de Alex 18:14)"
UIDM=$(r 20 'id -u')
r 30 "launchctl disable gui/$UIDM/com.apple.hybridsearchd; launchctl bootout gui/$UIDM/com.apple.hybridsearchd 2>/dev/null; true" >/dev/null
HS=$(r 20 "launchctl print-disabled gui/$UIDM 2>/dev/null | grep hybridsearchd")
case "$HS" in *disabled*|*true*) HV="dezactivat (gui/$UIDM; revenire: launchctl enable gui/$UIDM/com.apple.hybridsearchd)";; *) HV="NEDEZACTIVAT ($HS)";; esac
echo "  hybridsearchd: $HV"

fi
if [ $XO = 1 ]; then SV="neatins (--xcode)"; else
echo "=== pas 8: ștergerea snapshotului 9C25E00B (faza 2, inutil; aprobată de Alex)"
OLD9=9C25E00B-CA21-4269-A9FC-003C63B84F50; SYSV=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
SV="NERULAT"
if [ -z "$WANT" ] || [ "$SNAP" != "$WANT" ] || [ "$SNAP" = "$OLD9" ]; then
  SV="NERULAT (MacBook-ul nu a pornit din snapshotul nou R5F3r2; nu șterg nimic)"
else
  # scriptul rulează ca root pe MacBook; rezultatul îl scrie în ~/Developer/gg-r5b-snapdel.txt, verificat apoi fără sudo
  cat <<'SNAPDEL' | perl -e 'alarm 30; exec @ARGV' "${SSH[@]}" 'mkdir -p ~/Developer && cat > ~/Developer/gg-r5b-snapdel.sh' 2>/dev/null
U=$1; O=$2; F=$3; shift 3
x() { /usr/bin/plutil -extract "$1" raw - 2>/dev/null; }
V=$(/usr/sbin/diskutil info -plist "$U" 2>/dev/null | x DeviceIdentifier)
[ -n "$V" ] || V=$(/usr/sbin/diskutil info -plist / 2>/dev/null | x DeviceIdentifier | sed -E 's/^(disk[0-9]+s[0-9]+)s[0-9]+$/\1/')
VU=$(/usr/sbin/diskutil info -plist "$V" 2>/dev/null | x VolumeUUID)
if [ -z "$V" ] || [ "$VU" != "$U" ]; then echo "REZ=volum-necunoscut V=$V VU=$VU" > "$F"; exit 0; fi
L() { /usr/sbin/diskutil apfs listSnapshots "$V" 2>/dev/null | grep '^+-- ' | awk '{print $2}'; }
L > "$F.inainte"; N0=$(wc -l < "$F.inainte" | tr -d ' ')
if [ "$N0" -lt 2 ]; then echo "REZ=lista-ilizibila N0=$N0" > "$F"; exit 0; fi
if ! grep -qi "^$O$" "$F.inainte"; then echo "REZ=deja-sters N0=$N0" > "$F"; exit 0; fi
/usr/sbin/diskutil apfs deleteSnapshot "$V" -uuid "$O" > "$F.log" 2>&1
L > "$F.dupa"; N1=$(wc -l < "$F.dupa" | tr -d ' '); lipsa=""
for k in "$@"; do grep -qi "^$k" "$F.dupa" || lipsa="$lipsa $k"; done
if grep -qi "^$O$" "$F.dupa"; then echo "REZ=nesters N0=$N0 N1=$N1 $(tail -1 "$F.log")" > "$F"
elif [ "$N1" != $((N0-1)) ] || [ -n "$lipsa" ]; then echo "REZ=anomalie N0=$N0 N1=$N1 lipsa:$lipsa" > "$F"
else echo "REZ=sters N0=$N0 N1=$N1" > "$F"; fi
chmod 644 "$F" "$F.log" "$F.inainte" "$F.dupa" 2>/dev/null
SNAPDEL
  HOMEMB=$(r 20 'echo $HOME'); r 20 'rm -f ~/Developer/gg-r5b-snapdel.txt' >/dev/null
  if [ -z "$HOMEMB" ]; then echo "  MacBook-ul nu răspunde prin SSH; nu șterg nimic"; else
  echo "  parola MacBook-ului (sudo, o dată):" > /dev/tty
  "${SSH[0]}" -t "${SSH[@]:1}" "sudo -p '  Parola MacBook-ului (ștergerea 9C25E00B): ' /bin/sh $HOMEMB/Developer/gg-r5b-snapdel.sh $SYSV $OLD9 $HOMEMB/Developer/gg-r5b-snapdel.txt 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5 ${WANT:0:8}" < /dev/tty > /dev/tty 2>&1
  fi
  SR=$(r 20 'cat ~/Developer/gg-r5b-snapdel.txt 2>/dev/null')
  echo "  rezultat: ${SR:-fără rezultat (parola refuzată sau conexiune întreruptă)}"
  case "$SR" in
    REZ=sters*) SV="ȘTERS (${SR#REZ=sters }; lanțul și snapshotul nou ${WANT:0:8} prezente)";;
    REZ=deja-sters*) SV="deja șters";;
    *) SV="NEȘTERS (${SR:-fără rezultat}); nimic altceva atins";;
  esac
fi
echo "  9C25E00B: $SV"
fi
echo "=== pas 7: Xcode R6 (GG-ISS-049, doar Data)"
XV="NERULAT"
if [ -f "$XC" ] && [ "$(shasum -a 256 "$XC" | cut -d' ' -f1)" = "$XCSHA" ]; then
  bash "$XC" --plan "$T" 2>&1 | sed 's/^/    /' | tee /tmp/gg-r5b-xc-$$.txt >/dev/null; tail -4 /tmp/gg-r5b-xc-$$.txt
  if grep -q 'GG_LSSLICE_plan=PASS' /tmp/gg-r5b-xc-$$.txt; then
    bash "$XC" --apply "$T" 2>&1 | sed 's/^/    /' | tee /tmp/gg-r5b-xc-$$.txt >/dev/null; grep -E 'PASS|FAIL|INFO' /tmp/gg-r5b-xc-$$.txt | tail -14
    grep -q 'GG_LSSLICE_apply=PASS' /tmp/gg-r5b-xc-$$.txt && XV=PASS || XV="FAIL (revenire: bash $XC --rollback)"
  else XV="PLAN_FAIL (nimic aplicat)"; fi
  rm -f /tmp/gg-r5b-xc-$$.txt
else XV="LIPSĂ (componenta nu e pe iMac sau diferă de a913cb5e)"; fi
echo "  Xcode R6: $XV"
"${SSH[@]}" -O exit >/dev/null 2>&1
[ $REST = 1 ] && echo "GG_R5B_REST 9C25E00B: ${SV%% *}; Xcode R6: $XV" || echo "GG_R5B_ACCEPTARE=$V  (hybridsearchd: ${HV%% *}; Xcode R6: $XV; 9C25E00B: ${SV%% *})"
echo "GG_R5B_ACCEPTARE_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
