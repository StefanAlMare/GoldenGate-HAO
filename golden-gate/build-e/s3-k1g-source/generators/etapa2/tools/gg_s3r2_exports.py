#!/usr/bin/env python3
"""GG etapa 3 r2 (10.12.2026) — S3 r1 NESCHIMBAT + GG-METAL-COMPILER-GUARD r1 (GG-ISS-052, Vremea / MTLCompilerService).

S3 r1 (gg_s3_exports.py, importat și neschimbat): Metal 2 + libsystem_pthread 2 (etapa S2) + 2 exporturi noi în libSystem.B
(GLPIN r5, trie relocat în coada nulă a LINKEDIT-ului).
r2 adaugă, în trie-ul PROPRIU al fiecărui MTLCompiler din cache (Versions/32023 și Versions/32024):
  * _MTLCodeGenServiceBuildRequest → _gg_mtlc_build_request_32023 / _32024 din adaptorul S3 (offset = (țintă − baza
    bibliotecii) mod 2^64: adaptorul e ÎNAINTEA lor în cache; dyld adună modulo 2^64, ca la libSystem.B în r1);
  * exportul NOU _gg_mtlc_build_request_orig = funcția originală (aceeași valoare ca vechiul _MTLCodeGenServiceBuildRequest),
    prin care garda din adaptor cheamă originalul (dlsym pe imaginea MTLCompiler; libMTLRestore înfășoară doar numele
    MTLCodeGenServiceBuildRequest, deci numele nou trece neschimbat).
Trie-urile MTLCompiler (520 B) nu au spațiu nul după ele, deci se rescriu în coada nulă a LINKEDIT-ului, ca libSystem.B.
Alocarea în coadă e COMUNĂ: fiecare trie plasat devine interval ocupat pentru următorul (două trie-uri relocate în același
LINKEDIT nu se pot suprapune); libSystem.B se plasează primul, exact ca în r1. Trie-urile vechi rămân neatinse și nereferite.
Refuză orice abatere.
Folosire:
  verificare fără scriere:  python3 -I -B gg_s3r2_exports.py --dry-run ISS042_TOOLS PRODUCER_SRC MAIN_CACHE IMAGES SUBCACHES ADAPTER_UUID
  în construire:            import gg_s3r2_exports as x; x.install(ADAPTER_UUID)   (înaintea lui runpy make)
  verificarea familiei:     python3 -I -B gg_s3r2_exports.py --readback ISS042_TOOLS PRODUCER_SRC NEW_MAIN REF_MAIN IMAGES SUBCACHES ADAPTER_UUID
"""
import hashlib, json, mmap, shutil, struct, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))   # gg_s2_exports și gg_s3_exports stau lângă (GG-ETAPA2/tools)
import gg_s2_exports as s2  # noqa: E402
import gg_s3_exports as s3  # noqa: E402

VERSION = 'GG-S3-EXPORTS r2 (S3 r1 neschimbat + GG-METAL-COMPILER-GUARD r1: MTLCompiler 32023/32024, redirecționare + original)'
ADAPTER = s2.ADAPTER
TARGETS = s2.TARGETS
ADD = s3.ADD
MTLC = {'/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32023/MTLCompiler': '_gg_mtlc_build_request_32023',
        '/System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/32024/MTLCompiler': '_gg_mtlc_build_request_32024'}
MTLC_SYM = '_MTLCodeGenServiceBuildRequest'
MTLC_ORIG = '_gg_mtlc_build_request_orig'
M64 = s3.M64
ALIGN = s3.ALIGN


def _x():
    return s2._x()


