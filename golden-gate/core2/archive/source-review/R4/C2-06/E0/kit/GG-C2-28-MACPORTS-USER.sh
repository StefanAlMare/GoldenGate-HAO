#!/bin/bash
# GG-C2-28 · CORE2 · în Golden cu sudo. MacPorts copiat din Tahoe (GG-C2-15) fără contul de sistem „macports” ⇒ port selfupdate/build:
# „Unknown user given”. Creez contul și grupul ca instalatorul MacPorts (RealName MacPorts, home /opt/local/var/macports/home, shell /usr/bin/false,
# ascuns), cu UID/GID-ul pe care îl au deja fișierele copiate din /opt/local, dacă e liber; altfel primul liber ≥ 501. --revert îl șterge.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
if [[ ${1:-} == --revert ]]; then dscl . -delete /Users/macports 2>/dev/null; dscl . -delete /Groups/macports 2>/dev/null; echo GG_C2_28=REVERT; exit 0; fi
id macports >/dev/null 2>&1 && { echo "există deja: $(id macports)"; echo GG_C2_28=PASS; exit 0; }
# UID/GID folosite de fișierele copiate care nu au nume pe Golden
u=$(find /opt/local/var/macports -maxdepth 3 -nouser -print0 2>/dev/null | xargs -0 stat -f %u 2>/dev/null | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
g=$(find /opt/local/var/macports -maxdepth 3 -nogroup -print0 2>/dev/null | xargs -0 stat -f %g 2>/dev/null | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
liber_u(){ ! dscl . -search /Users UniqueID "$1" 2>/dev/null | grep -q .; }; liber_g(){ ! dscl . -search /Groups PrimaryGroupID "$1" 2>/dev/null | grep -q .; }
[[ -n $u ]] && liber_u "$u" || { u=501; while ! liber_u $u; do u=$((u+1)); done; }
[[ -n $g ]] && liber_g "$g" || { g=501; while ! liber_g $g; do g=$((g+1)); done; }
echo "creez macports uid=$u gid=$g (fișiere fără proprietar găsite: $(find /opt/local/var/macports -maxdepth 3 -nouser 2>/dev/null | wc -l | tr -d ' '))"
dscl . -create /Groups/macports; dscl . -create /Groups/macports PrimaryGroupID "$g"; dscl . -create /Groups/macports RealName MacPorts; dscl . -create /Groups/macports Password '*'
dscl . -create /Users/macports; dscl . -create /Users/macports UniqueID "$u"; dscl . -create /Users/macports PrimaryGroupID "$g"
dscl . -create /Users/macports RealName MacPorts; dscl . -create /Users/macports NFSHomeDirectory /opt/local/var/macports/home
dscl . -create /Users/macports UserShell /usr/bin/false; dscl . -create /Users/macports Password '*'; dscl . -create /Users/macports IsHidden 1
mkdir -p /opt/local/var/macports/home; chown macports:macports /opt/local/var/macports/home
echo "rezultat: $(id macports)"; id macports >/dev/null 2>&1 || { echo GG_C2_28=FAIL; exit 1; }
echo GG_C2_28=PASS
