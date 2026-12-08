# A/B repairs and probes for MacBookPro9,1

[Română — original record](PROBE-A-B.md) · [A/B history](ISTORIC-A-B.en.md)

Read sources with branch `golden-gate/mbp91-stage-1`. The `diagnostics` directory preserves Finder/IconServices, Dock, windows, battery and menu-bar probes, tools for Image B and Intel/NVIDIA reference. Finder–Elgato probe is experimental; no documented physical result identified. Manifests fix reference component and image hashes.

The `.in` files are inactive templates. They retain original model, build, user, volume, snapshot, provenance and USB identity checks. Fill operator values only from your own receipts and inventory. Original A/B image hashes remain unchanged. Keep completed private copies outside the repository.

From `golden-gate`, the first command displays the empty private profile schema. The second prepares files only in a new operator-selected directory.

```sh
python3 -IB Configureaza-sabloane-AB.py
python3 -IB Configureaza-sabloane-AB.py --profil /private/path/profile.json --destinatie /private/path/probe-AB
```

`UUID_A_PROTECTED_1` through `UUID_A_PROTECTED_4` are the four other protected A media identities in the original inventory, besides A's group. `SNAPSHOT_ID` and `BLESS` come from the same intervention's receipt for that snapshot. `B_IMAGE_DIRECTORY` identifies historical assembly under `.work/b-kit-staging`. Scripts requiring private builder directories and receipts also check their existence. Set `GOLDEN_GATE_RUNTIME_TOOLS` to the verified runtime's `tools` directory for the call-unit generator.

NTFS/exFAT probes on configured B: [original volume kit instructions](kit-volume/Citeste.md). Inventory, implementation identification, explicit read-only mount, `ro,auto` rules and post-login log have separate outcomes. Run synthetic tests from repository root:

```sh
python3 -IB -m unittest discover -s golden-gate/kit-volume -p 'test_*_b.py'
```

Historical templates are not a current deployment recipe.
