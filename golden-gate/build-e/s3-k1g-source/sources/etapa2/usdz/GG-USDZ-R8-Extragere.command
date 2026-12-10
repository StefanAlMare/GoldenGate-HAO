#!/bin/bash
# GG-USDZ-R8-Extragere r1 (09.12, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §4, §5.1, §4.2, §7) — DOAR CITIRE.
# Nimic instalat, nimic compilat, Preview NU se deschide, HAO nu rulează. /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS,
# OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă. Pe MacBook se lucrează doar în
# ~/Developer/GG-USDZR8 (șters la final; datele rămân pe iMac). Durată estimată 2–6 min.
#   1  gg_dsc_r8.py r1 pe cache-ul arm64e real, pe CALE EXACTĂ: libusd_ms, CoreUSDEdit (binarul principal), libc++, libdyld:
#      segmentele octet cu octet, comenzile de încărcare, exporturile, LC_FUNCTION_STARTS, simbolurile (globale + importuri),
#      pointerii din date cu ținta numită exact, referințele din cod în afara imaginii (BL/B, ADRP+LDR, ADRP+ADD, insulele),
#      inițializatorii (__mod_init_func / __init_offsets) și secțiunile OpenUSD pxrctor/pxrdtor
#   2  gg_dsc_imports_r2.py (selecție pe cale exactă, corectura §4.2) pentru CoreUSDEdit și libusd_ms + dependențele verificate
#   3  inventarul R6E instalat (doar listare și sha256): /usr/lib/hao, /usr/libexec/hao, definițiile; bibliotecile pe care
#      le caută identitatea (Kepler) lângă ea — pentru reconcilierea mediului privat r7 (GG_E_KEPLER REFUSED în priv)
# Rezultatele: GG-ETAPA2/usdz/r8-<ora>/ (raport.txt + r8.tar.gz). Verdict: GG_USDZ_R8=GATA|OPRIT ...; ultima: GG_USDZ_R8_END
set -u
G="$HOME/Desktop/Golden"; U="$G/GG-ETAPA2/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r8-$S"; mkdir -p "$OUT"
PX="$U/gg_dsc_r8.py"; PI="$U/gg_dsc_imports_r2.py"; CP="/tmp/gg-usdzr8-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R8 extragere start $(date '+%F %T')"
for f in "$PX" "$PI"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; echo "GG_USDZ_R8=OPRIT (lipsește $f)"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; echo "GG_USDZ_R8=OPRIT (sha)"; exit 1; }; }
pin "$PX" 268b1ded; pin "$PI" 52cb8c75
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; echo "GG_USDZ_R8=OPRIT (MacBook negăsit)"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; echo "GG_USDZ_R8=OPRIT (SSH)"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_USDZ_R8=OPRIT (MacBook ocupat)"; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR8"; mkdir -p "${HOME:?}/Developer/GG-USDZR8/in"' && \
"${SCP[@]}" "$PX" "$PI" "$TARGET:Developer/GG-USDZR8/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 1800; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-USDZR8"; O="$M/r8"; PY=/opt/local/bin/python3.14; V=""
caffeinate -ims -w $$ &
fin(){ echo "GG_USDZ_R8_REMOTE=${V:-NEDETERMINAT}"; echo "GG_USDZ_R8_REMOTE_END"; exit 0; }
[ -x "$PY" ] || { V="OPRIT (lipsește $PY)"; fin; }
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
[ -n "$C" ] || { V="OPRIT (cache-ul arm64e nu e lizibil în niciuna din cele 3 căi ale HAO)"; fin; }
mkdir -p "$O"
echo "=== 0: sistemul (doar citire)"
echo "  $(sw_vers -productVersion) $(sw_vers -buildVersion) | $(sysctl -n hw.model) | cache $C ($(stat -f %z "$C") B, $(ls "$C".* 2>/dev/null | grep -v -E '\.(map|atlas|json)$' | wc -l | tr -d ' ') fișiere însoțitoare)"
echo "=== 1: gg_dsc_r8.py r1 pe cale exactă (doar citire)"
s=$(date +%s); "$PY" -I "$M/in/gg_dsc_r8.py" "$C" "$O" < /dev/null > "$O/r8.out" 2>&1; r=$?
echo "  rc=$r în $(( $(date +%s)-s )) s"
grep -v '^  mapare ' "$O/r8.out" | cut -c1-220 | sed 's/^/  /' | head -90
grep -q 'GG_USDZ_R8_EXTRAGERE=GATA' "$O/r8.out" || V="OPRIT (extragerea nu s-a încheiat; vezi r8.out)"
echo "=== 2: gg_dsc_imports_r2.py pe cale exactă (corectura §4.2)"
for p in /System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit /usr/lib/usd/libusd_ms.dylib; do
  n=$(basename "$p")
  "$PY" -I "$M/in/gg_dsc_imports_r2.py" "$C" "$p" "$O/imp-$n.tsv" < /dev/null > "$O/imp-$n.txt" 2>&1
  echo "  $n: rc=$? | $(head -1 "$O/imp-$n.txt" | cut -c1-170)"
  echo "    dependențe: $(grep -c '^   ' "$O/imp-$n.txt"), absente din cache-ul arm64e: $(grep -c 'arm64e: NU' "$O/imp-$n.txt"), doar arm64e (oaspete): $(grep -c 'OASPETE' "$O/imp-$n.txt") | $(grep -m1 '^importuri:' "$O/imp-$n.txt")"
