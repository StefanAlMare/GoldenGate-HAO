#!/usr/bin/env python3
"""Stage pinned upstream inputs on a preparation host or check them entirely offline."""
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import tarfile
import tempfile
from urllib.request import urlopen
import zipfile

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = Path(__file__).with_name('SOURCES.json')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def verified(data, expected, label):
    if sha(data) != expected:
        raise ValueError(f'SHA-256 mismatch: {label}')
    return data


def pinned_path(name):
    path = ROOT / name
    if not path.resolve().is_relative_to(ROOT) or any(
        p.is_symlink() for p in (path, *path.parents) if p.is_relative_to(ROOT)
    ):
        raise ValueError(f'Unsafe prepared path: {name}')
    return path


def git(repo, *args):
    return subprocess.check_output(['git', '-C', str(repo), *args])


def get_repo(entry, supplied, temporary):
    repository = entry['repository']
    name = Path(repository).stem
    local = supplied / name if supplied else temporary / name
    if not supplied:
        subprocess.run(['git', 'clone', '--quiet', '--no-checkout', repository, str(local)], check=True)
    actual = git(local, 'rev-parse', entry['commit'] + '^{commit}').decode().strip()
    if actual != entry['commit']:
        raise ValueError(f'Commit mismatch: {repository}')
    return local


def obtain(url, local):
    if local is not None:
        return local.read_bytes()
    with urlopen(url, timeout=60) as response:
        return response.read()


def tree_identity(path):
    digest = hashlib.sha256()
    count = 0
    for p in sorted(path.rglob('*'), key=lambda p: p.relative_to(path).as_posix()):
        if p.is_symlink() or not (p.is_file() or p.is_dir()):
            raise ValueError(f'Unexpected file type: {p}')
        if p.is_file():
            mode = stat.S_IMODE(p.stat().st_mode)
            name = p.relative_to(path).as_posix()
            digest.update(f'{mode:03o} {sha(p.read_bytes())}  {name}\n'.encode())
            count += 1
    return count, digest.hexdigest()


def check_tree(path, entry):
    if not path.is_dir() or tree_identity(path) != (entry['file_count'], entry['tree_sha256']):
        raise ValueError(f'Missing or changed prepared tree: {path}')


def prepare_tree(name, entry, supplied, check):
    target = pinned_path(entry['destination'])
    if check or target.exists():
        check_tree(target, entry)
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.gg-upstream-', dir=target.parent) as tmp:
        work = Path(tmp)
        upstream = get_repo(entry, supplied, work)
        git_tree = git(upstream, 'rev-parse', entry['commit'] + '^{tree}').decode().strip()
        if git_tree != entry['git_tree']:
            raise ValueError(f'Upstream tree mismatch: {name}')
        archive = git(upstream, 'archive', '--format=tar', entry['commit'])
        output = work / 'source'
        with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
            members = tar.getmembers()
            if any(not (member.isfile() or member.isdir()) for member in members):
                raise ValueError(f'Unsupported entry type in {name}')
            tar.extractall(output, members=members, filter='data')
            for member in members:
                if member.isfile():
                    (output / member.name).chmod(member.mode & 0o777)
        for original, backup in entry.get('preserve_before_delta', {}).items():
            shutil.copy2(output / original, output / backup)
        if 'local_delta' in entry:
            delta = pinned_path(entry['local_delta'])
            verified(delta.read_bytes(), entry['delta_sha256'], delta)
            env = dict(os.environ, GIT_CEILING_DIRECTORIES=str(work))
            for flags in (['--check'], []):
                subprocess.run(['git', 'apply', *flags, str(delta)], cwd=output, env=env, check=True)
        for path, mode in entry.get('archive_modes_after_delta', {}).items():
            (output / path).chmod(mode)
        check_tree(output, entry)
        output.rename(target)


def prepare_files(name, entry, supplied, check):
    if check:
        for record in entry['files']:
            path = pinned_path(record['destination'])
            verified(path.read_bytes(), record['sha256'], path)
        return
    with tempfile.TemporaryDirectory(prefix='gg-upstream-') as tmp:
        source = None
        kind = entry['kind']
        if kind == 'git-files':
            source = get_repo(entry, supplied, Path(tmp))
        if kind == 'wheel':
            local = supplied / entry['wheel'] if supplied else None
            raw = verified(obtain(entry['url'], local), entry['sha256'], entry['wheel'])
            source = zipfile.ZipFile(io.BytesIO(raw))
        pending = []
        for record in entry['files']:
            path = pinned_path(record['destination'])
            if path.exists():
                verified(path.read_bytes(), record['sha256'], path)
                continue
            if kind == 'git-files':
                data = git(source, 'show', entry['commit'] + ':' + record['source'])
            elif kind == 'wheel':
                data = source.read(record['source'])
            else:
                local = supplied / name / record['source'] if supplied else None
                data = obtain(record['url'], local)
            pending.append((path, verified(data, record['sha256'], path)))
        for path, data in pending:
            path.parent.mkdir(parents=True, exist_ok=True)
            with path.open('xb') as f:
                f.write(data)


def main():
    entries = json.loads(MANIFEST.read_text())['dependencies']
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dependencies', nargs='*', metavar='DEPENDENCY',
                        help='defaults to all: ' + ', '.join(entries))
    parser.add_argument('--check', action='store_true', help='verify local inputs without network or writes')
    parser.add_argument('--sources', type=Path, help='use local clones and downloaded files instead of the network')
    args = parser.parse_args()
    for name in args.dependencies or entries:
        if name not in entries:
            parser.error(f'unknown dependency: {name}')
        entry = entries[name]
        operation = prepare_tree if entry['kind'] == 'git-tree' else prepare_files
        operation(name, entry, args.sources, args.check)
        print(f'{name}: verified')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
