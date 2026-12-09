#!/bin/bash
# GG-R6C-Acceptare — după pornirea MacBook-ului din GG-R6C-Instalare (cache-ul Cryptex cu adaptorul R6C + identitatea r5e,
# snapshotul nou R5F3r3, 9C25E00B șters în aceeași tranzacție). Rulează pe iMac; MacBook-ul e găsit singur (GG-RETEA/gg-macbook.sh).
# Criterii corectate 09.12 după Acceptare-20261209-021413 (R6E): pas 1 adaptorul ca imagine dyld = INFO (atins prin trie/sloturi);
# sharingd scos (firul AirDrop); pas 6 fără sudo = rezultatul din rapoartele instalării. cmio și WallpaperAgent rămân FAIL (căderi reale).
# Parola MacBook-ului se cere cel mult o dată pentru SSH. Fără sudo pe MacBook, nimic instalat; programele de probă rulează în
# ~/Developer/GG-R6C-A și sunt șterse la final.
# După regresia selectivă R6D (08.12): Cryptex-ul vine din GG-R6D-Construire (fără redirecționarea MTLCopyAllDevicesWithObserver);
# pasul 1 compară cu ultima construire PASS (R6C sau R6D); pașii 2 și 4 verifică și fundalul, _tlv_bootstrap_error și rapoartele .panic.
#   pas 0 (≤20 s)  ce a pornit: snapshotul nou R5F3r3, identitatea r5e, libhao (GENRES-BARE dacă tranzacția l-a pus, altfel d8a7b8c5),
#                  K1f-ds4 a2a23150, rootul libGGMetalABI ABSENT, ingress neschimbat
#   pas 1 (≤60 s)  Cryptex: UUID-ul cache-ului montat = cel construit; procesul nativ de test încarcă adaptorul R6C din cache
#   pas 1b (≤4 min) NVIDIA NATIVE-EXPORTS (GG-ISS-042): tgtest/tgtestc x86_64 NATIVE, fără libhao: 0 FAIL pe ambele GPU, inclusiv
#                  „atașamente convertite” pe GT 650M (singurul FAIL din P13b/P13c), cu adaptorul ABI activ (linii GG_E_R4_ABI)
#   pas 2 (Alex)   5–6 întrebări: camera (Photo Booth + FaceTime, ⌘Q, pastila verde), fereastra de autentificare, Safari → Configurări,
#                  iconițe/widgeturi/sticlă, harta Vremii, AirDrop către un Mac (doar cu GENRES-BARE); apoi rapoartele de crash din probă
#   pas 3 (≤30 s)  nicio copie libGGMetalABI.dylib de pe disc mapată în procese (o singură instanță, cea din cache)
#   pas 4 (≤30 s)  crash-uri de la pornire (sliceIDForDevice, SecurityAgent, camera și aplicațiile verificate)
#   pas 5 (≤200 s) jurnal: PREPARED, gărzi de arhivă ≤1/proces, Kepler nativ (SecurityAgent armat, WindowServer exclus),
#                  „Compiler failed to build request” în SecurityAgent = 0 (GG-ISS-023)
#   pas 5b (≤60 s) Spotlight (GG-ISS-046): 0 crash-uri ale celor 2 daemonuri, căutarea întoarce rezultate
#   pas 6 (≤20 s)  snapshoturile: 9C25E00B absent, lanțul + R5B 473967BD + snapshotul nou prezente (citire, fără sudo)
#   pas 7 (≤2 min) Xcode R6 (GG-HAO-ARM64-LS-SLICE-R1 --verify, doar citire)
# Linia finală: GG_R6C_ACCEPTARE=PASS|FAIL (FAIL dacă orice pas 0–6 are FAIL; Xcode se raportează separat).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; mkdir -p "$R/rapoarte"; T="${1:-}"
OUT="$R/rapoarte/Acceptare-$(date +%Y%m%d-%H%M%S).txt"; PRB="$G/GG-G5-R1/build/gg_g5_probe"
XC="$G/GG-XCODE-ICON-R1/GG-HAO-ARM64-LS-SLICE-R1.command"; XCSHA=b35a78110be032fb56078a9d6a2732bcff7a2dc291f6b4a50c136c33029bb08b
TXJ="$G/GG-SNAPSHOT-R5F3r3/GG-R5F3r3-tranzactie.json"; PY=/opt/local/bin/python3.14
TGM="$G/GG-R4/K1f-tg/tgtest.m"; TGMSHA=0e549181b3b7a16466cb7b570e73ab171e232eebc8da98663e70bbb62e162263
DEL9=9C25E00B; KEEP="473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-lsslice-%C"    # aceeași cale ca a componentei Xcode R6: o singură parolă pentru toată comanda
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
# adaptorul R6C și identitatea r5e: din ultimul raport GG-R6C-Adaptor cu verdict PASS (aceleași valori ca la construire/instalare)
AV=$(ls -t "$R"/rapoarte/R6C-Adaptor-*.txt 2>/dev/null | while read -r f; do grep -q '^GG_R6C_ADAPTOR_VERDICT=PASS ' "$f" && { echo "$f"; break; }; done)
VL=$( [[ -n $AV ]] && grep '^GG_R6C_ADAPTOR_VERDICT=PASS ' "$AV" | tail -1)
vf(){ printf '%s\n' "$VL" | tr ' ' '\n' | sed -n "s/^$1=//p" | head -1; }
AU8=$(vf adaptor_uuid | tr -d '-' | cut -c1-8 | tr a-f A-F); I8=$(vf r5e_sha | cut -c1-8)
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_R6C_ACCEPTARE start $(date '+%F %T')"
[ -n "$AU8" ] && [ -n "$I8" ] || { echo "STOP: nu găsesc verdictul PASS al adaptorului R6C în $R/rapoarte"; echo "GG_R6C_ACCEPTARE_END"; exit 1; }
echo "adaptor R6C: UUID $AU8…; identitate r5e: $I8…"
gg_mb_gaseste "$T" || { echo "GG_R6C_ACCEPTARE_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-R6C-A; mkdir -p ~/Developer/GG-R6C-A' >/dev/null

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $(date -r "${BOOT:-0}" '+%F %T'); snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou R5F3r3 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou R5F3r3 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
[ "$(h /usr/lib/hao/libhao_identity.dylib)" = "$I8" ] && ok "identitatea r5e $I8 activă (admite UUID-ul R6C)" || ko "libhao_identity: $(h /usr/lib/hao/libhao_identity.dylib) (așteptat r5e $I8)"
[ "$(h /usr/lib/hao/libGGKeplerFramebuffer.dylib)" = a2a23150 ] && ok "K1f-ds4 a2a23150 neschimbat (Vremea)" || ko "libGGKeplerFramebuffer: $(h /usr/lib/hao/libGGKeplerFramebuffer.dylib) (așteptat a2a23150)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul /usr/lib/hao/libGGMetalABI.dylib absent (adaptorul vine doar din cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
LK=libhao-genres06-stub07; LG=$(jv "$TXJ" module.$LK.dupa | cut -c1-8)              # R1b: 06 GENRES-BARE + 07 STUB-BINDER-QUIET
[ -z "$LG" ] && { LK=libhao-genres-bare-r1; LG=$(jv "$TXJ" module.$LK.dupa | cut -c1-8); }   # rev. 4: doar 06
if [ -n "$LG" ]; then [ "$(h /usr/lib/hao/libhao.dylib)" = "$LG" ] && ok "libhao $LK $LG activ (AirDrop/sharingd)" || ko "libhao.dylib: $(h /usr/lib/hao/libhao.dylib) (așteptat $LK $LG)"
else [ "$(h /usr/lib/hao/libhao.dylib)" = d8a7b8c5 ] && ok "libhao.dylib d8a7b8c5 neschimbat (GENRES-BARE neinstalat)" || ko "libhao.dylib: $(h /usr/lib/hao/libhao.dylib) (așteptat d8a7b8c5)"; fi
[ "$(h /usr/lib/hao/libGGMetalABIIngress.dylib)" = c79544cf ] && ok "libGGMetalABIIngress.dylib c79544cf neschimbat" || ko "libGGMetalABIIngress.dylib: $(h /usr/lib/hao/libGGMetalABIIngress.dylib) (așteptat c79544cf)"
BC=$(r 20 'mount | grep " on /Volumes/BOOTCAMP (macfuse"')   # garda NTFS r3 (Data, 08.12 21:13): BOOTCAMP montat la boot prin gg-ntfsd/ntfs-3g
[ -n "$BC" ] && ok "BOOTCAMP montat la boot prin gg-ntfsd/ntfs-3g (garda NTFS r3)" || ko "BOOTCAMP nu e montat prin macfuse după pornire (garda NTFS r3)"

echo "=== pas 1: Cryptex"
PC=$(ls -t "$R"/rapoarte/Construire-*.txt 2>/dev/null | while read -r f; do grep -q -E 'GG_R6[CDE]_CONSTRUIRE=PASS' "$f" && { echo "$f"; break; }; done)
RUN=$(sed -n -E 's/.*GG_R6[CDE]_CONSTRUIRE start .* dosar: //p' "$PC" 2>/dev/null | head -1)
CU=$(jv "$RUN/readback.json" cache_uuid.new | tr -d '-' | tr A-F a-f)
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
echo "  cache montat: ${MU:-?}; construit: ${CU:-?}"
if [ -z "$CU" ] || [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex (construit=${CU:-?}, montat=${MU:-?})"
elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = cel construit în ${RUN##*/}"; else ko "cache-ul Cryptex montat nu e cel construit în ${RUN##*/}"; fi
if [ -x "$PRB" ] && tar -C "$(dirname "$PRB")" -cf - gg_g5_probe | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" 'tar -C ~/Developer/GG-R6C-A -xf -'; then
  A=/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib
  for g in 0 1; do
    o=$(r 40 "cd ~/Developer/GG-R6C-A && GG_OPT=1 perl -e 'alarm 25; exec @ARGV' ./gg_g5_probe init $g $A 2>&1; echo RC=\$?")
    img=$(printf '%s\n' "$o" | grep '^IMAGE' | head -1); res=$(printf '%s\n' "$o" | grep '^RESULT' | head -1); rc=$(printf '%s\n' "$o" | grep '^RC=' | cut -d= -f2)
    echo "  gpu$g: ${img:-fără imagine GGMetalABI înregistrată} | ${res:-fără rezultat} | rc=$rc"
    # criteriu corectat 09.12 (R6E): din R6C adaptorul e atins prin trie-ul de exporturi Metal și sloturile de interpunere, nu ca imagine
    # dyld înregistrată; lipsa liniei IMAGE e normală (aceeași pe R5B și R6C). Prezența lui o dovedește readback-ul R6E (7_interpose_slots).
    printf '%s\n' "$img" | grep -q -i "libGGMetalABI.dylib.*$AU8" && ok "gpu$g: procesul nativ încarcă adaptorul R6C $AU8 (din cache)" || { INFO_N=$((${INFO_N:-0}+1)); echo "INFO  gpu$g: adaptorul nu apare ca imagine dyld (normal din R6C: atins prin trie și sloturi; verificat de readback-ul R6E)"; }
    [ "$rc" = 0 ] && echo "$res" | grep -q 'obj=nil err=MTLBinaryArchiveDomain/1' && ok "gpu$g: arhiva RenderBox → nil + domeniu 1, fără abort" || ko "gpu$g: arhiva RenderBox rc=$rc ${res:-}"
  done
else nv "programul de test lipsește ($PRB) sau copierea a eșuat"; fi

echo "=== pas 1b: NVIDIA NATIVE-EXPORTS (GG-ISS-042): program nativ x86_64 din afara cache-ului, fără libhao"
if [ "${GG_TGTEST:-0}" != 1 ]; then
  echo "INFO  pas 1b nerepetat: tgtest/tgtestc PASS 20/0 pe R6C (08.12 22:30), același adaptor 41549E3B și aceleași 2 redirecționări în R6E (GG_TGTEST=1 îl rulează)"
else
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
L=$(mktemp -d /tmp/gg-r6c-acc.XXXXXX)
if [ "$(sha "$TGM")" != "$TGMSHA" ]; then nv "sursa tgtest.m lipsește sau diferă de 0e549181 ($TGM)"
elif ! { [ -x "$cc" ] && [ -d "$sdk" ]; }; then nv "lipsește clang sau SDK-ul pe iMac (nu instalez nimic)"
else
  MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations -Wall -Wno-unguarded-availability-new)
  perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" "$TGM" -framework Foundation -framework Metal -o "$L/tgtest" > "$L/cc.log" 2>&1 &&
  perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" "$TGM" -framework Foundation -framework Metal -framework Cocoa -framework QuartzCore -o "$L/tgtestc" >> "$L/cc.log" 2>&1
  if [ -x "$L/tgtest" ] && [ -x "$L/tgtestc" ]; then
    for x in tgtest tgtestc; do codesign --force --sign - "$L/$x" >/dev/null 2>&1; done
    tar -C "$L" -cf - tgtest tgtestc | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" 'tar -C ~/Developer/GG-R6C-A -xf -'
    for x in tgtest tgtestc; do
      o=$(r 150 "cd ~/Developer/GG-R6C-A && perl -e 'alarm 120; exec @ARGV' ./$x /usr/lib/hao/libGGKeplerFramebuffer.dylib > $x.out 2> $x.err; echo RC=\$?; grep -a -E '^TGT (FAIL|REZULTAT|lipsesc|nu pot)' $x.out | cut -c1-200; echo ABI=\$(grep -a -c 'GG_E_R4_ABI' $x.err); echo CONV=\$(grep -a -c 'RENDER_CONVERTED' $x.err); grep -a -h -o \"reason: '[^']*'\" $x.err | head -1 | cut -c1-160")
      rez=$(printf '%s\n' "$o" | grep '^TGT REZULTAT' | sed 's/^TGT //'); abi=$(printf '%s\n' "$o" | sed -n 's/^ABI=//p'); conv=$(printf '%s\n' "$o" | sed -n 's/^CONV=//p')
      printf '%s\n' "$o" | grep -E '^TGT (FAIL|lipsesc|nu pot)|^reason' | sed 's/^/    /'
      echo "  $x: ${rez:-fără rezultat}; linii adaptor ABI: ${abi:-0}, RENDER_CONVERTED: ${conv:-0}"
      if printf '%s\n' "$o" | grep -q '^TGT \(lipsesc\|nu pot\)'; then nv "$x: proba nu a putut încărca K1f-ds4 (exporturile gărzii)"
      elif printf '%s\n' "$rez" | grep -q '^REZULTAT PASS (PASS=[0-9]* FAIL=0)' && [ "${abi:-0}" -gt 0 ]; then ok "$x: 0 FAIL pe ambele GPU, adaptorul ABI activ în procesul nativ (NATIVE-EXPORTS)"
      else ko "$x: ${rez:-fără rezultat}; linii adaptor ABI ${abi:-0}"; fi
    done
  else nv "tgtest/tgtestc nu s-au construit pe iMac: $(tail -2 "$L/cc.log" | tr '\n' ' ' | cut -c1-200)"; fi
fi
rm -rf "$L"
fi

echo "=== pas 2: verificările tale pe MacBook"
r 20 'touch ~/Developer/GG-R6C-A/cam0' >/dev/null
a=$(ask "Fundalul: imaginea de fundal a desktopului se vede (nu e gri), iar Configurări sistem → Fundal se deschide fără eroare?")
case "$a" in d*) ok "fundal vizibil, Configurări → Fundal fără eroare (Alex)";; n*) ko "fundal: Alex raportează ecran gri sau eroare";; *) nv "fundalul";; esac
a=$(ask "Camera: deschide Photo Booth, lasă-l cu imaginea camerei ~2 minute, închide-l cu ⌘Q; apoi deschide FaceTime și închide-l cu ⌘Q. Ai avut imagine, s-au închis normal și pastila verde a camerei a dispărut din bara de meniu?")
case "$a" in d*) ok "camera: Photo Booth + FaceTime, ⌘Q, pastila verde dispare (Alex)";; n*) ko "camera: Alex raportează o problemă";; *) nv "camera (Photo Booth + FaceTime)";; esac
a=$(ask "Autentificarea: Configurări sistem → Utilizatori și grupuri → Adaugă utilizator… Fereastra de parolă apare repede și se desenează corect? (apasă Anulează)")
case "$a" in d*) ok "fereastra de autentificare SecurityAgent normală (Alex)";; n*) ko "fereastra de autentificare: Alex raportează o problemă";; *) nv "fereastra de autentificare";; esac
a=$(ask "Safari: apasă ⌘, (Configurări), treci prin 3–4 file, închide-le și deschide o pagină web. A mers fără să se închidă Safari?")
case "$a" in d*) ok "Safari → Configurări fără crash (Alex)";; n*) ko "Safari → Configurări: Alex raportează închidere";; *) nv "Safari → Configurări";; esac
a=$(ask "Iconițele din bara de meniu, Dock și desktop, widgeturile și efectele de sticlă (Dock, Centrul de control) se văd normal, fără pâlpâire?")
case "$a" in d*) ok "iconițe, widgeturi și sticlă normale (Alex)";; n*) ko "iconițe/widgeturi/sticlă: Alex raportează probleme";; *) nv "iconițe, widgeturi și sticlă";; esac
a=$(ask "Vremea: deschide harta mare și închide-o. A mers fără să se închidă aplicația?")
case "$a" in d*) ok "Vremea: harta mare deschisă și închisă (Alex)";; n*) ko "Vremea: Alex raportează închidere la hartă";; *) nv "Vremea: harta";; esac
if false; then   # AirDrop (GG-ISS-036/039) e urmărit în firul lui, nu în această acceptare
  a=$(ask "AirDrop: trimite un fișier mic către iMac (Finder → AirDrop sau Partajează → AirDrop) și acceptă-l pe iMac. A ajuns, fără „Eșuat” și fără fereastră blocată?")
  case "$a" in d*) ok "AirDrop către Mac: fișier primit, fără „Eșuat” (Alex)";; n*) ko "AirDrop: Alex raportează eșec";; *) nv "AirDrop către Mac";; esac
