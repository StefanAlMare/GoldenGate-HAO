# GG-METAL-ABI-NATIVE-EXPORTS r1 (GG-ISS-042) — predare către firul R5 · 08.12.2026

Stare: PREGĂTIT ȘI VERIFICAT FĂRĂ SCRIERE pe cache-ul instalat (R7R4R1). Nu am construit nimic și nu am instalat nimic.
Decizia lui Alex (18:02 și 18:04): intră în reconstruirea următoare a cache-ului Cryptex, împreună cu GLPIN.

## 1. Exporturile (lista exactă)
| Export Metal | Duce la (adaptor) | Stare |
|---|---|---|
| `_MTLCreateSystemDefaultDevice` | `_gg_native_default_device` | redirecționat (există în G5 și GLPIN) |
| `_MTLCopyAllDevices` | `_gg_native_copy_devices` | redirecționat (există în G5 și GLPIN) |
| `_MTLCopyAllDevicesWithObserver` | `_gg_native_copy_devices_observer` | doar dacă adaptorul îl exportă: diff `adapter-GLPIN-la-ISS042.diff` (native_demand.c, +1 înveliș, +1 pereche __interpose). Fără el, etapa îl raportează „neacoperit” și nu-l atinge |
Nimic altceva: celelalte 1.533 de exporturi Metal rămân identice (verificat prin decodare completă).

## 2. Forma redirecționării
- Etapă nouă în producător, după `swift_conformance.regenerate` și înainte de `finalize-no-loaders`, cu re-semnare exact ca etapa conformance (`sign_with_uuid`, tabela de UUID-uri ale subcache-urilor actualizată, apoi main).
- Trie-ul de exporturi al Metal se re-serializează cu aceeași structură (aceleași noduri, etichete, ordine); terminalele redirecționate devin intrări obișnuite (flags 0) cu offset = învelișul din adaptor − baza Metal (pozitiv; valid la orice slide, cache-ul alunecă în bloc).
- Pe cache-ul instalat (dry-run): trie-ul nou are aceeași mărime, 46.648 B (a încăput în umplutura proprie), deci câmpul datasize NU se schimbă; se schimbă doar octeții trie-ului, toți în `dyld_shared_cache_x86_64` (fișierul principal), VM 0x7ff880d7d348, offset în fișier 0x2d2cd348. Dacă la GLPIN mărimea ar crește, etapa folosește doar spațiul nul și nereferit de după trie (312 B dovediți liberi) și schimbă câmpul datasize (4 B în antetul Metal, VM 0x7ff817610dcc); orice altceva = refuz.
- Apelanții din cache rămân pe sloturile existente; GOT-urile proprii ale adaptorului rămân prelegate spre Metal original (fără recursie).
- Integrare în driverul tău (gg_r5b_make.py sau urmașul lui), înainte de `runpy.run_path(MAKE)`:
  ```python
  sys.path.insert(0, '<Golden>/GG-ISS042-R1/tools'); import gg_iss042_exports
  gg_iss042_exports.install('<UUID-ul adaptorului G5+GLPIN>')
  ```
  Ieșirea etapei: `<work>/gg-iss042/family` + build-report.json cu `stage=gg-iss042-native-exports` și cheia `gg_iss042` (raportul, verificarea după scriere). Cheia `conformance` se păstrează (producer.build o citește).

## 3. Ce trebuie să accepte verificarea (gg_r5b_readback.py)
Apelează `gg_iss042_exports.readback(familia_nouă, familia_instalată, UUID_adaptor)`. Funcția:
- refuză dacă Metal sau trie-ul lui s-a mutat, dacă mulțimea exporturilor diferă, dacă vreun export ne-redirecționat are altă valoare sau dacă un export redirecționat nu duce exact la învelișul din adaptorul NOU;
- întoarce `allowed_ranges`: singurul interval din imaginile Apple exceptat de la comparația octet cu octet = trie-ul Metal (VM 0x7ff880d7d348, 46.648 B) și, doar dacă mărimea s-a schimbat, câmpul datasize (4 B). Restul Metal și toate celelalte imagini Apple rămân octet cu octet.
Proba negativă făcută acum: readback pe familia instalată (fără redirecționare) → REFUZ „redirecționare lipsă” (corect).

## 4. Calificare
Offline pe iMac (automat, în construire): planul + verificarea după scriere (trie scris = trie planificat, redirecționările decodate), readback-ul de mai sus, plus `--dry-run` pe familia nouă. Fizic, după instalare (în acceptanța snapshotului, fără probă separată): tgtest/tgtestc x86_64 neschimbate pe GT 650M → 22/22 cu `GG_E_R4_ABI PREPARED` + `RENDER_CONVERTED`; tgsplit construit `-arch x86_64` A–G pe ambele GPU; Safari → Configurări; sticla NVIDIA = Intel și fără pâlpâire (BUFCOH neatins); Dock/ControlCenter/Vremea ca în R5B.

## 5. Ce nu atinge
Reparația pâlpâirii NVIDIA (BUFCOH în K1f + ingress-ul WindowServer): neatinsă; WindowServer își cere dispozitivul din SkyLight (deja prin sloturi) și ingress-ul face prepare, care e idempotent. Procesele HAO: identitatea face prepare la dlopen-ul Metal, înaintea oricărui apel; același adaptor, o singură instanță (nu se repetă ISS-050). Nicio modificare în HAO, EFI, OCLP, PSP.

## 6. Fișiere (GG-ISS042-R1/, SHA256SUMS)
- `tools/gg_iss042_exports.py` — etapa, verificarea și readback-ul (copie și în Golden/GG-ISS042-R1/tools).
- `adapter/native_demand.c`, `adapter-GLPIN-la-ISS042.diff` — învelișul pentru al treilea export (sintaxă verificată -Wall -Wextra -Werror).
- `GG-ISS042-R1-Studiu.md` — cauza.
