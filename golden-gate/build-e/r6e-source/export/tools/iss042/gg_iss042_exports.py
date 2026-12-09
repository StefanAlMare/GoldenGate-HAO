#!/usr/bin/env python3
"""GG-ISS042 / GG-METAL-ABI-NATIVE-EXPORTS r1 — exporturile Metal de creare a dispozitivului trec prin adaptorul comun.

De ce: în procesele native, adaptorul libGGMetalABI ajunge doar prin sloturile rețetei (GOT/PATCH) ale apelanților DIN
cache. dyld ignoră __interpose în imaginile din cache, iar un executabil/plugin din afara cache-ului se leagă prin
trie-ul de exporturi al Metal → funcția originală → gg_metal_abi_prepare nu rulează → pe GT 650M driverul citește
descriptorul de pipeline cu structura veche (GG-ISS-042).

Ce face (o singură modificare, în etapa producătorului de după regenerarea conformance-urilor Swift și înainte de
finalizare, apoi re-semnare exact ca etapa conformance):
  * în trie-ul de exporturi al Metal, terminalul fiecărui simbol din REDIRECT devine o intrare obișnuită (flags 0)
    cu offset = (funcția gg_native_* a adaptorului) − (baza Metal). Cache-ul alunecă în bloc, deci offsetul e valid
    la orice slide (aceeași regulă ca intrările GOT pe care le scrie deja producătorul).
  * trie-ul Metal se re-serializează cu ACEEAȘI structură (aceleași noduri, etichete și ordine), doar cu cele 2 terminale
    noi; crește cu câțiva octeți, în spațiul nul și nereferit de după el (verificat). Decodarea completă trebuie să dea
    exact aceleași exporturi, cu excepția celor redirecționate. Câmpul datasize al comenzii de exporturi a Metal crește.
  * nimic altceva din Metal; niciun alt simbol; nimic din adaptor; apelanții din cache rămân pe sloturile existente,
    iar GOT-urile proprii ale adaptorului rămân prelegate spre Metal original.
Refuză orice abatere (UUID adaptor neașteptat, export ne-obișnuit, spațiu insuficient, muchie multiplă, decodare diferită).
Folosire:
  verificare fără scriere:  python3 -I -B gg_iss042_exports.py --dry-run PRODUCER_SRC MAIN_CACHE IMAGES SUBCACHES ADAPTER_UUID
  în construire:            import gg_iss042_exports as x; x.install(ADAPTER_UUID)   (înaintea lui runpy make)
  verificarea familiei:     python3 -I -B gg_iss042_exports.py --readback PRODUCER_SRC NEW_MAIN REF_MAIN IMAGES SUBCACHES ADAPTER_UUID
"""
import hashlib, json, mmap, shutil, struct, subprocess, sys
from pathlib import Path

METAL = '/System/Library/Frameworks/Metal.framework/Versions/A/Metal'
ADAPTER = '/usr/lib/hao/libGGMetalABI.dylib'
REDIRECT = {'_MTLCreateSystemDefaultDevice': '_gg_native_default_device',
            '_MTLCopyAllDevices': '_gg_native_copy_devices'}
# Doar dacă adaptorul exportă învelișul (nu există în G5/BAC8CC00): se redirecționează, altfel se raportează ca neacoperit.
OPTIONAL = {'_MTLCopyAllDevicesWithObserver': '_gg_native_copy_devices_observer'}
VERSION = 'GG-METAL-ABI-NATIVE-EXPORTS r1'


def _mods():
    from dyld_rebuild.exports import require, uleb, span
    from dyld_rebuild.cache import commands
    from dyld_rebuild.cache_exports import export_trie
    return require, uleb, span, commands, export_trie


def uleb_fixed(value, length):
    """ULEB pe exact LENGTH octeți (octeți de continuare nuli permiși; dyld și cititorul producătorului îi acceptă)."""
    out = bytearray()
    for i in range(length):
        byte = value & 127; value >>= 7
        out.append(byte | (128 if i < length - 1 else 0))
    if value:
        raise ValueError('valoarea nu încape în %d octeți ULEB' % length)
    return bytes(out)


def uleb_min(value):
    out = bytearray()
    while True:
        byte = value & 127; value >>= 7
        if value: out.append(byte | 128)
        else: out.append(byte); return bytes(out)


