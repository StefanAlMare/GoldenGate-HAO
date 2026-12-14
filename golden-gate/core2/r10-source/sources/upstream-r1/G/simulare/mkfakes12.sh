#!/bin/bash
# fakes for GG-C2U-12 simulation; state in $S
F=$1; S=$2; mkdir -p "$F" "$S"
cat > $F/sw_vers <<X
#!/bin/bash
cat "$S/build" 2>/dev/null || echo 26B131
X
cat > $F/xcode-select <<X
#!/bin/bash
[ -f "$S/xcode" ] && cat "$S/xcode" || { echo "xcode-select: error: unable to get active developer directory" >&2; exit 2; }
X
cat > $F/kmutil <<X
#!/bin/bash
[ -f "$S/kext" ] && echo "  123 0 0xffff 0x1 0x1 io.macfuse.filesystems.macfuse (5.5.0)"; exit 0
X
cat > $F/launchctl <<X
#!/bin/bash
case \$1 in print) [ -f "$S/running" ] && echo "	state = running"; exit 0;; bootout) rm -f "$S/running";; bootstrap) touch "$S/running";; esac; exit 0
X
cat > $F/mount <<X
#!/bin/bash
cat "$S/mounts" 2>/dev/null; exit 0
X
cat > $F/diskutil <<X
#!/bin/bash
[ "\$1" = unmount ] && { echo "unmount \$2" >> "$S/log"; : > "$S/mounts"; }; exit 0
X
cat > $F/umount <<X
#!/bin/bash
exit 0
X
cat > $F/sleep <<X
#!/bin/bash
exit 0
X
# port fake: installed ports in $S/ports (one per line); fail modes via $S/portfail
cat > $F/port <<X
#!/bin/bash
S="$S"; R="\$GG_SIM_ROOT"
while [[ \$1 == -* ]]; do shift; done
cmd=\$1; shift
case \$cmd in
 installed) grep -qx "\$1" \$S/ports 2>/dev/null && echo "  \$1 @1.0_0 (active)"; exit 0;;
 info) [ -f \$S/notree ] && exit 1; echo "ntfs-3g @2026.11.30"; exit 0;;
 sync) rm -f \$S/notree; echo synced >> \$S/log; exit 0;;
 install) echo "install \$1" >> \$S/log
   for p in ossp-uuid macfuse; do grep -qx \$p \$S/ports 2>/dev/null || { echo \$p >> \$S/ports; echo "---> Installing \$p"; }; done
   [ \$p = macfuse ] ; mkdir -p "\$R/Library/Filesystems/macfuse.fs/Contents"
   [ -f \$S/portfail ] && { echo "Error: build failed"; exit 1; }
   echo ntfs-3g >> \$S/ports; mkdir -p "\$R/opt/local/bin"; printf '#!/bin/sh\n' > "\$R/opt/local/bin/ntfs-3g"; chmod 755 "\$R/opt/local/bin/ntfs-3g"; echo "---> Installing ntfs-3g"; exit 0;;
 uninstall) echo "uninstall \$1" >> \$S/log; grep -vx "\$1" \$S/ports > \$S/p2; mv \$S/p2 \$S/ports
   [ \$1 = ntfs-3g ] && rm -f "\$R/opt/local/bin/ntfs-3g"; [ \$1 = macfuse ] && rm -rf "\$R/Library/Filesystems/macfuse.fs"; exit 0;;
esac
exit 0
X
chmod 755 $F/*
