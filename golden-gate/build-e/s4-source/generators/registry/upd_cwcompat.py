import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-039','DE EVALUAT DUPĂ S3 (info firul Core 2, 10.12 12:03): Build E a omis straturile HAO corewifi_compat și golden-gate-corespotlight-compat (Recipe-plan.json: verified_inputs.corewifi_compat=false); corewifi_compat adaugă și -activateWithCompletion:, folosit de sharingd. Candidat pentru MBP91 după S3, cu artefacte proprii MBP91 (logica GG-C2-63-COMPAT.sh, fără fișierele Core 2); întâi verificarea doar-citire a căderilor symptomsd de pe MacBook. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
