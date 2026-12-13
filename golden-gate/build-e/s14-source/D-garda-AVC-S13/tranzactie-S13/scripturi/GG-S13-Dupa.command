#!/bin/bash
# GG-S13-Dupa r1 — acceptanța S13 (garda AVC r1 = GG-HAO-AVC-GROUPGUARD [ISS-034]: libGGAVCGuard 3ca93b44 + avconferenced 0761d373),
# după pornirea din snapshotul S13. Fără sudo, fără parolă: nu se instalează și nu se schimbă nimic. Rulează pe iMac; MacBook-ul e găsit singur.
#   pas 0  ce a pornit: snapshotul S13, garda și avconferenced-ul cu garda; libhao L10, K1n, r5i și restul neschimbate
#   pas 0b modelmanagerd rămâne dezactivat (doar citire); pas 1 log stream viu 12 s (GG-ISS-071, regresie)
#   pas 2  (proprietar) FaceTime: garda instalată în avconferenced (INSTALLED, fără REFUSED); camera în FaceTime; apel video iPhone → MacBook și
#          MacBook → iPhone: se conectează, imagine și sunet în ambele sensuri; jurnalul apelurilor: OMIT (cam2), „Failed to negotiate stream
#          groups”, TCC pentru avconferenced (microfon, cameră)
#   pas 3  rapoarte de crash (avconferenced, FaceTime, callservicesd, ...) și colectarea
# Revenire: GG-S13-Instalare.command --revenire (discul la iMac); fără reinstalare, garda se oprește cu comutatorul
#   defaults write com.apple.conference GGAVCGroupGuardOff -bool YES (apoi killall avconferenced). Linia finală: GG_S13_DUPA=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S13-$S.txt"; PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
TXJ="$G/GG-SNAPSHOT-S13/GG-S13-tranzactie.json"; CU=72c64d87de8e31d1a1af5ac8a8a381b8
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s13dupa-%C"
PASS=0; FAIL=0; NV=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
# comenzile la distanță trec prin zsh-ul MacBook-ului: acolo „log” e comandă internă, deci mereu /usr/bin/log
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rs(){ local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s -- $*" 2>/dev/null; }   # scriptul vine pe stdin (heredoc)
ask(){ local a; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S13_DUPA r1 start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_S13_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
DG="$R/rapoarte/S13-diag-$S"; mkdir -p "$DG"

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"'); BS=$(date -r "${BOOT:-0}" '+%F %T')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"')
echo "pornit: $BS; snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S13 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S13 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8"; }
eq(){ local v; v=$(h "$1"); [ "$v" = "$2" ] && ok "$3 ($2)" || ko "$1: ${v:-lipsă} (așteptat $3 $2)"; }
eq /usr/lib/hao/libGGAVCGuard.dylib 3ca93b44 "garda AVC r1 instalată (GG-HAO-AVC-GROUPGUARD)"
eq /usr/libexec/avconferenced 0761d373 "avconferenced cu LC_LOAD_DYLIB al gărzii"
AF=$(r 20 'stat -f "%Sp %u:%g %Sf" /usr/libexec/avconferenced'); inf "avconferenced: $AF"
SG=$(r 20 'codesign -dv /usr/libexec/avconferenced 2>&1 | grep -E "^(Identifier|Signature)=" | tr "\n" " "')
case "$SG" in *Identifier=com.apple.avconferenced*Signature=adhoc*) ok "avconferenced: identificator com.apple.avconferenced, semnătură ad hoc (rețeta nr. 12)";; *) ko "avconferenced: semnătura nu e cea așteptată (${SG:-necitită})";; esac
eq /usr/lib/hao/libhao.dylib 752866dd "libhao L10 neschimbat"
eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n neschimbat"
eq /usr/lib/hao/libhao_identity.dylib 68cacc08 "identitatea r5i neschimbată"
eq /usr/lib/hao/libGGMetalABIIngress.dylib c79544cf "ingress neschimbat"
eq /usr/lib/hao/libGGX86ObjCGap.dylib e047a436 "OBJC-GAP r1 neschimbat"
eq /usr/libexec/symptomsd 6acdb231 "symptomsd neschimbat"
eq /usr/libexec/hao d838eee0 "lansatorul neschimbat"
[ "$(r 20 'readlink /usr/lib/hao/libGGGap.dylib')" = libGGX86ObjCGap.dylib ] && ok "legătura libGGGap -> libGGX86ObjCGap.dylib" || ko "legătura libGGGap: $(r 20 'ls -l /usr/lib/hao/libGGGap.dylib 2>&1')"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null')" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"')
if [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex montat"; elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = 72C64D87 (S4, neatins)"; else ko "cache-ul Cryptex montat ${MU:0:8} ≠ 72C64D87"; fi
for p in WindowServer loginwindow; do [ -n "$(r 20 "pgrep -x $p")" ] && ok "$p rulează" || ko "$p nu rulează"; done
OFF=$(r 20 'defaults read com.apple.conference GGAVCGroupGuardOff 2>/dev/null')
[ -z "$OFF" ] || [ "$OFF" = 0 ] && ok "comutatorul gărzii nu e pus (GGAVCGroupGuardOff absent)" || ko "comutatorul gărzii e pus (GGAVCGroupGuardOff=$OFF): garda e oprită"

echo "=== pas 0b: modelmanagerd rămâne dezactivat (din S10; doar citire)"
DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\"com.apple.modelmanagerd\"' | tr -s ' \t' ' '")
case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
[ -z "$(r 20 'pgrep -x modelmanagerd')" ] && ok "modelmanagerd nu rulează" || ko "modelmanagerd rulează"

