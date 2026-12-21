# MBP91 ISS-080: 40 GG-HAO-AOT9-NAME-GUESTID r1, editările peste arborele L17 (b7500a0a)
import sys
from pathlib import Path
R = Path(sys.argv[1])
def ed(f, pairs):
    p = R / f; s = p.read_text()
    for a, b in pairs:
        assert s.count(a) == 1, (f, s.count(a), a[:90]); s = s.replace(a, b)
    p.write_text(s)
ed('src/jit.c', [
(''' * keeps the one name every tool knows. Ordinary caches only: the mapped (aot9) names are unchanged.
 * Trust''', ''' * keeps the one name every tool knows. The mapped pair follows its ordinary cache's name
 * (GG-HAO-AOT9-NAME-GUESTID): <uuid>-<guest_id>.aot9 and .aot9.sha256, loaded and chosen the same way.
 * Trust'''),
('''    if (!fixture && strcmp(dir->path, HAO_AOT_SYS_RO_DIR)) return false;
    char name[64], why[512] = "";
    aot_name(im, name, sizeof name, "aot9");
    struct stat st;
    int fd = hao_aot_open_trusted(dir, name, &st, why, sizeof why);
''', '''    if (!fixture && strcmp(dir->path, HAO_AOT_SYS_RO_DIR)) return false;
    char name[64], pin[80], why[512] = "";
    if (own) aot_name_guest(im, name, sizeof name, "aot9");
    else aot_name(im, name, sizeof name, "aot9");
    snprintf(pin, sizeof pin, "%s.sha256", name);   /* the digest of this very file */
    struct stat st;
    int fd = hao_aot_open_trusted(dir, name, &st, why, sizeof why);
'''),
('''        char pin[64];
        aot_name(im, pin, sizeof pin, "aot9.sha256");
        struct stat ps;
''', '''        struct stat ps;
'''),
('''static bool try_mapped(hao_image *im, const hao_aot_dir *dir, hao_aot_expect x)
{
''', '''/* `own` (GG-HAO-AOT9-NAME-GUESTID): the pair named <uuid>-<guest_id>, else the one named <uuid>. */
static bool try_mapped_name(hao_image *im, const hao_aot_dir *dir, hao_aot_expect x, bool own)
{
'''),
('''bool hao_aot_load(hao_image *im)
{
''', '''/* This program's own mapped pair first, then <uuid>.aot9, as for the ordinary caches. A pair that is
 * there but does not fit the memory limit ends the search: the other name would cost the same. */
static bool try_mapped(hao_image *im, const hao_aot_dir *dir, hao_aot_expect x)
{
    if (try_mapped_name(im, dir, x, true)) return true;
    return im->aot_state != HAO_AOT_STATE_UNFIT && try_mapped_name(im, dir, x, false);
}

bool hao_aot_load(hao_image *im)
{
'''),
('''                else if (!seen) {
                    char companion[64];
                    aot_name(im, companion, sizeof companion, "aot9");
                    int candidate = hao_aot_open_trusted(&dirs[d], companion, &st, w, sizeof w);
                    if (candidate >= 0) {
                        close(candidate);
                        seen = true;
                        snprintf(why, n, "%s/%s: mapped trial requires executable admission at run time", dirs[d].path, companion);
                    } else if (w[0]) { seen = true; snprintf(why, n, "%s/%s: %s", dirs[d].path, companion, w); }
                }
''', '''                else for (int ck = 0; ck < 2 && !seen; ck++) {
                    char companion[64];
                    if (!ck) aot_name_guest(im, companion, sizeof companion, "aot9");
                    else aot_name(im, companion, sizeof companion, "aot9");
                    int candidate = hao_aot_open_trusted(&dirs[d], companion, &st, w, sizeof w);
                    if (candidate >= 0) {
                        close(candidate);
                        seen = true;
                        snprintf(why, n, "%s/%s: mapped trial requires executable admission at run time", dirs[d].path, companion);
                    } else if (w[0]) { seen = true; snprintf(why, n, "%s/%s: %s", dirs[d].path, companion, w); }
                }
'''),
('''/* the name aot_generate writes (GG-HAO-AOT-NAME-GUESTID): <uuid>.aot, unless this program already has
 * its own <uuid>-<guest_id>.aot there (regenerated in place), or <uuid>.aot already holds this hao
 * build's cache of another program with this LC_UUID (another guest_id): then <uuid>-<guest_id>.aot.
 * Only the header is read, and only to choose a name: what loads is decided by the loader's checks.
 * Mapped output keeps <uuid>.aot9.unsigned. */
static void aot_name_for_output(hao_image *im, int dfd, const uint8_t *gen, char *out, size_t n, bool mapped)
{
    if (mapped) { aot_name(im, out, n, "aot9.unsigned"); return; }
    char own[64];
    aot_name_guest(im, own, sizeof own, "aot");
    struct stat st;
    if (fstatat(dfd, own, &st, AT_SYMLINK_NOFOLLOW) == 0) { snprintf(out, n, "%s", own); return; }
    aot_name(im, out, n, "aot");
    int fd = openat(dfd, out, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_NOCTTY | O_CLOEXEC);
    if (fd < 0) return;
    hao_aot_hdr h;
    bool other = pread(fd, &h, sizeof h, 0) == (ssize_t)sizeof h && !memcmp(h.magic, HAO_AOT_MAGIC, 8) &&
                 h.version == HAO_AOT_VERSION && !memcmp(h.uuid, im->uuid, 16) && !memcmp(h.gen, gen, 16) &&
                 h.guest_id != hao_aot_guest_id((const void *)(uintptr_t)im->base, aot_hdr_avail(im), im->slice_size);
    close(fd);
    if (other) snprintf(out, n, "%s", own);
}
''', '''/* whose cache dfd/<uuid>.<ext> is: 1 this program's, -1 that of another program with this LC_UUID
 * (another guest_id), 0 neither (no file, or not a cache of this hao build). A mapped file holds the
 * ordinary header at the offset its own header names. */
static int aot_name_owner(hao_image *im, int dfd, const uint8_t *gen, const char *ext, bool mapped)
{
    char name[64];
    aot_name(im, name, sizeof name, ext);
    int fd = openat(dfd, name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_NOCTTY | O_CLOEXEC);
    if (fd < 0) return 0;
    hao_aot_hdr h;
    hao_aot_mapped_header mh;
    uint64_t off = 0;
    bool ok = true;
    if (mapped) {
        ok = pread(fd, &mh, sizeof mh, HAO_AOT_MAPPED_INFO_OFFSET) == (ssize_t)sizeof mh &&
             !memcmp(mh.magic, "HAOMAP9", 8) && mh.legacy_offset <= HAO_AOT_MAX_FILE;
        if (ok) off = mh.legacy_offset;
    }
    ok = ok && pread(fd, &h, sizeof h, (off_t)off) == (ssize_t)sizeof h && !memcmp(h.magic, HAO_AOT_MAGIC, 8) &&
         h.version == HAO_AOT_VERSION && !memcmp(h.uuid, im->uuid, 16) && !memcmp(h.gen, gen, 16);
    close(fd);
    if (!ok) return 0;
    return h.guest_id == hao_aot_guest_id((const void *)(uintptr_t)im->base, aot_hdr_avail(im), im->slice_size) ? 1 : -1;
}

static bool aot_name_own_exists(hao_image *im, int dfd, const char *ext)
{
    char own[64];
    struct stat st;
    aot_name_guest(im, own, sizeof own, ext);
    return fstatat(dfd, own, &st, AT_SYMLINK_NOFOLLOW) == 0;
}

/* the name aot_generate writes (GG-HAO-AOT-NAME-GUESTID): <uuid>.aot, unless this program already has
 * its own <uuid>-<guest_id>.aot there (regenerated in place), or <uuid>.aot already holds this hao
 * build's cache of another program with this LC_UUID (another guest_id): then <uuid>-<guest_id>.aot.
 * Only the header is read, and only to choose a name: what loads is decided by the loader's checks.
 * Mapped output (GG-HAO-AOT9-NAME-GUESTID) takes the name of this program's ordinary cache, so the
 * three files of one program always share it; only where the directory has no ordinary cache of this
 * LC_UUID is the same choice made from the mapped files themselves. */
static void aot_name_for_output(hao_image *im, int dfd, const uint8_t *gen, char *out, size_t n, bool mapped)
{
    const char *ext = mapped ? "aot9.unsigned" : "aot";
    bool own = aot_name_own_exists(im, dfd, "aot");
    int who = own ? 0 : aot_name_owner(im, dfd, gen, "aot", false);
    if (who < 0) own = true;
    if (mapped && !own && !who)
        own = aot_name_own_exists(im, dfd, "aot9") || aot_name_own_exists(im, dfd, "aot9.unsigned") ||
              aot_name_owner(im, dfd, gen, "aot9.unsigned", true) < 0 || aot_name_owner(im, dfd, gen, "aot9", true) < 0;
    if (own) aot_name_guest(im, out, n, ext);
    else aot_name(im, out, n, ext);
}
'''),
('''/* GG-HAO-AOT-NAME-GUESTID: the finished cache goes in under the cache directory's lock, and an ordinary
 * cache's name is chosen again there''', '''/* GG-HAO-AOT-NAME-GUESTID: the finished cache goes in under the cache directory's lock, and the
 * cache's name is chosen again there'''),
('''    if (locked && !mapped) aot_name_for_output(im, dfd, gen, name, n, false);''', '''    if (locked) aot_name_for_output(im, dfd, gen, name, n, mapped);'''),
])
ed('docs/security-model.md', [('''checks below. Mapped (`.aot9`) caches keep the LC_UUID name.
''', '''checks below. A mapped cache and its digest (`.aot9`, `.aot9.sha256`) take the name of the same
program's ordinary cache and are looked up in the same order (GG-HAO-AOT9-NAME-GUESTID); each
name has its own digest file, and the mapped admission checks are unchanged.
''')])
ed('tools/hao-aot-mapped', [
('help="UUID.aot9.unsigned from', 'help="UUID[-GUESTID].aot9.unsigned from'),
('import os\n', 'import os\nimport re\n'),
('''if src.name != stem + ".aot9.unsigned" or len(stem) != 32 or any(c not in "0123456789abcdef" for c in stem):
    parser.error("expected a lower-case guest UUID and .aot9.unsigned")''', '''if src.name != stem + ".aot9.unsigned" or not re.fullmatch(r"[0-9a-f]{32}(-[0-9a-f]{16})?", stem):   # GG-HAO-AOT9-NAME-GUESTID
    parser.error("expected a lower-case guest UUID, or UUID-GUESTID, and .aot9.unsigned")'''),
])
ed('tools/hao-image-payload', [
("if mapped_trial and p['status'] == 'ok' and not m[4]:   # mapped code keeps <uuid>.aot9 (one per LC_UUID)", "if mapped_trial and p['status'] == 'ok':   # the mapped pair has its ordinary cache's name (GG-HAO-AOT9-NAME-GUESTID)"),
("                                   check=True, timeout=120, capture_output=True)\n                    artifact = m[3] + '.aot9'\n", "                                   check=True, timeout=120, capture_output=True)\n                    artifact = stem + '.aot9'\n"),
("                    unsigned = os.path.join(staging, m[3] + '.aot9.unsigned')\n", "                    unsigned = os.path.join(staging, stem + '.aot9.unsigned')\n                    made = os.path.join(staging, m[3] + '.aot9.unsigned')   # alone in staging, it has the plain name\n"),
("                    subprocess.run([sys.executable, '-I', os.path.join(tools, 'hao-aot-mapped'), unsigned],", "                    if made != unsigned: os.rename(made, unsigned)\n                    subprocess.run([sys.executable, '-I', os.path.join(tools, 'hao-aot-mapped'), unsigned],"),
("raise ValueError('distinct mapped outputs for guest UUID ' + m[3])", "raise ValueError('distinct mapped outputs for ' + stem)"),
("expect = sorted({p['stem'] + '.aot' for p in ok} | {p['uuid'] + s for p in ok if p['stem'] == p['uuid'] for s in suffixes if s != '.aot'})", "expect = sorted({p['stem'] + s for p in ok for s in suffixes})"),
])
ed('tools/hao-install.py', [
('import posixpath\nimport shutil\n', 'import posixpath\nimport re\nimport shutil\n'),
('            if not guest: valid.add(name[:32])   # the mapped companions pair with <uuid>.aot only\n', '            valid.add(name[:-4])   # the mapped companions pair with the ordinary cache of the same name\n'),
('''    uuids = {n[:32] for n in names if len(n) in (37, 44) and n[32:] in (".aot9", ".aot9.sha256")
             and all(c in "0123456789abcdef" for c in n[:32])}
''', '''    stems = {m[1] for m in (re.fullmatch(r"([0-9a-f]{32}(?:-[0-9a-f]{16})?)\\.aot9(?:\\.sha256)?", n) for n in names) if m}
'''),
('''    for uuid in sorted(uuids):
        pair = [uuid + ".aot9", uuid + ".aot9.sha256"]''', '''    for stem in sorted(stems):
        pair = [stem + ".aot9", stem + ".aot9.sha256"]'''),
('        ok = uuid in valid and all(', '        ok = stem in valid and all('),
('open(os.path.join(d, uuid + ".aot"), "rb") as ordinary', 'open(os.path.join(d, stem + ".aot"), "rb") as ordinary'),
])
ed('tests/tools/test_install.py', [('''    def test_retired_metadata_companion_removed(self):
''', '''    def test_aot_guest_id_mapped_names(self):
        """GG-HAO-AOT9-NAME-GUESTID: each mapped pair is checked against the ordinary cache of its own name."""
        version = next(int(line.split()[-1]) for line in
                       (TOOLS.parent / 'include/hao/aot.h').read_text().splitlines()
                       if line.startswith('#define HAO_AOT_VERSION '))
        cache = self.payload / 'root/usr/lib/hao/aot'
        cache.mkdir()
        guest = bytes.fromhex('d91748a9' + '0' * 24)
        def header(gid):
            h = bytearray(144); h[:8] = b'HAOAOT2\\0'
            struct.pack_into('<II', h, 8, version, 144)
            h[16:32] = guest; h[32:48] = bytes.fromhex('1' * 32)
            struct.pack_into('<Q', h, 56, gid); struct.pack_into('<Q', h, 80, 144); struct.pack_into('<I', h, 96, 1)
            return bytes(h)
        def mapped(stem, gid):
            m = bytearray(584); struct.pack_into('<8s4I6Q', m, 512, b'HAOMAP9\\0', 9, 72, 0, 0, 0, 0, 584, 144, 0, 0)
            m += header(gid)
            (cache / (stem + '.aot9')).write_bytes(m)
            (cache / (stem + '.aot9.sha256')).write_bytes(hashlib.sha256(m).digest())
        plain, second, third = guest.hex(), guest.hex() + '-0000000000002222', guest.hex() + '-0000000000003333'
        for stem, gid in ((plain, 0x1111), (second, 0x2222), (third, 0x3333)):
            (cache / (stem + '.aot')).write_bytes(header(gid))
        mapped(plain, 0x1111); mapped(second, 0x2222)
        mapped(third, 0x2222)                                  # the other program's code under this name
        mapped(guest.hex() + '-0000000000004444', 0x4444)      # no ordinary cache of this name
        rc, out = self.run_install()
        self.assertEqual(rc, 0, out)
        kept = [s + e for s in (plain, second) for e in ('.aot', '.aot9', '.aot9.sha256')] + [third + '.aot']
        self.assertEqual(sorted(p.name for p in (self.system / 'usr/lib/hao/aot').iterdir()), sorted(kept))
        record = json.loads((self.system / 'usr/lib/hao/install.json').read_text())['aot_caches']
        self.assertEqual((record['caches'], record['mapped_caches']), (3, 2))

    def test_retired_metadata_companion_removed(self):
''')])
