#!/bin/bash
# GG-cache-pregatire r1 - ca root, pe Golden pornit. Face cache-urile HAO cu HAO-ul instalat, intr-un dosar pe Data. NU schimba sistemul.
#   Pentru fiecare program: cache-ul obisnuit (.aot) si cel mapat (.aot9, semnat ad hoc, cu amprenta .aot9.sha256), din care codul ruleaza direct
#   din fisier, fara copie in memoria procesului. Asa au fost facute pe MacBook (GG-ISS-053, GG-ISS-073).
# Se leaga de HAO-ul instalat dupa rol: programul hao din LaunchDaemon-ul hao.aot, generatia din LC_UUID-ul libhao. Daca nu se potriveste, spune si se opreste.
# Reluabil: ce e gata nu se mai face o data.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
ST=/private/var/db/gg-hao-cache; D="$ST/aot"; L=/usr/lib/hao/libhao.dylib; DV=/private/var/db/hao; AICI="$(cd "$(dirname "$0")" && pwd)"
zi() { echo "[$(date +%T)] $*"; }
stop() { zi "OPRIT: $*"; echo "GG_CACHE_PREGATIT=FAIL"; exit 1; }
[ "$(id -u)" = 0 ] || stop "trebuie root"
H=$(plutil -extract ProgramArguments.0 raw /System/Library/LaunchDaemons/hao.aot.plist 2>/dev/null); [ -x "${H:-/nu}" ] || stop "nu gasesc programul hao al pornirii automate"
grep -aq -- '--mapped-input' "$L" && grep -aq 'HAOMAP9' "$L" || stop "HAO-ul instalat nu stie cache-uri mapate; piesa asta nu i se potriveste"
GEN=$(perl -e 'open(F,"<",$ARGV[0])or exit 1;binmode F;local $/;$d=<F>;$o=0;$o=unpack("N",substr($d,16,4)) if substr($d,0,4) eq "\xca\xfe\xba\xbe";$n=unpack("V",substr($d,$o+16,4));$p=$o+32;for(1..$n){($c,$s)=unpack("V2",substr($d,$p,8));last if !$s;if($c==0x1b){print unpack("H32",substr($d,$p+8,16));last}$p+=$s}' "$L")
[ "${#GEN}" = 32 ] || stop "nu pot citi generatia libhao"
if [ -d "$ST" ] && [ "$(cat "$ST/generatie.txt" 2>/dev/null)" != "$GEN" ]; then rm -rf /private/var/db/gg-hao-cache || stop "nu pot sterge pregatirea veche"; fi
mkdir -p "$D" "$ST/gata" "$ST/jurnal" && printf '%s\n' "$GEN" > "$ST/generatie.txt" && chown -R 0:0 "$ST" && chmod 755 "$ST" "$D" || stop "nu pot face $ST"
kd=$(du -sk "$DV" 2>/dev/null | awk '{print $1}'); ka=$(du -sk "$ST" | awk '{print $1}'); fr=$(df -k "$ST" | awk 'END{print $4}')
# doua copii (Data, apoi sistem) x 2,6 (raportul masurat pe MacBook intre setul intreg si .aot), plus 8 GB liberi la urma
nev=$(( ${kd:-0} > 1000000 ? kd*52/10 : 21000000 )); nev=$(( nev - ka + 8388608 ))
zi "    spatiu liber $((fr/1048576)) GB, trebuie $((nev/1048576)) GB"; [ "$fr" -ge "$nev" ] || stop "prea putin spatiu liber"
zi "1/3 cache-urile obisnuite"
# antetul unui cache (hao/aot.h): la 16 LC_UUID-ul programului, la 32 LC_UUID-ul libhao care l-a facut
# din cele facute deja la prima pornire se iau numai cele ale HAO-ului instalat acum
[ ! -d "$DV" ] || ( cd "$DV" && perl -e 'my $g=shift; for (glob "*.aot") { next unless /^[0-9a-f]{32}(-[0-9a-f]{16})?\.aot$/ && -f $_ && !-l $_; open(my $h,"<",$_) or next; binmode $h; my $b; read($h,$b,48)==48 && unpack("H32",substr($b,32,16)) eq $g and print "$_\n" }' "$GEN" ) | while IFS= read -r b; do
  [ -e "$D/$b" ] || { cp "$DV/$b" "$D/.$b.tmp" </dev/null && mv -f "$D/.$b.tmp" "$D/$b"; }; done
