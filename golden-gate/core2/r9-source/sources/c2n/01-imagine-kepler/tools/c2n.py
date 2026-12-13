#!/usr/bin/env python3
"""GG-CORE2 · C2N · c2n.py R1 · unelte pentru construcția nouă Golden Core 2 pe root patch-ul OCLP Kepler.

Rulează doar pe iMac, cu /opt/local/bin/python3 -I (numai biblioteca standard). Nu atinge P5Q, EFI sau OCLP-ul
instalat pe Tahoe. Fiecare subcomandă tipărește ce a verificat și iese cu 0 doar dacă totul se potrivește.

  artifact --ho HO --map MAP --out OUT
      Artefactul OCLP Core 2: doar fișierele din PSP 2.0.9 cerute de harta Kepler (Metal 3802 + Monterey OpenCL +
      Nvidia Kepler), plus RSRRepair și motorul de instalare OCLP (install-tools). Fiecare fișier copiat trebuie să
      aibă exact SHA-256 înregistrat în build.json-ul sursei HO; dacă OUT există deja, doar îl reverifică.
  check --root SYS --rel REL [--from ROOT RELSRC] [--merge SRC] ... [--subset] [--meta]
      Compară arborele SYS/REL cu cel așteptat: ROOT/RELSRC (dacă e dat), apoi fiecare SRC îmbinat peste el
      (ca rsync -a din OCLP: suprascrie, nu șterge). --subset: doar intrările așteptate; --meta: și mod/uid/gid/flags.
  entries --sys SYS --artifact ART
      Toate intrările hărții, în ordine: Overwrite = arbore identic (fără nimic în plus), Merge = conținut inclus.
  restore --src ROOT --rel REL --sys SYS
      Pune la loc SYS/REL exact ca în ROOT/REL (original Apple): șterge varianta existentă, ditto, metadate
      (proprietar, mod, flags; UF_COMPRESSED rămâne cum l-a pus ditto) copiate intrare cu intrare, apoi verificare completă.
  donor --manifest M --tree T --sys SYS --prefix P
      Pune la loc pachetul Apple Tahoe P din donorul T, cu metadatele din manifest (uid, gid, mod, flags, xattr).
  members KC
      Membrii (identificatorii) unei colecții de kernel x86_64 (MH_FILESET), sortați.
  absent --sys SYS NAME...
      Nicio intrare din System/Library/Extensions nu începe cu vreunul dintre NAME.
  outside --map MAP --list LISTA [--allow PREFIX] ... [--old META --new META]
      Tipărește căile din LISTA care nu sunt sub destinațiile hărții sau sub un PREFIX permis.
"""
import argparse
import hashlib
import json
import os
import shutil
import stat
import struct
import subprocess
import sys

UF_COMPRESSED = 0x20


def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for block in iter(lambda: f.read(1 << 20), b''):
            h.update(block)
    return h.hexdigest()


def entry(path):
    st = os.lstat(path)
    if stat.S_ISLNK(st.st_mode):
        e = {'t': 'l', 'target': os.readlink(path)}
    elif stat.S_ISDIR(st.st_mode):
        e = {'t': 'd'}
    elif stat.S_ISREG(st.st_mode):
        e = {'t': 'f', 'sha': sha(path)}
    else:
        e = {'t': 'o'}
    e.update(mode=stat.S_IMODE(st.st_mode), uid=st.st_uid, gid=st.st_gid,
             flags=getattr(st, 'st_flags', 0) & ~UF_COMPRESSED)
    return e


def inventory(base, key):
    """{cheie: intrare} pentru BASE și tot ce e sub el; cheia lui BASE este KEY, restul KEY/relativ."""
    out = {}
    if not os.path.lexists(base):
        return out
    out[key] = entry(base)
    if os.path.isdir(base) and not os.path.islink(base):
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames.sort()
            for name in sorted(dirnames + filenames):
                p = os.path.join(dirpath, name)
                out[key + '/' + os.path.relpath(p, base)] = entry(p)
    return out


def content(e):
    return {k: e[k] for k in ('t', 'sha', 'target') if k in e}


def meta(e):
    return {k: e[k] for k in ('t', 'sha', 'target', 'mode', 'uid', 'gid', 'flags') if k in e}


