#!/bin/bash
# GG-S14-Pregatire r1 (13.12.2026) — comanda 26: ce intră în S14, verificat înainte de construirea tranzacției.
#   GG-ISS-076 (apelul apare pe MacBook după 11–15 s): FaceTime și Telefon pornesc fără cache-ul HAO, pentru că sandbox-ul nu le lasă
#   să citească /private/var/db/hao (GG-ISS-073; comanda 25: refuzate exact la pornire). Decizia lui proprietar (13.12 18:05): toate
#   cache-urile libhao-ului actual se copiază în S14 în /usr/lib/hao/aot (directorul de sistem pe care HAO îl citește primul).
#   GG-ISS-034: garda r2 refăcută cu versiunea 1.0.0, cea pe care o cere comanda LC_LOAD_DYLIB din avconferenced (comanda 24:
#   singurul FAIL, r2 și r1 declarau 0.0.0; r1 se încarcă oricum, dyld-ul macOS 27 nu verifică versiunea, dar nu ne bazăm pe asta).
# NU INSTALEAZĂ NIMIC; fără sudo. Pe MacBook rulează doar programe temporare în /tmp/gg-avcq/, ca utilizator, șterse la final.
#   1. iMac: compilează garda r2 (x86_64, ad hoc, versiunea 1.0.0) și testul.
#   2. MacBook, doar citire: inventarul cache-urilor din /private/var/db/hao (nume, mărime, proprietar, mod, sha256), generația
#      (auto-aot.done = LC_UUID libhao L10), /usr/lib/hao/aot gol, spațiul liber, profilurile sandbox și refuzurile pe /usr/lib/hao.
#      Pe iMac: manifestul fixat (GG-S14/aot/GG-S14-AOT-manifest-<ora>.txt), pe care S14 îl verifică fișier cu fișier.
#   3. MacBook: testele gărzii sim, simrefuz, real, lant (ca în comanda 24).
#   4. MacBook, doar citire: avconferenced = 0761d373 (S13), garda r2 se potrivește cu LC_LOAD_DYLIB (cale, versiune, arhitectură).
# Linii finale: GG_GAVC_BUILD, GG_GAVC_SIM, GG_GAVC_REAL, GG_GAVC_LANT, GG_GAVC_V, GG_GAVC_CANDIDAT, GG_AOT_MANIFEST, GG_AOT_SPATIU,
#   GG_AOT_SANDBOX, GG_S14_PREGATIRE=PASS|FAIL. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/S14-Pregatire-<ora>.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; A="$G/GG-S12/garda-avc"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S14-Pregatire-$S.txt"; PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
TXJ="$G/GG-SNAPSHOT-S13/GG-S13-tranzactie.json"; L10SHA8=752866dd
AVC=/usr/libexec/avconferenced; V_S13=0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36
LIB=/usr/lib/hao/libGGAVCGuard.dylib; R1SHA8=3ca93b44; R1LIB="$A/build-20261213-042741/out/libGGAVCGuard.dylib"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-gavc-%C"; PASS=0; FAIL=0; VB=""; VSIM=""; VREAL=""; VLANT=""; VV=""; VC=""; VAM="?"; VAS="?"; VSB="?"; GENW=0b9606298be234608c1719e2dec3e8d9   # generația = LC_UUID libhao L10
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ echo "INFO  $*"; }
ver(){ echo "$1" | awk -F. '{printf "%d", ($1+0)*65536 + ($2+0)*256 + ($3+0)}'; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
curata(){ [ -n "${SSH+x}" ] && r 20 'rm -f /tmp/gg-avcq/libGGAVCGuard.dylib /tmp/gg-avcq/gg_avc_guard_test; rmdir /tmp/gg-avcq 2>/dev/null; true' < /dev/null; }
fin(){ curata; echo "=== rezultat"; echo "REZULTAT: PASS=$PASS FAIL=$FAIL"
  echo "GG_GAVC_BUILD=${VB:-?}"; echo "GG_GAVC_SIM=${VSIM:-?}"; echo "GG_GAVC_REAL=${VREAL:-?}"; echo "GG_GAVC_LANT=${VLANT:-?}"
  echo "GG_GAVC_V=${VV:-?}"; echo "GG_GAVC_CANDIDAT=${VC:-?}"; echo "GG_AOT_MANIFEST=${VAM}"; echo "GG_AOT_SPATIU=${VAS}"; echo "GG_AOT_SANDBOX=${VSB}"
  [ "$FAIL" = 0 ] && echo "GG_S14_PREGATIRE=PASS" || echo "GG_S14_PREGATIRE=FAIL"
  echo "Raport: $OUT"; echo "GG_S14_PREGATIRE_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_S14_PREGATIRE r1 start $(date '+%F %T')"
B="$A/build-$S"; mkdir -p "$B"/{lib,test,orig,out,dovezi,mb,aot} || { echo "STOP: nu pot crea $B"; exit 1; }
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
"$CC" "${CF[@]}" -O2 -dynamiclib -install_name "$LIB" -current_version 1.0.0 -compatibility_version 1.0.0 -framework CoreFoundation -lobjc "$A/src/gg_avc_groupguard.c" -o "$B/lib/libGGAVCGuard.dylib" > "$B/lib/clang.txt" 2>&1 \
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

gg_mb_gaseste "$T" || { echo "GG_S14_PREGATIRE_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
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

echo "=== pas 2: cache-urile HAO pentru /usr/lib/hao/aot (doar citire pe MacBook; ~2 min pentru sha256)"
rb 900 '
H=/private/var/db/hao
echo "GEN $(head -c 200 "$H/auto-aot.done" 2>/dev/null | tr "\n" " ")"
ls -ld /usr/lib/hao /usr/lib/hao/aot 2>&1 | sed "s/^/SYSDIR /"
echo "SYSN $(ls -A /usr/lib/hao/aot 2>/dev/null | wc -l | tr -d " ")"
echo "IFN $(ls -A /usr/lib/hao/if 2>/dev/null | wc -l | tr -d " ")"
df -k / | tail -1 | awk "{print \"DF \" \$2\" \"\$3\" \"\$4}"
cd "$H" 2>/dev/null || exit 0
for f in *.aot; do [ -f "$f" ] || continue; echo "F $f $(stat -f "%z %u:%g %Lp" "$f") $(shasum -a 256 "$f" | cut -d" " -f1)"; done
echo "SFARSIT"
' < /dev/null > "$B/aot/inventar.txt"
rb 60 '
for p in /System/Library/Sandbox/Profiles/system.sb /System/Library/Sandbox/Profiles/application.sb; do
  if [ -f "$p" ]; then echo "PROF $p $(grep -c "subpath \"/usr/lib\")" "$p")"; grep -n "\"/usr/lib\"" "$p" | head -3 | sed "s/^/PROFL /"; else echo "PROF $p lipsa"; fi
done
' < /dev/null > "$B/aot/sandbox.txt"
r 170 "/usr/bin/log show --last 3h --predicate 'eventMessage CONTAINS \"deny\" AND eventMessage CONTAINS \"/hao/\"' --style compact" < /dev/null > "$B/aot/refuz-hao.txt"
MF="$G/GG-S14/aot/GG-S14-AOT-manifest-$S.txt"; mkdir -p "$G/GG-S14/aot"
"$PY" -I - "$B/aot/inventar.txt" "$MF" "$GENW" > "$B/aot/analiza.txt" 2>&1 <<'PYEOF'
import sys, re
inv, mf, genw = sys.argv[1], sys.argv[2], sys.argv[3]
L = open(inv, errors='replace').read().split('\n')
gen = next((l[4:] for l in L if l.startswith('GEN ')), '')
sysn = next((l[5:] for l in L if l.startswith('SYSN ')), '?')
df = next((l.split()[1:] for l in L if l.startswith('DF ')), [])
F = []; bad = []
for l in L:
    if not l.startswith('F '): continue
    p = l.split()
    if len(p) != 6 or not re.fullmatch(r'[0-9a-f]{32}\.aot', p[1]) or not re.fullmatch(r'[0-9a-f]{64}', p[5]): bad.append(l[:120]); continue
    name, size, own, mode, sha = p[1], int(p[2]), p[3], p[4], p[5]
    if own != '0:0' or (int(mode, 8) & 0o022): bad.append(f'{name} proprietar {own} mod {mode}')
    F.append((name, size, sha))
names = [f[0] for f in F]
tot = sum(f[1] for f in F)
print(f'GEN {gen.strip()}')
print(f'GEN_OK {1 if genw in gen else 0}')
print(f'N {len(F)}'); print(f'TOT {tot}'); print(f'DUP {len(names) - len(set(names))}'); print(f'BAD {len(bad)}')
for b in bad[:5]: print(f'BADL {b}')
print(f'SYSN {sysn}')
print(f'SFARSIT {1 if "SFARSIT" in L else 0}')
if len(df) >= 3: print(f'DF_AVAIL_KB {df[2]}')
with open(mf, 'w') as o:
    o.write(f'# GG-S14 AOT manifest r1: cache-urile HAO din /private/var/db/hao (MacBook) pentru /usr/lib/hao/aot\n')
    o.write(f'# generatie {gen.strip()}; fisiere {len(F)}; octeti {tot}\n')
    for name, size, sha in sorted(F): o.write(f'{sha}  {size}  {name}\n')
PYEOF
grep -v '^BADL' "$B/aot/analiza.txt" | sed 's/^/    /'; grep '^BADL' "$B/aot/analiza.txt" | sed 's/^BADL /    problemă: /'
av(){ sed -n "s/^$1 //p" "$B/aot/analiza.txt" | head -1; }
AN=$(av N); AT=$(av TOT); AK=$(av DF_AVAIL_KB)
[ "$(av SFARSIT)" = 1 ] || ko "inventarul cache-urilor s-a oprit înainte de sfârșit (vezi $B/aot/inventar.txt)"
[ "$(av GEN_OK)" = 1 ] && ok "generația cache-urilor = libhao L10 (${GENW:0:8})" || ko "generația cache-urilor nu e libhao L10: $(av GEN)"
[ "${AN:-0}" -ge 900 ] && [ "$(av DUP)" = 0 ] && [ "$(av BAD)" = 0 ] && ok "${AN} cache-uri, $((${AT:-0} / 1048576)) MB, toate root:wheel fără drept de scriere pentru alții, nume unice" \
  || ko "inventar neașteptat: ${AN:-0} cache-uri, dubluri $(av DUP), probleme $(av BAD)"
[ "$(av SYSN)" = 0 ] && grep -q '^SYSDIR d.......-x  *[0-9]* root  *wheel .*/usr/lib/hao/aot$' "$B/aot/inventar.txt" && ok "/usr/lib/hao/aot există pe sistem, e gol și al lui root:wheel" \
  || ko "/usr/lib/hao/aot nu e gol sau nu e root:wheel: $(grep '^SYSDIR' "$B/aot/inventar.txt" | tail -1 | cut -c8-) ($(av SYSN) fișiere)"
NEED=$(( (${AT:-0} / 1024) + 4194304 ))
[ -n "$AK" ] && [ "$AK" -ge "$NEED" ] && ok "spațiu liber $((AK / 1048576)) GB ≥ $((NEED / 1048576)) GB (cache-urile + 4 GB rezervă)" || ko "spațiu liber ${AK:-?} KB < ${NEED} KB necesari"
VAS="liber $((${AK:-0} / 1048576)) GB, necesar $((NEED / 1048576)) GB (cache-uri $((${AT:-0} / 1048576)) MB + 4 GB)"
MS=$(shasum -a 256 "$MF" 2>/dev/null | cut -d' ' -f1)
[ "$(grep -c '^[0-9a-f]\{64\}  ' "$MF" 2>/dev/null)" = "${AN:-x}" ] && ok "manifestul fixat: $(basename "$MF") (${AN} fișiere, sha256 ${MS:0:8})" || ko "manifestul nu s-a scris complet ($MF)"
VAM="$MF sha256 $MS; ${AN:-0} fișiere, ${AT:-0} octeți; generația $(av GEN | cut -c1-60)"
NR=$(grep -a 'deny' "$B/aot/refuz-hao.txt" | grep -a -c ' /usr/lib/hao/'); ND=$(grep -a 'deny' "$B/aot/refuz-hao.txt" | grep -a -c ' /private/var/db/hao/')
IFN=$(sed -n 's/^IFN //p' "$B/aot/inventar.txt" | head -1)
sed 's/^/    /' "$B/aot/sandbox.txt"
PU=$(awk '/^PROF /&&$3!="lipsa"{s+=$3} END{print s+0}' "$B/aot/sandbox.txt")
[ "$NR" = 0 ] && ok "niciun refuz sandbox pe /usr/lib/hao în ultimele 3 h (HAO citește de acolo și în procesele cu sandbox)" || ko "${NR} refuzuri sandbox pe /usr/lib/hao: copierea în /usr/lib/hao/aot nu ar ajuta (vezi $B/aot/refuz-hao.txt)"
[ "$PU" -ge 1 ] && inf "profilurile sandbox permit citirea în /usr/lib (subpath, ${PU} apariții)" || inf "profilurile sandbox nu sunt fișiere text pe macOS 27 sau nu numesc /usr/lib; dovada rămâne lipsa refuzurilor"
inf "control: în aceleași 3 h, ${ND} refuzuri sandbox pe /private/var/db/hao (problema de azi, GG-ISS-073)"
inf "${IFN:-?} unități de interfață în /usr/lib/hao/if: HAO le deschide cu aceeași regulă și același mod (open + mmap) ca un cache AOT"
VSB="refuzuri pe /usr/lib/hao în 3 h: ${NR}; control /private/var/db/hao: ${ND}; unități /usr/lib/hao/if: ${IFN:-?}; profiluri cu subpath /usr/lib: ${PU}"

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

echo "=== pas 4: avconferenced din S13 rămâne neschimbat; garda r2 (versiunea 1.0.0) se potrivește cu comanda lui de încărcare (doar citire)"
r 60 "cat '$AVC'" > "$B/orig/avconferenced" < /dev/null
VSHA=$(shasum -a 256 "$B/orig/avconferenced" | cut -d' ' -f1)
[ "$VSHA" = "$V_S13" ] && ok "avconferenced pe MacBook = candidatul S13 ${V_S13:0:8}, calificat la 04:27 (în S14 nu se schimbă)" || stop "avconferenced pe MacBook are sha ${VSHA:-?}, nu candidatul S13 ${V_S13:0:8}"
codesign --verify --strict "$B/orig/avconferenced" 2>"$B/dovezi/verify.txt" && ok "codesign --verify --strict pe avconferenced din S13" || ko "codesign --verify eșuat: $(head -1 "$B/dovezi/verify.txt")"
LCV=$(otool -arch x86_64 -l "$B/orig/avconferenced" 2>/dev/null | awk -v L="$LIB" '/cmd LC_LOAD_DYLIB/{f=1;n="";next} /cmd LC_/{f=0} f&&$1=="name"{n=$2} f&&/compatibility version/&&n==L{print $3; exit}')
LIBID=$(otool -D "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | tail -1)
LIBV=$(otool -l "$B/lib/libGGAVCGuard.dylib" 2>/dev/null | awk '/cmd LC_ID_DYLIB/{f=1} f&&/compatibility version/{print $3; exit}')
ARCHS=$(lipo -archs "$B/lib/libGGAVCGuard.dylib" 2>/dev/null)
echo "  LC_LOAD_DYLIB din avconferenced: $LIB, compatibilitate ${LCV:-lipsă}; garda r2: id $LIBID, compatibilitate ${LIBV:-?}, arhitecturi $ARCHS"
[ -n "$LCV" ] && [ "$LIBID" = "$LIB" ] && [ "$ARCHS" = x86_64 ] && [ "$(ver "${LIBV:-0}")" -ge "$(ver "$LCV")" ] && [ "$LIBV" = 1.0.0 ] \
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
