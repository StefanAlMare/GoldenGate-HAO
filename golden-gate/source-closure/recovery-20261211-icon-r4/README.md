# ICON-R4 historical source recovery — 11 December 2026

[Română](README.ro.md) · [Source closure](../README.md) · [Audit](AUDIT.json)

These exact 4 December 2026 authored deltas are archived for provenance, not admitted as an active fix. The historical inventory contains 778 rows and 16 reported gaps, not a current installed-recipe list. Seven original records remain private. The four previous HAO interface units are unchanged; the fifth adds the historical IconServices ABI unit. The transaction delta preserves effective walk/call/objc-enum tables and existing IF rows. No new physical test was performed. ICON-R3 was an isolated candidate; ICON-R4 rev5/rev6 Data-only application did not demonstrate the new unit's effect; rev7 was interrupted; rev8 experienced a Metal archive crash loop. Do not equate this with the later Kepler icon fix or Weather acceptance.

## Reproduce the verified composer source (no installation)

From a normal checkout of this repository, with Git and Python 3 installed:

```sh
python3 golden-gate/source-closure/recovery-20261211-icon-r4/replay.py
```

The helper reads the pinned R3 composer via Git, checks the exact delta digest and every hunk at its original position, and verifies the output against the historical SHA-256. It does not execute Ruby, install definitions or modify the checkout. The reproduced reference source is [reference/compose-runtime.rb](reference/compose-runtime.rb).

## Transaction source — HOLD

The currently published R3 transaction source is **not** the exact historical preimage: three of four contexts occur at shifted positions and the fourth does not match. The original `pkg/transaction.rb` must be recovered. The exact delta is preserved unchanged. Once the historical source has been recovered locally, verify it without running it:

```sh
python3 golden-gate/source-closure/recovery-20261211-icon-r4/replay.py --transaction-base /path/to/historical/pkg/transaction.rb
```

The helper accepts only exact hunk positions and the recorded final output digest. It does not regenerate the offline package or reference definitions. Both remain historical unresolved reproduction targets; neither is admitted for deployment. No macOS/OCLP/PSP/EFI changes or active-manifest changes are authorized by this archive.