def compare(expected, actual, subset=False, use_meta=False, label=''):
    pick = meta if use_meta else content
    bad = []
    for k in sorted(expected):
        if k not in actual:
            bad.append('LIPSĂ      ' + k)
        elif pick(expected[k]) != pick(actual[k]):
            bad.append('DIFERIT    %s  așteptat %s  găsit %s' % (k, pick(expected[k]), pick(actual[k])))
    if not subset:
        for k in sorted(set(actual) - set(expected)):
            bad.append('ÎN PLUS    ' + k)
    for line in bad[:40]:
        print('  ' + label + line)
    if len(bad) > 40:
        print('  %s... încă %d diferențe' % (label, len(bad) - 40))
    return bad


def cmd_check(a):
    rel = a.rel.strip('/')
    expected = {}
    if a.src_from:
        root, relsrc = a.src_from
        relsrc = relsrc.strip('/')
        for k, v in inventory(os.path.join(root, relsrc), rel).items():
            expected[k] = v
    for src in a.merge or []:
        src, dest = (src.split('=', 1) + [rel])[:2] if '=' in src else (src, rel)
        dest = dest.strip('/')
        for k, v in inventory(src.rstrip('/'), dest).items():
            if v['t'] == 'd' and k in expected and expected[k]['t'] == 'd':
                continue
            expected[k] = v
    actual = inventory(os.path.join(a.root, rel), rel)
    bad = compare(expected, actual, subset=a.subset, use_meta=a.meta)
    print('%s: %d intrări așteptate, %d găsite, %d diferențe' % (rel, len(expected), len(actual), len(bad)))
    return 1 if bad else 0


def load_map(art):
    with open(os.path.join(art, 'install-map.json')) as f:
        return json.load(f)


def cmd_entries(a):
    m = load_map(a.artifact)
    expected, roots = {}, []
    for e in m['entries']:
        dest = e['destination'].strip('/')
        src = os.path.join(a.artifact, 'payload', e['support_package_relative_path'])
        if not os.path.lexists(src):
            print('  LIPSĂ în artefact: ' + src)
            return 1
        inv = inventory(src, dest)
        if e['operation'].startswith('Overwrite'):
            for k in [k for k in expected if k == dest or k.startswith(dest + '/')]:
                del expected[k]
            roots.append(dest)
        for k, v in inv.items():
            if v['t'] == 'd' and k in expected and expected[k]['t'] == 'd':
                continue
            expected[k] = v
    actual = {}
    for e in m['entries']:
        dest = e['destination'].strip('/')
        actual.update(inventory(os.path.join(a.sys, dest), dest))
    bad = compare(expected, actual, subset=True)
    for root in roots:
        extra = [k for k in actual if (k == root or k.startswith(root + '/')) and k not in expected]
        for k in extra[:20]:
            print('  ÎN PLUS    ' + k)
        bad += extra
    print('harta %s: %d intrări (%s), %d fișiere/legături/directoare verificate, %d diferențe'
          % (m['name'], len(m['entries']), ' + '.join(m['patchset_order']), len(expected), len(bad)))
    return 1 if bad else 0


def apply_meta(path, uid, gid, mode, flags):
    os.lchown(path, uid, gid)
    if not os.path.islink(path):
        os.chmod(path, mode)
    # R2 (12.12 19:08, GG_C2N_01=FAIL la AppleGVA): bitul UF_COMPRESSED NU se atinge. ditto păstrează compresia APFS
    # a originalului (decmpfs); a scoate bitul expune furculița de date goală, iar fișierul se citește cu 0 octeți.
    # Restul flagurilor se pun exact; comparația ignoră oricum UF_COMPRESSED. Valabil pentru toate restaurările.
    keep = getattr(os.lstat(path), 'st_flags', 0) & UF_COMPRESSED
    try:
        os.lchflags(path, (flags & ~UF_COMPRESSED) | keep)
    except (AttributeError, OSError) as exc:
        raise SystemExit('flags %x pe %s: %s' % (flags, path, exc))


def remove_tree(path):
    if os.path.lexists(path):
        subprocess.run(['/usr/bin/chflags', '-R', 'nouchg,noschg,norestricted', path], check=False)  # R2: -R și -h nu merg împreună pe macOS
        subprocess.run(['/bin/rm', '-rf', path], check=True)
    if os.path.lexists(path):
        raise SystemExit('nu pot șterge ' + path)