def image_info(family, address):
    require, uleb, span, commands, _ = _mods()
    info = dict(address=address, uuid=None, linkedit=None, trie_cmds=[])
    for at, cmd, raw in commands(family, address):
        if cmd == 0x1b: info['uuid'] = raw[8:24].hex()
        elif cmd == 0x19 and raw[8:24].rstrip(b'\0') == b'__LINKEDIT': info['linkedit'] = struct.unpack_from('<QQQQ', raw, 24)
        elif cmd == 0x80000033:
            off, size = struct.unpack_from('<II', raw, 8); info['trie_cmds'].append((at + 12, off, size))
        elif cmd in (0x22, 0x80000022):
            off, size = struct.unpack_from('<II', raw, 40)
            if size: info['trie_cmds'].append((at + 44, off, size))
    require(info['linkedit'] and info['trie_cmds'] and len({(o, s) for _, o, s in info['trie_cmds']}) == 1,
            'comenzi de exporturi ambigue la ' + hex(address))
    vm, _, fileoff, filesize = info['linkedit']
    _, off, size = info['trie_cmds'][0]
    info['trie_address'] = vm + off - fileoff; info['trie_size'] = size
    info['linkedit_end'] = vm + filesize
    return info


def walk(data, symbol):
    """(offsetul nodului, poziția ULEB a copilului în muchia-părinte, lungimea acelui ULEB) pentru SYMBOL."""
    require, uleb, span, _, _ = _mods()
    offset, rest, edge = 0, symbol, None
    while True:
        size, start = uleb(data, offset)
        if not rest:
            return offset, edge
        pos = start + size; count = data[pos]; pos += 1; nxt = None
        for _ in range(count):
            end = data.index(b'\0', pos); label = data[pos:end].decode(); pos = end + 1
            child, after = uleb(data, pos)
            if label and rest.startswith(label):
                require(nxt is None, 'muchii ambigue pentru ' + symbol); nxt = (label, child, pos, after - pos)
            pos = after
        require(nxt is not None, 'simbol absent din trie: ' + symbol)
        rest = rest[len(nxt[0]):]; offset = nxt[1]; edge = (nxt[2], nxt[3])


def parse_nodes(data):
    """Toate nodurile accesibile: offset -> (terminal, [(etichetă, offset copil)]), în ordinea originală."""
    require, uleb, span, _, _ = _mods()
    nodes, pending = {}, [0]
    while pending:
        off = pending.pop()
        if off in nodes: require(False, 'nod partajat în trie (nu e arbore)')
        size, start = uleb(data, off)
        terminal = bytes(data[start:start + size]); pos = start + size
        count = data[pos]; pos += 1; edges = []
        for _ in range(count):
            end = data.index(b'\0', pos); label = bytes(data[pos:end]); pos = end + 1
            child, pos = uleb(data, pos); edges.append((label, child)); pending.append(child)
        nodes[off] = (terminal, edges)
    return dict(sorted(nodes.items()))


def serialize(nodes, terminals):
    """Re-serializează arborele în aceeași ordine a nodurilor, cu ULEB minime; punct fix pentru offseturi."""
    order = list(nodes)
    body = {o: terminals.get(o, nodes[o][0]) for o in order}
    where = {o: 0 for o in order}
    for _ in range(64):
        pos, changed = 0, False
        for o in order:
            if where[o] != pos: where[o] = pos; changed = True
            t = body[o]; size = len(uleb_min(len(t))) + len(t) + 1
            for label, child in nodes[o][1]:
                size += len(label) + 1 + len(uleb_min(where[child]))
            pos += size
        if not changed: break
    else:
        raise ValueError('punctul fix al trie-ului nu converge')
    out = bytearray()
    for o in order:
        assert len(out) == where[o]
        t = body[o]; out += uleb_min(len(t)) + t + bytes([len(nodes[o][1])])
        for label, child in nodes[o][1]:
            out += label + b'\0' + uleb_min(where[child])
    return bytes(out)


def used_ranges(family):
    """Toate intervalele LINKEDIT declarate de toate imaginile (ca VM), pentru a dovedi că spațiul folosit e liber."""
    require, uleb, span, commands, _ = _mods()
    ranges = []
    for path, addr in family.images:
        cmds = list(commands(family, addr)); le = None
        for _, c, raw in cmds:
            if c == 0x19 and raw[8:24].rstrip(b'\0') == b'__LINKEDIT': le = struct.unpack_from('<QQQQ', raw, 24)
        if not le: continue
        vm, _, fo, _ = le
        def add(o, s, t):
            if s: ranges.append((vm + o - fo, vm + o - fo + s, path, t))
        for _, c, raw in cmds:
            if c == 2:
                so, ns, sto, sts = struct.unpack_from('<IIII', raw, 8); add(so, ns * 16, 'symtab'); add(sto, sts, 'strtab')
            elif c == 0xb:
                v = struct.unpack_from('<18I', raw, 8); add(v[12], v[13] * 4, 'indirect')
            elif c in (0x22, 0x80000022):
                v = struct.unpack_from('<10I', raw, 8)
                for k in range(0, 10, 2): add(v[k], v[k + 1], 'dyld_info')
            elif c in (0x26, 0x29, 0x1d, 0x1e, 0x2b, 0x2e, 0x80000033, 0x80000034, 0x31, 0x32):
                o, s = struct.unpack_from('<II', raw, 8); add(o, s, hex(c))
    return ranges


