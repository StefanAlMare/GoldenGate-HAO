#!/bin/bash
# GG-Jurnal-S2 r2 (10.12, GG-ISS-057 și GG-ISS-059; date pentru GG-ISS-032) — INSTALEAZĂ UN SINGUR FIȘIER, restul doar citire.
# Parola MacBook-ului se cere de două ori, ambele aici pe iMac: o dată pentru conexiune, o dată pentru sudo (instalarea fișierului). ~2–3 min.
#   r1 -> r2 (GG-ISS-059): sudo cu terminal pe conexiunea SSH comună (ControlMaster) se închide pe MacBook într-o secundă, fără mesaj
#      (de 4 ori: NVFLICKER-P5 07.12 19:41, R5B-Acceptare 08.12 19:31 și 19:35, Jurnal-S2 r1 10.12 00:13). Pe aceeași conexiune comună
#      sudo -S cu parola prin stdin a mers (NVFLICKER-P5/P5b/P5c 07.12). r2 folosește sudo -S: parola se citește aici, fără ecou, stă doar
#      în memoria scriptului și se trimite prin stdin; mesajul sudo, dacă apare, intră în raport.
#   1  jurnalul ilizibil (ISS-057): fișierul de șiruri al cache-ului S2 (537AE900…), făcut pe iMac de GG-DIAG-DSC-UUIDTEXT r1, se verifică
#      din nou față de familia S2 și se instalează în /private/var/db/uuidtext/dsc (root:wheel 0644). Martor diferențial: aceeași
#      fereastră de 2 minute din jurnal, citită înainte și după; liniile „<compose failure>” trebuie să dispară.
#      Revenire: sudo rm /private/var/db/uuidtext/dsc/537AE90031A6385B9CD193183515C194 (nimic altceva nu se schimbă).
#   2  ISS-032: octeții a două funcții oaspete din cache-ul arm64e (crearea clasei ObjC dinamice din CoreRE și inițializarea din
#      RealityFoundation), doar citire, pentru reparația HAO.
#   3  ISS-059: o comandă cu terminal pe conexiunea comună, FĂRĂ parolă (tty și sudo -n), ca să se vadă de ce cade sudo acolo.
# Pe MacBook se lucrează doar în ~/Developer/GG-JURNAL (șters la final). Rezultate: GG-ETAPA2/jurnal/s2-<ora>/.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; J="$D/jurnal"; S=$(date +%Y%m%d-%H%M%S); OUT="$J/s2-$S"; CP="/tmp/gg-jurnal-%C"
CU=537AE90031A6385B9CD193183515C194; DSC="$J/dsc/$CU"; TOOL="$J/gg_dsc_uuidtext.py"; FAM="$D/run-s2-20261209-204231/family/dyld_shared_cache_x86_64"
SYM="$D/usdz/gg_dsc_sym.py"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_JURNAL_S2 r2 start $(date '+%F %T')"
for f in "$DSC" "$TOOL" "$FAM" "$SYM"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$TOOL" f0ef7f7c; pin "$DSC" 375bccd4; pin "$SYM" 459023f0
echo "=== 1a: fișierul S2 pe iMac, verificat față de familia S2 (run-s2-20261209-204231)"
/usr/bin/python3 -I "$TOOL" verify "$FAM" "$DSC" 2>&1 | tail -3 | sed 's/^/  /' | tee "$OUT/verify.txt"
grep -q 'verify .*: PASS' "$OUT/verify.txt" || { echo "STOP: fișierul nu descrie cache-ul S2"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (prima parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy)."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-JURNAL"; mkdir -p "${HOME:?}/Developer/GG-JURNAL/in" "${HOME:?}/Developer/GG-JURNAL/keep/sym"' && \
"${SCP[@]}" "$DSC" "$SYM" "$TARGET:Developer/GG-JURNAL/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 600; exec @ARGV' "${SSH[@]}" 'bash -s' <<'PRE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-JURNAL"; K="$M/keep"; CU=537AE90031A6385B9CD193183515C194; DD=/private/var/db/uuidtext/dsc
echo "=== 1b: înainte (MacBook)"
MC=$(/usr/bin/python3 -I -c 'import ctypes; l=ctypes.CDLL(None); u=(ctypes.c_ubyte*16)(); l._dyld_get_shared_cache_uuid.restype=ctypes.c_bool; print(bytes(u).hex().upper() if l._dyld_get_shared_cache_uuid(u) else "")' 2>/dev/null)
echo "  cache-ul montat: ${MC:-NECUNOSCUT} | fișierul copiat: sha $(shasum -a 256 "$M/in/$CU" | cut -c1-8), $(stat -f %z "$M/in/$CU") B"
echo "  $DD: $(ls -ldO "$DD" | awk '{print $1, $3":"$4, $5}') | fișiere: $(ls "$DD" | tr '\n' ' ')"
if [ "$MC" != "$CU" ]; then echo "GG_PRE=STOP cache-ul montat nu e S2"; elif [ -e "$DD/$CU" ]; then echo "GG_PRE=EXISTA $(shasum -a 256 "$DD/$CU" | cut -c1-8)"; else echo "GG_PRE=OK"; fi
W0=$(date -v-3M '+%Y-%m-%d %H:%M:%S'); W1=$(date -v-1M '+%Y-%m-%d %H:%M:%S'); printf '%s\n%s\n' "$W0" "$W1" > "$M/fereastra"
log show --start "$W0" --end "$W1" --style compact --info 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$K/jurnal-inainte.txt"
echo "  fereastra $W0 – $W1: $(grep -c . "$K/jurnal-inainte.txt") linii, ilizibile (compose failure) $(grep -c 'compose failure' "$K/jurnal-inainte.txt")"
echo "=== 2: octeții funcțiilor oaspete CoreRE/RealityFoundation (cache-ul arm64e, doar citire)"
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
if [ -n "$C" ]; then
  /usr/bin/python3 -I -c '
import sys
sys.path.insert(0, sys.argv[3])
import gg_dsc_sym as g
c = g.Cache(sys.argv[1]); out = sys.argv[2]; n = 0
for a, lo, size in ((0x281c0ef48, 0x100, 0x1000), (0x25b2d94a0, 0x100, 0x800)):
    try:
        open("%s/bytes-%x.bin" % (out, a - lo), "wb").write(c.read(a - lo, size)); n += 1
    except Exception as e:
        print("  %#x: %s" % (a, e))
print("  octeti: %d ferestre (0x281c0ef48: clasa dinamica CoreRE; 0x25b2d94a0: initializarea RealityFoundation)" % n)
' "$C" "$K/sym" "$M/in" 2> "$K/sym/python.err" | head -4
else echo "  cache-ul arm64e nu e lizibil"; fi
PRE
echo "=== 3: ISS-059 — o comandă cu terminal pe conexiunea comună, fără parolă (tty, sudo -n)"
ssh -t -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'echo "tty=$(tty) TERM=${TERM:-?}"; sudo -n -v; echo "sudo-n rc=$?"' < /dev/tty > "$OUT/tty-diag.txt" 2>&1
echo "  ssh rc=$? | $(tr -d '\r' < "$OUT/tty-diag.txt" | head -4 | tr '\n' '|')"
echo "=== 1c: instalarea (sudo -S pe MacBook, a doua parolă, citită aici)"
ST=$(perl -e 'alarm 300; exec @ARGV' "${SSH[@]}" 'CU=537AE90031A6385B9CD193183515C194; DD=/private/var/db/uuidtext/dsc; MC=$(/usr/bin/python3 -I -c "import ctypes; l=ctypes.CDLL(None); u=(ctypes.c_ubyte*16)(); l._dyld_get_shared_cache_uuid.restype=ctypes.c_bool; print(bytes(u).hex().upper() if l._dyld_get_shared_cache_uuid(u) else \"\")" 2>/dev/null); if [ "$MC" != "$CU" ]; then echo STOP-CACHE; elif [ -e "$DD/$CU" ]; then echo EXISTA; else echo OK; fi')
case "$ST" in
OK)
  PW=""; ok=0
  for n in 1 2 3; do
    printf '%s' "  >>> Parola MacBook-ului pentru sudo (nu se afișează) + Enter: " > /dev/tty
    IFS= read -r -s PW < /dev/tty; echo > /dev/tty
    if printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > "$OUT/sudo-v.err" 2>&1; then ok=1; echo "  sudo -S: parola acceptată"; break; fi
    echo "  sudo -S a refuzat (încercarea $n): $(tr -d '\r' < "$OUT/sudo-v.err" | head -3 | tr '\n' ' ')"
  done
  if [ $ok = 1 ]; then
    printf '%s\n' "$PW" | perl -e 'alarm 120; exec @ARGV' "${SSH[@]}" "sudo -S -p '' /usr/bin/install -m 0644 -o root -g wheel \"\$HOME/Developer/GG-JURNAL/in/$CU\" /private/var/db/uuidtext/dsc/$CU" > "$OUT/install.out" 2>&1
    rc=$?; echo "  instalarea: rc=$rc $(tr -d '\r' < "$OUT/install.out" | head -3 | tr '\n' ' ')"
  else echo "  STOP: sudo nu a acceptat parola de 3 ori; nu se instalează nimic"; fi
  PW=""; unset PW;;
