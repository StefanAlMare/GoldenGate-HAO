"""Regression coverage for prepared checkout rows and their committed provenance."""
import hashlib
import json
from pathlib import Path
import runpy
import subprocess
import tempfile
import unittest
from unittest.mock import patch

TOP = Path(__file__).resolve().parents[2]


class PreparedCheckout(unittest.TestCase):
    def test_release_cut_uses_only_the_committed_pin_and_refuses_tampering(self):
        with tempfile.TemporaryDirectory() as work:
            checkout = Path(work)
            metadata = checkout / 'tools/upstream'
            metadata.mkdir(parents=True)
            helper = TOP / 'tools/upstream/prepare.py'
            (metadata / helper.name).write_bytes(helper.read_bytes())
            source = b'pinned fixture\n'
            digest = hashlib.sha256(source).hexdigest()
            relative = 'src/prepared.txt'
            pins = {'dependencies': {'overlay': {
                'kind': 'git-files', 'repository': 'https://github.com/lythka/hao.git', 'commit': 'a' * 40,
                'files': [{'destination': relative, 'source': 'upstream.txt', 'sha256': digest, 'mode': '100644'}],
            }}}
            manifest = metadata / 'SOURCES.json'
            manifest.write_text(json.dumps(pins))
            for args in (
                ['init', '-q'], ['add', 'tools'], ['-c', 'user.name=Test', '-c', 'user.email=test@example.com',
                 'commit', '-qm', 'Pin upstream input'],
            ):
                subprocess.run(['git', '-C', work, *args], check=True)
            prepared = checkout / relative
            prepared.parent.mkdir()
            prepared.write_bytes(source)
            release = runpy.run_path(str(TOP / 'pipeline/release-cut'))
            classify = release['classify_record']
            with patch.dict(classify.__globals__, TOP=checkout):
                self.assertEqual(classify('fixture', (checkout, ('-', prepared)))[0], 'reproducible')
                self.assertEqual(classify('fixture', (checkout, ('f' * 64, prepared)))[0], 'unrecorded')
                self.assertEqual(release['prepared_checkout_pin'](relative)['sha256'], digest)
                second = b'changed fixture\n'
                prepared.write_bytes(second)
                pins['dependencies']['overlay']['files'][0]['sha256'] = hashlib.sha256(second).hexdigest()
                manifest.write_text(json.dumps(pins))
                self.assertEqual(classify('fixture', (checkout, ('-', prepared)))[0], 'unrecorded')
                prepared.unlink()
                self.assertEqual(classify('fixture', (checkout, ('-', prepared)))[0], 'missing')
