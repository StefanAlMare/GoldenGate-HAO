#!/usr/bin/env python3
"""GG-S3 Cryptex (din gg_s2_cryptex.py e6207ba6; perechea de acum = S2 422070e9, scrisă de GG-S2-Instalare 09.12 21:38–21:52) — schimbă perechea os.dmg/os.clone.dmg a Cryptex-ului din Preboot-ul discului E (atașat la iMac,
MacBook oprit), cu revenire automată la perechea actuală S2 422070e9 dacă orice pas eșuează. Rulează ca root.
(copia de revenire = os.dmg-ul S2 422070e9 de pe iMac, GG-ETAPA2/run-s2-20261209-204231, verificat SHA-256 înainte de orice
schimbare; R6E a7708f62: gg_s2_cryptex.py --rollback; R6D d8cd2a9b: gg_r6e_cryptex.py --rollback; R6C 9328096a: gg_r6d_cryptex.py --rollback; R5B 1c47f2ca: gg_r6c_cryptex.py --rollback.)

Atinge EXACT 2 fișiere: Preboot/<grup>/cryptex1/current/os.dmg și os.clone.dmg. Nu atinge app.dmg, *.root_hash,
*.trustcache, volumul de sistem, Data, EFI, OCLP, PSP.
Ca R7R6/fold.install: șterge clona și imaginea (Preboot nu are loc pentru două imagini), copiază imaginea nouă,
o verifică prin citire înapoi (SHA-256), apoi clona = cp -c (aceleași blocuri). Proprietar/mod/flags = ale celei vechi.
Moduri: --apply NOU SHA BYTES   (perechea nouă; precondiție: perechea actuală = S2 după mărime + mtime în fereastra
                                 scrierii S2, 09.12 21:38:16–21:52:01 EET)
        --rollback              (perechea S2 422070e9 din copia de pe iMac; fără precondiție asupra perechii actuale)
Folosire: python3.14 -I -B -u gg_s3_cryptex.py RAPORT.json --apply|--rollback [NOU SHA BYTES]
"""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import time

SYS_UUID = '588E99C8-6D8A-4B7B-963C-9D4E60DF0864'           # GoldenGate-E-R6 (volumul de sistem al discului E)
SYS_NAME = 'GoldenGate-E-R6'
BACKUP = Path('/Users/gg/Desktop/Golden/GG-ETAPA2/run-s2-20261209-204231/os.dmg')   # os.dmg S2 (GG-S2-Construire PASS, instalat 09.12 21:52)
BACKUP_SHA = '422070e98e527396f411bc798b8ab4c3f840595f12da20133e3a0517d57118ff'
BACKUP_BYTES = 14772338688
PAIR_BYTES = 14772338688                                     # os.dmg/os.clone.dmg = S2 422070e9
PAIR_WINDOW = (1796845096, 1796845921)                       # mtime: scrierea GG-S2-Instalare pas 2, 09.12 21:38:16–21:52:01 EET
PAIR_BEFORE = []
REPORT = Path(sys.argv[1]).resolve()
MODE = sys.argv[2]
rec = dict(schema=1, kind='GG-S3/cryptex', mode=MODE, steps=[])
T0 = time.monotonic()


def log(text):
    rec['steps'].append(f'{time.monotonic() - T0:7.0f}s {text}')
    print(f'  [{time.monotonic() - T0:5.0f} s] {text}', flush=True)


def save():
    REPORT.write_text(json.dumps(rec, indent=2, sort_keys=True) + '\n')
    os.chmod(REPORT, 0o644)


def stop(text, code=1):
    rec['verdict'] = 'FAIL'
    rec['reason'] = text
    save()
    print(f'GG_S3_CRYPTEX=FAIL {text}', flush=True)
    sys.exit(code)


def run(*argv):
    return subprocess.run([str(a) for a in argv], check=True, capture_output=True).stdout


def info(device):
    return plistlib.loads(run('/usr/sbin/diskutil', 'info', '-plist', device))


def sha(path):
    digest = hashlib.sha256()
    with open(path, 'rb') as stream:
        while block := stream.read(16 << 20):
            digest.update(block)
    return digest.hexdigest()


def whole(device):
    return info(device).get('ParentWholeDisk')


def locate():
    try:
        system = info(SYS_UUID)
    except subprocess.CalledProcessError:
        stop(f'nu găsesc volumul {SYS_NAME} ({SYS_UUID[:8]}): discul E e atașat la iMac?')
    if system.get('VolumeName') != SYS_NAME:
        stop(f"volumul {SYS_UUID[:8]} se numește {system.get('VolumeName')!r}, nu {SYS_NAME}")
    if whole(system['DeviceIdentifier']) == whole('/'):
        stop('ținta este pe discul iMac-ului')
    container = system['APFSContainerReference']
    listing = plistlib.loads(run('/usr/sbin/diskutil', 'apfs', 'list', '-plist', container))
    volumes = [v for c in listing['Containers'] for v in c['Volumes']]
    pre = [v['DeviceIdentifier'] for v in volumes if 'Preboot' in v.get('Roles', [])]
    if len(pre) != 1:
        stop(f'Preboot nedeterminat în {container}: {pre}')
    free = next(c['CapacityFree'] for c in listing['Containers'])
    group = system.get('APFSVolumeGroupID') or ''
    return system['DeviceIdentifier'], container, pre[0], free, group.upper()


