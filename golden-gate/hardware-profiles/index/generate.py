#!/usr/bin/env python3
"""Offline inventory for GG-I01/GG-I07. Never probe a machine or select a patch."""
import argparse
import ast
from collections import Counter, defaultdict
import hashlib
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys

HERE = Path(__file__).resolve().parent
VM = {"Intel Virtual Machine", "Parallels17,1", "VMware7,1"}


def require(ok, label):
    if not ok:
        raise ValueError(label)


def read(path):
    return json.loads(path.read_bytes())


def encode(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=2, sort_keys=True) + "\n").encode()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def git(root, *args):
    return subprocess.check_output(["git", "--no-replace-objects", "-C", root, *args])


def verify_repo(root, pin, checkout=False):
    ref = pin["commit"]
    require(git(root, "rev-parse", ref + "^{tree}").decode().strip() == pin["tree"], ref)
    if not checkout:
        return
    # Compare raw bytes, including ignored files. Do this before loading patches.py.
    expected = {}
    for entry in git(root, "ls-tree", "-rz", ref).split(b"\0"):
        if not entry:
            continue
        meta, name = entry.split(b"\t", 1)
        mode, kind, oid = meta.decode().split()
        if kind == "commit":
            continue  # no submodules needed
        require(mode in ("100644", "100755"), name)
        expected[name.decode()] = oid
    for folder, dirs, names in os.walk(root):
        if Path(folder) == root:
            dirs[:] = [d for d in dirs if d != ".git"]
            names = [n for n in names if n != ".git"]
        for d in dirs:
            require(not (Path(folder) / d).is_symlink(), d)
        for name in names:
            path = Path(folder) / name
            key = path.relative_to(root).as_posix()
            require(not path.is_symlink() and path.is_file() and key in expected, key)
            require(blob(path.read_bytes()) == expected.pop(key), key)
    require(not expected, "incomplete checkout")


def oclp_files(root, pins):
    inputs = {}
    for path, oid in pins["oclp"]["blobs"].items():
        data = (root / path).read_bytes()
        require(blob(data) == oid, path)
        inputs[Path(path).name] = data
    require(inputs["LICENSE.txt"] == (HERE / "OCLP-LICENSE.txt").read_bytes(), "license")
    versions = [ast.literal_eval(n.value) for n in ast.walk(ast.parse(inputs["constants.py"]))
                if isinstance(n, ast.AnnAssign) and getattr(n.target, "attr", "") == "patcher_support_pkg_version"]
    require(versions == [pins["psp"]["tag"]], "PSP version")
    return inputs


def apple(historical, source):
    base = set(historical["models"]) - VM
    require(len(base) == 121 and VM <= historical["models"].keys(), "Intel selection")
    require(historical["darwin"]["build"] == "25G332", "donor")
    node, = [n.value for n in ast.parse(source).body
             if isinstance(n, ast.Assign) and n.targets[0].id == "smbios_dictionary"]
    rows, boards = {}, defaultdict(list)
    for key, fields in zip(node.keys, node.values):
        name = key.value
        model = name.split("_v")[0]
        if model not in base:
            continue
        require(name not in rows, name)
        spec = {k.value: v for k, v in zip(fields.keys, fields.values)}
        board = ast.literal_eval(spec["Board ID"])
        require(isinstance(board, str) and board, name)
        if name == model:
            require(board == historical["models"][name]["board_id"], name)
        boards[board].append(name)
        rows[name] = dict(model=model, board_id=board,
                          cpu=ast.unparse(spec["CPU Generation"]).removesuffix(".value").split(".")[-1],
                          gpu=[ast.unparse(item).split("device_probe.")[-1] for item in spec["Stock GPUs"].elts],
                          wireless=ast.unparse(spec["Wireless Model"]).split("device_probe.")[-1])
    require(base <= rows.keys() and len(rows) == 137 and len(boards) == 135, "variants")
    shared = {k: sorted(v) for k, v in boards.items() if len(v) > 1}
    vm = {k: historical["models"][k]["board_id"] for k in VM}
    return dict(records=rows, shared_boards=shared, vm=vm,
                donor=historical["darwin"]["build"], donor_oclp=historical["source_commit"])


def apple_keys(records, *, kind, model, board_id):
    """Return exact inventory keys only. Never infer identity from a spoofed model."""
    if kind != "apple" or not model or not board_id:
        return []
    matches = [k for k, row in records.items()
               if row["model"] == model and row["board_id"] == board_id]
    return matches if len(matches) == 1 else []


def pci(inputs):
    vendors = {}
    for cls in ast.parse(inputs["device_probe.py"]).body:
        if isinstance(cls, ast.ClassDef):
            for field in cls.body:
                if isinstance(field, ast.AnnAssign) and getattr(field.target, "id", "") == "VENDOR_ID" and field.value:
                    vendors[cls.name.lower()] = ast.literal_eval(field.value)
    lists, pairs = {}, defaultdict(list)
    for cls in ast.parse(inputs["pci_data.py"]).body:
        if not isinstance(cls, ast.ClassDef):
            continue
        vendor = vendors[cls.name.removesuffix("_ids")]
        for field in cls.body:
            if not isinstance(field, ast.Assign) or not isinstance(field.value, ast.List):
                continue
            key = cls.name + "." + field.targets[0].id
            ids = ast.literal_eval(field.value)
            require(key not in lists, key)
            lists[key] = len(ids)
            for position, device in enumerate(ids, 1):
                pairs[f"{vendor:04x}:{device:04x}"].append([key, position])
    require((len(lists), sum(lists.values()), len(pairs)) == (42, 1055, 1034), "PCI coverage")
    return dict(lists=lists, pairs=pairs)


