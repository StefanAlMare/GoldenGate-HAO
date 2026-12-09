#!/usr/bin/env python3
"""GG-R5B pack — os.dmg nou pentru Cryptex, cu familia x86_64 construită (adaptorul G5). Rulează ca root, pe iMac.

Exact ca R7R5R1 (care a dat perechea instalată f6812d1a) și ca fold.install din producătorul R7R4, fără Preboot și
fără retragere de rădăcini: baza = os.dmg Apple 2f4acd99 (aceeași bază ca la R7R5R1); cod upstream nemodificat:
cryptex.py (new_image, image_mount, replace_tree, compact_image, seal_image), fold.py (load_artifact, match_input,
replace_cache), cache_pages.resign_file (pagini 4 KiB, doar dacă trebuie), swift_refs.verify.
Citire înapoi: toate intrările din afara familiei x86_64 identice cu baza (tip, mod, proprietar, conținut, legături);
familia x86_64 din imagine identică octet cu octet cu familia construită (sau re-semnată, raportat); sigilată; SHA-256.
Folosire: python3.14 -I -B -u gg_r5b_pack.py PRODUCER BAZA_os.dmg FAMILIE STAGE RAPORT.json
"""
import hashlib
import json
import os
from pathlib import Path
import stat
import sys
import time

PRODUCER, BASE_DMG, FAMILY, STAGE, REPORT = (Path(a).resolve() for a in sys.argv[1:6])
sys.path.insert(0, str(PRODUCER / 'patches/golden-gate-userspace/src'))
sys.path.insert(0, str(PRODUCER / 'patches/golden-gate-shared-cache/src'))
from cryptex import CRYPTEX_KEEP, compact_image, image_mount, logical_size, new_image, replace_tree, seal_image  # noqa: E402
import fold  # noqa: E402
from cache_pages import resign_file  # noqa: E402
import swift_refs  # noqa: E402

DYLD = 'System/Library/dyld'
PREFIX = 'dyld_shared_cache_x86_64'
rec = dict(schema=1, kind='GG-R5B/pack', producer=str(PRODUCER), base=str(BASE_DMG), family=str(FAMILY))
T0 = time.monotonic()


def log(text):
    print(f'  [{time.monotonic() - T0:6.0f} s] {text}', flush=True)


def save():
    REPORT.write_text(json.dumps(rec, indent=2, sort_keys=True) + '\n')
    os.chmod(REPORT, 0o644)


def need(ok, text):
    if not ok:
        rec['verdict'] = 'FAIL'
        rec['reason'] = text
        save()
        print('GG_R5B_PACK=FAIL ' + text, flush=True)
        sys.exit(1)


def same_bytes(a, b):
    if a.stat().st_size != b.stat().st_size:
        return False
    with open(a, 'rb') as x, open(b, 'rb') as y:
        while True:
            p, q = x.read(8 << 20), y.read(8 << 20)
            if p != q:
                return False
            if not p:
                return True


def tree(root):
    out = {}
    for folder, dirs, names in os.walk(root):
        rel_folder = os.path.relpath(folder, root)
        for name in dirs + names:
            rel = name if rel_folder == '.' else rel_folder + '/' + name
            if rel.split('/')[0] in CRYPTEX_KEEP:
                continue
            out[rel] = os.lstat(os.path.join(folder, name))
    return out


