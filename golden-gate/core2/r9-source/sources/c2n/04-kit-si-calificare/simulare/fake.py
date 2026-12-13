#!/usr/bin/env python3
# Fake macOS disk tools for simulating GG-C2N-05-P5Q.sh. State: $SIMST/state.json; device files $GG_DEVR/r<bsd>.
import json, os, sys, uuid, shutil, subprocess, re, time
ST = os.environ['SIMST']; DEVR = os.environ['GG_DEVR']; TREE = os.environ['SIMTREE']
SP = os.path.join(ST, 'state.json')
def load(): return json.load(open(SP))
def save(s): json.dump(s, open(SP, 'w'), indent=1)
def dev(b): return os.path.join(DEVR, 'r' + b)
def hdr(b):
    try:
        with open(dev(b), 'rb') as f: h = f.read(4096)
        h = h.rstrip(b'\0')
        return json.loads(h) if h.startswith(b'{') else None
    except Exception: return None
def whdr(b, h):
    d = json.dumps(h).encode(); assert len(d) < 4096
    with open(dev(b), 'r+b') as f: f.write(d + b'\0' * (4096 - len(d)))
def part(s, b):
    for p in s['parts']:
        if p['bsd'] == b: return p
def cont_of_part(s, p):  # container disk name if attached
    if p.get('attached') and hdr(p['bsd']): return p['cont']
def find_cont(s, c):
    for p in s['parts']:
        if p.get('attached') and p.get('cont') == c and hdr(p['bsd']): return p
def vols(s, p):  # list of (dev, role, name)
    h = hdr(p['bsd']); c = p['cont']
    return [(f"{c}s{i+1}", v['role'], v['name']) for i, v in enumerate(h['vols'])]
def find_vol(s, v):
    m = re.match(r'(disk\d+)s(\d+)$', v)
    if not m: return None, None
    p = find_cont(s, m.group(1))
    if not p: return None, None
    h = hdr(p['bsd']); i = int(m.group(2)) - 1
    if i >= len(h['vols']): return None, None
    return p, i
