# Dovezi tehnice S9 pentru MacBookPro9,1

[English](STATUS.md) · [Checkpoint fizic S8](../s8-source/STATUS.ro.md) · [Stare](CURRENT-STATE.json) · [Matrice afirmație–fișier](CLAIM-EVIDENCE.json) · [Construire și reproducere](BUILD.ro.md)

| Etapă | Dovadă |
| --- | --- |
| Tranzacție | S9 C717523B aplicat și apoi confirmat la pornire. K1m a03a3876, L6 1758a308 și r5i 68cacc08. EFI neconfirmat. |
| MenuGuard, GG-ISS-070 | Cele cinci cazuri izolate cu gardă au trecut. Toate cele trei controale fără gardă au rămas agățate până la eliberarea de către proba de siguranță. Rezultatul se aplică probei izolate. |
| AirDrop | Bonul fizic confirmă transferurile în ambele sensuri și integritatea la receptor. |
| După pornire | 52 PASS / 0 FAIL / 0 NOT_VERIFIED. Finder GG-ISS-070: o intervenție, zero eșecuri. 9 opriri Find My și 402 modelmanagerd după AOT. [Extras](evidence/POST-BOOT.json). |
| Registru | Exportul indică 53/70. Registrul canonic S9 rămâne indisponibil. S10 are propriul registru 54/72 verificat. |
| L7 | Respins și neinstalat. Proba arhivată a consemnat 42 PASS / 4 FAIL / 3 INFO. Cele patru eșecuri GENRES au apărut după eliminarea GENRES-BARE. |
| Revenire | Planul consemnat readuce conținutul S8 din referința `77A5E856`, inclusiv K1h și r5h, cu L6 păstrat. Execuția și citirea după revenire așteaptă bonul. [Artefactele S8 și sumele de control](../s8-source/artifacts/INDEX.json). |

Delta S9 a fost recuperată. Manifestul a fost verificat pe 42 de intrări, inclusiv două nume cu codare diferită. Registrul redactat confirmă 53 de rețete. Digestul originalului neredactat este declarat separat. [Inventar](evidence/S9-DELTA-INTAKE.json) · [Arhivă publică eligibilă](evidence/GG-S9-DELTA-R1-public.zip).

Pentru starea fluxurilor, consultă [Install, Update și Repair](../../installer/README.ro.md). [Core 2](../../core2/README.ro.md) are dovezi pentru propriul hardware.
