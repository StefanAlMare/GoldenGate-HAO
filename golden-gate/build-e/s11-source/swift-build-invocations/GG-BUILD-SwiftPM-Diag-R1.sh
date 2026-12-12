#!/bin/bash
# GG-BUILD-SWIFTPM-DIAG-R1 — proba minimala SwiftPM pe E, cu IESIREA COMPLETA salvata (R1 pastra doar 400 de caractere). Nu modifica sistemul;
# scrie doar in ~/Developer/GG-Build-SwiftPM pe MacBook. Job in fundal (nohup), urmarit de aici; raportul pe iMac are doar rezumatul + erorile.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-SwiftPM-Diag-R1-$(date +%Y%m%d-%H%M%S).txt"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-spm-%r@%h -o ControlPersist=4h -o ConnectTimeout=10 -o ServerAliveInterval=30"
S(){ ssh $CM -T $MB "$@"; }
echo "-- parola MacBook (o data)"
S 'echo ok' >/dev/null || { echo "GG_SWIFTPM=FAIL ssh"; exit 1; }
if S 'pgrep -f "[g]gspm-job.sh" >/dev/null'; then echo "job deja pornit, ma atasez"; else
S 'cat > /tmp/ggspm-job.sh' <<'REMOTE'
#!/bin/bash
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
W="$HOME/Developer/GG-Build-SwiftPM/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W/Pkg/Sources/ggpkg"; cd "$W/Pkg" || exit 1
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggpkg", targets: [ .executableTarget(name: "ggpkg") ])\n' > Package.swift
printf 'print("GG_PKG_OK")\n' > Sources/ggpkg/main.swift
export DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer
echo "== SwiftPM diag $(date) dir=$W"
step(){ n="$1" to="$2"; shift 2; s=$(date +%s); t "$to" "$@" >"$W/$n.out" 2>&1; rc=$?; echo "[$n] rc=$rc ($(( $(date +%s)-s ))s) saida=$(wc -c < "$W/$n.out")B"
  echo "  --- erori (fara avertismentele hao/GG_E_R4_ABI/audit) ---"
  grep -v -E '^(hao-swift-audit|GG_E_R4_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' "$W/$n.out" | tail -25 | cut -c1-400; echo "  ---"; }
step 1-xcrun-find 300 xcrun -f swift-package
step 2-version 600 swift package --version
step 3-describe 900 swift package describe
step 4-resolve 900 xcodebuild -resolvePackageDependencies -scheme ggpkg
step 5-build 1500 swift build
echo "== SFARSIT; iesiri complete in $W/*.out"; echo GG_SPM_DONE
REMOTE
S 'rm -f /tmp/ggspm.log; nohup bash /tmp/ggspm-job.sh >/tmp/ggspm.log 2>&1 </dev/null & echo "job pornit in fundal (log /tmp/ggspm.log)"'
fi
exec > >(tee -a "$LOG") 2>&1
N=1
while :; do
  OUT=$(S "tail -n +$N /tmp/ggspm.log 2>/dev/null; echo @@LINES:\$(wc -l < /tmp/ggspm.log 2>/dev/null)") || { echo "(ssh intrerupt; reruleaza ca sa te ataseze)"; sleep 20; continue; }
  CNT=$(printf '%s\n' "$OUT" | sed -n 's/^@@LINES://p' | tail -1)
  printf '%s\n' "$OUT" | grep -v '^@@LINES:'
  [ -n "$CNT" ] && N=$((CNT+1))
  printf '%s\n' "$OUT" | grep -q '^GG_SPM_DONE' && break
  sleep 20
done
S 'rm -f /tmp/ggspm-job.sh' >/dev/null 2>&1
echo "Raport: $LOG"
