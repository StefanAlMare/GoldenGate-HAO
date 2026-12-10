#!/usr/bin/env python3
"""GG etapa 3 (09.12.2026) — GG-LEGACY-GL-TSD-GUARD r5: intrarea gărzii GL prin umbrela libSystem.B (GG-ISS-028/043).

De ce (GG-S2-Garda r1, 09.12 22:36, rapoarte/S2-garda-20261209-223604): pe MacBook libsystem_kernel, libsystem_platform și
libsystem_pthread se încarcă DE PE DISC (/usr/lib/system, volumul sigilat), nu din cache, în toate procesele; dyld nu consultă
deci trie-ul lui libsystem_pthread din cache, iar redirecționarea S2 (GLPIN r4) e inertă: legarea lui pthread_key_create ajunge
la libsystem_pthread de pe disc, în ambele feluri de legare. libSystem.B vine din cache, iar driverele GL (GeForceGLDriver,
libclh: TWOLEVEL, legare clasică) depind doar de /usr/lib/libSystem.B.dylib. dyld caută un simbol întâi în trie-ul PROPRIU al
bibliotecii-țintă (libSystem.B), apoi în bibliotecile re-exportate de ea (libsystem_pthread etc.).

Etapa S3 = etapa S2 NESCHIMBATĂ (gg_s2_exports: Metal 2 ca R6E + libsystem_pthread 2, cea din urmă inertă cât timp biblioteca vine
de pe disc) + DOUĂ EXPORTURI NOI în trie-ul lui libSystem.B: _pthread_key_create → _gg_glpin_pthread_key_create și
_pthread_key_delete → _gg_glpin_pthread_key_delete (adaptorul S2 17B4A9E9, neschimbat). Adaptorul e ÎNAINTEA lui libSystem.B
în cache, deci valoarea exportului = (ținta − baza libSystem.B) mod 2^64 (ULEB pe 10 octeți; dyld adună modulo 2^64, iar
decodorul producătorului acceptă valoarea).
Trie-ul lui libSystem.B (520 B) nu are spațiu nul după el, deci trie-ul nou (aceeași structură + nodurile noi) se scrie în coada
nulă a LINKEDIT-ului (după ultimul interval declarat de ORICARE imagine, aliniat la 16, înaintea sfârșitului segmentului, în
maparea doar-citire; niciun câmp din antetele cache-ului nu indică acolo), iar comanda de exporturi a lui libSystem.B primește
offsetul și mărimea noi. Trie-ul vechi rămâne neatins și nereferit. Refuză orice abatere.
Folosire:
  verificare fără scriere:  python3 -I -B gg_s3_exports.py --dry-run ISS042_TOOLS PRODUCER_SRC MAIN_CACHE IMAGES SUBCACHES ADAPTER_UUID
  în construire:            import gg_s3_exports as x; x.install(ADAPTER_UUID)   (înaintea lui runpy make)
  verificarea familiei:     python3 -I -B gg_s3_exports.py --readback ISS042_TOOLS PRODUCER_SRC NEW_MAIN REF_MAIN IMAGES SUBCACHES ADAPTER_UUID
"""
import hashlib, json, mmap, shutil, struct, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))   # gg_s2_exports stă lângă (GG-ETAPA2/tools)
import gg_s2_exports as s2  # noqa: E402

VERSION = 'GG-S3-EXPORTS r1 (GG-S2-EXPORTS r1 neschimbat + GLPIN r5: libSystem.B, 2 exporturi noi, trie relocat în coada LINKEDIT)'
ADAPTER = s2.ADAPTER
TARGETS = s2.TARGETS
ADD = {'/usr/lib/libSystem.B.dylib': {'_pthread_key_create': '_gg_glpin_pthread_key_create',
                                      '_pthread_key_delete': '_gg_glpin_pthread_key_delete'}}
M64 = (1 << 64) - 1
ALIGN = 16


def _x():
    return s2._x()


