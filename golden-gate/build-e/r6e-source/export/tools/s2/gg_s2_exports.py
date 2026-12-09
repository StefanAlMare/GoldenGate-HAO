#!/usr/bin/env python3
"""GG etapa 2 (09.12.2026) — redirecționările din trie-urile de exporturi ale cache-ului x86_64, o singură etapă a producătorului.

Generalizează GG-ISS042-R1/tools/gg_iss042_exports.py (care rămâne neschimbat și e importat pentru unelte: image_info, walk,
parse_nodes, serialize, used_ranges, uleb_min) la mai multe biblioteci:
  * Metal (exact ca R6E): _MTLCreateSystemDefaultDevice → _gg_native_default_device, _MTLCopyAllDevices → _gg_native_copy_devices;
    WithObserver NEredirecționat (regresia ISS-051).
  * libsystem_pthread (GG-LEGACY-GL-TSD-GUARD r3, GG-ISS-028): _pthread_key_create → _gg_glpin_pthread_key_create,
    _pthread_key_delete → _gg_glpin_pthread_key_delete. Doar imaginile legate prin trie (din afara cache-ului: driverele GL/CL,
    pluginuri, programe) ajung la gardă; imaginile din cache rămân pe apelurile prelegate. În adaptor, orice destructor din afara
    driverelor GL/CL trece neschimbat; WindowServer = trecere directă.
Pentru fiecare bibliotecă: terminalul fiecărui simbol devine o intrare obișnuită (flags 0) cu offset = (funcția adaptorului) −
(baza bibliotecii); trie-ul se re-serializează cu aceeași structură, crește doar în spațiul nul și nereferit de după el (verificat);
decodarea trebuie să dea exact aceleași exporturi, mai puțin cele redirecționate. Refuză orice abatere.
Folosire:
  verificare fără scriere:  python3 -I -B gg_s2_exports.py --dry-run ISS042_TOOLS PRODUCER_SRC MAIN_CACHE IMAGES SUBCACHES ADAPTER_UUID
  în construire:            import gg_s2_exports as x; x.install(ADAPTER_UUID)   (înaintea lui runpy make)
  verificarea familiei:     python3 -I -B gg_s2_exports.py --readback ISS042_TOOLS PRODUCER_SRC NEW_MAIN REF_MAIN IMAGES SUBCACHES ADAPTER_UUID
"""
import hashlib, json, mmap, shutil, struct, subprocess, sys
from pathlib import Path

VERSION = 'GG-S2-EXPORTS r1 (NATIVE-EXPORTS r1 Metal + GLPIN r3 libsystem_pthread)'
ADAPTER = '/usr/lib/hao/libGGMetalABI.dylib'
TARGETS = {
    '/System/Library/Frameworks/Metal.framework/Versions/A/Metal': {
        '_MTLCreateSystemDefaultDevice': '_gg_native_default_device',
        '_MTLCopyAllDevices': '_gg_native_copy_devices'},
    '/usr/lib/system/libsystem_pthread.dylib': {
        '_pthread_key_create': '_gg_glpin_pthread_key_create',
        '_pthread_key_delete': '_gg_glpin_pthread_key_delete'},
}
X = None   # gg_iss042_exports, legat de install()/main


def _x():
    global X
    if X is None:
        import gg_iss042_exports as mod
        X = mod
    return X


