#!/bin/bash
# GG-S14-Dupa r1 — acceptanța S14, după pornirea din snapshotul S14. Fără sudo: nu se instalează nimic. Rulează pe iMac; MacBook-ul e găsit singur
# (parola MacBook-ului pentru SSH, o dată). Închide FaceTime și Telefon pe MacBook înaintea probelor (pornire la rece, ca în comanda 24).
#   pas 0  ce a pornit: snapshotul S14, garda r2 83589c26 (versiunea 1.0.0), avconferenced 0761d373; libhao L10, K1n, r5i și restul neschimbate
#   pas 0a usr/lib/hao/aot: exact cele 958 cache-uri din manifestul 791127ab (sha256 fiecare), root:wheel 644
#   pas 0b modelmanagerd rămâne dezactivat; pas 1 log stream viu 12 s (GG-ISS-071, regresie)
#   pas 2  (proprietar, telefonul soției) GG-ISS-076: cât întârzie apelul pe MacBook (înainte: FaceTime +10.7 s, mobil +15.0 s, comanda 24),
#          GG-ISS-034 în același apel FaceTime video (conectare, imagine, sunet) și apelul MacBook → telefon; jurnalul gărzii r2
#   pas 2b refuzurile sandbox de la pornire: FaceTime și Telefon nu mai trebuie refuzate pe /private/var/db/hao; 0 refuzuri pe /usr/lib/hao
#   pas 3  rapoarte de crash și colectarea
# Revenire: GG-S14-Instalare.command --revenire (discul la iMac). Linia finală: GG_S14_DUPA=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S14-$S.txt"; PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
TXJ="$G/GG-SNAPSHOT-S14/GG-S14-tranzactie.json"; CU=72c64d87de8e31d1a1af5ac8a8a381b8
MF="$R/build/GG-S14-AOT-manifest-791127ab.txt"; MSHA=791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12; ON=958
FT0=10.7; MB0=15.0   # întârzierea înainte de S14 (comanda 24, 13.12 05:33 și 05:35): FaceTime, mobil cu Telefon închisă
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s14dupa-%C"
PASS=0; FAIL=0; NV=0; VFT="?"; VMB="?"; VAOT="?"; VREF="?"; C1="?"; C2="?"; C3="?"; NI=0; NR=0; NO=0; NK=0; NN=0; NF=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
# comenzile la distanță trec prin zsh-ul MacBook-ului: acolo „log” e comandă internă, deci mereu /usr/bin/log
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rs(){ local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s -- $*" 2>/dev/null; }   # scriptul vine pe stdin (heredoc)
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
ask(){ local a; sleep 0.5; printf '\n>>> %s [d = da / n = nu / ? = n-am verificat]: ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$a"; }
enter(){ sleep 0.5; printf '\n>>> %s\n    Apasă Enter când ai terminat. ' "$1" > /dev/tty; read -r _ < /dev/tty; }
acum(){ perl -MTime::HiRes=time -e 'printf "%.3f", time'; }
apasa(){ local a; sleep 0.3; printf '\n>>> %s ' "$1" > /dev/tty; read -r a < /dev/tty; echo "$(acum) ${a:-}"; }
decalaj(){ local t0 m t1; t0=$(acum); m=$(r 10 "perl -MTime::HiRes=time -e 'printf \"%.3f\", time'" < /dev/null); t1=$(acum)
  perl -e 'printf "%.3f", $ARGV[1] - ($ARGV[0] + $ARGV[2]) / 2' "$t0" "${m:-0}" "$t1"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S14_DUPA r1 start $(date '+%F %T')"
DP=$(pgrep -f 'GG-S1[1-4]-(Restart|Instalare|Pregatire)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS0(68|76)-[A-Za-z0-9]+\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
gg_mb_gaseste "$T" || { echo "GG_S14_DUPA_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
DG="$R/rapoarte/S14-diag-$S"; mkdir -p "$DG"

echo "=== pas 0: ce a pornit"
BOOT=$(r 20 'sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p"' < /dev/null); BS=$(date -r "${BOOT:-0}" '+%F %T')
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
echo "pornit: $BS; snapshot $SNAP"
WANT=$(jv "$TXJ" snapshot_nou)
if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S14 nu e înregistrat ($TXJ)"
elif [ "$SNAP" = "$WANT" ]; then ok "pornit din snapshotul nou S14 ${WANT:0:8}"; else ko "pornit din ${SNAP:-?}, nu din ${WANT:0:8}"; fi
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8" < /dev/null; }
eq(){ local v; v=$(h "$1"); [ "$v" = "$2" ] && ok "$3 ($2)" || ko "$1: ${v:-lipsă} (așteptat $3 $2)"; }
eq /usr/lib/hao/libGGAVCGuard.dylib 83589c26 "garda AVC r2 instalată (versiunea 1.0.0)"
eq /usr/libexec/avconferenced 0761d373 "avconferenced cu LC_LOAD_DYLIB al gărzii (din S13, neschimbat)"
eq /usr/lib/hao/libhao.dylib 752866dd "libhao L10 neschimbat"
eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n neschimbat"
eq /usr/lib/hao/libhao_identity.dylib 68cacc08 "identitatea r5i neschimbată"
eq /usr/lib/hao/libGGMetalABIIngress.dylib c79544cf "ingress neschimbat"
eq /usr/lib/hao/libGGX86ObjCGap.dylib e047a436 "OBJC-GAP r1 neschimbat"
eq /usr/libexec/symptomsd 6acdb231 "symptomsd neschimbat"
eq /usr/libexec/hao d838eee0 "lansatorul neschimbat"
[ "$(r 20 'readlink /usr/lib/hao/libGGGap.dylib' < /dev/null)" = libGGX86ObjCGap.dylib ] && ok "legătura libGGGap -> libGGX86ObjCGap.dylib" || ko "legătura libGGGap: $(r 20 'ls -l /usr/lib/hao/libGGGap.dylib 2>&1' < /dev/null)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null' < /dev/null)" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"' < /dev/null)
if [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex montat"; elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = 72C64D87 (S4, neatins)"; else ko "cache-ul Cryptex montat ${MU:0:8} ≠ 72C64D87"; fi
for p in WindowServer loginwindow; do [ -n "$(r 20 "pgrep -x $p" < /dev/null)" ] && ok "$p rulează" || ko "$p nu rulează"; done
OFF=$(r 20 'defaults read com.apple.conference GGAVCGroupGuardOff 2>/dev/null' < /dev/null)
[ -z "$OFF" ] || [ "$OFF" = 0 ] && ok "comutatorul gărzii nu e pus (GGAVCGroupGuardOff absent)" || ko "comutatorul gărzii e pus (GGAVCGroupGuardOff=$OFF): garda e oprită"

echo "=== pas 0a: usr/lib/hao/aot = cele $ON cache-uri din manifest (~2 min pentru sha256)"
if [ -f "$MF" ] && [ "$(shasum -a 256 "$MF" | cut -d' ' -f1)" = "$MSHA" ]; then
  rb 900 '
D=/usr/lib/hao/aot
ls -ld "$D" 2>&1 | sed "s/^/DIR /"
echo "N $(ls -A "$D" 2>/dev/null | wc -l | tr -d " ")"
cd "$D" 2>/dev/null || exit 0
for f in *.aot; do [ -f "$f" ] || continue; echo "F $f $(stat -f "%u:%g %Lp %z" "$f") $(shasum -a 256 "$f" | cut -d" " -f1)"; done
echo SFARSIT
' < /dev/null > "$DG/aot-sistem.txt"
  "$PY" -I - "$DG/aot-sistem.txt" "$MF" > "$DG/aot-analiza.txt" 2>&1 <<'PYEOF'
import sys
inv, mf = sys.argv[1], sys.argv[2]
want = {}
for l in open(mf):
    if l.startswith('#') or not l.strip(): continue
    sha, size, name = l.split(); want[name] = (sha, int(size))
L = open(inv, errors='replace').read().split('\n')
have = {}; bad = []
for l in L:
    if not l.startswith('F '): continue
    p = l.split()
    if len(p) != 6: bad.append(l[:100]); continue
    name, own, mode, size, sha = p[1], p[2], p[3], int(p[4]), p[5]
    have[name] = (sha, size)
    if own != '0:0' or mode != '644': bad.append(f'{name} {own} {mode}')
n = next((l[2:] for l in L if l.startswith('N ')), '?')
lips = sorted(set(want) - set(have)); plus = sorted(set(have) - set(want)); dif = sorted(k for k in set(want) & set(have) if want[k] != have[k])
print(f'SFARSIT {1 if "SFARSIT" in L else 0}')
print(f'DIR {next((l[4:] for l in L if l.startswith("DIR ")), "?")}')
print(f'N {n}'); print(f'AOT {len(have)}'); print(f'LIPSA {len(lips)}'); print(f'PLUS {len(plus)}'); print(f'DIFERIT {len(dif)}'); print(f'ATRIBUTE {len(bad)}')
for x in (lips[:3] + plus[:3] + dif[:3] + bad[:3]): print(f'EX {x}')
PYEOF
  av(){ sed -n "s/^$1 //p" "$DG/aot-analiza.txt" | head -1; }
  grep '^EX ' "$DG/aot-analiza.txt" | sed 's/^EX /    /'
  if [ "$(av SFARSIT)" = 1 ] && [ "$(av N)" = "$ON" ] && [ "$(av AOT)" = "$ON" ] && [ "$(av LIPSA)" = 0 ] && [ "$(av PLUS)" = 0 ] && [ "$(av DIFERIT)" = 0 ] && [ "$(av ATRIBUTE)" = 0 ]; then
    ok "usr/lib/hao/aot: exact cele $ON cache-uri din manifestul ${MSHA:0:8} (sha256 fiecare), root:wheel 644"; VAOT="$ON cache-uri = manifestul ${MSHA:0:8}"
  else ko "usr/lib/hao/aot diferă de manifest: $(av N) intrări, lipsă $(av LIPSA), în plus $(av PLUS), diferite $(av DIFERIT), atribute $(av ATRIBUTE)"; VAOT="diferit de manifest"; fi
  case "$(av DIR)" in drwxr-xr-x*root*wheel*) ok "dosarul usr/lib/hao/aot: root:wheel 755";; *) ko "dosarul usr/lib/hao/aot: $(av DIR)";; esac
else ko "manifestul fixat $MF lipsește sau diferă (așteptat ${MSHA:0:8}): cache-urile din usr/lib/hao/aot nu pot fi verificate"; VAOT="neverificat (manifest lipsă)"; fi

echo "=== pas 0b: modelmanagerd rămâne dezactivat (din S10; doar citire)"
DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\"com.apple.modelmanagerd\"' | tr -s ' \t' ' '" < /dev/null)
case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
[ -z "$(r 20 'pgrep -x modelmanagerd' < /dev/null)" ] && ok "modelmanagerd nu rulează" || ko "modelmanagerd rulează"

echo "=== pas 1: GG-ISS-071 (regresie) — log stream trebuie să rămână viu 12 s"
LS=$(r 40 "t0=\$(date +%s); perl -e 'alarm 12; exec qw(/usr/bin/log stream --style compact)' > /tmp/gg-s14-ls.txt 2>&1; rc=\$?; t1=\$(date +%s); echo \"rc=\$rc dur=\$((t1-t0)) linii=\$(wc -l < /tmp/gg-s14-ls.txt | tr -d ' ')\"; rm -f /tmp/gg-s14-ls.txt" < /dev/null)
LRC=$(printf '%s' "$LS" | sed -n 's/.*rc=\([0-9]*\).*/\1/p'); LDU=$(printf '%s' "$LS" | sed -n 's/.*dur=\([0-9]*\).*/\1/p'); LLN=$(printf '%s' "$LS" | sed -n 's/.*linii=\([0-9]*\).*/\1/p')
if [ "${LRC:-x}" = 142 ] && [ "${LDU:-0}" -ge 11 ] && [ "${LLN:-0}" -gt 0 ]; then ok "log stream viu 12 s ($LLN linii; oprit de ceas, nu de o eroare)"
else ko "log stream: ${LS:-fără răspuns} (așteptat rc=142 după 12 s, cu linii)"; fi

echo "=== pas 2: GG-ISS-076 (întârzierea apelului) și GG-ISS-034 (FaceTime video cu garda r2), cu telefonul soției"
r 20 "touch -t \$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s14-tb" < /dev/null >/dev/null
aplicatii(){ r 20 'for a in Phone FaceTime; do pkill -x "$a" 2>/dev/null; done; sleep 2; for a in Phone FaceTime; do pgrep -x "$a" >/dev/null && echo "$a încă pornit"; done; true' < /dev/null; }
jurnal_apel(){ rs 300 "'$1' '$2'" <<'RS'
/usr/bin/log show --start "$1" --end "$2" --info --style compact --predicate 'process == "apsd" OR process == "identityservicesd" OR process == "callservicesd" OR process == "FaceTime" OR process == "Phone" OR process BEGINSWITH "FaceTimeNotification" OR process == "NotificationCenter" OR process == "usernoted" OR process == "avconferenced" OR (process == "runningboardd" AND (eventMessage CONTAINS[c] "mobilephone" OR eventMessage CONTAINS[c] "com.apple.FaceTime" OR eventMessage CONTAINS "Now tracking process")) OR (eventMessage CONTAINS "deny" AND eventMessage CONTAINS "/hao/")' 2>/dev/null | grep -a -E '^[0-9]{4}-' | head -c 40000000
RS
}
# cronologia unei probe, în secunde față de momentul în care a început să sune iPhone-ul (Enter-ul lui proprietar)
cronologie(){ "$PY" -I - "$@" <<'PYEOF'
import re, sys, time
f, t_ring, t_seen, off = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4])
M = [("apsd: mesaj push primit", r" apsd\[.*(?i:received|incoming).*(?i:message|push|notification)"),
     ("callservicesd: invitație primită", r" callservicesd\[.*(Received incoming invitation|Handle incoming IncomingCall|Invite received)"),
     ("MacBook ales să sune", r"bestIsMe: 1"),
     ("aplicația Telefon scrie în jurnal", r" Phone\["), ("aplicația FaceTime scrie în jurnal", r" FaceTime\["),
     ("NotificationCenter scrie în jurnal", r" NotificationCenter\["),
     ("răspuns/închidere pe MacBook", r"Asked to perform"), ("apel închis", r"Handle incoming CallDisconnected"),
     ("FaceTime: negocierea grupurilor a eșuat (GG-ISS-034)", r"Failed to negotiate stream groups"),
     ("refuz sandbox pe /private/var/db/hao", r"deny\(\d+\) \S+ /private/var/db/hao/"), ("refuz sandbox pe /usr/lib/hao", r"deny\(\d+\) \S+ /usr/lib/hao/")]
trk = re.compile(r"Now tracking process: \[(?:app|xpcservice|extension)<([^>(\[]+)")
keep = re.compile(r"(?i)facetime|mobilephone|notification|phone")
seen, ev = set(), []
for line in open(f, encoding="utf-8", errors="replace"):
    m = re.match(r"(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)(\.\d+)?", line)
    if not m: continue
    t = time.mktime(time.strptime(m.group(1), "%Y-%m-%d %H:%M:%S")) + float(m.group(2) or 0) - off
    if t < t_ring - 20: continue
    for lbl, rx in M:
        if lbl not in seen and re.search(rx, line):
            seen.add(lbl); ev.append((t, lbl))
    k = trk.search(line)
    if k and keep.search(k.group(1)) and ("pornit " + k.group(1)) not in seen:
        seen.add("pornit " + k.group(1)); ev.append((t, "pornit de runningboard: " + k.group(1)))
ev.append((t_ring, "proprietar: a început să sune iPhone-ul"))
if t_seen > 0: ev.append((t_seen, "proprietar: apelul a apărut pe MacBook"))
for t, lbl in sorted(ev):
    print("    %s  %+6.1f s  %s" % (time.strftime("%H:%M:%S", time.localtime(t)), t - t_ring, lbl))
inv = [t for t, l in ev if l.startswith("callservicesd")]
print("  REZUMAT: invitația la MacBook %s; pe ecran (proprietar) %s" % (
    ("%+.1f s" % (inv[0] - t_ring)) if inv else "nu a fost găsită în jurnal", ("%+.1f s" % (t_seen - t_ring)) if t_seen > 0 else "nu a apărut"))
print("  ECRAN %s" % (("%.1f" % (t_seen - t_ring)) if t_seen > 0 else "-"))
PYEOF
}
proba(){ # $1 nume, $2 indicații de apel, $3 ce face proprietar după
  local nume=$1 F="$DG/proba-$1.txt" T0 OFF AR AS TR TS
  echo "  --- proba $nume"; aplicatii | sed 's/^/    /'
  OFF=$(decalaj); T0=$(r 10 'date "+%Y-%m-%d %H:%M:%S"' < /dev/null)
  AR=$(apasa "PROBA $nume: $2 Apasă Enter în clipa în care începe să sune iPhone-ul tău.")
  AS=$(apasa "Apasă Enter în clipa în care apare apelul pe MacBook (dacă în 40 de secunde nu apare, scrie n și apasă Enter).")
  TR=${AR%% *}; TS=${AS%% *}; case "$AS" in *" n"|*" N") TS=0;; esac
  enter "$3"
  sleep 3; jurnal_apel "$T0" "$(r 10 'date "+%Y-%m-%d %H:%M:%S"' < /dev/null)" > "$F" < /dev/null
  echo "    jurnal: $(grep -a -c . "$F") linii; decalaj ceas MacBook−iMac ${OFF} s"
  cronologie "$F" "$TR" "$TS" "${OFF:-0}" | tee "$DG/proba-$nume.cronologie.txt"
}
P1=$(r 10 'date "+%F %T"' < /dev/null)
proba FaceTime "Pe MacBook FaceTime și Telefon sunt închise acum. De pe telefonul soției sună FaceTime VIDEO pe ADRESA TA DE E-MAIL." \
  "Răspunde pe MacBook și lasă apelul 20–30 de secunde (privește imaginea, vorbiți), apoi închide."
