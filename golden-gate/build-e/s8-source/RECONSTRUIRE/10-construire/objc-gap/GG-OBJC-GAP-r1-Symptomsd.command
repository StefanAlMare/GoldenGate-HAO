#!/bin/bash
# GG-OBJC-GAP-r1-Symptomsd r2 (10.12.2026, GG-ISS-062; mandatul GG-MBP91-S4-ACTION-R1 §4.3) — pregătirea încărcării OBJC-GAP r1 în symptomsd,
# cu mecanismul deja aprobat pentru Spotlight (rețeta Build E nr. 12, GG-SPOTLIGHT-R1/GG-HAO-X86-OBJC-GAP/GG-OBJC-GAP-Construire r0).
# Rulează pe iMac. Pe MacBook DOAR citește /usr/libexec/symptomsd prin SSH (fără sudo, nu scrie nimic acolo). NIMIC INSTALAT.
#   1. biblioteca = build/libGGX86ObjCGap-r1-candidat.dylib e047a436 (GG-S4-Privat PASS 20:32), NU se reconstruiește
#   2. symptomsd original de pe MacBook: sha, semnătura Apple (platform), felia x86_64, entitlements
#   3. + LC_LOAD_DYLIB /usr/lib/hao/libGGX86ObjCGap.dylib DOAR în felia x86_64 (tools/add_load_dylib.py a068fc13, același ca r0) + semnătură ad hoc
#      cu identificator / entitlements / flags / runtime păstrate; de două ori, sha identic (determinism)
# Ieșire: GG-ETAPA2/objcgap-r1/build-<ora>/out/{symptomsd,libGGX86ObjCGap.dylib} + SHA256SUMS + tinte.txt (citite de GG-SNAPSHOT-S4).
# Linia finală: GG_OBJCGAP_SYMPTOMSD=PASS|FAIL symptomsd_orig=… symptomsd_nou=…
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/objcgap-r1"; S=$(date +%Y%m%d-%H%M%S)
O="$R/build-$S"; OUT="$G/GG-ETAPA2/rapoarte/OBJCGAP-Symptomsd-$S.txt"; mkdir -p "$O"/{orig,out,out2,dovezi} "$G/GG-ETAPA2/rapoarte"
TOOL="$G/GG-SPOTLIGHT-R1/GG-HAO-X86-OBJC-GAP/tools/add_load_dylib.py"; GAP="$G/GG-ETAPA2/build/libGGX86ObjCGap-r1-candidat.dylib"
GAPSHA=e047a436ef162c13d9b6a9f1b4e2b08f460b179e4ebf6d7e5e21ed97ed2599fd
LIB=/usr/lib/hao/libGGX86ObjCGap.dylib; N=symptomsd; SRC=/usr/libexec/symptomsd
# r2: antetul symptomsd are doar 56 B liberi; comanda pentru LIB (34 caractere) cere 64 B. Se încarcă prin numele scurt LOADP (27 caractere → 56 B),
#     o legătură simbolică în /usr/lib/hao către LIB (aceeași imagine; dyld urmează legătura). Regula pentru orice daemon cu antet strâmt.
LOADP=/usr/lib/hao/libGGGap.dylib
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
F=0; ko(){ echo "  FAIL $*"; F=$((F+1)); }; stop(){ echo "STOP: $*"; echo "GG_OBJCGAP_SYMPTOMSD=FAIL $*"; exit 1; }
echo "GG_OBJCGAP_SYMPTOMSD start $(date '+%F %T')"
PY=$(command -v python3); [ -n "$PY" ] || stop "python3 lipsește pe iMac"
[ "$(shasum -a 256 "$TOOL" | cut -c1-8)" = a068fc13 ] || stop "unealta add_load_dylib.py lipsește sau diferă (a068fc13)"
[ "$(shasum -a 256 "$GAP" | cut -d' ' -f1)" = "$GAPSHA" ] || stop "OBJC-GAP r1 lipsește sau diferă (e047a436)"
cp "$GAP" "$O/out/libGGX86ObjCGap.dylib" && codesign --verify --strict "$O/out/libGGX86ObjCGap.dylib" || stop "biblioteca OBJC-GAP r1"
echo "=== 1. biblioteca: OBJC-GAP r1 e047a436 / $(dwarfdump --uuid "$GAP" | awk '{print $2; exit}') (nereconstruită)"
. "$G/GG-RETEA/gg-macbook.sh" || stop "lipsește GG-RETEA/gg-macbook.sh"; GG_MB_ORA=0
gg_mb_gaseste "${1:-}" || stop "MacBook negăsit"; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="/tmp/gg-gap1-%C" -o ControlPersist=5m "${GG_MB_SSHID[@]}" "$T")
echo "=== 2. symptomsd original de pe MacBook (doar citire)"
"${SSH[@]}" "cat '$SRC'" > "$O/orig/$N" || stop "nu pot citi $SRC"
OSHA=$(shasum -a 256 "$O/orig/$N" | cut -d' ' -f1); echo "  $SRC sha $OSHA $(stat -f %z "$O/orig/$N") B"
echo "  atribute pe MacBook: $("${SSH[@]}" "stat -f '%Sf %Lp %u:%g' '$SRC'"); /usr/lib/hao: $("${SSH[@]}" "stat -f '%Sf %Lp %u:%g' /usr/lib/hao")"
echo "  librăria instalată acum: $("${SSH[@]}" "shasum -a 256 $LIB | cut -c1-16") (r0 d8c87c04 așteptat)"
ssh -O exit -o ControlPath="/tmp/gg-gap1-%C" "$T" >/dev/null 2>&1
codesign -dvvv "$O/orig/$N" 2>&1 | grep -q -E 'Authority=Software Signing|Platform identifier|flags=.*runtime' && echo "  semnătura originală: Apple" || ko "symptomsd nu pare semnat de Apple (deja modificat?)"
lipo -archs "$O/orig/$N" | grep -q x86_64 || stop "symptomsd nu are felia x86_64"
otool -arch x86_64 -L "$O/orig/$N" | grep -q -E "$LIB|$LOADP" && stop "symptomsd încarcă deja OBJC-GAP (deja modificat)"
otool -arch x86_64 -L "$O/orig/$N" | grep -q -E 'CoreWiFi|Symptom' && echo "  felia x86_64 leagă CoreWiFi/Symptom*" || echo "  INFO felia x86_64 nu leagă direct CoreWiFi (se încarcă prin SymptomEvaluator)"
echo "=== 3. patch + semnătură (de două ori)"
ID=$(codesign -dv "$O/orig/$N" 2>&1 | sed -n 's/^Identifier=//p'); [ -n "$ID" ] || stop "identificatorul semnăturii"
for d in out out2; do
  "$PY" -I "$TOOL" "$O/orig/$N" "$O/$d/$N" "$LOADP" | sed 's/^/  /'; [ ${PIPESTATUS[0]} = 0 ] || stop "patch $N"
  codesign -f -s - -i "$ID" --preserve-metadata=entitlements,flags,runtime --timestamp=none "$O/$d/$N" 2>&1 | sed 's/^/  /'
