#!/bin/bash
# GG-S4-Identitate r1 (10.12.2026) — identitatea r5h pentru adaptorul S4, calificată PRIVAT. NIMIC INSTALAT.
# r5h = r5g (dccce48d, instalată acum) + UN SINGUR rând: admite și UUID-ul adaptorului S4 (GG-S4-Privat 20:32, 4DEF3949).
# Fără r5h, HAO ar refuza adaptorul din cache-ul S4. Restul identității e neschimbat.
# Pași: 0 (iMac) intrări fixate + antetul r5h (diff = 2 linii) · 1 (MacBook, fără sudo) reconstruiește r5g și o compară cu cea
#   instalată (dovada că rețeta e aceeași), apoi construiește r5h și verifică exporturile și UUID-urile admise.
# Pe MacBook se lucrează doar în ~/Developer/GG-S4I (șters la final). Linia finală: GG_S4_IDENTITATE=PASS|FAIL r5h_sha=…
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte" "$D/build/r5h" "$D/tmp"; OUT="$D/rapoarte/S4-Identitate-$S.txt"
H5G="$D/build/r5g/gg_cache_provider.h"; H5H="$D/build/r5h/gg_cache_provider.h"; IDG="$D/build/libhao_identity-r5g.dylib"; IDH="$D/build/libhao_identity-r5h.dylib"
NB="$D/build/libGGMetalABI-S4-candidat.dylib"
P1="$G/GG-SWIFT-CC-R5/GG-MODA-R1.patch"; I5="$G/GG-G5-R1/r5/source/native_bundle_identity.gg.c"; K="$G/GG-METAL-KEPLER-R1-Candidat/source"
CP="/tmp/gg-s4i-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2; exit}'; }
T0="$D/tmp/.start-s4i-$S"; touch "$T0"; sleep 1
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo).'; exit 2; }
{
echo "GG_S4_IDENTITATE r1 start $(date '+%F %T')"
echo "=== pas 0: intrări (iMac)"
pin(){ [ "$(shasum -a 256 "$1" 2>/dev/null | cut -c1-8)" = "$2" ] || { echo "STOP: $1 lipsește sau nu are sha256 $2…"; exit 1; }; }
pin "$H5G" cc3167e6; pin "$IDG" dccce48d; pin "$NB" 6fb542f6; pin "$P1" cbd62708; pin "$I5" fccdf91f
for f in "$K/archive_guard.h"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
NU=$(uuid "$NB"); [ "$NU" = 4DEF3949-BEF5-3069-9BE1-4CAF83C95737 ] || { echo "STOP: UUID-ul adaptorului S4 e $NU, nu 4DEF3949 (rulează din nou GG-S4-Privat)"; exit 1; }
codesign --verify --strict "$NB" || { echo "STOP: semnătura adaptorului S4"; exit 1; }
echo "  adaptor S4 6fb542f6 / $NU; antet r5g cc3167e6; identitatea r5g dccce48d"
HX=$(echo "$NU" | tr -d '-' | tr 'A-F' 'a-f' | sed 's/../0x&,/g; s/,$//')
perl -pe 'BEGIN{$hx=shift} if(/static const unsigned char expected_s3\[16\]/){ print; $_="    static const unsigned char expected_s4[16]={$hx}; /* r5h: S4 = S3 + GG-LEGACY-METAL-AIR-AMPLIFICATION r1 */\n"; } s/\|\| !memcmp\(u,expected_s3,16\)\) \{/|| !memcmp(u,expected_s3,16) || !memcmp(u,expected_s4,16)) {/' "$HX" "$H5G" > "$H5H"
diff -u "$H5G" "$H5H" > "$D/build/r5h/r5g-la-r5h-gg_cache_provider.diff"
n=$(grep -c '^[-+][^-+]' "$D/build/r5h/r5g-la-r5h-gg_cache_provider.diff"); [ "$n" = 3 ] && echo "  PASS diff r5g→r5h: un tabel nou + condiția variantei 2" || { echo "STOP: diff r5h neașteptat ($n linii)"; cat "$D/build/r5h/r5g-la-r5h-gg_cache_provider.diff"; exit 1; }
echo "  antet r5h $(shasum -a 256 "$H5H" | cut -c1-8)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (o parolă, fără sudo)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). Rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S4I"; mkdir -p "${HOME:?}/Developer/GG-S4I/in/g" "${HOME:?}/Developer/GG-S4I/in/h"' && \
"${SCP[@]}" "$P1" "$TARGET:Developer/GG-S4I/in/a1.patch" && "${SCP[@]}" "$I5" "$TARGET:Developer/GG-S4I/in/r5.gg.c" && "${SCP[@]}" "$K"/*.h "$TARGET:Developer/GG-S4I/in/" && \
"${SCP[@]}" "$H5G" "$TARGET:Developer/GG-S4I/in/g/gg_cache_provider.h" && "${SCP[@]}" "$H5H" "$TARGET:Developer/GG-S4I/in/h/gg_cache_provider.h" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 1200; exec @ARGV' "${SSH[@]}" "HX8=$(echo "$NU" | tr -d '-' | cut -c1-16 | tr 'A-F' 'a-f') bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S4I"; cd "$M" || exit 0
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
echo "=== pas 1: identitatea r5h (rețeta r5g, pe MacBook)"
S0="$HOME/Developer/GG-RECON-R1/source"; X="$HOME/Developer/GoldenGate-XCRUN-R1"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
idfin(){ cd "$M" && rm -rf a id-g id-h in; echo "=== rezumat: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_S4I_MB=PASS" || echo "GG_S4I_MB=FAIL"; exit 0; }
for f in "$S0/src/process_identity.c" "$S0/src/main.c" "$S0/src/oslog.c" "$S0/include" "$SDK" in/a1.patch in/r5.gg.c in/g/gg_cache_provider.h in/h/gg_cache_provider.h; do [ -e "$f" ] || { ko "lipsește $f"; idfin; }; done
mkdir -p a/src; cp "$S0/src/main.c" "$S0/src/process_identity.c" a/src/; (cd a && patch -p1 -s < ../in/a1.patch) || { ko "patch-ul MODA-R1 nu se aplică"; idfin; }
F=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$S0/include")
bid(){ local n=$1; rm -rf id-$n; mkdir -p id-$n/o; cp a/src/process_identity.c "$S0/src/oslog.c" in/*.h id-$n/; cp in/r5.gg.c id-$n/native_bundle_identity.gg.c; cp in/$n/gg_cache_provider.h id-$n/gg_cache_provider.h
  for f in process_identity oslog native_bundle_identity.gg; do t 300 $CC "${F[@]}" -I id-$n -c id-$n/$f.c -o id-$n/o/$f.o 2>id-$n/o/$f.log || { tail -8 id-$n/o/$f.log | cut -c1-200; return 1; }; done
  t 200 $CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache id-$n/o/process_identity.o id-$n/o/oslog.o id-$n/o/native_bundle_identity.gg.o -lobjc -Wl,-U,_hao_cli_routed_start_version -o id-$n/libhao_identity.dylib 2>id-$n/o/link.log || { tail -6 id-$n/o/link.log; return 1; }
  codesign -s - -f id-$n/libhao_identity.dylib >/dev/null 2>&1; }
bid g || { ko "r5g (reproducere) nu s-a construit"; idfin; }
bid h || { ko "r5h nu s-a construit"; idfin; }
IS=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1); GS=$(shasum -a 256 id-g/libhao_identity.dylib | cut -d' ' -f1); HS=$(shasum -a 256 id-h/libhao_identity.dylib | cut -d' ' -f1)
echo "  instalată ${IS:0:16} | r5g reconstruită ${GS:0:16} | r5h ${HS:0:16} ($(stat -f %z id-h/libhao_identity.dylib) B)"
[ "${IS:0:8}" = dccce48d ] && ok "identitatea instalată = r5g dccce48d" || ko "identitatea instalată nu e r5g dccce48d (${IS:0:8})"
[ "$GS" = "$IS" ] && ok "reproducere: r5g reconstruită acum = identitatea instalată" || ko "r5g reconstruită ≠ instalată: rețeta s-a schimbat, r5h nu e de încredere"
[ "$HS" != "$IS" ] && ok "r5h e un fișier nou (alt sha)" || ko "r5h identic cu r5g"
nm -gU /usr/lib/hao/libhao_identity.dylib | awk '{print $3}' | sort > e0; nm -gU id-h/libhao_identity.dylib | awk '{print $3}' | sort > e1
cmp -s e0 e1 && ok "r5h: aceleași exporturi ca instalata ($(wc -l < e0 | tr -d ' '))" || ko "r5h: exporturi diferite: $(diff e0 e1 | tr '\n' ' ' | cut -c1-200)"
for u in bac8cc00a717302d d75133438ee13fab eca7a4a4cef73969 41549e3b08273def 17b4a9e9cf233f07 f68f36c2acb33658 "$HX8"; do
  perl -0777 -e 'my $h=pack("H*",shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$u" < id-h/libhao_identity.dylib && ok "r5h admite UUID-ul ${u:0:8}" || ko "r5h nu conține UUID-ul ${u:0:8}"; done
grep -a -q "/usr/lib/hao/libGGMetalABI.dylib" id-h/libhao_identity.dylib && ok "r5h folosește calea /usr/lib/hao/libGGMetalABI.dylib" || ko "r5h: calea providerului lipsește"
mkdir -p keep; cp id-h/libhao_identity.dylib keep/libhao_identity-r5h.dylib
idfin
REMOTE
"${SCP[@]}" "$TARGET:Developer/GG-S4I/keep/libhao_identity-r5h.dylib" "$IDH.nou" 2>/dev/null && mv -f "$IDH.nou" "$IDH" && echo "  IDENTITATE r5h pe iMac: $IDH sha $(shasum -a 256 "$IDH" | cut -d' ' -f1) uuid $(uuid "$IDH")" || echo "  FAIL identitatea r5h nu a venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-S4I"; [ -e "$HOME/Developer/GG-S4I" ] && echo "ATENȚIE: a rămas GG-S4I" || echo "ZERO LEFTOVERS S4I"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_S4_IDENTITATE_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
mot=""
grep -q 'GG_S4_IDENTITATE_END' "$OUT" || mot="rulare întreruptă: $(grep -E 'STOP' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && { l=$(grep -E '^\[[0-9:]+\] *(FAIL|STOP|ATENȚIE)|=FAIL' "$OUT" | head -1 | sed 's/^\[[0-9:]*\] *//'); [ -n "$l" ] && mot="$l"; }
for v in GG_S4I_MB=PASS 'ZERO LEFTOVERS S4I'; do [ -z "$mot" ] && ! grep -q "$v" "$OUT" && mot="lipsește $v"; done
[ -z "$mot" ] && ! [ -f "$IDH" -a "$IDH" -nt "$T0" ] && mot="r5h lipsă sau din altă rulare"
if [ -z "$mot" ]; then V="GG_S4_IDENTITATE=PASS r5h_sha=$(shasum -a 256 "$IDH" | cut -d' ' -f1) adaptor_uuid=4DEF3949-BEF5-3069-9BE1-4CAF83C95737"
else V="GG_S4_IDENTITATE=FAIL motiv=$(printf '%s' "$mot" | tr '\n' ' ')"; fi
rm -f "$T0"; echo "$V" >> "$OUT"
echo; echo "Raport: $OUT"; echo "$V"