chown 0:0 "$D"/*.aot 2>/dev/null; chmod 644 "$D"/*.aot 2>/dev/null
nice -n 10 "$H" --aot --cache "$D" > "$ST/jurnal/gen.txt" 2>&1 </dev/null; rc=$?; zi "    $(grep -a 'programs cached' "$ST/jurnal/gen.txt" | tail -1)"
[ $rc = 0 ] || { grep -aiE 'fail|error|cannot|no cache' "$ST/jurnal/gen.txt" | head -5; zi "    generarea a dat cod $rc; programele de mai sus raman traduse la rulare"; }
"$H" --aot --check --cache "$D" > "$ST/jurnal/chk.txt" 2>&1 </dev/null; zi "    $(grep -a ' valid, ' "$ST/jurnal/chk.txt" | tail -1)"
grep -a ': valid$' "$ST/jurnal/chk.txt" | sed 's/^hao-aot: \[[0-9]*\/[0-9]*\] //; s/: valid$//' > "$ST/lista.txt"; NL=$(grep -c . "$ST/lista.txt"); [ "$NL" -gt 100 ] || stop "numai $NL programe cu cache valabil"
NN=$(grep -a ' valid, ' "$ST/jurnal/chk.txt" | tail -1 | sed -n 's/.*, \([0-9]*\) missing, \([0-9]*\) stale.*/\1 \2/p'); [ "$NN" = "0 0" ] || zi "    lipsa si invechite: ${NN:-necitit} (programele acelea raman traduse la rulare)"
zi "2/3 cache-urile mapate pentru $NL programe, cate 4 deodata"
tr '\n' '\0' < "$ST/lista.txt" | nice -n 10 xargs -0 -P 4 -n 1 /bin/bash "$AICI/GG-cache-unul.sh" "$H" "$ST" > "$ST/jurnal/gen9.txt" 2>&1 & k=$!; m=0
while kill -0 $k 2>/dev/null; do sleep 5; m=$((m+1)); [ $((m%24)) != 0 ] || zi "    $(ls "$ST/gata" | grep -c .) din $NL"; done; wait $k
NR=$(grep -ac '^REFUZAT ' "$ST/jurnal/gen9.txt"); [ "$NR" = 0 ] || { zi "    $NR programe fara cache mapat (raman cu cel obisnuit):"; grep -a '^REFUZAT ' "$ST/jurnal/gen9.txt" | head -5 | cut -c1-220; }
grep -a '^RAU ' "$ST/jurnal/gen9.txt" | head -5
zi "3/3 verific tot setul"
find "$D" -maxdepth 1 \( -name '.*.tmp' -o -name '.guest.*' -o -name '*.unsigned' \) -type f -delete
( cd "$D" && perl -MDigest::SHA -e 'my ($g)=shift; my %s; my $bad=0; opendir(my $dh,".") or die; for my $f (sort grep { !/^\.\.?$/ } readdir $dh) {
  if ($f !~ /^[0-9a-f]{32}(-[0-9a-f]{16})?\.(aot|aot9|aot9\.sha256)$/) { print STDERR "nume strain $f\n"; $bad++; next }
  open(my $h,"<",$f) or die "nu pot citi $f\n"; binmode $h; my $d=Digest::SHA->new(256); $d->addfile($h); my $x=$d->hexdigest; my $n=-s $f; $s{$f}=$x; my $b;
  if ($f =~ /\.aot$/) { seek($h,0,0); read($h,$b,144)==144 && unpack("H32",substr($b,32,16)) eq $g && unpack("H32",substr($b,16,16)) eq substr($f,0,32) or do { print STDERR "antet nepotrivit $f\n"; $bad++ } }
  elsif ($f =~ /\.aot9$/) { seek($h,0,0); my $l; read($h,$b,584)==584 && substr($b,512,8) eq "HAOMAP9\0" && seek($h,unpack("Q<",substr($b,552,8)),0) && read($h,$l,144)==144 && unpack("H32",substr($l,32,16)) eq $g && unpack("H32",substr($l,16,16)) eq substr($f,0,32)
      or do { print STDERR "antet mapat nepotrivit $f\n"; $bad++ } }
  print "$x  $n  $f\n"; close $h }
  for my $f (grep { /\.aot9$/ } keys %s) { my $p=""; if (open(my $h,"<","$f.sha256")) { binmode $h; local $/; $p=<$h> } unpack("H*",$p) eq $s{$f} && $s{substr($f,0,-1)} or do { print STDERR "fara amprenta sau pereche $f\n"; $bad++ } }
  for my $f (grep { /\.sha256$/ } keys %s) { $s{substr($f,0,-7)} or do { print STDERR "amprenta singura $f\n"; $bad++ } } exit($bad?1:0)' "$GEN" ) > "$ST/manifest.txt" 2> "$ST/jurnal/verif.txt" || { head -8 "$ST/jurnal/verif.txt"; stop "setul nu e in regula"; }
NA=$(grep -c '\.aot$' "$ST/manifest.txt"); N9=$(grep -c '\.aot9$' "$ST/manifest.txt")
[ "$N9" -gt 0 ] && [ $((N9*10)) -ge $((NA*9)) ] || stop "numai $N9 cache-uri mapate din $NA"
f=$(grep -m1 '/findmylocateagent$' "$ST/lista.txt"); if [ -n "$f" ] && c=$(printf '%s' "$f" | shasum | cut -c1-40) && [ -s "$ST/gata/$c" ]; then zi "    agentul Find My are cache mapat: $(cat "$ST/gata/$c")"; else zi "    ATENTIE: agentul Find My nu are cache mapat; reparatia lui nu va avea efect"; fi
zi "    $NA obisnuite, $N9 mapate, $(awk '{s+=$2} END{printf "%.1f GB", s/1073741824}' "$ST/manifest.txt")"; echo "GG_CACHE_PREGATIT=PASS"