done
A=$(shasum -a 256 "$O/out/$N" | cut -d' ' -f1); B=$(shasum -a 256 "$O/out2/$N" | cut -d' ' -f1)
[ "$A" = "$B" ] && echo "  PASS determinist: $N nou $A" || ko "nedeterminist ($A ≠ $B)"
codesign --verify --strict "$O/out/$N" && echo "  PASS codesign --verify --strict" || ko "codesign --verify"
for st in orig out; do
  codesign -dvvv "$O/$st/$N" 2>&1 | grep -E '^(Identifier|CodeDirectory|Format|Runtime|Signature)' | sed -E 's/hashes=[^ ]+//' > "$O/dovezi/$N.$st.cs"
  codesign -d --entitlements - --xml "$O/$st/$N" 2>/dev/null > "$O/dovezi/$N.$st.ent"
  for a_ in x86_64 arm64e; do otool -arch $a_ -l "$O/$st/$N" 2>/dev/null | grep -A2 LC_LOAD_DYLIB | grep name | awk '{print $2}' > "$O/dovezi/$N.$st.$a_.dylibs"; done
done
[ "$(sed -n 's/^Identifier=//p' "$O/dovezi/$N.orig.cs")" = "$(sed -n 's/^Identifier=//p' "$O/dovezi/$N.out.cs")" ] && echo "  PASS identificator păstrat: $ID" || ko "identificator schimbat"
cmp -s "$O/dovezi/$N.orig.ent" "$O/dovezi/$N.out.ent" && echo "  PASS entitlements identice" || ko "entitlements diferă"
echo "  flags înainte: $(grep -o 'flags=[^ ]*' "$O/dovezi/$N.orig.cs" | head -1)  după: $(grep -o 'flags=[^ ]*' "$O/dovezi/$N.out.cs" | head -1)"
NEW=$(diff "$O/dovezi/$N.orig.x86_64.dylibs" "$O/dovezi/$N.out.x86_64.dylibs" | grep '^>' | sed 's/^> //')
[ "$NEW" = "$LOADP" ] && echo "  PASS felia x86_64: exact o comandă nouă LC_LOAD_DYLIB $LOADP" || ko "felia x86_64: diferență neașteptată [$NEW]"
diff -q "$O/dovezi/$N.orig.arm64e.dylibs" "$O/dovezi/$N.out.arm64e.dylibs" >/dev/null && echo "  PASS arm64e: comenzi de încărcare neschimbate" || ko "arm64e diferă"
rm -rf "$O/out2"
{ cd "$O/out" && shasum -a 256 libGGX86ObjCGap.dylib "$N"; echo "$OSHA  orig/$N"; cd "$R" && shasum -a 256 gg_x86_objc_gap.c; shasum -a 256 "$TOOL" | sed "s#  .*#  add_load_dylib.py#"; } > "$O/SHA256SUMS"
cat > "$O/tinte.txt" <<T
$LIB  <- out/libGGX86ObjCGap.dylib (r1 e047a436, înlocuiește r0 d8c87c04; root:wheel 0755)
$SRC  <- out/$N (înainte $OSHA; root:wheel 0755)
$LOADP  -> libGGX86ObjCGap.dylib (legătură simbolică relativă, nouă; root:wheel)
T
sed 's/^/  /' "$O/SHA256SUMS"
[ $F = 0 ] && echo "GG_OBJCGAP_SYMPTOMSD=PASS symptomsd_orig=$OSHA symptomsd_nou=$A dosar=$O" || echo "GG_OBJCGAP_SYMPTOMSD=FAIL eșecuri=$F dosar=$O"
