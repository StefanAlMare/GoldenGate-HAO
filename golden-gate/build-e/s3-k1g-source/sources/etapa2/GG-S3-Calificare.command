#!/bin/bash
# GG-S3-Calificare r1 (09.12, GG-ISS-028/043) — calificarea cache-ului candidat S3 PE MACBOOK, FĂRĂ INSTALARE. O parolă (MacBook), fără sudo.
# Lecția S2: simularea (gg_trie_sim) a trecut, dar în sistemul instalat garda nu era atinsă. De aceea S3 se califică pe cache-ul
# candidat REAL: procesele de probă pornesc cu DYLD_SHARED_REGION=private și DYLD_SHARED_CACHE_DIR=<cache S3>, adică dyld-ul
# MacBook-ului mapează privat, doar pentru ele, familia S3 construită de GG-S3-Construire; restul sistemului rămâne pe S2.
# Pe MacBook se copiază doar fișierele cache care diferă de S2 instalat (așteptat: principalul și .06, ~2 GB); celelalte sunt
# legături simbolice spre fișierele identice din Cryptex-ul instalat. Totul în ~/Developer/GG-S3-CAL, șters la final.
#   1  cache-ul privat e chiar S3? (UUID-ul mapat = cel construit; altfel calificarea privată nu e posibilă: NEDISPONIBIL)
#   2  legarea: pthread_key_create a unui program din afara cache-ului ajunge acum la garda din adaptor (nu la libsystem_pthread)
#   3  driverul real (gg_glpin_probe unload 5 own, condiția camerei): rc=0, chei GeForceGLDriver și libclh păzite, NEUTRALIZED
#   4  martorii: comutatorul GG_GLPIN_DISABLE și un proces numit WindowServer = trecere directă, deci cad ca ISS-028 (diferențial)
#   5  Metal întâi (GG_MTL_FIRST=1): rc=0 și chei păzite;  6  procese HAO (sw_vers, ls) pornesc normal pe cache-ul S3
# Linia finală: GG_S3_CALIFICARE=PASS|FAIL|NEDISPONIBIL. Rezultate: rapoarte/S3-calificare-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S3-calificare-$S"; CP="/tmp/gg-s3cal-%C"
SRC="$R/tests/gg_s3_bind.c"; PROBE="$R/build/gg_glpin_probe"; S2F="$R/run-s2-20261209-204231/family"
IC="/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
W=$(mktemp -d /tmp/gg-s3cal.XXXXXX) || { echo "STOP: mktemp"; exit 1; }
{
trap 'rm -rf "$W"; ssh -O exit -o ControlPath="$CP" "${TARGET:-gg-nimic}" >/dev/null 2>&1' EXIT
echo "GG_S3_CALIFICARE r1 start $(date '+%F %T')"
echo "=== 0: familia S3 și programul de măsură (pe iMac)"
RUN=""; for d in $(ls -td "$R"/run-s3-* 2>/dev/null); do
  [ -f "$d/family/dyld_shared_cache_x86_64" ] && grep -q '"kind": "GG-S3/family-readback"' "$d/readback.json" 2>/dev/null && grep -q '"verdict": "PASS"' "$d/readback.json" && { RUN=$d; break; }; done
[ -n "$RUN" ] || { echo "STOP: nu există o familie S3 construită și verificată PASS (rulează întâi GG-S3-Construire)"; exit 1; }
NF=$(find "$RUN/family" -maxdepth 1 -type f -name 'dyld_shared_cache_x86_64*' -newer "$RUN/readback.json" | wc -l | tr -d ' ')
[ "$NF" = 0 ] || { echo "STOP: $NF fișiere ale familiei S3 s-au schimbat după verificare"; exit 1; }
S3U=$(/usr/bin/python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["cache_uuid"]["new"])' "$RUN/readback.json" 2>/dev/null | tr -d '-' | tr 'a-f' 'A-F')
[ ${#S3U} = 32 ] || { echo "STOP: nu pot citi UUID-ul cache-ului S3 din readback.json"; exit 1; }
[ "$(shasum -a 256 "$SRC" 2>/dev/null | cut -c1-8)" = f68913ea ] || { echo "STOP: sursa $SRC lipsește sau diferă (aștept f68913ea)"; exit 1; }
[ "$(shasum -a 256 "$PROBE" 2>/dev/null | cut -c1-8)" = 574146e0 ] || { echo "STOP: $PROBE lipsește sau diferă (aștept 574146e0)"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O1 -Wall "$SRC" -o "$W/gg_s3_bind" 2>"$W/c.log" && codesign -f -s - "$W/gg_s3_bind" >/dev/null 2>&1 \
  || { tail -6 "$W/c.log"; echo "STOP: programul de măsură nu se compilează"; exit 1; }
/usr/bin/python3 -I - "$RUN/family" "$S2F" > "$W/lista.txt" <<'PY' || { echo "STOP: nu pot compara familia S3 cu S2"; exit 1; }
import os, struct, sys
def ids(d):
    p = os.path.join(d, 'dyld_shared_cache_x86_64'); h = open(p, 'rb').read(0x400); off, n = struct.unpack_from('<II', h, 392)
    f = open(p, 'rb'); f.seek(off); raw = f.read(56 * n)
    out = {'dyld_shared_cache_x86_64': h[88:104].hex().upper()}
    for i in range(n):
        suf = raw[56 * i + 24:56 * i + 56].split(b'\0')[0].decode() or '.%02d' % (i + 1)
        out['dyld_shared_cache_x86_64' + suf] = raw[56 * i:56 * i + 16].hex().upper()
    return out
a, b = ids(sys.argv[1]), ids(sys.argv[2])
for k in sorted(a):
    print('%s %s %s %d' % ('COPIE' if a[k] != b.get(k) else 'LEGATURA', k, a[k], os.path.getsize(os.path.join(sys.argv[1], k))))
PY
NC=$(grep -c '^COPIE' "$W/lista.txt"); NL=$(grep -c '^LEGATURA' "$W/lista.txt")
MB=$(awk '/^COPIE/{s+=$4} END{printf "%d", s/1048576}' "$W/lista.txt")
echo "  familia S3: $RUN (cache $S3U); de copiat: $NC fișiere ($MB MB): $(awk '/^COPIE/{printf $2" "}' "$W/lista.txt"); legături spre Cryptex-ul S2: $NL"
[ "$NC" -le 3 ] || { echo "STOP: S3 diferă de S2 în $NC fișiere cache (așteptat 2: principalul și .06); nu copiez $MB MB fără să verific de ce"; exit 1; }
S2U=$(awk '$2=="dyld_shared_cache_x86_64"{print $3}' "$W/lista.txt")
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
busy=$("${SS[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; exit 1; }
IU=$("${SS[@]}" "od -An -tx1 -j88 -N16 '$IC/dyld_shared_cache_x86_64' | tr -d ' \n' | tr 'a-f' 'A-F'")
LIB=$("${SS[@]}" 'df -g "$HOME" | awk "NR==2{print \$4}"')
echo "  MacBook: cache instalat $IU (S2 construit: 537AE900…); liber ${LIB:-?} GB"
[ "${IU:0:8}" = 537AE900 ] || { echo "STOP: cache-ul instalat pe MacBook nu e S2 (537AE900); legăturile n-ar fi corecte"; exit 1; }
[ "${LIB:-0}" -ge 5 ] || { echo "STOP: sub 5 GB liberi pe MacBook"; exit 1; }

echo "=== 1: cache-ul S3 pe MacBook (copie + legături), ~1–5 min"
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"; mkdir -p "${HOME:?}/Developer/GG-S3-CAL/cache"' || { echo "STOP: nu pot crea dosarul pe MacBook"; exit 1; }
T1=$(date +%s)
( cd "$RUN/family" && tar -cf - $(awk '/^COPIE/{print $2}' "$W/lista.txt") ) | "${SS[@]}" 'tar -C ~/Developer/GG-S3-CAL/cache -xf -' \
  || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copierea cache-ului"; exit 1; }
for f in $(awk '/^LEGATURA/{print $2}' "$W/lista.txt"); do "${SS[@]}" "ln -s '$IC/$f' ~/Developer/GG-S3-CAL/cache/$f"; done
echo "  copiat în $(( $(date +%s)-T1 )) s; verific sumele:"
BAD=0; for f in $(awk '/^COPIE/{print $2}' "$W/lista.txt"); do
  a=$(shasum -a 256 "$RUN/family/$f" | cut -c1-16); b=$("${SS[@]}" "shasum -a 256 ~/Developer/GG-S3-CAL/cache/$f | cut -c1-16")
  [ "$a" = "$b" ] && echo "    $f $a ✓" || { echo "    $f iMac $a ≠ MacBook $b"; BAD=1; }; done
[ "$BAD" = 0 ] || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copia diferă"; exit 1; }
tar -C "$W" -cf - gg_s3_bind | "${SS[@]}" 'tar -C ~/Developer/GG-S3-CAL -xf -' && tar -C "$R/build" -cf - gg_glpin_probe | "${SS[@]}" 'tar -C ~/Developer/GG-S3-CAL -xf -' \
  || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copierea programelor"; exit 1; }

echo "=== 2–6: probele pe cache-ul S3 privat"
perl -e 'alarm 600; exec @ARGV' "${SS[@]}" "S3U=$S3U bash -s" > "$OUT/probe.txt" 2>&1 <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S3-CAL"; cd "$M" || exit 0; touch .t0; cp gg_glpin_probe WindowServer
E=(env DYLD_SHARED_REGION=private DYLD_SHARED_CACHE_DIR="$M/cache")
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 138) echo "SIGBUS";; 139) echo "SIGSEGV";; *) echo "rc=$1";; esac; }
t 60 "${E[@]}" ./gg_s3_bind > o-bind.txt 2>&1; echo "BIND $(sig $?)"
grep -E '^GG_BW_CACHE_UUID|^GG_BW cache|import pthread_key_(create|delete)|dlsym\(libSystem.B|GG_BW_LIB /usr/lib/(libSystem.B|system/libsystem_pthread)' o-bind.txt | cut -c1-230 | sed 's/^/  /'
CU=$(awk '/^GG_BW_CACHE_UUID/{print $2}' o-bind.txt | tr -d '-')
if [ "$CU" != "$S3U" ]; then echo "PRIVAT NU (mapat: ${CU:-nimic}; așteptat S3 $S3U)"; tail -5 o-bind.txt | sed 's/^/  /'; exit 0; fi
echo "PRIVAT DA"
run(){ local n=$1; shift; t 60 "$@" > "o-$n.txt" 2>&1; local rc=$?
  echo "PROBA $n $(sig $rc) GUARDED=$(grep -c 'GG_E_GLPIN GUARDED' "o-$n.txt") NEUTRALIZED=$(grep -c 'GG_E_GLPIN NEUTRALIZED' "o-$n.txt") | $(grep -m1 -o 'GeForceGLDriver [A-Z ]* dupa [0-9]* iteratii' "o-$n.txt") | $(grep -m1 -o 'GL_DRIVER_LA_FINAL [A-Z]*' "o-$n.txt")"
  grep -m6 'GG_E_GLPIN' "o-$n.txt" | cut -c1-170 | sed 's/^/      /'; }
run s3 "${E[@]}" ./gg_glpin_probe unload 5 own
run s3off "${E[@]}" GG_GLPIN_DISABLE=1 ./gg_glpin_probe unload 5 own
run s3ws "${E[@]}" ./WindowServer unload 5 own
run s3m "${E[@]}" GG_MTL_FIRST=1 ./gg_glpin_probe unload 5 own
t 60 "${E[@]}" /usr/bin/sw_vers > o-hao1.txt 2>&1; echo "HAO sw_vers $(sig $?) | $(grep -m1 ProductVersion o-hao1.txt | tr -s ' \t' ' ')"
t 60 "${E[@]}" /bin/ls / > o-hao2.txt 2>&1; echo "HAO ls $(sig $?) | $(wc -l < o-hao2.txt | tr -d ' ') intrări"
sleep 3
for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' -o -name 'gg_s3_bind*' -o -name 'sw_vers*' -o -name 'ls-*' \)); do
  echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -6 | cut -d'"' -f4 | tr '\n' ' ')"; rm -f "$f"; done
