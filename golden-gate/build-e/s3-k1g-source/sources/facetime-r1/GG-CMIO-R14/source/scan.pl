#!/usr/bin/perl
# GG-CMIO-R14 scan.pl <imagine> — DOAR CITIRE. Caută în codul x86_64 adrese cu offset de pagină 0x72d luate prin
# „lea reg,[rip+d]” și spune dacă în apropiere (≤120 B) se apelează pthread_key_create (candidat destructor TSD).
use strict; use warnings;
my ($f) = @ARGV; my $PO = 0x72d;
sub cmd { my $t = shift; open(my $h, "-|", "perl", "-e", 'alarm shift; exec @ARGV', $t, @_) or return ""; local $/; my $o = <$h> // ""; close $h; return $o; }
my $tmp;
my $archs = cmd(10, "lipo", "-archs", $f); $archs =~ s/\s+$//;
if ($archs !~ /x86_64/) { print "  fără slice x86_64 ($archs)\n"; exit 0; }
if ($archs =~ /\s/) { $tmp = "/tmp/gg-r14-thin-$$"; cmd(30, "lipo", "-thin", "x86_64", "-output", $tmp, $f); $f = $tmp; }
my $L = cmd(20, "otool", "-arch", "x86_64", "-l", $f);
my ($lo, $ta, $to, $ts) = (~0, 0, 0, 0); my ($seg, $va);
for my $l (split /\n/, $L) {
    if ($l =~ /^\s+segname (\S+)/) { $seg = $1 }
    elsif ($l =~ /^\s+vmaddr (0x[0-9a-f]+)/) { $va = hex($1); $lo = $va if $seg ne "__PAGEZERO" && $va < $lo }
    elsif ($l =~ /^\s+sectname __text/) { $seg = "__TEXT" if !defined $seg; $ta = -1 }
    elsif ($ta == -1 && $l =~ /^\s+addr (0x[0-9a-f]+)/) { $ta = hex($1) }
    elsif ($ta > 0 && !$ts && $l =~ /^\s+size (0x[0-9a-f]+)/) { $ts = hex($1) }
    elsif ($ta > 0 && $ts && !$to && $l =~ /^\s+offset (\d+)/) { $to = $1 }
}
unless ($ta > 0 && $ts && $to) { print "  nu găsesc secțiunea __text (ta=$ta ts=$ts to=$to)\n"; unlink $tmp if $tmp; exit 0 }
my %kc;  # adrese stub/got pentru _pthread_key_create
my $I = cmd(20, "otool", "-arch", "x86_64", "-Iv", $f);
for my $l (split /\n/, $I) { $kc{hex($1)} = 1 if $l =~ /^(0x[0-9a-f]+)\s+\d+\s+_pthread_key_create\b/ }
printf "  lo=0x%x text=0x%x+0x%x (fileoff %d) adrese stub/got pthread_key_create: %d\n", $lo, $ta, $ts, $to, scalar keys %kc;
open(my $fh, "<:raw", $f) or die; local $/; my $d = <$fh>; close $fh;
my $t = substr($d, $to, $ts);
my %cand; my $nlea = 0;
while ($t =~ /[\x48\x4c]\x8d[\x05\x0d\x15\x1d\x25\x2d\x35\x3d]/g) {
    my $p = $-[0]; $nlea++;
    my $disp = unpack("l<", substr($t, $p + 3, 4));
    my $tg = $ta + $p + 7 + $disp;
    next unless ($tg & 0xfff) == $PO && $tg >= $ta && $tg < $ta + $ts;
    my $key = 0;
    my $w = substr($t, $p + 7, 120);
    while ($w =~ /\xe8/g) { my $q = $-[0]; next if $q + 5 > length $w; my $r = unpack("l<", substr($w, $q + 1, 4)); $key = 1 if $kc{$ta + $p + 7 + $q + 5 + $r} }
    while ($w =~ /\xff\x15/g) { my $q = $-[0]; next if $q + 6 > length $w; my $r = unpack("l<", substr($w, $q + 2, 4)); $key = 1 if $kc{$ta + $p + 7 + $q + 6 + $r} }
    push @{ $cand{$tg} }, [ $ta + $p, $key ];
}
# nume apropiate (dacă imaginea nu e strip-uită)
my @sym; for my $l (split /\n/, cmd(30, "nm", "-arch", "x86_64", "-n", $f)) { push @sym, [ hex($1), $2 ] if $l =~ /^([0-9a-f]{8,16})\s+[tT]\s+(\S+)/ }
sub nm { my $a = shift; my ($b, $lo2, $hi) = (undef, 0, $#sym); while ($lo2 <= $hi) { my $m = int(($lo2 + $hi) / 2); if ($sym[$m][0] <= $a) { $b = $sym[$m]; $lo2 = $m + 1 } else { $hi = $m - 1 } } return $b ? sprintf("%s+0x%x", $b->[1], $a - $b->[0]) : "?" }
printf "  lea rip-relative: %d; ținte cu offset de pagină 0x72d: %d; simboluri nm: %d\n", $nlea, scalar keys %cand, scalar @sym;
for my $tg (sort { my ($ka) = grep { $_->[1] } @{ $cand{$a} }; my ($kb) = grep { $_->[1] } @{ $cand{$b} }; (($kb ? 1 : 0) <=> ($ka ? 1 : 0)) || $a <=> $b } keys %cand) {
    my @r = @{ $cand{$tg} }; my $k = grep { $_->[1] } @r;
    printf "  ȚINTĂ 0x%x (imagine+0x%x) %s refs=%d cu_apel_pthread_key_create=%d prima_ref=0x%x %s\n", $tg, $tg - $lo, nm($tg), scalar @r, $k, $r[0][0], nm($r[0][0]);
}
unlink $tmp if $tmp;
