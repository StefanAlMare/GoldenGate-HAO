#!/usr/bin/env python3
"""MBP91 - Cryptex S5: editarile GG peste o familie de cache x86_64 gata asezata. Refuza orice abatere; nu ghiceste.
  5 apeluri  -[CWFNetworkProfile isConnectivityAssistEnabled]  -> raspuns NU              (GG-ISS-062)
  1 loc      -[CSSearchQueryContext compiledRankingFactsConfiguration] -> citirea variabilei, cu nil permis (GG-ISS-046)
  2 metode   VCMediaNegotiatorV2 -> doua salturi in spatiul liber din AVConference -> libGGAVCGuard (GG-ISS-034)
plan(family, uuid) intoarce editarile (adresa, octeti vechi, octeti noi) + raport si nu scrie nimic; check() reciteste o familie scrisa."""
import struct
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'src'))
import gg_s5_salt as salt  # noqa: E402

VERSION = 'GG-S5-EDITS r1'
GUARD = '/usr/lib/hao/libGGAVCGuard.dylib'
PF = '/System/Library/PrivateFrameworks/'
AVC = PF + 'AVConference.framework/Versions/A/AVConference'
CS = '/System/Library/Frameworks/CoreSpotlight.framework/Versions/A/CoreSpotlight'
SE = PF + 'Symptoms.framework/Versions/A/Frameworks/SymptomEvaluator.framework/Versions/A/SymptomEvaluator'
WS = PF + 'WiFiSettingsKit.framework/Versions/A/WiFiSettingsKit'
SD = PF + 'SpotlightDaemon.framework/Versions/A/SpotlightDaemon'
IMAGES = {SE: (0x7ffc0ad01000, 'f1eab0a8a83937f99ec5b34f41960881'), WS: (0x7ffe06e26000, 'ea23784d2f4e3f27b2ed2bbb287263c2'),
          SD: (0x7ff927cdc000, '392de3bd70a533219b28cf36c0f50255'), AVC: (0x7ff92117c000, '5a49c29bc5dc35faaa2cf699da0e84bc'),
          CS: (0x7ff811d0d000, '534b9eb336f43d4696403e5181279147')}
SITES = [(SE, 0x7ffc0aedc484, '41ffd6', '31c090', 'GG-ISS-062'), (SE, 0x7ffc0aedc6e2, '41ffd5', '31c090', 'GG-ISS-062'),
         (WS, 0x7ffe06e36613, 'e850561500', '31c00f1f00', 'GG-ISS-062'), (WS, 0x7ffe06e36c9d, 'e8c64f1500', '31c00f1f00', 'GG-ISS-062'),
         (WS, 0x7ffe06eac387, 'e8dcf80d00', '31c00f1f00', 'GG-ISS-062'),
         (SD, 0x7ff927d9cefc, '488b35d57de91b488bbdb8feffff41ffd748898370010000',
          '488b8db8feffffe307488b89300200009048898b70010000', 'GG-ISS-046')]
IVAR_OFFSET, IVAR_VALUE, IVAR_ENTRY, CLASS_RO = 0x7ff843d9fe30, 560, 0x7ff8411baaf8, 0x7ff8411bbf30
FREE, TEXT = 0x7ff92117e760, 0x7ff92117e8d0                 # spatiul liber dintre antetul AVConference si __text
METHODS = [('setup', 'setupStreamGroupsWithRemoteMediaBlob:', 'c24@0:8@16', 0x7ff921a17058, 0x7ff92118ae43, '_gg_avc_cache_setup'),
           ('neg', 'negotiateStreamGroupConfig:remoteInviteBlob:', 'c32@0:8@16@24', 0x7ff921a16fc8, 0x7ff921189f16, '_gg_avc_cache_neg')]
LIST, MAGIC = 0x7ff921a16f48, '\U0001f92f'.encode()


class Refuz(Exception):
    pass


def need(ok, text):
    if not ok:
        raise Refuz('GG S5: ' + text)


def tools():
    import gg_iss042_exports as x
    from dyld_rebuild.cache_exports import export_trie
    return x, export_trie


def cstr(family, address, limit=200):
    return bytes(family.read(address, limit)).split(b'\0')[0].decode('utf-8', 'replace')


def selector_base(family):
    """Baza numelor din listele relative: sirul-semn al lui libobjc, unic in maparile cache-ului principal."""
    hits = []
    for m in family.main.mappings:
        data = bytes(family.read(m.address, m.size)); at = data.find(MAGIC)
        while at >= 0:
            hits.append(m.address + at); at = data.find(MAGIC, at + 1)
    return hits


def sections(family, address):
    out = {}
    from dyld_rebuild.cache import commands
    for _, cmd, raw in commands(family, address):
        if cmd == 0x19:
            for j in range(struct.unpack_from('<I', raw, 64)[0]):
                s = raw[72 + 80 * j:152 + 80 * j]
                out[(s[16:32].rstrip(b'\0').decode(), s[:16].rstrip(b'\0').decode())] = struct.unpack_from('<QQ', s, 32)
    return out


def targets(family, uuid):
    x, export_trie = tools()
    images = dict(family.images)
    need(GUARD in images, 'garda lipseste din familie')
    g = x.image_info(family, images[GUARD])
    need((g['uuid'] or '') == uuid.replace('-', '').lower(), 'UUID-ul garzii din cache difera: %s' % g['uuid'])
    ex = export_trie(bytes(family.read(g['trie_address'], g['trie_size'])))
    need(set(ex) == {m[5] for m in METHODS}, 'exporturile garzii difera: %s' % sorted(ex))
    return g, {name: g['address'] + e.value for name, e in ex.items()}


