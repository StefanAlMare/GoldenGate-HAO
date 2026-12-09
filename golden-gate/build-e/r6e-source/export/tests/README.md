# tests/ — teste unitare, sonde și fixture-uri

- `gg_trie_sim.c`: simularea gărzii trie GL (r1 corectat: nu se mai reapelează singură). Versiunea veche e în `arhiva/`.
- `K1Oracle.*`, `gg_kna_probe.m`: oracolul Kepler și sonda KEPLER-NATIVE-ADMIT.
- `gg_glpin_*`: sondele GLPIN (fals, local, probă).
- `gg_spot_probe.c`: sonda Spotlight (getterul lipsă).
- `gg-win.c`, `gg-cub.usda`: fereastra minimă și cubul USD folosite la probele Preview. Versiunea `.usdz` e binară și nu e inclusă; se obține cu `usdzip` din `.usda`.
- `fixtures/`: programele Swift pentru probele AirDrop (GENRES, ERRBOX).

## Subfoldere
- `arhiva/`
- `fixtures/`

## Fișiere
| Fișier | Mărime (B) | sha256 (12) |
|---|---|---|
| `K1Oracle.h` | 209 | fdeaa8dc41bf |
| `K1Oracle.m` | 8040 | 6f5e77ce8bb8 |
| `gg-cub.usda` | 248 | eb48afc7f0b1 |
| `gg-win.c` | 1116 | 308437d87261 |
| `gg_glpin_fake.c` | 1131 | 3889f62248ad |
| `gg_glpin_local.c` | 2193 | d50412bcaf68 |
| `gg_glpin_probe.m` | 6480 | 800ac779a09c |
| `gg_kna_probe.m` | 3363 | 51a2edb94a01 |
| `gg_spot_probe.c` | 6206 | 7fbdc94f5691 |
| `gg_trie_sim.c` | 3886 | 3e8fe402da1b |
