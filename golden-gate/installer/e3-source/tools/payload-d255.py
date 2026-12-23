"""payload-d255.py: the 27.3 (26C62) hao payload from port-d255/hao (latest HAO d25585f7 + the 37 MBP91 patches + 27.3 data). Attaches read-only, through
release/ownimage (journal OWNIMAGE_JOURNAL), the IPSW's system image and its OS and App cryptexes from
INSTALLER/cache/macos-26C62/userspace/payload, runs tools/hao-image-payload on them with the 27.3 x86_64 cache and the
27.3 interface units, and detaches what it attached. No AOT caches (they are made on the installed system after its
first boot) and no async provider (optional; the 27.2.1 one is bound to 26B131)."""
import os, sys, subprocess
I = '/path/to/installer'
sys.path.insert(0, I + '/R4.1/hao/release'); import ownimage
P = I + '/cache/macos-26C62/userspace/payload'; W = I + '/r2-26c62'
out = os.environ.get('PAYLOAD_OUT') or W + '/payload-d255-26C62'; SRC = os.environ.get('PAYLOAD_SRC') or W + '/port-d255/hao'
held = []
try:
    pts = {}
    for name, img in (('sys', 'filesystem.dmg'), ('os', 'os.dmg'), ('app', 'app.dmg')):
        pt = W + '/mnt-d255-' + name + os.environ.get('PAYLOAD_MNT_SUFFIX', ''); os.makedirs(pt, exist_ok=True)
        held.append(ownimage.attach(P + '/' + img, pt)); pts[name] = pt
    cmd = [SRC + '/tools/hao-image-payload', '--require-dyld-fix', '--x86-cache', W + '/c62/cache',
           '--units', W + '/units-26C62/if', '--units-version', '26C62-gg-local-r1',
           '--cryptex', 'OS=' + pts['os'], '--cryptex', 'App=' + pts['app'], out, pts['sys']]
    print(' '.join(cmd), flush=True)
    env = dict(os.environ, MAKEFLAGS='SWMD_DIR=../../../R4.1/hao/cryptex/swift')
    rc = subprocess.run(cmd, cwd=SRC, env=env).returncode
    print('hao-image-payload rc=%d' % rc, flush=True)
finally:
    for h in reversed(held):
        try: ownimage.release(h)
        except ownimage.Failed as e: print('detach refused: %s' % e, flush=True)
    for name in ('sys', 'os', 'app'):
        pt = W + '/mnt-d255-' + name + os.environ.get('PAYLOAD_MNT_SUFFIX', '')
        if os.path.isdir(pt) and not os.listdir(pt): os.rmdir(pt)
sys.exit(rc if 'rc' in dir() else 1)
