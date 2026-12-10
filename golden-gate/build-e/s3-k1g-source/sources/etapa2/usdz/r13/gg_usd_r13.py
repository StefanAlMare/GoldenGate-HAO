#!/usr/bin/env python3
"""GG-USDZ-R13 fapte r1 (09.12.2026, GG-ISS-032) — DOAR CITIRE.

R12: Preview cade (SIGSEGV la 0x10) în HdSceneDelegate::HdSceneDelegate, apelat de CoreUSDEdit
(AppleRTImagingGLEngine) după ce UsdImagingGLEngine a raportat „No renderer plugins found!”. Înainte:
PlugPlugin::_Load (libusd_ms) a deschis biblioteca pluginului (_USDKit_RealityKit, prin forma scurtă) cu
dlopen(cale, RTLD_NOW) și a cerut dlsym(handle, "USDLib_PostPluginLoadCallback"): NULL, deci tipurile pluginului
nu se înregistrează. Sub dyld, dlsym pe un handle dlopen fără RTLD_FIRST caută în imagine ȘI în dependențele ei
(în adâncime, fără legăturile upward); HAO (bundle_sym → guest_lookup) caută doar în imagine și în re-exporturile ei.

Acest script stabilește, din cache-ul arm64e real, cine exportă simbolul:
  1  imaginea pluginului: dependențele, dacă exportă ea însăși simbolul, șirurile plugInfo încorporate
  2  ordinea căutării dyld pentru dlsym(handle) pornind din imagine și primul exportator găsit
  3  toate imaginile din cache care exportă simbolul
  4  fiecare plugInfo.json de pe disc cu RunPostPluginLoadCallback: biblioteca, exportă singură sau prin dependențe
Folosire: gg_usd_r13.py <cache arm64e principal> <director de ieșire>. Scrie doar în directorul de ieșire."""
import json
import os
import struct
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gg_dsc_r8 import Cache, Image, uleb  # noqa: E402

SYM = '_USDLib_PostPluginLoadCallback'
KEY = 'RunPostPluginLoadCallback'
T = '/System/Library/Frameworks/_USDKit_RealityKit.framework/Versions/A/_USDKit_RealityKit'
ROOTS = ['/System/Library/Frameworks', '/System/Library/PrivateFrameworks', '/usr/lib/usd']


def trie_bytes(im):
    if not im.exp or not im.le or not im.exp[1]:
        return b''
    return im.c.read(im.le_addr(im.exp[0]), im.exp[1])


def trie_find(b, sym):
    """('def', flags, adresă relativă) | ('reexport', flags, ordinal, nume) | None"""
    s, node, pos = sym.encode(), 0, 0
    for _ in range(4096):
        if not b or node >= len(b):
            return None
        ts, i = uleb(b, node)
        if pos == len(s):
            if not ts:
                return None
            fl, j = uleb(b, i)
            if fl & 0x08:
                ordn, j = uleb(b, j)
                k = b.index(b'\0', j)
                return ('reexport', fl, ordn, b[j:k].decode('utf-8', 'replace') or sym)
            off, j = uleb(b, j)
            return ('def', fl, off, None)
        i += ts
        n = b[i]
        i += 1
        nxt = None
        for _ in range(n):
            k = b.index(b'\0', i)
            e = b[i:k]
            i = k + 1
            ch, i = uleb(b, i)
            if nxt is None and e and s.startswith(e, pos):
                nxt = (ch, len(e))
        if not nxt:
            return None
        node, pos = nxt[0], pos + nxt[1]
    return None


