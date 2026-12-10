import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','CALIFICARE S3 r2b 10.12 03:07–03:29 (rapoarte/S3-calificare-20261210-030749): cache S3 mapat privat, redirecționarea MTLCompiler 32023/32024 spre gardă și originalele +0x9da9d/+0x9e009 CONFIRMATE pe MacBook; conținerea NU: copia MTLCompilerService a trimis răspunsul de eroare prin bloc, apoi a căzut cu SIGABRT în 1,2 s înainte de linia CONTAINED (fără raport .ips în 3 s; ieșirea completă nu fusese păstrată). Cauza abortului NEDOVEDITĂ (ipoteză: după ieșirea din codul Apple prin siglongjmp, un apel din drumul de captură — dladdr/os_log — găsește o stare lăsată de funcția întreruptă). r2c (8b484bd9) adaugă garda în jurul originalului REAL din cache-ul instalat (test 8fd76c7c, brațele real/realthread), ieșirile complete și .ips în keep. Încercări anterioare: 02:47 declarația dyld lipsă (reparat), 02:50 pragul de subcache-uri (9 legitime, reparat), 03:03 copierea întreruptă (SSH; r2c: caffeinate + keepalive). || ')
upd('GG-ISS-028','CALIFICARE S3 r2b 10.12 03:29: GLPIN pe cache-ul S3 privat — legarea pthread_key_create din afara cache-ului ajunge la gardă (PASS), dar probele GL au dat rc=0 și GUARDED=0 în toate cele 4 brațe, inclusiv martorii (comutator, WindowServer) care trebuiau să cadă. GUARDED=0 e un artefact: DIAG-QUIET ascunde liniile din stderr, iar r2b nu seta GG_DIAG_STDERR=1 (greșeala mea, deși regula era scrisă). De ce martorii nu cad NEDOVEDIT; r2c rulează toate probele cu GG_DIAG_STDERR=1 și păstrează ieșirile. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='Construire r2 02:28 PASS: cache S3 92EEE862, os.dmg f84bb966, neinstalat)'
assert t.count(o)==1
t=t.replace(o,o[:-1]+'; Calificare r2b 03:29 FAIL: redirecționarea gărzii compilatorului confirmată, conținerea căzută cu SIGABRT (cauza de stabilit), probele GLPIN fără stderr; r2c pregătită)')
open(q,'w',encoding='utf-8').write(t)