def cmd_restore(a):
    rel = a.rel.strip('/')
    src, dst = os.path.join(a.src, rel), os.path.join(a.sys, rel)
    if not os.path.isdir(src):
        raise SystemExit('sursa originală lipsește: ' + src)
    want = inventory(src, rel)
    remove_tree(dst)
    subprocess.run(['/usr/bin/ditto', src, dst], check=True)
    # metadatele, de jos în sus (flags pe director după copii)
    for k in sorted(want, key=lambda k: -k.count('/')):
        e = want[k]
        apply_meta(os.path.join(a.sys, k), e['uid'], e['gid'], e['mode'], e['flags'])
    bad = compare(want, inventory(dst, rel), use_meta=True)
    print('%s: restaurat din original, %d intrări, %d diferențe (conținut + mod/uid/gid/flags)' % (rel, len(want), len(bad)))
    return 1 if bad else 0


def cmd_donor(a):
    prefix = a.prefix.strip('/')
    with open(a.manifest) as f:
        man = json.load(f)
    rows = [e for e in man['entries'] if e['path'] == prefix or e['path'].startswith(prefix + '/')]
    if not rows:
        raise SystemExit('manifestul nu are ' + prefix)
    src, dst = os.path.join(a.tree, prefix), os.path.join(a.sys, prefix)
    if not os.path.isdir(src):
        raise SystemExit('arborele donor lipsește: ' + src)
    for e in rows:
        p = os.path.join(a.tree, e['path'])
        if e['kind'] == 'file' and sha(p) != e['sha256']:
            raise SystemExit('donorul diferă de manifest: ' + e['path'])
    remove_tree(dst)
    subprocess.run(['/usr/bin/ditto', src, dst], check=True)
    for e in sorted(rows, key=lambda e: -e['path'].count('/')):
        p = os.path.join(a.sys, e['path'])
        apply_meta(p, int(e.get('uid', 0)), int(e.get('gid', 0)), int(e['mode'], 8), int(e['flags'], 16))
        for name, value in (e.get('xattrs') or {}).items():
            subprocess.run(['/usr/bin/xattr', '-w', name, value, p], check=True)
    got = inventory(dst, prefix)
    bad = []
    for e in rows:
        g = got.get(e['path'])
        kind = {'file': 'f', 'directory': 'd', 'symlink': 'l'}[e['kind']]
        if g is None or g['t'] != kind or (kind == 'f' and g['sha'] != e['sha256']) or \
                (kind == 'l' and g['target'] != e.get('link_target')) or g['uid'] != int(e.get('uid', 0)) or \
                g['gid'] != int(e.get('gid', 0)) or (kind != 'l' and g['mode'] != int(e['mode'], 8)) or \
                g['flags'] != int(e['flags'], 16) & ~UF_COMPRESSED:
            bad.append(e['path'])
    bad += sorted(set(got) - {e['path'] for e in rows})
    for b in bad[:20]:
        print('  DIFERIT    ' + b)
    print('%s: restaurat din donorul Tahoe %s, %d intrări, %d diferențe' % (prefix, man['origin'].get('build'), len(rows), len(bad)))
    return 1 if bad else 0


def kc_members(path):
    with open(path, 'rb') as f:
        b = f.read()
    magic, cpu, _, ftype, n, _ = struct.unpack_from('<IIIIII', b)
    if (magic, cpu & 0xffffff, ftype) != (0xfeedfacf, 7, 12):
        raise SystemExit('%s: nu este o colecție x86_64 MH_FILESET' % path)
    off, ids = 32, []
    for _ in range(n):
        cmd, size = struct.unpack_from('<II', b, off)
        if cmd == 0x80000035:  # LC_FILESET_ENTRY
            name = struct.unpack_from('<I', b, off + 24)[0]
            ids.append(b[off + name:off + size].split(b'\0', 1)[0].decode())
        off += size
    return sorted(ids)


def cmd_members(a):
    print('\n'.join(kc_members(a.kc)))
    return 0


def cmd_absent(a):
    ext = os.path.join(a.sys, 'System/Library/Extensions')
    found = sorted(n for n in os.listdir(ext) if any(n.startswith(p) for p in a.names))
    for n in found:
        print('  PREZENT    System/Library/Extensions/' + n)
    print('System/Library/Extensions: %d intrări cu prefixele %s' % (len(found), ', '.join(a.names)))
    return 1 if found else 0


