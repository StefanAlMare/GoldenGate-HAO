"""Hash of a Mach-O file without its code signature: every segment except __LINKEDIT, the __LINKEDIT bytes before the
signature, and the load commands with the signature size and __LINKEDIT sizes zeroed. Thin or fat."""
import hashlib, struct
def slices(b):
    magic = struct.unpack_from('>I', b)[0]
    if magic in (0xcafebabe,):
        n = struct.unpack_from('>I', b, 4)[0]
        for i in range(n):
            _, _, off, size, _ = struct.unpack_from('>5I', b, 8 + 20 * i)
            yield b[off:off + size]
    else:
        yield b
def thin(b, h):
    magic = struct.unpack_from('<I', b)[0]
    if magic != 0xfeedfacf:
        return False
    ncmds, sizeofcmds = struct.unpack_from('<II', b, 16)
    lc = bytearray(b[32:32 + sizeofcmds]); off = 0; segs = []; sig = None; le = None
    for _ in range(ncmds):
        cmd, size = struct.unpack_from('<II', lc, off)
        if cmd == 0x19:
            name = lc[off + 8:off + 24].rstrip(b'\0')
            fo, fs = struct.unpack_from('<QQ', lc, off + 40)
            if name == b'__LINKEDIT':
                le = fo; struct.pack_into('<QQ', lc, off + 32, 0, 0); struct.pack_into('<Q', lc, off + 48, 0)
            else:
                segs.append((fo, fs))
        elif cmd == 0x1d:
            sig = struct.unpack_from('<I', lc, off + 8)[0]; struct.pack_into('<I', lc, off + 12, 0)
        off += size
    h.update(bytes(lc))
    for fo, fs in segs:
        h.update(b[max(fo, 32 + sizeofcmds) if fo == 0 else fo:fo + fs])
    if le is not None:
        h.update(b[le:sig if sig else len(b)])
    return True
def nosig(path):
    b = open(path, 'rb').read(); h = hashlib.sha256(); any_ = False
    for s in slices(b):
        any_ |= thin(s, h)
    return h.hexdigest() if any_ else None
