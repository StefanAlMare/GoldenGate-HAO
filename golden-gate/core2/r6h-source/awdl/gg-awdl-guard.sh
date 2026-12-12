#!/bin/bash
# gg-awdl-guard r1 · GG-C2-PATCH-033 · CORE2 (P5Q, Golden 26B131) · rulat de launchd (com.goldengate.awdlguard) la 30 s, ca root.
# Cauza (GG-C2-116, 11.12 14:37:30–14:38:26): după o oprire/pornire a radioului Wi-Fi, placa (BCM94360 prin PLX PEX8112) cade la
# ieșirea din D3 („fatal error, reinitializing … wlc_verify_d3_exit”); driverul o reinițializează și Wi-Fi revine, dar wifip2pd
# rămâne cu „Wi-Fi power false” și nu mai ridică awdl0 („Not configuring because virtual Interface is not Enabled”) → AWDL/AirDrop
# oprite până la repornire. Garda: Wi-Fi pornit + awdl0 jos ≥45 s (nu în primele 180 s de la pornire) → repornește wifip2pd, care
# reia drumul de la pornire („Initialized value for en2 Wi-Fi power to true” → „WiFi powered on, setting link up on awdl0”).
# Limite: cel mult o intervenție la 120 s, cel mult 3 la rând fără efect (contorul se golește când awdl0 revine).
# Fișierul de stare se scrie doar la schimbări; nimic nu se atinge cât timp awdl0 e sus.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
S=/private/var/run/gg-awdl-guard.state; PERSIST=45; SPACING=120; MAXN=3; GRACE=180
now=$(date +%s); boot=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/')
sb=0; since=0; last=0; n=0
[ -r "$S" ] && read -r sb since last n < "$S"
[[ "$sb.$since.$last.$n" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || { sb=0; since=0; last=0; n=0; }
[ "$sb" = "$boot" ] || { since=0; last=0; n=0; }
save(){ printf '%s %s %s %s\n' "$boot" "$since" "$last" "$n" > "$S.tmp" && mv -f "$S.tmp" "$S"; }
fl=$(ifconfig awdl0 2>/dev/null | sed -n -E '1s/.*flags=([0-9a-f]+).*/\1/p')
[ -n "$fl" ] || exit 0
if (( 0x$fl & 1 )); then
  if [ "$since" != 0 ] || [ "$n" != 0 ]; then
    [ "$n" != 0 ] && logger "gg-awdl-guard r1: awdl0 sus din nou (flags=$fl) după $n intervenție/intervenții"
    since=0; n=0; save
  fi
  exit 0
fi
(( now - boot >= GRACE )) || exit 0
dev=$(networksetup -listallhardwareports 2>/dev/null | awk '/^Hardware Port: Wi-Fi/{getline; print $2; exit}')
if [ -z "$dev" ] || ! networksetup -getairportpower "$dev" 2>/dev/null | grep -q ': On$'; then
  [ "$since" != 0 ] && { since=0; save; }
  exit 0
fi
if [ "$since" = 0 ]; then since=$now; save; exit 0; fi
(( now - since >= PERSIST )) || exit 0
(( n < MAXN )) || exit 0
(( now - last >= SPACING )) || exit 0
dur=$((now - since)); n=$((n + 1)); last=$now; save
logger "gg-awdl-guard r1: awdl0 jos (flags=$fl) cu Wi-Fi $dev pornit de ${dur}s; repornesc wifip2pd ($n/$MAXN)"
if ! launchctl kickstart -k system/com.apple.wifip2pd >/dev/null 2>&1; then
  pkill -TERM -x wifip2pd; sleep 2; launchctl kickstart system/com.apple.wifip2pd >/dev/null 2>&1
  logger "gg-awdl-guard r1: kickstart -k refuzat; wifip2pd oprit cu TERM și pornit din nou"
fi
exit 0