def plan(family, adapter_uuid):
    """Edițiile exacte (adresă VM, octeți vechi, octeți noi) + raport. Nu scrie nimic."""
    require, uleb, span, commands, export_trie = _mods()
    images = dict(family.images)
    require(METAL in images and ADAPTER in images, 'Metal sau adaptorul lipsesc din familie')
    m, a = image_info(family, images[METAL]), image_info(family, images[ADAPTER])
    require(a['uuid'] and a['uuid'].upper().startswith(adapter_uuid.replace('-', '').upper()),
            'UUID-ul adaptorului din cache (%s) nu e cel așteptat (%s)' % (a['uuid'], adapter_uuid))
    old = bytes(family.read(m['trie_address'], m['trie_size']))
    a_exports = export_trie(bytes(family.read(a['trie_address'], a['trie_size'])))
    m_exports = export_trie(old)
    targets = dict(REDIRECT)
    uncovered = []
    for sym, wrapper in OPTIONAL.items():
        if sym in m_exports and wrapper in a_exports: targets[sym] = wrapper
        elif sym in m_exports: uncovered.append(sym)
    nodes = parse_nodes(old)
    changes, terminals = [], {}
    for sym, wrapper in sorted(targets.items()):
        e, w = m_exports.get(sym), a_exports.get(wrapper)
        require(e is not None and e.flags == 0, 'export Metal neobișnuit: ' + sym)
        require(w is not None and w.flags == 0, 'învelișul lipsește din adaptor: ' + wrapper)
        target = a['address'] + w.value
        require(target > m['address'], 'adaptorul trebuie să fie după Metal (offset pozitiv)')
        value = target - m['address']
        node, _ = walk(old, sym)
        require(node in nodes and node not in terminals, 'nod invalid: ' + sym)
        terminals[node] = uleb_min(0) + uleb_min(value)
        changes.append(dict(symbol=sym, wrapper=wrapper, old_value=hex(e.value), new_value=hex(value),
                            old_target=hex(m['address'] + e.value), new_target=hex(target)))
    new = serialize(nodes, terminals)
    new += bytes((-len(new)) % 8)
    grow = len(new) - len(old)
    end = m['trie_address'] + len(old); need_end = m['trie_address'] + len(new)
    require(need_end <= m['linkedit_end'], 'trie-ul nou iese din LINKEDIT-ul Metal')
    clash = [r for r in used_ranges(family) if r[0] < need_end and r[1] > end]
    require(not clash, 'spațiul de după trie e folosit: %r' % [(hex(x[0]), x[2], x[3]) for x in clash[:3]])
    require(not any(family.read(end, grow)), 'spațiul de după trie nu e nul')
    decoded = export_trie(new)
    require(set(decoded) == set(m_exports), 'mulțimea exporturilor Metal s-a schimbat')
    for sym, e in m_exports.items():
        d = decoded[sym]
        if sym in targets:
            require(d.flags == 0 and m['address'] + d.value == a['address'] + a_exports[targets[sym]].value,
                    'redirecționare decodată greșit: ' + sym)
        else:
            require(d == e, 'export schimbat neintenționat: ' + sym)
    edits = [(m['trie_address'], old + bytes(grow), new)]
    for at, _, size in m['trie_cmds']:
        edits.append((at, struct.pack('<I', size), struct.pack('<I', len(new))))
    report = dict(version=VERSION, metal=dict(address=hex(m['address']), uuid=m['uuid'], trie_address=hex(m['trie_address']),
                  trie_size_old=len(old), trie_size_new=len(new), size_fields=[hex(x[0]) for x in m['trie_cmds']],
                  trie_sha256_old=hashlib.sha256(old).hexdigest(), trie_sha256_new=hashlib.sha256(new).hexdigest()),
                  adapter=dict(address=hex(a['address']), uuid=a['uuid']), redirected=changes, uncovered=uncovered,
                  exports_total=len(m_exports), unchanged_exports=len(m_exports) - len(targets))
    return edits, report


