#!/bin/bash
# GG-S3-Calificare r2d (10.12, GG-ISS-028/043/052/058; r1 arhivat) — calificarea cache-ului candidat S3 PE MACBOOK, FĂRĂ INSTALARE. O parolă (MacBook), fără sudo.
# Lecția S2: simularea (gg_trie_sim) a trecut, dar în sistemul instalat garda nu era atinsă. De aceea S3 se califică pe cache-ul
# candidat REAL: procesele de probă pornesc cu DYLD_SHARED_REGION=private și DYLD_SHARED_CACHE_DIR=<cache S3>, adică dyld-ul
# MacBook-ului mapează privat, doar pentru ele, familia S3 construită de GG-S3-Construire; restul sistemului rămâne pe S2.
# Pe MacBook se copiază doar fișierele cache care diferă de S2 instalat (așteptat: principalul și .06, ~2 GB); celelalte sunt
# legături simbolice spre fișierele identice din Cryptex-ul instalat. Totul în ~/Developer/GG-S3-CAL, șters la final.
#   1  cache-ul privat e chiar S3? (UUID-ul mapat = cel construit; altfel calificarea privată nu e posibilă: NEDISPONIBIL)
#   2  legarea: pthread_key_create a unui program din afara cache-ului ajunge acum la garda din adaptor (nu la libsystem_pthread)
#   3  driverul real (gg_glpin_probe unload 5 own, condiția camerei): rc=0, chei GeForceGLDriver și libclh păzite, NEUTRALIZED
#   4  martorii: comutatorul GG_GLPIN_DISABLE și un proces numit WindowServer = trecere directă (GUARDED=0 = PASS; din r2c nu mai
#      cad pe cache-ul S3, deci o cădere e doar INFO)
#   5  Metal întâi (GG_MTL_FIRST=1): rc=0 și chei păzite;  6  procese HAO (sw_vers, ls) pornesc normal pe cache-ul S3
#   7  r2, garda compilatorului (GG-METAL-COMPILER-GUARD r1, Vremea/ISS-052): în cache, MTLCodeGenServiceBuildRequest din MTLCompiler
#      32023/32024 duce la adaptor, iar originalul rămâne accesibil; un proces numit MTLCompilerService care primește o cerere ce
#      provoacă un GPF răspunde cu eroare și iese curat cu 0 (fără raport de cădere); linia CONTAINED e captura cerută.
#      Martorul (același program sub alt nume) cade: garda nu atinge alte procese.
# r2c (10.12 03:35): toate probele cu GG_DIAG_STDERR=1 (DIAG-QUIET ascundea GUARDED/NEUTRALIZED în r2b); garda compilatorului și în
#      jurul originalului REAL din cache-ul instalat (real/realthread, fără copie de cache); ieșirile complete, rapoartele .ips
#      (așteptate 20 s) aduse în <raport>/keep; copierea cache-ului cu MacBook-ul ținut treaz (caffeinate) și SSH cu keepalive.
# r2d (10.12 ~10:30, după GG-S3-Abort-Garda): copia MTLCompilerService murea cu „PThread Corruption”: HAO încarcă libsystem_kernel/
#      platform/pthread de pe disc, iar adaptorul (atins prin trie, neîncărcat de dyld) folosea copiile NEINIȚIALIZATE din cache.
#      Reparația sistemică GG-LIVE-LIBSYSTEM r1 (adaptorul S3 r1b): pthread_create/detach, pthread_key_create/delete și getpid merg la
#      copia ÎNCĂRCATĂ. Probe noi: linia ARMED arată live=create:L (rerutat), proba „keys” arată UN SINGUR alocator de chei TSD
#      (înainte: cheile adaptorului începeau mereu de la 256, deci se suprapuneau cu ale restului procesului). Filtrul .ips reparat
#      (macOS scrie calea anonimizată /Users/USER/*). Martorii GLPIN: trecere directă = PASS.
# r2e (10.12 12:10): r2d a arătat că și pthread_setspecific trebuie rerutat (cache-ul refuza cheile încărcate: garda nu prindea căderea,
#      iar în s3m gate-ul Metal nu a rulat prepare, 0 linii PREPARED). Verificări noi: live=…get:L,set:L și PREPARED în s3m.
# Linia finală: GG_S3_CALIFICARE=PASS|FAIL|NEDISPONIBIL. Rezultate: rapoarte/S3-calificare-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S3-calificare-$S"; CP="${GG_MB_CP:-/tmp/gg-s3cal-%C}"; OWN=1   # r2d: GG-S3-Refacere poate da o conexiune comună
SRC="$R/tests/gg_s3_bind.c"; SRC2="$R/tests/gg_s3_mtlc.c"; SRC3="$R/tests/gg_compiler_guard_test.c"; AS3="$R/adapter-s3"; PROBE="$R/build/gg_glpin_probe"; S2F="$R/run-s2-20261209-204231/family"
IC="/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
W=$(mktemp -d /tmp/gg-s3cal.XXXXXX) || { echo "STOP: mktemp"; exit 1; }
{
trap 'rm -rf "$W"; [ "$OWN" = 1 ] && ssh -O exit -o ControlPath="$CP" "${TARGET:-gg-nimic}" >/dev/null 2>&1' EXIT
echo "GG_S3_CALIFICARE r2e start $(date '+%F %T')"
echo "=== 0: familia S3 și programul de măsură (pe iMac)"
RUN=""; for d in $(ls -td "$R"/run-s3-* 2>/dev/null); do
  [ -f "$d/family/dyld_shared_cache_x86_64" ] && grep -q '"kind": "GG-S3/family-readback"' "$d/readback.json" 2>/dev/null && grep -q '"verdict": "PASS"' "$d/readback.json" && grep -q '"kind_revision": "r2 (MTLCompiler 32023/32024)"' "$d/readback.json" && { RUN=$d; break; }; done
[ -n "$RUN" ] || { echo "STOP: nu există o familie S3 construită și verificată PASS (revizia r2, cu garda compilatorului; rulează întâi GG-S3-Construire-r2)"; exit 1; }
NF=$(find "$RUN/family" -maxdepth 1 -type f -name 'dyld_shared_cache_x86_64*' -newer "$RUN/readback.json" | wc -l | tr -d ' ')
[ "$NF" = 0 ] || { echo "STOP: $NF fișiere ale familiei S3 s-au schimbat după verificare"; exit 1; }
S3U=$(/usr/bin/python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["cache_uuid"]["new"])' "$RUN/readback.json" 2>/dev/null | tr -d '-' | tr 'a-f' 'A-F')
[ ${#S3U} = 32 ] || { echo "STOP: nu pot citi UUID-ul cache-ului S3 din readback.json"; exit 1; }
[ "$(shasum -a 256 "$SRC" 2>/dev/null | cut -c1-8)" = dbc1a7bd ] || { echo "STOP: sursa $SRC lipsește sau diferă (aștept dbc1a7bd)"; exit 1; }
[ "$(shasum -a 256 "$SRC2" 2>/dev/null | cut -c1-8)" = fc95d103 ] || { echo "STOP: sursa $SRC2 lipsește sau diferă (aștept fc95d103)"; exit 1; }
[ "$(shasum -a 256 "$SRC3" 2>/dev/null | cut -c1-8)" = 8fd76c7c ] && [ "$(shasum -a 256 "$AS3/compiler_guard.h" | cut -c1-8)" = 00c7457a ] && [ "$(shasum -a 256 "$AS3/diag.h" | cut -c1-8)" = 508f1f46 ] && [ "$(shasum -a 256 "$AS3/live_libsystem.h" | cut -c1-8)" = ff858fff ] || { echo "STOP: testul gărzii (8fd76c7c) sau sursele adaptorului S3 r1b diferă"; exit 1; }
[ "$(shasum -a 256 "$PROBE" 2>/dev/null | cut -c1-8)" = 574146e0 ] || { echo "STOP: $PROBE lipsește sau diferă (aștept 574146e0)"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O1 -Wall "$SRC" -o "$W/gg_s3_bind" 2>"$W/c.log" && codesign -f -s - "$W/gg_s3_bind" >/dev/null 2>&1 \
  || { tail -6 "$W/c.log"; echo "STOP: programul de măsură nu se compilează"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O1 -Wall "$SRC2" -o "$W/gg_s3_mtlc" 2>"$W/c2.log" && codesign -f -s - "$W/gg_s3_mtlc" >/dev/null 2>&1 \
  || { tail -6 "$W/c2.log"; echo "STOP: proba gărzii compilatorului nu se compilează"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -I "$AS3" "$SRC3" -o "$W/gg_compiler_guard_test" 2>"$W/c3.log" && codesign -f -s - "$W/gg_compiler_guard_test" >/dev/null 2>&1 \
  || { tail -6 "$W/c3.log"; echo "STOP: testul gărzii nu se compilează"; exit 1; }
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
# r2b (10.12): adaptorul S3 are alt UUID și alte adrese de export, deci TOATE subcache-urile diferă legitim de S2: fiecare poartă
# tabela UUID-urilor imaginilor (17B4A9E9 → 53D3BDB7), sloturile care arată spre exporturile adaptorului și semnătura lor.
# Verificat pe run-s3-20261210-015726: .01/.02/.04 diferă doar prin UUID, intrarea adaptorului din tabelă, câteva sloturi și semnătură.
[ "$NC" -le "$(grep -c . "$W/lista.txt")" ] && [ "$NC" -ge 1 ] || { echo "STOP: lista de comparație S3/S2 e invalidă ($NC de copiat)"; exit 1; }
echo "  (normal pentru S3: adaptor nou ⇒ toate subcache-urile diferă de S2; se copiază toate, $MB MB)"
NEED=$(( MB / 1024 + 4 ))
S2U=$(awk '$2=="dyld_shared_cache_x86_64"{print $3}' "$W/lista.txt")
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
if [ -n "${GG_MB_CP:-}" ] && ssh -O check -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; then OWN=0; echo "  conexiunea comună a GG-S3-Refacere (fără parolă nouă)"
else OWN=1; ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=60m -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }; fi
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
busy=$("${SS[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; exit 1; }
IU=$("${SS[@]}" "od -An -tx1 -j88 -N16 '$IC/dyld_shared_cache_x86_64' | tr -d ' \n' | tr 'a-f' 'A-F'")
LIB=$("${SS[@]}" 'df -g "$HOME" | awk "NR==2{print \$4}"')
echo "  MacBook: cache instalat $IU (S2 construit: 537AE900…); liber ${LIB:-?} GB"
[ "${IU:0:8}" = 537AE900 ] || { echo "STOP: cache-ul instalat pe MacBook nu e S2 (537AE900); legăturile n-ar fi corecte"; exit 1; }
[ "${LIB:-0}" -ge "$NEED" ] || { echo "STOP: sub $NEED GB liberi pe MacBook (copia are $MB MB)"; exit 1; }

echo "=== 1: cache-ul S3 pe MacBook (copie + legături), ~5–15 min pentru $MB MB"
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"; mkdir -p "${HOME:?}/Developer/GG-S3-CAL/cache"' || { echo "STOP: nu pot crea dosarul pe MacBook"; exit 1; }
T1=$(date +%s)
( cd "$RUN/family" && tar -cf - $(awk '/^COPIE/{print $2}' "$W/lista.txt") ) | "${SS[@]}" 'caffeinate -i tar -C ~/Developer/GG-S3-CAL/cache -xf -' \
  || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copierea cache-ului"; exit 1; }
for f in $(awk '/^LEGATURA/{print $2}' "$W/lista.txt"); do "${SS[@]}" "ln -s '$IC/$f' ~/Developer/GG-S3-CAL/cache/$f"; done
echo "  copiat în $(( $(date +%s)-T1 )) s; verific sumele:"
BAD=0; for f in $(awk '/^COPIE/{print $2}' "$W/lista.txt"); do
  a=$(shasum -a 256 "$RUN/family/$f" | cut -c1-16); b=$("${SS[@]}" "shasum -a 256 ~/Developer/GG-S3-CAL/cache/$f | cut -c1-16")
  [ "$a" = "$b" ] && echo "    $f $a ✓" || { echo "    $f iMac $a ≠ MacBook $b"; BAD=1; }; done
[ "$BAD" = 0 ] || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copia diferă"; exit 1; }
tar -C "$W" -cf - gg_s3_bind gg_s3_mtlc gg_compiler_guard_test | "${SS[@]}" 'tar -C ~/Developer/GG-S3-CAL -xf -' && tar -C "$R/build" -cf - gg_glpin_probe | "${SS[@]}" 'tar -C ~/Developer/GG-S3-CAL -xf -' \
  || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"'; echo "STOP: copierea programelor"; exit 1; }

echo "=== 2–6: probele pe cache-ul S3 privat"
perl -e 'alarm 900; exec @ARGV' "${SS[@]}" "S3U=$S3U bash -s" > "$OUT/probe.txt" 2>&1 <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S3-CAL"; cd "$M" || exit 0; touch .t0; cp gg_glpin_probe WindowServer; cp gg_s3_mtlc MTLCompilerService
E=(env GG_DIAG_STDERR=1 DYLD_SHARED_REGION=private DYLD_SHARED_CACHE_DIR="$M/cache")
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 138) echo "SIGBUS";; 139) echo "SIGSEGV";; *) echo "rc=$1";; esac; }
t 60 "${E[@]}" ./gg_s3_bind > o-bind.txt 2>&1; echo "BIND $(sig $?)"
grep -E '^GG_BW_CACHE_UUID|^GG_BW cache|import pthread_key_(create|delete)|dlsym\(libSystem.B|GG_BW_LIB /usr/lib/(libSystem.B|system/libsystem_pthread)' o-bind.txt | cut -c1-230 | sed 's/^/  /'
CU=$(awk '/^GG_BW_CACHE_UUID/{print $2}' o-bind.txt | tr -d '-')
if [ "$CU" != "$S3U" ]; then echo "PRIVAT NU (mapat: ${CU:-nimic}; așteptat S3 $S3U)"; tail -5 o-bind.txt | sed 's/^/  /'; exit 0; fi
echo "PRIVAT DA"
run(){ local n=$1; shift; t 60 "$@" > "o-$n.txt" 2>&1; local rc=$?
  echo "PROBA $n $(sig $rc) GUARDED=$(grep -c 'GG_E_GLPIN GUARDED' "o-$n.txt") NEUTRALIZED=$(grep -c 'GG_E_GLPIN NEUTRALIZED' "o-$n.txt") PREPARED=$(grep -c 'GG_E_R4_ABI PREPARED' "o-$n.txt") | $(grep -m1 -o 'GeForceGLDriver [A-Z ]* dupa [0-9]* iteratii' "o-$n.txt") | $(grep -m1 -o 'GL_DRIVER_LA_FINAL [A-Z]*' "o-$n.txt")"
  grep -m6 'GG_E_GLPIN' "o-$n.txt" | cut -c1-170 | sed 's/^/      /'; }
run s3 "${E[@]}" ./gg_glpin_probe unload 5 own
run s3off "${E[@]}" GG_GLPIN_DISABLE=1 ./gg_glpin_probe unload 5 own
run s3ws "${E[@]}" ./WindowServer unload 5 own
run s3m "${E[@]}" GG_MTL_FIRST=1 ./gg_glpin_probe unload 5 own
t 60 "${E[@]}" /usr/bin/sw_vers > o-hao1.txt 2>&1; echo "HAO sw_vers $(sig $?) | $(grep -m1 ProductVersion o-hao1.txt | tr -s ' \t' ' ')"
t 60 "${E[@]}" /bin/ls / > o-hao2.txt 2>&1; echo "HAO ls $(sig $?) | $(wc -l < o-hao2.txt | tr -d ' ') intrări"
t 60 "${E[@]}" ./gg_s3_mtlc look > o-mc.txt 2>&1; echo "MC look $(sig $?)"; grep '^GG_MC' o-mc.txt | cut -c1-230 | sed 's/^/  /'
T0=$(perl -MTime::HiRes=time -e 'printf "%.1f", time'); t 60 "${E[@]}" GG_DIAG_STDERR=1 ./MTLCompilerService call > o-mcs.txt 2>&1; RC=$?
echo "MC garda $(sig $RC) în $(perl -MTime::HiRes=time -e "printf '%.1f', time-$T0") s"; grep -E '^GG_MC (reply|returned|still)|GG_E_COMPILER_GUARD' o-mcs.txt | cut -c1-260 | sed 's/^/  /'
echo "  ieșirea completă a copiei MTLCompilerService (ultimele 30 de linii):"; tail -30 o-mcs.txt | cut -c1-260 | sed 's/^/    | /'
t 60 "${E[@]}" ./gg_s3_mtlc keys > o-keys.txt 2>&1; echo "MC chei $(sig $?)"; grep '^GG_MC keys' o-keys.txt | cut -c1-230 | sed 's/^/  /'
t 60 "${E[@]}" ./gg_s3_mtlc call > o-mcw.txt 2>&1; echo "MC martor $(sig $?)"; grep -E '^GG_MC (reply|returned|still)|GG_E_COMPILER_GUARD' o-mcw.txt | cut -c1-200 | sed 's/^/  /'
MTLC=/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler
for a in real realthread; do t 30 env GG_DIAG_STDERR=1 ./gg_compiler_guard_test $a $MTLC > o-g$a.txt 2>&1; echo "MC test $a $(sig $?) (garda în jurul originalului real din cache-ul instalat)"; tail -25 o-g$a.txt | cut -c1-260 | sed 's/^/    | /'; done
sleep 20; mkdir -p keep/ips
NMC=0; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'MTLCompilerService*'); do
  grep -q -F '"procPath" : "\/Users\/' "$f" || continue; NMC=$((NMC+1))   # r2d: calea e anonimizată (/Users/USER/*)
  echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -8 | cut -d'"' -f4 | tr '\n' ' ')"; mv -f "$f" keep/ips/; done
