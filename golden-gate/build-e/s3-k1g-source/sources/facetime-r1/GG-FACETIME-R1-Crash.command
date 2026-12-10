#!/bin/bash
# GG-FACETIME-R1-Crash — DOAR CITIRE. Rulează pe iMac; pe MacBook doar citește prin SSH (nu instalează, nu pornește, nu scrie nimic acolo).
# Raportul trimis (23:25) e un HANG de FaceTime, nu crash: FaceTime (prin HAO) așteaptă callservicesd,
# care așteaptă avconferenced („com.apple.videoconference.camera”); avconferenced avea 5 s, iar în cele 40 s dinainte
# ReportCrash a procesat ~6 crash-uri. Scriptul aduce TOATE rapoartele .ips din ultimele 90 min și le rezumă.
#   pas 1 (≤30 s)  lista rapoartelor .ips din ultimele 90 min
#   pas 2 (≤60 s)  copierea lor pe iMac (max 30)
#   pas 3          rezumat: proces, HAO da/nu, excepție, firul căzut (primele 25 cadre)
#   pas 4 (≤150 s) jurnal ±60 s în jurul celui mai nou crash avconferenced/FaceTime/callservicesd
set -u
G="$HOME/Desktop/Golden"; S=$(date +%Y%m%d-%H%M%S); D="$G/GG-FACETIME-R1/rapoarte/FT-$S"; mkdir -p "$D"
TARGET="${1:-<user>@<lan-ip>}"; OUT="$G/GG-FACETIME-R1/rapoarte/FaceTime-Crash-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R1 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: rapoarte .ips din ultimele 90 min"
lim 30 ssh "${SSHO[@]}" "$TARGET" 'export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "VIATA_FT $(date "+%F %T") snapshot $(diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}") libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8)"
find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 2 -type f \( -name "*.ips" -o -name "*.diag" \) -mmin -90 2>/dev/null | xargs ls -t 2>/dev/null | head -30 | sed "s/^/CRASH /"' > "$D/lista.txt" 2>&1
grep -q VIATA_FT "$D/lista.txt" || { echo "STOP: MacBook-ul nu răspunde prin SSH"; cat "$D/lista.txt"; exit 1; }
grep VIATA_FT "$D/lista.txt"; grep '^CRASH ' "$D/lista.txt" | sed 's#.*/#  #'
echo "=== pas 2: copiez rapoartele"
grep '^CRASH ' "$D/lista.txt" | sed 's/^CRASH //' | while IFS= read -r F; do
  b=$(basename "$F"); lim 20 ssh "${SSHO[@]}" "$TARGET" "cat '$F'" > "$D/$b" 2>/dev/null </dev/null; echo "  $b $(wc -c < "$D/$b" | tr -d ' ') B"
done
echo "=== pas 3: rezumat pe raport"
ls -t "$D"/*.ips 2>/dev/null | while IFS= read -r f; do
  echo "--- $(basename "$f")"
  tail -n +2 "$f" | perl -MJSON::PP -e '
   local $/; my $t=<STDIN>; my $j=eval{decode_json($t)}; if(!$j){ print "  (nu e JSON de crash; primele linii:)\n"; exit 3 }
   my $i=$j->{usedImages}||[]; my $hao=grep { ($_->{path}//"")=~m#/usr/lib/hao/|libhao# } @$i;
   my $e=$j->{exception}||{};
   print "  proces: ".($j->{procName}//"?")." pid ".($j->{pid}//"?")." | prin HAO: ".($hao?"DA":"NU")." | lansat ".($j->{procLaunch}//"?")." | crash ".($j->{captureTime}//"?")."\n";
   print "  excepție: ".($e->{type}//"?")." ".($e->{signal}//"")." ".($e->{subtype}//"")." | ".(($j->{termination}||{})->{indicator}//"")."\n";
   if($j->{asi}){ for my $k (keys %{$j->{asi}}){ print "  asi $k: ".join(" | ",@{$j->{asi}{$k}})."\n" } }
   my $ft=$j->{faultingThread}//0; my $fr=$j->{lastExceptionBacktrace}||$j->{threads}[$ft]{frames}||[];
   print "  fir: ".($j->{threads}[$ft]{name}//$j->{threads}[$ft]{queue}//$ft).($j->{lastExceptionBacktrace}?" (lastExceptionBacktrace)":"")."\n";
   my $n=0; for(@$fr){ my $im=$i->[$_->{imageIndex}//-1]||{}; my $p=$im->{name}//$im->{path}//"?"; $p=~s#.*/##;
     printf "    %2d %-30s %s\n",$n,$p,($_->{symbol}//sprintf("+0x%x",$_->{imageOffset}//0)); last if ++$n>=25 }
  ' 2>&1 || head -c 1500 "$f" | sed 's/^/    /'
done
L=$(ls -t "$D"/*.ips 2>/dev/null | grep -i -E '/(avconferenced|FaceTime|callservicesd|VDCAssistant|com\.apple\.cmio|appleh13camerad|imagent)' | head -1)
echo "=== pas 4: jurnal ±60 s în jurul ${L:-(niciun crash cameră/FaceTime)}"
if [ -n "$L" ]; then T=$(head -1 "$L" | grep -o '"timestamp" *: *"[^"]*"' | sed 's/.*: *"//' | cut -c1-19)
  e=$(date -j -f '%Y-%m-%d %H:%M:%S' "$T" +%s 2>/dev/null); s0=$(date -r $((e-60)) '+%F %T'); s1=$(date -r $((e+5)) '+%F %T')
  lim 160 ssh "${SSHO[@]}" "$TARGET" "/usr/bin/log show --start '$s0' --end '$s1' --style compact --predicate 'process IN {\"avconferenced\",\"FaceTime\",\"callservicesd\",\"VDCAssistant\",\"hao\"} OR eventMessage CONTAINS \"hao\" OR eventMessage CONTAINS[c] \"sliceID\" OR eventMessage CONTAINS[c] \"MTLBinaryArchive\"'" 2>/dev/null \
   | grep -a -i -E 'hao|refus|fatal|assert|crash|metal|archive|camera|sandbox|abort|denied|unit' | tail -80 | cut -c1-300
fi
echo "GG_FACETIME_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"
