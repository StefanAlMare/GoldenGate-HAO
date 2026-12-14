#!/bin/bash
# GG-C2X-02-COPIERE-P5Q R1 · CORE2 · în Golden (C2N-B) pe P5Q cu sudo, lansat de pe iMac (GG-C2X-02-XCODE.command copiere).
# Xcode de pe drive-ul „macOS”, ca pe vechiul Core 2 (GG-C2-15 + GG-C2-35 r2, rețeta MBP91), fără /opt/local (făcut de GG-C2X-01):
#   /Applications/Xcode-27.2.app (Xcode-ul real 27B52), /Applications/Xcode.app (lansatorul GoldenGate), /Library/Developer/CommandLineTools;
#   apoi xcode-select = CLT, acordul de licență scris nativ și pachetele Apple semnate din Xcode (FIRSTLAUNCH-E-R1b), fără xcodebuild ca root.
# Drive-ul doar se citește; nimic suprascris. Nu atinge System, Preboot, Cryptex, EFI, HAO. --revert scoate exact ce a creat (chitanță).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
MOD=${1:---aplica}; DST=/System/Volumes/Data; DB=/private/var/db/gg-c2x
p(){ echo "[$(date +%H:%M:%S)] $*"; }
die(){ p "OPRIT: $*"; echo 'GG_C2X_02=FAIL'; exit 1; }
[[ $EUID == 0 ]] || die 'rulează cu sudo'
[[ $(sw_vers -buildVersion) == 26B131 ]] || die 'nu e Golden 26B131'
sysctl -n machdep.cpu.brand_string 2>/dev/null | grep -q Q9300 || die 'nu e P5Q (Q9300)'
mkdir -p "$DB"; chmod 755 "$DB"; mkdir "$DB/blocare" 2>/dev/null || die "altă execuție rulează ($DB/blocare)"
trap 'rmdir "$DB/blocare" 2>/dev/null' EXIT
U=${SUDO_USER:-gg-user}; H=$(eval echo "~$U")
p "GG-C2X-02 $MOD · $(sw_vers -buildVersion) · utilizator $U"
if [[ $MOD == --revert ]]; then
  R=$(ls -t "$DB"/chitanta-02-*.txt 2>/dev/null | head -1); [[ -n $R ]] || die 'nicio chitanță GG-C2X-02'
  while read -r t x; do case $t in
    o) rm -rf "${DST:?}/$x" && p "scos /$x";;
    pref) defaults delete /Library/Preferences/com.apple.dt.Xcode 2>/dev/null; p 'scos acordul de licență';;
    xs) xcode-select -r 2>/dev/null; p 'xcode-select readus la implicit';;
    mc) [[ -f $x.gg-c2x-02 ]] && mv -f "$x.gg-c2x-02" "$x" && p "macports.conf readus";;
  esac; done < <(tail -r "$R")
  grep '^pkg ' "$R" | while read -r _ n; do p "INFO pachetul Apple instalat rămâne (fișiere Apple, nu GG): $n"; done
  mv "$R" "$R.anulat"; echo 'GG_C2X_02=REVERT'; exit 0
