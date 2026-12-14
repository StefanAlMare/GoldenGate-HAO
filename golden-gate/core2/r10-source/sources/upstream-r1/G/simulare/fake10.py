#!/usr/bin/env python3
# fake10 · simularea GG-C2U-10-P5Q (din fake8, GG-C2U-08) pe Linux: diskutil, mount_apfs, umount, bless, plutil, PlistBuddy, stat (BSD), cp -c, chflags, install
import json, os, sys, uuid, shutil, plistlib, stat as S, subprocess, re
SIM = os.environ['SIM10']; SP = os.path.join(SIM, 'state.json'); TREE = os.path.join(SIM, 'tree')
def load(): return json.load(open(SP))
def save(s): json.dump(s, open(SP, 'w'), indent=1)
tool = os.path.basename(sys.argv[0]); a = sys.argv[1:]
s = load()
VOLS = {'disk3s1': ('System', 'GoldenGate-E-R6'), 'disk3s2': ('Preboot', 'Preboot'), 'disk3s5': ('Data', 'GoldenGate-E-R6 - Data'), 'disk3s3': ('Recovery', 'Recovery')}
BACK = {'disk3s1': 'sys', 'disk3s2': 'pb', 'disk3s5': 'data'}
def fail(m, rc=1): print(m, file=sys.stderr); sys.exit(rc)
if tool == 'diskutil':
    if a[0] == 'info':
        x = a[-1]
        if x == '/': print('   APFS Physical Store:       disk0s2'); sys.exit(0)
        if x in VOLS:
            r, n = VOLS[x]; print('   Volume Name:               %s' % n)
            if r in ('System', 'Data'): print('   APFS Volume Group:         %s' % s['group'])
            mp = s.get('mounted', {}).get(x, ''); print('   Mounted:                   %s' % ('Yes' if mp else 'No')); print('   Mount Point:               %s' % mp); sys.exit(0)
        if x in ('disk1s1', 'disk1s5'):
            print('   Volume Name:               Tahoe'); print('   APFS Volume Group:         1111-TAHOE'); print('   Mount Point:               /'); sys.exit(0)
        fail('unknown ' + x)
    if a[:2] == ['apfs', 'list']:
        c = a[2] if len(a) > 2 else None
        if c in (None, 'disk1'):
            print('+-- Container disk1\n    APFS Physical Store Disk:   disk0s2\n    Capacity Not Allocated:       99999999999 B (99 GB)')
            print('    +-> Volume disk1s1\n    |   APFS Volume Disk (Role):   disk1s1 (System)\n    +-> Volume disk1s5\n    |   APFS Volume Disk (Role):   disk1s5 (Data)')
        if c in (None, 'disk3'):
            print('+-- Container disk3\n    APFS Physical Store Disk:   %s\n    Capacity Not Allocated:       %d B (x GB)' % (s.get('store', 'disk0s6'), s.get('free', 50000000000)))
            for v, (r, n) in VOLS.items(): print('    +-> Volume %s\n    |   APFS Volume Disk (Role):   %s (%s)' % (v, v, r))
        sys.exit(0)
    if a[:2] == ['apfs', 'listSnapshots']:
        sn = [{'SnapshotName': n, 'RootTo': (n == s['rootto'])} for n in s['snaps']]
        print(json.dumps({'Snapshots': sn})); sys.exit(0)
    if a[0] == 'unmount':
        x = a[-1]; m = s.setdefault('mounted', {})
        if x in m:
            if s.get('busy') == x and 'force' not in a: fail('Unmount of %s failed: at least one volume could not be unmounted' % x)
            del m[x]; save(s)
        sys.exit(0)
    if a[0] == 'mount': sys.exit(0)
    fail('diskutil ' + ' '.join(a))
