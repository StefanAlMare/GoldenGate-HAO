"""GG-S23 USDZ probe (read-only): the OpenUSD closure as tools/hao_usd_world.py computes it, checked against libhao's
own count, and the members each program's CURRENT stub links natively. Usage: gg_usd_world_report.py TOOLS_DIR PROGRAM..."""
import os, sys
sys.path.insert(0, sys.argv[1])
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import hao_macho, hao_fat, hao_usd_world as W

X86_DIRS = ("/System/Volumes/Preboot/Cryptexes/Rosetta/System/Library/dyld", "/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld",
            "/System/Library/dyld", "/System/Cryptexes/OS/System/Library/dyld")
x86p = next((os.path.join(d, "dyld_shared_cache_x86_64") for d in X86_DIRS if os.path.isfile(os.path.join(d, "dyld_shared_cache_x86_64"))), None)
armp = next((os.path.join("/", d, W.ARM_CACHE_FILE) for d in W.ARM_CACHE_DIRS if os.path.isfile(os.path.join("/", d, W.ARM_CACHE_FILE))), None)
print("x86_64 cache:", x86p); print("arm64e cache:", armp)
if not x86p or not armp: sys.exit("STOP: a cache is missing")
xc, ac = hao_macho.Cache(x86p), hao_macho.Cache(armp)
print("UUID x86_64=%s arm64e=%s (MacBook 19.12: x86_64 72C64D87DE8E31D1A1AF5AC8A8A381B8)" % (xc.uuid, ac.uuid))
g = W.Graph(W.cache_table(ac), W.cache_table(xc), W.cache_ids(ac), W.cache_ids(xc))
full, arm = g.closure(True), g.closure(False)
print("CLOSURE full=%d arm64e=%d native-only=%d (libhao 19.12 03:17: 1111 / 400 / 0)" % (len(full), len(arm), len([n for n in full if n not in g.is_arm])))
xids = set(xc.ids())
guest_only = lambda p: p not in xids and not os.path.exists(p)
DK = {0xC: "load", 0x80000018: "weak", 0x8000001F: "reexport", 0x20: "lazy", 0x80000023: "upward"}
def dylibs(mo):
    out = []
    for cmd, off, size in hao_fat.load_commands(mo):
        if cmd in DK:
            no = int.from_bytes(mo[off + 8:off + 12], "little")
            out.append((DK[cmd], mo[off + no:off + size].split(b"\0")[0].decode(errors="replace")))
    return out
for prog in sys.argv[2:]:
    data = open(prog, "rb").read()
    sl = {c: (sub, p) for c, sub, p in (hao_fat.slices(data) or [])}
    armmo = next((p for c, sub, p in hao_fat.slices(data) if c == hao_fat.CPU_ARM64), None)
    x86mo = sl.get(hao_fat.CPU_X86_64, (None, None))[1]
    roots = W.program_roots(armmo, hao_fat.load_commands)
    for k, n, c in roots:
        if k == "lazy-info": print("  lazy-load info (cmd 0x%x): %s" % (c, n))
    on, why = g.world([n for _, n, _ in roots], guest_only)
    print("PROGRAM %s: USD world %s%s" % (prog, "ON" if on else "off", " (%s)" % why if why else ""))
    if x86mo is not None:
        links = [(k, n) for k, n in dylibs(x86mo) if k != "lazy"]
        mem = [n for k, n in links if g.member(n)]
        print("  stub links %d natively; USD closure members among them: %d" % (len(links), len(mem)))
        for n in mem: print("   member:", n)