def _insert(nodes, symbol, terminal, fresh):
    """Adaugă SYMBOL (bytes) cu TERMINAL în arborele lui parse_nodes; despică o muchie când prefixul e comun doar parțial."""
    require = _x()._mods()[0]
    off, rest = 0, symbol
    while True:
        term, edges = nodes[off]
        if not rest:
            require(not term, 'simbolul există deja în trie: %r' % symbol)
            nodes[off] = (terminal, edges)
            return
        follow = None
        for i, (label, child) in enumerate(edges):
            k = 0
            while k < len(label) and k < len(rest) and label[k] == rest[k]:
                k += 1
            if not k:
                continue
            require(follow is None, 'muchii cu același prim caracter în trie')
            follow = (i, label, child, k)
        if follow is None:
            leaf = fresh(); nodes[leaf] = (terminal, [])
            edges.append((rest, leaf))
            return
        i, label, child, k = follow
        if k == len(label):
            off, rest = child, rest[k:]
            continue
        mid = fresh()
        if k == len(rest):
            nodes[mid] = (terminal, [(label[k:], child)])
        else:
            leaf = fresh(); nodes[leaf] = (terminal, [])
            nodes[mid] = (b'', [(label[k:], child), (rest[k:], leaf)])
        edges[i] = (label[:k], mid)
        return


def _header_pointers(family):
    """Toate valorile de 64 de biți din antetele fișierelor cache-ului (adrese sau offseturi față de bază), pentru a dovedi
    că niciun tabel al cache-ului nu începe în coada folosită."""
    out = []
    for f in family.files:
        data = bytes(f.data[:0x400]) if hasattr(f, 'data') else b''
        mo = struct.unpack_from('<I', data, 16)[0] if len(data) >= 20 else 0
        for o in range(0, min(mo, len(data)) - 7, 4):
            out.append(struct.unpack_from('<Q', data, o)[0])
    return out


def plan_add(family, path, add, a, a_exports, ranges, base):
    require, uleb, span, commands, export_trie = _x()._mods()
    images = dict(family.images)
    require(path in images, 'biblioteca lipsește din familie: ' + path)
    m = _x().image_info(family, images[path])
    old = bytes(family.read(m['trie_address'], m['trie_size']))
    m_exports = export_trie(old)
    nodes = {k: (t, list(e)) for k, (t, e) in _x().parse_nodes(old).items()}
    n = [0]
    def fresh():
        n[0] += 1
        return ('gg-s3', n[0])
    changes = []
    for sym, wrapper in sorted(add.items()):
        require(sym not in m_exports, 'exportul există deja în %s: %s' % (path, sym))
        w = a_exports.get(wrapper)
        require(w is not None and w.flags == 0, 'ținta lipsește din adaptor: ' + wrapper)
        target = a['address'] + w.value
        value = (target - m['address']) & M64
        _insert(nodes, sym.encode(), _x().uleb_min(0) + _x().uleb_min(value), fresh)
        changes.append(dict(library=path, symbol=sym, wrapper=wrapper, value=hex(value), new_target=hex(target),
                            negative_offset=target < m['address']))
    new = _x().serialize(nodes, {})
    new += bytes((-len(new)) % 8)
    decoded = export_trie(new)
    require(set(decoded) == set(m_exports) | set(add), 'mulțimea exporturilor nu e cea veche + cele noi: ' + path)
    for sym, e in m_exports.items():
        require(decoded[sym] == e, 'export schimbat neintenționat: %s în %s' % (sym, path))
    for sym, wrapper in add.items():
        d = decoded[sym]
        require(d.flags == 0 and (m['address'] + d.value) & M64 == a['address'] + a_exports[wrapper].value,
                'export nou decodat greșit: ' + sym)
    # coada LINKEDIT-ului: după ultimul interval declarat de orice imagine din același LINKEDIT
    vm, vmsize, fileoff, filesize = m['linkedit']
    le_end = vm + filesize
    inside = [r for r in ranges if vm <= r[0] < le_end]
    require(inside, 'niciun interval declarat în LINKEDIT-ul ' + path)
    top = max(r[1] for r in inside)
    start = (top + ALIGN - 1) // ALIGN * ALIGN
    end = start + len(new)
    require(end <= le_end, 'trie-ul nou (%d B) nu încape în coada LINKEDIT-ului (%d B liberi)' % (len(new), le_end - start))
    tail = bytes(family.read(top, le_end - top))
    require(not any(tail), 'coada LINKEDIT-ului nu e nulă')
    require(not [r for r in ranges if r[0] < end and r[1] > start], 'coada e declarată de o imagine')
    hp = [v for v in _header_pointers(family) if start <= v < le_end or start <= base + v < le_end]
    require(not hp, 'un câmp din antetele cache-ului indică în coadă: %r' % [hex(v) for v in hp[:4]])
    f, _ = family.locate(start, len(new))
    for mp in f.mappings:
        if mp.address <= start < mp.address + mp.size:
            require(mp.address + mp.size >= end and not mp.initial & 2, 'coada nu e într-o mapare doar-citire')
    new_off = fileoff + (start - vm)
    require(new_off < 1 << 32, 'offsetul nou nu încape pe 32 de biți')
    runtime = new_off - fileoff + vm - m['address']        # ca MachOLoaded::hasExportTrie din dyld
    require(0 < runtime < 1 << 32 and m['address'] + runtime == start, 'offsetul de rulare al trie-ului nu e cel calculat')
    edits = [(start, bytes(len(new)), new)]
    for at, off, size in m['trie_cmds']:
        require(struct.unpack('<I', bytes(family.read(at - 4, 4)))[0] == off, 'câmpul offset al comenzii de exporturi nu e unde trebuie')
        edits.append((at - 4, struct.pack('<I', off), struct.pack('<I', new_off)))
        edits.append((at, struct.pack('<I', size), struct.pack('<I', len(new))))
    rep = dict(library=path, address=hex(m['address']), uuid=m['uuid'], trie_address_old=hex(m['trie_address']),
               trie_address_new=hex(start), trie_size_old=len(old), trie_size_new=len(new), linkedit_end=hex(le_end),
               tail_free_after=le_end - end, export_off_new=hex(new_off), runtime_offset=hex(runtime),
               command_fields=[hex(x[0] - 4) for x in m['trie_cmds']] + [hex(x[0]) for x in m['trie_cmds']],
               trie_sha256_old=hashlib.sha256(old).hexdigest(), trie_sha256_new=hashlib.sha256(new).hexdigest(),
               added=changes, exports_total_old=len(m_exports), exports_total_new=len(decoded))
    return edits, rep