EXISTA) echo "  fișierul există deja pe MacBook; nu se reinstalează";;
*) echo "  STOP: cache-ul montat nu e S2; nu se instalează nimic";;
esac
perl -e 'alarm 600; exec @ARGV' "${SSH[@]}" 'bash -s' <<'POST'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-JURNAL"; K="$M/keep"; CU=537AE90031A6385B9CD193183515C194; DD=/private/var/db/uuidtext/dsc
echo "=== 1d: după"
if [ -e "$DD/$CU" ]; then
  echo "  $DD/$CU: $(stat -f '%z B %Sp %Su:%Sg' "$DD/$CU"), sha $(shasum -a 256 "$DD/$CU" | cut -c1-8) (copiat $(shasum -a 256 "$M/in/$CU" | cut -c1-8))"
  { read -r W0; read -r W1; } < "$M/fereastra"
  log show --start "$W0" --end "$W1" --style compact --info 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$K/jurnal-dupa.txt"
  a=$(grep -c . "$K/jurnal-inainte.txt"); b=$(grep -c 'compose failure' "$K/jurnal-inainte.txt"); c=$(grep -c . "$K/jurnal-dupa.txt"); d=$(grep -c 'compose failure' "$K/jurnal-dupa.txt")
  echo "  aceeași fereastră $W0 – $W1: înainte $a linii / $b ilizibile -> după $c linii / $d ilizibile"
  echo "  exemple de linii recuperate (erau ilizibile):"
  grep -v 'compose failure' "$K/jurnal-dupa.txt" | grep -E 'Metal|GG_E_|CoreFoundation|com\.apple\.(network|camera|cmio)' | head -4 | cut -c1-200 | sed 's/^/    /'
  log show --last 2m --style compact --info 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$K/jurnal-acum.txt"
  echo "  ultimele 2 min: $(grep -c . "$K/jurnal-acum.txt") linii, ilizibile $(grep -c 'compose failure' "$K/jurnal-acum.txt")"
  if [ "$b" -gt 0 ] && [ "$d" -eq 0 ]; then echo "GG_POST=PASS ($b -> 0)"; elif [ "$d" -lt "$b" ]; then echo "GG_POST=PARTIAL ($b -> $d)"; else echo "GG_POST=FAIL ($b -> $d)"; fi
else echo "  fișierul NU e instalat"; echo "GG_POST=NEINSTALAT"; fi
POST
"${SSH[@]}" 'cd "$HOME/Developer/GG-JURNAL" && tar -cf - keep' 2>/dev/null | (cd "$OUT" && tar -xf -) && echo "  date pe iMac: $OUT/keep ($(find "$OUT/keep" -type f | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-JURNAL"; [ -e "$HOME/Developer/GG-JURNAL" ] && echo "ATENȚIE: a rămas GG-JURNAL" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_JURNAL_S2_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
v=$(grep -m1 -o 'GG_POST=.*' "$OUT/raport.txt" | cut -d= -f2-)
echo; echo "Raport: $OUT/raport.txt"; echo "GG_JURNAL_S2=${v:-NEDETERMINAT}" | tee -a "$OUT/raport.txt"