def _place(family, m, new, ranges, base, path):
    """Locul trie-ului NOU în coada nulă a LINKEDIT-ului imaginii (ca gg_s3_exports.plan_add), după ultimul interval ocupat
    (declarat de orice imagine SAU deja alocat de această etapă). Întoarce (start, offset nou, offset de rulare, edițiile)."""
    require = _x()._mods()[0]
    vm, vmsize, fileoff, filesize = m['linkedit']
    le_end = vm + filesize
    inside = [r for r in ranges if vm <= r[0] < le_end]
    require(inside, 'niciun interval declarat în LINKEDIT-ul ' + path)
    top = max(r[1] for r in inside)
    start = (top + ALIGN - 1) // ALIGN * ALIGN
    end = start + len(new)
    require(end <= le_end, 'trie-ul nou (%d B) nu încape în coada LINKEDIT-ului %s (%d B liberi)' % (len(new), path, le_end - start))
    require(not any(bytes(family.read(top, le_end - top))), 'coada LINKEDIT-ului nu e nulă: ' + path)
    require(not [r for r in ranges if r[0] < end and r[1] > start], 'coada e ocupată: ' + path)
    hp = [v for v in s3._header_pointers(family) if start <= v < le_end or start <= base + v < le_end]
    require(not hp, 'un câmp din antetele cache-ului indică în coadă: %r' % [hex(v) for v in hp[:4]])
    f, _ = family.locate(start, len(new))
    for mp in f.mappings:
        if mp.address <= start < mp.address + mp.size:
            require(mp.address + mp.size >= end and not mp.initial & 2, 'coada nu e într-o mapare doar-citire: ' + path)
    new_off = fileoff + (start - vm)
    require(new_off < 1 << 32, 'offsetul nou nu încape pe 32 de biți: ' + path)
    runtime = new_off - fileoff + vm - m['address']        # ca MachOLoaded::hasExportTrie din dyld
    require(0 < runtime < 1 << 32 and m['address'] + runtime == start, 'offsetul de rulare al trie-ului nu e cel calculat: ' + path)
    edits = [(start, bytes(len(new)), new)]
    for at, off, size in m['trie_cmds']:
        require(struct.unpack('<I', bytes(family.read(at - 4, 4)))[0] == off, 'câmpul offset al comenzii de exporturi nu e unde trebuie: ' + path)
        edits.append((at - 4, struct.pack('<I', off), struct.pack('<I', new_off)))
        edits.append((at, struct.pack('<I', size), struct.pack('<I', len(new))))
    return start, new_off, runtime, le_end, edits


def plan_mtlc(family, path, wrapper, a, a_exports, ranges, base):
    require, uleb, span, commands, export_trie = _x()._mods()
    images = dict(family.images)
    require(path in images, 'biblioteca lipsește din familie: ' + path)
    m = _x().image_info(family, images[path])
    old = bytes(family.read(m['trie_address'], m['trie_size']))
    m_exports = export_trie(old)
    e = m_exports.get(MTLC_SYM)
    require(e is not None and e.flags == 0, 'export neobișnuit sau absent în %s: %s' % (path, MTLC_SYM))
    require(MTLC_ORIG not in m_exports, 'exportul există deja în %s: %s' % (path, MTLC_ORIG))
    w = a_exports.get(wrapper)
    require(w is not None and w.flags == 0, 'ținta lipsește din adaptor: ' + wrapper)
    target = a['address'] + w.value
    value = (target - m['address']) & M64
    original = m['address'] + e.value
    nodes = {k: (t, list(ed)) for k, (t, ed) in _x().parse_nodes(old).items()}
    node, _ = _x().walk(old, MTLC_SYM)
    require(node in nodes and nodes[node][0], 'nod invalid: ' + MTLC_SYM)
    nodes[node] = (_x().uleb_min(0) + _x().uleb_min(value), nodes[node][1])
    n = [0]
    def fresh():
        n[0] += 1
        return ('gg-s3r2', n[0])
    s3._insert(nodes, MTLC_ORIG.encode(), _x().uleb_min(0) + _x().uleb_min(e.value), fresh)
    new = _x().serialize(nodes, {})
    new += bytes((-len(new)) % 8)
    decoded = export_trie(new)
    require(set(decoded) == set(m_exports) | {MTLC_ORIG}, 'mulțimea exporturilor nu e cea veche + originalul: ' + path)
    for sym, x in m_exports.items():
        if sym != MTLC_SYM:
            require(decoded[sym] == x, 'export schimbat neintenționat: %s în %s' % (sym, path))
    d = decoded[MTLC_SYM]
    require(d.flags == 0 and (m['address'] + d.value) & M64 == target, 'redirecționare decodată greșit: ' + path)
    o = decoded[MTLC_ORIG]
    require(o.flags == 0 and m['address'] + o.value == original, 'originalul decodat greșit: ' + path)
    start, new_off, runtime, le_end, edits = _place(family, m, new, ranges, base, path)
    rep = dict(library=path, address=hex(m['address']), uuid=m['uuid'], trie_address_old=hex(m['trie_address']),
               trie_address_new=hex(start), trie_size_old=len(old), trie_size_new=len(new), linkedit_end=hex(le_end),
               tail_free_after=le_end - start - len(new), export_off_new=hex(new_off), runtime_offset=hex(runtime),
               command_fields=[hex(x[0] - 4) for x in m['trie_cmds']] + [hex(x[0]) for x in m['trie_cmds']],
               trie_sha256_old=hashlib.sha256(old).hexdigest(), trie_sha256_new=hashlib.sha256(new).hexdigest(),
               redirected=dict(symbol=MTLC_SYM, wrapper=wrapper, old_value=hex(e.value), new_value=hex(value),
                               old_target=hex(original), new_target=hex(target), negative_offset=target < m['address']),
               original=dict(symbol=MTLC_ORIG, value=hex(e.value), target=hex(original)),
               exports_total_old=len(m_exports), exports_total_new=len(decoded))
    return edits, rep