fi
[[ $MOD == --aplica ]] || die "mod necunoscut: $MOD"
[[ -x /opt/local/bin/python3.14 ]] || die 'MacPorts (python3.14) lipsește: întâi GG-C2X-01'
SRC=""; for v in "/Volumes/macOS - Data" "/Volumes/macOS"; do [[ -d $v/Applications/Xcode.app || -d $v/Applications/Xcode-27.2.app ]] && { SRC=$v; break; }; done
[[ -n $SRC ]] || { diskutil mount "macOS - Data" >/dev/null 2>&1; [[ -d "/Volumes/macOS - Data/Applications" ]] && SRC="/Volumes/macOS - Data"; }
[[ -n $SRC ]] || die 'nu găsesc drive-ul „macOS” montat'
XS="$SRC/Applications/Xcode-27.2.app"
if [[ ! -d $XS ]]; then for c in "$SRC"/Users/*/Library/"Application Support"/GoldenGate/Xcode-Real/Xcode-27.2.app; do [[ -d $c ]] && XS=$c; done; fi
[[ -d $XS/Contents/MacOS ]] || die "pe drive nu găsesc Xcode-27.2.app (nici în /Applications, nici în Xcode-Real)"
[[ -d $SRC/Applications/Xcode.app ]] || die 'pe drive nu găsesc lansatorul /Applications/Xcode.app'
[[ $(defaults read "$SRC/Applications/Xcode.app/Contents/Info" CFBundleIdentifier 2>/dev/null) == ro.goldengate.xcode-single ]] || die 'Xcode.app de pe drive nu e lansatorul GoldenGate (ro.goldengate.xcode-single)'
b=$(defaults read "$XS/Contents/version" ProductBuildVersion 2>/dev/null); a=$(lipo -archs "$XS/Contents/MacOS/Xcode" 2>/dev/null)
p "sursă: $XS · build $b · arhitecturi $a"
case " $a " in *x86_64*) die "Xcode de pe drive are deja o felie x86_64 (LS-SLICE făcut pe alt Mac, legat de alt libhao). Nu-l copiez; spune-i lui Claude.";; esac
# perechi sursă → destinație (relativ la volumul Data al Golden)
L=("$XS|Applications/Xcode-27.2.app" "$SRC/Applications/Xcode.app|Applications/Xcode.app" "$SRC/Library/Developer/CommandLineTools|Library/Developer/CommandLineTools")
need=0; COPY=()
for e in "${L[@]}"; do s=${e%%|*}; d=${e#*|}
  [[ -e $s ]] || { p "pe drive nu există $s (sar)"; continue; }
  if [[ -e $DST/$d ]]; then
    ls "$DB"/chitanta-02-*.txt >/dev/null 2>&1 && die "/$d există dintr-o rulare GG-C2X-02: întâi --revert"
    die "/$d există deja în Golden, de origine necunoscută: nu-l ating (spune-i lui Claude)"; fi
  k=$(du -sk "$s" | awk '{print $1}'); need=$((need+k)); COPY+=("$e"); p "de copiat /$d: $((k/1024)) MB"
done
free=$(df -k "$DST" | awk 'NR==2{print $4}'); p "necesar $((need/1024)) MB, liber $((free/1024)) MB"
(( need + 5242880 < free )) || die 'spațiu insuficient (păstrez 5 GB rezervă)'
R=$DB/chitanta-02-$(date +%Y%m%d-%H%M%S).txt; : > "$R"; chmod 644 "$R"
for e in "${COPY[@]}"; do s=${e%%|*}; d=${e#*|}
  p "copiez /$d (Xcode are 2,7 GB: câteva minute)"; mkdir -p "$(dirname "$DST/$d")"; echo "o $d" >> "$R"
  ditto "$s" "$DST/$d.gg-new" && mv "$DST/$d.gg-new" "$DST/$d" || { rm -rf "${DST:?}/$d.gg-new"; die "copierea /$d (--revert curăță)"; }
  p "  gata /$d"
done
chflags hidden /Applications/Xcode-27.2.app 2>/dev/null
if [[ -d /Library/Developer/CommandLineTools ]]; then echo "xs" >> "$R"; xcode-select -s /Library/Developer/CommandLineTools; fi
p "xcode-select: $(xcode-select -p 2>&1 | grep -v '^dyld')"
# licența și pachetele Apple din Xcode (GG-C2-35 r2, nativ, fără xcodebuild ca root)
X=/Applications/Xcode-27.2.app; LI=$X/Contents/Resources/LicenseInfo.plist
V=$(defaults read "$X/Contents/version.plist" CFBundleShortVersionString 2>/dev/null); ID=$(/usr/libexec/PlistBuddy -c 'Print :licenseID' "$LI" 2>/dev/null)
[[ -n $V && -n $ID ]] || die 'nu pot citi versiunea/licența Xcode'
echo "pref" >> "$R"
defaults write /Library/Preferences/com.apple.dt.Xcode IDEXcodeVersionForAgreedToGMLicense "$V"
defaults write /Library/Preferences/com.apple.dt.Xcode IDELastGMLicenseAgreedTo "$ID"
p "acord de licență: Xcode $V / $ID"
for k in "$X"/Contents/Resources/Packages/*.pkg; do n=$(basename "$k")
  pkgutil --check-signature "$k" 2>/dev/null | grep -q 'signed Apple Software' || { p "sar (semnătură): $n"; continue; }
  o=$(installer -pkg "$k" -target / 2>&1 | grep -v '^dyld' | tail -1); echo "pkg $n" >> "$R"; p "pachet Apple $n: $o"
done
# MacPorts: developer_dir din macports.conf (venit de pe MacBook) arată spre un dosar inexistent pe Core 2 → comentat, MacPorts îl găsește singur
MC=/opt/local/etc/macports/macports.conf
dd=$(sed -n 's/^developer_dir[[:space:]]*//p' "$MC" 2>/dev/null | head -1)
if [[ -n $dd && ! -d $dd ]]; then cp -p "$MC" "$MC.gg-c2x-02"; echo "mc $MC" >> "$R"
  sed -i '' 's|^developer_dir[[:space:]]|#developer_dir (GG-C2X-02: dosar inexistent pe Core 2) |' "$MC" && p "macports.conf: developer_dir $dd (inexistent) comentat; MacPorts îl găsește singur"
fi
p "port: $(/opt/local/bin/port version 2>&1 | grep -v '^dyld' | tr '\n' ' ')"
p "CLT: $(pkgutil --pkg-info=com.apple.pkg.CLTools_Executables 2>/dev/null | awk '/version/{print $2}') · lansator: $(defaults read /Applications/Xcode.app/Contents/Info CFBundleIdentifier 2>/dev/null)"
p "chitanță: $R"; echo 'GG_C2X_02=PASS'
