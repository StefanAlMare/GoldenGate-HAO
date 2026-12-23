"""undecmpfs.py FILE OUT: rebuild a file 7-Zip left as decmpfs xattr + resource fork (types 4, 8, 12, 14)."""
import ctypes, struct, sys, zlib
C = ctypes.CDLL('/usr/lib/libcompression.dylib')
C.compression_decode_buffer.restype = ctypes.c_size_t
C.compression_decode_buffer.argtypes = [ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_void_p, ctypes.c_int]
ALG = {8: 0x900, 12: 0x801, 14: 0x702}
src, dst = sys.argv[1], sys.argv[2]
h = open(src + ':com.apple.decmpfs', 'rb').read()
magic, kind, size = struct.unpack('<4sIQ', h[:16])
assert magic == b'fpmc', magic
r = open(src + ':com.apple.ResourceFork', 'rb').read()
out = bytearray()  # whole file in memory: fine up to a few GB
if kind == 4:
    off, = struct.unpack('>I', r[:4]); n, = struct.unpack('<I', r[off+4:off+8])
    for i in range(n):
        o, l = struct.unpack('<II', r[off+8+8*i:off+16+8*i]); c = r[off+4+o:off+4+o+l]
        out += c[1:] if c[0] & 0x0f == 0x0f else zlib.decompress(c)
elif kind in ALG:
    first, = struct.unpack('<I', r[:4]); offs = struct.unpack('<%dI' % (first // 4), r[:first])
    for i in range(len(offs) - 1):
        c = r[offs[i]:offs[i+1]]; want = min(65536, size - len(out))
        buf = ctypes.create_string_buffer(want + 64)
        n = C.compression_decode_buffer(buf, want + 64, c, len(c), None, ALG[kind])
        out += buf.raw[:n] if n == want else c[1:]
else:
    sys.exit('decmpfs type %d not handled' % kind)
assert len(out) == size, (len(out), size)
open(dst, 'xb').write(out)
