import ast
p='data.py'; s=open(p,encoding='utf-8').read()
lines=s.split('\n')
def upd(iid, log_pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=log_pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-032','DECIZIA LUI ALEX 10.12 00:05: vizualizarea 3D USDZ în Preview = LIMITĂ HARDWARE (plăcile fără MTLGPUFamilyMac2, fără heap-uri Placement); NU se emulează în stratul Metal GG. Se repară doar defectul HAO (cauza 1: eliberarea obiectelor ObjC construite de cod oaspete în memoria proprie), pentru tot sistemul, în libhao L1. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='generatorul de șiruri ale cache-ului calificat bit cu bit pe R7R4R1)'
assert t.count(o)==1; t=t.replace(o,'generatorul de șiruri ale cache-ului calificat bit cu bit pe R7R4R1; 10.12 00:05 Alex: 3D USDZ = limită hardware, se repară doar defectul HAO)'); open(q,'w',encoding='utf-8').write(t)
print('ok')
