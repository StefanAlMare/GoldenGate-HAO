#!/bin/bash
# GG-C2-14-UNELTE · CORE2 · inventar DOAR CITIRE în Golden pe P5Q, ~1-2 min: discuri și volume (inclusiv drive-ul nou),
# unde sunt Xcode, Command Line Tools și MacPorts (Golden, volumul Tahoe, alte volume), ce vede xcode-select. Nu montează și nu scrie nimic.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/usr/libexec
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-$(id -un)}; H=$(eval echo "~$U"); B=$H/GG-E0; TS=$(date -u +%Y%m%dT%H%M%SZ); O=$B/unelte-$TS; mkdir -p "$O" || exit 1
t(){ local s=$1; shift; "$@" & local c=$! n=0; while kill -0 "$c" 2>/dev/null; do (( n >= s )) && { kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*"; break; }; sleep 1; n=$((n+1)); done; wait "$c" 2>/dev/null; }
hdr(){ echo; echo "### $*"; }
{ hdr diskutil-list; t 60 diskutil list
  hdr mount; mount
  hdr volume; for v in /Volumes/*; do echo "== $v"; t 15 diskutil info "$v" 2>/dev/null | grep -E 'Device Node|Volume Name|Type \(Bundle\)|File System Personality|Protocol|Device Location|Removable|Volume Total Space|Volume Free Space|Mounted'; done
  hdr fizice; t 30 system_profiler SPSerialATADataType SPNVMeDataType SPUSBHostDataType 2>/dev/null | grep -E 'Model|Capacity|BSD Name|Medium Type|Protocol|Bay Name|Product ID|Speed:' | head -80
  hdr nemontate; for p in $(t 30 diskutil list | grep -oE 'disk[0-9]+s[0-9]+$'); do i=$(t 10 diskutil info $p 2>/dev/null); m=$(echo "$i" | awk -F': *' '/^ *Mounted:/{print $2}'); [[ $m == No ]] && echo "$p $(echo "$i" | awk -F': *' '/Volume Name|Type \(Bundle\)|Partition Type|Disk Size/{printf "%s=%s; ",$1,$2}')"; done
} > "$O/1-discuri.txt" 2>&1
{ hdr xcode-select; xcode-select -p 2>&1; sudo -u "$U" xcode-select -p 2>&1
  hdr clt; ls -la /Library/Developer/CommandLineTools 2>&1 | head; pkgutil --pkg-info com.apple.pkg.CLTools_Executables 2>&1
  hdr xcode-uri; for v in / /Volumes/*; do for a in "$v"/Applications/Xcode*.app "$v"/Xcode*.app "$v"/*/Xcode*.app; do [[ -e $a ]] || continue
      echo "$a  ver=$(defaults read "$a/Contents/version" CFBundleShortVersionString 2>/dev/null) build=$(defaults read "$a/Contents/version" ProductBuildVersion 2>/dev/null) link=$(readlink "$a")"; done; done
  hdr macports; for v in "" /Volumes/*; do for d in "$v/opt/local" "$v/opt" ; do [[ -e $d ]] && echo "$d -> $(readlink "$d") ; $(ls "$d" 2>/dev/null | tr '\n' ' ' | head -c 300)"; done
      [[ -x $v/opt/local/bin/port ]] && echo "  port: $("$v/opt/local/bin/port" version 2>&1 | head -1); porturi active: $(ls "$v/opt/local/var/macports/registry" 2>/dev/null | head -3)"; done
  hdr opt-golden; ls -la /opt /opt/local 2>&1 | head -20; cat /etc/synthetic.conf 2>&1; ls -la /etc/paths.d 2>&1
  hdr port-golden; [[ -x /opt/local/bin/port ]] && t 30 /opt/local/bin/port installed requested 2>&1 | head -40
  hdr ntfs-3g; ls -la /opt/local/bin/ntfs-3g /usr/local/bin/ntfs-3g 2>&1
  hdr macfuse; ls -la /Library/Filesystems 2>&1; pkgutil --pkgs 2>/dev/null | grep -i -E 'fuse|macports|xcode|CLTools'
  hdr hao-xcode; ls -la /usr/lib/hao 2>&1 | head -40
} > "$O/2-unelte.txt" 2>&1
cd "$B" && tar czf unelte-golden.tgz "unelte-$TS" && rm -rf "${O:?}"; chown "$U" "$B/unelte-golden.tgz"
echo 'GG_C2_14_UNELTE=GATA'