a=$(ask "Apelul FaceTime video s-a conectat pe MacBook (a încetat să sune) și ai văzut imaginea de pe telefonul soției?")
case "$a" in d*) ok "GG-ISS-034: FaceTime video telefon → MacBook se conectează, cu imaginea telefonului pe MacBook (proprietar)"; C1=da;; n*) ko "GG-ISS-034: FaceTime video telefon → MacBook nu se conectează sau fără imagine (proprietar)"; C1=nu;; *) nv "GG-ISS-034: FaceTime telefon → MacBook"; C1=?;; esac
a=$(ask "În același apel: soția te-a văzut și v-ați auzit în ambele sensuri?")
case "$a" in d*) ok "camera și microfonul MacBook-ului merg în apel (proprietar)";; n*) ko "în apel lipsește imaginea MacBook-ului sau sunetul (proprietar)";; *) nv "imaginea și sunetul MacBook-ului în apel";; esac
proba mobil "Pe MacBook aplicația Telefon e închisă acum. De pe telefonul soției sună NORMAL (nu FaceTime) pe numărul tău." \
  "Răspunde pe MacBook, spune câteva cuvinte, apoi închide."
a=$(ask "Apelul de mobil: ai putut răspunde pe MacBook și v-ați auzit amândoi?")
case "$a" in d*) ok "apelul de mobil prin MacBook merge, cu sunet în ambele sensuri (proprietar)"; C3=da;; n*) ko "apelul de mobil prin MacBook nu merge sau fără sunet (proprietar)"; C3=nu;; *) nv "apelul de mobil prin MacBook"; C3=?;; esac
a=$(ask "Acum, de pe MacBook, sună prin FaceTime VIDEO telefonul soției. Se conectează, cu imagine și sunet în ambele sensuri?")
case "$a" in d*) ok "GG-ISS-034: FaceTime video MacBook → telefon se conectează, cu imagine și sunet (proprietar)"; C2=da;; n*) ko "GG-ISS-034: FaceTime video MacBook → telefon nu se conectează sau e incomplet (proprietar)"; C2=nu;; *) nv "GG-ISS-034: FaceTime MacBook → telefon"; C2=?;; esac
sec(){ sed -n 's/^  ECRAN //p' "$DG/proba-$1.cronologie.txt" 2>/dev/null | head -1; }
rz(){ sed -n 's/^  REZUMAT: //p' "$DG/proba-$1.cronologie.txt" 2>/dev/null | head -1; }
EF=$(sec FaceTime); EM=$(sec mobil); VFT="$(rz FaceTime) (înainte +$FT0 s)"; VMB="$(rz mobil) (înainte +$MB0 s)"
mai(){ perl -e 'exit(($ARGV[0] ne "-" && $ARGV[0] ne "" && $ARGV[0] < $ARGV[1]) ? 0 : 1)' "${1:--}" "$2"; }
dif(){ perl -e 'printf "%.1f", $ARGV[1] - $ARGV[0]' "$1" "$2"; }
if mai "$EF" "$FT0"; then ok "GG-ISS-076: apelul FaceTime apare pe MacBook la +$EF s (înainte +$FT0 s; cu $(dif "$EF" "$FT0") s mai repede)"
else ko "GG-ISS-076: apelul FaceTime apare pe MacBook la ${EF:--} s (înainte +$FT0 s): nu e mai repede"; fi
if mai "$EM" "$MB0"; then ok "GG-ISS-076: apelul de mobil apare pe MacBook la +$EM s (înainte +$MB0 s; cu $(dif "$EM" "$MB0") s mai repede)"
else ko "GG-ISS-076: apelul de mobil apare pe MacBook la ${EM:--} s (înainte +$MB0 s): nu e mai repede"; fi
sleep 3
gj(){ rs 120 "'$1'" <<'RS'
/usr/bin/log show --start "$1" --info --style compact --predicate 'subsystem == "ro.goldengate.hao" AND category == "avc-groupguard"' 2>/dev/null | grep -a 'GG_AVC_GUARD' | head -2000
RS
}
gj "$BS" > "$DG/garda-de-la-pornire.txt" < /dev/null
NI=$(grep -a 'avconferenced' "$DG/garda-de-la-pornire.txt" | grep -a -c 'GG_AVC_GUARD INSTALLED r2'); NR=$(grep -a -c 'GG_AVC_GUARD REFUSED' "$DG/garda-de-la-pornire.txt")
grep -a -E 'INSTALLED|REFUSED' "$DG/garda-de-la-pornire.txt" | tail -3 | cut -c1-220 | sed 's/^/    /'
gj "$P1" > "$DG/garda-apeluri.txt" < /dev/null
NO=$(grep -a -c 'GG_AVC_GUARD OMIT' "$DG/garda-apeluri.txt"); NK=$(grep -a -c 'GG_AVC_GUARD RESULT OK' "$DG/garda-apeluri.txt")
NN=$(grep -a -c -E 'GG_AVC_GUARD (NATIVE|KEEP)' "$DG/garda-apeluri.txt")
grep -a -o -E 'OMIT grupul video [A-Za-z0-9]{4}' "$DG/garda-apeluri.txt" | sort | uniq -c | sed 's/^/    /'
NF=$(cat "$DG"/proba-*.txt 2>/dev/null | grep -a -c 'Failed to negotiate stream groups')
[ "${NI:-0}" -ge 1 ] && ok "garda r2 instalată în avconferenced (${NI}× INSTALLED r2 de la pornire)" || ko "garda r2 nu apare instalată în avconferenced (0× INSTALLED r2; vezi $DG/garda-de-la-pornire.txt)"
[ "${NR:-0}" = 0 ] && ok "garda: 0 refuzuri (conversia Apple găsită)" || ko "garda: ${NR}× REFUSED (comportament nativ)"
inf "garda în apeluri: OMIT $NO, RESULT OK $NK, nativ/păstrat $NN; „Failed to negotiate stream groups” în probe: $NF"