def plist(d): print(json.dumps(d))
tool = os.environ.get('FAKE_TOOL') or os.path.basename(sys.argv[0]); a = sys.argv[1:]
s = load() if os.path.exists(SP) else {}
if tool == 'diskutil':
    if a[0] == 'info':
        pl = a[1] == '-plist'; x = a[-1]; d = {}
        if x == '/': d = {'APFSPhysicalStores': [{'APFSPhysicalStore': s['bootstore']}], 'APFSContainerReference': s['bootcont']}
        elif x in s['wholes']: d = {'VirtualOrPhysical': s['wholes'][x], 'DeviceIdentifier': x, 'MediaName': s.get('media', {}).get(x, 'FAKE SSD 1TB'), 'Size': 1000204886016, 'DeviceTreePath': 'IODeviceTree:/PCI0/SATA'}
        elif part(s, x):
            p = part(s, x); d = {'ParentWholeDisk': p['whole'], 'Size': p['size'], 'Content': p['ctype'], 'Internal': True, 'DeviceIdentifier': x, 'VirtualOrPhysical': s['wholes'][p['whole']]}
            c = cont_of_part(s, p)
            if c: d['APFSContainerReference'] = c
            if p['bsd'] == s['bootstore']: d['APFSContainerReference'] = s['bootcont']
            if p.get('mnt'): d['MountPoint'] = p['mnt']
        else:
            p, i = find_vol(s, x)
            if p is None: sys.exit(1)
            h = hdr(p['bsd']); v = h['vols'][i]
            d = {'APFSVolumeGroupID': h['group'], 'VolumeName': v['name'], 'APFSContainerReference': p['cont']}
            mp = s['mounts'].get(x)
            if mp: d['MountPoint'] = mp
        if pl: plist(d)
        else: print('   Mount Point:               ' + d.get('MountPoint', ''))
    elif a[0] == 'apfs' and a[1] == 'list':
        c = a[2]
        if c == s['bootcont']:
            print(f"+-- Container {c} BOOT-CONT-UUID\n    APFS Container Reference:     {c}\n    |   APFS Volume Disk (Role):   {c}s1 (System)\n    |   Name:                      Tahoe (Case-insensitive)\n    |   Snapshot:                  TAHOE-SNAP"); sys.exit(0)
        p = find_cont(s, c)
        if not p: sys.exit(1)
        h = hdr(p['bsd'])
        print(f"+-- Container {c} {h['cuuid']}\n    APFS Container Reference:     {c}\n    Size (Capacity Ceiling):      {p['size']} B\n    Capacity In Use By Volumes:   1000 B\n    Capacity Not Allocated:       2000 B")
        for dv, role, name in vols(s, p):
            print(f"    |   APFS Volume Disk (Role):   {dv} ({role})\n    |   Name:                      {name} (Case-insensitive)")
    elif a[0] == 'apfs' and a[1] == 'listSnapshots':
        v = a[-1]; p, i = find_vol(s, v); h = hdr(p['bsd'])
        if v not in s.get('mounts', {}): sys.exit(1)  # ca macOS: volum nemontat -> ieșire goală
        sn = h['snaps'] if h['vols'][i]['role'] == 'System' else []
        plist({'Snapshots': [{k: x[k] for k in ('RootTo', 'SnapshotName', 'SnapshotUUID') if k in x} for x in sn]})
    elif a[0] in ('mount',):
        x = a[-1]
        p = part(s, x)
        if p:  # EFI
            if os.environ.get('SIM_EFI_FAIL'): sys.exit(1)
            mp = os.path.join(ST, 'mnt-' + x); os.makedirs(mp, exist_ok=True)
            shutil.copytree(os.path.join(TREE, 'efi'), mp, dirs_exist_ok=True); p['mnt'] = mp; save(s); sys.exit(0)
        pv, i = find_vol(s, x)
        if pv is None: sys.exit(1)
        mp = os.path.join(ST, 'mnt-' + x); os.makedirs(mp, exist_ok=True); s['mounts'][x] = mp; save(s)
    elif a[0] == 'unmount':
        x = a[-1]; p = part(s, x)
        if p and p.get('mnt'): shutil.rmtree(p['mnt'], ignore_errors=True); p['mnt'] = ''; save(s); sys.exit(0)
        s['mounts'].pop(x, None); save(s)
    elif a[0] == 'unmountDisk':
        c = a[-1]
        if os.environ.get('SIM_UNMOUNT_FAIL'): print('Unmount failed: busy'); sys.exit(1)
        if os.environ.get('SIM_UNMOUNT_BUSY') and 'force' not in a: print('Unmount failed: busy (fără force)'); sys.exit(1)
        for k in list(s['mounts']):
            if k.startswith(c + 's'): s['mounts'].pop(k)
        save(s)
    elif a[0] == 'eject':
        c = a[-1]; p = find_cont(s, c)
        print('eject nu mai e folosit de scriptul R293 (pe disc-imagine detașează tot discul)'); sys.exit(3)
    else: sys.exit(2)
elif tool == 'ioreg':
    for p in s['parts']:
        print(f'  "Base" = {p["base"]}\n  "Size" = {p["size"]}\n  "Content" = "{p["content"]}"\n  "UUID" = "{p["uuid"]}"\n  "BSD Name" = "{p["bsd"]}"')
elif tool == 'plutil':
    if a[0] == '-extract':
        key, f = a[1], a[-1]; d = json.load(open(f))
        try:
            for k in key.split('.'):
                d = d[int(k)] if isinstance(d, list) else d[k]
        except Exception: sys.exit(1)
        print('true' if d is True else d)
    elif a[0] == '-p':
        d = json.load(open(a[1]))
        for x in d.get('Snapshots', []):
            for k in sorted(x): print(f'  "{k}" => ' + ('true' if x[k] is True else f'"{x[k]}"'))
