#!/bin/bash
# Golden Gate, MBP91 INSTALLER: biblioteca grafica HAO pe discul Golden al unui Mac pornit in alt macOS. Ruleaza ca root.
#   motor.sh --aplica DOSAR     motor.sh --inapoi NUME-SNAPSHOT
#   Scrie un singur fisier, libmetal-framebuffer.dylib: ce era deja, plus texturile pe care le cere Vremea si placa nu le are.
#   Inainte de scriere copiaza in DOSAR/vremea rapoartele de cadere ale Vremii de pe discul Golden (numai citire).
# Se leaga dupa rol: discul este singurul volum de sistem nepornit care are HAO.
# Dupa scriere face un snapshot nou. Snapshoturile vechi raman. Nu atinge altceva: Cryptex, EFI, datele, restul din OCLP.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
MOD="${1:-}"; ARG="${2:-}"; HAO=usr/lib/hao/libmetal-framebuffer.dylib
TOATE="$HAO"
CERE='_metal31001(Bronze|Monterey)DescriptorPrivate'; PALP=hao_metal_coherence_attach; TEXT="GG_WEATHER_ASTC armed"
W=""; V=""; S=""; DEV=""; SCRIS=0; NOU=""
say() { echo "   $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
camp() { diskutil info "$1" 2>/dev/null | sed -n "s|^ *$2: *||p" | head -1; }
jos() { umount "$1" 2>/dev/null || diskutil unmount "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
curat() { sync; [ -z "$S" ] || jos "$S"; [ -z "$V" ] || jos "$V" || say "ATENTIE: $V a ramas montat"
  S=""; V=""; [ -z "$DEV" ] || diskutil mount "$DEV" >/dev/null 2>&1; [ -z "$W" ] || if mount | grep -qF " on $W/"; then say "ATENTIE: a ramas montat ceva in $W"; else rm -rf "${W:?}"; fi; W=""; }
stop() { echo "OPRIT: $*"
  if [ -n "$NOU" ]; then echo "Snapshotul nou exista deja: $NOU. Nu porni Golden pana nu trimiti raportul."
  elif [ $SCRIS = 1 ]; then if toate "$W/vechi"; then say "fisierul vechi este din nou la loc"; else say "ATENTIE: fisierul vechi nu s-a putut repune; pornirea ramane pe snapshotul de acum"; fi
  else echo "Pe discul Golden nu s-a schimbat nimic."; fi
  curat; echo "GG_GRAFICA=FAIL"; exit 1; }
trap 'stop "intrerupt"' INT TERM
pune() { local t="$V/$2.gg-nou" m o; m=$(stat -f %Lp "$V/$2") && o=$(stat -f %u:%g "$V/$2") || return 1   # sursa, locul pe disc
  cat "$1" > "$t" && chown "$o" "$t" && chmod "$m" "$t" && [ "$(sha "$t")" = "$(sha "$1")" ] || { rm -f "$t"; return 1; }
  chflags norestricted "$V/$2" 2>/dev/null; mv -f "$t" "$V/$2" || { rm -f "$t"; return 1; }; }
toate() { local x; for x in $TOATE; do pune "$1/$(basename "$x")" "$x" || return 1; done; sync; la_fel "$1" "$V"; }
la_fel() { local x; for x in $TOATE; do [ "$(sha "$2/$x")" = "$(sha "$1/$(basename "$x")")" ] || return 1; done; }
ia() { local x; mkdir "$2" || return 1; for x in $TOATE; do cat "$1/$x" > "$2/$(basename "$x")" && [ -s "$2/$(basename "$x")" ] || return 1; done; la_fel "$2" "$1"; }
lista() { local i=0 n; diskutil apfs listSnapshots -plist "$DEV" > "$W/ls.plist" 2>/dev/null || return 1   # nume|ales pentru pornire
  while n=$(plutil -extract "Snapshots.$i.SnapshotName" raw "$W/ls.plist" 2>/dev/null); do echo "$n|$(plutil -extract "Snapshots.$i.RootTo" raw "$W/ls.plist" 2>/dev/null)"; i=$((i+1)); done; }
nume() { lista | cut -d'|' -f1; }
ales() { local n; n=$(lista | sed -n 's/|true$//p' | head -1)
  [ -n "$n" ] || n=$(diskutil apfs listSnapshots "$DEV" 2>/dev/null | awk '/Name:/{sub(/^.*Name: */,""); n=$0} /Will root to/{print n; exit}')
  [ -n "$n" ] || n=$(nume | grep '^com\.apple\.bless\.' | tail -1); echo "$n"; }
# rapoartele Vremii de pe volumul de date din acelasi grup; fara ele scrierea merge mai departe
grup() { diskutil info -plist "$1" 2>/dev/null | plutil -extract APFSVolumeGroupID raw - 2>/dev/null; }
vremea() { local g d p t n=0; mkdir "$1" || return 0; g=$(grup "$DEV"); [ -n "$g" ] || { say "rapoartele Vremii: nu gasesc volumul de date"; return 0; }
  for d in $(diskutil apfs list | sed -nE 's/.*APFS Volume Disk \(Role\): *(disk[0-9]+s[0-9]+) \(Data\).*/\1/p'); do [ "$(grup "$d")" = "$g" ] || continue
    p=$(camp "$d" "Mount Point"); t=""; case "$p" in /*) ;; *) t="$W/date"; mkdir -p "$t"; mount_apfs -o rdonly,nobrowse "/dev/$d" "$t" 2>/dev/null && p="$t" || { rmdir "$t"; say "rapoartele Vremii: volumul de date nu se deschide"; return 0; } ;; esac
    find "$p/Users" "$p/Library/Logs/DiagnosticReports" -maxdepth 6 -type f -name 'Weather*.ips' 2>/dev/null | while IFS= read -r x; do cat "$x" > "$1/$(basename "$x")"; done
    [ -z "$t" ] || jos "$t" || stop "nu pot demonta $d"; done
  chown -R "$(stat -f %u:%g "$ARG")" "$1"; chmod -R a+rX "$1"; n=$(ls "$1" | grep -c .); say "rapoartele Vremii gasite: $n"
  grep -lqE 'newTextureWithDescriptor|validateWithDevice' "$1"/*.ips 2>/dev/null && say "cauza: placa refuza o textura ceruta de Vremea" || say "in rapoarte nu vad textura refuzata; le citesc separat"; return 0; }
deschide() { S="$W/s"; mkdir -p "$S"; mount_apfs -o rdonly,nobrowse -s "$1" "/dev/$DEV" "$S" 2>"$W/m.log" || { rmdir "$S"; S=""; cat "$W/m.log"; return 1; }; }

case "$MOD" in --aplica) [ -s "$ARG/libmetal-framebuffer.dylib" ] ;; --inapoi) [ -n "$ARG" ] ;; *) false ;; esac || { echo "folosire: motor.sh --aplica DOSAR | --inapoi SNAPSHOT"; exit 2; }
[ "$(id -u)" = 0 ] || { echo "OPRIT: trebuie root"; echo "GG_GRAFICA=FAIL"; exit 1; }
W=$(mktemp -d /private/tmp/gg-grafica-lucru.XXXXXX) || exit 1

echo "1/4 caut discul Golden"
AICI=$(camp / "Device Identifier"); AICI=$(echo "$AICI" | sed -E 's/^(disk[0-9]+s[0-9]+)s[0-9]+$/\1/'); GASIT=""
for d in $(diskutil apfs list | sed -nE 's/.*APFS Volume Disk \(Role\): *(disk[0-9]+s[0-9]+) \(System\).*/\1/p'); do
  [ "$d" != "$AICI" ] || continue
  p=$(camp "$d" "Mount Point"); t=""
  case "$p" in /*) ;; *) t="$W/c"; mkdir -p "$t"; mount_apfs -o rdonly,nobrowse "/dev/$d" "$t" 2>/dev/null && p="$t" || { rmdir "$t"; continue; } ;; esac
  if [ -f "$p/$HAO" ]; then GASIT="$GASIT $d"; say "$d: macOS $(plutil -extract ProductVersion raw "$p/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null), are HAO"; fi
  [ -z "$t" ] || jos "$t" || stop "nu pot demonta $d"
done
set -- $GASIT; [ $# = 1 ] || stop "am gasit $# discuri nepornite cu HAO, trebuie exact unul"
D="$1"; diskutil unmount "$D" >/dev/null 2>&1 || diskutil unmount force "$D" >/dev/null 2>&1 || [ -z "$(camp "$D" "Mount Point" | grep '^/')" ] || stop "volumul $D nu se poate demonta; inchide ferestrele deschise de pe el"
DEV="$D"; V="$W/v"; mkdir "$V"; mount_apfs -o nobrowse "/dev/$DEV" "$V" 2>"$W/m.log" || { cat "$W/m.log"; rmdir "$V"; V=""; stop "volumul de sistem nu se deschide pentru scriere"; }
VECHI=$(ales); [ -n "$VECHI" ] || stop "nu vad snapshotul din care porneste Golden"
nume | sort > "$W/inainte"; [ -s "$W/inainte" ] || stop "nu pot citi lista de snapshoturi"; say "porneste din $VECHI"

if [ "$MOD" = --aplica ]; then
  for x in "$PALP" "$TEXT"; do grep -qa "$x" "$ARG/libmetal-framebuffer.dylib" || stop "biblioteca HAO trimisa nu are toate reparatiile"; done
  grep -qaE "$CERE" "$ARG/libmetal-framebuffer.dylib" || stop "biblioteca HAO trimisa nu are toate reparatiile"
  grep -qa hao_metal_framebuffer_load "$V/$HAO" || stop "biblioteca de pe disc nu este cea a lui HAO"
  grep -qaE "$CERE" "$V"/System/Library/Extensions/*MTL*Driver.bundle/Contents/MacOS/*Driver 2>/dev/null || stop "driverul placii de pe disc nu este de felul celui reparat aici"
  if grep -qa "$TEXT" "$V/$HAO"; then stop "discul are deja reparatia pentru Vremea"; fi
  vremea "$ARG/vremea"
  SURSA="$ARG"
else
  grep -qxF "$ARG" "$W/inainte" || stop "snapshotul cerut nu mai exista"
  [ "$ARG" != "$VECHI" ] || stop "Golden porneste deja din el"
  deschide "$ARG" || stop "snapshotul cerut nu se deschide"; ia "$S" "$W/cerut" || stop "snapshotul nu are fisierul"
  jos "$S"; S=""; SURSA="$W/cerut"
fi
deschide "$VECHI" || stop "snapshotul de pornire nu se deschide"
for x in $TOATE System/Library/CoreServices/SystemVersion.plist System/Library/CoreServices/boot.efi; do cmp -s "$V/$x" "$S/$x" || stop "discul nu mai este la fel cu snapshotul lui: $x"; done
jos "$S"; S=""
ia "$V" "$W/vechi" || stop "nu pot pastra fisierul vechi"

echo "2/4 scriu biblioteca"
B=$(sha "$V/System/Library/CoreServices/boot.efi"); SCRIS=1
toate "$SURSA" || stop "scrierea nu a reusit"
say "scris si verificat"

echo "3/4 fac snapshotul nou, cam un minut"
bless --folder "$V/System/Library/CoreServices" --bootefi --create-snapshot > "$W/bless.log" 2>&1; RC=$?
nume | sort > "$W/dupa"; NOU=$(comm -13 "$W/inainte" "$W/dupa")
[ $RC = 0 ] && [ "$(printf '%s\n' "$NOU" | grep -c .)" = 1 ] || { cat "$W/bless.log"; stop "snapshotul nu s-a facut (cod $RC)"; }

echo "4/4 verific snapshotul nou"
[ "$(ales)" = "$NOU" ] || stop "snapshotul nou nu este ales pentru pornire"
[ -z "$(comm -23 "$W/inainte" "$W/dupa")" ] || stop "a disparut un snapshot vechi"
deschide "$NOU" || stop "snapshotul nou nu se deschide"
la_fel "$SURSA" "$S" || stop "snapshotul nou nu are fisierul"
[ "$(sha "$S/System/Library/CoreServices/boot.efi")" = "$B" ] || stop "boot.efi din snapshotul nou s-a schimbat"
curat; echo "SNAPSHOT_VECHI=$VECHI"; echo "SNAPSHOT_NOU=$NOU"; echo "GG_GRAFICA=PASS"