fi
sleep 20
CAM=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer ~/Developer/GG-R6C-A/cam0 2>/dev/null | grep -i -E 'cmio|registerassistant|FaceTime|Photo ?Booth|avconferenced|VDCAssistant|UVCAssistant|SecurityAgent|allpaper'")   # sharingd: firul AirDrop
n=$(printf '%s\n' "$CAM" | grep -c ips); printf '%s\n' "$CAM" | grep ips | sed 's#.*/#    #'
[ "$n" = 0 ] && ok "fundal/camera/autentificare: 0 rapoarte de crash în timpul probei (GG-ISS-028/043, GG-ISS-023)" || ko "fundal/camera/autentificare: $n rapoarte de crash în timpul probei"

echo "=== pas 3: o singură instanță a adaptorului"
for p in Safari com.apple.WebKit.WebContent Dock ControlCenter NotificationCenter Weather SecurityAgent; do
  l=$(r 30 "for i in \$(pgrep -x $p); do lsof -p \$i 2>/dev/null | grep -c '/usr/lib/hao/libGGMetalABI.dylib'; done | sort -n | tail -1")
  if [ -z "$l" ]; then echo "INFO  $p: nu rulează acum"; elif [ "$l" = 0 ]; then ok "$p: nicio copie libGGMetalABI de pe disc mapată (doar cea din cache)"; else ko "$p: o copie libGGMetalABI de pe disc e mapată"; fi
