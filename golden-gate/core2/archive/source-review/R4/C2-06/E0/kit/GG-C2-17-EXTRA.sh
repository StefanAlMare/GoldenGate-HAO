#!/bin/bash
# GG-C2-17-EXTRA · CORE2 · rulat în Golden ca root, după garda de discuri (GG-C2-17-REPARA-IMAC.sh); $1 = --apply | --revert
# Nu schimbă nicio setare de utilizator. Repară mesajul dyld (legătura Rosetta → cache-ul OS din Preboot, cu anulare automată).
# Strânge dovezi (doar citire) pentru reparațiile de sistem de după repornire: calea pe care o caută dyld (fs_usage),
# spindump pe Terminal agățat, starea xcrun (stub HAO sau nu), familiile cache-ului dyld din Cryptex.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
U=$(stat -f %Su /dev/console); H=$(eval echo "~$U"); D=/private/var/db/gg-c2-fs; mkdir -p "$D"
TS=$(date -u +%Y%m%dT%H%M%SZ); O=$H/GG-E0/repara-$TS; mkdir -p "$O"
t(){ local s=$1; shift; "$@" & local c=$! n=0; while kill -0 "$c" 2>/dev/null; do (( n >= s )) && { kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*"; break; }; sleep 1; n=$((n+1)); done; wait "$c" 2>/dev/null; }
RL=/System/Volumes/Preboot/Cryptexes/Rosetta; RD=$RL/System/Library/dyld; OSD=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
if [[ $1 == --revert ]]; then
  if [[ -L $RD && $(readlink "$RD") == "$OSD" ]]; then rm -f "$RD"; rmdir "$RL/System/Library" "$RL/System" "$RL" 2>/dev/null; echo "== scos $RD"; fi
  echo 'GG_C2_17_EXTRA=REVERT'; exit 0
fi
echo '== 3. mesajul dyld „open() failed due to 2”'
# Dovada (fs_usage 18:35): dyld x86_64 din Golden 27 caută întâi cache-ul în dosarul Rosetta din Cryptexes (pe Intel fără Rosetta nu există),
# apoi folosește cache-ul x86_64 din Cryptex-ul OS. Reparația: dosarul Rosetta/System/Library/dyld trimite la același cache din OS.
# Afectează orice proces nou imediat, deci rollback-ul îl face un proces pornit ÎNAINTE (python3.14 MacPorts, fără exec nou).
if [[ -e $RD || -L $RD ]]; then echo "INFO  $RD există deja: nu ating"
elif [[ -e $RL && ! -d $RL ]]; then echo "INFO  $RL nu e dosar: nu ating"
elif ls "$OSD"/dyld_shared_cache_x86_64 >/dev/null 2>&1 && [[ -x /opt/local/bin/python3.14 ]]; then
  F=/private/var/db/gg-c2-fs/rosetta-dyld; : > "$F.cmd"
  /opt/local/bin/python3.14 -I -c '
import os,sys,time
rd,rl,cmd=sys.argv[1],sys.argv[2],sys.argv[3]
for _ in range(120):
    c=open(cmd).read().strip()
    if c=="ok": sys.exit(0)
    if c=="undo": break
    time.sleep(0.5)
try: os.unlink(rd)
except OSError: pass
for d in (rl+"/System/Library", rl+"/System", rl):
    try: os.rmdir(d)
    except OSError: pass
open(cmd+".rez","w").write("anulat\n")' "$RD" "$RL" "$F.cmd" & G=$!
  sleep 1
  if mkdir -p "$RL/System/Library" 2>/dev/null && ln -s "$OSD" "$RD" 2>/dev/null; then echo "INFO  creat $RD -> $OSD"; else echo undo > "$F.cmd"; wait $G; echo "INFO  Preboot nu acceptă scrierea aici (SIP?): nimic schimbat"; fi
  [[ -L $RD ]] && { o=$(/usr/bin/true 2>&1; /bin/echo gg-ok 2>&1); n=$(/usr/bin/sw_vers -buildVersion 2>&1)
  if [[ $o == gg-ok && $n == 26B131 ]]; then echo ok > "$F.cmd"; wait $G; echo 'PASS  procesele noi pornesc, fără mesajul dyld'
  else echo undo > "$F.cmd"; wait $G; echo "INFO  legătura nu a scos mesajul sau procesele nu pornesc curat ($o | $n): anulat automat ($(cat "$F.cmd.rez" 2>/dev/null))"; fi; }
else echo 'INFO  lipsește cache-ul x86_64 sau python3.14: nu ating'; fi
echo '== 4. dovezi pentru reparațiile de sistem (doar citire)'
{ echo '### fs_usage /usr/bin/true (căutăm deschiderile cu ENOENT ale dyld)'
  fs_usage -w -f pathname true > "$O/fs.raw" 2>&1 & fp=$!; sleep 2; for i in 1 2 3; do /usr/bin/true; done; sleep 2; kill "$fp" 2>/dev/null; wait "$fp" 2>/dev/null
  grep -E '\[ *2\]|ENOENT' "$O/fs.raw" | grep -v fs_usage | head -60
  echo '### cache dyld în Cryptex'; ls /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld | grep -v -E 'arm64e|aot_shared' ; ls -ld /System/Library/dyld /System/Cryptexes/OS/System/Library/dyld 2>&1
  echo '### xcrun'; lipo -archs /usr/bin/xcrun /usr/bin/ar /usr/bin/actool 2>&1; grep -E 'usr/bin/(xcrun|ar|actool)' /usr/lib/hao/stub-identities /usr/lib/hao/trusted-cdhashes 2>&1 | head; lipo -archs /Library/Developer/CommandLineTools/usr/lib/libxcrun.dylib 2>&1
} > "$O/dyld-xcrun.txt" 2>&1
grep -c . "$O/dyld-xcrun.txt" | sed 's/^/INFO  dovezi dyld\/xcrun: linii /'
echo '   Terminal: îl deschid și, dacă se agață, iau un spindump (30 s)'
sudo -u "$U" open -a Terminal; sleep 25; p=$(pgrep -x Terminal | head -1)
if [[ -n $p ]]; then st=$(ps -o stat=,%cpu= -p "$p"); echo "INFO  Terminal pid $p stare $st"; t 90 spindump "$p" 10 -file "$O/spindump-Terminal.txt" >/dev/null 2>&1 && echo 'PASS  spindump Terminal' || echo 'INFO  spindump Terminal eșuat'
else echo 'INFO  Terminal nu rulează după 25 s'; fi
ls /Library/Logs/DiagnosticReports/ "$H/Library/Logs/DiagnosticReports/" 2>/dev/null | grep -E 'Terminal|Safari|Weather' | tail -5 | sed 's/^/INFO  raport crash: /'
cp /Library/Logs/DiagnosticReports/*Terminal* "$H"/Library/Logs/DiagnosticReports/*Terminal* "$O/" 2>/dev/null
rm -f "$O/fs.raw"; cd "$H/GG-E0" && tar czf repara-golden.tgz "repara-$TS" && rm -rf "${O:?}"; chown "$U" "$H/GG-E0/repara-golden.tgz"
echo 'GG_C2_17_EXTRA=GATA'