def apply_stage(manifest, output, adapter_uuid):
    """Etapa producătorului: familie copiată, editată, re-semnată (ca swift_conformance.regenerate), manifest nou."""
    from dyld_rebuild.exports import require
    from dyld_rebuild.candidate import CandidateFamily
    from dyld_rebuild.codesign import inspect
    from dyld_rebuild.emit_cache import sign_with_uuid
    from dyld_rebuild.loader_generation import cache_manifest, sha
    from dyld_rebuild.run_inputs import pin
    output = Path(output).resolve(); require(not output.exists(), 'ieșirea GG-ISS042 trebuie să fie nouă')
    main, count, images, pins = cache_manifest(manifest)
    original = json.loads(Path(manifest).read_text())
    family = CandidateFamily(main, image_count=images, subcache_count=count - 1)
    try:
        edits, report = plan(family, adapter_uuid)
        per_file = {}
        for address, old, new in edits:
            f, at = family.locate(address, len(new))
            require(bytes(family.read(address, len(old))) == old, 'octeții vechi diferă la ' + hex(address))
            for mp in f.mappings:
                if mp.address <= address < mp.address + mp.size:
                    require(not mp.initial & 2, 'editare într-o mapare scriibilă')
            per_file.setdefault(f.path.name, []).append((at, new))
        destination = output / 'family'; destination.mkdir(parents=True)
        for f in family.files:
            target = destination / f.path.name
            if subprocess.run(['/bin/cp', '-c', str(f.path), str(target)], capture_output=True).returncode:
                shutil.copyfile(f.path, target)
            expected = next(p for p in pins if Path(p['path']) == f.path)
            require(sha(target) == expected['sha256'], 'intrarea s-a schimbat în timpul etapei GG-ISS042')
        signatures, identities = {}, {}
        for f in [x for x in family.files[1:] if x.path.name in per_file] + [family.main]:
            with (destination / f.path.name).open('r+b') as stream, mmap.mmap(stream.fileno(), 0) as data:
                for at, blob in per_file.get(f.path.name, ()):
                    data[at:at + len(blob)] = blob
                if f is family.main:
                    suboff = struct.unpack_from('<I', data, 392)[0]
                    for i, sub in enumerate(family.files[1:]):
                        if sub.path.name in identities:
                            data[suboff + 56 * i:suboff + 56 * i + 16] = identities[sub.path.name]
                identifier = inspect(data, verify_pages=False)['identifier']
                data[88:104] = bytes(16)
                signatures[f.path.name] = sign_with_uuid(data, identifier, f.mappings[0].size)
                identities[f.path.name] = bytes(data[88:104]); data.flush()
    finally:
        family.close()
    checked = CandidateFamily(destination / main.name, image_count=images, subcache_count=count - 1)
    try:
        again, _ = plan_check(checked, report)
    finally:
        checked.close()
    result = dict(original); result.pop('main', None); result.pop('files', None)
    result.update(stage='gg-iss042-native-exports', complete_candidate=False,
                  original_files=[dict(file=f.name, size=f.stat().st_size, sha256=sha(f))
                                  for f in sorted(destination.glob('dyld_shared_cache_x86_64*'))], outputs=[],
                  gg_iss042=dict(report, input_manifest=pin(manifest), checked=again, native_acceptance='OPEN'),
                  new_signatures=signatures)
    target = destination / 'build-report.json'
    target.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print('GG ISS042: exporturi Metal redirecționate: %s; neacoperite: %s' %
          (', '.join(c['symbol'] for c in report['redirected']), ', '.join(report['uncovered']) or '—'), flush=True)
    return pin(target)


def plan_check(family, report):
    """Pe familia scrisă: trie-ul Metal are exact octeții și mărimea din raport, iar redirecționările se decodează."""
    require, uleb, span, commands, export_trie = _mods()
    m = image_info(family, dict(family.images)[METAL])
    data = bytes(family.read(m['trie_address'], m['trie_size']))
    require(m['trie_size'] == report['metal']['trie_size_new'] and
            hashlib.sha256(data).hexdigest() == report['metal']['trie_sha256_new'], 'trie-ul Metal scris diferă de plan')
    ex = export_trie(data)
    for c in report['redirected']:
        require(hex(m['address'] + ex[c['symbol']].value) == c['new_target'], 'redirecționare pierdută: ' + c['symbol'])
    return dict(trie_size=m['trie_size'], trie_sha256=report['metal']['trie_sha256_new']), True


