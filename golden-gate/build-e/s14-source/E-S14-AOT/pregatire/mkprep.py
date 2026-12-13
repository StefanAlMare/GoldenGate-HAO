# mkprep.py — GG-S14-Pregatire.command (comanda 26) din calificarea gărzii r3 (f6151e82): garda r2 refăcută cu versiunea 1.0.0,
# fără probele de apel (făcute în comanda 24), plus inventarul cache-urilor HAO pentru /usr/lib/hao/aot (ISS-076/ISS-073, decizia proprietar 13.12 18:05).
# Folosire: python3 mkprep.py <GG-S12-GardaAVC-Calificare.command r3> <ieșire>
import hashlib, sys
SRC, DST = sys.argv[1], sys.argv[2]
s = open(SRC, encoding='utf-8').read(); assert hashlib.sha256(s.encode()).hexdigest().startswith('f6151e82'), 'calificarea r3 nu e f6151e82'
class T:
    def __init__(self, s): self.s = s
    def rep(self, a, b, n=1):
        c = self.s.count(a); assert c == n, (a[:90], c, n); self.s = self.s.replace(a, b)
    def lines(self, i, j, new):
        L = self.s.split('\n'); L[i - 1:j] = new.split('\n'); self.s = '\n'.join(L)
t = T(s)
L = t.s.split('\n'); assert L[1].startswith('# GG-S12-GardaAVC-Calificare r3') and L[18] == 'set -u', (L[1][:40], L[18])
t.lines(2, 18, '''# GG-S14-Pregatire r1 (13.12.2026) — comanda 26: ce intră în S14, verificat înainte de construirea tranzacției.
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
#   GG_AOT_SANDBOX, GG_S14_PREGATIRE=PASS|FAIL. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/S14-Pregatire-<ora>.txt.''')
t.rep('S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/GardaAVC-Calificare-$S.txt";', 'S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S14-Pregatire-$S.txt";')
t.rep('VC=""; VFT="neefectuată"; VMB="neefectuată"', 'VC=""; VAM="?"; VAS="?"; VSB="?"; GENW=0b9606298be234608c1719e2dec3e8d9   # generația = LC_UUID libhao L10')
t.rep('echo "GG_GAVC_V=${VV:-?}"; echo "GG_GAVC_CANDIDAT=${VC:-?}"; echo "GG_GAVC_FT_PRIMIT=${VFT}"; echo "GG_GAVC_MOBIL=${VMB}"\n'
      '  [ "$FAIL" = 0 ] && echo "GG_GAVC_CALIFICARE=PASS" || echo "GG_GAVC_CALIFICARE=FAIL"\n'
      '  echo "Raport: $OUT"; echo "GG_GAVC_END $(date \'+%F %T\')";',
      'echo "GG_GAVC_V=${VV:-?}"; echo "GG_GAVC_CANDIDAT=${VC:-?}"; echo "GG_AOT_MANIFEST=${VAM}"; echo "GG_AOT_SPATIU=${VAS}"; echo "GG_AOT_SANDBOX=${VSB}"\n'
      '  [ "$FAIL" = 0 ] && echo "GG_S14_PREGATIRE=PASS" || echo "GG_S14_PREGATIRE=FAIL"\n'
      '  echo "Raport: $OUT"; echo "GG_S14_PREGATIRE_END $(date \'+%F %T\')";')
t.rep('echo "GG_GAVC_CALIFICARE r3 start $(date \'+%F %T\')"', 'echo "GG_S14_PREGATIRE r1 start $(date \'+%F %T\')"')
t.rep('B="$A/build-$S"; mkdir -p "$B"/{lib,test,orig,out,dovezi,mb}', 'B="$A/build-$S"; mkdir -p "$B"/{lib,test,orig,out,dovezi,mb,aot}')
t.rep('-O2 -dynamiclib -install_name "$LIB" -framework', '-O2 -dynamiclib -install_name "$LIB" -current_version 1.0.0 -compatibility_version 1.0.0 -framework')
t.rep('echo "GG_GAVC_END (MacBook negăsit)"', 'echo "GG_S14_PREGATIRE_END (MacBook negăsit)"')
# pas 2: probele de apel -> inventarul cache-urilor
a = t.s.index('echo "=== pas 2: întârzierea apelurilor pe MacBook'); b = t.s.index('echo "=== pas 3: testele gărzii pe MacBook')
t.s = t.s[:a] + r'''echo "=== pas 2: cache-urile HAO pentru /usr/lib/hao/aot (doar citire pe MacBook; ~2 min pentru sha256)"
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

''' + t.s[b:]
# ask/enter erau doar pentru probele de apel (scoase): nu rămân definiții nefolosite
t.rep("ask(){ local a; sleep 0.5; printf '\\n>>> %s [d = da / n = nu / ? = nu știu]: ' \"$1\" > /dev/tty; read -r a < /dev/tty; echo \"$a\"; }\n", '')
t.rep("enter(){ sleep 0.5; printf '\\n>>> %s\\n    Apasă Enter când ai terminat. ' \"$1\" > /dev/tty; read -r _ < /dev/tty; }\n", '')
# pas 4: textul și versiunea exactă
t.rep('echo "=== pas 4: avconferenced din S13 rămâne neschimbat; garda r2 se potrivește cu comanda lui de încărcare (doar citire)"',
      'echo "=== pas 4: avconferenced din S13 rămâne neschimbat; garda r2 (versiunea 1.0.0) se potrivește cu comanda lui de încărcare (doar citire)"')
t.rep('[ "$(ver "${LIBV:-0}")" -ge "$(ver "$LCV")" ] \\\n  && ok', '[ "$(ver "${LIBV:-0}")" -ge "$(ver "$LCV")" ] && [ "$LIBV" = 1.0.0 ] \\\n  && ok')
for bad in ('proba(', 'cronologie', 'VFT', 'VMB', 'GG_GAVC_CALIFICARE', 'aplicatii inchise'):
    assert bad not in t.s, bad
open(DST, 'w', encoding='utf-8').write(t.s)
print('pregatire', hashlib.sha256(t.s.encode()).hexdigest()[:8])
