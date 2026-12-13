#!/usr/bin/env python3
# gg_c2n06 · CORE2 · trecerea R2 pe C2N-B (aprobată de proprietar 13.12 06:26) · unealtă de verificare, doar citire.
#   compara VECHI NOU FAMILIE F1 [F2 ...]
#       compară două Cryptex-uri montate (os.dmg C2N-B be2d21b2 și os.dmg nou): singurele diferențe admise sunt exact
#       System/Library/dyld/F1..Fn (conținut, aceeași mărime, același mod/proprietar), iar fiecare F din Cryptex-ul nou trebuie
#       să fie identic cu FAMILIE/F. Orice altă diferență (fișier lipsă, mod, legătură, conținut) => cod 1.
# Cod: 0 = exact diferențele cerute; 1 = altceva; 2 = argumente.
import os, stat as S, sys

KEEP = {'.fseventsd', '.Spotlight-V100', '.Trashes'}

def tree(root):
    out = {}
    for r, ds, fs in os.walk(root):
        rel = os.path.relpath(r, root)
        if rel != '.' and rel.split('/')[0] in KEEP:
            ds[:] = []; continue
        for x in ds + fs:
            q = x if rel == '.' else rel + '/' + x
            if q.split('/')[0] in KEEP: continue
            out[q] = os.lstat(os.path.join(r, x))
    return out

def same(a, b):
    with open(a, 'rb') as x, open(b, 'rb') as y:
        while True:
            p, q = x.read(8 << 20), y.read(8 << 20)
            if p != q: return False
            if not p: return True

def compara(old, new, fam, files):
    a, b = tree(old), tree(new); diffs = []; nbytes = 0
    for q in sorted(set(a) | set(b)):
        if q not in a or q not in b:
            diffs.append((q, 'doar în ' + ('vechi' if q in a else 'nou'))); continue
        x, y = a[q], b[q]
        if (S.S_IFMT(x.st_mode), S.S_IMODE(x.st_mode), x.st_uid, x.st_gid, x.st_size) != \
           (S.S_IFMT(y.st_mode), S.S_IMODE(y.st_mode), y.st_uid, y.st_gid, y.st_size):
            diffs.append((q, 'tip/mod/proprietar/mărime')); continue
        if S.S_ISLNK(x.st_mode):
            if os.readlink(os.path.join(old, q)) != os.readlink(os.path.join(new, q)): diffs.append((q, 'legătură'))
        elif S.S_ISREG(x.st_mode):
            nbytes += x.st_size
            if not same(os.path.join(old, q), os.path.join(new, q)): diffs.append((q, 'conținut'))
    print('cryptex: %d intrări vechi, %d noi, %.1f GB comparați' % (len(a), len(b), nbytes / 1e9))
    for q, why in diffs: print('  diferă: %s (%s)' % (q, why))
    want = sorted(('System/Library/dyld/' + f, 'conținut') for f in files)
    if sorted(diffs) != want:
        print('STOP: diferențele nu sunt exact: ' + ', '.join(files)); return 1
    for f in files:
        if not same(os.path.join(new, 'System/Library/dyld', f), os.path.join(fam, f)):
            print('STOP: %s din Cryptex-ul nou nu e cel din familie' % f); return 1
    print('cryptex: singurele diferențe = %s, identice cu familia ✓' % ' '.join(files)); return 0

def main(a):
    if len(a) >= 5 and a[0] == 'compara': return compara(a[1], a[2], a[3], a[4:])
    print('uz: gg_c2n06.py compara VECHI NOU FAMILIE F1 [F2 ...]', file=sys.stderr); return 2

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
