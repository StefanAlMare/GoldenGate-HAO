# GG-C2-05 — Inventarul componentelor GG native pentru Penryn · CORE2

Data: 09.12.2026, 00:50. Doar citire pe iMac (nimic pe P5Q). Lecție din MBP91, folosită aici doar ca date: arborii de build E.

## Metodă
- 20806 fișiere Mach-O x86_64 găsite în GG-R6C, GG-FACETIME-R1, GG-METAL-*, GG-AIRDROP-R1, GG-MBP91-R49, GG-R5B și hao-patcher-mbp91/store; 3242 unice (sha256).
- Fiecare scanat cu gg_c2_isa_boundary (kitul P8): SSE4.2, POPCNT, AVX, BMI, AVX-512, LZCNT, TZCNT. Ieșirea: isa-scan-gg-native-mbp91.tsv (+ .signers.tsv).

## Componentele GG native din Build E actual
| Componentă | SSE4.2/POPCNT | AVX/BMI/AVX-512 | LZCNT | Pe Penryn |
|---|---|---|---|---|
| gg-win | 0 | 0 | 0 | gata |
| libGGMetalABI-R6C (adaptorul) | 0 | 0 | 0 | gata |
| libGGMetalABI-ADAPTER-R1 | 0 | 0 | 0 | gata |
| libGGMetalABIIngress | 0 | 0 | 0 | gata |
| libGGWSCADisplayGuard | 0 | 0 | 0 | gata |
| libhao_identity-r4 | 0 | 0 | 0 | gata |
| **libhao (runtime-ul GG, profil Ivy) și variantele lui, ex. libhao-GENRES-BARE-r1 (AirDrop)** | **43/5, 3/3** | avx 26/3, evex 32/1 (gardate CPU) | 0 | **trebuie refăcut pe profilul Penryn** |

## Restul
- dyld din system-view (R5B/R6C/R6D/R6E): AVX/BMI doar în AccelerateCrypto/corecrypto SHA *_AVX1/_AVX2, alese după CPUID: gata, cu CPUID nefalsificat.
- Kernelul 26B131 și KDK 25G342: AVX/AVX-512 doar în căile gardate (xsave). Fundația pentru 25G429 se tratează în C2-06.
- iCBE-real.dylib (metal-argbuf, pasul 10, 18.11): POPCNT 9/9. Din istoria MBP91; de verificat dacă mai e în Build E înainte de C2-06.
- python, openssl, ipsw, ocvalidate: unelte care rulează pe iMac, nu pe țintă.

## Concluzie
Singura componentă GG nativă care nu e gata pentru Penryn este libhao. Pasul C2-05 real: modificările Golden ale libhao (GoldenGate-HAO peste hao-runtime) aduse peste profilul Penryn (core2/penryn-p1 @ 3491892), apoi P9 pe P5Q.