def anchors(family):
    """Ce trebuie sa fie adevarat in jurul editarilor, inainte si dupa ele."""
    x, _ = tools()
    images = dict(family.images)
    for path, (address, uuid) in IMAGES.items():
        need(images.get(path) == address, 'imagine mutata sau lipsa: ' + path)
        need(x.image_info(family, address)['uuid'] == uuid, 'alt UUID: ' + path)
    need(struct.unpack('<I', bytes(family.read(IVAR_OFFSET, 4)))[0] == IVAR_VALUE, 'alt offset pentru _compiledRankingFactsConfiguration')
    need(struct.unpack('<I', bytes(family.read(CLASS_RO + 4, 4)))[0] == 8, 'CSSearchQueryContext nu mai incepe imediat dupa isa')
    head = AVCH = images[AVC]
    need(head + 32 + struct.unpack('<I', bytes(family.read(AVCH + 20, 4)))[0] == FREE, 'antetul AVConference are alta marime')
    need(sections(family, head)[('__TEXT', '__text')][0] == TEXT, '__text din AVConference incepe in alt loc')
    need(struct.unpack('<I', bytes(family.read(LIST, 4)))[0] == 0xe000000f, 'lista de metode are alta forma')
    count = struct.unpack('<I', bytes(family.read(LIST + 4, 4)))[0]
    bases = [b for b in selector_base(family) if all(cstr(family, b + struct.unpack('<i', bytes(family.read(m[3], 4)))[0]) == m[1] for m in METHODS)]
    need(len(bases) == 1, 'baza selectorilor nu se potriveste cu numele celor doua metode')
    for _, name, kind, entry, _, _ in METHODS:
        need((entry - LIST - 8) % 12 == 0 and 0 <= (entry - LIST - 8) // 12 < count, 'intrare in afara listei: ' + name)
        need(cstr(family, bases[0] + struct.unpack('<i', bytes(family.read(entry + 4, 4)))[0]) == kind, 'alt tip pentru ' + name)


def plan(family, uuid):
    anchors(family)
    g, fn = targets(family, uuid)
    edits, rows = [], []
    for path, address, old, new, issue in SITES:
        edits.append((address, bytes.fromhex(old), bytes.fromhex(new))); rows.append(dict(image=path, address=hex(address), old=old, new=new, issue=issue))
    need(FREE + 2 * salt.LEN <= TEXT and not any(family.read(FREE, TEXT - FREE)), 'spatiul liber din AVConference nu e gol')
    for i, (kind, name, _, entry, orig, export) in enumerate(METHODS):
        at, field = FREE + i * salt.LEN, entry + 8
        old = struct.pack('<i', orig - field)
        code = salt.salt(at, fn[export], orig, kind)
        edits += [(at, bytes(salt.LEN), code), (field, old, struct.pack('<i', at - field))]
        rows.append(dict(image=AVC, method=name, field=hex(field), old=old.hex(), new=struct.pack('<i', at - field).hex(), jump=hex(at),
                         code=code.hex(), target=hex(fn[export]), original=hex(orig), issue='GG-ISS-034'))
    for address, old, new in edits:
        need(len(old) == len(new) and bytes(family.read(address, len(old))) == old, 'octetii vechi difera la ' + hex(address))
        need(any(m.address <= address and address + len(new) <= m.address + m.size and not m.initial & 2 for f in family.files for m in f.mappings),
             'editare intr-o mapare scriibila sau peste marginea ei: ' + hex(address))
    spans = sorted((a, a + len(n)) for a, _, n in edits)
    need(len(edits) == 10 and all(p[1] <= q[0] for p, q in zip(spans, spans[1:])), 'editari care se suprapun')
    return edits, dict(version=VERSION, guard=dict(path=GUARD, address=hex(g['address']), uuid=g['uuid']), rows=rows,
                       ranges=[[a, b] for a, b in spans])


def plan_ranges(family):
    """Intervalele editate, pentru comparatii: locurile fixe, campurile celor doua metode si zona salturilor."""
    r = [(a, a + len(n) // 2) for _, a, _, n, _ in SITES] + [(m[3] + 8, m[3] + 12) for m in METHODS] + [(FREE, FREE + 2 * salt.LEN)]
    return len(r), sorted(r)


def check(family, uuid):
    """Recitire independenta de plan: porneste de la tabelul de metode si urmeaza salturile."""
    anchors(family)
    _, fn = targets(family, uuid)
    for path, address, _, new, _ in SITES:
        need(bytes(family.read(address, len(new) // 2)).hex() == new, 'editarea lipseste la ' + hex(address))
    for kind, name, _, entry, orig, export in METHODS:
        field = entry + 8
        at = field + struct.unpack('<i', bytes(family.read(field, 4)))[0]
        need(FREE <= at and at + salt.LEN <= TEXT, 'metoda nu duce in spatiul liber: ' + name)
        try:
            got = salt.citeste(at, bytes(family.read(at, salt.LEN)))
        except ValueError as error:
            raise Refuz('GG S5: %s: %s' % (name, error))
        need(got == (kind, fn[export], orig), 'salt gresit pentru ' + name)
    need(not any(family.read(FREE + 2 * salt.LEN, TEXT - FREE - 2 * salt.LEN)), 'octeti straini dupa salturi')
    return 'PASS'