def recipes(hao, pins):
    module = runpy.run_path(str(hao / pins["hao"]["digest_source"]))
    root = str(hao / "patches")
    packs = {}
    for p in (hao / "patches/packs").glob("*.json"):
        obj = read(p)
        packs[p.stem] = dict(path=p.relative_to(hao).as_posix(), sha256=sha(p.read_bytes()),
                             kind=obj.get("kind"), phase=obj.get("phase"))
    recipes, hits = {}, {}
    for name in module["patch_names"](root):
        path = Path(module["recipe_file"](name, root))
        if not path.is_file():
            continue
        recipe = read(path)
        require(recipe["schema"] == 3 and name not in recipes, name)
        digest = module["recipe_digest"](name, root)
        payload = b"".join(k.encode() + b"\0" + t.encode() + b"\n"
                           for k, t in module["digest_parts"](name, root))
        require(sha(payload) == digest, name)
        proofs = []
        for ordinal, row in enumerate(recipe.get("proven_on", []), 1):
            require(row["model"] == "MacBookPro9,2", name)
            same = row["digest"] == digest
            if same:
                require(name not in hits and (row["os"], row["donor"]) == ("26B131", "25G342"), name)
                hits[name] = digest
            proofs.append(dict(row=ordinal, model=row["model"], os=row["os"], donor=row["donor"],
                               recorded_digest=row["digest"], matches=same))
        recipes[name] = dict(path=path.relative_to(hao).as_posix(), pack=recipe.get("pack"),
                             status=recipe["status"], recipe_digest=digest, proven_on=proofs)
    counts = Counter(v["status"] for v in recipes.values())
    require(len(packs) == 14 and len(recipes) == 66, "recipe count")
    require(counts == {"tested": 55, "experimental": 3, "dev": 8}, "raw status")
    sizes = [len(v["proven_on"]) for v in recipes.values() if v["proven_on"]]
    require((len(sizes), sum(sizes)) == (27, 34) and hits == pins["matches"], "evidence")
    return dict(schema=3, packs=packs, recipes=recipes, counts=counts)


def data(args):
    pins = read(HERE / "pins.json")
    verify_repo(args.hao, pins["hao"], checkout=True)
    verify_repo(args.runtime, pins["runtime"])
    inputs = oclp_files(args.oclp, pins)
    models = apple(read(args.hao / pins["hao"]["models"]), inputs["smbios_data.py"])
    devices = pci(inputs)
    upstream = recipes(args.hao, pins)
    catalog = read(HERE.parent / "CATALOG.json")
    profiles = {}
    for entry in catalog["models"]:
        key, path = entry["id"], entry["file"]
        raw = (HERE.parent / path).read_bytes()
        require(json.loads(raw)["id"] == key and key not in profiles, path)
        profiles[key] = dict(file=path, kind=entry["kind"], sha256=sha(raw))
        if entry["kind"] == "apple":
            require(entry["name"] in models["records"], key)
            profiles[key]["model"] = entry["name"]
    external = read(HERE / "external.json")
    sources = {}
    for row in external["sources"]:
        require(row["id"] not in sources, row["id"])
        for ref in row["subjects"]:
            require(ref in profiles or ref in models["records"] or ref in external["observations"], ref)
        sources[row["id"]] = row["subjects"]
    outputs = {"apple.json": models, "pci.json": devices, "recipes.json": upstream}
    files = {path: encode(obj) for path, obj in outputs.items()}
    manifest = {path: sha(raw) for path, raw in files.items()}
    for name in ("pins.json", "external.json", "OCLP-LICENSE.txt", "generate.py", "test_index.py"):
        manifest[name] = sha((HERE / name).read_bytes())
    index = dict(schema=1, lifecycle=["GG-I01", "GG-I07"], automatic_activation=False,
                 deployable=False, promotions=[], candidates=external["candidate_review"],
                 profiles=profiles, evidence_subjects=sources, sha256=manifest,
                 counts=dict(apple=137, base_models=121, variants=16, boards=135, vm=3,
                             pci_lists=42, pci_positions=1055, pci_pairs=1034, packs=14,
                             recipes=66, proven_recipes=27, proofs=34, digest_matches=3))
    files["index.json"] = encode(index)
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("hao", "oclp", "runtime"):
        parser.add_argument("--" + key, required=True, type=Path)
    parser.add_argument("--write", action="store_true", help="regenerate the four derived files")
    args = parser.parse_args()
    require(sys.flags.isolated and sys.dont_write_bytecode, "use python3 -I -B")
    outputs = data(args)
    for name, raw in outputs.items():
        dest = HERE / name
        require(not dest.is_symlink(), name)
        if args.write:
            dest.write_bytes(raw)
        else:
            require(raw == dest.read_bytes(), name)
        print(sha(raw), name)


if __name__ == "__main__":
    main()