def mount_preboot(device):
    data = info(device)
    point = data.get('MountPoint') or ''
    mounted_by_us = False
    if not point:
        run('/usr/sbin/diskutil', 'mount', '-mountOptions', 'nobrowse', device)
        mounted_by_us = True
        point = info(device).get('MountPoint') or ''
    if not point or not os.path.isdir(point):
        stop('nu pot monta Preboot')
    if not info(device).get('WritableVolume', False):
        stop('Preboot e montat doar-citire (demontează-l și repornește comanda)')
    return Path(point), mounted_by_us


def find_current(point, group):
    cands = [d for d in point.iterdir() if d.is_dir() and (d / 'cryptex1/current/os.dmg').is_file()]
    pick = [d for d in cands if d.name.upper() == group] or (cands if len(cands) == 1 else [])
    if len(pick) != 1:
        stop(f'grupul Preboot cu Cryptex nedeterminat: {[d.name for d in cands]} (grup volum {group[:8]})')
    return pick[0] / 'cryptex1/current'


def unflag(path):
    if os.path.lexists(path):
        subprocess.run(['/usr/bin/chflags', '-h', 'noschg,nouchg,norestricted', str(path)], check=False)


def put_pair(cur, source, want_sha, want_bytes, meta):
    """Pune SOURCE ca os.dmg (prin fișier temporar, apoi rename), verifică prin citire înapoi, apoi os.clone.dmg = cp -c."""
    tmp = cur / '.gg-s3-os.dmg'
    for p in (tmp, cur / 'os.clone.dmg', cur / 'os.dmg'):
        unflag(p)
        if os.path.lexists(p):
            p.unlink()
    log('perechea veche ștearsă; copiez imaginea în Preboot')
    with open(source, 'rb') as src, open(tmp, 'xb') as dst:
        shutil.copyfileobj(src, dst, 16 << 20)
        dst.flush()
        os.fsync(dst.fileno())
    os.chown(tmp, meta['uid'], meta['gid'])
    os.chmod(tmp, meta['mode'])
    os.replace(tmp, cur / 'os.dmg')
    size = (cur / 'os.dmg').stat().st_size
    if size != want_bytes:
        raise RuntimeError(f'os.dmg are {size} B, nu {want_bytes}')
    log('citesc înapoi os.dmg din Preboot (SHA-256)')
    got = sha(cur / 'os.dmg')
    if got != want_sha:
        raise RuntimeError(f'os.dmg din Preboot are SHA {got[:12]}, nu {want_sha[:12]}')
    run('/bin/cp', '-c', cur / 'os.dmg', cur / 'os.clone.dmg')
    for name in ('os.dmg', 'os.clone.dmg'):
        p = cur / name
        os.chown(p, meta['uid'], meta['gid'])
        os.chmod(p, meta['mode'])
        if p.stat().st_flags != meta['flags']:
            try:
                os.chflags(p, meta['flags'])
            except OSError as error:               # flags de utilizator doar; cele de sistem sunt refuzate la precondiții
                log(f'flags {meta["flags"]:#x} pe {name} nepuse ({error}); informativ')
    if (cur / 'os.clone.dmg').stat().st_size != want_bytes:
        raise RuntimeError('os.clone.dmg are altă mărime')
    os.sync()
    return dict(os_dmg=dict(sha256=got, bytes=size), os_clone_dmg=dict(bytes=want_bytes, method='cp -c (aceleași blocuri)'))


def intact(cur):
    """Perechea S2 e încă pe loc, neatinsă (mărime + mtime exact ca la început)?"""
    try:
        return [(p.stat().st_size, int(p.stat().st_mtime)) for p in (cur / 'os.dmg', cur / 'os.clone.dmg')] == PAIR_BEFORE
    except OSError:
        return False


def is_s2(pair):
    return len(pair) == 2 and all(size == PAIR_BYTES and PAIR_WINDOW[0] <= mtime <= PAIR_WINDOW[1] for size, mtime in pair)


