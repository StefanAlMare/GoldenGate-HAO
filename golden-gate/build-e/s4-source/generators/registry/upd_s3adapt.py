p='data.py'; s=open(p,encoding='utf-8').read()
import re
for rid,old,new in [
 ('GG-METAL-COMPILER-GUARD','stare="CANDIDAT r1 — scris și verificat sintactic, neconstruit;','stare="CANDIDAT r1 — CALIFICAT în GG-S3-Adaptor 10.12 01:51–01:53 (PASS 20/0; adaptorul S3 aa4dc452, UUID 53D3BDB7; autotest: conținere SIGSEGV cu captura CONTAINED, înlănțuire, trecere directă în alte procese); urmează'),
 ('GG-METAL-ABI-DIAG-QUIET','stare="CANDIDAT r1 — scris, neconstruit; verificat de GG-S3-Adaptor','stare="CANDIDAT r1 — CALIFICAT 10.12 01:52 în adaptorul S3 aa4dc452: 0 linii fără variabilă, 2 cu ea; verificat de GG-S3-Adaptor'),
 ('GG-HAO-IDENTITY-ADMIT','stare="CANDIDAT r5g — neconstruit;','stare="CANDIDAT r5g — CONSTRUIT 10.12 01:53 (build/libhao_identity-r5g.dylib ddef0dd5, UUID 5A4F6845; admite adaptorul S3 53D3BDB7);'),
]:
    assert s.count(old)==1,(rid); s=s.replace(old,new)
open(p,'w',encoding='utf-8').write(s)
q='profile.py'; t=open(q,encoding='utf-8').read()
o='⇒ L1 fbafeff5 acceptat pentru S3)'
assert t.count(o)==1
t=t.replace(o,'⇒ L1 fbafeff5 acceptat pentru S3; GG-S3-Adaptor 01:53 PASS 20/0: adaptor S3 aa4dc452 / 53D3BDB7, identitate r5g ddef0dd5)')
open(q,'w',encoding='utf-8').write(t)
