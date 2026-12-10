p='data.py'; t=open(p,encoding='utf-8').read()
o="ÎNCHIS PE S3 (cu rezervă vizuală): "; assert t.count(o)==1
t=t.replace(o,"ÎNCHIS PE S3 — Vremea confirmată vizual de Alex 10.12 14:18 („merge excelent”), rezerva NOT_VERIFIED ridicată: ")
open(p,'w',encoding='utf-8').write(t)
