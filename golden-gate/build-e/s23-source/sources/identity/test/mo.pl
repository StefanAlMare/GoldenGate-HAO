# mo.pl FIȘIER i|l|e|u — Mach-O x86_64 subțire, doar citire, fără instrumentele Apple: i = intrările din secțiunile __interpose (16 B fiecare),
#   l = bibliotecile încărcate (LC_LOAD*, LC_REEXPORT), e = simbolurile externe definite (ca nm -gU), u = simbolurile externe nedefinite (ca nm -u)
use strict; my ($fn, $what) = @ARGV;
open my $f, '<', $fn or die "nu pot citi $fn\n"; binmode $f; local $/; my $b = <$f>; close $f;
my ($magic, $ct, $cs, $ft, $ncmds) = unpack('V5', $b);
die "nu e Mach-O x86_64 subțire\n" unless $magic == 0xfeedfacf && $ct == 0x01000007;
my ($o, $isz, @libs, @sym) = (32, 0);
for (1 .. $ncmds) {
  my ($cmd, $cl) = unpack('V2', substr($b, $o, 8)); die "comandă de încărcare invalidă\n" if $cl < 8;
  if ($cmd == 0x19) {
    my $ns = unpack('V', substr($b, $o + 64, 4));
    for my $k (0 .. $ns - 1) { my $so = $o + 72 + 80 * $k; my $sect = unpack('Z16', substr($b, $so, 16)); my ($lo, $hi) = unpack('V2', substr($b, $so + 40, 8)); $isz += $lo + $hi * 4294967296 if $sect eq '__interpose'; }
  } elsif ($cmd == 0xc || $cmd == 0x80000018 || $cmd == 0x8000001f || $cmd == 0x20 || $cmd == 0x80000023) {
    my $no = unpack('V', substr($b, $o + 8, 4)); push @libs, unpack('Z*', substr($b, $o + $no, $cl - $no));
  } elsif ($cmd == 0x2) {
    my ($symoff, $nsyms, $stroff, $strsize) = unpack('V4', substr($b, $o + 8, 16));
    for my $k (0 .. $nsyms - 1) {
      my ($strx, $type) = unpack('VC', substr($b, $symoff + 16 * $k, 5));
      next if $type & 0xe0 or !($type & 1);               # simboluri de depanare (N_STAB) sau locale
      my $name = unpack('Z*', substr($b, $stroff + $strx, $strsize - $strx));
      push @sym, "e $name" if ($type & 0x0e) == 0x0e;    # N_SECT
      push @sym, "u $name" if ($type & 0x0e) == 0;       # N_UNDF
    }
  }
  $o += $cl;
}
if ($what eq 'i') { die "secțiunea __interpose nu e multiplu de 16\n" if $isz % 16; print $isz / 16, "\n"; }
elsif ($what eq 'l') { print "$_\n" for @libs; }
elsif ($what eq 'e' || $what eq 'u') { my %u; print "$_\n" for sort grep { !$u{$_}++ } map { substr($_, 2) } grep { substr($_, 0, 1) eq $what } @sym; }
else { die "mod necunoscut: $what\n"; }
