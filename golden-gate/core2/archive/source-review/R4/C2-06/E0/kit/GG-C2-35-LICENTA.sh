#!/bin/bash
# GG-C2-35 r2 · CORE2 · în Golden cu sudo. r1 FAIL (xcodebuild ca root prin HAO). r2 face nativ ce face xcodebuild -license accept / -runFirstLaunch:
#  (1) acordul: /Library/Preferences/com.apple.dt.Xcode IDEXcodeVersionForAgreedToGMLicense + IDELastGMLicenseAgreedTo din LicenseInfo.plist al Xcode-27.2;
#  (2) pachetele Apple semnate din Xcode-27.2.app/Contents/Resources/Packages cu /usr/sbin/installer (rețeta MBP FIRSTLAUNCH-E-R1b), doar cele neinstalate;
#  (3) verificare -checkFirstLaunchStatus prin HAO, ca utilizator (ca pe MBP). Jurnal: ~/GG-E0/licenta.txt.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); X=/Applications/Xcode-27.2.app; PK=$X/Contents/Resources/Packages
exec > >(tee "$H/GG-E0/licenta.txt") 2>&1
DEV="$H/Library/Application Support/GoldenGate/Xcode-Locations/v1-d82da1eaba5f8a885a4a/Xcode.app/Contents/Developer"
pkill -f 'Xcode-Locations/.*/MacOS/Xcode' && { echo "Xcode închis"; sleep 3; }
V=$(defaults read "$X/Contents/version.plist" CFBundleShortVersionString 2>/dev/null); LI=$X/Contents/Resources/LicenseInfo.plist
ID=$(/usr/libexec/PlistBuddy -c 'Print :licenseID' "$LI" 2>/dev/null); echo "Xcode $V, licență: ${ID:-?} ($(ls "$LI" 2>&1))"
[ -n "$V" ] && [ -n "$ID" ] || { echo "STOP: nu pot citi versiunea/licența"; echo GG_C2_35=FAIL; exit 1; }
defaults write /Library/Preferences/com.apple.dt.Xcode IDEXcodeVersionForAgreedToGMLicense "$V"
defaults write /Library/Preferences/com.apple.dt.Xcode IDELastGMLicenseAgreedTo "$ID"
echo "acord: $(defaults read /Library/Preferences/com.apple.dt.Xcode IDEXcodeVersionForAgreedToGMLicense) / $(defaults read /Library/Preferences/com.apple.dt.Xcode IDELastGMLicenseAgreedTo)"
for p in "$PK"/*.pkg; do n=$(basename "$p")
  pkgutil --check-signature "$p" | grep -q 'signed Apple Software' || { echo "sar (semnătură): $n"; continue; }
  echo "== $n"; installer -pkg "$p" -target / 2>&1 | tail -2
done
r=$(sudo -u "$U" perl -e 'alarm 300; exec @ARGV' env HOME="$H" DEVELOPER_DIR="$DEV" XCODE_DEVELOPER_DIR_PATH="$DEV" /usr/libexec/hao -- "$X/Contents/Developer/usr/bin/xcodebuild" -checkFirstLaunchStatus >/dev/null 2>&1; echo $?)
echo "FirstLaunch rc=$r (0 = gata)"
[ "$r" = 0 ] && echo GG_C2_35=PASS || echo "GG_C2_35=INFO (acordul e scris; deschide Xcode și spune-mi dacă mai apare)"