REMOTE
cat "$OUT/probe.txt"

echo "=== verdict"
P=$OUT/probe.txt; FAIL=0; ok(){ echo "  PASS $1"; }; ko(){ echo "  FAIL $1"; FAIL=1; }
if ! grep -q '^PRIVAT DA' "$P"; then V="GG_S3_CALIFICARE=NEDISPONIBIL (dyld nu a mapat privat cache-ul S3: $(grep -m1 -E '^(PRIVAT|BIND)' "$P"))"
else
  ok "cache-ul S3 $S3U mapat privat de dyld-ul MacBook-ului (restul sistemului pe S2)"
  grep 'import pthread_key_create' "$P" | grep -q 'în cache' && ! grep 'import pthread_key_create' "$P" | grep -q 'libsystem_pthread.dylib | pthread_key_create' \
    && ok "legarea pthread_key_create a unui program din afara cache-ului ajunge la garda din adaptor (nu la libsystem_pthread de pe disc)" || ko "legarea nu ajunge la gardă: $(grep -m1 'import pthread_key_create' "$P" | cut -c1-160)"
  grep -q '^PROBA s3 rc=0 ' "$P" && grep -A6 '^PROBA s3 ' "$P" | grep -q 'GUARDED.*GeForceGLDriver' && grep -q '^PROBA s3 .*NEUTRALIZED=[1-9]' "$P" \
    && ok "driverul real în condiția camerei: rc=0, cheile GeForceGLDriver păzite, destructorii neutralizați la descărcare (ISS-028 reparat)" || ko "driverul real: $(grep -m1 '^PROBA s3 ' "$P")"
  grep -q -E '^PROBA s3off (SIGSEGV|SIGBUS)' "$P" && grep -q '^PROBA s3off .*GUARDED=0' "$P" && ok "comutatorul GG_GLPIN_DISABLE: trecere directă, cade ca ISS-028 (martorul diferențial)" || ko "comutator: $(grep -m1 '^PROBA s3off ' "$P")"
  grep -q -E '^PROBA s3ws (SIGSEGV|SIGBUS)' "$P" && grep -q '^PROBA s3ws .*GUARDED=0' "$P" && ok "WindowServer: trecere directă (nicio cheie păzită), regula proiectului respectată" || ko "WindowServer: $(grep -m1 '^PROBA s3ws ' "$P")"
  grep -q '^PROBA s3m rc=0 .*GUARDED=[1-9]' "$P" && ok "Metal întâi: rc=0, chei păzite" || ko "Metal întâi: $(grep -m1 '^PROBA s3m ' "$P")"
  grep -q '^HAO sw_vers rc=0' "$P" && grep -q '^HAO ls rc=0' "$P" && ok "procesele HAO pornesc cu cache-ul S3 cerut (sw_vers, ls; dacă dyld aplică variabilele unui binar de platformă)" || ko "HAO: $(grep '^HAO' "$P" | tr '\n' ' ')"
  grep -h 'GG_E_GLPIN GUARDED' "$P" | grep -q -E 'MTLDriver|AIRPlugin' && ko "o cheie Metal/AIR a fost păzită (în afara domeniului)" || ok "nicio cheie Metal/AIR atinsă (domeniul gărzii = driverele GL/CL)"
  [ "$FAIL" = 0 ] && V="GG_S3_CALIFICARE=PASS cache=$S3U run=$(basename "$RUN")" || V="GG_S3_CALIFICARE=FAIL cache=$S3U"
fi
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"; [ -e "$HOME/Developer/GG-S3-CAL" ] && echo "ATENȚIE: a rămas GG-S3-CAL" || echo "ZERO LEFTOVERS S3-CAL"'
echo "$V"
echo "Raport: $OUT/raport.txt"
echo "GG_S3_CALIFICARE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"
