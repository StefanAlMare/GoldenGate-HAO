import ast
p='data.py'; s=open(p,encoding='utf-8').read()
for old,new in [
 ('stare="CANDIDAT r2 — r1 CALIFICAT PARȚIAL 10.12 11:56','stare="CANDIDAT r2 — CALIFICAT 10.12 12:57 (GG-S3-Refacere PASS, rapoarte/S3-Refacere-20261210-120215: adaptor S3 d76e4be4 / F68F36C2, cache CFA34DA5, os.dmg 5e52428f; live=create:L,detach:L,key:L,get:L,set:L, un singur alocator de chei, gate-ul Metal rulează prepare); urmează GG-S3-Instalare cu GO-ul lui Alex. Istoric: r1 CALIFICAT PARȚIAL 10.12 11:56'),
 ('stare="CANDIDAT r1b (10.12 ~10:30, compiler_guard.h 1f8b566d:','stare="CANDIDAT r1c — CALIFICAT 10.12 12:57 în cache-ul S3 CFA34DA5 (copia MTLCompilerService: GPF prins, răspuns de eroare, ieșire 0 fără raport, CONTAINED v=32023 sig=11 pc=MTLCompiler+0xa0d0f; compiler_guard.h 00c7457a). Istoric r1b (10.12 ~10:30, compiler_guard.h 1f8b566d:'),
 ('stare="CANDIDAT r5g — SE RECONSTRUIEȘTE în GG-S3-Adaptor r2 pentru UUID-ul adaptorului S3 r1b','stare="CANDIDAT r5g — RECONSTRUIT 10.12 12:03 (GG-S3-Adaptor r2c PASS: build/libhao_identity-r5g.dylib dccce48d, UUID 563ABF06, admite F68F36C2 și S2 17B4A9E9); pin-uit în GG-S3-Instalare b4c2d8b2, GG-S3-Dupa 7635ac7e, GG-SNAPSHOT-S3 4efda3f2. Istoric: reconstruit pentru UUID-ul adaptorului S3 r1b'),
]:
    assert s.count(old)==1,old; s=s.replace(old,new)
lines=s.split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','CALIFICAT 10.12 12:57 (GG-S3-Refacere PASS: Adaptor r2c PASS F68F36C2 / d76e4be4, r5g dccce48d; Construire r2 PASS cache CFA34DA5, os.dmg 5e52428f…, 14.772.338.688 B; Calificare r2e PASS toate 15 verificări, inclusiv garda: GPF prins, răspuns de eroare, ieșire 0, 0 rapoarte). Lanțul de instalare re-pin-uit (Instalare b4c2d8b2, Dupa 7635ac7e, GG-SNAPSHOT-S3 4efda3f2; vechile versiuni arhivate). Așteaptă GO-ul lui Alex. || ')
upd('GG-ISS-028','CALIFICAT în cache-ul S3 CFA34DA5 10.12 12:57: chei GeForceGLDriver păzite și neutralizate (s3, s3m), martorii comutator/WindowServer cad ca ISS-028 (diferențialul), un singur alocator de chei. Instalare cu GO. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='refacere prin GG-S3-Refacere)'
assert t.count(o)==1
t=t.replace(o,'refacere prin GG-S3-Refacere; 10.12 12:57 S3 CALIFICAT: adaptor F68F36C2, cache CFA34DA5, os.dmg 5e52428f, r5g dccce48d; neinstalat, așteaptă GO)')
open(q,'w',encoding='utf-8').write(t)
