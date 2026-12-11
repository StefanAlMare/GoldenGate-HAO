# Dovezi tehnice S9 pentru MacBookPro9,1

[English](STATUS.md) · [Checkpoint fizic S8](../s8-source/STATUS.ro.md) · [Stare](CURRENT-STATE.json) · [Matrice afirmație–fișier](CLAIM-EVIDENCE.json) · [Construire și reproducere](BUILD.ro.md)

| Etapă | Dovadă |
| --- | --- |
| Tranzacție de aplicare | Bonul de la sursă se încheie cu `GG_SNAP_S9_APLICARE=PASS`. Snapshotul S9 `C717523B` a fost selectat pentru pornire. Au fost scrise K1m `a03a3876` și identitatea r5i `68cacc08`, iar L6 `1758a308` a fost păstrat. Tranzacția consemnează citirea EFI ca `NOT_VERIFIED`. |
| MenuGuard, GG-ISS-070 | Cele cinci cazuri izolate cu gardă au trecut. Toate cele trei controale fără gardă au rămas agățate până la eliberarea de către proba de siguranță. Rezultatul se aplică probei izolate. |
| AirDrop | Ambele fișiere sintetice S9 de 3 MiB corespund sumelor SHA-256 de la sursă. Sensurile transferului și verificarea la destinație așteaptă bonul S9 după pornire. Ultima dovadă verificată din S8 arată RX PASS, iar TX a fost confirmat ultima dată în S6. |
| După pornire și probleme deschise | DOVEZI-R1 indexează 52 PASS / 0 FAIL / 0 NOT_VERIFIED, acceptanța fizică GG-ISS-070 și observațiile jetsam pentru GG-ISS-053/071. Bonul după pornire și dovezile de diagnostic originale sunt restante. |
| Registrul rețetelor | Exportul numără 53 din 70. Ultimul total canonic verificat este 51 în S8. FAT-KEXT-MOUNT și NTFS-DA-GUARD sunt consemnate distinct până la verificarea registrului S9. |
| L7 | Respins și neinstalat. Proba arhivată a consemnat 42 PASS / 4 FAIL / 3 INFO. Cele patru eșecuri GENRES au apărut după eliminarea GENRES-BARE. |
| Revenire | Planul consemnat readuce conținutul S8 din referința `77A5E856`, inclusiv K1h și r5h, cu L6 păstrat. Execuția și citirea după revenire așteaptă bonul. [Artefactele S8 și sumele de control](../s8-source/artifacts/INDEX.json). |

Materialele verificate provin din DOVEZI-R1. Rămân necesare arhiva Delta S9 R1 (prefix SHA-256 `06313ab5`), bonul `Dupa-S9-20261211-204712.txt`, registrul canonic S9 (prefix `27f66542`), sursele exacte și bonurile binarelor K1m/r5i, plus bonul de revenire după execuție. Pentru numărătoarea jetsam se cere un extras diagnostic redactat. Payload-urile Apple, EFI, tokenurile de aprobare, gazdele private și jurnalele cu localizarea reală rămân în afara dovezilor publice.

Pentru starea fluxurilor, consultă [Install, Update și Repair](../../installer/README.ro.md). [Core 2](../../core2/README.ro.md) are dovezi pentru propriul hardware.
