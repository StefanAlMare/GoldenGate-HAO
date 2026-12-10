import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
upd('GG-ISS-056','10.12 19:40 ANALIZĂ STATICĂ SURSĂ L1 (c3c11435, opțiunea B a lui Alex): pointerul scurs e planul comun bridge.c unknown_import_sitepack (apeluri Swift necunoscute cu argumente împachetate), ținut doar în tabela de planuri, în cache-ul per fir (ncache) și în segment (nc_plan). Valoarea Character citită de martorul nativ = {0x200000000, &plan}; firul e un job Swift async (swift_job_run → hao_callback → callback_plain). EXCLUSE: scrieri directe c->x[] cu planul, ordinea câmpurilor ncache, redirect dsc x1, receiver_bits, cache-ul de registre JIT (golit la fiecare bloc; apelul fuzionat închide blocul), copierea rezultatelor din puntea asm. RĂMASE (necontrolate de filtrul „cuvinte proprii hao → 0”, care acoperă doar hao_thread): (a) reluarea async pe coadă (resume_async_tail: x1–x3 brute din registrele native), (b) registrele rezultat rdx/rcx/r8 copiate necondiționat în x1–x3. Dovada exactă cere dezasamblarea libhao-L1 (instalarea unui dezasamblor în VM a fost blocată de verificarea de siguranță) sau o probă la rulare. || ')
upd('GG-ISS-063','10.12 19:40 ANALIZĂ .ips (17:31:38): objc_claimAutoreleasedReturnValue (r15 = funcția apelată de hao_native_call) → objc_retain pe un obiect din heap al cărui prim cuvânt (isa) e 0x50301 → citire la 0x50320. Nu e semnătura ERRBOX (aceea era objc_retain(0x2)); obiectul primit nu e un obiect ObjC valid (memorie eliberată sau structură non-obiect). Apare după eroarea Cocoa 4 (fișier statistici lipsă). Necesită probă la rulare; nereparat. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
