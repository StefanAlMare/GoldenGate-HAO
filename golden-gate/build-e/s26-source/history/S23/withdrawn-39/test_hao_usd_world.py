import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hao_usd_world import Graph
L = lambda *d: [("load", x) for x in d]
arm = {
 "/S/Preview": (1, L("/S/Quartz") + [("lazy", "/S/CoreUSDEdit")]),
 "/S/CoreUSDEdit": (2, L("/usr/lib/usd/libusd_ms.dylib")),          # arm64e-only client
 "/S/Quartz": (3, L("/S/QuickLookUI")),
 "/S/Quartz.alias": (3, L("/S/QuickLookUI")),
 "/S/QuickLookUI": (4, []),                                          # arm64e edges: nothing
 "/usr/lib/usd/libusd_ms.dylib": (5, []),
 "/S/AppKit": (6, []),
 "/S/CycA": (7, L("/S/CycB")), "/S/CycB": (8, L("/S/CycA", "/usr/lib/usd/libusd_ms.dylib")),
}
nat = {
 "/S/Quartz": (100, L("/S/QuickLookUI")),
 "/S/QuickLookUI": (101, [("weak", "/S/SceneKit")]),                # native-only edge to SceneKit
 "/S/SceneKit": (102, L("/usr/lib/usd/libusd_ms.dylib")),           # native-only node
 "/usr/lib/usd/libusd_ms.dylib": (103, []),
 "/S/AppKit": (104, []),
}
g = Graph(arm, nat)
full, a = g.closure(True), g.closure(False)
nm = lambda s: sorted(g.path_of[n] for n in s)
print("FULL", nm(full)); print("ARM", nm(a))
assert g.member("/S/Quartz") and g.member("/S/Quartz.alias") and g.member("/S/QuickLookUI") and g.member("/S/SceneKit")
assert not g.member("/S/AppKit")
assert g.member("/S/CycA") and g.member("/S/CycB")
assert not (g.node("/S/Quartz") in a) and g.node("/S/CoreUSDEdit") in a
native = {"/S/Quartz", "/S/QuickLookUI", "/S/SceneKit", "/usr/lib/usd/libusd_ms.dylib", "/S/AppKit"}
go = lambda p: p not in native
on, why = g.world(["/S/Quartz", "/S/CoreUSDEdit", "/S/AppKit"], go); assert on and why == "/S/CoreUSDEdit", (on, why)
on, why = g.world(["/S/Quartz", "/S/AppKit"], go); assert not on
# a guest-only image in between: Preview -> GuestMid (guest only) -> CoreUSDEdit
arm["/S/GuestMid"] = (9, L("/S/CoreUSDEdit")); g = Graph(arm, nat)
on, why = g.world(["/S/GuestMid"], go); assert on
# reached only through a NATIVE image: off (the walk stays on guest-only images)
arm["/S/NatMid"] = (10, L("/S/CoreUSDEdit")); nat["/S/NatMid"] = (105, []); native.add("/S/NatMid"); g = Graph(arm, nat)
on, why = g.world(["/S/NatMid"], go); assert not on
print("toate testele OK")
# program_roots: a fake arm slice with one LC_LOAD_DYLIB and one lazy-info record (cmd 0x99)
import struct
from hao_usd_world import program_roots
def lcs(mo):
    n, sz = struct.unpack_from("<II", mo, 16); o = 32
    for _ in range(n):
        c, s = struct.unpack_from("<II", mo, o); yield c, o, s; o += s
name = b"/S/Quartz\0\0\0\0\0\0\0"
dl = struct.pack("<IIIIII", 0xC, 24 + len(name), 24, 0, 0, 0) + name
blob = struct.pack("<IIIIII", 24, 0, 0, 0, 0, 0) + b"/S/CoreUSDEdit\0"
li = struct.pack("<IIII", 0x3A, 16, 256, len(blob))
cs = struct.pack("<IIII", 0x1D, 16, 0, 0)
cmds = dl + li + cs
mo = bytearray(struct.pack("<IiiIIIII", 0xfeedfacf, 0x0100000c, 2, 2, 3, len(cmds), 0, 0) + cmds); mo += b"\0" * (256 - len(mo)) + blob
r = program_roots(bytes(mo), lcs)
assert r == [("load", "/S/Quartz", 0xC), ("lazy-info", "/S/CoreUSDEdit", 0x3A)], r
print("program_roots OK")
