#!/bin/bash
# GG-HAO-X86-OBJC-GAP r0 — construire cu hash-uri FIXATE pentru sesiunea de disc (GG-ISS-046, ales de Alex 08.12 18:08).
# Rulează pe iMac. Pe MacBook DOAR citește cele două daemonuri originale prin SSH (fără sudo, nu scrie nimic acolo).
#   1. construiește /usr/lib/hao/libGGX86ObjCGap.dylib (x86_64, ad hoc), sha256 + UUID
#   2. copiază corespotlightd și managedcorespotlightd de pe MacBook și le verifică sha-ul de referință
#   3. adaugă LC_LOAD_DYLIB în felia x86_64 (tools/add_load_dylib.py) + resemnare ad hoc cu identificator/entitlements/flags păstrate
#   4. repetă pasul 3 a doua oară și cere sha identic (determinism); dovezi codesign/otool înainte/după
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; R="$G/GG-SPOTLIGHT-R1/GG-HAO-X86-OBJC-GAP"; S=$(date +%Y%m%d-%H%M%S)
O="$R/build-$S"; OUT="$R/rapoarte/Construire-$S.txt"; mkdir -p "$O"/{orig,out,out2,dovezi} "$R/rapoarte"
SUP=/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support
LIB=/usr/lib/hao/libGGX86ObjCGap.dylib
declare -a NAMES=(corespotlightd managedcorespotlightd)
REF_corespotlightd=7e0306362f0cfe6dc4c4ac568f82b21bdc58a66a4195107ef0eeb0fb14e88830
REF_managedcorespotlightd=16b1e3339000b927ff87ed2408f5c719c0d9cf9f23b9dd7c09b56dcd7def5706
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_OBJC_GAP_BUILD start $(date '+%F %T')"
CL=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); PY=$(command -v python3)
[ -x "$CL" ] && [ -d "$SDK" ] && [ -n "$PY" ] || { echo "STOP: clang/SDK/python3 lipsesc pe iMac"; exit 1; }
echo "=== 1. biblioteca"
"$CL" -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 -O2 -Wall -Werror -dynamiclib -install_name "$LIB" \
  -framework CoreSpotlight -lobjc "$R/source/gg_x86_objc_gap.c" -o "$O/out/libGGX86ObjCGap.dylib" || { echo "STOP: compilare"; exit 1; }
codesign -f -s - --timestamp=none "$O/out/libGGX86ObjCGap.dylib" 2>&1 | sed 's/^/  /'
echo "  sha256 $(shasum -a 256 "$O/out/libGGX86ObjCGap.dylib" | cut -d' ' -f1)  UUID $(dwarfdump --uuid "$O/out/libGGX86ObjCGap.dylib" | awk '{print $2}')  $(stat -f %z "$O/out/libGGX86ObjCGap.dylib") B"
otool -L "$O/out/libGGX86ObjCGap.dylib" | sed 's/^/  /'
echo "=== 2. originalele de pe MacBook (doar citire)"
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook negăsit"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="/tmp/gg-gap-%C" -o ControlPersist=5m "${GG_MB_SSHID[@]}" "$T")
for n in "${NAMES[@]}"; do
  "${SSH[@]}" "cat '$SUP/$n'" > "$O/orig/$n" || { echo "STOP: nu pot citi $n"; exit 1; }
  ref=REF_$n; got=$(shasum -a 256 "$O/orig/$n" | cut -d' ' -f1)
  [ "$got" = "${!ref}" ] && echo "  $n sha ÎNAINTE $got = referința" || { echo "STOP: $n sha $got ≠ referința ${!ref}"; exit 1; }