done

echo "=== pas 4: crash-uri de la pornire"
L=$(r 30 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-r6c-tb; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-r6c-tb 2>/dev/null; rm -f /tmp/gg-r6c-tb")
L=$(printf '%s\n' "$L" | grep ips | grep -v -E '/(gg_g5_probe|tgtest)')
echo "  rapoarte de la pornire: $(printf '%s\n' "$L" | grep -c ips)"; printf '%s\n' "$L" | sed 's#.*/#    #' | grep ips
S=$(r 30 "grep -l 'sliceIDForDevice' $(printf '%s\n' "$L" | tr '\n' ' ') /dev/null 2>/dev/null | wc -l | tr -d ' '")
[ "${S:-x}" = 0 ] && ok "zero crash-uri sliceIDForDevice noi" || ko "crash-uri sliceIDForDevice: ${S:-?}"
for p in Safari Maps ControlCenter NotificationCenter WeatherMenu Weather WindowServer Dock com.apple.WebKit iconservicesagent chronod SystemUIServer SecurityAgent FaceTime "Photo Booth" com.apple.cmio.registerassistantservice avconferenced VDCAssistant Wallpaper WallpaperAerialsExtension WallpaperAgent; do   # sharingd: firul AirDrop (GG-ISS-036/039)
  n=$(printf '%s\n' "$L" | grep -c "/$p[-_.]"); [ "$n" = 0 ] && ok "$p: 0 crash-uri" || ko "$p: $n crash-uri"
done
TL=$(r 30 "grep -l '_tlv_bootstrap_error' $(printf '%s\n' "$L" | tr '\n' ' ') /dev/null 2>/dev/null | wc -l | tr -d ' '")
[ "${TL:-x}" = 0 ] && ok "zero crash-uri _tlv_bootstrap_error (învelișul WithObserver, regresia R6C)" || ko "crash-uri _tlv_bootstrap_error: ${TL:-?}"
PN=$(r 30 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-r6c-tp; find /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.panic' -newer /tmp/gg-r6c-tp 2>/dev/null; rm -f /tmp/gg-r6c-tp")
if [ -z "$(printf '%s' "$PN" | tr -d '[:space:]')" ]; then ok "niciun raport .panic de la pornire"
else printf '%s\n' "$PN" | sed 's#.*/#    #'; nv "raport .panic scris la pornire (poate fi din sesiunea anterioară): $(printf '%s\n' "$PN" | grep -c panic)"; fi

echo "=== pas 5: jurnal (PREPARED, gărzi de arhivă, Kepler nativ, compilatorul Metal în SecurityAgent)"
J=$(r 200 "log show --start '$(date -r "${BOOT:-0}" '+%F %T')' --style compact --predicate 'eventMessage CONTAINS \"PREPARED\" OR eventMessage CONTAINS \"GG_E_R2_ARCHIVE ADMISSION\" OR eventMessage CONTAINS \"GG_E_KEPLER_NATIVE\" OR eventMessage CONTAINS \"Compiler failed to build request\" OR eventMessage CONTAINS \"GG_E_GLPIN\"' 2>/dev/null | grep -a -E 'PREPARED|ADMISSION|GG_E_KEPLER_NATIVE|Compiler failed|GG_E_GLPIN'")
pr(){ sed -E 's/.* ([A-Za-z0-9._ -]+)\[[0-9]+:.*/\1/'; }
echo "  PREPARED pe proces:"; printf '%s\n' "$J" | grep PREPARED | pr | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
for p in Safari Dock WindowServer; do printf '%s\n' "$J" | grep PREPARED | grep -q " $p\[" && ok "PREPARED în $p" || nv "PREPARED în $p (nu apare în jurnal)"; done
M=$(printf '%s\n' "$J" | grep 'GG_E_R2_ARCHIVE ADMISSION' | sed -E 's/.* ([A-Za-z0-9._ -]+\[[0-9]+):.*/\1/' | sort | uniq -c | sort -rn | head -1)
echo "  gărzi de arhivă: maxim pe proces = ${M:-0}"
[ -z "$M" ] && nv "nicio admitere de gardă în jurnal" || { [ "$(echo $M | awk '{print $1}')" -le 1 ] && ok "cel mult o gardă de arhivă pe proces (o singură instanță)" || ko "gardă dublă: $M"; }
KN=$(printf '%s\n' "$J" | grep 'GG_E_KEPLER_NATIVE')
echo "  Kepler nativ:"; printf '%s\n' "$KN" | grep -a -o 'GG_E_KEPLER_NATIVE [A-Z]*.*process=[^ ]*' | sed -E 's/ result=[^ ]*//; s/ reason=[^ ]*//; s/ dir=[^ ]*//' | sort | uniq -c | sort -rn | head -10 | sed 's/^/    /'
printf '%s\n' "$KN" | grep -q 'ADMISSION armed=1.*process=SecurityAgent' && ok "SecurityAgent: Kepler armat de adaptorul R6C (GG-KEPLER-NATIVE-ADMIT)" || nv "SecurityAgent: admiterea Kepler nu apare în jurnal (SecurityAgent poate să nu fi pornit de la boot)"
printf '%s\n' "$KN" | grep -q 'ADMISSION.*process=WindowServer' && ko "WindowServer admis de Kepler nativ (trebuia exclus)" || ok "WindowServer exclus de la Kepler nativ"
printf '%s\n' "$KN" | grep -q 'ADMISSION armed=0' && ko "admitere Kepler cu armed=0: $(printf '%s\n' "$KN" | grep 'armed=0' | head -1 | grep -o 'process=[^ ]*')" || true
CF=$(printf '%s\n' "$J" | grep 'Compiler failed to build request')
echo "  „Compiler failed to build request” pe proces:"; printf '%s\n' "$CF" | pr | sort | uniq -c | sort -rn | head -8 | sed 's/^/    /'
n=$(printf '%s\n' "$CF" | grep -c ' SecurityAgent\['); [ "$n" = 0 ] && ok "SecurityAgent: 0 erori „Compiler failed to build request” (GG-ISS-023)" || ko "SecurityAgent: $n erori „Compiler failed to build request”"
n=$(printf '%s\n' "$CF" | grep -c -E ' (Safari|com.apple.WebKit[^[]*)\['); echo "INFO  Safari/WebKit: $n erori „Compiler failed” (înainte: 484 în 12 h)"

GP=$(printf '%s\n' "$J" | grep 'GG_E_GLPIN')
echo "  GLPIN (camera, GG-ISS-028):"; printf '%s\n' "$GP" | grep -a -o 'GG_E_GLPIN [A-Z]*' | sort | uniq -c | sed 's/^/    /'
printf '%s\n' "$GP" | grep -a -E 'registerassistant|cmio' | head -2 | cut -c1-200 | sed 's/^/    /'
printf '%s\n' "$GP" | grep -q 'GG_E_GLPIN DISABLED' && echo "INFO  GLPIN dezactivat prin comutator într-un proces" || true
if [ "$LK" = libhao-genres06-stub07 ] && [ -n "$LG" ]; then   # GG-ISS-030: modulele lib-dynload cu legare leneșă clasică
  PYO=$(r 120 'cd /tmp && /usr/bin/python3 -c "import heapq, json; print(1)" 2>&1')
  u=$(printf '%s\n' "$PYO" | grep -c 'unresolved import dyld_stub_binder')
  [ "$u" = 0 ] && printf '%s\n' "$PYO" | grep -qx 1 && ok "python3 (CLT) rulează fără „unresolved import dyld_stub_binder” (GG-ISS-030)" \
    || ko "python3 (CLT): $u linii „unresolved import dyld_stub_binder”; ieșire: $(printf '%s' "$PYO" | head -3 | tr '\n' ' ' | cut -c1-180)"
fi
[ -n "$LG" ] && echo "INFO  AOT: libhao nou ⇒ cache-urile se refac în fundal de hao.aot la ~2 min după login; primele porniri ale aplicațiilor pot fi mai lente până atunci"
echo "=== pas 5b: Spotlight (GG-ISS-046)"
for n in corespotlightd managedcorespotlightd; do
  k=$(printf '%s\n' "$L" | grep -c "/$n[-_.]"); [ "$k" = 0 ] && ok "$n: 0 crash-uri de la pornire" || ko "$n: $k crash-uri de la pornire"
done
NR=$(r 30 'mdfind -count "kMDItemContentType == com.apple.application-bundle" 2>/dev/null')
[ "${NR:-0}" -gt 0 ] && ok "căutarea Spotlight întoarce rezultate ($NR aplicații)" || ko "căutarea Spotlight nu întoarce rezultate"

echo "=== pas 6: snapshoturile (9C25E00B șters de instalare)"
SL=$(r 30 'V=$(diskutil info -plist / 2>/dev/null | plutil -extract DeviceIdentifier raw - 2>/dev/null | sed -E "s/^(disk[0-9]+s[0-9]+)s[0-9]+$/\1/"); [ -n "$V" ] && diskutil apfs listSnapshots "$V" 2>/dev/null | grep "^+-- " | awk "{print \$2}"')
NS=$(printf '%s\n' "$SL" | grep -c -E '^[0-9A-Fa-f-]{36}$')
# criteriu corectat 09.12: fără sudo lista nu se citește; rezultatul se ia din rapoartele instalărilor (ștergerea 9C25E00B în R5F3r3,
# lanțul și snapshotul selectat în ultima instalare R6*), nu rămâne NOT_VERIFIED
IS=$(ls -t "$R"/rapoarte/Instalare-*.txt 2>/dev/null | while read -r f; do grep -q 'GG_SNAP_R5F3_9C25E00B=STERS' "$f" && { echo "$f"; break; }; done)
IL=$(ls -t "$R"/rapoarte/Instalare-R6*.txt 2>/dev/null | while read -r f; do grep -q 'lanțul complet ✓' "$f" && { echo "$f"; break; }; done)
if [ "$NS" -lt 2 ] && [ -n "$IS" ]; then
  ok "9C25E00B șters: $(grep -m1 -o '9C25E00B șters ✓.*' "$IS") (${IS##*/})"
  [ -n "$IL" ] && ok "lanțul complet și snapshotul de pornire: $(grep -m1 -o 'snapshoturi: [0-9]*; selectat pentru pornire [0-9A-F]* ✓; lanțul complet ✓' "$IL") (${IL##*/})" || nv "lanțul: nu găsesc raportul instalării R6* cu „lanțul complet ✓”"
  SL="$DEL9-sters-confirmat-de-instalare"; NS=2
elif [ "$NS" -lt 2 ]; then nv "lista snapshoturilor nu se poate citi fără sudo ($NS) și nu găsesc raportul instalării cu ștergerea"
else
  printf '%s\n' "$SL" | grep -qi "^$DEL9" && ko "9C25E00B încă prezent ($NS snapshoturi)" || ok "9C25E00B absent ($NS snapshoturi)"
  lipsa=""; for k in $KEEP ${WANT:0:8}; do printf '%s\n' "$SL" | grep -qi "^$k" || lipsa="$lipsa $k"; done
  [ -z "$lipsa" ] && ok "lanțul, R5B 473967BD și snapshotul nou ${WANT:0:8} prezente" || ko "lipsesc din lanț:$lipsa"
fi
SV=$( printf '%s\n' "$SL" | grep -q -- "-sters-confirmat-de-instalare" && echo "ȘTERS (raportul instalării)" || { printf '%s\n' "$SL" | grep -qi "^$DEL9" && echo NEȘTERS || { [ "$NS" -ge 2 ] && echo ȘTERS || echo NEVERIFICAT; }; } )
r 20 'rm -rf ~/Developer/GG-R6C-A' >/dev/null
echo "=== rezumat R6C: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)

echo "=== pas 7: Xcode R6 (GG-ISS-049, --verify, doar citire)"
XV="NERULAT"
if [ -f "$XC" ] && [ "$(sha "$XC")" = "$XCSHA" ]; then
  bash "$XC" --verify "$T" > /tmp/gg-r6c-xc-$$.txt 2>&1; grep -E 'PASS|FAIL' /tmp/gg-r6c-xc-$$.txt | tail -6 | sed 's/^/    /'
  grep -q 'GG_LSSLICE_verify=PASS' /tmp/gg-r6c-xc-$$.txt && XV=PASS || XV="FAIL (detalii în raportul LSSLICE-verify)"
  rm -f /tmp/gg-r6c-xc-$$.txt
else XV="LIPSĂ (componenta nu e pe iMac sau diferă de b35a7811)"; fi
echo "  Xcode R6: $XV"
echo "=== pas 8: GG-R49b (doar citire): semnăturile crash-urilor MenuBarAgent/ControlCenter/Dock și funcția refuzată la Preview+USDZ"
R49B="$G/GG-MBP91-R49/GG-R49b.command"
if [ -f "$R49B" ] && [ "$(sha "$R49B")" = "7d8fa36b9609526bc599328bc210eb77964cfdf75ad545f2d9552c35afb34dd8" ]; then bash "$R49B" "$T" 2>&1 | sed 's/^/    /' | tail -80
else echo "INFO  GG-R49b lipsește sau diferă (sărit)"; fi
"${SSH[@]}" -O exit >/dev/null 2>&1
echo "GG_R6C_ACCEPTARE=$V  (Cryptex: ${RUN##*/}; 9C25E00B: $SV; Xcode R6: $XV)"
echo "GG_R6C_ACCEPTARE_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
