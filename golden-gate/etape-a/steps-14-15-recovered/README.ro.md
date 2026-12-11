# MBP9,1 — etapele istorice 14–15, diagnosticarea primei porniri

[English](README.md) · [Predare și digesturi](INTAKE.json) · [Etapa A](../INDEX.md)

Colectorul Step 14 și rapoartele Step 14/15 originale au fost citite din arhiva Tahoe. Colectorul este conservat ca text istoric, cu patru UUID-uri APFS/partiție specifice calculatorului înlocuite prin valori sintetice. Nu este o rețetă actuală și nu trebuie executat asupra unui disc. Folosea biblioteca standard Python, utilitare native Tahoe și montarea read-only a volumelor Golden externe care lipseau. Raportul brut conține identificatori și loguri private; publicăm numai rezultatele limitate și digesturile originale.

Step 14 a colectat 630 de fișiere înregistrate și 20 de comenzi; raportul are zero erori și două elemente lipsă. Au fost copiate 587 fișiere unified log și recuperate cinci tracev3. Decodificarea a returnat 65, cauza a rămas nedeterminată. Step 15 a raportat instalarea observatorului, dar colectarea a produs zero octeți și zero porniri/finalizări ale observației. Cele două manifeste de instalare sunt identice; scriptul observator și șablonul launchd consemnate nu există între membrii inspectați. Cele 14 utilitare native Apple nu se redistribuie. [Observatorul Step 16](../probe-16-19/step16-recovered/README.ro.md) ulterior este o sursă distinctă, nu un substitut pentru Step 15.

## Verificarea sursei Python arhivate (fără execuție sau acces la disc)

Din rădăcina repository-ului, cu Python 3 instalat:

```sh
python3 - <<'PY'
import ast, hashlib, json
from pathlib import Path
p = Path("golden-gate/etape-a/steps-14-15-recovered")
audit = json.loads((p / "INTAKE.json").read_text())
data = (p / "collector.py.txt").read_bytes()
assert hashlib.sha256(data).hexdigest() == audit["collector"]["public_sha256"]
ast.parse(data.decode("utf-8"))
print("PASS: digestul arhivei si sintaxa Python")
PY
```

Verificarea acoperă numai integritatea și sintaxa. Sursa originală include identificarea istorică fixă a țintei și un worker sudo, iar versiunea anonimizată deliberat nu poate identifica ținta originală. Nu înlocui UUID-urile sintetice pentru a rula un installer. O implementare nouă de diagnostic trebuie să respecte detectarea dinamică și autorizarea explicită GG-ARCH-2.3. Fără probă fizică nouă sau afirmație de cauză.