done
echo "  atribute pe MacBook (flags mod uid:gid):"
for n in "${NAMES[@]}"; do echo "    $n: $("${SSH[@]}" "stat -f '%Sf %Lp %u:%g' '$SUP/$n'")"; done
echo "    /usr/lib/hao: $("${SSH[@]}" "stat -f '%Sf %Lp %u:%g' /usr/lib/hao")"
"${SSH[@]}" -O exit >/dev/null 2>&1
echo "=== 3. patch + semnătură (de două ori, pentru determinism)"
for n in "${NAMES[@]}"; do
  ID=$(codesign -dv "$O/orig/$n" 2>&1 | sed -n 's/^Identifier=//p')
  for d in out out2; do
    "$PY" -I "$R/tools/add_load_dylib.py" "$O/orig/$n" "$O/$d/$n" "$LIB" | sed 's/^/  /' || { echo "STOP: patch $n"; exit 1; }
    codesign -f -s - -i "$ID" --preserve-metadata=entitlements,flags,runtime --timestamp=none "$O/$d/$n" 2>&1 | sed 's/^/  /'
  done
  a=$(shasum -a 256 "$O/out/$n" | cut -d' ' -f1); b=$(shasum -a 256 "$O/out2/$n" | cut -d' ' -f1)
  [ "$a" = "$b" ] && echo "  $n sha DUPĂ $a (determinist: identic la a doua construire)" || { echo "STOP: $n nedeterminist ($a ≠ $b)"; exit 1; }
  codesign --verify --strict "$O/out/$n" && echo "  $n codesign --verify --strict OK" || echo "  $n codesign --verify EȘUAT"
  for st in orig out; do
    codesign -dvvv "$O/$st/$n" 2>&1 | grep -E '^(Identifier|CodeDirectory|Format|Runtime|Signature)' | sed -E 's/hashes=[^ ]+//' > "$O/dovezi/$n.$st.cs"
    codesign -d --entitlements - --xml "$O/$st/$n" 2>/dev/null > "$O/dovezi/$n.$st.ent"
    for a_ in x86_64 arm64e; do otool -arch $a_ -l "$O/$st/$n" 2>/dev/null | grep -A2 LC_LOAD_DYLIB | grep name | awk '{print $2}' > "$O/dovezi/$n.$st.$a_.dylibs"; done
  done
  echo "  $n identificator înainte/după: $(sed -n 's/^Identifier=//p' "$O/dovezi/$n.orig.cs") / $(sed -n 's/^Identifier=//p' "$O/dovezi/$n.out.cs")"
  echo "  $n flags înainte: $(grep -o 'flags=[^ ]*' "$O/dovezi/$n.orig.cs" | head -1)  după: $(grep -o 'flags=[^ ]*' "$O/dovezi/$n.out.cs" | head -1)"
  cmp -s "$O/dovezi/$n.orig.ent" "$O/dovezi/$n.out.ent" && echo "  $n entitlements IDENTICE ($(shasum -a 256 "$O/dovezi/$n.out.ent" | cut -c1-12))" || echo "  $n entitlements DIFERĂ (vezi dovezi/)"
  echo "  $n x86_64 dylibs noi: $(diff "$O/dovezi/$n.orig.x86_64.dylibs" "$O/dovezi/$n.out.x86_64.dylibs" | grep '^>' | tr '\n' ' ')"
  diff -q "$O/dovezi/$n.orig.arm64e.dylibs" "$O/dovezi/$n.out.arm64e.dylibs" >/dev/null && echo "  $n arm64e: load commands neschimbate" || echo "  $n arm64e: DIFERĂ"
done
rm -rf "$O/out2"
echo "=== 4. manifest"
{ cd "$O/out" && shasum -a 256 libGGX86ObjCGap.dylib corespotlightd managedcorespotlightd; cd "$R" && shasum -a 256 source/gg_x86_objc_gap.c tools/add_load_dylib.py GG-OBJC-GAP-Construire.command; } > "$O/SHA256SUMS"
sed 's/^/  /' "$O/SHA256SUMS"
cat > "$O/tinte.txt" <<T
$LIB  <- out/libGGX86ObjCGap.dylib (nou; root:wheel 0755)
$SUP/corespotlightd  <- out/corespotlightd (înainte $REF_corespotlightd; root:wheel 0755)
$SUP/managedcorespotlightd  <- out/managedcorespotlightd (înainte $REF_managedcorespotlightd; root:wheel 0755)
Comanda de patch: python3 -I tools/add_load_dylib.py <orig> <out> $LIB ; codesign -f -s - -i <Identifier> --preserve-metadata=entitlements,flags,runtime --timestamp=none <out>
T
echo "GG_OBJC_GAP_BUILD_END $(date '+%F %T')  Director: $O"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