echo "=== pas 2b: refuzurile sandbox pe cache-urile HAO, de la pornire"
r 170 "/usr/bin/log show --start '$BS' --predicate 'eventMessage CONTAINS \"deny\" AND eventMessage CONTAINS \"/hao/\"' --style compact" < /dev/null > "$DG/refuz-hao.txt"
"$PY" -I - "$DG/refuz-hao.txt" > "$DG/refuz-analiza.txt" 2>&1 <<'PYEOF'
import re, sys, collections
den = re.compile(r'Sandbox: ([^(]+)\((\d+)\) deny\(\d+\) \S+ (/\S+)')
d = collections.Counter(); u = collections.Counter()
for l in open(sys.argv[1], errors='replace'):
    m = den.search(l)
    if not m: continue
    if m.group(3).startswith('/private/var/db/hao/'): d[m.group(1)] += 1
    elif m.group(3).startswith('/usr/lib/hao/'): u[m.group(1)] += 1
print(f'DATA {sum(d.values())}'); print(f'USRLIB {sum(u.values())}')
print(f'FTPH {d.get("FaceTime", 0) + d.get("Phone", 0)}')
print('DATAP ' + ('; '.join(f'{p}({n})' for p, n in d.most_common(15)) or 'niciunul'))
print('USRLIBP ' + ('; '.join(f'{p}({n})' for p, n in u.most_common(15)) or 'niciunul'))
PYEOF
rv(){ sed -n "s/^$1 //p" "$DG/refuz-analiza.txt" | head -1; }
inf "refuzuri pe /private/var/db/hao de la pornire: $(rv DATA) ($(rv DATAP)); înainte de S14, în 3 h: Mail, Music, TV, Contacts, FaceTime, Telefon"
[ "$(rv FTPH)" = 0 ] && ok "FaceTime și Telefon nu mai sunt refuzate pe /private/var/db/hao (iau cache-ul din /usr/lib/hao/aot)" || ko "FaceTime/Telefon încă refuzate pe /private/var/db/hao: $(rv FTPH)× (vezi $DG/refuz-hao.txt)"
[ "$(rv USRLIB)" = 0 ] && ok "0 refuzuri sandbox pe /usr/lib/hao (citit de toate procesele)" || ko "$(rv USRLIB) refuzuri pe /usr/lib/hao: $(rv USRLIBP)"
VREF="Data $(rv DATA) ($(rv DATAP)); FaceTime+Telefon $(rv FTPH); /usr/lib/hao $(rv USRLIB)"

