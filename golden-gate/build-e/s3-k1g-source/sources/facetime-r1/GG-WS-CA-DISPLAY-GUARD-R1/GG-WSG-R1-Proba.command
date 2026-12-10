#!/bin/bash
# GG-WSG-R1-Proba — probă PRIVATĂ pentru garda GG-WS-CA-DISPLAY-GUARD r1 (GG-ISS-025). NIMIC INSTALAT:
# /usr/lib/hao, WindowServer, macOS, OCLP, PSP, EFI neatinse. Fără sudo. Lucrează doar în ~/Developer/GG-WSG-R1 pe MacBook.
#   pas 1 (≤20 s)  copiez sursa gărzii și proba pe MacBook
#   pas 2 (≤3 min) compilez: proba (gardă + fixture, x86_64 nativ) și dylib-ul de producție (doar compilare, nu se încarcă nicăieri)
#   pas 3 (≤30 s)  rulez proba: în propriul proces încarcă QuartzCore, pune garda pe VTableDisplay::native_display și verifică
#                  A) structură C ca a SkyLight → NULL;  B) obiect C++ cu vtable CA::OGL::MetalContext → neschimbat;  C) NULL → NULL
#   pas 4 (≤20 s)  aduc pe iMac dylib-ul de producție + hash-uri (pentru registru); jurnalul gărzii din proces
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/GG-WS-CA-DISPLAY-GUARD-R1"; TARGET="${1:-<user>@<lan-ip>}"
mkdir -p "$D/rapoarte" "$D/build"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Proba-WSG-R1-$S.txt"
# fără ControlMaster: conexiunea persistentă ținea ieșirea deschisă și pasul 1 expira (prima rulare, 00:15)
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20); SSH=(ssh "${SSHO[@]}" "$TARGET")
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_WSG_R1 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: copiere"
lim 40 "${SSH[@]}" 'mkdir -p ~/Developer/GG-WSG-R1/in ~/Developer/GG-WSG-R1/out && echo VIATA_WSG' | grep -q VIATA_WSG || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
scp -q "${SSHO[@]}" "$D/source/gg_ws_ca_display_guard.c" "$D/tests/gg_wsg_probe.c" "$TARGET:Developer/GG-WSG-R1/in/" || { echo "STOP: copierea a eșuat"; exit 1; }
echo "  sursa gărzii sha256 $(shasum -a 256 "$D/source/gg_ws_ca_display_guard.c" | cut -c1-16)"
echo "=== pas 2: compilare"
lim 180 "${SSH[@]}" 'cd ~/Developer/GG-WSG-R1 && export PATH=/usr/bin:/bin:/usr/sbin:/sbin
xcrun --sdk macosx clang -arch x86_64 -O2 -Wall -DGG_WSG_FIXTURE in/gg_ws_ca_display_guard.c in/gg_wsg_probe.c -o out/gg_wsg_probe 2>out/c1.log && echo "COMPIL proba OK" || { echo "COMPIL proba ESUAT"; tail -8 out/c1.log; }
xcrun --sdk macosx clang -arch x86_64 -O2 -Wall -dynamiclib -install_name /usr/lib/hao/libGGWSCADisplayGuard.dylib in/gg_ws_ca_display_guard.c -o out/libGGWSCADisplayGuard.dylib 2>out/c2.log && echo "COMPIL dylib OK" || { echo "COMPIL dylib ESUAT"; tail -8 out/c2.log; }
grep -c warning out/c1.log out/c2.log 2>/dev/null | sed "s/^/  avertismente /"'
echo "=== pas 3: rulare probă (proces propriu, nativ x86_64)"
lim 60 "${SSH[@]}" 'cd ~/Developer/GG-WSG-R1 && S0=$(date "+%Y-%m-%d %H:%M:%S"); ./out/gg_wsg_probe; echo "COD_IESIRE $?"; sleep 1
/usr/bin/log show --start "$S0" --style compact --predicate "eventMessage CONTAINS \"GG_WS_CA_DISPLAY_GUARD\"" 2>/dev/null | tail -6 | cut -c1-220'
echo "=== pas 4: dylib de producție pe iMac (NEinstalat)"
scp -q "${SSHO[@]}" "$TARGET:Developer/GG-WSG-R1/out/libGGWSCADisplayGuard.dylib" "$D/build/" 2>/dev/null && \
 echo "  $D/build/libGGWSCADisplayGuard.dylib $(wc -c < "$D/build/libGGWSCADisplayGuard.dylib" | tr -d ' ') B sha256 $(shasum -a 256 "$D/build/libGGWSCADisplayGuard.dylib" | cut -c1-16)"
echo "GG_WSG_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"
