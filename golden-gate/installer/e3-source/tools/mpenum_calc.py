"""mpenum_calc.py: a mpenum_gen.inc row (format 2) from the x86_64 and arm64 __swift5_mpenum records of one enum,
by IRGen's multi-payload layout (GenEnum.cpp MultiPayloadEnumImplStrategy, as the table header describes it):
  common spare bits S (the record's mask), payload area A bytes; occupied bits = A*8 - |S|;
  cases per tag = 2^min(occupied, 32); empty tags = ceil(E / cases per tag); tags = P + empty tags;
  tag bits = bits for tags - 1; if they fit in S: the most significant spare bits, no extra tag bits; else all of S
  and the rest as extra tag bits.
  payload case c: c scattered into the tag bits (lowest first), c >> |tag bits| into the extra tag;
  empty case i: tag P + i / cases per tag into the tag bits, i % cases per tag into the occupied bits.
  XI count: 2^(|S| + 8 * extra tag bytes) - tags; 0x7fffffff when that exponent is 31 or more.
  flag 4: the same XI count and every XI encoded alike (XI k: ~k as 32 bits, its low |S| bits scattered into S,
  lowest first, the rest into the extra tag bytes).
  flag 2 only with flag 1 ("empty-case encodings identical too")."""
MAXXI = 0x7fffffff


def bits(mask_hex, offset):
    m = bytes.fromhex(mask_hex)
    return [8 * (offset + i) + j for i, b in enumerate(m) for j in range(8) if b >> j & 1]


def scatter(value, positions):
    out = 0
    for k, p in enumerate(positions):
        if value >> k & 1: out |= 1 << p
    return out


class Layout:
    def __init__(self, P, E, spare, area_bits):
        self.P, self.E, self.spare = P, E, spare
        occupied = area_bits - len(spare)
        self.occ = [b for b in range(area_bits) if b not in set(spare)]
        self.per_tag = 1 << min(occupied, 32)
        self.empty_tags = -(-E // self.per_tag) if E else 0
        self.tags = P + self.empty_tags
        need = (self.tags - 1).bit_length() if self.tags > 1 else 0
        if need <= len(spare):
            self.tag_bits = spare[len(spare) - need:] if need else []
            self.extra_bits = 0
        else:
            self.tag_bits = list(spare)
            self.extra_bits = need - len(spare)
        room = len(spare) + 8 * -(-self.extra_bits // 8)     # spare bits and whole extra tag bytes
        self.xi = MAXXI if room >= 31 else min((1 << room) - self.tags, MAXXI)

    def xi_value(self, k):
        """XI K (GenEnum.cpp getFixedExtraInhabitantValue): m = ~K as 32 bits; its low |S| bits scattered into the
        spare bits, lowest first; the rest into the extra tag bytes."""
        m = ~k & 0xFFFFFFFF
        n = min(len(self.spare), 32)
        rest = m >> n if n < 32 else 0
        return scatter(m & ((1 << n) - 1), self.spare), rest & ((1 << (8 * -(-self.extra_bits // 8))) - 1)

    def payload_case(self, c):
        n = len(self.tag_bits)
        return scatter(c, self.tag_bits), c >> n

    def empty_case(self, i):
        tag = self.P + (i // self.per_tag if self.per_tag < self.E else 0)
        idx = i % self.per_tag if self.per_tag < self.E else i
        n = len(self.tag_bits)
        return scatter(tag, self.tag_bits) | scatter(idx, self.occ), tag >> n


def samples(count):
    """XI indexes that decide whether two layouts encode every XI alike: the first 1024, each single bit, the last."""
    ks = set(range(min(count, 1024))) | {1 << j for j in range(32) if 1 << j < count} | {count - 1}
    return sorted(k for k in ks if 0 <= k < count)


def row(P, E, x, a, area_bytes):
    """x, a: (mask hex, mask offset) of the two records; returns the row fields after the offset."""
    sx, sa = bits(*x), bits(*a)
    lx, la = Layout(P, E, sx, 8 * area_bytes), Layout(P, E, sa, 8 * area_bytes)
    flags = 0
    if all(lx.payload_case(c) == la.payload_case(c) for c in range(P)): flags |= 1
    if flags & 1 and all(lx.empty_case(i) == la.empty_case(i) for i in range(min(E, 1 << 16))): flags |= 2
    if lx.xi == la.xi and all(lx.xi_value(k) == la.xi_value(k) for k in samples(lx.xi)): flags |= 4
    return lx, la, flags


def spare_of(r):
    """(mask hex, offset) of a record; a record without UsesPayloadSpareBits has no spare bit"""
    return (r['mask'], r['mask_offset']) if 'mask' in r else ('', 0)


def masks(x, a):
    """the row's mask byte offset, count and the two masks over the union of the records' ranges"""
    spans = [(o, o + len(m) // 2) for m, o in (x, a) if m]
    lo, hi = min(s for s, _ in spans), max(e for _, e in spans)
    def over(m, o):
        out = bytearray(hi - lo)
        if m: out[o - lo:o - lo + len(m) // 2] = bytes.fromhex(m)
        return bytes(out)
    return lo, hi - lo, over(*x), over(*a)