echo "=== pas 3: rapoarte de crash și colectarea"
LR=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s14-tb 2>/dev/null" < /dev/null)
echo "  rapoarte de la pornire: $(printf '%s\n' "$LR" | grep -c ips)"; printf '%s\n' "$LR" | grep ips | sed 's#.*/#    #' | head -25
for p in avconferenced FaceTime Phone callservicesd identityservicesd imagent NotificationCenter usernoted coreaudiod WindowServer loginwindow Dock ControlCenter sharingd symptomsd; do
  k=$(printf '%s\n' "$LR" | grep -c "/$p[-_.]"); [ "$k" = 0 ] && ok "$p: 0 căderi de la pornire" || ko "$p: $k căderi de la pornire"
done
for f in $(printf '%s\n' "$LR" | grep -E '/(avconferenced|FaceTime|Phone|callservicesd|NotificationCenter)[-_.][^/]*\.ips$' | head -8); do "${SCP[@]}" "$T:$f" "$DG/" 2>/dev/null; done
for f in "$DG"/*; do echo "  $(basename "$f"): $(wc -l < "$f" | tr -d ' ') linii"; done
inf "colectarea: $DG"
r 20 'rm -f /tmp/gg-s14-tb' < /dev/null >/dev/null
"${SSH[@]}" -O exit >/dev/null 2>&1
V=$([ "$FAIL" = 0 ] && echo PASS || echo FAIL)
echo "=== rezumat S14: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
echo "GG_S14_ISS076: FaceTime $VFT; mobil $VMB"
echo "GG_S14_REFUZURI: $VREF"
echo "GG_S14_ISS034: FaceTime telefon→MacBook $C1, MacBook→telefon $C2, mobil cu sunet $C3; garda INSTALLED r2 $NI, REFUSED $NR, OMIT $NO, RESULT OK $NK, nativ $NN; Failed to negotiate $NF"
echo "GG_S14_AOT: $VAOT"
echo "GG_S14_DUPA=$V  (snapshot ${SNAP:0:8}; garda 83589c26; avconferenced 0761d373; libhao L10 752866dd; usr/lib/hao/aot $ON cache-uri)"
echo "GG_S14_DUPA_END $(date '+%F %T')"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
sleep 1; [ "$V" = PASS ]
