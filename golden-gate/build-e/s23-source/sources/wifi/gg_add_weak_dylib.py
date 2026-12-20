#!/usr/bin/env python3
"""MBP91 - gg_add_weak_dylib.py r1 (python3 -I, fara dependente)
Folosire: gg_add_weak_dylib.py INTRARE IESIRE CALE_DYLIB [--sign]
Adauga un LC_LOAD_WEAK_DYLIB la sfarsitul comenzilor din felia x86_64 (Mach-O thin sau fat). Scrie un fisier NOU.
Refuza: iesire existenta, comanda deja prezenta, spatiu insuficient sau nenul inaintea primei sectiuni.
--sign: resemnare ad hoc cu acelasi identificator, flaguri si drepturi. La un fisier fat codesign resemneaza TOATE feliile."""
import os, struct, subprocess, sys
X86_64, WEAK, SEG64, SIG = 0x01000007, 0x80000018, 0x19, 0x1d
DYLIBS = {0xc, 0x80000018, 0x8000001f, 0x20, 0x80000023}

def stop(m): sys.exit("REFUZ: " + m)

def slice_of(d):
    if len(d) < 32: stop("fisier prea mic")
    m = struct.unpack_from(">I", d)[0]
    if m in (0xcafebabe, 0xcafebabf):
        n = struct.unpack_from(">I", d, 4)[0]; f, z = (">5I", 20) if m == 0xcafebabe else (">2I2Q2I", 32)
        hit = [struct.unpack_from(f, d, 8 + i * z) for i in range(n)]
        hit = [h for h in hit if h[0] == X86_64]
        if len(hit) != 1: stop(f"{len(hit)} felii x86_64")
        return hit[0][2], hit[0][3], True
    return 0, len(d), False

def add(d, path):
    base, size, fat = slice_of(d)
    magic, cpu, _, ft, n, sz, _, _ = struct.unpack_from("<8I", d, base)
    if magic != 0xfeedfacf or cpu != X86_64: stop("felia nu e Mach-O x86_64 pe 64 de biti")
    p, end, first = base + 32, base + 32 + sz, size
    for _ in range(n):
        c, cs = struct.unpack_from("<2I", d, p)
        if cs < 8 or p + cs > end: stop("comenzi de incarcare invalide")
        if c in DYLIBS:
            o = struct.unpack_from("<I", d, p + 8)[0]
            if bytes(d[p + o:p + cs]).split(b"\0")[0] == path.encode(): stop("comanda exista deja: " + path)
        if c == SEG64:
            fo, fs = struct.unpack_from("<2Q", d, p + 40); ns = struct.unpack_from("<I", d, p + 64)[0]
            if fo: first = min(first, fo)
            for i in range(ns):
                q = p + 72 + 80 * i; so = struct.unpack_from("<I", d, q + 48)[0]; fl = struct.unpack_from("<I", d, q + 64)[0] & 0xff
                if so and fl not in (1, 0xc, 0x12): first = min(first, so)
        p += cs
    if p != end: stop("sizeofcmds nu corespunde comenzilor")
    raw = path.encode() + b"\0"; cs = (24 + len(raw) + 7) & ~7; free = first - 32 - sz
    if cs > free: stop(f"comanda cere {cs} B, libere {free} B")
    if any(d[end:end + cs]): stop("spatiul de dupa comenzi nu e zero")
    d[end:end + cs] = struct.pack("<6I", WEAK, cs, 24, 2, 0, 0) + raw.ljust(cs - 24, b"\0")
    struct.pack_into("<2I", d, base + 16, n + 1, sz + cs)
    print(f"adaugat LC_LOAD_WEAK_DYLIB {path}: {cs} B din {free} liberi; ncmds {n}->{n+1}, sizeofcmds {sz}->{sz+cs}")
    return fat

def main():
    a = [x for x in sys.argv[1:] if x != "--sign"]; sign = "--sign" in sys.argv
    if len(a) != 3: sys.exit(__doc__)
    src, dst, path = a
    if not path.startswith("/"): stop("calea bibliotecii trebuie sa fie absoluta")
    if os.path.lexists(dst): stop("iesirea exista deja: " + dst)
    with open(src, "rb") as f: d = bytearray(f.read())
    fat = add(d, path); tmp = dst + ".tmp"
    if os.path.lexists(tmp): stop("exista deja " + tmp)
    ident = None
    if sign:
        r = subprocess.run(["/usr/bin/codesign", "-dv", src], capture_output=True, text=True)
        ident = next((l[11:] for l in r.stderr.splitlines() if l.startswith("Identifier=")), None)
        if r.returncode or not ident: stop("nu pot citi identificatorul semnaturii")
    with open(tmp, "xb") as f: f.write(d)
    os.chmod(tmp, os.stat(src).st_mode & 0o7777 | 0o200)
    try:
        if sign:
            if fat: print("atentie: fisier fat, toate feliile primesc semnatura ad hoc")
            subprocess.run(["/usr/bin/codesign", "-f", "-s", "-", "-i", ident, "--preserve-metadata=entitlements,flags,runtime",
                            "--timestamp=none", tmp], check=True)
            subprocess.run(["/usr/bin/codesign", "--verify", "--strict", tmp], check=True)
            print("semnat ad hoc, identificator " + ident)
        os.rename(tmp, dst)
    except BaseException:
        if os.path.exists(tmp): os.unlink(tmp)
        raise

main()
