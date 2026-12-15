#!/usr/bin/env python3
# mk-L13-DSC2.py r1 (15.12.2026) — generează GG-L13-DSC2.command din GG-L13-Construire.command r1 (3f08642f…).
# Bucățile verificate (t, sig, lung, dig, mo.pl, toolchain-ul, verificarea L12 instalat, arborele 6a73b999 cu cele 27 de patch-uri,
# conexiunea SSH, cioturile și martorul OpenUSD r5) se copiază VERBATIM, pe linii, cu verificarea primei și ultimei linii.
# Uz: python3 mk-L13-DSC2.py GG-L13-Construire.command GG-L13-DSC2.command
import hashlib, sys

SRC_SHA = "3f08642fd0efa81c"
src, dst = sys.argv[1], sys.argv[2]
raw = open(src, "rb").read()
assert hashlib.sha256(raw).hexdigest().startswith(SRC_SHA), "GG-L13-Construire.command nu are sha256 " + SRC_SHA
L = raw.decode("utf-8").split("\n")

def rng(a, b, first, last):
    """liniile a..b (numerotate de la 1), cu verificarea începutului primei și ultimei linii"""
    seg = L[a - 1:b]
    assert seg[0].startswith(first), (a, seg[0][:80])
    assert seg[-1].startswith(last), (b, seg[-1][:80])
    return "\n".join(seg)

P = {
    "PMCHK": rng(314, 314, '[ "$(shasum -a 256 "$PM" 2>/dev/null | cut -c1-8)" = 6fed174d ]', '[ "$(shasum -a 256 "$PM"'),
    "MARTOR": rng(337, 341, 'B="$FB/b"', '  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM"'),
    "SSH": rng(376, 383, '. "$G/GG-RETEA/gg-macbook.sh"', '[ -z "${busy// /}" ] ||'),
    "NOU": rng(395, 395, 'nou(){ rm -f "$2.nou"', 'nou(){'),
    "TSIG": rng(397, 404, "t(){ perl -e", "dig(){ find . -type f ! -path './build/*'"),
    "MOPL": rng(408, 441, "cat > \"$M/mo.pl\" <<'MOPLEOF'", 'mo(){ perl "$M/mo.pl"'),
    "CC": rng(442, 442, 'X="$HOME/Developer/GoldenGate-XCRUN-R1"', 'X="$HOME/Developer/GoldenGate-XCRUN-R1"'),
    "L0": rng(444, 447, 'L0=$(shasum -a 256 "$HL/libhao.dylib"', '  && ok "cititorul Mach-O perl (mo.pl f60cc6d4)'),
    "TREE": rng(448, 485, 'echo "=== 1: arborele R3 + 06..14', '  else [ "$(dig | cut -c1-8)" = 6a73b999 ]'),
}
assert "PATCHES=" in L[29] and L[29].startswith('PATCHES="06=$GB/06-GENRES-BARE-r1.patch=62e038eb')
P["PATCHES"] = L[29]
assert L[28].startswith('CUB="$G/GG-MBP91-R49/gg-cub.usdz"')
P["VARS29"] = L[28]

T = open(sys.argv[0].replace("mk-L13-DSC2.py", "GG-L13-DSC2.tmpl"), encoding="utf-8").read()
for k, v in P.items():
    T = T.replace("@@" + k + "@@", v)
assert "@@" not in T, "a rămas un loc negenerat"
open(dst, "w", encoding="utf-8").write(T)
print(dst, hashlib.sha256(T.encode("utf-8")).hexdigest())