class Index:
    def __init__(self, c):
        self.c = c
        self.list = c.images()
        self.by_path = {}
        for p, a in self.list:
            self.by_path.setdefault(p, a)
        self.cache = {}

    def image(self, path):
        a = self.by_path.get(path)
        if a is None:
            return None
        if a not in self.cache:
            try:
                self.cache[a] = Image(self.c, path, a)
            except Exception:
                self.cache[a] = None
        return self.cache[a]

    def exports_sym(self, path, sym=SYM, depth=0):
        """(răspuns, cale) — urmează re-exporturile din arbore și LC_REEXPORT_DYLIB, ca dyld"""
        im = self.image(path)
        if im is None or depth > 16:
            return None, None
        try:
            r = trie_find(trie_bytes(im), sym)
        except Exception as e:
            return ('eroare %s' % e,), path
        if r and r[0] == 'def':
            return r, path
        if r and r[0] == 'reexport':
            deps = [d for d in im.deps if d[0] != 'upward']
            if 0 < r[2] <= len(im.deps):
                return self.exports_sym(im.deps[r[2] - 1][1], r[3], depth + 1)
        for kind, dp in im.deps:
            if kind == 'reexport':
                x, w = self.exports_sym(dp, sym, depth + 1)
                if x and x[0] == 'def':
                    return x, w
        return None, None

    def dlsym_order(self, path, limit=4000):
        """dyld4 dlsym(handle) fără RTLD_FIRST: imaginea, apoi dependențele în adâncime, fără upward, fiecare o dată"""
        order, seen = [], set()
        stack = [(path, 0)]
        while stack and len(order) < limit:
            p, d = stack.pop()
            if p in seen:
                continue
            seen.add(p)
            im = self.image(p)
            order.append((p, d, im is not None))
            if im is None:
                continue
            kids = [dp for kind, dp in im.deps if kind != 'upward']
            for dp in reversed(kids):
                if dp not in seen:
                    stack.append((dp, d + 1))
        return order


def canon(path, idx):
    if path in idx.by_path:
        return path
    r = os.path.realpath(path)
    if r in idx.by_path:
        return r
    d, b = os.path.split(path)
    if d.endswith('.framework'):
        for v in ('A', 'B', 'C'):
            q = os.path.join(d, 'Versions', v, b)
            if q in idx.by_path:
                return q
    return None


def plugins_on_disk():
    out = []
    for root in ROOTS:
        for dp, dn, fn in os.walk(root):
            if dp.count('/') - root.count('/') > 7:
                dn[:] = []
                continue
            if 'plugInfo.json' in fn:
                out.append(os.path.join(dp, 'plugInfo.json'))
    return out


def load_plugs(pi):
    try:
        txt = open(pi, encoding='utf-8', errors='replace').read()
    except OSError as e:
        return None, str(e)
    # plugInfo admite comentarii '#': OpenUSD le elimină înainte de parsare
    clean = '\n'.join(l for l in txt.split('\n') if not l.lstrip().startswith('#'))
    try:
        j = json.loads(clean)
    except Exception as e:
        return None, 'json: %s' % e
    return j.get('Plugins', []) if isinstance(j, dict) else [], None