def readback(base, new, files, resigned):
    a, b = tree(base), tree(new)
    cache = {DYLD + '/' + n for n in files}
    # familia x86_64 a bazei e înlocuită integral: familia construită poate avea alt număr de subcache-uri
    # (R7R4R1 instalată și aceasta: .01-.08; baza Apple: .01-.06), deci un fișier al familiei există doar în
    # imaginea nouă, iar unul al bazei care nu mai e în familie lipsește din ea. Ambele cazuri sunt așteptate.
    old_family = {rel for rel in a if rel.startswith(DYLD + '/' + PREFIX)}
    main = DYLD + '/' + PREFIX
    diffs, flags, checked, content = [], 0, 0, 0
    for rel in sorted(set(a) | set(b)):
        if rel in cache and rel not in a and rel in b:
            sb, ref = b[rel], a.get(main)
            checked += 1
            key = lambda s: (stat.S_IFMT(s.st_mode), stat.S_IMODE(s.st_mode), s.st_uid, s.st_gid)
            if ref is None or not stat.S_ISREG(sb.st_mode) or key(sb) != key(ref):
                diffs.append(dict(path=rel, reason='subcache nou: tip/mod/proprietar diferit de cache-ul principal al bazei'))
            elif rel.rsplit('/', 1)[1] not in resigned and not same_bytes(FAMILY / rel.rsplit('/', 1)[1], new / rel):
                diffs.append(dict(path=rel, reason='diferă de familia construită'))
            continue
        if rel in old_family and rel not in cache and rel not in b:
            continue
        if rel not in a or rel not in b:
            diffs.append(dict(path=rel, reason='doar în ' + ('bază' if rel in a else 'imaginea nouă')))
            continue
        sa, sb = a[rel], b[rel]
        checked += 1
        key = lambda s: (stat.S_IFMT(s.st_mode), stat.S_IMODE(s.st_mode), s.st_uid, s.st_gid)
        if key(sa) != key(sb):
            diffs.append(dict(path=rel, reason='tip/mod/proprietar', base=key(sa), new=key(sb)))
            continue
        flags += sa.st_flags != sb.st_flags
        if stat.S_ISLNK(sa.st_mode):
            if os.readlink(base / rel) != os.readlink(new / rel):
                diffs.append(dict(path=rel, reason='legătură diferită'))
        elif stat.S_ISREG(sa.st_mode):
            if rel in cache:
                name = rel.rsplit('/', 1)[1]
                if name not in resigned and not same_bytes(FAMILY / name, new / rel):
                    diffs.append(dict(path=rel, reason='diferă de familia construită'))
            else:
                content += sa.st_size
                if not same_bytes(base / rel, new / rel):
                    diffs.append(dict(path=rel, reason='conținut diferit'))
    present = sorted(n for n in os.listdir(new / DYLD) if n.startswith(PREFIX))
    if present != sorted(files):
        diffs.append(dict(path=DYLD, reason='familia x86_64 din imagine', present=present))
    return dict(entries_base=len(a), entries_new=len(b), compared=checked, noncache_bytes=content,
                flag_differences_informative=flags, differences=diffs[:30], difference_count=len(diffs))


def main():
    need(os.geteuid() == 0, 'împachetarea rulează ca root')
    need(not STAGE.exists(), 'dosarul de împachetare există deja: ' + str(STAGE))
    STAGE.mkdir(mode=0o755)
    art = fold.load_artifact(FAMILY)
    files = art['files']
    rec['family_files'] = files
    work = STAGE / 'os.dmg'
    log('montez baza (os.dmg Apple) doar-citire; verific că familia a fost construită din cache-ul ei')
    with image_mount(BASE_DMG, STAGE / 'base-os') as built:
        try:
            rec['input'] = fold.match_input(built / DYLD, art['inputs'], STAGE, resign_file)
        except SystemExit as error:
            need(False, str(error))
        need(rec['input'] == 'as-built', 'familia nu a fost construită din cache-ul bazei')
        size = logical_size(built) + sum((FAMILY / n).stat().st_size for n in files) + (2 << 30)
        log(f'imagine brută nouă ({size / 1e9:.1f} GB logic), APFS ca baza')
        new_image(work, size, built)
        metadata = built.stat()
        with image_mount(work, STAGE / 'folded-os', writable=True) as mount:
            log('copiez Cryptex-ul de bază (ditto, păstrează proprietari și atribute)')
            replace_tree(built, mount, CRYPTEX_KEEP)
            log('înlocuiesc familia x86_64 cu cea construită')
            rec['removed'], rec['installed'] = fold.replace_cache(mount / DYLD, FAMILY, files)
            rec['resigned_4k'] = [n for n in files if not n.endswith(('.map', '.atlas')) and resign_file(mount / DYLD / n)]
            images, totals, issues = swift_refs.verify(mount / DYLD, 'x86_64')
            need(not issues, f'{len(issues)} referințe Swift greșite, prima: {issues[:1]}')
            rec['swift_references_x86_64'] = dict(images=images, **totals, bad=0)
            os.chmod(mount, metadata.st_mode & 0o7777)
            os.chflags(mount, metadata.st_flags)
    save()
    log('compactez imaginea la cât ocupă (ca fold/R7R5R1)')
    rec['image_size'] = compact_image(work, STAGE, metadata)
    log('sigilez (apfs_prepare_cryptex)')
    rec['seal'] = seal_image(work)
    save()
    log('citire înapoi: imaginea nouă față de bază și de familia construită')
    with image_mount(BASE_DMG, STAGE / 'rb-base') as a, image_mount(work, STAGE / 'rb-new') as b:
        rec['readback'] = readback(a, b, files, set(rec['resigned_4k']))
    need(rec['readback']['difference_count'] == 0, 'citirea înapoi a găsit diferențe')
    log('SHA-256 os.dmg')
    digest = hashlib.sha256()
    with open(work, 'rb') as stream:
        while block := stream.read(16 << 20):
            digest.update(block)
    rec['os_dmg'] = dict(path=str(work), bytes=work.stat().st_size, sha256=digest.hexdigest())
    rec['seconds'] = round(time.monotonic() - T0)
    rec['verdict'] = 'PASS'
    save()
    print(f"GG_R5B_PACK=PASS os.dmg={rec['os_dmg']['sha256']} bytes={rec['os_dmg']['bytes']}", flush=True)


main()