def plan(family, adapter_uuid):
    require, uleb, span, commands, export_trie = _x()._mods()
    images = dict(family.images)
    require(ADAPTER in images, 'adaptorul lipsește din familie')
    a = _x().image_info(family, images[ADAPTER])
    require(a['uuid'] and a['uuid'].upper().startswith(adapter_uuid.replace('-', '').upper()),
            'UUID-ul adaptorului din cache (%s) nu e cel așteptat (%s)' % (a['uuid'], adapter_uuid))
    a_exports = export_trie(bytes(family.read(a['trie_address'], a['trie_size'])))
    ranges = _x().used_ranges(family)
    base = family.main.mappings[0].address
    edits, libs, adds = [], [], []
    for path, redirect in TARGETS.items():
        e, r = s2.plan_one(family, path, redirect, a, a_exports, ranges)
        edits += e; libs.append(r)
    for path, add in ADD.items():
        e, r = plan_add(family, path, add, a, a_exports, ranges, base)
        edits += e; adds.append(r)
    spans = sorted((x[0], x[0] + len(x[2])) for x in edits)
    require(all(p[1] <= q[0] for p, q in zip(spans, spans[1:])), 'editări care se suprapun')
    return edits, dict(version=VERSION, adapter=dict(address=hex(a['address']), uuid=a['uuid']), libraries=libs, added=adds)


