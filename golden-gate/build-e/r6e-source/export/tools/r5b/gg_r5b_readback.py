#!/usr/bin/env python3
"""GG-R5B readback — familia nouă (adaptorul G5) față de familia instalată acum (R7R4R1, din perechea f6812d1a).

Independent de producător: citește direct antetele dyld_shared_cache_x86_64 și comenzile Mach-O ale imaginilor.
PASS doar dacă:
  1. fișierele familiei sunt complete (principal + subcache-uri + .atlas + .map) și același număr de imagini;
  2. aceleași căi, în aceeași ordine; fiecare imagine Apple are aceeași adresă și același UUID;
  3. toate secțiunile de instrucțiuni ale imaginilor Apple sunt identice octet cu octet (codul Apple neatins);
  4. exact o imagine /usr/lib/hao/libGGMetalABI.dylib, cu UUID-ul G5, și nicio altă imagine /usr/lib/hao în cache;
  5. cele 24 de sloturi Metal (lista R7R4R1) indică în familia nouă gg_native_* din G5; decodorul de pointeri e
     verificat întâi pe familia veche (trebuie să dea exact țintele vechi înregistrate la R7R4R1).
Folosire: python3 -I -B gg_r5b_readback.py FAMILIE_NOUA FAMILIE_VECHE R7R4R1_Result.json ADAPTOR_NOU ADAPTOR_VECHI RAPORT.json
"""
import json
import mmap
from pathlib import Path
import struct
import sys

BASE = 'dyld_shared_cache_x86_64'
ADAPTER = '/usr/lib/hao/libGGMetalABI.dylib'
G5_UUID = 'd7513343'
OLD_UUID = 'bac8cc00'
NATIVE = ('_gg_native_copy_devices', '_gg_native_default_device')
SYMBOL_OF = {'_MTLCopyAllDevices': '_gg_native_copy_devices', '_MTLCreateSystemDefaultDevice': '_gg_native_default_device'}


class Fail(Exception):
    pass


def need(ok, text):
    if not ok:
        raise Fail(text)