if tool == 'mount_apfs':
    snap = None; i = 0; ro = False
    while i < len(a) and a[i].startswith('-'):
        if a[i] == '-o': ro = 'rdonly' in a[i + 1]; i += 2
        elif a[i] == '-s': snap = a[i + 1]; i += 2
        else: i += 1
    devn, d = a[i], a[i + 1]; v = devn.replace('/dev/', '')
    if v not in BACK: fail('mount_apfs: ' + v)
    if s.get('fail_mount') == v: fail('mount refused')
    if not snap and v in s.get('mounted', {}): fail('mount_apfs: volume could not be mounted: Resource busy')
    src = os.path.join(TREE, 'snaps', snap) if snap else os.path.join(TREE, BACK[v])
    if not os.path.isdir(src): fail('no such snapshot ' + str(snap))
    os.rmdir(d); os.symlink(src, d); sys.exit(0)
if tool == 'umount':
    d = a[-1]
    if os.path.islink(d): os.unlink(d); os.mkdir(d)
    sys.exit(0)
if tool == 'bless':
    if s.get('fail_bless'): sys.exit(3)
    n = 'com.apple.bless.' + str(uuid.uuid4()).upper()
    shutil.copytree(os.path.join(TREE, 'sys'), os.path.join(TREE, 'snaps', n), symlinks=True)
    s['snaps'].append(n); s['rootto'] = n; save(s); print('bless: snapshot', n); sys.exit(0)
if tool == 'plutil':
    if a[0] == '-p':
        d = json.load(open(a[1]))
        for sn in d['Snapshots']:
            print('    {'); print('      "RootTo" => %s' % ('true' if sn['RootTo'] else 'false')); print('      "SnapshotName" => "%s"' % sn['SnapshotName']); print('    }')
        sys.exit(0)
    fail('plutil ' + ' '.join(a))
if tool == 'PlistBuddy':
    cmd, f = a[1], a[2]
    m = re.match(r'(Print|Set|Add) :([^ ]+)(?: (bool) )?(?: ?(\S+))?$', cmd)
    if not m: fail('PlistBuddy cmd ' + cmd)
    op, key, typ, val = m.groups()
    if op == 'Add' and not os.path.exists(f): plistlib.dump({}, open(f, 'wb'))
    if not os.path.exists(f): fail('File Doesn\'t Exist', 1)
    d = plistlib.load(open(f, 'rb')); parts = key.split(':')
    cur = d
    try:
        for p in parts[:-1]: cur = cur[int(p)] if isinstance(cur, list) else cur[p]
        last = parts[-1]
        if op == 'Print':
            v = cur[int(last)] if isinstance(cur, list) else cur[last]
            print('true' if v is True else 'false' if v is False else v); sys.exit(0)
        if op == 'Set':
            if last not in cur: fail('Set: Entry Does Not Exist')
            cur[last] = (val == 'true') if isinstance(cur[last], bool) else val
        if op == 'Add':
            if last in cur: fail('Add: Entry Already Exists')
            cur[last] = (val == 'true') if typ == 'bool' else val
        plistlib.dump(d, open(f, 'wb')); sys.exit(0)
    except (KeyError, IndexError, ValueError): fail('Print: Entry Does Not Exist')
if tool == 'stat':
    if a[0] != '-f': os.execv('/usr/bin/stat', ['stat'] + a)
    fmt = a[1]; rc = 0
    for f in a[2:]:
        try: st = os.lstat(f)
        except OSError: rc = 1; continue
        out = fmt.replace('%Lp', '%o' % S.S_IMODE(st.st_mode)).replace('%u', str(st.st_uid)).replace('%g', str(st.st_gid)).replace('%Sf', '-').replace('%z', str(st.st_size)).replace('%N', f)
        print(out)
    sys.exit(rc)
if tool == 'cp':
    os.execv('/usr/bin/cp', ['cp'] + [x for x in a if x != '-c'])
if tool == 'chflags': sys.exit(0)
if tool == 'install':
    b = []; i = 0
    while i < len(a):
        if a[i] in ('-o', '-g'): b += [a[i], '0']; i += 2
        else: b.append(a[i]); i += 1
    os.execv('/usr/bin/install', ['install'] + b)
fail('fake7: unknown tool ' + tool)
