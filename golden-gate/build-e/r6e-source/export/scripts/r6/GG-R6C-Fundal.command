#!/bin/bash
# GG-R6C-Fundal — diagnostic DOAR CITIRE (08.12 seara): după R6C (46C43500) fundalul lipsește (desktop gri) și
# Configurări → Fundal spune că procesul extensiei de fundal a ieșit. Nimic scris pe MacBook în afara /tmp/ggf-*.
# Strânge: procesele și binarele de fundal (arhitectură: nativ x86_64 sau tradus HAO), rapoartele de crash de la pornire
# (copiate pe iMac), jurnalul proceselor de fundal (GG_E_*, Metal, HAO, ieșiri) și starea comutatoarelor GG.
# Aceeași conexiune SSH ca GG-R6C-Acceptare (o singură parolă pentru amândouă). ~1–3 min.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; TS=$(date +%Y%m%d-%H%M%S)
OUT="$R/rapoarte/Fundal-$TS.txt"; D="$R/rapoarte/Fundal-$TS"; mkdir -p "$D" || exit 1
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-lsslice-%C"
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
read -r -d '' REM <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
B=$(sysctl -n kern.boottime | sed -n 's/^{ sec = \([0-9]*\),.*/\1/p'); BS=$(date -r "$B" '+%Y-%m-%d %H:%M:%S')
echo "pornit: $BS; snapshot: $(diskutil info / | awk -F': *' '/Snapshot UUID/{print $2; exit}'); acum: $(date '+%F %T')"
echo "--- procese cu „wallpaper” în nume (acum)"
ps -axo pid=,ppid=,etime=,command= | grep -i wallpaper | grep -v -E 'grep|ggf-' | cut -c1-220
echo "--- binarele de fundal (arhitecturi; x86_64 = nativ, doar arm64 = tradus de HAO)"
for x in /System/Library/CoreServices/WallpaperAgent.app /System/Library/ExtensionKit/Extensions/*allpaper*.appex /System/Library/PrivateFrameworks/*allpaper*.framework/XPCServices/*.xpc /System/Library/PrivateFrameworks/*allpaper*.framework/Versions/A/XPCServices/*.xpc; do
  [ -e "$x" ] || continue; m=$(ls "$x"/Contents/MacOS/ 2>/dev/null | head -1); echo "  $x → ${m:-?} [$(lipo -archs "$x/Contents/MacOS/$m" 2>/dev/null)]"; done
echo "--- rapoarte de crash de la pornire (toate procesele, numărate)"
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do find "$d" -maxdepth 1 -type f -newermt "$BS" 2>/dev/null; done | sort > /tmp/ggf-ips.txt
sed 's|.*/||; s/-[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}-[0-9]\{6\}.*//' /tmp/ggf-ips.txt | sort | uniq -c | sort -rn | head -25
grep -i -E 'wallpaper|WindowServer|Dock|loginwindow|SecurityAgent' /tmp/ggf-ips.txt | tail -8 > /tmp/ggf-copy.txt
echo "--- rapoarte relevante (copiate pe iMac): $(wc -l < /tmp/ggf-copy.txt | tr -d ' ')"
while read -r f; do echo "  $f"
  perl -0777 -ne 'my @p=split /\n/,$_,2; print "    proces: $1\n" if $p[1]=~/"procName"\s*:\s*"([^"]+)"/; print "    exceptie: $1\n" if $p[1]=~/"exception"\s*:\s*\{([^}]*)\}/; print "    terminare: $1\n" if $p[1]=~/"termination"\s*:\s*\{([^}]{0,300})/; print "    asl: $1\n" if $p[1]=~/"asi"\s*:\s*\{([^}]{0,400})/; if($p[1]=~/"faultingThread"\s*:\s*(\d+)/){my $ft=$1; print "    firul căzut: $ft\n"}' "$f" 2>/dev/null
done < /tmp/ggf-copy.txt
echo "--- jurnal: procesele de fundal de la pornire (erori, ieșiri, GG_E_*, Metal, HAO; max 150 s)"
lim 150 log show --start "$BS" --style compact --predicate '(process CONTAINS[c] "allpaper" OR eventMessage CONTAINS[c] "allpaper") AND (messageType == error OR messageType == fault OR eventMessage CONTAINS "GG_E_" OR eventMessage CONTAINS "Compiler failed" OR eventMessage CONTAINS "precondition" OR eventMessage CONTAINS[c] "exited" OR eventMessage CONTAINS[c] "crash" OR eventMessage CONTAINS[c] "hao" OR eventMessage CONTAINS[c] "terminat" OR eventMessage CONTAINS[c] "invalid")' 2>/dev/null > /tmp/ggf-log.txt
echo "  linii: $(wc -l < /tmp/ggf-log.txt | tr -d ' ')"
echo "  pe proces:"; sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +([^[]+)\[.*/\1/' /tmp/ggf-log.txt | sort | uniq -c | sort -rn | head -10 | sed 's/^/    /'
echo "  GG_E_* în procesele de fundal:"; grep -a -o 'GG_E_[A-Z0-9_]* [A-Z]*[^ ]* *[^ ]*' /tmp/ggf-log.txt | sort | uniq -c | sort -rn | head -15 | sed 's/^/    /'
echo "  primele 25 de linii:"; head -25 /tmp/ggf-log.txt | cut -c1-260 | sed 's/^/    /'
echo "  ultimele 40 de linii:"; tail -40 /tmp/ggf-log.txt | cut -c1-260 | sed 's/^/    /'
echo "--- refuzuri HAO de la pornire (toate procesele)"
lim 90 log show --start "$BS" --style compact --predicate 'subsystem == "com.hao"' 2>/dev/null | grep -i -E 'refus|wallpaper' | tail -15 | cut -c1-240 | sed 's/^/    /'
echo "--- comutatoare GG pe Data"
ls -la /var/db/GoldenGate/ 2>/dev/null | sed 's/^/    /'
echo "--- stocul fundalului"
ls -la "$HOME/Library/Application Support/com.apple.wallpaper/Store/" 2>/dev/null | sed 's/^/    /'
echo GGF_REMOTE_END
EOF
{
echo "GG_R6C_FUNDAL start $(date '+%F %T') · țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
printf '%s\n' "$REM" | "${SSH[@]}" 'bash -s' 2>&1
"${SSH[@]}" 'test -s /tmp/ggf-copy.txt && tr "\n" "\0" < /tmp/ggf-copy.txt | xargs -0 tar czf - 2>/dev/null' | tar xzf - -C "$D" 2>/dev/null
"${SSH[@]}" 'cat /tmp/ggf-log.txt 2>/dev/null' > "$D/jurnal-fundal.txt" 2>/dev/null
"${SSH[@]}" 'rm -f /tmp/ggf-ips.txt /tmp/ggf-copy.txt /tmp/ggf-log.txt' 2>/dev/null
echo "copiat pe iMac: $(find "$D" -type f | wc -l | tr -d ' ') fișiere în $D"
echo "GG_R6C_FUNDAL_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo "Raport: $OUT"
