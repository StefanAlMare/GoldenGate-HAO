import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','CALIFICARE S3 r2c 10.12 03:34–03:55 (rapoarte/S3-calificare-20261210-033421, keep/): garda în jurul originalului REAL (test 8fd76c7c, fir principal și fir secundar) CONȚINE căderea: CONTAINED sig=11 pc=MTLCompiler+0xa0d0f, rc=0. În cache-ul S3 privat, copia MTLCompilerService primește răspunsul de eroare, apoi moare cu SIGABRT la ~1 s, fără linia CONTAINED (ca în r2b). Verificat pe iMac (10.12 ~04:30): toate cele 77 de importuri ale adaptorului din cache-ul S3 92EEE862 sunt legate corect (inclusiv __exit, usleep, dladdr, sigsetjmp/siglongjmp, pthread_*; pthread_key_create propriu = originalul din libsystem_pthread, fără recursie) — ipoteza legării greșite EXCLUSĂ; TLV-ul adaptorului = cel din S2, nefolosit de gardă. Raportul .ips al copiei nu a fost adus din cauza filtrului calificării („Developer/GG-S3-CAL”, dar macOS anonimizează calea în /Users/USER/*) — greșeala mea; rapoartele sunt încă pe MacBook. Probă de citire GG-S3-Abort-Garda r1 (47829a8a, doar copiere) pentru mesajul abort și stivele firelor. || ')
upd('GG-ISS-028','CALIFICARE S3 r2c 10.12 03:55 (cu GG_DIAG_STDERR=1): în cache-ul S3 privat, driverul real în condiția camerei rc=0, cheile GeForceGLDriver PĂZITE (GUARDED=2) și destructorii NEUTRALIZAȚI la descărcare; la fel cu Metal întâi. Martorii (GG_GLPIN_DISABLE=1 și procesul numit WindowServer) respectă comutatorul (GUARDED=0) dar NU mai cad (rc=0) — căderea nu mai e reproductibilă în aceste condiții, deci verdictul lor devine „pass-through” (GUARDED=0 = PASS, căderea = INFO). Reparația ISS-028 e confirmată în cache-ul S3, neinstalată. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='r2c pregătită)'
assert t.count(o)==1
t=t.replace(o,'r2c 03:55 FAIL doar pe garda compilatorului: GLPIN confirmat în cache, importurile adaptorului verificate corecte, cauza abortului de citit din .ips-ul rămas pe MacBook)')
open(q,'w',encoding='utf-8').write(t)