class Family:
    def __init__(self, folder):
        self.dir = Path(folder)
        self.maps, self.slides, self.mm, self.handles = [], [], {}, []
        main = self._open(BASE)
        h = self.mm[BASE]
        need(h[:16] == b'dyld_v1  x86_64\0', 'antet necunoscut: ' + str(self.dir))
        self.uuid = bytes(h[88:104]).hex()
        sub_off, sub_count = struct.unpack_from('<II', h, 392)
        self.names = [BASE]
        for i in range(sub_count):
            entry = h[sub_off + i * 56:sub_off + i * 56 + 56]
            suffix = bytes(entry[24:56]).split(b'\0')[0].decode()
            self._open(BASE + suffix)
            need(bytes(self.mm[BASE + suffix][88:104]) == bytes(entry[:16]), 'UUID subcache diferit: ' + suffix)
            self.names.append(BASE + suffix)
        expected = set(self.names) | {BASE + '.atlas', BASE + '.map'}
        present = {p.name for p in self.dir.glob(BASE + '*')}
        need(present == expected, f'fișierele familiei diferă: lipsă {sorted(expected - present)}, în plus {sorted(present - expected)}')
        img_off, img_count = struct.unpack_from('<II', h, 448)
        self.images = []
        for i in range(img_count):
            address, _, _, path_off, _ = struct.unpack_from('<QQQII', h, img_off + i * 32)
            end = h.find(b'\0', path_off)
            self.images.append((bytes(h[path_off:end]).decode(), address))

    def _open(self, name):
        handle = open(self.dir / name, 'rb')
        self.handles.append(handle)
        m = mmap.mmap(handle.fileno(), 0, access=mmap.ACCESS_READ)
        self.mm[name] = m
        map_off, map_count = struct.unpack_from('<II', m, 0x10)
        for i in range(map_count):
            address, size, file_off, _, _ = struct.unpack_from('<QQQII', m, map_off + i * 32)
            self.maps.append((address, size, file_off, name))
        slide_off, slide_count = struct.unpack_from('<II', m, 0x138)
        for i in range(slide_count):
            address, size, file_off, info_off, info_size, _, _, _ = struct.unpack_from('<QQQQQQII', m, slide_off + i * 56)
            if info_size:
                self.slides.append((address, size, name, info_off))
        return m

    def locate(self, address, length=1):
        for start, size, file_off, name in self.maps:
            if start <= address and address + length <= start + size:
                return name, file_off + address - start
        raise Fail(f'adresa {address:#x} nu e în nicio mapare')

    def read(self, address, length):
        name, off = self.locate(address, length)
        return self.mm[name][off:off + length]

    def pointer(self, address):
        raw = struct.unpack('<Q', self.read(address, 8))[0]
        for start, size, name, info_off in self.slides:
            if start <= address < start + size:
                m = self.mm[name]
                version = struct.unpack_from('<I', m, info_off)[0]
                if version == 2:
                    delta_mask, value_add = struct.unpack_from('<QQ', m, info_off + 24)
                    value = raw & ~delta_mask & 0xFFFFFFFFFFFFFFFF
                    return (value + value_add) if value else 0, raw, version
                if version == 3:
                    auth_add = struct.unpack_from('<Q', m, info_off + 8)[0]
                    if raw >> 63:
                        return auth_add + (raw & 0xFFFFFFFF), raw, version
                    top8, low43 = raw & 0x0007F80000000000, raw & 0x000007FFFFFFFFFF
                    return (top8 << 13) | low43, raw, version
                if version == 5:
                    value_add = struct.unpack_from('<Q', m, info_off + 8)[0]
                    return value_add + (raw & 0x3FFFFFFFF) + (((raw >> 34) & 0xFF) << 56), raw, version
                return raw, raw, version
        return raw, raw, 0

    def commands(self, address):
        header = self.read(address, 32)
        magic, _, _, _, ncmds, size, _, _ = struct.unpack('<8I', header)
        need(magic == 0xfeedfacf, f'antet Mach-O invalid la {address:#x}')
        data = self.read(address + 32, size)
        at, out = 0, []
        for _ in range(ncmds):
            cmd, length = struct.unpack_from('<II', data, at)
            out.append((cmd, data[at:at + length]))
            at += length
        return out

    def uuid_of(self, address):
        return next((bytes(raw[8:24]).hex() for cmd, raw in self.commands(address) if cmd == 0x1b), None)

    def code_sections(self, address):
        out = []
        for cmd, raw in self.commands(address):
            if cmd != 0x19:
                continue
            for i in range(struct.unpack_from('<I', raw, 64)[0]):
                sec = raw[72 + i * 80:152 + i * 80]
                name, seg, addr, size = struct.unpack_from('<16s16sQQ', sec)
                flags = struct.unpack_from('<I', sec, 64)[0]
                if size and flags & 0x80000400 and flags & 0xff not in (1, 12, 18):
                    out.append((seg.rstrip(b'\0').decode() + ',' + name.rstrip(b'\0').decode(), addr, size))
        return out


def exports(path):
    """Simboluri externe definite (nlist) ale dylib-ului: nume -> offset față de __TEXT."""
    data = Path(path).read_bytes()
    magic, cpu = struct.unpack_from('<II', data, 0)
    need(magic == 0xfeedfacf and cpu == 0x01000007, 'adaptorul nu e x86_64 subțire: ' + str(path))
    ncmds = struct.unpack_from('<I', data, 16)[0]
    at, symtab, text = 32, None, 0
    for _ in range(ncmds):
        cmd, length = struct.unpack_from('<II', data, at)
        if cmd == 0x2:
            symtab = struct.unpack_from('<IIII', data, at + 8)
        if cmd == 0x19 and data[at + 8:at + 24].rstrip(b'\0') == b'__TEXT':
            text = struct.unpack_from('<Q', data, at + 24)[0]
        at += length
    symoff, nsyms, stroff, _ = symtab
    out = {}
    for i in range(nsyms):
        strx, ntype, _, _, value = struct.unpack_from('<IBBHQ', data, symoff + i * 16)
        if ntype & 0x0e == 0x0e and ntype & 0x01:
            end = data.index(b'\0', stroff + strx)
            out[data[stroff + strx:end].decode()] = value - text
    return out


