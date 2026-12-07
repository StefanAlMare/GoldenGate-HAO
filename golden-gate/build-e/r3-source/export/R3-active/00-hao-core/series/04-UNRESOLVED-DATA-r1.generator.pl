use strict; use warnings;
my $f = shift; local $/; open my $h, '<', $f or die "open $f: $!\n"; my $s = <$h>; close $h;
my $helper = <<'C';
/* GG-CORE-UNRESOLVED-DATA r1 (Golden Gate, GG-ISS-027). One rule for every binding
 * path: two-level, flat and weak-definition imports (hao_resolve_import) and
 * LC_LAZY_LOAD_DYLIB_INFO libraries (lazy_bind). A symbol whose address the guest
 * uses as an object (an Objective-C class or metaclass, Swift class metadata) is
 * nil when it cannot be bound, as dyld leaves the classes of a missing weak or
 * lazily loaded library: code such as `if ([TapToRadarService class])` then takes
 * its "not available" branch. A trap address would be dereferenced as a class
 * (objc_opt_class, objc_msgSend, objc_readClassPair) and fault far from the cause
 * (nsurlsessiond: TapToRadarKit, AppleInternal, absent on every retail Mac).
 * Every other unresolved symbol keeps its named trap. */
static uint64_t gg_unresolved_value(const char *name)
{
    size_t len = strlen(name);
    if (!strncmp(name, "_OBJC_CLASS_$_", 14) || !strncmp(name, "_OBJC_METACLASS_$_", 18) ||
        (!strncmp(name, "_$s", 3) && len > 5 && !strcmp(name + len - 2, "CN")))
        return 0;
    return unresolved_trap(name);
}

C
my $c;
die "ORDINE: unresolved_trap trebuie definit înainte de hao_resolve_import\n"
  unless index($s, "static uint64_t unresolved_trap(const char *name)\n") >= 0
      && index($s, "static uint64_t unresolved_trap(const char *name)\n") < index($s, "uint64_t hao_resolve_import(hao_image *img, ");
my $re = qr{\n([ \t]+)size_t len = strlen\(name\);\n[ \t]+if \(!strncmp\(name, "_OBJC_CLASS_\$_", 14\) \|\| !strncmp\(name, "_OBJC_METACLASS_\$_", 18\) \|\|\n[ \t]+\(!strncmp\(name, "_\$s", 3\) && len > 5 && !strcmp\(name \+ len - 2, "CN"\)\)\)\n[ \t]+return 0;\n(?:[ \t]*/\*[^\n]*\*/\n)?[ \t]+return unresolved_trap\(name\);\n};
$c = () = $s =~ /$re/g; die "regula din hao_resolve_import: $c potriviri (aștept 1)\n" unless $c == 1;
$s =~ s{$re}{\n${1}return gg_unresolved_value(name);   /* GG-CORE-UNRESOLVED-DATA r1 */\n};
$c = () = $s =~ /\ba = unresolved_trap\(name\);/g; die "lazy_bind: $c potriviri (aștept 1)\n" unless $c == 1;
$s =~ s{\ba = unresolved_trap\(name\);}{a = gg_unresolved_value(name);   /* GG-CORE-UNRESOLVED-DATA r1: same rule as eager binds */};
$c = () = $s =~ /^uint64_t hao_resolve_import\(hao_image \*img, /mg; die "hao_resolve_import: $c\n" unless $c == 1;
$s =~ s{^(uint64_t hao_resolve_import\(hao_image \*img, )}{$helper$1}m;
$c = () = $s =~ /unresolved_trap\(name\)/g; die "rămân $c apeluri unresolved_trap(name) (aștept 1, în gg_unresolved_value)\n" unless $c == 1;
$c = () = $s =~ /gg_unresolved_value\(name\)/g; die "gg_unresolved_value(name): $c (aștept 2)\n" unless $c == 2;
open $h, '>', $f or die "write: $!\n"; print $h $s; close $h; print "GG-PATCH OK\n";
