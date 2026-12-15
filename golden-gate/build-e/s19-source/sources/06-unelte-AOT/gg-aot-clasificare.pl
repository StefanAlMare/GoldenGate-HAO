#!/usr/bin/perl
# gg-aot-clasificare r3 (15.12.2026, GG-S18; r2 14.12 GG-S16): clasifică rezultatul `hao --aot --check --cache DIR` pentru setul implicit de programe.
# Folosire: perl gg-aot-clasificare.pl CHECK.log MOTIVE.log DIR
#   CHECK.log  = ieșirea lui `hao --aot --check --cache DIR` (fără FILE: câte o linie „[i/n] cale: stare” pentru fiecare program listat);
#   MOTIVE.log = ieșirea lui `hao --aot --check --cache DIR CALE` pentru fiecare program „stale” (HAO spune motivul respingerii);
#   DIR        = dosarul de cache-uri verificat.
# DE CE: HAO dă numele cache-ului după LC_UUID-ul feliei arm64 (DIR/<uuid>.aot) și îl leagă de cdhash-ul programului. Două programe cu același
#   LC_UUID și semnături diferite (ex. VoiceOver Utility și copia lui VoiceOverUtilityCacheBuilder) au un singur fișier: cel scris ultimul îl
#   păstrează, celălalt apare „stale”. Asta e o COLIZIUNE DE NUME, cunoscută și urmărită (GG-HAO-AOT-NAME-CDHASH), nu un cache greșit.
# REGULA (strictă, pentru tot setul, nu pentru un program anume): un program „stale” e COLIZIUNE numai dacă TOATE sunt adevărate:
#   1. LC_UUID-ul lui (felia aleasă exact ca hao_macho_choose_slice: arm64e simplu > arm64e.* > arm64) e citit fără eroare;
#   2. HAO însuși spune de ce l-a respins, pe fișierul DIR/<același uuid>.aot din dosarul dat (deci --cache a fost onorat), și motivul e
#      unul dintre cele care compară IMAGINEA programului cu cea din care s-a tradus cache-ul (aot_policy.c, hao_aot_check, după ce formatul,
#      UUID-ul, generația și profilul CPU s-au potrivit): „guest vmsize X, cache says Y” (X ≠ Y), „guest load commands differ”,
#      „translated from an unsigned/a code-signed guest; this image is …”, „guest code differs: … A …, … C …” (A ≠ C);
#   3. alt program din listă, cu ACELAȘI LC_UUID, e „valid” pe același fișier (deci fișierul e un cache L11 complet verificat — inclusiv
#      sumele de control și blocurile — al celuilalt program).
#   Orice alt motiv (generație, CPU, format, UUID, fișier stricat) sau lipsa partenerului valabil = STALE_REAL. Orice „missing” sau
#   „not checkable” rămâne problemă (îl numără apelantul din REZUMAT).
# r2 (14.12 16:08): r1 accepta doar „guest code differs”; HAO verifică însă comenzile de încărcare (guest_id) ÎNAINTEA cdhash-ului, iar
#   VoiceOver Utility e respins cu „guest load commands differ” (GG-S16-Pregatire r2, 16:08). Regula cuprinde acum toate motivele de identitate a imaginii.
# r3 (15.12, libhao L13, GG-HAO-AOT-NAME-GUESTID): un program care are LC_UUID-ul altui program, cu alte comenzi de încărcare, primește
#   DIR/<uuid>-<guest_id>.aot (16 cifre hex). Regula de mai sus se aplică la fel pe oricare din cele două nume (motivul HAO numește fișierul);
#   cu L13 o coliziune nu mai e de așteptat după generare, iar apelantul (S18) cere coliziuni=0. Pentru fiecare fișier <uuid>-<guest_id>.aot:
#   antetul (octeții 16–31 și 56–63) trebuie să numească același UUID și același guest_id, altfel NUME_GRESIT (numărat în REZUMAT).
#   REZUMAT are în plus nume_guest= (câte fișiere <uuid>-<guest_id>.aot) și nume_gresite=.
# VERIFICAREA PARSERULUI: pentru fiecare program „valid”, în DIR trebuie să existe <uuid>.aot sau un <uuid>-<guest_id>.aot cu același UUID în
#   antet (octeții 16–31); altfel EROARE_PARSER. Fișierele din DIR care nu sunt cache-ul niciunui program listat apar ca ORFAN.
# Nu scrie nimic. Ieșire: linii GRUP / COLIZIUNE / STALE_REAL / EROARE_PARSER / ORFAN, apoi o linie REZUMAT.
use strict; use warnings;
my ($log, $mot, $dir) = @ARGV;
die "folosire: gg-aot-clasificare.pl CHECK.log MOTIVE.log DIR\n" unless defined $dir && -f $log && -f $mot && -d $dir;

