# Golden Gate · CORE2 · handover R3 (09.12.2026)

[Construire pas cu pas](../../../BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


Golden Gate (macOS 26B131, Darwin 27.2.0, Build E) pe un PC Core 2: ASUS P5Q, Intel Core 2 Quad Q9300 (Penryn, fără SSE4.2/POPCNT/AVX), GTX 780 Ti.
Programele ARM rulează prin HAO, cu un profil Penryn în motorul comun (fără falsificare CPUID).

Începe cu **`GG-C2-HANDOVER-CHATGPT-R3.md`**: ce s-a făcut, ce merge, ce nu, prioritățile și regulile proprietarului.

| Fișier / folder | Ce este |
|---|---|
| `GG-C2-PATCH-REGISTRY.json` (R32) | toate problemele (ISS) și patch-urile (rețete), cu stare și dovezi |
| `GG-C2-HARDWARE-PROFILE.json` (R3) | profilul hardware și starea Golden E0 |
| `LESSONS-FROM-MBP91.md` | lecțiile din subproiectul MacBook Pro 9,1, doar text |
| `C2-00` … `C2-05` | inventar, scanere ISA, probe P1–P9 pe P5Q, diff-urile HAO Penryn |
| `C2-06` | imaginea E0: asamblare, manifest, fragmentul EFI (pentru proprietar), revenirea la Tahoe, `E0/kit` (scripturile 06–16 și fragmentul USB LOWDMA), sursele ws-scheduler |

Nu conține imagini de disc, binare Apple, kexturi, config.plist sau rapoarte brute de pe mașină.
Integritate: `shasum -a 256 -c SHA256SUMS.txt`. Ramurile HAO Penryn sunt locale; nimic nu se publică fără acordul proprietarului.
