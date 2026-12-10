import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-032','DEFECTUL HAO REPARAT DE L1 (GG-L1-Calificare r2, 10.12 01:27–01:49, rapoarte/L1-Calificare-20261210-012719.txt + -keep): libhao L1 fbafeff5 (UUID E1F74400, arbore c3c11435, identic bit cu bit cu F din R15) — 29 PASS; Preview + cubul: selectorul dealloc din CoreRE PATCH-UIT (C: nepatch-uit), FĂRĂ eliberarea greșită (C: „pointer being freed was not allocated”), 296/18440 selectoare din cod nepatch-uite static (acoperite la rulare de 20). Preview ajunge acum până la randare (MTKView draw) și se oprește după 62 s în aserțiunea Metal „-[MTLHeapDescriptorInternal validateWithDevice:]: Heap Descriptor Validation — Placement heap type is not supported” la newHeapWithDescriptor: pe NVMTLHeap = LIMITA HARDWARE deja consemnată (GT 650M fără heap-uri Placement; decizia Alex 10.12 00:05: nu se repară, doar HAO). Singurul FAIL al scriptului (criteriul „viu la 120 s”) este această limită, nu HAO ⇒ L1 ACCEPTAT pentru tranzacția S3 (fără reluarea calificării). || ')
upd('GG-ISS-032','GG-L1 06..21 libhao fbafeff5 (ACCEPTAT 10.12 01:55 pentru S3; defectul HAO închis, rămâne limita hardware Placement) || ',col=5)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='lanțul GG-S3-Adaptor → Construire r2 → Calificare r2 pe iMac, nimic instalat)'
assert t.count(o)==1
t=t.replace(o,o[:-1]+'; L1 01:49: defectul HAO al Preview reparat (dealloc patch-uit, fără eliberare greșită), Preview se oprește la limita hardware Placement heap ⇒ L1 fbafeff5 acceptat pentru S3)')
open(q,'w',encoding='utf-8').write(t)
