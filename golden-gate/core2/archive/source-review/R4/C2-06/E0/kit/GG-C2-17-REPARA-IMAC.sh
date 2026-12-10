#!/bin/bash
# GG-C2-17-REPARA-IMAC · CORE2 · = GG-C2-12-FS + GG-C2-17-EXTRA (dovezi pentru reparațiile de sistem, fără setări de utilizator)
# GG-C2-12-FS-IMAC · CORE2 · rulat pe iMac. Aduce în Golden pe P5Q (doar Data, fără fișiere Apple, fără EFI) rezolvările MBP91 pentru discuri:
#   1. exFAT și MS-DOS/FAT prin driverul kernel (GG-FSKIT-F-R1: 3 chei FSKit/DiskArbitration) — inclusiv montarea EFI;
#   2. garda NTFS (ggntfs.fs) + gg-ntfsd r3 (GG-NTFS-GUARD-R3): orice NTFS ocolește FSKit, deci Disk Arbitration nu se mai blochează.
# fstab rămâne neatins (ca pe MBP91). NTFS read-write mai cere ntfs-3g + kextul macFUSE din EFI (pasul următor).
# Copie de rezervă și rollback: --revert. O parolă pentru Golden, o parolă sudo. Efect complet după repornire.
set -u
MODE=${1:---apply}; T=${2:-USER@192.0.2.242}
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
SRC=$HOME/Desktop/Golden/GG-FSKIT-R2; G3=$SRC/NTFS-GUARD-R3
OUT=$R/REPARA-$(date +%Y%m%d-%H%M%S)${MODE}.txt
B=$(mktemp -d /tmp/gg-c2-fs.XXXXXX); CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
KH=$HOME/.ssh/known_hosts_gg_golden_p5q
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; rm -rf "${B:?}"; }
trap fin EXIT
die(){ echo "OPRIT: $*"; echo 'GG_C2_17_REPARA_IMAC=FAIL'; exit 1; }
case $MODE in --apply|--revert) ;; *) die "mod necunoscut $MODE (--apply sau --revert)";; esac
for f in GG-FSKIT-F-R1.command NTFS-GUARD-R3/GG-NTFS-GUARD-R3.command NTFS-GUARD-R3/gg-ntfsd.c NTFS-GUARD-R3/ggntfs_core.h NTFS-GUARD-R3/ggntfs_util.c; do [[ -f $SRC/$f ]] || die "lipsește $SRC/$f"; done
# F-R1: corpul care rulează în țintă, cu modul ca argument și fstab scos din tranzacție (pe P5Q fstab rămâne cum e)
python3 -I - "$SRC/GG-FSKIT-F-R1.command" "$B/fr1.sh" <<'PY' || exit 1
import sys
s=open(sys.argv[1],encoding='utf-8').read().split('\n')
a=s.index("read -r -d '' BODY <<'EOF'")+1; b=next(i for i in range(a,len(s)) if s[i]=='EOF')
body='\n'.join(s[a:b])
for old,new in [('MODE="__MODE__"; ARG="__ARG__"','MODE="$1"; ARG="${2:-}"'),('F4=/private/etc/fstab','F4=/private/var/empty/gg-c2-fstab-neatins'),
                ('|| { ko "$k.kext fără x86_64"; G=1; }','|| inf "$k.kext pe disc doar arm64; Golden 27 folosește copia x86_64 din colecția de boot (poarta de mai sus)"')]:
    assert body.count(old)==1,old; body=body.replace(old,new)
open(sys.argv[2],'w',encoding='utf-8').write('#!/bin/bash\n'+body+'\n')
PY
cp "$G3/GG-NTFS-GUARD-R3.command" "$B/gg-ntfs-guard.sh"
if [[ $MODE == --apply ]]; then
  CF=(-O2 -Wall -arch x86_64 -mmacosx-version-min=12.0)
  xcrun clang "${CF[@]}" -framework DiskArbitration -framework CoreFoundation -o "$B/gg-ntfsd" "$G3/gg-ntfsd.c" -I"$G3" \
    && xcrun clang "${CF[@]}" -o "$B/ggntfs.util" "$G3/ggntfs_util.c" -I"$G3" || die 'compilarea gg-ntfsd/ggntfs.util'
  codesign -s - -f "$B/gg-ntfsd" "$B/ggntfs.util" 2>/dev/null || die 'semnarea ad-hoc'
