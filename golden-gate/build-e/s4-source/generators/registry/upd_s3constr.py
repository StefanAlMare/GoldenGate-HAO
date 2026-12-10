import ast
p='data.py'; s=open(p,encoding='utf-8').read()
old='stare="CANDIDAT r1 — CALIFICAT în GG-S3-Adaptor 10.12 01:51–01:53'
assert s.count(old)==1
s=s.replace(old,'stare="CANDIDAT r1 — CONSTRUIT în cache-ul S3 10.12 02:28 (GG-S3-Construire r2 PASS, run-s3-20261210-015726: cache 92EEE862, os.dmg f84bb966…e35f 14.772.338.688 B; MTLCompiler 32023 → gardă, original 0x7ffd17bd3a9d = +0x9da9d; 32024 original +0x9e009; readback, sloturi și exporturi PASS; uuidtext 1d47f2ca verificat). CALIFICAT în GG-S3-Adaptor 10.12 01:51–01:53')
old2='stare="CANDIDAT r2 — dry-run PASS pe cache-ul S2'
assert s.count(old2)==1
s=s.replace(old2,'stare="CANDIDAT r2 — APLICAT în construirea S3 10.12 02:13 (trie-uri relocate exact ca în dry-run, readback PASS); dry-run PASS pe cache-ul S2')
lines=s.split('\n')
for i,l in enumerate(lines):
    if l.strip().startswith("('GG-ISS-052',"):
        t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]='CACHE S3 CONSTRUIT 10.12 02:28 cu garda (cache 92EEE862, os.dmg f84bb966); calificarea privată GG-S3-Calificare r2 dată lui Alex. || '+t[4]
        lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='identitate r5g ddef0dd5)'
assert t.count(o)==1
t=t.replace(o,'identitate r5g ddef0dd5; Construire r2 02:28 PASS: cache S3 92EEE862, os.dmg f84bb966, neinstalat)')
open(q,'w',encoding='utf-8').write(t)
