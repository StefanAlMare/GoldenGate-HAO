# Delta ordonată libhao L9

| Pas | Arborele | Ce adaugă | Unde e sursa |
|---|---|---|---|
| bază | **L6 9c35a9bb** = L1 c3c11435 + 26 r1 59b5d58f | libhao instalată în S8, S9 și S10 (1758a308) | predări anterioare |
| + 27 | **42612d45** (= L8) | GG-HAO-MAINSTACK-KEEP r1 `b4b33ecd…` (GG-ISS-071), doar `src/runtime.c` → 82878103 | **deja predat în S10**: `C-ISS071-053/libhao/27-HAO-MAINSTACK-KEEP-r1.patch` |
| + 28 r2 | **4195ee07** | GG-HAO-XPC-USERSESSION r2 `c801dd0daf573914c19e09dabd70a55f5e156427fe3437811624153ed3fea85b` (GG-ISS-068): `src/xpc_session.c` nou (a239f9c0), `src/bridge.c` → 052a2e58, `Makefile` → e1e872c8, `releases/runtime-files.txt` | `1-surse/` |

Arborele L8 a fost construit și calificat (predat în S10), dar nu a fost instalat. L9 îl conține.

## Rezultatul

- `libhao.dylib` L9: sha256 `666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f`, 4 872 592 B, UUID FC8BC121-EFBB-301A-8C35-3B483D5624E7. Fișierul e în `5-artefact/`.
- Exporturile sunt identice cu L6 (pasul 2 din bon).
- Lista celor 19 patch-uri fixate e în bonul `L9-Construire-20261212-155756.txt`, pasul 0. Ordinea e cea de mai sus.

## Retras, nu face parte din L9

**28 r1** (251bdbd7, arbore 5a535bea) folosea `xpc_connection_set_target_user_session_uid`. Pe macOS, funcția oprește procesul (GG-L9-XUS-Root r1, 12.12 04:34). A fost construit doar într-un L9 de probă (5bf538e4), care nu a fost instalat. Istoricul e în registru.

## Starea lui 28 r2 după instalare (S11)

28 r2 este instalat, dar **nu rezolvă GG-ISS-068**:
- bluetoothd rulează nativ, fără libhao (GG-ISS068-Nativ, 18:06), deci interpunerea nu ajunge la el;
- registrul îl marchează „propus de scos”.

Scoaterea se face numai după ce se verifică faptul că 28 r2 nu ajută alte procese HAO (condiția proprietarului).