def load_meta(path):
    """Liniile meta_tree (./cale|tip|mărime|mod|uid:gid|flags) -> {cale_fără_./: câmpuri}."""
    out = {}
    with open(path) as f:
        for line in f:
            parts = line.rstrip('\n').split('|')
            if len(parts) >= 6:
                q = parts[0][2:] if parts[0].startswith('./') else parts[0].lstrip('/')
                out[q] = parts[1:]
    return out


def cmd_outside(a):
    """Căile din LIST (./cale, una pe linie) care nu sunt sub destinațiile hărții sau sub prefixele --allow.
    R3: un DIRECTOR părinte al unei căi permise care s-a schimbat, la care diferă DOAR mărimea (numărul de intrări:
    s-au scos sau pus copii permiși), nu e o modificare în afara root patch-ului; tip, mod, proprietar și flags trebuie
    să fie identice. Se raportează separat (PĂRINTE), nu se ascunde. Orice altă diferență rămâne în afara."""
    with open(a.map) as f:
        m = json.load(f)
    allowed = [e['destination'].strip('/') for e in m['entries']] + [p.strip('/') for p in a.allow or []]
    old = load_meta(a.old) if a.old else {}
    new = load_meta(a.new) if a.new else {}
    paths, out, parents = [], [], []
    with open(a.list) as f:
        for line in f:
            p = line.rstrip('\n')
            if not p:
                continue
            q = p[2:] if p.startswith('./') else p.lstrip('/')
            if q in ('', '.') or q.split('/', 1)[0].startswith('.'):
                continue  # ./.fseventsd, ./.Spotlight-V100 etc. (sistemul de fișiere, ca în E0)
            paths.append((p, q))
    ok = lambda q: any(q == r or q.startswith(r + '/') for r in allowed)
    changed_allowed = [q for _, q in paths if ok(q)]
    for p, q in paths:
        if ok(q):
            continue
        o, n = old.get(q), new.get(q)
        if o and n and o[0] == n[0] == 'Directory' and o[2:] == n[2:] and o[1] != n[1] and \
                any(c.startswith(q + '/') for c in changed_allowed):
            parents.append('%s (mărime %s -> %s; tip/mod/proprietar/flags identice)' % (p, o[1], n[1]))
            continue
        out.append(p)
    for x in parents:
        sys.stderr.write('PĂRINTE ' + x + '\n')
    if out:  # R4: nimic de raportat = ieșire goală (înainte: o linie goală, citită ca diferență)
        print('\n'.join(out))
    return 0


