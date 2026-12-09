# tools/ — unelte Python și shell folosite de scripturi

- `s2/`, `r5b/`, `r6/`: construirea cache-ului Cryptex (`*_make.py`, `*_cryptex.py`), citirea înapoi și verificarea sloturilor (`*_readback.py`), exporturile.
- `usdz/`:
  - `gg_usd_world.py`: simulează pe cache-urile reale ce imagini ar intra în lumea USD oaspete;
  - `gg_dsc_sym.py`: simbolizează adresele din dyld cache prin exporturi;
  - `gg_dsc_imports.py`: recensământul importurilor.
- `xcode/`: inventarul aplicațiilor doar-arm64 (`gg_lsinv.py`) și instalarea stratului root.
- `iss042/`: exporturile Metal native.
- `remote/`: părțile de probă care rulează pe MacBook prin SSH.

## Subfoldere
- `iss042/`
- `r5b/`
- `r6/`
- `remote/`
- `s2/`
- `usdz/`
- `xcode/`