def apply_stage(manifest, output, adapter_uuid):
    """Ca gg_s2_exports.apply_stage: familie copiată, editată, re-semnată, manifest nou."""
    from dyld_rebuild.exports import require
    from dyld_rebuild.candidate import CandidateFamily
    from dyld_rebuild.codesign import inspect
    from dyld_rebuild.emit_cache import sign_with_uuid
    from dyld_rebuild.loader_generation import cache_manifest, sha
    from dyld_rebuild.run_inputs import pin
    output = Path(output).resolve(); require(not output.exists(), 'ieșirea etapei GG-S3 trebuie să fie nouă')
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
            require(sha(target) == expected['sha256'], 'intrarea s-a schimbat în timpul etapei GG-S3')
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
        again = plan_check(checked, report)
    finally:
        checked.close()
    result = dict(original); result.pop('main', None); result.pop('files', None)
    result.update(stage='gg-s3-exports', complete_candidate=False,
                  original_files=[dict(file=f.name, size=f.stat().st_size, sha256=sha(f))
                                  for f in sorted(destination.glob('dyld_shared_cache_x86_64*'))], outputs=[],
                  gg_s3=dict(report, input_manifest=pin(manifest), checked=again, native_acceptance='OPEN'),
                  new_signatures=signatures)
    target = destination / 'build-report.json'
    target.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print('GG S3: exporturi redirecționate: %s' % ', '.join('%s→%s' % (c['symbol'], c['wrapper'])
          for lib in report['libraries'] for c in lib['redirected']), flush=True)
    print('GG S3: exporturi noi: %s' % ', '.join('%s:%s→%s' % (Path(c['library']).name, c['symbol'], c['wrapper'])
          for lib in report['added'] for c in lib['added']), flush=True)
    print('GG S3: trie libSystem.B relocat %s → %s (%d → %d B)' % tuple(
          (lambda r: (r['trie_address_old'], r['trie_address_new'], r['trie_size_old'], r['trie_size_new']))(report['added'][0])), flush=True)
    return pin(target)


def plan_check(family, report):
    require, uleb, span, commands, export_trie = _x()._mods()
    out = s2.plan_check(family, report)
    for lib in report['added']:
        m = _x().image_info(family, dict(family.images)[lib['library']])
        data = bytes(family.read(m['trie_address'], m['trie_size']))
        require(hex(m['trie_address']) == lib['trie_address_new'] and m['trie_size'] == lib['trie_size_new'] and
                hashlib.sha256(data).hexdigest() == lib['trie_sha256_new'], 'trie-ul scris diferă de plan: ' + lib['library'])
        ex = export_trie(data)
        for c in lib['added']:
            require(hex((m['address'] + ex[c['symbol']].value) & M64) == c['new_target'], 'export nou pierdut: ' + c['symbol'])
        out.append(dict(library=lib['library'], trie_address=hex(m['trie_address']), trie_size=m['trie_size'],
                        trie_sha256=lib['trie_sha256_new']))
    return out