elif tool == 'asr':
    t = a[a.index('--target') + 1].replace('/dev/', ''); p = part(s, t)
    if os.environ.get('SIM_ASR_FAIL'): print('asr: failed'); sys.exit(1)
    if p.get('attached') and hdr(t) and any(k.startswith(p['cont'] + 's') for k in s['mounts']): print('target busy (volume montate)'); sys.exit(1)
    with open(dev(t), 'r+b') as f: f.seek(4096); f.write(os.urandom(65536))
    whdr(t, {'cuuid': str(uuid.uuid4()).upper(), 'group': str(uuid.uuid4()).upper(), 'snaps': [], 'kind': 'c2nb',
             'vols': [{'role': 'Data', 'name': 'GoldenGate-E-R6 - Data'}, {'role': 'System', 'name': 'GoldenGate-E-R6'}, {'role': 'Preboot', 'name': 'Preboot'}, {'role': 'Recovery', 'name': 'Recovery'}]})
    p['attached'] = True; p['ctype'] = 'Apple_APFS'; save(s); print('\tValidating target...done\nRestore completed successfully.')
elif tool == 'mount_apfs':
    m = a[-1]; v = a[-2].replace('/dev/', ''); p, i = find_vol(s, v)
    if p is None: sys.exit(1)
    h = hdr(p['bsd']); role = h['vols'][i]['role']; os.makedirs(m, exist_ok=True)
    if role == 'System' and h.get('kind') == 'c2nb': subprocess.run(['cp', '-a', os.path.join(TREE, 'sys') + '/.', m])
    if role == 'Preboot' and h.get('kind') == 'c2nb':
        g = os.path.join(m, h['group']); os.makedirs(g, exist_ok=True); subprocess.run(['cp', '-a', os.path.join(TREE, 'pb') + '/.', g])
    s['mounts'][v] = m; s.setdefault('mp2vol', {})[m] = v; save(s)
elif tool == 'umount':
    m = a[-1]
    for x in os.listdir(m): subprocess.run(['rm', '-rf', os.path.join(m, x)])
elif tool == 'bless':
    m = a[a.index('--folder') + 1].replace('/System/Library/CoreServices', '')
    v = s['mp2vol'][m]; p, i = find_vol(s, v); h = hdr(p['bsd'])
    u = str(uuid.uuid4()).upper(); h['snaps'] = [{'SnapshotName': 'com.apple.bless.' + str(uuid.uuid4()).upper(), 'SnapshotUUID': u, 'RootTo': True}]
    whdr(p['bsd'], h)
elif tool == 'sysctl': print('{ sec = %s, usec = 0 } Sat Dec 12' % s['boot'])
elif tool == 'sw_vers': print('26.7.3' if '-productVersion' in a else '25G342')
elif tool in ('caffeinate', 'system_profiler'): pass
elif tool == 'stat':
    fmt = a[a.index('-f') + 1]; f = a[-1]
    try: st = os.stat(f)
    except Exception: sys.exit(1)
    o = fmt.replace('%z', str(st.st_size)).replace('%m', str(int(st.st_mtime))).replace('%i', str(st.st_ino)).replace('%Lp', oct(st.st_mode & 0o7777)[2:]).replace('%u', str(st.st_uid)).replace('%g', str(st.st_gid)).replace('%Sf', '-')
    print(o)
elif tool == 'dd':
    o = dict(x.split('=', 1) for x in a if '=' in x)
    def sz(v): return int(v[:-1]) * {'k': 1024, 'm': 1048576, 'M': 1048576}[v[-1]] if v[-1] in 'kmM' else int(v)
    bs = sz(o.get('bs', o.get('ibs', '512'))); skip = int(o.get('skip', 0)); cnt = int(o['count']) if 'count' in o else None
    fi = open(o['if'], 'rb') if 'if' in o else sys.stdin.buffer
    if 'of' in o:
        fo = open(o['of'], 'r+b' if os.path.exists(o['of']) else 'wb')
    else: fo = sys.stdout.buffer
    if skip: fi.seek(skip * bs)
    n = 0; k = 0
    while cnt is None or k < cnt:
        b = fi.read(bs)
        if not b: break
        fo.write(b); n += len(b); k += 1
    fo.flush()
    sys.stderr.write(f"{n} bytes transferred in 0.1 secs ({n} bytes/sec)\n")
elif tool == 'df':
    if os.environ.get('SIM_DF_SMALL'): print('Filesystem 1K-blocks Used Available\nfake 100 0 1000'); sys.exit(0)
    os.execv('/bin/df', ['df'] + a)