sub rd { my ($h, $off, $len) = @_; return undef unless seek($h, $off, 0); my $b = ''; my $n = read($h, $b, $len);
  return (defined $n && $n == $len) ? $b : undef; }

# LC_UUID-ul feliei pe care o alege HAO (macho.c, hao_macho_choose_slice); întoarce (uuid, '') sau (undef, motiv)
sub uuid_of {
  my ($p) = @_; my $h; open($h, '<', $p) or return (undef, "nu pot citi fișierul"); binmode $h;
  my $fs = -s $h; my $m = rd($h, 0, 4); return (undef, "fișier prea scurt") unless defined $m;
  my ($off, $size) = (0, $fs); my $mbe = unpack('N', $m); my $mle = unpack('V', $m);
  if ($mle == 0xfeedfacf) {
    my $hd = rd($h, 0, 32); return (undef, "antet Mach-O scurt") unless defined $hd;
    return (undef, "fără felie arm64/arm64e") unless unpack('V', substr($hd, 4, 4)) == 0x0100000c;
  } elsif ($mbe == 0xcafebabe || $mbe == 0xcafebabf) {
    my $is64 = $mbe == 0xcafebabf; my $nb = rd($h, 4, 4); return (undef, "antet fat scurt") unless defined $nb;
    my $n = unpack('N', $nb); return (undef, "antet fat: $n arhitecturi") if $n == 0 || $n > 64;
    my $esz = $is64 ? 32 : 20; my $best = -1;
    for my $k (0 .. $n - 1) {
      my $a = rd($h, 8 + $k * $esz, $esz); return (undef, "intrare fat scurtă") unless defined $a;
      my ($cpu, $s, $o, $z) = $is64 ? unpack('N N Q> Q>', $a) : unpack('N N N N', $a);
      next unless $cpu == 0x0100000c;
      my $base = $s & 0x00ffffff; my $caps = $s & 0xff000000;
      my $rank = $base == 2 ? (($caps == 0x80000000 || $caps == 0) ? 3 : 2) : 1;
      if ($rank > $best) { $best = $rank; ($off, $size) = ($o, $z); }
    }
    return (undef, "fără felie arm64/arm64e") if $best < 0;
    return (undef, "felia arm64 iese din fișier") if $off < 8 || $off > $fs || $size > $fs - $off;
  } else { return (undef, "nu e Mach-O pe 64 de biți sau fat"); }
  my $mh = rd($h, $off, 32); return (undef, "antetul feliei e scurt") unless defined $mh;
  my ($mg, $cpu, $sub, $ft, $nc, $sc) = unpack('V V V V V V', $mh);
  return (undef, "felia nu e Mach-O arm64") unless $mg == 0xfeedfacf && $cpu == 0x0100000c;
  return (undef, "comenzile de încărcare ies din felie") if $sc > $size - 32;
  my $cmds = rd($h, $off + 32, $sc); return (undef, "comenzile de încărcare sunt scurte") unless defined $cmds;
  my $q = 0;
  for (1 .. $nc) {
    return (undef, "comenzi de încărcare trunchiate") if $q + 8 > length $cmds;
    my ($c, $cs) = unpack('V V', substr($cmds, $q, 8));
    return (undef, "cmdsize invalid") if $cs < 8 || $q + $cs > length $cmds;
    return (lc(unpack('H32', substr($cmds, $q + 8, 16))), '') if $c == 0x1b && $cs >= 24;
    $q += $cs;
  }
  return (undef, "fără LC_UUID");
}

