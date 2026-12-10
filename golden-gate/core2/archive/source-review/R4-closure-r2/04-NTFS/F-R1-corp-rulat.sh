#!/bin/bash
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
MODE="$1"; ARG="${2:-}"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
PB=/usr/libexec/PlistBuddy
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
F1=/Library/Preferences/FeatureFlags/Domain/FSKit.plist
F2=/Library/Preferences/FeatureFlags/Domain/DiskArbitration.plist
F3=/Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist
U1=b7dc0af3576bef7d8e19f4bfd238b2e11fb2215d69686cebcc189b76f7d6fa1b; B1='PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPCFET0NUWVBFIHBsaXN0IFBVQkxJQyAiLS8vQXBwbGUvL0RURCBQTElTVCAxLjAvL0VOIiAiaHR0cDovL3d3dy5hcHBsZS5jb20vRFREcy9Qcm9wZXJ0eUxpc3QtMS4wLmR0ZCI+CjxwbGlzdCB2ZXJzaW9uPSIxLjAiPgo8ZGljdD4KCTxrZXk+bXNkb3NVc2VGU0tpdE1vZHVsZTwva2V5PgoJPGRpY3Q+CgkJPGtleT5FbmFibGVkPC9rZXk+CgkJPGZhbHNlLz4KCTwvZGljdD4KPC9kaWN0Pgo8L3BsaXN0Pgo='
U2=1f75b871fe6e00ac32d1e269f7e831078dd7993c1e10cc6e9c1370cddca4b947; B2='PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPCFET0NUWVBFIHBsaXN0IFBVQkxJQyAiLS8vQXBwbGUvL0RURCBQTElTVCAxLjAvL0VOIiAiaHR0cDovL3d3dy5hcHBsZS5jb20vRFREcy9Qcm9wZXJ0eUxpc3QtMS4wLmR0ZCI+CjxwbGlzdCB2ZXJzaW9uPSIxLjAiPgo8ZGljdD4KCTxrZXk+RlNLaXRNb2R1bGVzUHJvYmU8L2tleT4KCTxkaWN0PgoJCTxrZXk+RW5hYmxlZDwva2V5PgoJCTxmYWxzZS8+Cgk8L2RpY3Q+CjwvZGljdD4KPC9wbGlzdD4K'
U3=10c4befe17025b25770cf532d6f56bf0df921346d5e231afb2d4e62c8dfe5082; B3='PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPCFET0NUWVBFIHBsaXN0IFBVQkxJQyAiLS8vQXBwbGUvL0RURCBQTElTVCAxLjAvL0VOIiAiaHR0cDovL3d3dy5hcHBsZS5jb20vRFREcy9Qcm9wZXJ0eUxpc3QtMS4wLmR0ZCI+CjxwbGlzdCB2ZXJzaW9uPSIxLjAiPgo8ZGljdD4KCTxrZXk+REFNb3VudE1ldGhvZDwva2V5PgoJPHN0cmluZz5rZXh0PC9zdHJpbmc+CjwvZGljdD4KPC9wbGlzdD4K'
BK=/private/var/db/gg-fskit-f-r1
F4=/private/var/empty/gg-c2-fstab-neatins
val(){ $PB -c "Print :$2" "$1" 2>/dev/null; }
gates(){
  G=0
  [ "$(sw_vers -buildVersion)" = 26B131 ] && ok "build 26B131" || { ko "build $(sw_vers -buildVersion) ≠ 26B131"; G=1; }
  for b in msdos exfat; do plutil -p /System/Library/Filesystems/$b.fs/Contents/Info.plist 2>/dev/null | grep -A3 FSImplementation | grep -q '"kext"' && ok "$b.fs declară kext" || { ko "$b.fs fără kext"; G=1; }; done
  KC=$(t 60 kmutil inspect 2>/dev/null)
  for k in msdosfs exfat; do echo "$KC" | grep -q "com.apple.filesystems.$k" && ok "$k.kext în colecția de boot" || { ko "$k.kext absent din colecția de boot"; G=1; }
    lipo -archs /System/Library/Extensions/$k.kext/Contents/MacOS/* 2>/dev/null | grep -q x86_64 && ok "$k.kext x86_64" || inf "$k.kext pe disc doar arm64; Golden 27 folosește copia x86_64 din colecția de boot (poarta de mai sus)"; done
  BOTH=$(for f in /System/Library/Filesystems/*.fs/Contents/Info.plist; do im=$(plutil -p "$f" 2>/dev/null | grep -A4 FSImplementation); echo "$im" | grep -q UserFS && echo "$im" | grep -q '"kext"' && basename $(dirname $(dirname "$f")); done | sort | tr '\n' ' ')
  [ "$BOTH" = "exfat.fs msdos.fs " ] && ok "DAMountMethod=kext afectează doar: $BOTH" || { ko "pachete UserFS+kext neașteptate: $BOTH"; G=1; }
  return $G
}
state(){
  for f in $F1 $F2 $F3; do [ -f $f ] && inf "$f sha=$(sha $f) $(stat -f '%Su:%Sg %Lp' $f)" || inf "$f absent"; done
  [ -f $F4 ] && { inf "fstab sha=$(sha $F4)"; grep -v '^[[:space:]]*#' $F4 | grep -v '^[[:space:]]*$' | sed 's/^/      fstab activ: /'; grep '^#GG-F-R1 ' $F4 | sed 's/^/      fstab suspendat: /'; } || inf "fstab absent"
  inf "chei: msdosUseFSKitModule=$(val $F1 msdosUseFSKitModule:Enabled || echo -) FSKitModulesProbe=$(val $F2 FSKitModulesProbe:Enabled || echo -) DAMountMethod=$(val $F3 DAMountMethod || echo -)"
}
plan(){ # cod de aprobare = sha al stării de dinainte (fișiere + porți)
  { for f in $F1 $F2 $F3 $F4; do echo "$f $(sha $f)"; done; sw_vers -buildVersion; } | shasum -a 256 | cut -c1-10
}
put(){ # $1 fișier $2 base64 upstream $3 sha upstream $4 cheie PlistBuddy $5 tip $6 valoare
  f=$1
  if [ ! -f "$f" ]; then
    mkdir -p "$(dirname "$f")"; echo "$2" | base64 -D > "$f.gg-new" && chown root:wheel "$f.gg-new" && chmod 0644 "$f.gg-new" && mv "$f.gg-new" "$f"
    [ "$(sha "$f")" = "$3" ] && ok "creat $f (bytes upstream $3)" || ko "creat $f dar sha=$(sha "$f") ≠ upstream"
  else
    cp -p "$f" "$f.gg-new"
    case "$4" in *:*) p=${4%%:*}; val "$f.gg-new" "$p" >/dev/null || $PB -c "Add :$p dict" "$f.gg-new";; esac
    $PB -c "Set :$4 $6" "$f.gg-new" 2>/dev/null || $PB -c "Add :$4 $5 $6" "$f.gg-new"
    plutil -lint "$f.gg-new" >/dev/null && mv "$f.gg-new" "$f" && chown root:wheel "$f" && chmod 0644 "$f" && ok "reconciliat $f: doar :$4 = $6 (restul cheilor neatinse)" || { rm -f "$f.gg-new"; ko "reconciliere eșuată $f"; }
  fi
}
echo "GG-FSKIT-F-R1 $MODE · $(date '+%F %T') · uid $(id -u)"
case "$MODE" in
--preflight)
  state; gates; g=$?
  echo "COD_APROBARE $(plan)  (porți: $([ $g = 0 ] && echo TOATE PASS || echo EȘUATE))";;
--apply)
  [ "$(id -u)" = 0 ] || { ko "apply cere sudo"; echo GG_F_END; exit 1; }
  state; gates || { ko "porți eșuate: nu aplic nimic"; echo GG_F_END; exit 1; }
  C=$(plan); [ "$ARG" = "$C" ] || { ko "cod de aprobare $ARG ≠ $C (starea s-a schimbat de la preflight): nu aplic nimic"; echo GG_F_END; exit 1; }
  B=$BK/$(date +%Y%m%d-%H%M%S); mkdir -p $B && chmod 700 $BK $B
  for f in $F1 $F2 $F3 $F4; do n=$(echo $f | tr / _)
    if [ -f $f ]; then cp -p $f $B/$n; printf '%s\t1\t%s\t%s\n' $f "$(sha $f)" "$(stat -f '%Su:%Sg:%Lp' $f)" >> $B/manifest.tsv
    else printf '%s\t0\t-\t-\n' $f >> $B/manifest.tsv; fi; done
  inf "copie de siguranță: $B ($(wc -l < $B/manifest.tsv) rânduri)"
  put $F1 "$B1" $U1 msdosUseFSKitModule:Enabled bool false
  put $F2 "$B2" $U2 FSKitModulesProbe:Enabled bool false
  put $F3 "$B3" $U3 DAMountMethod string kext
  if [ -f $F4 ]; then n=0; SUS=""
    while IFS= read -r line; do
      case "$line" in \#*|"") continue;; esac
      echo "$line" | grep -q noauto || continue
      u=$(echo "$line" | grep -oE 'UUID=[0-9A-Fa-f-]+' | cut -d= -f2); [ -n "$u" ] || continue
      ty=$(t 15 diskutil info "$u" 2>/dev/null </dev/null | awk -F: '/Type \(Bundle\)/{gsub(/ /,"",$2);print $2}')
      case "$ty" in ntfs|exfat|msdos) SUS="$SUS $u"; n=$((n+1)); inf "fstab: suspend noauto pentru $u ($ty)";; esac
    done < $F4
    awk -v sus="$SUS" 'BEGIN{n=split(sus,a," ")} { if ($0 !~ /^[[:space:]]*#/ && $0 ~ /noauto/) for(i=1;i<=n;i++) if (index($0,"UUID=" a[i])) { print "#GG-F-R1 " $0; next } ; print }' $F4 > $F4.gg-new
    chown root:wheel $F4.gg-new; chmod 0644 $F4.gg-new; mv $F4.gg-new $F4; ok "fstab: $n limitări suspendate (montare naturală la următoarea pornire)"
  fi
  state
  for f in $F1 $F2 $F3 $F4; do printf '%s\t%s\n' $f "$(sha $f)" >> $B/after.tsv; done
  [ $FAIL = 0 ] && echo "APLICAT. Efect la următoarea pornire. Rollback: --rollback" || echo "ATENȚIE: erori la apply; rulează --rollback";;
--rollback)
  [ "$(id -u)" = 0 ] || { ko "rollback cere sudo"; echo GG_F_END; exit 1; }
  B=$(ls -d $BK/2* 2>/dev/null | tail -1); [ -n "$B" ] || { ko "nicio tranzacție F-R1 de anulat"; echo GG_F_END; exit 1; }
  while IFS=$'\t' read -r f had s own; do n=$(echo $f | tr / _)
    if [ "$had" = 1 ]; then cp -p $B/$n $f && [ "$(sha $f)" = "$s" ] && ok "readus $f ($s)" || ko "readucere $f"
    else rm -f $f && ok "șters $f (nu exista înainte)"; fi
  done < $B/manifest.tsv
  mv $B $B.anulat && inf "tranzacția $B marcată anulată"; state; echo "ROLLBACK făcut. Efect la următoarea pornire.";;
--verifica)
  state
  L=$(t 120 log show --last boot --style compact --predicate 'process == "diskarbitrationd" AND eventMessage CONTAINS[c] "Skipping"' 2>/dev/null | grep -E 'msdos.fs|exfat.fs')
  [ -z "$L" ] && ok "de la boot: fără „Skipping msdos.fs/exfat.fs”" || { ko "încă „Skipping” de la boot (flag-urile nu au fost citite?)"; echo "$L" | sed 's/^/      /'; }
  W=/private/tmp/gg-f-r1-$$; mkdir -p $W
  for fs in "MS-DOS FAT32:msdos:GGFAT32" "ExFAT:exfat:GGEXFAT"; do IFS=: read -r fsn ty vn <<<"$fs"
    t 60 hdiutil create -size 64m -fs "$fsn" -volname $vn -layout GPTSPUD $W/$ty.dmg >/dev/null 2>&1 || { ko "$ty: hdiutil create"; continue; }
    o=$(t 60 hdiutil attach $W/$ty.dmg 2>&1); rc=$?
    mp=$(echo "$o" | awk -F'\t' '/\/Volumes\//{print $NF}' | tail -1)
    if [ $rc -eq 0 ] && [ -n "$mp" ]; then
      m=$(mount | grep " on $mp ("); echo "      $m"
      echo "$m" | grep -q "($ty" && ! echo "$m" | grep -q -i -E 'fskit|lifs' && ok "$ty montat prin DA cu driverul kernel ($ty)" || ko "$ty montat, dar nu prin $ty: $m"
      echo gg > "$mp/gg.txt" && [ "$(cat "$mp/gg.txt")" = gg ] && ok "$ty scriere/citire pe imaginea de test" || ko "$ty scriere/citire"
      dev=$(echo "$o" | awk '/\/Volumes\//{print $1}' | tail -1)
      t 45 hdiutil detach "$dev" >/dev/null 2>&1 && ok "$ty demontat" || ko "$ty demontare"
    else ko "$ty: hdiutil attach rc=$rc (124 = DA/FSKit blocat)"; fi
  done
  echo "   Volumele reale (montare naturală, fără limitările noastre):"
  t 30 diskutil list >/tmp/gg-f-list 2>&1 && ok "diskutil list răspunde (DA nu e blocat)" || ko "diskutil list expirat: DA blocat (vezi fskitd)"
  for dev in $(grep -oE 'disk[0-9]+s[0-9]+$' /tmp/gg-f-list); do i=$(t 15 diskutil info $dev 2>/dev/null) || continue
    ty=$(echo "$i" | awk -F: '/Type \(Bundle\)/{gsub(/ /,"",$2);print $2}'); pt=$(echo "$i" | awk -F: '/Partition Type/{gsub(/^ +/,"",$2);print $2}')
    case "$ty" in ntfs|exfat|msdos) ;; *) continue;; esac
    mp=$(echo "$i" | awk -F: '/Mount Point/{gsub(/^ +/,"",$2);print $2}')
    if [ -n "$mp" ]; then m=$(mount | grep " on $mp ("); inf "$dev $ty ($pt) MONTAT: $m"
      [ "$ty" = exfat ] && { echo "$m" | grep -q -i -E 'fskit|lifs' && ko "$dev exfat montat prin FSKit, nu prin kext" || ok "$dev exfat montat natural prin driverul kernel"; }
    else [ "$pt" = EFI ] && inf "$dev EFI nemontat (normal: EFI nu se montează automat; test manual cu ESP Mounter/Hackintool/diskutil)" || inf "$dev $ty ($pt) NEMONTAT"; fi
  done; rm -f /tmp/gg-f-list
  t 30 kmutil showloaded --list-only 2>/dev/null | grep -i -E 'msdos|exfat' | sed 's/^/      kext: /'
  r=$(t 30 hdiutil attach -nomount ram://8192 2>&1 | awk '{print $1}'); [ -n "$r" ] && t 30 hdiutil detach $r >/dev/null 2>&1 && ok "RAM disk atașat/detașat ($r)" || ko "RAM disk"
  e=$(t 15 diskutil info disk0s1 2>/dev/null | grep -c msdos); [ "$e" -ge 1 ] && inf "EFI internă disk0s1 vizibilă; montarea ei se face manual (ESP Mounter/Hackintool/diskutil), nu aici"
  ps -axo pid,stat,command | grep -E 'fskitd|diskarbitrationd' | grep -v grep | sed 's/^/      ps: /'
  mount | grep -c ' (apfs' | sed 's/^/      montări APFS: /'
  rm -rf $W;;
*) ko "mod necunoscut $MODE";;
esac
echo "VERDICT F-R1 $MODE · PASS $PASS · FAIL $FAIL · INFO $INFO"
echo GG_F_END
exec >&- 2>&-; sleep 2
