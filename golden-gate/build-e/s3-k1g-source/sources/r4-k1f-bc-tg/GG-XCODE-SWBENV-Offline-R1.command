#!/bin/bash
# GG-XCODE-SWBENV-Offline-R1 — aceeași reparație ca GG-XCODE-SWBENV-R1 (⌘B, GG-ISS-020, GG-TOOLCHAIN-DATA r2), făcută OFFLINE pe discul E atașat la iMac
#   (MacBook oprit), la cererea lui Alex 08.12 00:24. Decizia lui Alex 08.12 00:19: „Lansator acum, studiu HAO după R4”.
# Scrie UN SINGUR fișier, pe volumul Data al discului E, în contul gg:
#   Users/gg/Library/LaunchAgents/ro.goldengate.xcode-swbservice.plist (proprietar = proprietarul lui Users/gg, mod 644)
#   La fiecare login pune în sesiunea grafică SWBBUILDSERVICE_PATH și XCBBUILDSERVICE_PATH = serviciul Swift Build nativ Intel
#   (cel cu ⌘B PASS din 06.12 02:35); lansatorul /Applications/Xcode.app le transmite mai departe lui Xcode.
# NU atinge: volumul de sistem, snapshoturile, Preboot, EFI, /usr/lib/hao, definițiile, Xcode-27.2.app, bundle-ul lansatorului, proiecția.
#   Nu interferează cu R4: preflight-ul R4 citește doar sistemul, Preboot și definițiile de pe Data. Volumul Data e lăsat cum l-a găsit.
# Rollback:  bash …/GG-XCODE-SWBENV-Offline-R1.command --rollback  (mută agentul în Users/gg/Developer/GoldenGateToolchain-Backups/)
# Verificarea ⌘B: după pornirea MacBook-ului (după R4), cu GG-XCODE-SWBENV-R1.command (găsește agentul identic și trece la probă).
# Raport: ~/Desktop/Golden/GG-R4/rapoarte/Xcode-SWBENV-Offline-R1-<mod>-<dată>.txt
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MOD=aplicare; for a in "$@"; do case "$a" in --rollback) MOD=rollback;; --worker) ;; *) echo "argument necunoscut: $a"; exit 2;; esac; done
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
if [[ ${GG_W:-} != 1 ]]; then
  [[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
  D="$HOME/Desktop/Golden/GG-R4/rapoarte"; mkdir -p "$D"; OUT="$D/Xcode-SWBENV-Offline-R1-$MOD-$(date +%Y%m%d-%H%M%S).txt"; : > "$OUT"
  sudo -p 'Parola de administrator (iMac), o singură dată: ' /usr/bin/env GG_W=1 /bin/bash "$SELF" "$@" 2>&1 | tee -a "$OUT"
  echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."; exit 0
fi

say(){ echo "[$(date +%T)] $*"; }
REF_UUID=3E52E2F0-C484-43E4-89EF-7C330EDD8BC5; VOL_NAME=GoldenGate-E-R6; LBL=ro.goldengate.xcode-swbservice; USR=gg
bdisk(){ printf '%s' "$1" | sed -E 's/^(disk[0-9]+).*/\1/'; }
RODEVS=(); DDEV=""; DMP=""; DMP_PRIV=0; DOWN=0
cleanup(){
  if [[ $DMP_PRIV == 1 && -n $DMP ]]; then sync; umount "$DMP" >/dev/null 2>&1 && rmdir "$DMP" 2>/dev/null; fi
  [[ $DOWN == 1 && -n $DDEV ]] && { diskutil mount "$DDEV" >/dev/null 2>&1 && say "Data /dev/$DDEV remontat cum era"; }
  for d in ${RODEVS[@]+"${RODEVS[@]}"}; do diskutil unmount "$d" >/dev/null 2>&1; done
}
trap cleanup EXIT
stop(){ say "STOP: $*"; say "GG_SWBENV_OFFLINE=FAIL (nimic scris pe disc, în afară de ce scrie mai sus)"; exit 1; }
echo "=== GG-XCODE-SWBENV-Offline-R1 $MOD $(date '+%F %T')"

# --- discul E: volumul cu snapshotul 3E52E2F0 (ca GG-SNAPSHOT-R4)
all_vols(){ diskutil list 2>/dev/null | awk '{print $NF}' | grep -E '^disk[0-9]+s[0-9]+$' | sort -u; }
findv(){ found=(); for d in $(all_vols); do diskutil apfs listSnapshots "$d" 2>/dev/null | grep -q "$REF_UUID" && found+=("$d"); done; }
findv
if [[ ${#found[@]} == 0 ]]; then
  for d in $(all_vols); do vn=$(diskutil info "$d" 2>/dev/null | awk -F': *' '/Volume Name/{print $2; exit}'); [[ $vn == "$VOL_NAME" ]] || continue
    mp0=$(diskutil info "$d" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}'); [[ -z $mp0 ]] && diskutil mount readOnly "$d" >/dev/null 2>&1 && RODEVS+=("$d"); done
  findv
fi
[[ ${#found[@]} == 1 ]] || stop "găsit ${#found[@]} volume cu snapshotul 3E52E2F0 (așteptat 1). Discul E e atașat la iMac?"
DEV=${found[0]}
cont=$(diskutil info "$DEV" 2>/dev/null | awk -F': *' '/APFS Container:/{print $2; exit}')
rootdev=$(diskutil info / 2>/dev/null | awk -F': *' '/Device Identifier/{print $2; exit}')
[[ -n $rootdev && $(bdisk "$rootdev") != "$(bdisk "$DEV")" ]] || stop 'ținta este pe discul iMac-ului.'
DDEV=$(diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | grep -E '\(Data\)' | grep -o 'disk[0-9]*s[0-9]*' | head -1)
[[ -n $DDEV ]] || stop 'volumul Data al discului E nu e găsit.'
say "discul E: sistem /dev/$DEV ($(diskutil info "$DEV" | awk -F': *' '/Volume Name/{print $2; exit}')), Data /dev/$DDEV ($(diskutil info "$DDEV" | awk -F': *' '/Volume Name/{print $2; exit}')), container $cont"

# --- Data montat cu proprietari respectați (ca GG-SNAPSHOT-R4 data_attach rw)
own_ok(){ [[ $(stat -f '%u:%g' "$1/private/var/db" 2>/dev/null) == 0:0 ]]; }
m=$(diskutil info "$DDEV" 2>/dev/null | awk -F': *' '/Mount Point/{print $2}')
if [[ -n $m && -d $m ]] && own_ok "$m"; then
  mount | grep -F " on $m (" | grep -q 'read-only' && { mount -uw "$m" >/dev/null 2>&1 || stop "nu pot remonta Data cu scriere ($m)"; }
  DMP=$m; say "Data montat de sistem în $m, proprietari respectați"
else
  if [[ -n $m ]]; then diskutil unmount "$DDEV" >/dev/null 2>&1 || stop 'nu pot demonta Data (închide Finder/Terminal din el)'; DOWN=1; fi
  DMP=$(mktemp -d /private/tmp/gg-data.XXXXXX) || stop 'mktemp'
  mount_apfs -o nobrowse "/dev/$DDEV" "$DMP" >/dev/null 2>&1 || { rmdir "$DMP"; DMP=""; stop "nu pot monta Data /dev/$DDEV (dacă e criptat: deblochează-l în Utilitar Disc)"; }
  DMP_PRIV=1; own_ok "$DMP" || stop 'Data montat, dar proprietarii nu sunt respectați.'
  say "Data montat privat în $DMP, proprietari respectați"
fi

H="$DMP/Users/$USR"; [[ -d $H ]] || stop "nu există Users/$USR pe Data."
UG=$(stat -f '%u:%g' "$H"); U=${UG%%:*}; [[ $U != 0 ]] || stop "Users/$USR e al lui root (neașteptat)."
LA="$H/Library/LaunchAgents"; PL="$LA/$LBL.plist"; BK="$H/Developer/GoldenGateToolchain-Backups/Xcode-SWBENV-$(date +%Y%m%d-%H%M%S)"
say "contul $USR pe Data: proprietar $UG ($(stat -f '%Su:%Sg' "$H") pe iMac)"

if [[ $MOD == rollback ]]; then
  if [[ -f $PL ]]; then mkdir -p "$BK" && chown "$UG" "$BK" "$(dirname "$BK")" && mv "$PL" "$BK/" || stop 'nu pot muta agentul.'; say "agentul mutat în /Users/$USR/${BK#$H/}"
  else say "agentul nu există în Users/$USR/Library/LaunchAgents"; fi
  say "GG_SWBENV_OFFLINE_ROLLBACK=PASS (la următorul login Xcode revine la serviciul propriu)"; exit 0
fi

# --- serviciul nativ Intel (calea văzută de MacBook = fără prefixul de montare)
SV=(); while IFS= read -r x; do SV+=("$x"); done < <(ls -d "$H"/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-*/Din-surse/SwiftBuild-Surse-*/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle 2>/dev/null)
[[ ${#SV[@]} == 1 && -f ${SV[0]} && -x ${SV[0]} ]] || stop "serviciul nativ nu e găsit o singură dată (${#SV[@]})."
SL=${SV[0]}; S="/Users/$USR/${SL#$H/}"
case "$S" in *' '*) stop 'calea serviciului conține spații.';; esac
file -b "$SL" | grep -q 'x86_64' || stop "serviciul nu e x86_64: $(file -b "$SL")"
say "serviciul nativ Intel: $S"
say "  $(file -b "$SL" | cut -c1-60), $(stat -f %z "$SL") B, sha256 $(shasum -a 256 "$SL" | cut -c1-16)"

# --- agentul (același text ca GG-XCODE-SWBENV-R1)
if [[ ! -d $LA ]]; then mkdir -m 755 "$LA" && chown "$UG" "$LA" || stop 'nu pot crea Library/LaunchAgents'; say "creat Users/$USR/Library/LaunchAgents ($UG, 755)"; fi
[[ $(stat -f %u "$LA") == "$U" ]] || stop "Library/LaunchAgents nu e al lui $USR ($(stat -f %u:%g "$LA"))."
T=$(mktemp "$LA/.gg-swbenv.XXXXXX") || stop 'mktemp în LaunchAgents'
cat > "$T" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$LBL</string>
	<key>ProgramArguments</key>
	<array>
		<string>/bin/sh</string>
		<string>-c</string>
		<string>/bin/launchctl setenv SWBBUILDSERVICE_PATH "\$0" &amp;&amp; /bin/launchctl setenv XCBBUILDSERVICE_PATH "\$0"</string>
		<string>$S</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
</dict>
</plist>
PLIST
plutil -lint "$T" >/dev/null || { rm -f "$T"; stop 'plist invalid'; }
chown "$UG" "$T" && chmod 644 "$T" || { rm -f "$T"; stop 'chown/chmod'; }
if [[ -f $PL ]]; then
  if cmp -s "$T" "$PL"; then rm -f "$T"; say "agentul există deja, identic: nimic de schimbat"
  else mkdir -p "$BK" && chown "$UG" "$BK" "$(dirname "$BK")" && cp -p "$PL" "$BK/" && say "agentul vechi, diferit, copiat în /Users/$USR/${BK#$H/}"; mv -f "$T" "$PL" || stop 'mv'; fi
else mv "$T" "$PL" || stop 'mv'; fi
sync
say "agent: /Users/$USR/Library/LaunchAgents/$LBL.plist"
say "  $(stat -f '%Sp %u:%g %z B' "$PL"), sha256 $(shasum -a 256 "$PL" | cut -c1-16)"
plutil -p "$PL" | sed 's/^/    /'
ok=1
[[ $(stat -f '%u:%g' "$PL") == "$UG" && $(stat -f '%Lp' "$PL") == 644 ]] || { say '  proprietar/mod greșit ✗'; ok=0; }
plutil -p "$PL" 2>/dev/null | grep -qF "\"$S\"" || { say '  calea serviciului din agent greșită ✗'; ok=0; }
ls -A "$LA" | grep -q '^\.gg-swbenv\.' && { say '  temporar rămas ✗'; ok=0; }
[[ $ok == 1 ]] && say "GG_SWBENV_OFFLINE=PASS (agentul e pe Data; pornește la primul login după R4; ⌘B se verifică atunci cu GG-XCODE-SWBENV-R1.command)" || say "GG_SWBENV_OFFLINE=FAIL"
