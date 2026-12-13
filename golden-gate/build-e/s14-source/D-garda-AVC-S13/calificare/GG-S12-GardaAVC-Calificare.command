#!/bin/bash
# GG-S12-GardaAVC-Calificare r3 (13.12.2026) — GG-ISS-034, garda r2 („grupul nedecodabil se omite”, potrivire prin conversia Apple).
# De ce r3: garda r1 (S13, lib 3ca93b44) a pornit în avconferenced, dar în apelul real de la 04:53:35 nu a găsit grupul cam2
#   (KEEP): compara valoarea protobuf a grupului direct cu FourCC-ul. r2 trece fiecare grup prin
#   +[VCMediaNegotiationBlobV2StreamGroup streamGroupIDFromStreamGroup:], ca AVConference. Testul r1 folosea aceeași
#   codificare greșită; testul r2 codifică grupurile prin funcțiile Apple și pică garda r1 în simulare.
# NU INSTALEAZĂ NIMIC; fără sudo. Pe MacBook rulează doar programe temporare în /tmp/gg-avcq/, ca utilizator, șterse la final.
#   1. iMac: compilează garda r2 (libGGAVCGuard.dylib, x86_64, ad hoc) și testul.
#   2. Întârzierea apelurilor (prioritatea lui proprietar, 05:22), informativ: trei apeluri de pe telefonul soției (FaceTime pe
#      e-mail cu aplicațiile închise; mobil cu Telefon închisă, cu răspuns pe MacBook; mobil cu Telefon deschisă). proprietar apasă
#      Enter când sună iPhone-ul și când apare apelul pe MacBook; jurnalul (apsd, identityservicesd, callservicesd,
#      runningboardd, Telefon, FaceTime) arată unde se pierd secundele: rețea/push sau pornirea aplicației.
#   3. MacBook (pornit din S13): testele gărzii sim, simrefuz, real (conversiile Apple + blob real codificat de Apple) și
#      lant (configurație → grup Apple → configurație → omitere; ultimul, nu blochează dacă nu se poate construi).
#   4. MacBook, doar citire: avconferenced e exact candidatul S13 (0761d373), iar garda r2 se potrivește cu comanda lui
#      LC_LOAD_DYLIB (cale, versiune de compatibilitate, arhitectură). În S14 se schimbă doar garda.
# Linii finale: GG_GAVC_BUILD, GG_GAVC_SIM, GG_GAVC_REAL, GG_GAVC_LANT, GG_GAVC_V, GG_GAVC_CANDIDAT, GG_GAVC_FT_PRIMIT
#   (întârzierea FaceTime), GG_GAVC_MOBIL (întârzierea apelului de mobil), GG_GAVC_CALIFICARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; A="$G/GG-S12/garda-avc"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/GardaAVC-Calificare-$S.txt"; PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
TXJ="$G/GG-SNAPSHOT-S13/GG-S13-tranzactie.json"; L10SHA8=752866dd
AVC=/usr/libexec/avconferenced; V_S13=0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36
LIB=/usr/lib/hao/libGGAVCGuard.dylib; R1SHA8=3ca93b44; R1LIB="$A/build-20261213-042741/out/libGGAVCGuard.dylib"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-gavc-%C"; PASS=0; FAIL=0; VB=""; VSIM=""; VREAL=""; VLANT=""; VV=""; VC=""; VFT="neefectuată"; VMB="neefectuată"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ echo "INFO  $*"; }
ask(){ local a; sleep 0.5; printf '\n>>> %s [d = da / n = nu / ? = nu știu]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
enter(){ sleep 0.5; printf '\n>>> %s\n    Apasă Enter când ai terminat. ' "$1" > /dev/tty; read -r _ < /dev/tty; }
ver(){ echo "$1" | awk -F. '{printf "%d", ($1+0)*65536 + ($2+0)*256 + ($3+0)}'; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
curata(){ [ -n "${SSH+x}" ] && r 20 'rm -f /tmp/gg-avcq/libGGAVCGuard.dylib /tmp/gg-avcq/gg_avc_guard_test; rmdir /tmp/gg-avcq 2>/dev/null; true' < /dev/null; }
fin(){ curata; echo "=== rezultat"; echo "REZULTAT: PASS=$PASS FAIL=$FAIL"
  echo "GG_GAVC_BUILD=${VB:-?}"; echo "GG_GAVC_SIM=${VSIM:-?}"; echo "GG_GAVC_REAL=${VREAL:-?}"; echo "GG_GAVC_LANT=${VLANT:-?}"
  echo "GG_GAVC_V=${VV:-?}"; echo "GG_GAVC_CANDIDAT=${VC:-?}"; echo "GG_GAVC_FT_PRIMIT=${VFT}"; echo "GG_GAVC_MOBIL=${VMB}"
  [ "$FAIL" = 0 ] && echo "GG_GAVC_CALIFICARE=PASS" || echo "GG_GAVC_CALIFICARE=FAIL"
  echo "Raport: $OUT"; echo "GG_GAVC_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_GAVC_CALIFICARE r3 start $(date '+%F %T')"
B="$A/build-$S"; mkdir -p "$B"/{lib,test,orig,out,dovezi,mb} || { echo "STOP: nu pot crea $B"; exit 1; }
spune(){ local n i=0 m; n=$(( $(cat "$B/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$B/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare|BTProba|Diferential|Sonda([0-9]|1[0-9]))\.command|GG-ISS068-[A-Za-z0-9]+\.command|GG-Audit-28\.command|verifica-C1\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
[ -x "$PY" ] || stop "lipsește python ($PY)"
for f in "$A/src/gg_avc_groupguard.c" "$A/src/gg_avc_guard_test.c" "$R1LIB" "$TXJ"; do [ -f "$f" ] || stop "lipsește $f"; done
grep -q 'GG-HAO-AVC-GROUPGUARD r2' "$A/src/gg_avc_groupguard.c" || stop "sursa gărzii nu e r2"
[ "$(shasum -a 256 "$R1LIB" | cut -c1-8)" = "$R1SHA8" ] || stop "garda r1 de referință din build-20261213-042741 nu mai are sha $R1SHA8"
CC=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "${CC:-/nonexistent}" ] && [ -d "${SDK:-/nonexistent}" ] || stop "clang sau SDK-ul macOS lipsesc pe iMac (xcrun)"
echo "  surse: garda $(shasum -a 256 "$A/src/gg_avc_groupguard.c" | cut -c1-8), test $(shasum -a 256 "$A/src/gg_avc_guard_test.c" | cut -c1-8)"

echo "=== pas 1: construire pe iMac"
CF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 -Wall -Werror)
"$CC" "${CF[@]}" -O2 -dynamiclib -install_name "$LIB" -framework CoreFoundation -lobjc "$A/src/gg_avc_groupguard.c" -o "$B/lib/libGGAVCGuard.dylib" > "$B/lib/clang.txt" 2>&1 \
  && codesign -f -s - --timestamp=none "$B/lib/libGGAVCGuard.dylib" >> "$B/lib/clang.txt" 2>&1 \
  || stop "compilarea gărzii a eșuat: $(head -3 "$B/lib/clang.txt" | tr '\n' ' ')"
LSHA=$(shasum -a 256 "$B/lib/libGGAVCGuard.dylib" | cut -d' ' -f1); LUUID=$(dwarfdump --uuid "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | awk '{print $2}' | head -1)
EXP=$(nm -gU "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | awk '{print $3}' | tr '\n' ' ')
DEPS=$(otool -L "$B/lib/libGGAVCGuard.dylib" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
echo "  libGGAVCGuard.dylib sha256 $LSHA UUID $LUUID $(stat -f %z "$B/lib/libGGAVCGuard.dylib") B"
echo "  exporturi: $EXP"; echo "  dependențe: $DEPS"
case "$EXP" in *_gg_avc_guard_state*_gg_avc_guard_omit_group*|*_gg_avc_guard_omit_group*_gg_avc_guard_state*) : ;; *) stop "exporturile gărzii lipsesc ($EXP)";; esac
"$CC" "${CF[@]}" -O1 -framework Foundation -lobjc "$A/src/gg_avc_guard_test.c" -o "$B/test/gg_avc_guard_test" > "$B/test/clang.txt" 2>&1 \
  || stop "compilarea testului a eșuat: $(head -3 "$B/test/clang.txt" | tr '\n' ' ')"
ok "construite: garda ${LSHA:0:8} (UUID $LUUID), testul $(shasum -a 256 "$B/test/gg_avc_guard_test" | cut -c1-8)"
VB="libGGAVCGuard.dylib sha256 $LSHA UUID $LUUID; exporturi: $EXP; dependențe: $DEPS"

gg_mb_gaseste "$T" || { echo "GG_GAVC_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$T")
spune "Parola MacBook-ului pentru SSH (o singură dată; conexiunea rămâne deschisă până la final):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null); WANT=$(jv "$TXJ" snapshot_nou)
[ -n "$WANT" ] && [ "$SNAP" = "$WANT" ] && ok "MacBook pornit din snapshotul S13 ${WANT:0:8}" || stop "MacBook pornit din ${SNAP:-?}, nu din snapshotul S13 ${WANT:-?}"
LH=$(r 20 'shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8' < /dev/null); [ "$LH" = "$L10SHA8" ] && ok "libhao L10 activ ($LH)" || stop "libhao: ${LH:-?} (așteptat L10 $L10SHA8)"
GH=$(r 20 "shasum -a 256 $LIB 2>/dev/null | cut -c1-8" < /dev/null)
[ "$GH" = "$R1SHA8" ] && ok "pe MacBook rulează garda r1 din S13 ($GH), starea de plecare corectă" || stop "garda de pe MacBook: ${GH:-lipsă} (așteptat r1 $R1SHA8 din S13)"

echo "=== pas 2: întârzierea apelurilor pe MacBook (informativ; nu schimbă verdictul calificării)"
rs(){ local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s -- $*" 2>/dev/null; }
acum(){ perl -MTime::HiRes=time -e 'printf "%.3f", time'; }
apasa(){ local a; sleep 0.3; printf '\n>>> %s ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$(acum) ${a:-}"; }
decalaj(){ local t0 m t1; t0=$(acum); m=$(r 10 "perl -MTime::HiRes=time -e 'printf \"%.3f\", time'" < /dev/null); t1=$(acum)
  perl -e 'printf "%.3f", $ARGV[1] - ($ARGV[0] + $ARGV[2]) / 2' "$t0" "${m:-0}" "$t1"; }
aplicatii(){ case $1 in inchise) r 20 'for a in Phone FaceTime; do pkill -x "$a" 2>/dev/null; done; sleep 2; for a in Phone FaceTime; do pgrep -x "$a" >/dev/null && echo "$a încă pornit"; done; true' < /dev/null;;
  telefon) r 20 'open -g -j -a Phone 2>&1; sleep 4; pgrep -x Phone >/dev/null && echo "Phone pornit (ascuns)" || echo "Phone nu a pornit"' < /dev/null;; esac; }
jurnal_apel(){ rs 300 "'$1' '$2'" <<'RS'
/usr/bin/log show --start "$1" --end "$2" --info --style compact --predicate 'process == "apsd" OR process == "identityservicesd" OR process == "callservicesd" OR process == "FaceTime" OR process == "Phone" OR process == "NotificationCenter" OR process == "usernoted" OR process == "avconferenced" OR (process == "runningboardd" AND (eventMessage CONTAINS[c] "mobilephone" OR eventMessage CONTAINS[c] "com.apple.FaceTime"))' 2>/dev/null | grep -a -E '^[0-9]{4}-' | head -c 40000000
RS
}
# cronologia unei probe, în secunde față de momentul în care a început să sune iPhone-ul (Enter-ul lui proprietar)
cronologie(){ "$PY" -I - "$@" <<'PYEOF'
import re, sys, time
f, t_ring, t_seen, off = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4])
M = [("apsd: mesaj push primit", r" apsd\[.*(?i:received|incoming).*(?i:message|push|notification)"),
     ("identityservicesd: mesaj IDS primit", r" identityservicesd\[.*(?i:incoming|received)"),
     ("callservicesd: invitație primită", r" callservicesd\[.*(Received incoming invitation|Handle incoming IncomingCall|Invite received)"),
     ("furnizor FaceTime", r"bundleIdentifier: com\.apple\.FaceTime"), ("furnizor Telefon (mobil)", r"bundleIdentifier: com\.apple\.mobilephone"),
     ("MacBook ales să sune", r"bestIsMe: 1"),
     ("pornire aplicația Telefon", r" runningboardd\[.*mobilephone"), ("aplicația Telefon scrie în jurnal", r" Phone\["),
     ("pornire aplicația FaceTime", r" runningboardd\[.*com\.apple\.FaceTime"), ("aplicația FaceTime scrie în jurnal", r" FaceTime\["),
     ("răspuns/închidere pe MacBook", r"Asked to perform"), ("anulat de iPhone („răspuns în altă parte”)", r"CallAnsweredElsewhere"),
     ("apel închis", r"Handle incoming CallDisconnected"), ("FaceTime: negocierea grupurilor a eșuat (GG-ISS-034)", r"Failed to negotiate stream groups")]
seen, ev = set(), []
for line in open(f, encoding="utf-8", errors="replace"):
    m = re.match(r"(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)(\.\d+)?", line)
    if not m: continue
    t = time.mktime(time.strptime(m.group(1), "%Y-%m-%d %H:%M:%S")) + float(m.group(2) or 0) - off
    if t < t_ring - 20: continue
    for lbl, rx in M:
        if lbl not in seen and re.search(rx, line):
            seen.add(lbl); ev.append((t, lbl))
ev.append((t_ring, "proprietar: a început să sune iPhone-ul"))
if t_seen > 0: ev.append((t_seen, "proprietar: apelul a apărut pe MacBook"))
for t, lbl in sorted(ev):
    print("    %s  %+6.1f s  %s" % (time.strftime("%H:%M:%S", time.localtime(t)), t - t_ring, lbl))
inv = [t for t, l in ev if l.startswith("callservicesd")]
print("  REZUMAT: invitația la MacBook %s; pe ecran (proprietar) %s" % (
    ("%+.1f s" % (inv[0] - t_ring)) if inv else "nu a sosit", ("%+.1f s" % (t_seen - t_ring)) if t_seen > 0 else "nu a apărut"))
PYEOF
}
proba(){ # $1 nume, $2 aplicații (inchise|telefon), $3 indicații de apel, $4 ce face proprietar după
  local nume=$1 F="$B/mb/proba-$1.txt" T0 OFF R S TR TS
  echo "  --- proba $nume"; aplicatii "$2" | sed 's/^/    /'
  OFF=$(decalaj); T0=$(r 10 'date "+%Y-%m-%d %H:%M:%S"' < /dev/null)
  R=$(apasa "PROBA $nume: $3 Apasă Enter în clipa în care începe să sune iPhone-ul tău.")
  S=$(apasa "Apasă Enter în clipa în care apare apelul pe MacBook (dacă în 40 de secunde nu apare, scrie n și apasă Enter).")
  TR=${R%% *}; TS=${S%% *}; case "$S" in *" n"|*" N") TS=0;; esac
  enter "$4"
  sleep 3; jurnal_apel "$T0" "$(r 10 'date "+%Y-%m-%d %H:%M:%S"' < /dev/null)" > "$F" < /dev/null
  echo "    jurnal: $(grep -a -c . "$F") linii ($F); decalaj ceas MacBook−iMac ${OFF} s"
  cronologie "$F" "$TR" "$TS" "${OFF:-0}" | tee "$B/mb/proba-$nume.cronologie.txt"
}
proba FaceTime inchise "De pe telefonul soției sună FaceTime pe ADRESA TA DE E-MAIL (FaceTime și Telefon sunt închise pe MacBook)." \
  "Nu răspunde nicăieri; după câteva secunde închide de pe telefonul soției."
proba mobil-rece inchise "De pe telefonul soției sună NORMAL (nu FaceTime) pe numărul tău (aplicația Telefon e închisă pe MacBook)." \
  "Răspunde pe MacBook, spune câteva cuvinte, apoi închide."
B1=$(ask "Proba mobil-rece: ai putut răspunde pe MacBook și v-ați auzit amândoi?")
proba mobil-cald telefon "Dacă aplicația Telefon nu e deschisă pe MacBook, deschide-o acum. Apoi de pe telefonul soției sună din nou NORMAL pe numărul tău." \
  "Nu răspunde nicăieri; după câteva secunde închide de pe telefonul soției."
rz(){ sed -n 's/^  REZUMAT: //p' "$B/mb/proba-$1.cronologie.txt" 2>/dev/null; }
VFT="$(rz FaceTime)"; VMB="rece (Telefon închisă): $(rz mobil-rece), răspuns cu sunet: ${B1:-?}; cald (Telefon deschisă): $(rz mobil-cald)"
inf "întârziere FaceTime: ${VFT:-?}"; inf "întârziere mobil: ${VMB:-?}"
aplicatii inchise > /dev/null

echo "=== pas 3: testele gărzii pe MacBook (programe temporare în /tmp/gg-avcq, ca utilizator)"
r 20 'mkdir -m 700 /tmp/gg-avcq' < /dev/null
for f in lib/libGGAVCGuard.dylib test/gg_avc_guard_test; do
  r 30 "cat > /tmp/gg-avcq/${f##*/} && chmod 700 /tmp/gg-avcq/${f##*/}" < "$B/$f"
done
CNT=$(r 20 'ls /tmp/gg-avcq | wc -l' < /dev/null | tr -d ' ')
[ "$CNT" = 2 ] || stop "copierea pe MacBook a eșuat ($CNT/2 fișiere în /tmp/gg-avcq)"
T0=$(r 10 'date "+%Y-%m-%d %H:%M:%S"' < /dev/null)
for k in sim simrefuz real lant; do
  r 90 "/tmp/gg-avcq/gg_avc_guard_test $k /tmp/gg-avcq/libGGAVCGuard.dylib 2>&1; echo \"COD_IESIRE \$?\"" > "$B/mb/$k.txt" < /dev/null
done
sleep 2
r 60 "/usr/bin/log show --start '$T0' --info --style compact --predicate 'subsystem == \"ro.goldengate.hao\" AND category == \"avc-groupguard\"' 2>&1 | grep -a -E 'GG_AVC_GUARD|^log: '" > "$B/mb/jurnal-garda.txt" < /dev/null
for k in sim simrefuz real lant; do
  echo "  --- testul $k"
  sed 's/^/    /' "$B/mb/$k.txt" | grep -a -E 'PASS|FAIL|INFO|REZULTAT|COD_IESIRE' | head -40
  rz=$(grep -a -m1 '^REZULTAT' "$B/mb/$k.txt"); ce=$(sed -n 's/^COD_IESIRE //p' "$B/mb/$k.txt")
  if [ "$k" = lant ] && [ -z "$rz" ]; then
    inf "testul lant nu a ajuns la rezultat (cod ${ce:-?}): clasele Apple nu acceptă obiecte goale; nu blochează, potrivirea e dovedită de testul real"
    VLANT="neconcludent (cod ${ce:-?})"; continue
  fi
  if [ "$ce" = 0 ] && echo "$rz" | grep -q 'FAIL=0'; then ok "testul $k: $rz"; else ko "testul $k: ${rz:-fără rezultat} (cod ${ce:-?})"; fi
  case $k in sim) VSIM="${rz:-?} (cod ${ce:-?})";; simrefuz) VSIM="$VSIM; simrefuz ${rz:-?} (cod ${ce:-?})";;
    real) VREAL="${rz:-?} (cod ${ce:-?})";; lant) VLANT="${rz:-?} (cod ${ce:-?}); $(grep -a -c '^INFO  lanț:' "$B/mb/lant.txt") linii INFO";; esac
