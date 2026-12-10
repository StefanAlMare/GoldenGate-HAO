import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n=('10.12 17:15: după pornirea din 46BA8228 (K1g), Alex: Vremea pornește, dar fundalul dinamic LIPSEȘTE în continuare (doar culoarea cerului; la fel pe Core 2). '
   'GG-K1g-Dupa r1 (17:07, GG_K1G_DUPA=FAIL crash) e INVALID: ora pornirii citită greșit (sed lacom pe kern.boottime a luat „usec” ⇒ 1970), deci jurnal 0 linii și 257 de rapoarte VECHI numărate ca noi. '
   'Reparat sistemic în GG-K1g-Dupa r2 2ee17787 (sec ancorat + verificare de plauzibilitate; plus jurnalul procesului Vremea: erori Metal/shader/VFX, refuzuri). Același tipar găsit și în GG-ICON-R5-Verdict (istoric) și GG-C2-37-DUPA.sh (Core 2, semnalat, neatins). K1g rămâne INSTALAT, NEACCEPTAT. || ')
upd('GG-ISS-060', n); upd('GG-ISS-061', n)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