def plan_one(family, path, redirect, a, a_exports, ranges):
    require, uleb, span, commands, export_trie = _x()._mods()
    images = dict(family.images)
    require(path in images, 'biblioteca lipsește din familie: ' + path)
    m = _x().image_info(family, images[path])
    old = bytes(family.read(m['trie_address'], m['trie_size']))
    m_exports = export_trie(old)
    nodes = _x().parse_nodes(old)
    changes, terminals = [], {}
    for sym, wrapper in sorted(redirect.items()):
        e, w = m_exports.get(sym), a_exports.get(wrapper)
        require(e is not None and e.flags == 0, 'export neobișnuit în %s: %s' % (path, sym))
        require(w is not None and w.flags == 0, 'ținta lipsește din adaptor: ' + wrapper)
        target = a['address'] + w.value
        require(target > m['address'], 'adaptorul trebuie să fie după %s (offset pozitiv)' % path)
        value = target - m['address']
        node, _ = _x().walk(old, sym)
        require(node in nodes and node not in terminals, 'nod invalid: ' + sym)
        terminals[node] = _x().uleb_min(0) + _x().uleb_min(value)
        changes.append(dict(library=path, symbol=sym, wrapper=wrapper, old_value=hex(e.value), new_value=hex(value),
                            old_target=hex(m['address'] + e.value), new_target=hex(target)))
    new = _x().serialize(nodes, terminals)
    new += bytes((-len(new)) % 8)
    grow = len(new) - len(old)
    end = m['trie_address'] + len(old); need_end = m['trie_address'] + len(new)
    require(need_end <= m['linkedit_end'], 'trie-ul nou iese din LINKEDIT-ul ' + path)
    clash = [r for r in ranges if r[0] < need_end and r[1] > end]
    require(not clash, 'spațiul de după trie e folosit (%s): %r' % (path, [(hex(x[0]), x[2], x[3]) for x in clash[:3]]))
    require(grow <= 0 or not any(family.read(end, grow)), 'spațiul de după trie nu e nul: ' + path)
    decoded = export_trie(new)
    require(set(decoded) == set(m_exports), 'mulțimea exporturilor s-a schimbat: ' + path)
    for sym, e in m_exports.items():
        d = decoded[sym]
        if sym in redirect:
            require(d.flags == 0 and m['address'] + d.value == a['address'] + a_exports[redirect[sym]].value,
                    'redirecționare decodată greșit: ' + sym)
        else:
            require(d == e, 'export schimbat neintenționat: %s în %s' % (sym, path))
    edits = [(m['trie_address'], old + bytes(max(grow, 0)), new + bytes(max(-grow, 0)))]
    for at, _, size in m['trie_cmds']:
        edits.append((at, struct.pack('<I', size), struct.pack('<I', len(new))))
    rep = dict(library=path, address=hex(m['address']), uuid=m['uuid'], trie_address=hex(m['trie_address']),
               trie_size_old=len(old), trie_size_new=len(new), size_fields=[hex(x[0]) for x in m['trie_cmds']],
               trie_sha256_old=hashlib.sha256(old).hexdigest(), trie_sha256_new=hashlib.sha256(new).hexdigest(),
               redirected=changes, exports_total=len(m_exports), unchanged_exports=len(m_exports) - len(redirect))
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
    edits, libs = [], []
    for path, redirect in TARGETS.items():
        e, r = plan_one(family, path, redirect, a, a_exports, ranges)
        edits += e; libs.append(r)
    return edits, dict(version=VERSION, adapter=dict(address=hex(a['address']), uuid=a['uuid']), libraries=libs)


def apply_stage(manifest, output, adapter_uuid):
    """Ca gg_iss042_exports.apply_stage: familie copiată, editată, re-semnată, manifest nou."""
    from dyld_rebuild.exports import require
    from dyld_rebuild.candidate import CandidateFamily
    from dyld_rebuild.codesign import inspect
    from dyld_rebuild.emit_cache import sign_with_uuid
    from dyld_rebuild.loader_generation import cache_manifest, sha
    from dyld_rebuild.run_inputs import pin
    output = Path(output).resolve(); require(not output.exists(), 'ieșirea etapei GG-S2 trebuie să fie nouă')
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
            require(sha(target) == expected['sha256'], 'intrarea s-a schimbat în timpul etapei GG-S2')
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
    result.update(stage='gg-s2-exports', complete_candidate=False,
                  original_files=[dict(file=f.name, size=f.stat().st_size, sha256=sha(f))
                                  for f in sorted(destination.glob('dyld_shared_cache_x86_64*'))], outputs=[],
                  gg_s2=dict(report, input_manifest=pin(manifest), checked=again, native_acceptance='OPEN'),
                  new_signatures=signatures)
    target = destination / 'build-report.json'
    target.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print('GG S2: exporturi redirecționate: %s' % ', '.join('%s→%s' % (c['symbol'], c['wrapper'])
          for lib in report['libraries'] for c in lib['redirected']), flush=True)
    return pin(target)


def plan_check(family, report):
    require, uleb, span, commands, export_trie = _x()._mods()
    out = []
    for lib in report['libraries']:
        m = _x().image_info(family, dict(family.images)[lib['library']])
        data = bytes(family.read(m['trie_address'], m['trie_size']))
        require(m['trie_size'] == lib['trie_size_new'] and hashlib.sha256(data).hexdigest() == lib['trie_sha256_new'],
                'trie-ul scris diferă de plan: ' + lib['library'])
        ex = export_trie(data)
        for c in lib['redirected']:
            require(hex(m['address'] + ex[c['symbol']].value) == c['new_target'], 'redirecționare pierdută: ' + c['symbol'])
        out.append(dict(library=lib['library'], trie_size=m['trie_size'], trie_sha256=lib['trie_sha256_new']))
    return out