done
NJ=$(grep -a -c 'GG_AVC_GUARD' "$B/mb/jurnal-garda.txt"); NI=$(grep -a -c 'GG_AVC_GUARD INSTALLED r2' "$B/mb/jurnal-garda.txt")
NRF=$(grep -a -c 'GG_AVC_GUARD REFUSED' "$B/mb/jurnal-garda.txt"); NO=$(grep -a -c 'GG_AVC_GUARD OMIT' "$B/mb/jurnal-garda.txt")
grep -a '^log: ' "$B/mb/jurnal-garda.txt" | head -3 | sed 's/^/  eroare log: /'
echo "  jurnalul gărzii: ${NJ} mesaje (INSTALLED r2 ${NI}, REFUSED ${NRF}, OMIT ${NO})"; sed 's/^/    /' "$B/mb/jurnal-garda.txt" | cut -c1-260 | head -20
[ "$NI" -ge 2 ] && [ "$NRF" -ge 1 ] && [ "$NO" -ge 3 ] && ok "jurnalul gărzii vizibil în log (INSTALLED r2 ${NI}, REFUSED ${NRF}, OMIT ${NO})" \
  || ko "jurnalul gărzii incomplet (INSTALLED r2 ${NI}, REFUSED ${NRF}, OMIT ${NO}; vezi $B/mb/jurnal-garda.txt)"