def readback(new_family, ref_family, adapter_uuid):
    """Ca gg_s2_exports.readback pentru TARGETS (Metal 2, libsystem_pthread 2) + pentru libSystem.B: aceeași adresă; trie-ul vechi
    neatins; trie-ul nou într-o zonă nulă în familia de referință, în afara oricărui interval declarat și înaintea sfârșitului
    LINKEDIT-ului; decodat = exporturile referinței + exact cele 2 noi, spre funcțiile adaptorului NOU; comenzile de încărcare
    diferă de referință DOAR în câmpurile offset/mărime ale comenzii de exporturi."""
    require, uleb, span, commands, export_trie = _x()._mods()
    res = s2.readback(new_family, ref_family, adapter_uuid)
    an = _x().image_info(new_family, dict(new_family.images)[ADAPTER])
    ex_a = export_trie(bytes(new_family.read(an['trie_address'], an['trie_size'])))
    ranges = None
    added = []
    for path, add in ADD.items():
        mn = _x().image_info(new_family, dict(new_family.images)[path])
        mr = _x().image_info(ref_family, dict(ref_family.images)[path])
        require(mn['address'] == mr['address'], path + ' s-a mutat')
        require(mn['linkedit'] == mr['linkedit'], 'LINKEDIT-ul lui %s diferă de referință' % path)
        require(bytes(new_family.read(mr['trie_address'], mr['trie_size'])) == bytes(ref_family.read(mr['trie_address'], mr['trie_size'])),
                'trie-ul vechi al lui %s s-a schimbat' % path)
        vm, _, fileoff, filesize = mr['linkedit']
        if ranges is None:
            ranges = _x().used_ranges(ref_family)
        top = max(r[1] for r in ranges if vm <= r[0] < vm + filesize)
        s, e = mn['trie_address'], mn['trie_address'] + mn['trie_size']
        require(top <= s and e <= vm + filesize, 'trie-ul nou al lui %s nu e în coada LINKEDIT-ului referinței' % path)
        require(not any(bytes(ref_family.read(s, e - s))), 'zona trie-ului nou nu era nulă în referință')
        ex_n = export_trie(bytes(new_family.read(s, e - s)))
        ex_r = export_trie(bytes(ref_family.read(mr['trie_address'], mr['trie_size'])))
        require(set(ex_n) == set(ex_r) | set(add), 'exporturile lui %s nu sunt referința + cele noi' % path)
        for sym, x in ex_r.items():
            require(ex_n[sym] == x, 'export schimbat neintenționat: %s în %s' % (sym, path))
        for sym, wrapper in add.items():
            require(ex_n[sym].flags == 0 and (mn['address'] + ex_n[sym].value) & M64 == an['address'] + ex_a[wrapper].value,
                    'export nou lipsă sau greșit: ' + sym)
            added.append(sym)
        hn, hr = bytes(new_family.read(mn['address'], 32)), bytes(ref_family.read(mr['address'], 32))
        sz = 32 + struct.unpack_from('<I', hr, 20)[0]
        cn, cr = bytes(new_family.read(mn['address'], sz)), bytes(ref_family.read(mr['address'], sz))
        allowed = set()
        for at, _, _ in mn['trie_cmds']:
            allowed |= set(range(at - 4 - mn['address'], at + 4 - mn['address']))
        diff = [i for i in range(sz) if cn[i] != cr[i]]
        require(diff and set(diff) <= allowed, 'comenzile de încărcare ale lui %s diferă în afara câmpurilor de exporturi: %r'
                % (path, [hex(i) for i in diff if i not in allowed][:6]))
        res['allowed_ranges'] += [dict(what='trie-ul nou ' + path, address=hex(s), size=e - s),
                                  dict(what='offset+mărime ale comenzii de exporturi ' + path,
                                       address=hex(mn['trie_cmds'][0][0] - 4), size=8)]
    res['version'] = VERSION
    res['added'] = sorted(added)
    return res


def install(adapter_uuid):
    """Leagă etapa în producător: după swift_conformance.regenerate, înainte de finalize-no-loaders/loaders."""
    _x()
    from dyld_rebuild import swift_conformance
    original = swift_conformance.regenerate
    def regenerate_then_exports(manifest, output, binary=None):
        pinned = original(manifest, output, binary)
        return apply_stage(pinned['path'], Path(output).resolve().parent / 'gg-s3', adapter_uuid)
    swift_conformance.regenerate = regenerate_then_exports


if __name__ == '__main__':
    mode, iss042 = sys.argv[1], sys.argv[2]
    sys.path.insert(0, str(Path(iss042).resolve()))
    if mode == '--dry-run':
        _, _, _, src, main, images, subs, uuid = sys.argv
        fam = s2._family(src, main, images, subs)
        try:
            edits, report = plan(fam, uuid)
            report['edits'] = []
            for a, o, n in edits:
                f, at = fam.locate(a, len(n))
                report['edits'].append(dict(address=hex(a), file=f.path.name, file_offset=hex(at), old_len=len(o), new_len=len(n),
                                            changed_bytes=sum(x != y for x, y in zip(o, n))))
            print(json.dumps(report, indent=1)); print('GG_S3_EXPORTS_DRYRUN=PASS')
        finally:
            fam.close()
    elif mode == '--readback':
        _, _, _, src, new, ref, images, subs, uuid = sys.argv
        a = s2._family(src, new, images, subs); b = s2._family(src, ref, images, subs)
        try:
            print(json.dumps(readback(a, b, uuid), indent=1)); print('GG_S3_EXPORTS_READBACK=PASS')
        finally:
            a.close(); b.close()
