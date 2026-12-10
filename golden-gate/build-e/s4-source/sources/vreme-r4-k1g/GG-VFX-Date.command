#!/bin/bash
# GG-VFX-Date r1 (10.12, ISS-060 fundalul dinamic al Vremii) — DOAR CITIRE pe MacBook. O singură parolă SSH, fără sudo, ~3–6 min.
# Cauza găsită în jurnalul Dupa r2 (17:25): efectele VFX ale Vremii (particle_quad_vert, custom_mesh_vert,
#   WeatherVNDefaultBackground) nu se compilează: compilatorul GPU vechi răspunde „Unhandled metadata type: air.amplification_id”.
#   Reparația trebuie făcută sistemic în HAO, pe drumul compilatorului (pentru toate procesele și toate GPU-urile), fără fișiere Apple
#   modificate. Scriptul strânge doar ce trebuie pentru construirea ei:
#   1  compilatoarele GPU de pe MacBook (GeForce, Intel): care refuză air.amplification_id
#   2  unde stau shaderele VFX/Vremii și ce cer (amplification_id, particle_quad_vert, custom_mesh_vert, vfx_custom_shader)
#   3  tot sistemul: ce alte shadere precompilate cer air.amplification_id (domeniul reparației sistemice)
#   4  rapoartele MTLCompilerService de la pornire (căderile conținute de garda compilatorului)
#   5  copii pe iMac, DOAR pentru citire statică locală (nu se redistribuie): shaderele VFX/Vremii găsite, libLLVM 3802,
#      MTLCompiler 32023, compilatoarele GPU care refuză; apoi pe iMac: funcțiile LLVM disponibile pentru rescrierea shaderului.
# Nimic nu se instalează sau se modifică pe MacBook. Rezultate: GG-VREME-R4/rapoarte/VFX-Date-<ora>/ (raport.txt, bin/).
# Linia finală: GG_VFX_DATE=PASS|ATENTIE motiv.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-VREME-R4"; TS=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/VFX-Date-$TS"
mkdir -p "$OUT/bin" || { echo "STOP: nu pot crea $OUT"; exit 1; }
read -r -d '' REM <<'RMT'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1 1>&2                                   # raportul merge pe stderr, arhiva tar pe descriptorul 3 (stdout-ul SSH)
T=/tmp/gg-vfxd.$$; trap 'rm -f "$T".*' EXIT
b=$(sysctl -n kern.boottime | sed -n -E 's/^\{ sec = ([0-9]+),.*/\1/p'); N=$(date +%s)
case "$b" in ''|*[!0-9]*) b="";; esac
if [ -n "$b" ] && { [ "$b" -lt 1700000000 ] || [ "$b" -gt "$N" ]; }; then b=""; fi
S=""; [ -n "$b" ] && S=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "=== 0: sistemul"
echo "  macOS $(sw_vers -productVersion) $(sw_vers -buildVersion) | pornit: ${S:-NECUNOSCUT} | snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo "  biblioteca Kepler: $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12) | Vremea: $(pgrep -x Weather | head -1 || true)"
perl -e 'alarm 60; exec @ARGV' system_profiler SPDisplaysDataType 2>/dev/null | grep -E 'Chipset Model|Metal|Online|Main Display|Automatic Graphics' | sed 's/^ */  /' | head -12
echo "=== 1: compilatoarele GPU — cine refuză air.amplification_id"
for f in /System/Library/Extensions/*.bundle/Contents/MacOS/* \
         /System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/*/Libraries/*.dylib \
         /System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/*/MTLCompiler; do
  [ -f "$f" ] || continue
  case "$f" in /System/Library/Extensions/*) case "$f" in *AIR*|*MTL*|*Metal*|*GraphicsShared*|*IGIL*) ;; *) continue;; esac;; esac
  u=$(grep -a -c -F 'Unhandled metadata type' "$f" 2>/dev/null); a=$(grep -a -c -F 'amplification' "$f" 2>/dev/null)
  echo "  unhandled=${u:-0} amplification=${a:-0} $(stat -f '%z' "$f") B $(shasum -a 256 "$f" | cut -c1-12)  $f"
  if [ "${u:-0}" != 0 ]; then echo "$f" >> "$T.cp"; fi
done
echo "=== 2: VFX și Vremea — unde sunt shaderele fundalului"
{ for d in /System/Library/PrivateFrameworks /System/Library/Frameworks /System/Volumes/Preboot/Cryptexes/OS/System/Library/PrivateFrameworks /System/Volumes/Preboot/Cryptexes/OS/System/Library/Frameworks; do
    ls -d "$d"/*VFX*.framework "$d"/RealityKit.framework "$d"/RealityFoundation.framework 2>/dev/null; done
  ls -d /System/Applications/Weather.app /System/Library/PrivateFrameworks/Weather*.framework 2>/dev/null; } | sort -u > "$T.dirs"
sed 's/^/  director: /' "$T.dirs"
P='particle_quad_vert|custom_mesh_vert|vfx_custom_shader|amplification_id|WeatherVNDefaultBackground'
while read -r d; do find "$d" -type f -size -200000k 2>/dev/null; done < "$T.dirs" | while read -r f; do
  if grep -a -q -E "$P" "$f" 2>/dev/null; then
    printf '  %10s B amp=%s pqv=%s cmv=%s vfxcs=%s bg=%s  %s\n' "$(stat -f '%z' "$f")" \
      "$(grep -a -c -F amplification_id "$f")" "$(grep -a -c -F particle_quad_vert "$f")" "$(grep -a -c -F custom_mesh_vert "$f")" \
      "$(grep -a -c -F vfx_custom_shader "$f")" "$(grep -a -c -F WeatherVNDefaultBackground "$f")" "$f"
    echo "$f" >> "$T.vfx"
  fi
done
echo "  fișiere VFX/Vremea cu shaderele fundalului: $(cat "$T.vfx" 2>/dev/null | wc -l | tr -d ' ')"
echo "=== 3: tot sistemul — shadere precompilate (.metallib) care cer air.amplification_id"
perl -e 'alarm 240; exec @ARGV' /bin/bash -c 'find /System/Library /System/Applications /System/Volumes/Preboot/Cryptexes/OS/System /System/Volumes/Preboot/Cryptexes/App 2>/dev/null -name "*.metallib" -type f -print0' > "$T.ml0"
echo "@@FIND $?"
tr '\0' '\n' < "$T.ml0" | sort -u > "$T.ml"; echo "  shadere precompilate găsite: $(wc -l < "$T.ml" | tr -d ' ')"
tr '\n' '\0' < "$T.ml" | perl -e 'alarm 240; exec @ARGV' xargs -0 grep -l -a -F air.amplification_id > "$T.amp" 2>/dev/null
echo "@@GREP $?"
echo "  dintre ele cer air.amplification_id: $(wc -l < "$T.amp" | tr -d ' ')"
sed -E 's#^(/System/Volumes/Preboot/Cryptexes/[A-Za-z]+)?/System/(Library/(Private)?Frameworks|Applications|Library)/([^/]+)/.*#\4#' "$T.amp" | sort | uniq -c | sort -rn | head -40 | sed 's/^/    /'
head -80 "$T.amp" | while read -r f; do echo "    $(stat -f '%z' "$f") B  $f"; done
echo "=== 4: rapoartele MTLCompilerService de la pornire"
if [ -n "$S" ]; then
  for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do
    find "$d" -maxdepth 1 -type f -name 'MTLCompilerService*' -newermt "$S" 2>/dev/null; done | sort | tail -10 > "$T.ips"
  echo "  rapoarte: $(wc -l < "$T.ips" | tr -d ' ')"; cat "$T.ips" >> "$T.cp"
else echo "  ora pornirii necitibilă: secțiunea sărită"; fi
echo "=== 5: copiile pentru iMac (doar citire statică locală)"
for f in /System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/3802/Libraries/libLLVM.dylib \
         /System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler; do [ -f "$f" ] && echo "$f" >> "$T.cp"; done
TOT=0; : > "$T.tar"
cat "$T.cp" "$T.vfx" 2>/dev/null | sort -u | while read -r f; do
  z=$(stat -f '%z' "$f"); TOT=$((TOT + z))
  if [ "$TOT" -gt 450000000 ]; then echo "  SĂRIT (peste 450 MB în total): $f"; TOT=$((TOT - z)); continue; fi
  echo "$f" >> "$T.tar"
done
echo "  fișiere de copiat: $(wc -l < "$T.tar" | tr -d ' ')"
echo "@@SFARSIT"
tar -cf - -T "$T.tar" 2>/dev/null >&3
RMT
{
echo "GG_VFX_DATE r1 start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "GG_VFX_DATE=FAIL MacBook negăsit"; exit 1; }
echo "conectare la $GG_MB_TINTA (parola SSH a MacBook-ului, o dată; durează câteva minute)"
perl -e 'alarm 900; exec @ARGV' ssh -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" "$GG_MB_TINTA" 'bash -s' <<< "$REM" 2> "$OUT/macbook.txt" | (cd "$OUT/bin" && tar -xf - 2>/dev/null)
grep -v -E '^@@' "$OUT/macbook.txt"
r=""
grep -q '^@@SFARSIT' "$OUT/macbook.txt" || r="${r}citire_incompleta,"
for x in FIND GREP; do v=$(sed -n "s/^@@$x //p" "$OUT/macbook.txt"); [ "$v" = 142 ] && r="${r}scanare_trunchiata_${x},"; done
echo "=== 6: pe iMac — copiile primite"
find "$OUT/bin" -type f | sort | while read -r f; do echo "  $(stat -f '%z' "$f") B $(shasum -a 256 "$f" | cut -c1-12)  ${f#$OUT/bin}"; done
L="$OUT/bin/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/3802/Libraries/libLLVM.dylib"
if [ -f "$L" ]; then
  nm -gU "$L" 2>/dev/null | awk '{print $NF}' | grep '^_LLVM' | sort -u > "$OUT/libLLVM3802-capi.txt"
  echo "  libLLVM 3802: $(wc -l < "$OUT/libLLVM3802-capi.txt" | tr -d ' ') funcții C exportate; cele necesare rescrierii:"
  for s in LLVMParseBitcodeInContext LLVMParseBitcodeInContext2 LLVMWriteBitcodeToMemoryBuffer LLVMGetNamedMetadataNumOperands \
           LLVMGetNamedMetadataOperands LLVMGetMDNodeNumOperands LLVMGetMDNodeOperands LLVMGetMDString LLVMMDStringInContext \
           LLVMMDNodeInContext LLVMReplaceAllUsesWith LLVMMoveBasicBlockAfter LLVMAddFunction LLVMDeleteFunction LLVMGetParam \
           LLVMCountParams LLVMFunctionType LLVMSetValueName LLVMGetValueName LLVMValueAsMetadata LLVMMetadataAsValue \
           LLVMReplaceMDNodeOperandWith LLVMConstInt LLVMGetFirstFunction LLVMGetNextFunction LLVMAppendExistingBasicBlock; do
    if grep -q -x "_$s" "$OUT/libLLVM3802-capi.txt"; then echo "    da  $s"; else echo "    NU  $s"; fi; done
else r="${r}fara_libLLVM3802,"; fi
M="$OUT/bin/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler"
[ -f "$M" ] && echo "  MTLCompiler 32023: $(strings -a "$M" | grep -c -E 'MTLCompilerBuildRequest') nume de intrare ale pluginului; importă dlsym: $(nm -u "$M" 2>/dev/null | grep -c '_dlsym$')"
grep -q 'fișiere VFX/Vremea cu shaderele fundalului: [1-9]' "$OUT/macbook.txt" || r="${r}shadere_VFX_negasite,"
echo "Raport: $OUT/raport.txt"
if [ -z "$r" ]; then echo "GG_VFX_DATE=PASS datele pentru reparația air.amplification_id sunt strânse"
else echo "GG_VFX_DATE=ATENTIE ${r%,}"; fi
} 2>&1 | tee "$OUT/raport.txt"