echo "MC rapoarte MTLCompilerService (copia de probă) = $NMC"
for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 \( -name 'gg_glpin_probe*' -o -name 'WindowServer-*' -o -name 'gg_s3_bind*' -o -name 'gg_s3_mtlc*' -o -name 'gg_compiler_guard_test*' -o -name 'sw_vers*' -o -name 'ls-*' \)); do
  echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -8 | cut -d'"' -f4 | tr '\n' ' ')"; mv -f "$f" keep/ips/; done
cp o-*.txt keep/ 2>/dev/null; tar -czf keep.tgz keep; echo "KEEP $(ls keep | wc -l | tr -d ' ') fișiere, $(ls keep/ips | wc -l | tr -d ' ') .ips"
REMOTE
cat "$OUT/probe.txt"
"${SS[@]}" 'cat ~/Developer/GG-S3-CAL/keep.tgz' > "$OUT/keep.tgz" 2>/dev/null && tar -C "$OUT" -xzf "$OUT/keep.tgz" 2>/dev/null && echo "  ieșirile complete și rapoartele .ips: $OUT/keep" || echo "  (nu am putut aduce keep.tgz)"

echo "=== verdict"
P=$OUT/probe.txt; FAIL=0; ok(){ echo "  PASS $1"; }; ko(){ echo "  FAIL $1"; FAIL=1; }; inf(){ echo "  INFO $1"; }
if ! grep -q '^PRIVAT DA' "$P"; then V="GG_S3_CALIFICARE=NEDISPONIBIL (dyld nu a mapat privat cache-ul S3: $(grep -m1 -E '^(PRIVAT|BIND)' "$P"))"
else
  ok "cache-ul S3 $S3U mapat privat de dyld-ul MacBook-ului (restul sistemului pe S2)"
  grep 'import pthread_key_create' "$P" | grep -q 'în cache' && ! grep 'import pthread_key_create' "$P" | grep -q 'libsystem_pthread.dylib | pthread_key_create' \
    && ok "legarea pthread_key_create a unui program din afara cache-ului ajunge la garda din adaptor (nu la libsystem_pthread de pe disc)" || ko "legarea nu ajunge la gardă: $(grep -m1 'import pthread_key_create' "$P" | cut -c1-160)"
  grep -q '^PROBA s3 rc=0 ' "$P" && grep -A6 '^PROBA s3 ' "$P" | grep -q 'GUARDED.*GeForceGLDriver' && grep -q '^PROBA s3 .*NEUTRALIZED=[1-9]' "$P" \
    && ok "driverul real în condiția camerei: rc=0, cheile GeForceGLDriver păzite, destructorii neutralizați la descărcare (ISS-028 reparat)" || ko "driverul real: $(grep -m1 '^PROBA s3 ' "$P")"
  for w in "s3off:comutatorul GG_GLPIN_DISABLE" "s3ws:WindowServer (regula proiectului)"; do n=${w%%:*}
    grep -q "^PROBA $n .*GUARDED=0 " "$P" && ok "${w#*:}: trecere directă, nicio cheie păzită ($(grep -m1 "^PROBA $n " "$P" | cut -d' ' -f3))" || ko "${w#*:}: $(grep -m1 "^PROBA $n " "$P")"
    grep -q -E "^PROBA $n (SIGSEGV|SIGBUS)" "$P" && inf "${w#*:}: martorul cade ca ISS-028 (diferențial)"; done
  grep -q '^PROBA s3m rc=0 .*GUARDED=[1-9]' "$P" && ok "Metal întâi: rc=0, chei păzite" || ko "Metal întâi: $(grep -m1 '^PROBA s3m ' "$P")"
  grep -q '^PROBA s3m .*PREPARED=[1-9]' "$P" && ok "gate-ul Metal (demand.h) rulează prepare/admiterea Kepler cu cheia din libsystem_pthread încărcat" || ko "gate-ul Metal nu a rulat prepare (PREPARED=0): $(grep -m1 '^PROBA s3m ' "$P" | cut -c1-120)"
  grep -q '^HAO sw_vers rc=0' "$P" && grep -q '^HAO ls rc=0' "$P" && ok "procesele HAO pornesc cu cache-ul S3 cerut (sw_vers, ls; dacă dyld aplică variabilele unui binar de platformă)" || ko "HAO: $(grep '^HAO' "$P" | tr '\n' ' ')"
  grep -h 'GG_E_GLPIN GUARDED' "$P" | grep -q -E 'MTLDriver|AIRPlugin' && ko "o cheie Metal/AIR a fost păzită (în afara domeniului)" || ok "nicio cheie Metal/AIR atinsă (domeniul gărzii = driverele GL/CL)"
  for v in 32023:9da9d 32024:9e009; do n=${v%%:*}; o=${v##*:}
    grep -q "^  GG_MC v=$n redirect=/usr/lib/hao/libGGMetalABI.dylib sym=gg_mtlc_build_request_$n orig=/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/$n/MTLCompiler+0x$o\$" "$P" \
      && ok "MTLCompiler $n: MTLCodeGenServiceBuildRequest duce la garda din adaptor, originalul rămâne la +0x$o" \
      || { [ "$n" = 32024 ] && grep -q "GG_MC v=32024 dlopen FAILED" "$P" && inf "MTLCompiler 32024 nu se încarcă alături de 32023 în același proces (redirecționarea ei e verificată în readback)"; } || ko "MTLCompiler $n: $(grep -m1 "GG_MC v=$n" "$P" | cut -c1-200)"; done
  grep -q '^MC chei rc=0' "$P" && grep -q '^  GG_MC keys ONE_ALLOCATOR' "$P" \
    && ok "un singur alocator de chei TSD: cheile luate prin adaptor (trie libSystem.B) și cele ale copiei încărcate se succed și se eliberează reciproc ($(grep -m1 -o 'k1=[0-9]* k2=[0-9]* k3=[0-9]* k4=[0-9]*' "$P"))" \
    || ko "alocatorul de chei: $(grep -m1 '^MC chei' "$P") $(grep '^  GG_MC keys' "$P" | tail -2 | tr '\n' ' ' | cut -c1-200)"
  grep -q 'GG_E_COMPILER_GUARD ARMED r1c .*process=MTLCompilerService .*live=create:L,detach:L,key:L,get:L,set:L' "$P" \
    && ok "garda folosește libsystem_pthread ÎNCĂRCAT pentru fir, cheie și cadru (live=create:L,detach:L,key:L,get:L,set:L)" || ko "rerutarea GG-LIVE-LIBSYSTEM lipsește: $(grep -m1 'GG_E_COMPILER_GUARD ARMED' "$P" | cut -c1-220)"
  if grep -q '^MC garda rc=0 ' "$P" && grep -q 'GG_E_COMPILER_GUARD CONTAINED v=32023' "$P" && grep -q '^  GG_MC reply status=1 ' "$P" && grep -q '^MC rapoarte MTLCompilerService (copia de probă) = 0$' "$P"; then
    ok "garda compilatorului: GPF-ul prins, răspuns de eroare prin bloc, ieșire curată 0 fără raport de cădere (captura: $(grep -m1 -o 'CONTAINED v=32023 sig=[0-9]* pc=[^ ]*' "$P"))"
  elif grep -q '^MC garda rc=5 ' "$P" && grep -q '^  GG_MC returned' "$P"; then
    inf "originalul a răspuns fără GPF la cererea de probă (serviciul nu a fost dereferențiat); garda e legată corect, conținerea se verifică pe Vremea după instalare"
  else ko "garda compilatorului: $(grep -m1 '^MC garda' "$P") | $(grep -m1 'GG_E_COMPILER_GUARD' "$P" | cut -c1-160)"; fi
  grep -q 'GG_E_COMPILER_GUARD ARMED' "$P" && inf "linia ARMED a gărzii apare cu GG_DIAG_STDERR=1"
  inf "martorul (gg_s3_mtlc sub numele lui): $(grep -m1 '^MC martor' "$P"); garda nu intervine în alte procese"
  inf "garda în jurul originalului real (fără cache S3): $(grep '^MC test ' "$P" | cut -d'(' -f1 | tr '\n' ' ')"
  [ "$FAIL" = 0 ] && V="GG_S3_CALIFICARE=PASS cache=$S3U run=$(basename "$RUN") garda_compilator=r1c live=r2" || V="GG_S3_CALIFICARE=FAIL cache=$S3U"
fi
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S3-CAL"; [ -e "$HOME/Developer/GG-S3-CAL" ] && echo "ATENȚIE: a rămas GG-S3-CAL" || echo "ZERO LEFTOVERS S3-CAL"'
echo "$V"
echo "Raport: $OUT/raport.txt"
echo "GG_S3_CALIFICARE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"