fi
cat > "$B/c2fs.sh" <<'RUN'
#!/bin/bash
# rulează în Golden ca root; $1 = --apply | --revert
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'trebuie root'; exit 1; }
[[ $(sw_vers -buildVersion) == 26B131 ]] || { echo 'OPRIT: nu e Golden 26B131'; exit 1; }
IN=/tmp/gg-ntfs-guard; D=/private/var/db/gg-c2-fs; mkdir -p "$D"; chmod 700 "$D"
if [[ $1 == --apply ]]; then
  echo '== 1. exFAT și MS-DOS/FAT prin driverul kernel (F-R1)'
  pre=$(bash $IN/fr1.sh --preflight 2>&1); echo "$pre" | grep -E 'PASS|FAIL|INFO|COD_'
  cod=$(echo "$pre" | awk '{for(i=1;i<NF;i++) if($i=="COD_APROBARE") print $(i+1)}' | tail -1)
  echo "$pre" | grep -q 'porți: TOATE PASS' || { echo 'OPRIT: porțile F-R1 nu trec, nu aplic nimic'; echo 'GG_C2_12_FS=FAIL'; exit 1; }
  ap=$(bash $IN/fr1.sh --apply "$cod" 2>&1); echo "$ap" | grep -E 'PASS|FAIL|INFO|APLICAT|ATENȚIE|VERDICT'
  echo "$ap" | grep -q 'APLICAT. Efect' || { echo 'OPRIT: F-R1 nu s-a aplicat'; echo 'GG_C2_12_FS=FAIL'; exit 1; }
  echo '== 2. garda NTFS + gg-ntfsd r3'
  bash $IN/gg-ntfs-guard.sh --instaleaza --local 2>&1 | grep -E 'PASS|FAIL|INFO|NOT_VERIFIED|REZULTAT|montat|fstab'
  { date; echo "fr1 cod $cod"; shasum -a 256 /Library/Filesystems/ggntfs.fs/Contents/Info.plist "/Library/Application Support/GoldenGate/gg-ntfsd" /Library/LaunchDaemons/com.goldengate.ntfsd.plist; } > "$D/chitanta-$(date +%Y%m%d-%H%M%S).txt"
  echo 'GG_C2_12_FS=APLICAT (efect complet după repornire)'
else
  echo '== rollback F-R1'; bash $IN/fr1.sh --rollback 2>&1 | grep -E 'PASS|FAIL|INFO|ROLLBACK'
  echo '== scoaterea gărzii NTFS și a gg-ntfsd'
  launchctl bootout system/com.goldengate.ntfsd 2>/dev/null
  rm -f /Library/LaunchDaemons/com.goldengate.ntfsd.plist "/Library/Application Support/GoldenGate/gg-ntfsd"
  rm -rf /Library/Filesystems/ggntfs.fs && touch /Library/Filesystems
  echo "revert $(date)" > "$D/revert-$(date +%Y%m%d-%H%M%S).txt"
  echo 'GG_C2_12_FS=REVERT (efect complet după repornire)'
fi
RUN
echo "[$(date +%T)] conectare la $T (parola contului din Golden; login-ul poate dura)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || die "nu mă pot conecta la $T"
[[ $v == 26B131 ]] || die "la $T rulează build $v, nu Golden 26B131"
ssh "${O[@]}" "$T" 'rm -rf /tmp/gg-ntfs-guard && mkdir -p /tmp/gg-ntfs-guard' || die 'pregătirea în Golden'
cp "$K/GG-C2-17-EXTRA.sh" "$B/c2extra.sh"; ssh "${O[@]}" "$T" "mkdir -p GG-E0"; scp -q "${O[@]}" "$B"/* "$T:/tmp/gg-ntfs-guard/" || die 'copierea în Golden'
echo "[$(date +%T)] rulează în Golden (urmează parola sudo)"
ssh "${O[@]}" -t "$T" "sudo bash /tmp/gg-ntfs-guard/c2fs.sh $MODE; sudo bash /tmp/gg-ntfs-guard/c2extra.sh $MODE; sudo rm -rf /tmp/gg-ntfs-guard" 2>&1 | tee "$OUT"
st=$(date +%Y%m%d-%H%M%S); scp -q "${O[@]}" "$T:GG-E0/repara-golden.tgz" "$R/repara-golden-$st.tgz" 2>/dev/null && { mkdir -p "$R/repara-golden-$st"; tar xzf "$R/repara-golden-$st.tgz" -C "$R/repara-golden-$st"; echo "dovezi: $R/repara-golden-$st"; }
grep -q 'GG_C2_12_FS=\(APLICAT\|REVERT\)' "$OUT" && grep -q 'GG_C2_17_EXTRA=\(GATA\|REVERT\)' "$OUT" && { echo "raport: $OUT"; echo 'GG_C2_17_REPARA_IMAC=GATA'; } || { echo "raport: $OUT"; echo 'GG_C2_17_REPARA_IMAC=FAIL'; }