def plan(family, adapter_uuid):
    require, uleb, span, commands, export_trie = _x()._mods()
    images = dict(family.images)
    require(ADAPTER in images, 'adaptorul lipsește din familie')
    a = _x().image_info(family, images[ADAPTER])
    require(a['uuid'] and a['uuid'].upper().startswith(adapter_uuid.replace('-', '').upper()),
            'UUID-ul adaptorului din cache (%s) nu e cel așteptat (%s)' % (a['uuid'], adapter_uuid))
    a_exports = export_trie(bytes(family.read(a['trie_address'], a['trie_size'])))
    ranges = list(_x().used_ranges(family))
    base = family.main.mappings[0].address
    edits, libs, adds, mtlc = [], [], [], []
    for path, redirect in TARGETS.items():
        e, r = s2.plan_one(family, path, redirect, a, a_exports, ranges)
        edits += e; libs.append(r)
    for path, add in ADD.items():                      # libSystem.B întâi: exact plasarea din r1
        e, r = s3.plan_add(family, path, add, a, a_exports, ranges, base)
        edits += e; adds.append(r)
        s = int(r['trie_address_new'], 16); ranges.append((s, s + r['trie_size_new'], path, 'gg-s3 trie nou'))
    for path, wrapper in MTLC.items():
        e, r = plan_mtlc(family, path, wrapper, a, a_exports, ranges, base)
        edits += e; mtlc.append(r)
        s = int(r['trie_address_new'], 16); ranges.append((s, s + r['trie_size_new'], path, 'gg-s3r2 trie nou'))
    spans = sorted((x[0], x[0] + len(x[2])) for x in edits)
    require(all(p[1] <= q[0] for p, q in zip(spans, spans[1:])), 'editări care se suprapun')
    return edits, dict(version=VERSION, adapter=dict(address=hex(a['address']), uuid=a['uuid']), libraries=libs, added=adds, mtlc=mtlc)


def plan_check(family, report):
    require, uleb, span, commands, export_trie = _x()._mods()
    out = s3.plan_check(family, report)
    for lib in report['mtlc']:
        m = _x().image_info(family, dict(family.images)[lib['library']])
        data = bytes(family.read(m['trie_address'], m['trie_size']))
        require(hex(m['trie_address']) == lib['trie_address_new'] and m['trie_size'] == lib['trie_size_new'] and
                hashlib.sha256(data).hexdigest() == lib['trie_sha256_new'], 'trie-ul scris diferă de plan: ' + lib['library'])
        ex = export_trie(data)
        require(hex((m['address'] + ex[MTLC_SYM].value) & M64) == lib['redirected']['new_target'], 'redirecționare pierdută: ' + lib['library'])
        require(hex(m['address'] + ex[MTLC_ORIG].value) == lib['original']['target'], 'originalul pierdut: ' + lib['library'])
        out.append(dict(library=lib['library'], trie_address=hex(m['trie_address']), trie_size=m['trie_size'],
                        trie_sha256=lib['trie_sha256_new']))
    return out


