#!/bin/bash
# GG-XCODE-Locations-Comutare r1 (15.12.2026 22:00) — alege Xcode 27.2 ca unelte de linie de comandă, cu metoda Apple: sudo xcode-select -s /Applications/Xcode.app
#   (exact ce face butonul din Xcode → Settings → Locations; butonul e respins sub HAO, GG-ISS-082: serviciul root XcodeSelectXPCService
#   respinge clientul Xcode, eroarea -67050, pentru că felia x86_64 adăugată pentru HAO nu poartă semnătura Apple).
# Pași:
#   A verificare înainte, fără schimbări: aceleași verificări de unelte cu Command Line Tools (activ) și cu Xcode (DEVELOPER_DIR doar pentru comandă);
#     dacă Xcode nu trece verificarea, mă opresc fără să schimb nimic
#   B parola MacBook-ului pentru sudo (se citește ascunsă, merge doar prin stdin), apoi xcode-select -s
#   C aceleași verificări cu Xcode ales; dacă o unealtă care mergea înainte nu mai merge, revin automat la Command Line Tools
# Anulare: bash ~/Desktop/Golden/GG-ETAPA2/xcode-normal/GG-XCODE-Locations-Comutare.command --anulare (revine la /Library/Developer/CommandLineTools)
# Nu atinge macOS, OCLP, PSP, EFI sau HAO. Schimbă doar legătura /var/db/xcode_select_link, ca butonul din Xcode.
# Linia finală: GG_XCODE_COMUTARE=PASS / FAIL / ANULAT. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Xcode-Locations-Comutare-<ora>.txt
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"
MOD=comutare; [ "${1:-}" = --anulare ] && { MOD=anulare; shift; }; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Xcode-Locations-Comutare-$S.txt"; D="$R/rapoarte/Xcode-Locations-Comutare-$S"; mkdir -p "$D"
DP=$(pgrep -f 'GG-S1[0-9]-[A-Za-z]+\.command|GG-SPM-R[0-9]\.command|GG-CFID-[A-Za-z0-9-]+\.command|GG-K1[a-z]-[A-Za-z]+\.command|GG-L1[0-9]-[A-Za-z0-9]+\.command|GG-Xcode-Mutare|GG-XCODE-NORMAL-[A-Za-z]+\.command|GG-XCODE-Locations-(Diag|Proba)' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă comandă GG rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-xc-%C"; XA=/Applications/Xcode.app; XD="$XA/Contents/Developer"; CLT=/Library/Developer/CommandLineTools
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
NP=0; NF=0
ok(){ NP=$((NP+1)); echo "PASS  $*"; }
ko(){ NF=$((NF+1)); echo "FAIL  $*"; }
fin(){ echo "Raport: $OUT"; echo "GG_XC_END $(date '+%F %T')"; echo "Spune-mi „gata comutare”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
echo "GG-XCODE-Locations-Comutare r1 ($MOD) start $(date '+%F %T') (≈3–5 min)"
gg_mb_gaseste "$T" || { echo "GG_XC_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
echo "-- parola MacBook pentru SSH, dacă o cere (o singură dată)"
r 300 'echo GG_SSH_OK' < /dev/null | grep -q GG_SSH_OK || { echo "STOP: SSH la MacBook nu a mers"; fin; exit 1; }

# Verificările de unelte: aceleași înainte și după; fiecare linie „@@CK nume rc ieșire”.
read -r -d '' CHK <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
W=$(mktemp -d /tmp/gg-xc.XXXXXX) || exit 1
printf '#include <stdio.h>\nint main(void){puts("GG_HELLO_OK");return 0;}\n' > "$W/h.c"
ck(){ n=$1; shift; o=$(t 120 "$@" 2>&1); c=$?; echo "@@CK $n $c $(printf '%s' "$o" | grep -v GG_KEPLER_AIR | tail -2 | tr '\n' ' ' | cut -c1-200)"; }
echo "@@SEL $(xcode-select -p 2>&1) DEVELOPER_DIR=${DEVELOPER_DIR:-nesetat}"
ck xcrun_clang xcrun --find clang
ck xcrun_sdk xcrun --show-sdk-path
ck xcrun_swift xcrun --find swift
ck clang_version /usr/bin/clang --version
ck clang_build /usr/bin/clang -arch x86_64 -o "$W/h" "$W/h.c"
ck hello_run "$W/h"
ck git_version /usr/bin/git --version
ck make_version /usr/bin/make --version
ck swift_version /usr/bin/swift --version
ck xcodebuild_version /usr/bin/xcodebuild -version
rm -f "$W/h" "$W/h.c"; rmdir "$W"
echo "@@CHK_END"
EOF
rck(){ rb 900 "$( [ -n "$1" ] && printf 'export DEVELOPER_DIR=%s\n' "$1"; printf '%s\n' "$CHK")" < /dev/null; }
arata(){ grep -E '^@@(SEL|CK)' "$1" | sed 's/^@@//'; }
rc_of(){ awk -v n="$2" '$1=="@@CK" && $2==n {print $3}' "$1"; }
NUME="xcrun_clang xcrun_sdk xcrun_swift clang_version clang_build hello_run git_version make_version swift_version xcodebuild_version"
VITALE="xcrun_clang xcrun_sdk clang_build hello_run"

sudo_cere(){ # $1 = comanda root (fără sudo); folosește PW citit o singură dată
  printf '%s\n' "$PW" | perl -e 'alarm 120; exec @ARGV' "${SSH[@]}" "sudo -S -p '' $1" > "$D/sudo.txt" 2>&1; }
PW=""
citeste_pw(){ sok=0
  for n in 1 2 3; do
    printf '%s' "  >>> Parola MacBook-ului pentru sudo (nu se afișează) + Enter: " > /dev/tty
    IFS= read -r -s PW < /dev/tty; echo > /dev/tty
    if printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > "$D/sudo.txt" 2>&1; then sok=1; echo "  sudo: parola acceptată"; break; fi
    echo "  sudo a refuzat (încercarea $n): $(tr -d '\r' < "$D/sudo.txt" | head -2 | tr '\n' ' ')"
  done; [ $sok = 1 ]; }

if [ "$MOD" = anulare ]; then
  echo "=== ANULARE: revin la Command Line Tools"
  citeste_pw || { ko "sudo nu a acceptat parola de 3 ori; nimic schimbat"; PW=""; echo "GG_XCODE_COMUTARE=FAIL"; fin; exit 1; }
  sudo_cere "/usr/bin/xcode-select -s $CLT"; echo "  xcode-select -s: rc=$? $(tr -d '\r' < "$D/sudo.txt" | head -2 | tr '\n' ' ')"; PW=""; unset PW
  SEL=$(r 30 'xcode-select -p' < /dev/null); [ "$SEL" = "$CLT" ] && ok "xcode-select -p = $SEL" || ko "xcode-select -p = $SEL"
  rck "" > "$D/dupa-anulare.txt"; arata "$D/dupa-anulare.txt"
  [ "$NF" = 0 ] && echo "GG_XCODE_COMUTARE=ANULAT" || echo "GG_XCODE_COMUTARE=FAIL"
  fin; exit 0
fi

echo "=== A: verificare înainte (fără schimbări)"
rck "" > "$D/inainte-clt.txt"; arata "$D/inainte-clt.txt"
grep -q '^@@CHK_END' "$D/inainte-clt.txt" || { ko "verificarea cu Command Line Tools nu s-a terminat"; echo "GG_XCODE_COMUTARE=FAIL"; fin; exit 1; }
SEL0=$(awk '$1=="@@SEL"{print $2}' "$D/inainte-clt.txt")
if [ "$SEL0" = "$XD" ]; then ok "Xcode este deja ales ($SEL0); nimic de schimbat"; echo "GG_XCODE_COMUTARE=PASS"; fin; exit 0; fi
[ "$SEL0" = "$CLT" ] && ok "selecția de acum: $SEL0" || ko "selecția de acum neașteptată: $SEL0"
echo "-- aceleași verificări cu Xcode, doar pentru comandă (DEVELOPER_DIR)"
rck "$XD" > "$D/inainte-xcode.txt"; arata "$D/inainte-xcode.txt"
for n in $NUME; do
  a=$(rc_of "$D/inainte-clt.txt" $n); b=$(rc_of "$D/inainte-xcode.txt" $n)
  if [ "$b" = 0 ]; then ok "cu Xcode merge: $n"
  elif [ "$a" = 0 ]; then ko "cu Xcode NU merge (dar merge acum cu Command Line Tools): $n (rc $b)"
  else echo "INFO  $n nu merge nici acum, nici cu Xcode (rc $a / $b): nu e regresie"; fi
done
for n in $VITALE; do [ "$(rc_of "$D/inainte-clt.txt" $n)" = 0 ] || echo "INFO  atenție: $n nu merge nici acum cu Command Line Tools"; done
if [ "$NF" != 0 ]; then echo "STOP: Xcode nu trece verificarea înainte; nimic schimbat"; echo "GG_XCODE_COMUTARE=FAIL"; fin; exit 1; fi

echo "=== B: comutarea (sudo xcode-select -s $XA)"
citeste_pw || { ko "sudo nu a acceptat parola de 3 ori; nimic schimbat"; PW=""; echo "GG_XCODE_COMUTARE=FAIL"; fin; exit 1; }
sudo_cere "/usr/bin/xcode-select -s $XA"; echo "  xcode-select -s: rc=$? $(tr -d '\r' < "$D/sudo.txt" | head -2 | tr '\n' ' ')"
SEL1=$(r 30 'xcode-select -p' < /dev/null); LNK=$(r 30 'readlink /var/db/xcode_select_link' < /dev/null)
[ "$SEL1" = "$XD" ] && ok "xcode-select -p = $SEL1 (legătura → $LNK)" || ko "xcode-select -p = $SEL1 (legătura → $LNK)"

echo "=== C: verificare după, cu Xcode ales"
rck "" > "$D/dupa-xcode.txt"; arata "$D/dupa-xcode.txt"
REG=""
for n in $NUME; do
  a=$(rc_of "$D/inainte-clt.txt" $n); b=$(rc_of "$D/dupa-xcode.txt" $n)
  if [ "$b" = 0 ]; then ok "$n merge cu Xcode ales"
  elif [ "$a" = 0 ]; then ko "$n mergea cu Command Line Tools și NU merge cu Xcode ales (rc $b)"; REG="$REG $n"
  else echo "INFO  $n nu merge nici înainte, nici acum (rc înainte $a, acum $b): nu e regresie"; fi
done
if [ -n "$REG" ] || [ "$SEL1" != "$XD" ]; then
  echo "=== REVENIRE AUTOMATĂ la Command Line Tools (regresie:${REG:- selecția nu s-a scris})"
  sudo_cere "/usr/bin/xcode-select -s $CLT"; echo "  xcode-select -s: rc=$? $(tr -d '\r' < "$D/sudo.txt" | head -2 | tr '\n' ' ')"
  SEL2=$(r 30 'xcode-select -p' < /dev/null); [ "$SEL2" = "$CLT" ] && echo "INFO  revenit: xcode-select -p = $SEL2" || ko "revenirea nu se verifică: $SEL2"
  PW=""; unset PW; echo "GG_XCODE_COMUTARE=FAIL"; fin; exit 1
fi
PW=""; unset PW
echo "-- Validarea prin folosire: deschide Xcode → Settings → Locations; la Command Line Tools trebuie să scrie Xcode 27.2 (27B52), cu calea /Applications/Xcode.app"
echo "REZUMAT: $NP PASS / $NF FAIL"
echo "GG_XCODE_COMUTARE=PASS"
fin