def readback(new_family, ref_family, adapter_uuid):
    """Intervalele pe care verificarea familiei le poate excepta: DOAR trie-urile bibliotecilor din TARGETS (și câmpul datasize
    dacă mărimea s-a schimbat); decodat, fiecare trie nou are exact exporturile referinței, mai puțin cele redirecționate,
    care duc la funcțiile adaptorului NOU."""
    require, uleb, span, commands, export_trie = _x()._mods()
    an = _x().image_info(new_family, dict(new_family.images)[ADAPTER])
    require(an['uuid'].upper().startswith(adapter_uuid.replace('-', '').upper()), 'UUID adaptor neașteptat în familia nouă')
    ex_a = export_trie(bytes(new_family.read(an['trie_address'], an['trie_size'])))
    allowed, redirected, unchanged = [], [], 0
    for path, wanted in TARGETS.items():
        mn = _x().image_info(new_family, dict(new_family.images)[path]); mr = _x().image_info(ref_family, dict(ref_family.images)[path])
        require(mn['address'] == mr['address'] and mn['trie_address'] == mr['trie_address'], path + ' sau trie-ul lui s-a mutat')
        ex_n = export_trie(bytes(new_family.read(mn['trie_address'], mn['trie_size'])))
        ex_r = export_trie(bytes(ref_family.read(mr['trie_address'], mr['trie_size'])))
        require(set(ex_n) == set(ex_r), 'mulțimea exporturilor diferă de referință: ' + path)
        for sym, e in ex_r.items():
            if sym in wanted:
                # referința poate avea deja redirecționarea (Metal în R6E): se cere ținta din adaptorul NOU
                require(ex_n[sym].flags == 0 and mn['address'] + ex_n[sym].value == an['address'] + ex_a[wanted[sym]].value,
                        'redirecționare lipsă sau greșită: ' + sym)
                redirected.append(sym)
            else:
                require(ex_n[sym] == e, 'export schimbat neintenționat: %s în %s' % (sym, path)); unchanged += 1
        allowed.append(dict(what='trie-ul de exporturi ' + path, address=hex(mn['trie_address']),
                            size=max(mn['trie_size'], mr['trie_size'])))
        if mn['trie_size'] != mr['trie_size']:
            allowed += [dict(what='datasize al comenzii de exporturi ' + path, address=hex(at), size=4) for at, _, _ in mn['trie_cmds']]
    return dict(version=VERSION, redirected=sorted(redirected), unchanged=unchanged, allowed_ranges=allowed)


def install(adapter_uuid):
    """Leagă etapa în producător: după swift_conformance.regenerate, înainte de finalize-no-loaders/loaders."""
    _x()
    from dyld_rebuild import swift_conformance
    original = swift_conformance.regenerate
    def regenerate_then_exports(manifest, output, binary=None):
        pinned = original(manifest, output, binary)
        return apply_stage(pinned['path'], Path(output).resolve().parent / 'gg-s2', adapter_uuid)
    swift_conformance.regenerate = regenerate_then_exports


def _family(src, main, images, subs):
    sys.path.insert(0, src)
    from dyld_rebuild.candidate import CandidateFamily
    return CandidateFamily(main, image_count=int(images), subcache_count=int(subs))


if __name__ == '__main__':
    mode, iss042 = sys.argv[1], sys.argv[2]
    sys.path.insert(0, str(Path(iss042).resolve()))
    if mode == '--dry-run':
        _, _, _, src, main, images, subs, uuid = sys.argv
        fam = _family(src, main, images, subs)
        try:
            edits, report = plan(fam, uuid)
            report['edits'] = []
            for a, o, n in edits:
                f, at = fam.locate(a, len(n))
                report['edits'].append(dict(address=hex(a), file=f.path.name, file_offset=hex(at), old_len=len(o), new_len=len(n),
                                            changed_bytes=sum(x != y for x, y in zip(o, n))))
            print(json.dumps(report, indent=1)); print('GG_S2_EXPORTS_DRYRUN=PASS')
        finally:
            fam.close()
    elif mode == '--readback':
        _, _, _, src, new, ref, images, subs, uuid = sys.argv
        a = _family(src, new, images, subs); b = _family(src, ref, images, subs)
        try:
            print(json.dumps(readback(a, b, uuid), indent=1)); print('GG_S2_EXPORTS_READBACK=PASS')
        finally:
            a.close(); b.close()
