#!/bin/bash
# Porneste HAO-ul nou separat, dintr-un dosar temporar, pe calculatorul pornit din Golden. Nu scrie in sistem, nu cere root.
# Fiecare program Apple ruleaza de trei ori: normal, prin HAO-ul instalat (martor) si prin HAO-ul nou. Raspunsurile trebuie sa fie la fel.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
A="$(cd "$(dirname "$0")" && pwd)"; L=/usr/lib/hao; BUN=0; RAU=0
mkdir "$A/vechi" && cp "$A/nou/hao" "$L/libhao.dylib" "$L/libhao_identity.dylib" "$A/vechi/" && chmod 755 "$A"/nou/* "$A"/vechi/* || { echo "nu pot pregati proba"; echo GG_PROBA=FAIL; exit 1; }
lim() { perl -e '$t=shift; $p=fork; if(!$p){exec @ARGV; exit 127} $SIG{ALRM}=sub{kill 9,$p; exit 124}; alarm $t; waitpid $p,0; exit(($?&127)?128+($?&127):$?>>8)' "$@"; }
proba() { local n="$1" a b c ra rb rc; shift
  a=$(lim 60 "$@" 2>/dev/null </dev/null); ra=$?; b=$(lim 90 "$A/vechi/hao" "$@" 2>"$A/vechi.err" </dev/null); rb=$?
  if [ $ra != 0 ] || [ $rb != 0 ] || [ -z "$a" ] || [ "$a" != "$b" ]; then echo "  $n: martorul nu merge separat (normal $ra, HAO instalat $rb), nu se numara. $(tail -1 "$A/vechi.err" | cut -c1-200)"; return; fi
  c=$(lim 90 "$A/nou/hao" "$@" 2>"$A/nou.err" </dev/null); rc=$?
  if [ $rc = 0 ] && [ "$c" = "$a" ]; then BUN=$((BUN+1)); echo "  $n: BUN"; else RAU=$((RAU+1)); echo "  $n: RAU (cod $rc)"; tail -5 "$A/nou.err" | cut -c1-300; fi; }
# care HAO se incarca. DYLD_ nu trece prin perl (program protejat), deci hao porneste direct din bash; al doilea semn este lsof.
DYLD_PRINT_LIBRARIES=1 "$A/nou/hao" /bin/sleep 12 > "$A/lib.txt" 2>&1 </dev/null & q=$!
sleep 8; lim 30 /usr/sbin/lsof -p $q 2>/dev/null >> "$A/lib.txt"; ( sleep 60; kill -9 $q ) >/dev/null 2>&1 & w=$!
wait $q; r=$?; pkill -P $w sleep 2>/dev/null; kill $w 2>/dev/null; wait $w 2>/dev/null
if grep -qE "[ >]$L/libhao(_identity)?\.dylib" "$A/lib.txt"; then echo "  proba foloseste HAO-ul instalat, nu pe cel nou:"; grep -i libhao "$A/lib.txt" | head -6 | cut -c1-200; RAU=1
elif grep -qF "$A/nou/libhao.dylib" "$A/lib.txt"; then echo "  proba foloseste HAO-ul nou: DA (cod $r)"
else echo "  care HAO se incarca: nu s-a putut citi (cod $r); programul hao din proba il cauta intai langa el"; tail -4 "$A/lib.txt" | cut -c1-200; [ $r = 0 ] || RAU=1; fi
proba "versiunea sistemului" /usr/bin/sw_vers -productVersion
proba "calcul SQLite" /usr/bin/sqlite3 :memory: 'select sum(x*x)/7.0 from (select 1 x union select 2 union select 40);'
proba "citire plist" /usr/bin/plutil -p /System/Library/CoreServices/SystemVersion.plist
proba "AppleScript" /usr/bin/osascript -e 'set t to 0' -e 'repeat with i from 1 to 500' -e 'set t to t + i' -e 'end repeat' -e 'return t as text'
proba "certificate" /usr/bin/security find-certificate -a -c Apple -Z /System/Library/Keychains/SystemRootCertificates.keychain
proba "criptografie" /usr/bin/openssl dgst -sha512 /System/Library/CoreServices/SystemVersion.plist
echo "  bune $BUN, rele $RAU"
[ $RAU = 0 ] && [ $BUN -ge 3 ] && { echo GG_PROBA=PASS; exit 0; }; echo GG_PROBA=FAIL; exit 1