echo "=== pas 1: GG-ISS-071 (regresie) — log stream trebuie să rămână viu 12 s"
LS=$(r 40 "t0=\$(date +%s); perl -e 'alarm 12; exec qw(/usr/bin/log stream --style compact)' > /tmp/gg-s13-ls.txt 2>&1; rc=\$?; t1=\$(date +%s); echo \"rc=\$rc dur=\$((t1-t0)) linii=\$(wc -l < /tmp/gg-s13-ls.txt | tr -d ' ')\"; rm -f /tmp/gg-s13-ls.txt")
LRC=$(printf '%s' "$LS" | sed -n 's/.*rc=\([0-9]*\).*/\1/p'); LDU=$(printf '%s' "$LS" | sed -n 's/.*dur=\([0-9]*\).*/\1/p'); LLN=$(printf '%s' "$LS" | sed -n 's/.*linii=\([0-9]*\).*/\1/p')
if [ "${LRC:-x}" = 142 ] && [ "${LDU:-0}" -ge 11 ] && [ "${LLN:-0}" -gt 0 ]; then ok "log stream viu 12 s ($LLN linii; oprit de ceas, nu de o eroare)"
else ko "log stream: ${LS:-fără răspuns} (așteptat rc=142 după 12 s, cu linii)"; fi

