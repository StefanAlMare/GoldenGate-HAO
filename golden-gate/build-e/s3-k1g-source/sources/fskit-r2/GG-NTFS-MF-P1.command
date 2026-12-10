#!/bin/bash
# GG-NTFS-MF-P1 — compatibilitatea macFUSE (backend kext, Intel) + ntfs-3g pe R3. DOAR CITIRE, fără sudo, nimic instalat.
# MacBook (R3): SIP/csr-active-config, boot-args (AMFI), colecția auxiliară de kext-uri (AuxKC) și kext-urile terțe, starea OCLP,
#   macFUSE/ntfs-3g deja prezente?, regula fstab NTFS (trebuie să rămână: drumul Apple se blochează).
# iMac (Tahoe, local): uneltele pentru a construi ntfs-3g x86_64 (Xcode/CLT, autotools, pkg-config, Homebrew/MacPorts).
set -u; export LC_ALL=C
D="$HOME/Desktop/Golden/GG-FSKIT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/NTFS-MF-P1-$STAMP.txt"
read -r -d '' BODY <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; export LC_ALL=C
echo "== MacBook R3: $(sw_vers -buildVersion) $(sysctl -n hw.model)"
echo "   csrutil: $(csrutil status 2>&1 | head -1)"
echo "   csr-active-config: $(nvram csr-active-config 2>/dev/null | cut -f2)"
echo "   boot-args: $(nvram boot-args 2>/dev/null | cut -f2)"
echo "   secure boot (T2/ApSec): $(system_profiler SPiBridgeDataType 2>/dev/null | grep -i -E 'Model|Secure' | tr -s ' ' | tr '\n' ';' || true)"
echo "   AuxKC: $(ls -la /Library/KernelCollections/ 2>/dev/null | awk 'NR>1{print $5,$NF}' | tr '\n' ';')"
echo "   /Library/Extensions: $(ls /Library/Extensions 2>/dev/null | tr '\n' ' ')"
echo "   kext terțe încărcate: $(kmutil showloaded --list-only 2>/dev/null | grep -v com.apple | awk '{print $6,$7}' | tr '\n' ';')"
echo "   OCLP: $(ls /Library/Application\ Support/Dortania 2>/dev/null | tr '\n' ' ') $(defaults read /System/Library/CoreServices/OpenCore-Legacy-Patcher 2>/dev/null | grep -E 'OpenCore Legacy Patcher|PatcherSupportPkg|Time Patched' | tr -s ' ' | tr '\n' ';')"
plutil -p /System/Library/CoreServices/OpenCore-Legacy-Patcher.plist 2>/dev/null | grep -E '^  "' | cut -c1-120 | head -25 | sed 's/^/   OCLP patch: /'
echo "   macFUSE: $(ls -d /Library/Filesystems/macfuse.fs /Library/Frameworks/macFUSE.framework 2>/dev/null | tr '\n' ' ') $(defaults read /Library/Filesystems/macfuse.fs/Contents/Info CFBundleVersion 2>/dev/null)"
echo "   ntfs-3g: $(ls /usr/local/bin/ntfs-3g /opt/local/bin/ntfs-3g /usr/local/sbin/mkntfs 2>/dev/null | tr '\n' ' ')"
echo "   fstab NTFS: $(grep -v '^#' /etc/fstab | grep E5B6F154)"
echo "   ps fskitd: $(ps -axo stat,command | grep -E '[f]skitd' | head -1)"
echo GG_MF_END_REMOTE
EOF
{
echo "GG-NTFS-MF-P1 · $(date '+%F %T') · doar citire"
printf '%s\n' "$BODY" | ssh -o ConnectTimeout=30 "$TARGET" /bin/bash -s 2>&1
echo "== iMac (unde s-ar construi ntfs-3g x86_64): $(sw_vers -productVersion) $(sw_vers -buildVersion) $(uname -m)"
echo "   xcode-select: $(xcode-select -p 2>&1) · clang: $(clang --version 2>/dev/null | head -1)"
for x in brew port autoconf automake libtool glibtoolize pkg-config make git; do echo "   $x: $(command -v $x || echo lipsă)"; done
echo "   macFUSE pe iMac: $(ls -d /Library/Filesystems/macfuse.fs 2>/dev/null || echo absent)"
echo GG_MF_END
} 2>&1 | tee "$OUT"
grep -q GG_MF_END "$OUT" && echo "GATA. Raport: $OUT" || echo "ATENȚIE: raport parțial: $OUT"
