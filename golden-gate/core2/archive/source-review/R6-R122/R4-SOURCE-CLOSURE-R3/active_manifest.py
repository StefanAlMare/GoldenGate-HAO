#!/usr/bin/env python3
# [CORE2] Generatorul manifestului activ (SOURCE-CLOSURE-R3 §6): decide DOAR după stare_cod explicit din registru.
# Activ = stare_cod ∈ {ACTIV, ACTIV_IN_RUNTIME}. Câmpul „contabilizat” și textul narativ nu sunt citite.
import json, sys, os
B=os.path.dirname(os.path.abspath(__file__)); reg=json.load(open(os.path.join(B,'..','GG-C2-PATCH-REGISTRY.json')))
ACT={'ACTIV','ACTIV_IN_RUNTIME'}; R=reg['retete']
bad=[r['id'] for r in R if r.get('stare_cod') not in reg['stari_explicite']]
if bad: sys.exit(f'stare_cod lipsă sau necunoscută: {bad}')
out={'registru_revizie':reg['revizie'],'generator':'GG-CORE2/R4-SOURCE-CLOSURE-R3/active_manifest.py','regula':reg['stari_explicite']['regula'],
 'active':[{k:r.get(k) for k in ('id','titlu','strat','stare_cod','clasa','artefacte')} for r in R if r['stare_cod'] in ACT],
 'inactive':[{k:r.get(k) for k in ('id','titlu','stare_cod')} for r in R if r['stare_cod'] not in ACT],
 'probe_instalate_acum':reg.get('probe_instalate_acum',[])}
json.dump(out,open(os.path.join(B,'GG-C2-ACTIVE-MANIFEST.json'),'w'),ensure_ascii=False,indent=1)
print(reg['revizie'],len(out['active']),'active;',[(x['id'][-3:],x['stare_cod']) for x in out['inactive']])
