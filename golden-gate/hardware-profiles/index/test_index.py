#!/usr/bin/env python3
"""Offline inventory regression tests. No network, detection or device access."""
from collections import Counter
import hashlib
import json
from pathlib import Path
import runpy
import unittest

HERE = Path(__file__).resolve().parent
gen = runpy.run_path(str(HERE / "generate.py"))


def load(name):
    return json.loads((HERE / name).read_bytes())


class Inventory(unittest.TestCase):
    def test_hashes(self):
        for name, value in load("index.json")["sha256"].items():
            self.assertEqual(value, hashlib.sha256((HERE / name).read_bytes()).hexdigest())

    def test_models(self):
        data = load("apple.json")
        rows = data["records"]
        self.assertEqual((len(rows), len({r["model"] for r in rows.values()})), (137, 121))
        self.assertEqual(len(set(r["board_id"] for r in rows.values())), 135)
        self.assertEqual(set(data["vm"]), gen["VM"])
        for name, row in rows.items():
            self.assertNotIn(row["cpu"], ("CPUGen", "value", ""))
            self.assertEqual(gen["apple_keys"](rows, kind="apple", model=row["model"],
                                               board_id=row["board_id"]), [name])

    def test_no_fallback(self):
        rows = load("apple.json")["records"]
        for kind, model, board in [("apple", "", "Mac-F4218EC8"), ("apple", "iMac9,1", ""),
                                   ("hackintosh", "MacBookPro9,2", "Mac-6F01561E16C75D06"),
                                   ("apple", "MacBookPro9,1", "Mac-6F01561E16C75D06"),
                                   ("apple", "Unknown", "Mac-F221BEC8"),
                                   ("apple", "VMware7,1", "440BX Desktop Reference Platform")]:
            self.assertEqual(gen["apple_keys"](rows, kind=kind, model=model, board_id=board), [])
        rows["test"] = rows["MacBookPro9,2"]
        self.assertEqual(gen["apple_keys"](rows, kind="apple", model="MacBookPro9,2",
                                           board_id=rows["test"]["board_id"]), [])

    def test_pci_positions(self):
        table = load("pci.json")
        positions = [(k, pos) for group in table["pairs"].values() for k, pos in group]
        self.assertEqual((len(table["lists"]), len(positions), len(table["pairs"])), (42, 1055, 1034))
        self.assertEqual(sorted(positions), sorted((k, i + 1) for k, size in table["lists"].items()
                                                   for i in range(size)))

    def test_proof_scope(self):
        data = load("recipes.json")
        self.assertEqual(len(data["packs"]), 14)
        rows = data["recipes"]
        self.assertEqual(Counter(r["status"] for r in rows.values()), dict(tested=55, experimental=3, dev=8))
        proofs = [(key, p) for key, r in rows.items() for p in r["proven_on"]]
        self.assertEqual((len(set(k for k, p in proofs)), len(proofs)), (27, 34))
        self.assertEqual({p["model"] for k, p in proofs}, {"MacBookPro9,2"})
        hits = [(k, p["recorded_digest"]) for k, p in proofs if p["recorded_digest"] == rows[k]["recipe_digest"]]
        self.assertEqual(len(hits), 3)
        self.assertEqual(dict(hits), load("pins.json")["matches"])

    def test_evidence(self):
        index = load("index.json")
        self.assertFalse(index["automatic_activation"] or index["deployable"] or index["promotions"])
        sources = load("external.json")["sources"]
        self.assertEqual(len(set(s["id"] for s in sources)), 16)
        self.assertTrue(all(c["source"] in index["evidence_subjects"] for c in index["candidates"]))
        for key, row in index["profiles"].items():
            path = HERE.parent / row["file"]
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), row["sha256"])
            self.assertEqual(json.loads(path.read_bytes())["id"], key)
        for s in sources:
            self.assertTrue(s["limits"] and s["author"] and s["rights"])
            if s["kind"] != "issue":
                self.assertRegex(s["commit"], r"^[a-f0-9]{40}$")
                for oid in s["reviewed_blobs"].values():
                    self.assertRegex(oid, r"^[a-f0-9]{40}$")


if __name__ == "__main__":
    unittest.main()
