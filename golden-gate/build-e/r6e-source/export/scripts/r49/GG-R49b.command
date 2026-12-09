#!/bin/bash
# [MBP91] GG-R49b — DOAR CITIRE pe MacBook (~30–60 s). Nu instalează, nu scrie nimic pe MacBook.
#  1) crash-urile MenuBarAgent / ControlCenter / Dock din ultimele 7 zile: data, excepția și primele cadre ale firului căzut
#  2) jurnalul com.hao din fereastra căderii Preview cu USDZ (21:23:00–21:23:30): ce funcție nativă a fost refuzată
set -u
D="$HOME/Desktop/Golden/GG-MBP91-R49"; mkdir -p "$D/rapoarte"; OUT="$D/rapoarte/Raport-R49b-$(date +%Y%m%d-%H%M%S).txt"
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "VIATA_R49b $(date '+%F %T')"
cat > /tmp/gg-r49b.pl <<'P'
use JSON::PP; local $/; for my $f (@ARGV) { open my $h,'<',$f or next; my $t=<$h>; close $h;
 my ($hd,$b)=split /\n/,$t,2; my $d=eval{(JSON::PP->new->decode_prefix($b))[0]} or do { print "  $f: nu e JSON\n"; next };
 my $im=$d->{usedImages}||[]; my $ft=$d->{faultingThread}//0; my $th=$d->{threads}[$ft]||{};
 my $e=$d->{exception}||{}; my $asi=$d->{asi}? encode_json($d->{asi}) : '';
 (my $n=$f)=~s#.*/##; printf "  %s | %s %s %s\n", $n, $e->{type}//'?', $e->{signal}//'', substr($asi,0,140);
 my ($k,$hh)=(0,''); for my $fr (@{$th->{frames}||[]}) { last if $k>=10; my $i=$im->[$fr->{imageIndex}]||{};
  if(($i->{name}//'') eq 'libhao.dylib'){ my $s=$fr->{symbol}//''; next if $hh=~/\Q$s\E/; $hh.=" $s"; } $k++;
  printf "      %-28s %s\n", substr($i->{name}//'?',0,28), substr(($fr->{symbol}//sprintf('+0x%x',$fr->{imageOffset}//0)),0,110); } }
P
echo "=== 1. crash-uri 7 zile"
for p in MenuBarAgent ControlCenter Dock; do
  L=$(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name "$p-*.ips" -mtime -7 2>/dev/null | sort)
  echo "--- $p: $(printf '%s\n' "$L" | grep -c .) rapoarte"
  # toate datele, apoi detaliile pentru ultimele 4
  printf '%s\n' "$L" | sed 's#.*/##' | sed -E 's/^[^-]+-//; s/\.ips$//' | tr '\n' ' ' | fold -w 160 | sed 's/^/  date: /'
  printf '%s\n' "$L" | tail -4 | xargs perl /tmp/gg-r49b.pl 2>/dev/null
done
echo "=== 2. com.hao la căderea Preview (21:23:00–21:23:30)"
log show --start "2026-12-08 21:22:55" --end "2026-12-08 21:23:30" --style compact --info --predicate 'subsystem == "com.hao" OR (process == "Preview" AND (eventMessage CONTAINS[c] "hao" OR eventMessage CONTAINS[c] "refus"))' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | cut -c1-400 | head -40
echo "=== 3. Preview și CoreUSDEdit"
for f in /System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit /System/Library/PrivateFrameworks/CoreUSDEdit.framework/CoreUSDEdit; do [ -e "$f" ] && { echo "  $f: $(lipo -archs "$f" 2>&1)"; break; }; done
otool -arch arm64e -L /System/Applications/Preview.app/Contents/MacOS/Preview 2>/dev/null | grep -i -E 'usd|model|reality|scenekit' | sed 's/^/  Preview leagă: /'
rm -f /tmp/gg-r49b.pl; echo GG_R49b_END
EOF
{
echo "GG_R49b start $(date '+%F %T')"
. "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }
echo "(dacă cere parola MacBook-ului, scrie-o o dată)"
printf '%s' "$REMOTE" | ssh -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" "$GG_MB_TINTA" 'bash -s' 2>&1 | while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"
