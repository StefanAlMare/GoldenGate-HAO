#!/bin/bash
# GG-C2X-01-MACPORTS-P5Q R1 · CORE2 · rulat în Golden (C2N-B) pe P5Q cu sudo, lansat de pe iMac prin GG-C2X-01-MACPORTS.command.
# MacPorts minim pentru Core 2, FĂRĂ rețea și FĂRĂ compilare (decizia gg-user 14.12 02:48: Python 3.14 de pe drive):
#   1. copiază /opt/local de pe drive-ul extern „macOS - Data” (MacPorts 2.12.7, darwin 27, x86_64; instalarea BASIC de pe MBP91);
#   2. contul de sistem macports, cu UID/GID-ul fișierelor copiate (lecția GG-C2-ISS-052, rețeta GG-C2-28);
#   3. MacPorts însuși scoate tot ce nu e în lista CORE2 (python314 py314-pip git zstd) și dependențele rămase orfane (leaves),
#      plus versiunile inactive; distfiles/build/logs nu rămân (fără resturi);
#   4. fișierele porturilor păstrate aflate în afara /opt/local (ex. /Applications/MacPorts/Python 3.14) se copiază după registrul MacPorts;
#   5. /etc/paths.d/macports și port select python/python3/pip/pip3 = 3.14 (ca formula CORE 2 a lui gg-user).
# Drive-ul doar se citește. Nu atinge System, Preboot, Cryptex, EFI, HAO. Moduri: --aplica | --revert (scoate exact ce a creat, după chitanță).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
MOD=${1:---aplica}
KEEP="python314 py314-pip git zstd"
DST=/System/Volumes/Data; DB=/private/var/db/gg-c2x; PORT=/opt/local/bin/port
p(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ p "OPRIT: $*"; echo "GG_C2X_01=FAIL"; exit 1; }
[[ $EUID == 0 ]] || die 'rulează cu sudo'
[[ $(sw_vers -buildVersion) == 26B131 ]] || die 'nu e Golden 26B131'
sysctl -n machdep.cpu.brand_string 2>/dev/null | grep -q Q9300 || die 'nu e P5Q (Q9300)'
mkdir -p "$DB"; chmod 755 "$DB"
mkdir "$DB/blocare" 2>/dev/null || die "altă execuție rulează ($DB/blocare există; dacă nu rulează nimic: sudo rmdir $DB/blocare)"
trap 'rmdir "$DB/blocare" 2>/dev/null' EXIT
p "GG-C2X-01 $MOD · $(sw_vers -productVersion) $(sw_vers -buildVersion) · $(sysctl -n machdep.cpu.brand_string)"

if [[ $MOD == --revert ]]; then
  R=$(ls -t "$DB"/chitanta-01-*.txt 2>/dev/null | head -1)
  [[ -n $R ]] || die 'nicio chitanță GG-C2X-01: nimic de scos'
  p "chitanță: $R"
  while read -r t x; do
    case $t in
      f) rm -f "$x" && p "scos $x";;
      d) rmdir "$x" 2>/dev/null && p "scos dosarul gol $x";;
      o) [[ $x == "$DST/opt/local" ]] && rm -rf "${x:?}" && p "scos $x";;
      p) rm -f /etc/paths.d/macports && p 'scos /etc/paths.d/macports';;
      u) dscl . -delete /Users/gg-user 2>/dev/null; dscl . -delete /Groups/macports 2>/dev/null; p 'scos contul macports';;
    esac
  done < <(tail -r "$R")
  mv "$R" "$R.anulat"; echo 'GG_C2X_01=REVERT'; exit 0
fi
[[ $MOD == --aplica ]] || die "mod necunoscut: $MOD"

# --- sursa: drive-ul extern „macOS” (volumul Data), doar citire
SRC=""
for v in "/Volumes/macOS - Data" "/Volumes/macOS"; do [[ -x $v/opt/local/bin/port ]] && { SRC=$v; break; }; done
if [[ -z $SRC ]]; then
  p 'drive-ul nu e montat; încerc diskutil mount "macOS - Data"'; diskutil mount "macOS - Data" 2>&1 | tail -1
  [[ -x "/Volumes/macOS - Data/opt/local/bin/port" ]] && SRC="/Volumes/macOS - Data"