def readback(new_family, ref_family, adapter_uuid):
    """Ce trebuie să accepte verificarea familiei (R5B/GLPIN) în imaginea Metal, față de familia de referință instalată:
    DOAR octeții trie-ului de exporturi al Metal (același interval VM, aceeași mărime declarată, cu excepția cazului în
    care raportul spune altfel) pot diferi; decodat, trie-ul nou are EXACT aceleași exporturi ca referința, cu aceleași
    valori, mai puțin cele redirecționate, care trebuie să ducă la învelișurile gg_native_* din adaptorul NOU.
    Întoarce intervalul permis, pe care verificarea îl exceptează de la comparația octet cu octet a codului Apple."""
    require, uleb, span, commands, export_trie = _mods()
    mn = image_info(new_family, dict(new_family.images)[METAL]); mr = image_info(ref_family, dict(ref_family.images)[METAL])
    an = image_info(new_family, dict(new_family.images)[ADAPTER])
    require(an['uuid'].upper().startswith(adapter_uuid.replace('-', '').upper()), 'UUID adaptor neașteptat în familia nouă')
    require(mn['address'] == mr['address'] and mn['trie_address'] == mr['trie_address'], 'Metal sau trie-ul lui s-a mutat')
    require(mn['trie_size'] >= mr['trie_size'], 'trie-ul nou e mai mic decât referința')
    ex_n = export_trie(bytes(new_family.read(mn['trie_address'], mn['trie_size'])))
    ex_r = export_trie(bytes(ref_family.read(mr['trie_address'], mr['trie_size'])))
    ex_a = export_trie(bytes(new_family.read(an['trie_address'], an['trie_size'])))
    require(set(ex_n) == set(ex_r), 'mulțimea exporturilor Metal diferă de referință')
    wanted = dict(REDIRECT); wanted.update({k: v for k, v in OPTIONAL.items() if v in ex_a})
    redirected = []
    for sym, e in ex_r.items():
        if sym in wanted:
            require(ex_n[sym].flags == 0 and mn['address'] + ex_n[sym].value == an['address'] + ex_a[wanted[sym]].value,
                    'redirecționare lipsă sau greșită: ' + sym)
            redirected.append(sym)
        else:
            require(ex_n[sym] == e, 'export Metal schimbat neintenționat: ' + sym)
    allowed = [dict(what='trie-ul de exporturi Metal', address=hex(mn['trie_address']), size=max(mn['trie_size'], mr['trie_size']))]
    if mn['trie_size'] != mr['trie_size']:
        allowed += [dict(what='datasize al comenzii de exporturi Metal', address=hex(at), size=4) for at, _, _ in mn['trie_cmds']]
    return dict(version=VERSION, redirected=sorted(redirected), unchanged=len(ex_r) - len(redirected), allowed_ranges=allowed)


def install(adapter_uuid):
    """Leagă etapa în producător: după swift_conformance.regenerate, înainte de finalize-no-loaders/loaders."""
    from dyld_rebuild import swift_conformance
    original = swift_conformance.regenerate
    def regenerate_then_exports(manifest, output, binary=None):
        pinned = original(manifest, output, binary)
        return apply_stage(pinned['path'], Path(output).resolve().parent / 'gg-iss042', adapter_uuid)
    swift_conformance.regenerate = regenerate_then_exports


def _family(src, main, images, subs):
    sys.path.insert(0, src)
    from dyld_rebuild.candidate import CandidateFamily
    return CandidateFamily(main, image_count=int(images), subcache_count=int(subs))


if __name__ == '__main__':
    if sys.argv[1] == '--dry-run':
        _, _, src, main, images, subs, uuid = sys.argv
        fam = _family(src, main, images, subs)
        try:
            edits, report = plan(fam, uuid)
            report['edits'] = [dict(address=hex(a), old_len=len(o), new_len=len(n), changed_bytes=sum(x != y for x, y in zip(o, n)))
                               for a, o, n in edits]
            for a, o, n in edits:
                f, at = fam.locate(a, len(n)); report['edits'].append(dict(address=hex(a), file=f.path.name, file_offset=hex(at)))
            print(json.dumps(report, indent=1)); print('GG_ISS042_DRYRUN=PASS')
        finally:
            fam.close()
    elif sys.argv[1] == '--readback':
        _, _, src, new, ref, images, subs, uuid = sys.argv
        a = _family(src, new, images, subs); b = _family(src, ref, images, subs)
        try:
            print(json.dumps(readback(a, b, uuid), indent=1)); print('GG_ISS042_READBACK=PASS')
        finally:
            a.close(); b.close()
