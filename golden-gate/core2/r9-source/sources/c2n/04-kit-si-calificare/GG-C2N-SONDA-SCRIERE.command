#!/bin/bash
# GG-C2N-SONDA-SCRIERE R1 · CORE2 · pe iMac (sudo bash), ~1 minut.
# De ce macOS refuză deschiderea pentru scriere a partiției APFS de pe discul virtual („Operation not permitted”).
# Lucrează DOAR pe un disc virtual nou de 3 GB, creat și șters aici. Nu atinge kitul, imaginile sau vreun disc fizic.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash GG-C2N-SONDA-SCRIERE.command'; exit 1; }
OUT=/Users/gg/Desktop/Golden/GG-CORE2/C2N/rapoarte/sonda-scriere-$(date +%Y%m%d-%H%M%S).txt
T=$(mktemp -d /private/var/tmp/gg-sonda.XXXXXX); D=""
fin() { [[ -n $D ]] && hdiutil detach "$D" -force >/dev/null 2>&1; rm -rf "$T"; }; trap fin EXIT
exec > >(tee "$OUT") 2>&1
w() { local e; e=$(dd if=/dev/null of="$1" bs=4096 count=0 conv=notrunc 2>&1) && echo "OK" || echo "REFUZ ($e)"; }
r() { local n; n=$(dd if="$1" bs=1048576 count=1 2>/dev/null | wc -c | tr -d ' '); echo "$n B"; }
echo "== sonda scriere · macOS $(sw_vers -productVersion) $(sw_vers -buildVersion) · $(sysctl -n hw.model) · $(csrutil status 2>&1 | head -1)"
echo "   aplicația: $(ps -o comm= -p $PPID 2>/dev/null) · ppid-lanț: $(ps -o comm= -p $(ps -o ppid= -p $PPID 2>/dev/null) 2>/dev/null)"
hdiutil create -size 3g -type SPARSE -layout NONE "$T/s" >/dev/null || { echo 'create eșuat'; exit 1; }
D=$(hdiutil attach -nomount "$T/s.sparseimage" | awk 'NR==1{sub("/dev/","",$1); print $1}')
diskutil partitionDisk "$D" GPT APFS SAPFS 1g MS-DOS SFAT R > "$T/p.log" 2>&1 || { cat "$T/p.log"; exit 1; }
P=$(diskutil list "$D" | awk '/Apple_APFS/{print $NF; exit}'); F=$(diskutil list "$D" | awk '/SFAT/{print $NF; exit}')
C=$(diskutil info -plist "$P" | plutil -extract APFSContainerReference raw -o - - 2>/dev/null)
echo "disc virtual $D: APFS=$P (container $C), FAT=$F"
ls -l "/dev/r$P" "/dev/$P"
echo "1 citire brută $P:                              $(r /dev/r$P)"
echo "2 scriere-deschidere r$P, container montat:      $(w /dev/r$P)"
diskutil unmountDisk "$C" >/dev/null 2>&1
echo "3 r$P după unmountDisk container:                $(w /dev/r$P)"
diskutil eject "$C" > "$T/e.log" 2>&1; echo "  (eject container: $(tail -1 "$T/e.log"))"
echo "4 r$P după eject container (ca în kit):          $(w /dev/r$P)"
echo "5 $P (bloc) după eject:                          $(w /dev/$P)"
echo "6 r$D disc întreg (virtual):                     $(w /dev/r$D)"
diskutil unmount "$F" >/dev/null 2>&1
echo "7 r$F partiție FAT demontată:                    $(w /dev/r$F)"
diskutil unmountDisk force "$D" >/dev/null 2>&1
echo "8 r$P după unmountDisk force pe discul întreg:   $(w /dev/r$P)"
if command -v perl >/dev/null; then
  echo "9 perl sysopen O_WRONLY r$P:                     $(perl -e 'use Fcntl; sysopen(my $f, $ARGV[0], O_WRONLY) ? print "OK" : print "REFUZ ($!)"' "/dev/r$P")"
fi
echo "   container după test: $(diskutil info -plist "$P" | plutil -extract APFSContainerReference raw -o - - 2>/dev/null || echo niciunul)"
echo "== jurnalul sistemului (ultimul minut, refuzuri de dispozitiv):"
log show --last 1m --style compact --predicate 'eventMessage CONTAINS[c] "rdisk" OR eventMessage CONTAINS[c] "Sandbox" OR eventMessage CONTAINS[c] "deny" OR eventMessage CONTAINS[c] "block device"' 2>/dev/null | grep -v '^Timestamp' | tail -15
echo "== gata: $OUT"
echo 'GG_C2N_SONDA=GATA'