fi
[[ -n $SRC ]] || die 'nu găsesc drive-ul „macOS” cu /opt/local (e atașat la P5Q? e montat în Finder?)'
AC="$SRC/opt/local/libexec/macports/lib/macports1.0/macports_autoconf.tcl"
smaj=$(sed -n 's/.*variable os_major "\([0-9]*\)".*/\1/p' "$AC"); sver=$(sed -n 's/.*variable macports_version "\([^"]*\)".*/\1/p' "$AC")
gmaj=$(uname -r | cut -d. -f1)
p "sursă: $SRC · MacPorts $sver · construit pentru darwin $smaj · Golden e darwin $gmaj"
[[ $smaj == "$gmaj" ]] || die "MacPorts de pe drive e pentru darwin $smaj, nu $gmaj: ar cere reconstruirea bazei (compilare). Nu copiez nimic."
for k in $KEEP; do ls -d "$SRC/opt/local/var/macports/software/$k/"* >/dev/null 2>&1 || die "pe drive lipsește portul $k (ar trebui compilat)"; done
p "pe drive există toate porturile CORE2: $KEEP"

# --- fără resturi: /opt/local nu trebuie să existe deja
if [[ -e $DST/opt/local || -e $DST/opt/local.gg-new ]]; then
  ls "$DB"/chitanta-01-*.txt >/dev/null 2>&1 && die "există deja /opt/local dintr-o rulare GG-C2X-01: întâi --revert"
  die "există deja /opt/local de origine necunoscută pe Golden: nu-l ating (spune-i lui Claude)"
fi
need=$(du -sk "$SRC/opt/local" | awk '{print $1}'); free=$(df -k "$DST" | awk 'NR==2{print $4}')
p "de copiat /opt/local: $((need/1024)) MB · liber $((free/1024)) MB"
(( need + 5242880 < free )) || die 'spațiu insuficient (păstrez 5 GB rezervă)'

R=$DB/chitanta-01-$(date +%Y%m%d-%H%M%S).txt; : > "$R"; chmod 644 "$R"
mkdir -pv "$DST/opt" | sed 's/^/d /' >> "$R"
p 'copiez /opt/local de pe drive (câteva minute)'
echo "o $DST/opt/local" >> "$R"
ditto "$SRC/opt/local" "$DST/opt/local.gg-new" && mv "$DST/opt/local.gg-new" "$DST/opt/local" || { rm -rf "${DST:?}/opt/local.gg-new"; die 'copierea /opt/local a eșuat (--revert curăță)'; }
rm -rf /opt/local/var/macports/distfiles/* /opt/local/var/macports/build/* /opt/local/var/macports/logs/* 2>/dev/null
p "copiat: $(du -sk /opt/local | awk '{print int($1/1024)}') MB (distfiles/build/logs goale)"

# --- contul de sistem macports (rețeta GG-C2-28)
if id macports >/dev/null 2>&1; then p "contul macports există deja: $(id macports)"
else
  u=$(find /opt/local/var/macports -maxdepth 3 -nouser -print0 2>/dev/null | xargs -0 stat -f %u 2>/dev/null | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
  g=$(find /opt/local/var/macports -maxdepth 3 -nogroup -print0 2>/dev/null | xargs -0 stat -f %g 2>/dev/null | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
  liber_u(){ ! dscl . -search /Users UniqueID "$1" 2>/dev/null | grep -q .; }; liber_g(){ ! dscl . -search /Groups PrimaryGroupID "$1" 2>/dev/null | grep -q .; }
  [[ -n $u ]] && liber_u "$u" || { u=502; while ! liber_u $u; do u=$((u+1)); done; }
  [[ -n $g ]] && liber_g "$g" || { g=502; while ! liber_g $g; do g=$((g+1)); done; }
  echo "u macports" >> "$R"
  dscl . -create /Groups/macports; dscl . -create /Groups/macports PrimaryGroupID "$g"; dscl . -create /Groups/macports RealName MacPorts; dscl . -create /Groups/macports Password '*'
  dscl . -create /Users/gg-user; dscl . -create /Users/gg-user UniqueID "$u"; dscl . -create /Users/gg-user PrimaryGroupID "$g"
  dscl . -create /Users/gg-user RealName MacPorts; dscl . -create /Users/gg-user NFSHomeDirectory /opt/local/var/macports/home
  dscl . -create /Users/gg-user UserShell /usr/bin/false; dscl . -create /Users/gg-user Password '*'; dscl . -create /Users/gg-user IsHidden 1
  id macports >/dev/null 2>&1 || die 'nu am putut crea contul macports'
  p "creat contul macports: $(id macports)"
fi
for d in home build distfiles logs; do mkdir -p /opt/local/var/macports/$d; chown macports:macports /opt/local/var/macports/$d; done

# --- MacPorts pornește pe Golden?
v=$("$PORT" version 2>&1) || die "port nu rulează pe Golden: $v"
p "port: $v · instalate înainte de curățare: $("$PORT" -q installed 2>/dev/null | wc -l | tr -d ' ')"

# --- curățarea la lista CORE2, făcută de MacPorts (registrul rămâne coerent)
for r in $("$PORT" -q installed requested 2>/dev/null | awk '{print $1}' | sort -u); do
  case " $KEEP " in *" $r "*) ;; *) "$PORT" -N -q unsetrequested "$r" >/dev/null 2>&1 || die "unsetrequested $r";; esac
done
for k in $KEEP; do "$PORT" -N -q setrequested "$k" >/dev/null 2>&1 || die "setrequested $k"; done
ina=$("$PORT" -q installed inactive 2>/dev/null | awk '{print $1" "$2}' | tr '\n' ' ')
if [[ -n ${ina// /} ]]; then p "scot versiunile inactive: $ina"; "$PORT" -N -q uninstall inactive 2>&1 | grep -v '^$' | tail -3; fi
i=0
while L=$("$PORT" -q echo leaves 2>/dev/null | awk '{print $1}' | tr '\n' ' '); [[ -n ${L// /} ]]; do
  i=$((i+1)); (( i <= 40 )) || die 'curățarea nu converge după 40 de treceri'
  p "trecerea $i, scot: $L"
  "$PORT" -N -q uninstall leaves 2>&1 | grep -v -e '^$' -e '^--->' | tail -3
done
REQ=$("$PORT" -q installed requested 2>/dev/null | awk '{print $1}' | sort -u | tr '\n' ' ')
ALL=$("$PORT" -q installed 2>/dev/null | wc -l | tr -d ' ')
p "după curățare: $ALL porturi instalate; cerute: $REQ"
for k in $KEEP; do "$PORT" -q installed "$k" 2>/dev/null | grep -q '(active)' || die "$k nu e activ după curățare"; done
rm -rf /opt/local/var/macports/distfiles/* /opt/local/var/macports/build/* /opt/local/var/macports/logs/* 2>/dev/null

# --- fișierele porturilor păstrate din afara /opt/local, după registru
n=0
while IFS= read -r f; do
  [[ $f == /* && $f != /opt/local/* ]] || continue
  [[ -e $f || -L $f ]] && continue
  [[ -e $SRC$f || -L $SRC$f ]] || { p "lipsește și pe drive: $f"; continue; }
  mkdir -pv "$(dirname "$f")" | sed 's/^/d /' >> "$R"
  ditto "$SRC$f" "$f" && echo "f $f" >> "$R" && n=$((n+1))
done < <("$PORT" -q contents active 2>/dev/null | sed 's/^[[:space:]]*//')
p "fișiere din afara /opt/local copiate după registru: $n"