def apply_stage(manifest, output, adapter_uuid):
    """Ca gg_s3_exports.apply_stage (familie copiată, editată, re-semnată, manifest nou), cu planul r2."""
    from dyld_rebuild.exports import require
    from dyld_rebuild.candidate import CandidateFamily
    from dyld_rebuild.codesign import inspect
    from dyld_rebuild.emit_cache import sign_with_uuid
    from dyld_rebuild.loader_generation import cache_manifest, sha
    from dyld_rebuild.run_inputs import pin
    output = Path(output).resolve(); require(not output.exists(), 'ieșirea etapei GG-S3 r2 trebuie să fie nouă')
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
            require(sha(target) == expected['sha256'], 'intrarea s-a schimbat în timpul etapei GG-S3 r2')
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
    result.update(stage='gg-s3r2-exports', complete_candidate=False,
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
    for r in report['mtlc']:
        v = r['library'].split('/Versions/')[1].split('/')[0]
        print('GG S3: MTLCompiler %s: %s→%s + %s (original %s); trie relocat %s → %s (%d → %d B)' % (
              v, MTLC_SYM, r['redirected']['wrapper'], MTLC_ORIG, r['original']['target'], r['trie_address_old'],
              r['trie_address_new'], r['trie_size_old'], r['trie_size_new']), flush=True)
    return pin(target)


def readback(new_family, ref_family, adapter_uuid):
    """gg_s3_exports.readback (Metal 2, libsystem_pthread 2, libSystem.B 2 noi) + pentru fiecare MTLCompiler: aceeași adresă și
    același LINKEDIT ca referința; trie-ul vechi neatins; trie-ul nou într-o zonă nulă a referinței, după toate intervalele
    declarate, înaintea sfârșitului LINKEDIT-ului; decodat = exporturile referinței, cu _MTLCodeGenServiceBuildRequest spre garda
    adaptorului NOU și + _gg_mtlc_build_request_orig = valoarea veche; comenzile de încărcare diferă de referință DOAR în
    offsetul și mărimea comenzii de exporturi."""
    require, uleb, span, commands, export_trie = _x()._mods()
    res = s3.readback(new_family, ref_family, adapter_uuid)
    an = _x().image_info(new_family, dict(new_family.images)[ADAPTER])
    ex_a = export_trie(bytes(new_family.read(an['trie_address'], an['trie_size'])))
    ranges = _x().used_ranges(ref_family)
    placed, mtlc = [], []
    for path, wrapper in MTLC.items():
        mn = _x().image_info(new_family, dict(new_family.images)[path])
        mr = _x().image_info(ref_family, dict(ref_family.images)[path])
        require(mn['address'] == mr['address'], path + ' s-a mutat')
        require(mn['linkedit'] == mr['linkedit'], 'LINKEDIT-ul lui %s diferă de referință' % path)
        require(bytes(new_family.read(mr['trie_address'], mr['trie_size'])) == bytes(ref_family.read(mr['trie_address'], mr['trie_size'])),
                'trie-ul vechi al lui %s s-a schimbat' % path)
        vm, _, fileoff, filesize = mr['linkedit']
        top = max(r[1] for r in ranges if vm <= r[0] < vm + filesize)
        s, e = mn['trie_address'], mn['trie_address'] + mn['trie_size']
        require(top <= s and e <= vm + filesize, 'trie-ul nou al lui %s nu e în coada LINKEDIT-ului referinței' % path)
        require(not any(bytes(ref_family.read(s, e - s))), 'zona trie-ului nou nu era nulă în referință: ' + path)
        require(not [p for p in placed if p[0] < e and p[1] > s], 'trie-ul nou al lui %s se suprapune cu alt trie relocat' % path)
        placed.append((s, e))
        ex_n = export_trie(bytes(new_family.read(s, e - s)))
        ex_r = export_trie(bytes(ref_family.read(mr['trie_address'], mr['trie_size'])))
        require(set(ex_n) == set(ex_r) | {MTLC_ORIG}, 'exporturile lui %s nu sunt referința + originalul' % path)
        for sym, x in ex_r.items():
            if sym != MTLC_SYM:
                require(ex_n[sym] == x, 'export schimbat neintenționat: %s în %s' % (sym, path))
        require(ex_n[MTLC_SYM].flags == 0 and (mn['address'] + ex_n[MTLC_SYM].value) & M64 == an['address'] + ex_a[wrapper].value,
                'redirecționarea %s lipsă sau greșită în %s' % (MTLC_SYM, path))
        require(ex_n[MTLC_ORIG].flags == 0 and ex_n[MTLC_ORIG].value == ex_r[MTLC_SYM].value,
                'originalul %s lipsă sau greșit în %s' % (MTLC_ORIG, path))
        hr = bytes(ref_family.read(mr['address'], 32))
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
        mtlc.append(dict(library=path, redirected=MTLC_SYM, wrapper=wrapper, original=MTLC_ORIG,
                         original_target=hex(mr['address'] + ex_r[MTLC_SYM].value), trie=hex(s), trie_size=e - s))
    res['version'] = VERSION
    res['mtlc'] = mtlc
    return res


def install(adapter_uuid):
    """Leagă etapa în producător: după swift_conformance.regenerate, înainte de finalize-no-loaders/loaders."""
    _x()
    from dyld_rebuild import swift_conformance
    original = swift_conformance.regenerate
    def regenerate_then_exports(manifest, output, binary=None):
        pinned = original(manifest, output, binary)
        return apply_stage(pinned['path'], Path(output).resolve().parent / 'gg-s3r2', adapter_uuid)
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
            print(json.dumps(report, indent=1)); print('GG_S3R2_EXPORTS_DRYRUN=PASS')
        finally:
            fam.close()
    elif mode == '--readback':
        _, _, _, src, new, ref, images, subs, uuid = sys.argv
        a = s2._family(src, new, images, subs); b = s2._family(src, ref, images, subs)
        try:
            print(json.dumps(readback(a, b, uuid), indent=1)); print('GG_S3R2_EXPORTS_READBACK=PASS')
        finally:
            a.close(); b.close()