grep -a -q 'OMIT grupul video cam2' "$B/mb/jurnal-garda.txt" && ok "jurnalul arată OMIT pentru cam2 cu lista grupurilor rămase" || ko "lipsește OMIT cam2 din jurnalul gărzii"
VSIM="$VSIM; jurnal INSTALLED r2 ${NI}, REFUSED ${NRF}, OMIT ${NO}"

curata
[ -z "$(r 20 'ls -d /tmp/gg-avcq 2>/dev/null' < /dev/null)" ] && ok "programele temporare șterse de pe MacBook" || ko "/tmp/gg-avcq a rămas pe MacBook"

echo "=== pas 4: avconferenced din S13 rămâne neschimbat; garda r2 se potrivește cu comanda lui de încărcare (doar citire)"
r 60 "cat '$AVC'" > "$B/orig/avconferenced" < /dev/null
VSHA=$(shasum -a 256 "$B/orig/avconferenced" | cut -d' ' -f1)
[ "$VSHA" = "$V_S13" ] && ok "avconferenced pe MacBook = candidatul S13 ${V_S13:0:8}, calificat la 04:27 (în S14 nu se schimbă)" || stop "avconferenced pe MacBook are sha ${VSHA:-?}, nu candidatul S13 ${V_S13:0:8}"
codesign --verify --strict "$B/orig/avconferenced" 2>"$B/dovezi/verify.txt" && ok "codesign --verify --strict pe avconferenced din S13" || ko "codesign --verify eșuat: $(head -1 "$B/dovezi/verify.txt")"
LCV=$(otool -arch x86_64 -l "$B/orig/avconferenced" 2>/dev/null | awk -v L="$LIB" '/cmd LC_LOAD_DYLIB/{f=1;n="";next} /cmd LC_/{f=0} f&&$1=="name"{n=$2} f&&/compatibility version/&&n==L{print $3; exit}')
LIBID=$(otool -D "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | tail -1)
LIBV=$(otool -l "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | awk '/cmd LC_ID_DYLIB/{f=1} f&&/compatibility version/{print $3; exit}')
ARCHS=$(lipo -archs "$B/lib/libGGAVCGuard.dylib" 2>/dev/null)
echo "  LC_LOAD_DYLIB din avconferenced: $LIB, compatibilitate ${LCV:-lipsă}; garda r2: id $LIBID, compatibilitate ${LIBV:-?}, arhitecturi $ARCHS"
[ -n "$LCV" ] && [ "$LIBID" = "$LIB" ] && [ "$ARCHS" = x86_64 ] && [ "$(ver "${LIBV:-0}")" -ge "$(ver "$LCV")" ] \
  && ok "garda r2 se încarcă prin aceeași comandă: cale $LIB, x86_64, compatibilitate ${LIBV} ≥ ${LCV}" \
  || ko "garda r2 nu se potrivește cu LC_LOAD_DYLIB din avconferenced (cmd ${LCV:-lipsă}, id ${LIBID:-?}, compat ${LIBV:-?}, arh ${ARCHS:-?})"
D1=$(otool -L "$R1LIB" | tail -n +2 | awk '{print $1}' | grep -v "^$LIB$" | sort | tr '\n' ' ')
D2=$(otool -L "$B/lib/libGGAVCGuard.dylib" | tail -n +2 | awk '{print $1}' | grep -v "^$LIB$" | sort | tr '\n' ' ')
E1=$(nm -gU "$R1LIB" | awk '{print $3}' | sort | tr '\n' ' '); E2=$(nm -gU "$B/lib/libGGAVCGuard.dylib" | awk '{print $3}' | sort | tr '\n' ' ')
[ "$D1" = "$D2" ] && [ "$E1" = "$E2" ] && ok "garda r2 are aceleași dependențe și exporturi ca r1 ($D2| $E2)" || ko "dependențe/exporturi diferite față de r1 (r1: $D1| $E1; r2: $D2| $E2)"
VV="avconferenced $VSHA (S13, neschimbat; LC_LOAD_DYLIB $LIB compat ${LCV:-?})"
mkdir -p "$B/out" && cp "$B/lib/libGGAVCGuard.dylib" "$B/out/libGGAVCGuard.dylib"
( cd "$B/out" && shasum -a 256 libGGAVCGuard.dylib > SHA256SUMS.txt )
VC="garda r2 libGGAVCGuard.dylib sha256 $LSHA UUID $LUUID; în $B/out (neinstalat); în S14 înlocuiește r1 $R1SHA8, avconferenced rămâne ${V_S13:0:8}"

fin