done
echo "=== 3: R6E instalat (doar listare și sha256)"
{ for d in /usr/lib/hao /usr/libexec/hao "/Library/Application Support/hao/definitions"; do echo "== $d"; ls -laO "$d" 2>&1; done
  echo "== sha256"; find /usr/lib/hao /usr/libexec/hao -maxdepth 1 -type f -print0 2>/dev/null | xargs -0 shasum -a 256 2>/dev/null
  for f in /usr/lib/hao/*.dylib; do echo "== $f"; otool -L "$f" 2>/dev/null | sed 1d | head -30
    strings -a "$f" 2>/dev/null | grep -E '^lib[A-Za-z0-9_+-]+\.dylib$|^GG_E_[A-Z0-9_]+ ' | sort -u | head -40; done; } > "$O/hao-instalat.txt" 2>&1
echo "  $(grep -c . "$O/hao-instalat.txt") linii; bibliotecile din /usr/lib/hao:"
ls -1 /usr/lib/hao 2>/dev/null | tr '\n' ' ' | cut -c1-400 | sed 's/^/    /'; echo
echo "  caută lângă ea (șiruri lib*.dylib din libhao_identity): $(strings -a /usr/lib/hao/libhao_identity.dylib 2>/dev/null | grep -E '^lib[A-Za-z0-9_+-]+\.dylib$' | sort -u | tr '\n' ' ')"
cd "$M" && tar czf "$M/r8.tar.gz" r8 && echo "  arhivă $(stat -f %z "$M/r8.tar.gz") B, sha256 $(shasum -a 256 "$M/r8.tar.gz" | cut -c1-16)" || V="OPRIT (arhiva)"
[ -z "$V" ] && V="GATA (date extrase; nimic rulat sau modificat)"
fin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-USDZR8/r8.tar.gz" "$OUT/" 2>/dev/null && tar tzf "$OUT/r8.tar.gz" >/dev/null 2>&1 \
  && echo "  date pe iMac: $OUT/r8.tar.gz ($(stat -f %z "$OUT/r8.tar.gz") B, sha256 $(shasum -a 256 "$OUT/r8.tar.gz" | cut -c1-16), $(tar tzf "$OUT/r8.tar.gz" | wc -l | tr -d ' ') fișiere)" \
  || echo "  ATENȚIE: arhiva nu a venit întreagă pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR8"; [ -e "$HOME/Developer/GG-USDZR8" ] && echo "ATENȚIE: a rămas GG-USDZR8" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
[ -s "$OUT/r8.tar.gz" ] && echo "GG_USDZ_R8=GATA" || echo "GG_USDZ_R8=OPRIT (fără date)"
echo "GG_USDZ_R8_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R8=.*' "$OUT/raport.txt"