def main(new_dir, old_dir, r7r4r1_result, new_adapter, old_adapter, report):
    result = dict(schema=1, kind='GG-R5B/family-readback', new=str(new_dir), old=str(old_dir), checks={})
    c = result['checks']
    try:
        new, old = Family(new_dir), Family(old_dir)
        result['cache_uuid'] = dict(old=old.uuid, new=new.uuid)
        c['1_files_and_count'] = dict(old_images=len(old.images), new_images=len(new.images),
                                      subcaches=len(new.names) - 1)
        need(len(new.images) == len(old.images), 'număr de imagini diferit')
        paths_new, paths_old = [p for p, _ in new.images], [p for p, _ in old.images]
        need(paths_new == paths_old, 'căile/ordinea imaginilor diferă')
        hao = [p for p in paths_new if p.startswith('/usr/lib/hao/')]
        need(hao == [ADAPTER], 'imagini /usr/lib/hao în cache: ' + repr(hao))
        apple_moved, apple_uuid, sections, code_bytes, code_diff = [], [], 0, 0, []
        adapter = None
        for (path, a_new), (_, a_old) in zip(new.images, old.images):
            if path == ADAPTER:
                adapter = dict(old_address=a_old, new_address=a_new, old_uuid=old.uuid_of(a_old), new_uuid=new.uuid_of(a_new))
                continue
            if a_new != a_old:
                apple_moved.append(path)
                continue
            if new.uuid_of(a_new) != old.uuid_of(a_old):
                apple_uuid.append(path)
            s_new, s_old = new.code_sections(a_new), old.code_sections(a_old)
            if s_new != s_old:
                code_diff.append(dict(image=path, reason='lista secțiunilor de cod diferă'))
                continue
            for name, addr, size in s_new:
                sections += 1
                code_bytes += size
                if new.read(addr, size) != old.read(addr, size):
                    code_diff.append(dict(image=path, section=name, address=hex(addr), size=size))
        c['2_apple_images'] = dict(count=len(new.images) - 1, moved=apple_moved[:20], moved_count=len(apple_moved),
                                   uuid_changed=apple_uuid[:20], uuid_changed_count=len(apple_uuid))
        need(not apple_moved and not apple_uuid, 'imagini Apple mutate sau cu alt UUID')
        c['3_apple_code'] = dict(sections=sections, bytes=code_bytes, differences=code_diff[:20], difference_count=len(code_diff))
        need(not code_diff, 'cod Apple diferit')
        adapter['old_uuid_ok'] = (adapter['old_uuid'] or '').startswith(OLD_UUID)
        adapter['new_uuid_ok'] = (adapter['new_uuid'] or '').startswith(G5_UUID)
        result['adapter'] = {k: (hex(v) if isinstance(v, int) and not isinstance(v, bool) else v) for k, v in adapter.items()}
        need(adapter['old_uuid_ok'], 'familia veche nu are adaptorul BAC8CC00')
        need(adapter['new_uuid_ok'], 'familia nouă nu are adaptorul G5 D7513343')
        e_new, e_old = exports(new_adapter), exports(old_adapter)
        need(all(s in e_new and s in e_old for s in NATIVE), 'exporturile gg_native_* lipsesc')
        slots = json.loads(Path(r7r4r1_result).read_text())['readback']['patch_slots']
        need(len(slots) == 24, 'lista R7R4R1 nu are 24 de sloturi')
        rows, bad = [], []
        for slot in slots:
            location = int(slot['location'], 16)
            native = SYMBOL_OF[slot['symbol']]
            old_value, old_raw, version = old.pointer(location)
            want_old = adapter['old_address'] + e_old[native]
            new_value, new_raw, _ = new.pointer(location)
            want_new = adapter['new_address'] + e_new[native]
            row = dict(symbol=slot['symbol'], location=slot['location'], slide_version=version,
                       old=hex(old_value), recorded_old=slot['target'], new=hex(new_value), expected_new=hex(want_new))
            if old_value != int(slot['target'], 16) or old_value != want_old or new_value != want_new:
                bad.append(row)
            rows.append(row)
        c['5_metal_slots'] = dict(count=len(rows), bad=bad, sample=rows[:2])
        need(not bad, 'sloturi Metal greșite')
        result['verdict'] = 'PASS'
    except Fail as error:
        result['verdict'] = 'FAIL'
        result['reason'] = str(error)
    Path(report).write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: v for k, v in result.items() if k != 'checks'}, indent=1))
    for k, v in result.get('checks', {}).items():
        print(k, json.dumps(v)[:600])
    return 0 if result['verdict'] == 'PASS' else 1


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:7]))
