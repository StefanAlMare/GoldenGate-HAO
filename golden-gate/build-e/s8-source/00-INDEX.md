# [MBP91] GG-HANDOVER-CHATGPT-R8 — index (ce se dă lui ChatGPT)

**Se dă un singur pachet:** `GG-HANDOVER-CHATGPT-R8-MBP91.zip` (+ `.sha256`). Conține tot ce trebuie; nimic altceva din firele anterioare nu mai trebuie atașat.

## Ordinea de citire
1. `HANDOVER.md` — starea S8, ce s-a schimbat de la R2, ce e deschis, deciziile strategice, §5b (verificarea patch-urilor de dinainte de 06.12).
2. `GG-RECONCILIERE-S8-R1.md` — starea reconciliată S8: acceptanța, clasificarea fiecărei rețete (instalat/acceptat, redundant, candidat, retras), symptomsd, Wi-Fi.
3. `MBP91/registry-current/` — registrul, profilul și manifestul reconciliate (versiunea curentă obligatorie).
4. `RECONSTRUIRE/RECONSTRUIRE.md` → `MANIFEST-ACTIV.md` → `CONTRACTE.md` → `LIPSURI.md` — reconstrucția tuturor patch-urilor active.
5. `MBP91/GG-INVENTAR-PATCH-R1-MBP91.md`, `MBP91/patches/`, `MBP91/sources/`, `MBP91/evidence/` — detalii și dovezi.

## Depășite (nu se mai dau)
| Fișier | Înlocuit de |
|---|---|
| GG-HANDOVER-CHATGPT-R7-MBP91 (.md, .zip) | R8 (`HANDOVER.md` + tot conținutul R7) |
| Registrul/profilul/manifestul din R7 (67b8c3b3…, 7a41bb0b…, a9c2121d…) | `MBP91/registry-current/` reconciliat S8 (a95818bc…, f4e1725d…, bb0745e4…) |
| GG-RECONSTRUIRE-MBP91-R1 (.zip) | `RECONSTRUIRE/` (R2: script sigur, digesturi complete, separare pe roluri) |
| GG-RECONSTRUIRE-MBP91-R2 și R2-DELTA (.zip) | `RECONSTRUIRE/` în R8 (același conținut, registrul trimis la versiunea reconciliată) |

Livrările de surse deja date (GG-MBP91-HANDOVER-R2, GITHUB-SURSE-R1, R4-DELTA, R5-DELTA, exportul R3) rămân valabile; `RECONSTRUIRE/PROVENIENTA.tsv` arată ce fișier a fost deja dat și unde.
