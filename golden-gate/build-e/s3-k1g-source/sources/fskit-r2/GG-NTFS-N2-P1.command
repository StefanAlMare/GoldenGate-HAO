#!/bin/bash
# GG-NTFS-N2-P1 — NTFS pe R3, DOAR CITIRE, fără sudo, fără montări. Compară drumul NTFS din R3 (27, 26B131) cu cel din Tahoe („2012”, montat pe MacBook).
# Întrebări: (1) Tahoe montează NTFS tot prin lifs + UVFSService (livefiles_ntfs)? (2) lifs.kext din colecția de boot R3 este exact cel din Tahoe (UUID)?
# (3) Ce versiuni au, în R3 față de Tahoe: UVFSService, LiveFS.framework, livefiles_ntfs, fskitd, lifs.kext din 27 (are x86_64?)
# (4) Există în Tahoe/R3 un ntfs.kext sau mount_ntfs (drum kernel)? Rezultatul alege reparația: potrivirea user↔kernel pe drumul Apple.
set -u; export LC_ALL=C
D="$HOME/Desktop/Golden/GG-FSKIT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/NTFS-N2-P1-$STAMP.txt"
read -r -d '' BODY <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; export LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -c1-16; }
ver(){ defaults read "$1/Contents/Info" CFBundleVersion 2>/dev/null || defaults read "$1/Resources/Info" CFBundleVersion 2>/dev/null || echo "?"; }
uu(){ dwarfdump --uuid "$1" 2>/dev/null | awk '{print $2"("$3")"}' | tr '\n' ' '; }
T=/Volumes/2012; [ -d $T/System/Library ] || T=$(ls -d /Volumes/*/System/Library/CoreServices/SystemVersion.plist 2>/dev/null | grep -v '^/System' | head -1 | sed 's|/System/Library.*||')
echo "R3: $(sw_vers -productVersion) $(sw_vers -buildVersion) · Tahoe: $T $(defaults read $T/System/Library/CoreServices/SystemVersion ProductBuildVersion 2>/dev/null)"
for R in "" "$T"; do N=${R:-R3}; [ "$N" != R3 ] && N=Tahoe
  echo "== $N"
  f=$R/System/Library/Filesystems/ntfs.fs/Contents/Info.plist
  echo "   ntfs.fs sha=$(sha $f) FSImplementation: $(plutil -p $f 2>/dev/null | grep -A3 FSImplementation | tr -s ' \n' ' ')"
  ls $R/System/Library/Filesystems/ntfs.fs/Contents/Resources 2>/dev/null | grep -v lproj | tr '\n' ' ' | sed 's/^/   ntfs.fs res: /'; echo
  for k in lifs ntfs; do kx=$R/System/Library/Extensions/$k.kext; [ -d $kx ] && echo "   $k.kext v$(ver $kx) $(defaults read $kx/Contents/Info CFBundleShortVersionString 2>/dev/null) archs=$(lipo -archs $kx/Contents/MacOS/* 2>/dev/null) uuid=$(uu $kx/Contents/MacOS/$k)" || echo "   $k.kext absent"; done
  for b in /System/Library/PrivateFrameworks/UVFSXPCService.framework/Versions/A/XPCServices/UVFSService.xpc /System/Library/PrivateFrameworks/LiveFS.framework /System/Library/PrivateFrameworks/UserFS.framework; do
    [ -e $R$b ] && echo "   $(basename $b) v$(ver $R$b)" || echo "   $(basename $b) absent"; done
  x=$R/System/Library/PrivateFrameworks/UVFSXPCService.framework/Versions/A/XPCServices/UVFSService.xpc/Contents/MacOS/UVFSService; [ -f $x ] && echo "   UVFSService archs=$(lipo -archs $x) sha=$(sha $x) uuid=$(uu $x)"
  for x in $R/usr/libexec/fskitd $R/sbin/mount_ntfs $R/System/Library/Filesystems/ntfs.fs/Contents/Resources/livefiles_ntfs.dylib; do [ -e $x ] && echo "   $(basename $x) archs=$(lipo -archs $x 2>/dev/null) sha=$(sha $x) uuid=$(uu $x)"; done
  find $R/System/Library $R/usr/lib -maxdepth 4 -name 'livefiles_*.dylib' 2>/dev/null | head -8 | sed 's/^/   plugin: /'
  ls $R/System/Library/Extensions 2>/dev/null | grep -i -E 'lifs|ntfs|fuse|userfs|livefs' | sed 's/^/   ext: /'
done
echo "== lifs în colecția de boot R3 (încărcat) vs fișierele"
t 30 kmutil showloaded --list-only 2>/dev/null | grep -i lifs | sed 's/^/   loaded: /'
t 60 kmutil inspect -V release 2>/dev/null | grep -i -A1 lifs | head -6 | sed 's/^/   bootKC: /'
[ -n "$T" ] && for kc in $T/System/Library/KernelCollections/BootKernelExtensions.kc; do [ -f $kc ] && echo "   Tahoe BootKC: $(ls -la $kc | awk '{print $5}') B"; done
echo "== ce rulează pentru LiveFS acum"
ps -axo pid,stat,etime,command | grep -E 'UVFS|userfsd|fskitd|lifs' | grep -v grep | cut -c1-160 | sed 's/^/   ps: /'
echo "== istoric NTFS pe Tahoe (Alex îl montează acolo): jurnalul ultimei sesiuni Tahoe nu e accesibil de aici; se verifică separat"
echo GG_N2P1_END
exec >&- 2>&-; sleep 2
EOF
echo "GG-NTFS-N2-P1 · $(date '+%F %T') · doar citire · raport $OUT"
printf '%s\n' "$BODY" | ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 "$TARGET" /bin/bash -s 2>&1 | tee "$OUT"
grep -q GG_N2P1_END "$OUT" && echo "GATA. Raport: $OUT" || echo "ATENȚIE: nu a ajuns la final. Raport parțial: $OUT"