echo "=== pas 2: GG-ISS-034 — FaceTime cu garda"
r 20 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s13-tb" >/dev/null
M0=$(r 10 'date "+%F %T"')
a=$(ask "Pe MacBook deschide FaceTime. Se deschide și arată imaginea camerei MacBook-ului (fără mesaj de acces refuzat la cameră)?")
case "$a" in d*) ok "FaceTime pornește și arată camera MacBook-ului (proprietar)";; n*) ko "FaceTime: camera MacBook-ului nu apare (proprietar)";; *) nv "FaceTime: camera la deschidere";; esac
sleep 3
AP=$(r 20 'pgrep -x avconferenced | head -1'); [ -n "$AP" ] && inf "avconferenced rulează (pid $AP)" || inf "avconferenced nu rulează încă (pornește la primul apel)"
gj(){ rs 120 "'$1'" <<'RS'
/usr/bin/log show --start "$1" --info --style compact --predicate 'subsystem == "ro.goldengate.hao" AND category == "avc-groupguard"' 2>/dev/null | grep -a 'GG_AVC_GUARD' | head -2000
RS
}
P1=$(r 10 'date "+%F %T"')
a=$(ask "Pe iPhone sună prin FaceTime VIDEO MacBook-ul și răspunde pe MacBook. Apelul se conectează și vezi pe MacBook imaginea iPhone-ului?")
case "$a" in d*) ok "GG-ISS-034: apelul video iPhone → MacBook se conectează, cu imaginea iPhone-ului pe MacBook (proprietar)"; C1=da;; n*) ko "GG-ISS-034: apelul video iPhone → MacBook nu se conectează sau fără imagine (proprietar)"; C1=nu;; *) nv "GG-ISS-034: apel iPhone → MacBook"; C1=?;; esac
a=$(ask "În același apel: iPhone-ul vede imaginea MacBook-ului și vă auziți în ambele sensuri?")
case "$a" in d*) ok "microfonul și camera MacBook-ului merg în apel (avconferenced resemnat ad hoc are acces; proprietar)";; n*) ko "în apel lipsește imaginea MacBook-ului sau sunetul (proprietar; vezi TCC mai jos)";; *) nv "imaginea și sunetul MacBook-ului în apel";; esac
a=$(ask "Închide apelul, apoi pe MacBook sună prin FaceTime VIDEO iPhone-ul. Se conectează, cu imagine și sunet în ambele sensuri?")
case "$a" in d*) ok "GG-ISS-034: apelul video MacBook → iPhone se conectează, cu imagine și sunet (proprietar)"; C2=da;; n*) ko "GG-ISS-034: apelul video MacBook → iPhone nu se conectează sau e incomplet (proprietar)"; C2=nu;; *) nv "GG-ISS-034: apel MacBook → iPhone"; C2=?;; esac
a=$(ask "Închide apelul. Un apel FaceTime AUDIO de pe iPhone pe MacBook se conectează și vă auziți?")
case "$a" in d*) ok "apelul FaceTime audio iPhone → MacBook merge (proprietar; regresie)";; n*) ko "apelul FaceTime audio iPhone → MacBook nu merge (proprietar; regresie)";; *) nv "apel FaceTime audio";; esac
sleep 5
gj "$BS" > "$DG/garda-de-la-pornire.txt"
NI=$(grep -a 'avconferenced' "$DG/garda-de-la-pornire.txt" | grep -a -c 'GG_AVC_GUARD INSTALLED'); NR=$(grep -a -c 'GG_AVC_GUARD REFUSED' "$DG/garda-de-la-pornire.txt")
grep -a -E 'INSTALLED|REFUSED' "$DG/garda-de-la-pornire.txt" | tail -3 | cut -c1-220 | sed 's/^/    /'
gj "$P1" > "$DG/garda-apeluri.txt"
NO=$(grep -a -c 'GG_AVC_GUARD OMIT' "$DG/garda-apeluri.txt"); NK=$(grep -a -c 'GG_AVC_GUARD RESULT OK' "$DG/garda-apeluri.txt")
NN=$(grep -a -c -E 'GG_AVC_GUARD (NATIVE|KEEP)' "$DG/garda-apeluri.txt"); NP=$(grep -a -c 'GG_AVC_GUARD NATIVE-PARTIAL' "$DG/garda-apeluri.txt")
grep -a -o -E 'OMIT grupul video [A-Za-z0-9]{4}' "$DG/garda-apeluri.txt" | sort | uniq -c | sed 's/^/    /'
grep -a -E 'NATIVE|KEEP' "$DG/garda-apeluri.txt" | head -4 | cut -c1-220 | sed 's/^/    /'
rs 300 "'$P1'" > "$DG/apeluri.txt" <<'RS'
/usr/bin/log show --start "$1" --info --style compact --predicate 'process == "avconferenced" OR process == "FaceTime" OR process == "callservicesd" OR subsystem == "com.apple.TCC"' 2>/dev/null | grep -a -E '^[0-9]{4}-' | head -c 40000000
RS
NF=$(grep -a -c 'Failed to negotiate stream groups' "$DG/apeluri.txt"); NH=$(grep -a -c -E 'HEVC codec not supported|No fallback stream' "$DG/apeluri.txt")
TCR=$(awk '/AUTHREQ_SUBJECT/ && /avconferenced/ {if (match($0, /msgID=[0-9.]+/)) id[substr($0, RSTART+6, RLENGTH-6)]=1}
  /AUTHREQ_RESULT/ {if (match($0, /msgID=[0-9.]+/)) {m=substr($0, RSTART+6, RLENGTH-6); if (m in id && match($0, /authValue=[0-9]+/)) v[substr($0, RSTART+10, RLENGTH-10)]++}}
  END {printf "%d %d %d", length(id), v["0"]+0, v["2"]+0}' "$DG/apeluri.txt")
read -r TCS TC TCA <<< "${TCR:-0 0 0}"
inf "jurnalul apelurilor ($P1 →): $(grep -a -c . "$DG/apeluri.txt") linii; „Failed to negotiate stream groups” $NF; HEVC/no fallback $NH; TCC pentru avconferenced: $TCS cereri, $TCA permise, $TC refuzate"
grep -a -E 'AUTHREQ_(SUBJECT|ATTRIBUTION).*avconferenced' "$DG/apeluri.txt" | tail -3 | cut -c1-220 | sed 's/^/    /'
[ "${NI:-0}" -ge 1 ] && ok "garda instalată în avconferenced (${NI}× INSTALLED de la pornire)" || ko "garda nu apare instalată în avconferenced (0× INSTALLED de la pornire; vezi $DG/garda-de-la-pornire.txt)"
[ "${NR:-0}" = 0 ] && ok "garda: 0 refuzuri (tipurile metodelor AVConference sunt cele dovedite)" || ko "garda: ${NR}× REFUSED (AVConference diferit de cel calificat; comportament nativ)"
inf "garda în apeluri: OMIT $NO, RESULT OK $NK, nativ/păstrat $NN (parțial $NP)"
if [ "$C1" = da ] || [ "$C2" = da ]; then
  [ "$NO" -ge 1 ] && ok "GG-ISS-034: garda a omis grupul nedecodabil (${NO}×) și apelul s-a conectat" || inf "GG-ISS-034: apelul s-a conectat fără nicio omisiune (iPhone-ul nu a oferit grupul doar-HEVC de data asta)"
else
  [ "$NF" -gt 0 ] && ko "GG-ISS-034: negocierea grupurilor tot eșuează (${NF}× „Failed to negotiate stream groups”, OMIT $NO, nativ $NN)" || inf "GG-ISS-034: nicio linie „Failed to negotiate stream groups” în fereastra apelurilor"
fi
if [ "$TCS" = 0 ]; then inf "TCC: nicio cerere a avconferenced în jurnalul tccd din fereastra apelurilor (accesul îl confirmă răspunsurile tale de mai sus)"
elif [ "$TC" = 0 ]; then ok "TCC: avconferenced resemnat ad hoc — $TCA cereri permise, 0 refuzate"
else ko "TCC: avconferenced a primit $TC refuzuri din $TCS cereri (microfon/cameră după resemnare; vezi $DG/apeluri.txt)"; fi

echo "=== pas 3: rapoarte de crash și colectarea"
LR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s13-tb 2>/dev/null")
echo "  rapoarte de la pornire: $(printf '%s\n' "$LR" | grep -c ips)"; printf '%s\n' "$LR" | grep ips | sed 's#.*/#    #' | head -25
for p in avconferenced FaceTime callservicesd identityservicesd imagent coreaudiod WindowServer loginwindow Dock ControlCenter sharingd symptomsd; do
  k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi de la pornire" || ko "$p: $k căderi de la pornire"
done
for f in $(printf '%s\n' "$LR" | grep -E '/(avconferenced|FaceTime|callservicesd)[-_.][^/]*\.ips$' | head -8); do "${SCP[@]}" "$T:$f" "$DG/" 2>/dev/null; done
for f in "$DG"/*; do echo "  $(basename "$f"): $(wc -l < "$f" | tr -d ' ') linii"; done
inf "colectarea: $DG"
r 20 'rm -f /tmp/gg-s13-tb' >/dev/null
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S13: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S13_ISS034: apel iPhone→MacBook $C1, MacBook→iPhone $C2; garda INSTALLED $NI, REFUSED $NR, OMIT $NO, RESULT OK $NK, nativ $NN; Failed to negotiate $NF; TCC cereri $TCS, permise $TCA, refuzate $TC"
echo "GG_S13_DUPA=$V  (snapshot ${SNAP:0:8}; garda 3ca93b44; avconferenced 0761d373; libhao L10 752866dd)"
echo "GG_S13_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