# --- PATH și python 3.14 implicit (ca formula CORE 2)
if [[ ! -e /etc/paths.d/macports ]]; then printf '/opt/local/bin\n/opt/local/sbin\n' > /etc/paths.d/macports; chmod 644 /etc/paths.d/macports; echo "p /etc/paths.d/macports" >> "$R"; p 'creat /etc/paths.d/macports'; fi
W=""
for it in "python python314" "python3 python314" "pip pip314" "pip3 pip314"; do set -- $it; "$PORT" -N -q select --set "$1" "$2" >/dev/null 2>&1 || W="$W $1"; done
[[ -z $W ]] && p 'port select: python, python3, pip, pip3 → 3.14' || p "AVERTISMENT port select eșuat pentru:$W"

# --- verificare: programele rulează pe Q9300
F=0
c(){ local o rc; o=$("$@" 2>&1); rc=$?; o=$(printf '%s\n' "$o" | grep -v '^dyld\[' | tr '\n' ' ' | cut -c1-160); (( rc == 0 )) && p "OK   $1 → $o" || { p "FAIL $1 (rc=$rc) → $o"; F=1; }; }
c /opt/local/bin/python3 --version
c /opt/local/bin/python3.14 -I -c 'import ssl,sqlite3,zlib,lzma,bz2,ctypes,hashlib; print("module OK,", ssl.OPENSSL_VERSION)'
c /opt/local/bin/pip3 --version
c /opt/local/bin/git --version
c /opt/local/bin/zstd --version
c /opt/local/bin/port -q installed requested
du -sk /opt/local | awk '{print "[MP] /opt/local final: " int($1/1024) " MB"}'
p "chitanță: $R"
(( F == 0 )) || die 'unul dintre programe nu rulează (vezi FAIL mai sus); --revert scoate tot'
echo 'GG_C2X_01=PASS'
