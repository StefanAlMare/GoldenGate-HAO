# Recuperare surse istorice ICON-R4 — 11 decembrie 2026

[English](README.md) · [Închiderea surselor](../README.ro.md) · [Audit](AUDIT.json)

Deltele exacte, realizate la 4 decembrie 2026, sunt arhivate pentru proveniență, nu admise drept reparație activă. Inventarul istoric are 778 de rânduri și 16 lipsuri raportate; nu reprezintă lista instalată actuală. Șapte documente originale rămân private. Cele patru unități de interfață HAO anterioare sunt neschimbate; a cincea adaugă unitatea ABI IconServices istorică. Delta tranzacției conservă tabelele walk/call/objc-enum efective și rândurile IF existente. Nu s-a efectuat nicio probă fizică nouă. ICON-R3 a fost candidat izolat; aplicarea Data-only ICON-R4 rev5/rev6 nu a demonstrat efectul noii unități; rev7 a fost întrerupt, iar rev8 a intrat în crash loop Metal archive. Nu se confundă cu reparația Kepler ulterioară sau acceptanța Weather.

## Reproducerea sursei composer verificate (fără instalare)

Dintr-un checkout normal al repository-ului, cu Git și Python 3 instalate:

```sh
python3 golden-gate/source-closure/recovery-20261211-icon-r4/replay.py
```

Utilitarul citește composerul R3 fixat în Git, verifică digestul deltei, fiecare hunk la poziția originală și SHA-256 al rezultatului istoric. Nu execută Ruby, nu instalează definiții și nu modifică checkout-ul. Sursa reprodusă este [reference/compose-runtime.rb](reference/compose-runtime.rb).

## Sursa transaction — HOLD

Sursa R3 publicată nu este preimaginea istorică exactă: trei din patru contexte apar la poziții deplasate, iar al patrulea nu corespunde. Trebuie recuperat originalul `pkg/transaction.rb`. Delta rămâne neschimbată. După recuperare, verifică sursa locală fără să o rulezi:

```sh
python3 golden-gate/source-closure/recovery-20261211-icon-r4/replay.py --transaction-base /cale/catre/pkg/transaction.rb
```

Utilitarul acceptă numai pozițiile exacte și digestul final consemnat. Nu regenerează pachetul offline sau definițiile de referință; ambele rămân ținte istorice de reproducere neînchise, fără admitere în instalare. Arhiva nu autorizează modificări macOS/OCLP/PSP/EFI sau ale manifestului activ.
