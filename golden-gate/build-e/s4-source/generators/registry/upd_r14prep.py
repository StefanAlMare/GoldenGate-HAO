import ast
p='data.py'; s=open(p,encoding='utf-8').read()
lines=s.split('\n')
def upd(iid, log_pre):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]=log_pre+t[4]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-032','R14 PREGĂTIT 09.12 23:30 (GG-USDZ-R14-Diag b752f890 în GG-ETAPA2/usdz, neexecutat; probă privată, nimic instalat): arborele E din R13 (2dbc1744, runtime.c 42665bc4) + T-STEP-SEL r1 (GG-ETAPA2/usdz/T-STEP-SEL-r1.patch 833d254b; DOAR PROBĂ, nelivrat, necontabilizat: inelul pașilor din raportul de abort 16 → 512, cu x1, x2, selectorul mesajelor ObjC și rezultatul fiecărui apel; starea firului crește cu ~28 KB, alocată prin mmap la dimensiunea structurii, niciun alt produs nu depinde de așezarea ei) → libhao E-T; Preview + cubul 120 s cu MallocDebugReport=stderr (mesajul exact al alocatorului), la cădere încă o rulare cu NSZombieEnabled=YES; plăcile Metal (familiile Mac2/Common/Metal3) și decodarea video hardware HEVC/H.264 printr-un program nativ (GG-ETAPA2/usdz/gg-mtlvt.m 75b636ab, doar citire); copia, doar citire, a fișierelor de șiruri ale cache-urilor 8B9DEF43 și 262FA161 (referința pentru generatorul GG-DIAG-DSC-UUIDTEXT, GG-ISS-057). || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='stderr-ul adaptorului (ISS-058))'
assert t.count(o)==1; t=t.replace(o,'stderr-ul adaptorului (ISS-058); USDZ R14 Diag pregătit 23:30, neexecutat)'); open(q,'w',encoding='utf-8').write(t)
print('ok')