def main():
    t0 = time.time()
    cache, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    rep = open(os.path.join(out, 'r13.txt'), 'w')

    def log(s=''):
        print(s)
        rep.write(s + '\n')
        rep.flush()
    c = Cache(cache)
    idx = Index(c)
    log('GG-USDZ-R13 fapte r1: %s, %d imagini' % (cache, len(idx.list)))

    log('=== 1: imaginea pluginului %s' % T)
    im = idx.image(T)
    if im is None:
        log('  LIPSEȘTE din cache pe cale exactă')
    else:
        log('  la %#x | uuid %s | dependențe %d | arbore de exporturi %s' % (im.base, im.uuid, len(im.deps), im.exp))
        for kind, dp in im.deps:
            log('    dep %-8s %s%s' % (kind, dp, '' if dp in idx.by_path else '  (nu e în cache-ul arm64e)'))
        b = trie_bytes(im)
        r = trie_find(b, SYM)
        log('  exportă ea însăși %s: %s' % (SYM, 'DA %s' % (r,) if r else 'NU'))
        try:
            ex = im.exports()
            hits = [e for e in ex if 'USDLib' in e[0] or 'PostPlugin' in e[0] or 'PluginLoad' in e[0]]
            log('  exporturi: %d; cu USDLib/PostPlugin/PluginLoad: %d %s' % (len(ex), len(hits), ' '.join(e[0] for e in hits[:12])))
        except Exception as e:
            log('  exporturi: eroare %s' % e)
        try:
            sy = [s for s in im.symbols() if 'PostPluginLoad' in s[3] or 'USDLib_' in s[3]]
            log('  tabela de simboluri (globale/importuri) cu PostPluginLoad/USDLib_: %s' % ('; '.join('%s %#x %s' % (k, v, n) for k, v, _, n in sy[:12]) or 'niciuna'))
        except Exception as e:
            log('  tabela de simboluri: eroare %s' % e)
        txt = im.text
        if txt:
            data = c.read(txt[1], txt[2])
            for k in (KEY.encode(), SYM[1:].encode(), b'"LibraryPath"'):
                n = data.count(k)
                log('  __TEXT: %-32s de %d ori' % (k.decode(), n))
            p = data.find(b'"Plugins"')
            if p >= 0:
                st = data.rfind(b'\0', 0, p) + 1
                en = data.find(b'\0', p)
                blob = data[st:en].decode('utf-8', 'replace')
                open(os.path.join(out, 'plugInfo-incorporat.json'), 'w').write(blob)
                try:
                    pl, err = json.loads('\n'.join(l for l in blob.split('\n') if not l.lstrip().startswith('#'))).get('Plugins', []), None
                except Exception as e:
                    pl, err = [], str(e)
                log('  plugInfo încorporat: %d caractere, %d pluginuri %s' % (len(blob), len(pl), err or ''))
                for q in pl:
                    log('    plugin %s | tip %s | LibraryPath %r | %s=%s | tipuri: %s' % (
                        q.get('Name'), q.get('Type'), q.get('LibraryPath'), KEY, q.get(KEY),
                        ', '.join(list((q.get('Info') or {}).get('Types', {}).keys())[:6])))

    log('=== 2: ordinea dyld pentru dlsym(handle) din %s (fără RTLD_FIRST)' % os.path.basename(T))
    order = idx.dlsym_order(T)
    found = []
    for k, (p, d, ok) in enumerate(order):
        r, w = idx.exports_sym(p) if ok else (None, None)
        if r and r[0] == 'def':
            found.append((k, p, d, w, r))
    log('  imagini căutate: %d (în cache: %d)' % (len(order), sum(1 for o in order if o[2])))
    if found:
        for k, p, d, w, r in found[:12]:
            log('    #%d adâncime %d  %s%s  flags %#x' % (k, d, p, '' if w == p else ' (prin re-export din %s)' % w, r[1]))
        log('  PRIMUL GĂSIT (ce întoarce dyld): #%d %s' % (found[0][0], found[0][1]))
    else:
        log('  niciuna dintre aceste imagini nu exportă %s' % SYM)
    with open(os.path.join(out, 'ordine-dlsym.tsv'), 'w') as f:
        for k, (p, d, ok) in enumerate(order):
            f.write('%d\t%d\t%s\t%s\n' % (k, d, 'cache' if ok else 'absent', p))

    log('=== 3: toate imaginile din cache care exportă %s' % SYM)
    allx, seen = [], set()
    for p, a in idx.list:
        if a in seen:
            continue
        seen.add(a)
        im2 = idx.image(p)
        if im2 is None:
            continue
        try:
            r = trie_find(trie_bytes(im2), SYM)
        except Exception:
            continue
        if r:
            allx.append((p, r))
    log('  %d imagini:' % len(allx))
    for p, r in allx[:60]:
        log('    %s  %s' % (p, r[0] if r[0] == 'def' else 'reexport %s' % (r,)))

    log('=== 4: plugInfo.json de pe disc cu %s' % KEY)
    pis = plugins_on_disk()
    rows, bad = [], 0
    for pi in pis:
        pl, err = load_plugs(pi)
        if pl is None:
            bad += 1
            continue
        for q in pl:
            if not q.get(KEY):
                continue
            lp = q.get('LibraryPath') or ''
            base = os.path.dirname(pi)
            if q.get('ResourcePath'):
                base = os.path.normpath(os.path.join(base, '..'))
            lib = os.path.normpath(os.path.join(os.path.dirname(pi), lp)) if lp and not lp.startswith('/') else lp
            cp = canon(lib, idx) if lib else None
            self_r, _ = idx.exports_sym(cp) if cp else (None, None)
            first = None
            if cp and not (self_r and self_r[0] == 'def'):
                for k, (p, d, ok) in enumerate(idx.dlsym_order(cp)):
                    r, w = idx.exports_sym(p) if ok else (None, None)
                    if r and r[0] == 'def':
                        first = (k, p)
                        break
            rows.append((q.get('Name'), pi, lp, cp, bool(self_r and self_r[0] == 'def'), first))
    log('  plugInfo.json citite: %d (necitibile: %d); pluginuri cu %s: %d' % (len(pis), bad, KEY, len(rows)))
    for nm, pi, lp, cp, selfx, first in rows:
        how = 'singură' if selfx else ('DOAR prin dependența #%d %s' % first if first else 'NICĂIERI (nici în dependențe)')
        log('    %s | %s | lib %s → %s | exportă: %s' % (nm, pi, lp, cp or '(nu e în cache)', how))
    log('GG_USDZ_R13_FAPTE=GATA în %.0f s' % (time.time() - t0))


if __name__ == '__main__':
    main()