sub hdr_uuid { my ($f) = @_; my $h; open($h, '<', $f) or return undef; binmode $h; my $b = rd($h, 0, 48); return defined $b ? lc(unpack('H32', substr($b, 16, 16))) : undef; }
sub hdr_gid { my ($f) = @_; my $h; open($h, '<', $f) or return undef; binmode $h; my $b = rd($h, 56, 8); return defined $b ? lc(unpack('H16', reverse $b)) : undef; }
# r3: fișierele de cache din DIR, grupate pe UUID: { uuid => [nume, ...] } (<uuid>.aot primul)
my %files;
{ opendir(my $D0, $dir) or die "nu pot citi $dir\n";
  for my $f (sort readdir $D0) { push @{$files{$1}}, $f if $f =~ /^([0-9a-f]{32})(?:-[0-9a-f]{16})?\.aot$/; }
  closedir $D0; }

# 1. lista programelor și starea fiecăruia, din CHECK.log
my (@prog, %seen, $n_decl, $sumline);
open(my $L, '<', $log) or die "nu pot citi $log\n";
while (my $l = <$L>) { chomp $l;
  if ($l =~ /^hao-aot: \[(\d+)\/(\d+)\] (.+): (valid|missing|stale|not checkable)$/) { push @prog, [$1, $3, $4]; $seen{$1}++; $n_decl = $2; }
  elsif ($l =~ /^hao-aot: \[(\d+)\/(\d+)\] (.+): native \(no arm64 slice\), nothing to cache$/) { push @prog, [$1, $3, 'native']; $seen{$1}++; $n_decl = $2; }
  elsif ($l =~ /^hao-aot: (\d+) valid, (\d+) missing, (\d+) stale, (\d+) not checkable, (\d+) listed but not present, (\d+) native$/) { $sumline = [$1, $2, $3, $4, $5, $6]; }
}
close $L;
my $err = 0; my @out;
unless (defined $n_decl && defined $sumline) { print "EROARE_PARSER $log: nu are lista [i/n] sau linia de rezumat a lui hao\n"; $err++; $n_decl //= 0; $sumline //= [0, 0, 0, 0, 0, 0]; }
for my $i (1 .. $n_decl) { next if ($seen{$i} // 0) == 1; print "EROARE_PARSER $log: indicele $i apare de ", ($seen{$i} // 0), " ori\n"; $err++; }
my %cnt = (valid => 0, missing => 0, stale => 0, 'not checkable' => 0, native => 0);
$cnt{$_->[2]}++ for @prog;
my @sum = ($cnt{valid}, $cnt{missing}, $cnt{stale}, $cnt{'not checkable'}, $cnt{native});
my @hs = @{$sumline}[0, 1, 2, 3, 5];
if ("@sum" ne "@hs") { print "EROARE_PARSER $log: liniile dau @sum (valid missing stale neverificabile native), rezumatul hao @hs\n"; $err++; }

# 2. motivele HAO pentru programele „stale”
my %why;
open(my $M, '<', $mot) or die "nu pot citi $mot\n";
while (my $l = <$M>) { chomp $l; $why{$1} = $2 if $l =~ /^hao-aot: (.+): stale \((.*)\)$/; }
close $M;

# 3. UUID-ul fiecărui program și grupurile pe nume de cache
my (%grp, %uu);
for my $p (@prog) { my ($i, $path, $st) = @$p; next if $st eq 'native';
  my ($u, $w) = uuid_of($path);
  if (!defined $u) { if ($st eq 'valid' || $st eq 'stale') { print "EROARE_PARSER $path: $w\n"; $err++; } next; }
  $uu{$path} = $u; push @{$grp{$u}}, $p;
  if ($st eq 'valid') { my @c = @{$files{$u} // []}; my @ok = grep { (hdr_uuid("$dir/$_") // '') eq $u } @c;
    if (!@c) { print "EROARE_PARSER $path: valid după hao, dar niciun $u.aot sau $u-<guest_id>.aot în dosar (UUID citit greșit?)\n"; $err++; }
    elsif (!@ok) { print "EROARE_PARSER $path: ", join(', ', @c), " nu au în antet UUID-ul $u\n"; $err++; } } }
my $ng = 0;
for my $u (sort keys %grp) { my @g = @{$grp{$u}}; next if @g < 2; $ng++;
  print "GRUP $u ", scalar(@g), " programe: ", join(' | ', map { "$_->[2] $_->[1]" } @g), "\n"; }

# 4. clasificarea fiecărui „stale”
my ($nc, $nr) = (0, 0);
for my $p (@prog) { my ($i, $path, $st) = @$p; next unless $st eq 'stale';
  my $u = $uu{$path}; my $w = $why{$path};
  if (!defined $u) { print "STALE_REAL $path (UUID necitit)\n"; $nr++; next; }
  if (!defined $w) { print "STALE_REAL $path (lipsește motivul HAO din MOTIVE.log)\n"; $nr++; next; }
  my @val = grep { $_->[2] eq 'valid' && $_->[1] ne $path } @{$grp{$u}};
  my $id = ''; my $fn = "$u.aot";
  if ($w =~ /^\Q$dir\E\/(\Q$u\E(?:-[0-9a-f]{16})?\.aot): (.*)$/) { my $r = $2; $fn = $1;
    if ($r =~ /^guest vmsize (0x[0-9a-f]+), cache says (0x[0-9a-f]+)$/) { $id = "vmsize diferit" if $1 ne $2; }
    elsif ($r eq 'guest load commands differ') { $id = 'comenzi de încărcare diferite'; }
    elsif ($r eq 'translated from an unsigned guest; this image is code signed' || $r eq 'translated from a code-signed guest; this image is not signed') { $id = 'semnat/nesemnat diferit'; }
    elsif ($r =~ /^guest code differs: this image's cdhash is ([0-9a-f]{40}) \(hash type (\d+)\), the cache was translated from ([0-9a-f]{40}) \(hash type (\d+)\)$/) {
      $id = 'cdhash ' . substr($1, 0, 12) . ' față de ' . substr($3, 0, 12) if "$1 $2" ne "$3 $4"; }
    elsif ($r =~ /^guest code differs: this image's code hash is ([0-9a-f]{16})\.\.\., the cache was translated from ([0-9a-f]{16})\.\.\.$/) {
      $id = 'hash de cod ' . substr($1, 0, 12) . ' față de ' . substr($2, 0, 12) if $1 ne $2; } }
  if ($id ne '' && @val) {
    print "COLIZIUNE $u $path (fișierul $fn e cache-ul valid al lui $val[0][1]; HAO: $id)\n"; $nc++;
  } else { print "STALE_REAL $path ($w", (@val ? '' : '; niciun alt program valid cu același UUID'), ")\n"; $nr++; }
}

# 5. fișiere din dosar care nu sunt cache-ul niciunui program listat
my $no = 0; my $nf = 0; my $ngd = 0; my $nbad = 0;
for my $u (sort keys %files) { for my $f (@{$files{$u}}) { $nf++;
    if ($f =~ /^[0-9a-f]{32}-([0-9a-f]{16})\.aot$/) { my $g = $1; $ngd++; my $hu = hdr_uuid("$dir/$f") // '?'; my $hg = hdr_gid("$dir/$f") // '?';
      if ($hu ne $u || $hg ne $g) { print "NUME_GRESIT $f (antetul numește UUID $hu, guest_id $hg)\n"; $nbad++; } }
    next if $grp{$u}; print "ORFAN $f\n"; $no++; } }
printf "REZUMAT programe=%d valid=%d stale=%d missing=%d neverificabile=%d native=%d coliziuni=%d stale_reale=%d erori_parser=%d grupuri=%d fisiere=%d orfane=%d uuid_distincte=%d absente_din_lista=%d nume_guest=%d nume_gresite=%d\n",
  $n_decl, $cnt{valid}, $cnt{stale}, $cnt{missing}, $cnt{'not checkable'}, $cnt{native}, $nc, $nr, $err, $ng, $nf, $no, scalar(keys %grp), $sumline->[4], $ngd, $nbad;
