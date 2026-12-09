# reports/usdz/

| Folder | Probă | Rezultat |
|---|---|---|
| `date-20261209-133321` | USDZ-Date | calea nativă nu există; recensământul importurilor C++ |
| `punte-20261209-135533` | r1 | oprită la compilare (script) |
| `punte-20261209-135856` | r2 (09) | SIGABRT 11 s, 206 refuzuri C++ (`keep/refuzuri-demangled.txt`) |
| `punte-20261209-142230` | r3 (10 r1) | blocat 120 s (`keep/sample-c10.txt`) |
| `punte-20261209-143532` | r4 (10 r2) | SIGILL 21 s, ciclu de metadate Swift |
| `punte-20261209-151251` | r5 (10 r3 + 11) | SIGSEGV 21 s, 336 de clase duble |
| `punte-20261209-155101` | r6 (10 r4) | SIGSEGV 32 s în prepare_class, 3 clase duble |
| `punte-20261209-164603` | r7 (12 + 13 + 14) | semnal 11 la 46 s în libusd_ms oaspete; 13 neexersat |

## Subfoldere
- `date-20261209-133321/`
- `punte-20261209-135533/`
- `punte-20261209-135856/`
- `punte-20261209-142230/`
- `punte-20261209-143532/`
- `punte-20261209-151251/`
- `punte-20261209-155101/`
- `punte-20261209-164603/`
