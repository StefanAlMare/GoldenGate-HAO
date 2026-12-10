#!/bin/bash
# GG-USDZ-R13-Fapte r1 (09.12, GG-ISS-032) — DOAR CITIRE, ~1–3 min, o singură parolă (MacBook), fără sudo.
# R12 (21:01): 16 r2 a închis frontiera alias (0 copii native), dar Preview cade cu SIGSEGV la 0x10. Analiza offline
# (cache-ul extras în R8): PlugPlugin::_Load deschide biblioteca pluginului de randare (_USDKit_RealityKit, forma scurtă)
# și cere dlsym(handle, "USDLib_PostPluginLoadCallback") → NULL („post-load callback not found”), tipurile pluginului
# nu se înregistrează („No renderer plugins found!”), iar AppleRTImagingGLEngine (CoreUSDEdit) construiește un
# HdSceneDelegate cu indexul de randare nul → citire la 0x10. Sub dyld, dlsym pe un handle dlopen (fără RTLD_FIRST)
# caută în imagine ȘI în dependențele ei; HAO caută doar în imagine și în re-exporturi. Comanda stabilește din cache-ul
# arm64e real dacă simbolul stă într-o dependență (atunci reparația sistemică e căutarea dyld completă în dlsym):
#   1  imaginea pluginului: dependențele, exportul propriu, plugInfo încorporat
#   2  ordinea dyld pentru dlsym(handle) și primul exportator
#   3  toate imaginile din cache care exportă simbolul
#   4  toate plugInfo.json de pe disc cu RunPostPluginLoadCallback: exportă singure sau prin dependențe
#   5  extragerea imaginii pluginului (gg_dsc_r8.py, ca R8) pentru analiza offline
# Nimic instalat, nimic compilat, Preview NU se deschide, HAO nu rulează. Pe MacBook doar ~/Developer/GG-USDZR13
# (șters la final). Rezultatele: GG-ETAPA2/usdz/r13f-<ora>/. Ultima linie: GG_USDZ_R13F_END.
set -u
G="$HOME/Desktop/Golden"; U="$G/GG-ETAPA2/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r13f-$S"; mkdir -p "$OUT"
PX="$U/gg_dsc_r8.py"; PF="$U/r13/gg_usd_r13.py"; CP="/tmp/gg-usdzr13-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R13F start $(date '+%F %T')"
for f in "$PX" "$PF"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; echo "GG_USDZ_R13F=OPRIT (lipsește $f)"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; echo "GG_USDZ_R13F=OPRIT (sha)"; exit 1; }; }
pin "$PX" 268b1ded; pin "$PF" 0c84c926
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; echo "GG_USDZ_R13F=OPRIT (MacBook negăsit)"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; echo "GG_USDZ_R13F=OPRIT (SSH)"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_USDZ_R13F=OPRIT (MacBook ocupat)"; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR13"; mkdir -p "${HOME:?}/Developer/GG-USDZR13/in"' && \
"${SCP[@]}" "$PX" "$PF" "$TARGET:Developer/GG-USDZR13/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 1200; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-USDZR13"; O="$M/r13"; PY=/opt/local/bin/python3.14; V=""
caffeinate -ims -w $$ &
fin(){ echo "GG_USDZ_R13F_REMOTE=${V:-NEDETERMINAT}"; echo "GG_USDZ_R13F_REMOTE_END"; exit 0; }
[ -x "$PY" ] || { V="OPRIT (lipsește $PY)"; fin; }
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
[ -n "$C" ] || { V="OPRIT (cache-ul arm64e nu e lizibil)"; fin; }
mkdir -p "$O"
echo "  $(sw_vers -productVersion) $(sw_vers -buildVersion) | cache $C"
echo "=== 1–4: gg_usd_r13.py (doar citire)"
s=$(date +%s); "$PY" -I "$M/in/gg_usd_r13.py" "$C" "$O" < /dev/null > "$O/r13.out" 2>&1; r=$?
echo "  rc=$r în $(( $(date +%s)-s )) s"
cut -c1-260 "$O/r13.out" | sed 's/^/  /' | head -150
grep -q 'GG_USDZ_R13_FAPTE=GATA' "$O/r13.out" || V="OPRIT (analiza nu s-a încheiat; vezi r13.out)"
echo "=== 5: extragerea imaginii pluginului (gg_dsc_r8.py, ca R8)"
s=$(date +%s); "$PY" -I "$M/in/gg_dsc_r8.py" "$C" "$O/img" /System/Library/Frameworks/_USDKit_RealityKit.framework/Versions/A/_USDKit_RealityKit < /dev/null > "$O/img.out" 2>&1; r=$?
echo "  rc=$r în $(( $(date +%s)-s )) s | $(grep -E '^== |GATA|EROARE|LIPSE' "$O/img.out" | head -4 | tr '\n' ' ' | cut -c1-240)"
cd "$M" && tar czf "$M/r13.tar.gz" r13 && echo "  arhivă $(stat -f %z "$M/r13.tar.gz") B" || V="OPRIT (arhiva)"
[ -z "$V" ] && V="GATA (fapte extrase; nimic rulat sau modificat)"
fin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-USDZR13/r13.tar.gz" "$OUT/" 2>/dev/null && tar tzf "$OUT/r13.tar.gz" >/dev/null 2>&1 \
  && echo "  date pe iMac: $OUT/r13.tar.gz ($(stat -f %z "$OUT/r13.tar.gz") B, $(tar tzf "$OUT/r13.tar.gz" | wc -l | tr -d ' ') fișiere)" \
  || echo "  ATENȚIE: arhiva nu a venit întreagă pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR13"; [ -e "$HOME/Developer/GG-USDZR13" ] && echo "ATENȚIE: a rămas GG-USDZR13" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
[ -s "$OUT/r13.tar.gz" ] && echo "GG_USDZ_R13F=GATA" || echo "GG_USDZ_R13F=OPRIT (fără date)"
echo "GG_USDZ_R13F_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R13F=.*' "$OUT/raport.txt"