def ditto(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    subprocess.run(['/usr/bin/ditto', src, dst], check=True)


def cmd_artifact(a):
    with open(os.path.join(a.ho, 'build.json')) as f:
        ho = json.load(f)
    with open(a.map) as f:
        m = json.load(f)
    files = ho['files']
    selected = sorted({e['support_package_relative_path'] for e in m['entries']})
    out = a.out
    fresh = not os.path.exists(out)
    if fresh:
        os.makedirs(os.path.join(out, 'payload'))
        for rel in selected:
            ditto(os.path.join(a.ho, 'payload', rel), os.path.join(out, 'payload', rel))
        ditto(os.path.join(a.ho, 'payload', 'RSRRepair'), os.path.join(out, 'payload', 'RSRRepair'))
        ditto(os.path.join(a.ho, 'install-tools'), os.path.join(out, 'install-tools'))
        shutil.copyfile(a.map, os.path.join(out, 'install-map.json'))
    elif sha(os.path.join(out, 'install-map.json')) != sha(a.map):
        raise SystemExit('artefactul existent are altă hartă decât ' + a.map + ' (nu îl suprascriu)')
    # 1. tot ce e în OUT/payload și OUT/install-tools are exact SHA-ul din build.json-ul sursei
    bad, n = [], 0
    for top in ('payload', 'install-tools'):
        for k, e in inventory(os.path.join(out, top), top).items():
            if e['t'] == 'd':
                continue
            n += 1
            h = files.get(k)
            if h is None:
                bad.append('NEÎNREGISTRAT în sursă: ' + k)
            elif e['t'] == 'f' and h.get('sha256') != e['sha']:
                bad.append('SHA diferit: ' + k)
            elif e['t'] == 'l' and h.get('target') != e['target']:
                bad.append('legătură diferită: ' + k)
    # 2. tot ce înregistrează sursa sub căile selectate există în OUT (nimic lipsă)
    want = [k for k in files if k.startswith('install-tools/') or k == 'payload/RSRRepair' or
            any(k == 'payload/' + r or k.startswith('payload/' + r + '/') for r in selected)]
    for k in want:
        if not os.path.lexists(os.path.join(out, k)):
            bad.append('LIPSĂ: ' + k)
    for b in bad[:30]:
        print('  ' + b)
    print('artefact %s: %d căi din hartă, %d fișiere/legături verificate față de build.json sursă, %d diferențe'
          % (m['name'], len(selected), n, len(bad)))
    if bad:
        return 1
    record = dict(unit='GG-CORE2/C2N/tools/c2n.py artifact', revision=1, label='CORE2',
                  name=m['name'], model=m['model'], patchset_order=m['patchset_order'],
                  derived_from=dict(path=os.path.abspath(a.ho), build_json_sha256=sha(os.path.join(a.ho, 'build.json')),
                                    unit=ho.get('unit'), commit=ho.get('commit')),
                  install_map_sha256=sha(a.map), oclp_source_commit=m['source_commit'],
                  psp_version=m['psp_version'], psp_sha256=m['psp_sha256'],
                  psp_custom_signature=ho['psp_custom_signature'], donor_policy=m['donor_policy'],
                  files={k: ({'type': 'file', 'sha256': e['sha']} if e['t'] == 'f' else
                             {'type': 'symlink', 'target': e['target']})
                         for top in ('payload', 'install-tools')
                         for k, e in inventory(os.path.join(out, top), top).items() if e['t'] != 'd'},
                  validation='FIȘIERE VERIFICATE față de sursă; acceptanța pe P5Q rămâne separată')
    if fresh or not os.path.exists(os.path.join(out, 'build.json')):
        with open(os.path.join(out, 'build.json'), 'w') as f:
            json.dump(record, f, indent=2, ensure_ascii=False)
            f.write('\n')
    else:
        with open(os.path.join(out, 'build.json')) as f:
            old = json.load(f)
        if old.get('files') != record['files']:
            print('  build.json existent diferă de conținutul artefactului')
            return 1
    print('artefact: %s (build.json %s)' % (out, sha(os.path.join(out, 'build.json'))[:16]))
    return 0


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest='cmd', required=True)
    x = s.add_parser('artifact'); x.add_argument('--ho', required=True); x.add_argument('--map', required=True); x.add_argument('--out', required=True)
    x = s.add_parser('check'); x.add_argument('--root', required=True); x.add_argument('--rel', required=True)
    x.add_argument('--from', dest='src_from', nargs=2, metavar=('ROOT', 'RELSRC')); x.add_argument('--merge', action='append')
    x.add_argument('--subset', action='store_true'); x.add_argument('--meta', action='store_true')
    x = s.add_parser('entries'); x.add_argument('--sys', required=True); x.add_argument('--artifact', required=True)
    x = s.add_parser('restore'); x.add_argument('--src', required=True); x.add_argument('--rel', required=True); x.add_argument('--sys', required=True)
    x = s.add_parser('donor'); x.add_argument('--manifest', required=True); x.add_argument('--tree', required=True)
    x.add_argument('--sys', required=True); x.add_argument('--prefix', required=True)
    x = s.add_parser('members'); x.add_argument('kc')
    x = s.add_parser('absent'); x.add_argument('--sys', required=True); x.add_argument('names', nargs='+')
    x = s.add_parser('outside'); x.add_argument('--map', required=True); x.add_argument('--list', required=True)
    x.add_argument('--allow', action='append'); x.add_argument('--old'); x.add_argument('--new')
    a = p.parse_args()
    return {'artifact': cmd_artifact, 'check': cmd_check, 'entries': cmd_entries, 'restore': cmd_restore,
            'donor': cmd_donor, 'members': cmd_members, 'absent': cmd_absent, 'outside': cmd_outside}[a.cmd](a)


if __name__ == '__main__':
    sys.exit(main())