def main():
    if os.geteuid() != 0:
        stop('rulează ca root')
    sysdev, container, predev, free, group = locate()
    rec['target'] = dict(system=sysdev, container=container, preboot=predev, free_before=free, volume_group=group)
    log(f'disc E: sistem /dev/{sysdev}, container {container}, Preboot /dev/{predev}, liber {free / 1e9:.2f} GB')
    point, ours = mount_preboot(predev)
    try:
        cur = find_current(point, group)
        rec['cryptex_dir'] = str(cur)
        names = sorted(p.name for p in cur.iterdir())
        rec['files_before'] = names
        old = cur / 'os.dmg'
        st = old.stat()
        meta = dict(uid=st.st_uid, gid=st.st_gid, mode=st.st_mode & 0o7777, flags=st.st_flags)
        pair = [(p.stat().st_size, int(p.stat().st_mtime)) for p in (cur / 'os.dmg', cur / 'os.clone.dmg') if p.exists()]
        rec['pair_before'] = pair
        PAIR_BEFORE[:] = pair
        log(f"Cryptex: {cur.relative_to(point)}; os.dmg {st.st_size} B mtime {int(st.st_mtime)}; atribute {oct(meta['mode'])} {meta['uid']}:{meta['gid']}")
        if MODE == '--apply':
            new, new_sha, new_bytes = Path(sys.argv[3]), sys.argv[4], int(sys.argv[5])
            if not is_s2(pair):
                stop(f'perechea actuală nu e S2 422070e9 (mărime|mtime {pair}; așteptat {PAIR_BYTES} B, mtime în {PAIR_WINDOW}); nu schimb nimic')
            sysflags = [n for n in ('os.dmg', 'os.clone.dmg') if (cur / n).stat().st_flags & 0xFFFF0000]
            if sysflags:
                stop(f'{sysflags} au flags de sistem (schg/restricted); R7R6 nu le-a pus; nu schimb nimic')
            if free + st.st_size < new_bytes + (512 << 20):
                stop(f'loc insuficient în container: {free + st.st_size} B după ștergere < {new_bytes} B + 512 MB')
            log('verific imaginea nouă (iMac, SHA-256)')
            if new.stat().st_size != new_bytes or sha(new) != new_sha:
                stop('os.dmg nou nu are SHA/mărimea din raportul împachetării')
            log('verific copia de revenire S2 422070e9 (iMac, SHA-256)')
            if BACKUP.stat().st_size != BACKUP_BYTES or sha(BACKUP) != BACKUP_SHA:
                stop('copia de revenire S2 422070e9 nu se verifică; nu schimb nimic')
            rec['journal'] = 'SCRIERE_INCEPUTA'
            save()
            try:
                rec['installed'] = put_pair(cur, new, new_sha, new_bytes, meta)
            except Exception as error:
                rec['error'] = str(error)
                if intact(cur):
                    log(f'EROARE înainte de ștergere: {error}; perechea S2 e neatinsă')
                    stop(f'oprit înainte de orice schimbare ({error}); perechea S2 neatinsă', 2)
                log(f'EROARE la scriere: {error}; revin automat la S2 422070e9')
                try:
                    rec['restored'] = put_pair(cur, BACKUP, BACKUP_SHA, BACKUP_BYTES, meta)
                except Exception as again:
                    rec['restore_error'] = str(again)
                    stop(f'scrierea a eșuat ȘI revenirea a eșuat ({again}). NU porni MacBook-ul; trimite raportul', 3)
                stop(f'scrierea a eșuat ({error}); perechea S2 422070e9 restaurată și verificată', 2)
            rec['files_after'] = sorted(p.name for p in cur.iterdir())
            if rec['files_after'] != names:
                stop(f"lista fișierelor Cryptex s-a schimbat: {rec['files_after']}")
            rec['verdict'] = 'PASS'
            rec['free_after'] = plistlib.loads(run('/usr/sbin/diskutil', 'apfs', 'list', '-plist', container))['Containers'][0]['CapacityFree']
            save()
            print(f"GG_S3_CRYPTEX=PASS os.dmg={new_sha} (+ os.clone.dmg clonă) în {cur.relative_to(point)}", flush=True)
        elif MODE == '--rollback':
            log('verific copia S2 422070e9 (iMac, SHA-256)')
            if BACKUP.stat().st_size != BACKUP_BYTES or sha(BACKUP) != BACKUP_SHA:
                stop('copia de revenire S2 422070e9 nu se verifică; nu schimb nimic')
            rec['journal'] = 'ROLLBACK_INCEPUT'
            save()
            try:
                rec['restored'] = put_pair(cur, BACKUP, BACKUP_SHA, BACKUP_BYTES, meta)
            except Exception as error:
                stop(f'revenirea a eșuat ({error}). NU porni MacBook-ul; trimite raportul', 3)
            rec['verdict'] = 'PASS'
            save()
            print('GG_S3_CRYPTEX_ROLLBACK=PASS perechea S2 422070e9 restaurată și verificată', flush=True)
        else:
            stop('mod necunoscut: ' + MODE)
    finally:
        if ours:
            subprocess.run(['/usr/sbin/diskutil', 'unmount', predev], capture_output=True)


main()
